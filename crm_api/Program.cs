using System.Collections.Concurrent;
using Microsoft.AspNetCore.SignalR;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();
builder.Services.AddSignalR();
builder.Services.AddSingleton<CrmStore>();
builder.Services.AddCors(options => options.AddDefaultPolicy(policy => policy.AllowAnyHeader().AllowAnyMethod().AllowCredentials().SetIsOriginAllowed(_ => true)));

var app = builder.Build();
app.UseSwagger();
app.UseSwaggerUI();
app.UseCors();

app.MapGet("/health", () => Results.Ok(new { status = "ok", service = "Mobile CRM API" }));

app.MapPost("/auth/pair", (PairRequest request, CrmStore store) =>
{
    if (!store.PairingTokens.TryGetValue(request.PairingToken, out var pairing) || pairing.ExpiresAt < DateTimeOffset.UtcNow || pairing.Used)
        return Results.Unauthorized();

    pairing.Used = true;
    var device = new Device(Guid.NewGuid().ToString(), pairing.UserId, pairing.CompanyId, request.DeviceInfo.Platform, request.DeviceInfo.Model, null, DateTimeOffset.UtcNow);
    store.Devices[device.Id] = device;
    var accessToken = store.CreateSession(pairing.UserId, pairing.CompanyId, device.Id);
    return Results.Ok(new { access_token = accessToken, device_id = device.Id, user_id = pairing.UserId, company_id = pairing.CompanyId, expires_in_days = 30 });
});

app.MapPost("/auth/logout", (HttpRequest request, CrmStore store) =>
{
    var session = store.Session(request);
    if (session is null) return Results.Unauthorized();
    store.Sessions.TryRemove(session.Token, out _);
    return Results.NoContent();
});

app.MapPost("/devices/push-token", (PushTokenRequest body, HttpRequest request, CrmStore store) =>
{
    var session = store.Session(request);
    if (session is null || session.DeviceId != body.DeviceId || !store.Devices.TryGetValue(body.DeviceId, out var device)) return Results.Unauthorized();
    store.Devices[body.DeviceId] = device with { PushToken = body.PushToken, LastSeen = DateTimeOffset.UtcNow };
    return Results.NoContent();
});

app.MapGet("/sync/full", (HttpRequest request, CrmStore store) =>
{
    var session = store.Session(request);
    if (session is null) return Results.Unauthorized();
    return Results.Ok(store.Sync(session.CompanyId, DateTimeOffset.MinValue));
});

app.MapGet("/sync/delta", (long? from, HttpRequest request, CrmStore store) =>
{
    var session = store.Session(request);
    if (session is null) return Results.Unauthorized();
    var timestamp = from.HasValue ? DateTimeOffset.FromUnixTimeMilliseconds(from.Value) : DateTimeOffset.MinValue;
    return Results.Ok(store.Sync(session.CompanyId, timestamp));
});

app.MapPost("/sync/batch", (IReadOnlyList<ActivityRequest> activities, HttpRequest request, CrmStore store) =>
{
    var session = store.Session(request);
    if (session is null) return Results.Unauthorized();
    foreach (var activity in activities.Where(a => store.Clients.Any(c => c.Id == a.ClientId && c.CompanyId == session.CompanyId)))
        store.Calls.Add(new Call(Guid.NewGuid().ToString(), session.CompanyId, activity.ClientId, activity.DurationSeconds, activity.Start, activity.End, activity.Note, activity.AiScore));
    return Results.Ok(new { processed = activities.Count, server_ts = DateTimeOffset.UtcNow.ToUnixTimeMilliseconds() });
});

app.MapPost("/calls/trigger", async (CallTriggerRequest body, HttpRequest request, CrmStore store, IHubContext<DeviceHub> hub) =>
{
    var session = store.Session(request);
    if (session is null || !store.Clients.Any(c => c.Id == body.ClientId && c.CompanyId == session.CompanyId)) return Results.Unauthorized();
    var device = store.Devices.Values.Where(d => d.UserId == body.UserId && d.CompanyId == session.CompanyId).OrderByDescending(d => d.LastSeen).FirstOrDefault();
    if (device is null) return Results.Ok(new { device_found = false, delivery_method = "not_found" });
    await hub.Clients.Group(DeviceHub.Group(device.Id)).SendAsync("call.trigger", new { client_id = body.ClientId, phone_number = body.PhoneNumber });
    return Results.Ok(new { device_found = true, delivery_method = "websocket" });
});

app.MapPost("/demo/pairing-token", (CrmStore store) =>
{
    var token = Guid.NewGuid().ToString();
    store.PairingTokens[token] = new PairingToken(token, "user-demo", "ecap-demo", DateTimeOffset.UtcNow.AddMinutes(5), false);
    return Results.Ok(new { token, api_url = "http://localhost:5144", company_id = "ecap-demo", expires_at = DateTimeOffset.UtcNow.AddMinutes(5) });
});

app.MapHub<DeviceHub>("/hubs/device");
app.Run();

sealed class DeviceHub(CrmStore store) : Hub
{
    public static string Group(string deviceId) => $"device:{deviceId}";
    public override async Task OnConnectedAsync()
    {
        var deviceId = Context.GetHttpContext()?.Request.Query["device_id"].ToString();
        if (!string.IsNullOrWhiteSpace(deviceId) && store.Devices.ContainsKey(deviceId))
        {
            await Groups.AddToGroupAsync(Context.ConnectionId, Group(deviceId));
            var device = store.Devices[deviceId];
            store.Devices[deviceId] = device with { LastSeen = DateTimeOffset.UtcNow };
        }
        await base.OnConnectedAsync();
    }
}

sealed class CrmStore
{
    public ConcurrentDictionary<string, PairingToken> PairingTokens { get; } = new();
    public ConcurrentDictionary<string, Device> Devices { get; } = new();
    public ConcurrentDictionary<string, Session> Sessions { get; } = new();
    public List<Client> Clients { get; } = [
        new("client-1", "ecap-demo", "Andrei Popescu", "0742123456", "VIP", DateTimeOffset.UtcNow),
        new("client-2", "ecap-demo", "Maria Ionescu", "0721334890", "Restant", DateTimeOffset.UtcNow),
        new("client-3", "ecap-demo", "Nordic Design SRL", "0733884221", "Normal", DateTimeOffset.UtcNow)
    ];
    public List<Order> Orders { get; } = [new("order-1", "ecap-demo", "client-1", "#10482", "Livrata", 1240, DateTimeOffset.UtcNow)];
    public List<Call> Calls { get; } = [];
    public string CreateSession(string userId, string companyId, string deviceId)
    {
        var token = Convert.ToBase64String(Guid.NewGuid().ToByteArray());
        Sessions[token] = new Session(token, userId, companyId, deviceId, DateTimeOffset.UtcNow.AddDays(30));
        return token;
    }
    public Session? Session(HttpRequest request)
    {
        var token = request.Headers.Authorization.ToString().Replace("Bearer ", "", StringComparison.OrdinalIgnoreCase);
        return Sessions.TryGetValue(token, out var session) && session.ExpiresAt > DateTimeOffset.UtcNow ? session : null;
    }
    public object Sync(string companyId, DateTimeOffset from) => new
    {
        clients = Clients.Where(c => c.CompanyId == companyId && c.UpdatedAt >= from),
        orders = Orders.Where(o => o.CompanyId == companyId && o.UpdatedAt >= from),
        calls = Calls.Where(c => c.CompanyId == companyId && c.End >= from),
        deleted_ids = Array.Empty<string>(),
        server_ts = DateTimeOffset.UtcNow.ToUnixTimeMilliseconds()
    };
}

record PairRequest(string PairingToken, DeviceInfo DeviceInfo);
record DeviceInfo(string Platform, string Model, string OsVersion, string AppVersion);
record PushTokenRequest(string DeviceId, string PushToken, string Platform);
record ActivityRequest(string ClientId, int DurationSeconds, DateTimeOffset Start, DateTimeOffset End, string? Note, double? AiScore);
record CallTriggerRequest(string UserId, string ClientId, string PhoneNumber);
sealed class PairingToken
{
    public PairingToken(string token, string userId, string companyId, DateTimeOffset expiresAt, bool used)
    {
        Token = token;
        UserId = userId;
        CompanyId = companyId;
        ExpiresAt = expiresAt;
        Used = used;
    }
    public string Token { get; }
    public string UserId { get; }
    public string CompanyId { get; }
    public DateTimeOffset ExpiresAt { get; }
    public bool Used { get; set; }
}
record Device(string Id, string UserId, string CompanyId, string Platform, string Model, string? PushToken, DateTimeOffset LastSeen);
record Session(string Token, string UserId, string CompanyId, string DeviceId, DateTimeOffset ExpiresAt);
record Client(string Id, string CompanyId, string Name, string Phone, string Status, DateTimeOffset UpdatedAt);
record Order(string Id, string CompanyId, string ClientId, string Number, string Status, decimal Value, DateTimeOffset UpdatedAt);
record Call(string Id, string CompanyId, string ClientId, int DurationSeconds, DateTimeOffset Start, DateTimeOffset End, string? Note, double? AiScore);
