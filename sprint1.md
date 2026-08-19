# Sprint 1 Backlog: QR Device Pairing Vertical Slice

**Duration:** 2 weeks, with a third week available only for unfinished high-priority work, integration fixes, and review.  
**Source roadmap:** [`plan.md`](plan.md), especially CRM-1 to CRM-5 and CRM-10 to CRM-17, plus the first part of CRM-40 and CRM-41.  
**Sprint scope boundary:** This sprint implements only the pairing path and FCM token registration. It does **not** implement customers, orders, local CRM storage, sync, SignalR, notifications delivery, click-to-call, Caller ID, reports, or AI.

## Sprint Goal

Demonstrate a real mobile-to-backend pairing flow:

```text
Pairing-token issuer -> QR payload -> Flutter scanner -> POST /auth/pair
-> token validated -> device stored -> JWT returned -> secure mobile storage
-> FCM token obtained -> POST /devices/push-token -> token stored on device
```

The pairing-token issuer is deliberately described as an API/service, not as a complete web platform. The assignment mentions a web platform, but no web application is currently in scope or present in this repository.

## Assumptions and Scope Controls

- A valid pairing token belongs to exactly one user and one company/tenant.
- A pairing token is valid for five minutes and may be used only once, as stated in the assignment.
- The Flutter app reads a QR payload containing `token`, `api_url`, and `company_id`, as stated in the assignment.
- The mobile app sends platform, device model, OS version, and app version when pairing, as stated in the assignment.
- A device has one FCM token and belongs to the paired user and tenant.
- The source of the user identity that creates a pairing token is not defined in the supplied assignment for this project. This is a **TBD / Question for Chief Engineer**.
- The database product, JWT signing/key storage strategy, Firebase project access, and Android/iOS target scope are not defined. They are kept as explicit decisions below.
- Sprint 1 only needs a safe development path to create a test QR payload. It must not build a general-purpose web/admin UI.

## Story S1-01: Sprint Foundation and Decisions

**Owner:** Team Lead  
**Priority:** High  
**Story outcome:** The team can work in one repository with agreed development commands, environment configuration, and documented decisions required to start implementation.

| Task | Summary | Description | Assignee | Priority | Dependencies | Acceptance Criteria | Estimate | Parallel? |
|---|---|---|---|---|---|---|---:|---|
| S1-01-T1 | Inspect and document current repository baseline | Record the existing Flutter and .NET projects, current run commands, and prototype limitations. Do not redesign the projects. | Team Lead | High | None | `README.md` or sprint notes identify current project roots, local run commands, and that in-memory prototype code is not the Sprint 1 persistence solution. | 2h | Yes |
| S1-01-T2 | Define local environment configuration approach | Add a short documented approach for non-secret local configuration such as API base URL. Do not commit real secrets. | Team Lead | High | S1-01-T1 | Team can run mobile and API locally using documented configuration; no real token, JWT key, or Firebase secret is committed. | 3h | Yes |
| S1-01-T3 | Create CI minimum checks | Configure or document a repeatable command set for `flutter analyze`, Flutter tests, `dotnet build`, and .NET tests. | Team Lead | Medium | S1-01-T1 | Commands are documented and pass on a clean local checkout. CI provider selection is marked TBD if no provider is available. | 3h | Yes |
| S1-01-T4 | Confirm architecture decisions with Chief Engineer | Prepare and obtain answers for database provider, JWT key management, pairing-token issuing authority, Firebase project ownership, and target platform for Sprint 1. | Team Lead | High | None | Decision record contains an answer or explicitly records a blocker for every question in the “Questions” section. | 2h | Yes |

## Story S1-02: Backend Persistence and Minimum Domain Model

**Owner:** Backend  
**Priority:** High  
**Story outcome:** The backend persists the minimum data required to issue, consume, and manage a paired device.

| Task | Summary | Description | Assignee | Priority | Dependencies | Acceptance Criteria | Estimate | Parallel? |
|---|---|---|---|---|---|---|---:|---|
| S1-02-T1 | Spike: select database provider and migration workflow | Compare only the options available to the team and request a Chief Engineer decision. The assignment requires a database but does not specify the product. | Backend | High | S1-01-T4 | One-page recommendation states the chosen provider, local developer setup, migration command, and why it satisfies the assignment; choice is approved or blocked as TBD. | 4h | Yes |
| S1-02-T2 | Add backend persistence project dependencies | After the provider decision, add only the ORM/database packages necessary for migrations and the pairing entities. | Backend | High | S1-02-T1 | API builds; dependencies are pinned; no customer/order/sync packages are added. | 2h | No |
| S1-02-T3 | Create Company and User entities | Define the smallest persisted representations required for tenant ownership and pairing: company ID/name and user ID/company ID/role. Do not implement a full user-management system. | Backend | High | S1-02-T2 | Migration creates company and user tables; a user belongs to one company; user role can be stored. | 3h | No |
| S1-02-T4 | Create PairingToken entity | Add token value, user ID, company ID, expiry timestamp, used status, and creation timestamp. Add database constraints/indexes appropriate to lookup and single use. | Backend | High | S1-02-T3 | Migration creates `pairing_tokens`; token is associated with a user and company and supports expiry/used validation. | 3h | No |
| S1-02-T5 | Create Device entity | Add device ID, user ID, company ID, platform, model, OS version, app version, FCM token, paired timestamp, and last-seen timestamp. | Backend | High | S1-02-T3 | Migration creates `devices`; device is tenant-scoped and associated with its paired user. | 3h | No |
| S1-02-T6 | Add tenant-safe repository/query rule for Sprint 1 | Implement the minimal pattern that ensures a device or pairing token is only used with its company/user relationship. Do not build generic multi-tenant infrastructure beyond Sprint 1 needs. | Backend | High | S1-02-T4, S1-02-T5 | Pairing and push-token queries verify tenant relationship from persisted records; tests prove a token/device cannot be used across companies. | 4h | No |
| S1-02-T7 | Create migration and demo seed data | Generate the first migration and seed one demo company plus one pairing-eligible demo user. | Backend | High | S1-02-T3, S1-02-T4, S1-02-T5 | A new developer can create the database and obtain a known demo company/user using documented commands. | 3h | No |

## Story S1-03: Pairing Token Issuer and QR Payload Contract

**Owner:** Backend  
**Priority:** High  
**Story outcome:** A valid short-lived pairing token and QR payload can be generated for end-to-end testing without implementing the absent web platform.

| Task | Summary | Description | Assignee | Priority | Dependencies | Acceptance Criteria | Estimate | Parallel? |
|---|---|---|---|---|---|---|---:|---|
| S1-03-T1 | Define pairing API and QR JSON contract | Write the request/response schema for token creation and `POST /auth/pair`. Include QR payload fields defined in the assignment: `token`, `api_url`, `company_id`. | Backend | High | S1-01-T4 | Contract is available in Swagger/OpenAPI or a checked-in API document; field names, types, success response, and error cases are specified. | 3h | Yes |
| S1-03-T2 | Decide access control for pairing-token creation | Determine whether the existing/expected web platform, an authenticated admin API, or a development-only seed tool creates tokens. This is a **TBD / Question for Chief Engineer** because the assignment does not specify the web authentication flow. | Team Lead | High | S1-01-T4 | Decision is recorded. If unanswered, the team uses a clearly labeled development-only command/tool that cannot be enabled in production configuration. | 2h | Yes |
| S1-03-T3 | Implement pairing-token creation service | Create a service that generates UUID v4 tokens, sets five-minute expiry, records user/company ownership, and invalidates the prior unused active token for that user. | Backend | High | S1-02-T4, S1-03-T1, S1-03-T2 | Given the demo user, the service creates one valid record; old unused active token is no longer valid; expiry is five minutes. | 4h | No |
| S1-03-T4 | Expose approved test token creation path | Implement the path selected in S1-03-T2. Scope it to test/demo token creation only; do not build profile or QR-management pages. | Backend | High | S1-03-T3 | Developer can obtain a valid QR JSON payload for the demo user through the approved path. | 3h | No |
| S1-03-T5 | Create QR rendering test tool | Provide the smallest way to display the generated JSON as a QR code for a real device test. The location and technology are **TBD**: it may be a temporary local tool or existing web platform capability. | Junior | Medium | S1-03-T4 | A real phone camera can scan a QR code containing the exact JSON returned by the token creation path. The tool is labeled development/demo only if not part of an existing web platform. | 4h | No |
| S1-03-T6 | Test token lifecycle | Add tests for valid token, expired token, already-used token, and replacement of previous active token. | Backend | High | S1-03-T3 | Automated tests pass and cover all four outcomes. | 4h | Yes |

## Story S1-04: JWT Authentication and Pairing Endpoint

**Owner:** Backend  
**Priority:** High  
**Story outcome:** The API validates a pairing token, creates a device, and returns a JWT that can authenticate the device registration request.

| Task | Summary | Description | Assignee | Priority | Dependencies | Acceptance Criteria | Estimate | Parallel? |
|---|---|---|---|---|---|---|---:|---|
| S1-04-T1 | Decide JWT claims and development key source | Select the minimum claims required by Sprint 1: user ID, company ID, device ID, expiry. Key storage and rotation are **TBD / Question for Chief Engineer**. | Team Lead + Backend | High | S1-01-T4 | Decision record names required claims, issuer/audience behavior if applicable, expiry of 30 days from assignment, and secure development key source. | 3h | Yes |
| S1-04-T2 | Configure JWT bearer authentication | Add server authentication middleware and token validation using the approved development configuration. | Backend | High | S1-04-T1 | Protected endpoint returns 401 without/with invalid JWT and accepts a correctly signed, unexpired token. | 4h | No |
| S1-04-T3 | Define pair request and response DTOs | Create request DTO containing `pairing_token` and device info: platform, model, OS version, app version. Create response DTO with access token, device ID, user ID, company ID, and expiry information. | Backend | High | S1-03-T1 | Swagger schema matches assignment fields and does not expose database internals. | 2h | Yes |
| S1-04-T4 | Implement POST /auth/pair validation | Validate token exists, is unexpired, is unused, and belongs to the recorded company. Mark the token used only when the pairing operation succeeds. | Backend | High | S1-02-T4, S1-04-T3 | Invalid, expired, and used tokens produce a safe client error; valid token can be consumed once. | 4h | No |
| S1-04-T5 | Create or update paired device | During valid pairing, persist a generated device ID and supplied device metadata. Behavior when the same user pairs another device is **TBD / Question for Chief Engineer** because the assignment says one active device but does not define replacement semantics. | Backend | High | S1-02-T5, S1-04-T4 | Device record is created for a valid pairing; chosen replacement behavior is documented or endpoint is blocked pending decision. | 4h | No |
| S1-04-T6 | Generate JWT after successful pairing | Generate 30-day JWT with the approved user, company, and device claims. Return it only after device persistence succeeds. | Backend | High | S1-04-T2, S1-04-T5 | Response includes a valid 30-day JWT; token authenticates the protected FCM registration endpoint. | 3h | No |
| S1-04-T7 | Test pairing endpoint | Add integration tests for success, malformed request, missing token, expired token, reused token, and device creation. | Backend | High | S1-04-T6 | Tests run against a test database/provider configuration and pass. | 5h | No |

## Story S1-05: Flutter Setup and QR Scan Screen

**Owner:** Junior  
**Priority:** High  
**Story outcome:** The mobile application can scan and validate the required QR payload before calling the backend.

| Task | Summary | Description | Assignee | Priority | Dependencies | Acceptance Criteria | Estimate | Parallel? |
|---|---|---|---|---|---|---|---:|---|
| S1-05-T1 | Add Flutter package baseline for pairing | Add only packages needed now: QR scanning, secure storage, HTTP client, package/device information, and Firebase Messaging when Firebase prerequisites are ready. Do not add Isar, charts, caller-ID, AI, or SignalR packages. | Junior | High | S1-01-T2 | Dependencies are documented; app builds on the selected Sprint 1 device platform. | 3h | Yes |
| S1-05-T2 | Create app startup route decision | Implement only the startup routing needed for Sprint 1: unauthenticated user goes to pairing; stored valid session goes to a simple paired-success screen. Token-expiry handling beyond basic local expiry check is **TBD** for a later sprint. | Team Lead | Medium | S1-01-T2 | App has a clear unauthenticated and paired state without adding CRM navigation. | 3h | Yes |
| S1-05-T3 | Implement camera permission and QR scanner screen | Build a scanner screen using the selected Flutter QR package. Include camera permission denied and invalid QR states. | Junior | High | S1-05-T1 | On a real supported device, app opens camera, scans a QR code once, and does not submit duplicate scans. | 5h | No |
| S1-05-T4 | Parse and validate QR payload locally | Parse JSON and ensure `token`, `api_url`, and `company_id` are non-empty and `api_url` is a valid HTTP(S) URL. Do not trust `company_id` as authorization. | Junior | High | S1-05-T3, S1-03-T1 | Invalid JSON/missing values show a helpful error and return to scanning; valid payload proceeds to pairing request. | 3h | No |
| S1-05-T5 | Add scanner widget and payload parser tests | Write tests for payload parsing and invalid fields. Camera itself may require manual device validation. | Junior | Medium | S1-05-T4 | Automated parser tests cover valid QR, invalid JSON, missing token, missing URL, and invalid URL. | 3h | Yes |

## Story S1-06: Flutter-to-Backend Pairing and Secure Session

**Owner:** Team Lead  
**Priority:** High  
**Story outcome:** Flutter sends the scanned QR token to the correct API, receives the pairing response, and stores the authenticated device session securely.

| Task | Summary | Description | Assignee | Priority | Dependencies | Acceptance Criteria | Estimate | Parallel? |
|---|---|---|---|---|---|---|---:|---|
| S1-06-T1 | Implement pairing API client | Send `POST /auth/pair` to the scanned `api_url` with token and required device metadata. Use DTOs matching S1-04-T3. | Team Lead | High | S1-04-T3, S1-05-T4 | Valid request reaches backend; request includes token, platform, model, OS version, and app version. | 4h | No |
| S1-06-T2 | Implement device metadata provider | Obtain platform, device model, OS version, and app version through the selected Flutter packages. If a field cannot be retrieved consistently on a target platform, document it and send an approved fallback only after review. | Junior | Medium | S1-05-T1 | Pairing request contains values for all required metadata fields on the Sprint 1 target device. | 3h | Yes |
| S1-06-T3 | Persist pairing session in secure storage | Store access token, device ID, API URL, company ID, user ID, and expiry in `flutter_secure_storage`. | Team Lead | High | S1-04-T6, S1-05-T1 | Session survives app restart; no credentials are written to normal shared preferences or logs. | 3h | No |
| S1-06-T4 | Build pairing success and failure states | Show progress, successful pairing confirmation, invalid/expired token, network failure, and server failure without exposing technical secrets. | Junior | Medium | S1-06-T1 | User can understand whether pairing succeeded and retry after expected failures. | 3h | No |
| S1-06-T5 | Add Flutter pairing client tests | Mock API client and secure storage to test successful persistence plus key failure paths. | Team Lead | Medium | S1-06-T3, S1-06-T4 | Tests cover success, 401/invalid token response, network failure, and no storage write on failed pairing. | 4h | No |

## Story S1-07: FCM Token Registration

**Owner:** Backend, with Junior integration  
**Priority:** High, but blocked until Firebase access is available  
**Story outcome:** The paired application obtains an FCM token and stores it against the correct device through an authenticated API endpoint.

| Task | Summary | Description | Assignee | Priority | Dependencies | Acceptance Criteria | Estimate | Parallel? |
|---|---|---|---|---|---|---:|---|
| S1-07-T1 | Spike: validate Firebase project readiness | Confirm Firebase project access, Android/iOS application registration, required configuration files, selected Sprint 1 platform, and whether a physical test device is available. This is a **TBD / Question for Chief Engineer** if credentials/ownership are unavailable. | Backend + Team Lead | High | S1-01-T4 | A readiness checklist is completed. If blocked, blocker is explicit and the endpoint can still be tested with a controlled test token. | 3h | Yes |
| S1-07-T2 | Configure Firebase Messaging in Flutter | Add Firebase initialization and `firebase_messaging` only after S1-07-T1 succeeds. | Junior | High | S1-07-T1, S1-05-T1 | App initializes Firebase without runtime configuration errors on the Sprint 1 target device. | 4h | No |
| S1-07-T3 | Retrieve and refresh FCM token | After successful pairing, obtain current FCM token and listen for token refresh. Do not implement notification display or handlers in this sprint. | Junior | High | S1-06-T3, S1-07-T2 | Current token is available after pairing; refreshed token invokes the registration client. | 4h | No |
| S1-07-T4 | Define protected push-token API contract | Document `POST /devices/push-token` request fields: device ID, push token, platform. Require JWT bearer authorization. | Backend | High | S1-04-T2 | Swagger/OpenAPI documents request, success, 401, and device ownership failure responses. | 2h | Yes |
| S1-07-T5 | Implement POST /devices/push-token | Validate JWT, require JWT device ID to match request device ID, update only the paired device, and update last-seen time. | Backend | High | S1-02-T5, S1-04-T2, S1-07-T4 | Valid paired device updates its token; missing/invalid JWT is rejected; a token cannot update another device. | 4h | No |
| S1-07-T6 | Implement Flutter push-token registration client | Send current/refreshed FCM token with JWT authorization after secure session storage succeeds. | Team Lead | High | S1-06-T3, S1-07-T3, S1-07-T5 | Backend receives authenticated request; transient failure is shown/logged safely for Sprint 1. Persistent retry/outbox is intentionally deferred to sync sprint. | 3h | No |
| S1-07-T7 | Test push-token registration | Add backend integration tests for valid update, missing JWT, invalid JWT, mismatched device ID, and another company’s device. | Backend | High | S1-07-T5 | All specified test cases pass against test persistence. | 4h | No |
| S1-07-T8 | Manual real-device FCM registration test | Pair a real device, verify FCM token creation, call API, and inspect persisted device record using approved local tooling. | Junior | High | S1-07-T6, S1-07-T7 | Demonstration evidence records that the real device’s FCM token is stored on its matching device record. | 2h | No |

## Story S1-08: End-to-End Verification and Handoff

**Owner:** Team Lead  
**Priority:** High  
**Story outcome:** The team can demonstrate the vertical slice and a new developer can reproduce it.

| Task | Summary | Description | Assignee | Priority | Dependencies | Acceptance Criteria | Estimate | Parallel? |
|---|---|---|---|---|---|---|---:|---|
| S1-08-T1 | Write vertical-slice test script | Create a repeatable manual test: create token, render QR, scan, pair, inspect JWT/session, retrieve FCM token, register token, verify database record. | Team Lead | High | S1-03-T4, S1-04-T6, S1-07-T6 | Another teammate can execute the script without verbal guidance. | 3h | Yes |
| S1-08-T2 | Run integrated device test | Execute the complete test with backend database and one physical device. Record failures as bugs rather than extending scope. | Team Lead + Junior | High | S1-08-T1 | All sprint-goal steps complete successfully, or remaining failure is logged with clear reproduction steps. | 3h | No |
| S1-08-T3 | Document setup and API behavior | Update project documentation with local database setup, migrations, demo token process, required Firebase files, pair request/response, and known limitations. | Team Lead | Medium | S1-08-T2 | A new developer can run the demo with documentation only. No secrets are included. | 3h | No |
| S1-08-T4 | Sprint review preparation | Prepare a two-minute end-to-end demo and list deferred work: token issuer UI, device replacement policy, session refresh/logout, FCM notification handling, customer CRM, and sync. | Team Lead | Medium | S1-08-T2 | Sprint review demonstrates only completed scope and clearly labels deferred work. | 2h | No |

## Explicitly Deferred from Sprint 1

- Complete web platform or web pairing-token management page.
- User/password login, role administration, and company administration.
- Logout API and device revocation flow.
- Refresh tokens and server-side session invalidation beyond JWT expiry.
- Isar CRM entities, customer lists, orders, calls, synchronization, SignalR, outbox queue, and notifications display.
- Click-to-call, Caller ID, native phone behavior, PDF reports, analytics, language settings, and AI.
- FCM notification sending and receiving behavior. Sprint 1 registers the token only.
- Production key rotation, production deployment, and app-store release configuration.

## Definition of Done

Every completed Sprint 1 task must meet all of the following:

- Matches the stated task acceptance criteria.
- Has been reviewed by at least one team member who did not write it.
- Builds successfully using the documented local commands.
- Includes automated tests when it is backend logic, contract parsing, or storage behavior; device-specific camera/Firebase behavior has a documented manual test.
- Does not commit tokens, JWT signing keys, database passwords, or Firebase secrets.
- Uses only Sprint 1 scope; unrelated CRM features are not added.
- Documents a clear error message for expected user-facing failures.

## Dependency Graph

```text
S1-01-T4 Chief Engineer decisions
  -> S1-02-T1 database spike -> S1-02-T2 persistence setup
     -> S1-02-T3 company/user -> S1-02-T4 PairingToken
                                 -> S1-03-T3 token service -> S1-03-T4 test token path
                                 -> S1-04-T4 pair validation
                              -> S1-02-T5 Device -> S1-04-T5 device creation
                                                      -> S1-04-T6 JWT response
                                                      -> S1-06-T3 secure session
                                                         -> S1-07-T3 FCM token retrieval
                                                         -> S1-07-T6 token registration client

S1-03-T1 pairing contract -> S1-05-T4 QR parsing -> S1-06-T1 pairing client
S1-04-T1 JWT decision -> S1-04-T2 JWT middleware -> S1-07-T5 push-token endpoint
S1-07-T1 Firebase readiness -> S1-07-T2 Firebase setup -> S1-07-T3 FCM token retrieval
S1-03-T4 + S1-04-T6 + S1-07-T6 -> S1-08 end-to-end demonstration
```

## Team Workload Distribution

Estimates include coding, local verification, and brief handoff notes. They exclude time waiting for Chief Engineer decisions or Firebase credentials.

| Team member | Main tasks | Planned effort | Notes |
|---|---|---:|---|
| Team Lead | Foundation, decisions, app startup, mobile pairing client, secure storage, token registration client, integration test, documentation | About 34h | Owns integration and removes blockers. Supports backend JWT decision and Firebase readiness. |
| Backend | Database spike/setup, entities/migrations, token issuer, JWT middleware, pairing endpoint, push-token endpoint, backend tests | About 49h | Largest technical workload. If two-week capacity is limited, backend tests and token-rendering support must not be cut, but documentation polish can move to week three. |
| Junior | QR tool, Flutter dependencies, scanner, QR parsing, device metadata, pairing UI states, Firebase setup/token retrieval, real-device test | About 37h | Should start scanner work in parallel with backend setup. Firebase work begins only after readiness spike. |

The total planned effort is approximately 120 hours. It fits a two-week sprint if each student can contribute about 20 hours per week; otherwise use the third week only to finish high-priority integration and test tasks.

## Expected Demonstrable Result

At sprint review, the team should be able to:

1. Start the .NET API with a real local database and seeded demo company/user.
2. Create a five-minute, single-use pairing token through the approved demo/test path.
3. Render the returned QR JSON on a screen.
4. Scan it with the Flutter application running on a physical device.
5. Show that Flutter sends the required device metadata to `POST /auth/pair`.
6. Show that backend rejects an expired or reused pairing token.
7. Show the new persisted device record for a valid pairing.
8. Show that Flutter securely keeps the returned JWT, device ID, API URL, company ID, and user ID after app restart.
9. Show that the paired application obtains an FCM token.
10. Show that authenticated `POST /devices/push-token` stores the FCM token only on the paired device.

## Questions That Must Be Answered Before Sprint 2

1. Which database provider and hosting environment are approved for this project?
2. Who is authorized to create pairing tokens in the real system: an existing web platform user, an admin API, or another service?
3. What is the required behavior when a user pairs a new device while another device is active: revoke old device, reject pairing, or allow multiple devices?
4. What JWT issuer, audience, signing-key storage method, and key rotation policy are required outside development?
5. Is a refresh-token flow required, or is a 30-day access JWT sufficient for the assignment demonstration?
6. Which mobile platforms must be supported in Sprint 1 and Sprint 2: Android only, iOS only, or both?
7. Who provides Firebase project access and configuration files, and are they available to every team member who needs to test a device?
8. Is the QR payload allowed to contain the API URL and company ID in plain text, or are additional signature/encryption requirements expected?
9. What is the required retention and revocation behavior for device records and FCM tokens?
