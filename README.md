# Mobile CRM Agent

Flutter client and .NET 8 API implementing the ECAP Manager technical assignment as a three-person project.

## Roles

| Role | Ownership |
|---|---|
| Lead | Architecture, code review, Flutter app shell, QR pairing flow, themes, integration contracts, release coordination |
| Backend | Multi-tenant API, pairing tokens, devices, SignalR hub, sync/outbox APIs, FCM and AI service integrations |
| Frontend | Client list and profile, call notes/Caller ID UI, dashboard/report screens, settings and responsive Flutter UI |

## Run

Start the API:

```sh
cd crm_api
dotnet run --urls http://localhost:5144
```

Open Swagger at `http://localhost:5144/swagger`. `POST /demo/pairing-token` creates a five-minute token for testing `POST /auth/pair`.

Start Flutter:

```sh
cd mobile_crm
flutter run
```

The mobile app ships with a local demo mode so it runs before Firebase, camera, Isar, device telephony, and AI credentials are configured.

## Production Follow-up

Replace the in-memory `CrmStore` with EF Core and a database. Enforce JWT validation and tenant query filters. Add `mobile_scanner`, `flutter_secure_storage`, Isar, Firebase Messaging, `signalr_netcore`, native caller-ID integrations, and a consent-gated speech-to-text provider before production release.
