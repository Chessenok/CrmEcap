# Mobile CRM Agent - Implementation Plan

This is the project plan for a team of three Computer Engineering students. It is based on the supplied assignment and is structured so each row can become a Jira issue.

The product is a Flutter mobile application for sales/call-center agents, plus a .NET backend. Agents pair their phone using a QR code, see customers and orders offline, receive updates in real time, initiate calls, record activity, and view reports.

## 1. Project Scope

### Core MVP

The team must complete these parts first:

- QR-based device pairing and logout.
- Multi-tenant backend: each company can access only its own data.
- Local offline storage for customers, orders, calls, settings, and unsent operations.
- Customer list, search, customer profile, order history, and post-call notes.
- Full and delta synchronization between phone and backend.
- SignalR real-time updates and push-notification integration.
- Click-to-call request from platform to mobile device.
- Agent dashboard, customer report, and PDF export.
- Application settings, dark mode, Romanian/English language support, and accessibility basics.

### Optional Work, Only After MVP

- Audio recording.
- Speech-to-text.
- AI call scoring, summaries, keywords, and recommended actions.
- Advanced Caller ID features.

## 2. Team Responsibilities

| Role | Main responsibility | Primary areas |
|---|---|---|
| Lead | Keeps the project integrated and secure | Architecture, repository, code review, QR pairing UI, app navigation, shared models, settings, tests, release documentation |
| Backend Engineer | Owns server data and real-time communication | .NET API, database, tenant isolation, authentication, SignalR, synchronization, FCM integration, AI APIs |
| Frontend Engineer | Owns mobile user experience and local data | Flutter screens, Isar database, customer management, call notes, dashboard, reports, local settings |

Everyone should review pull requests from the other two members. The lead should merge only when the feature has passed its acceptance criteria.

## 3. Jira Workflow

Create Jira issues with these fields:

- **Issue type:** Epic, Story, Task, Bug, or Spike.
- **Key:** Use the keys shown below, for example `CRM-21`.
- **Assignee:** Lead, Backend, or Frontend.
- **Priority:** High for MVP blockers, Medium for normal MVP work, Low for optional work.
- **Definition of done:** Code is reviewed, tested, documented, and works with demo data.

Suggested statuses are: `To Do`, `In Progress`, `Code Review`, `Testing`, `Done`.

## 4. Epics and Stories

### Epic A: Foundation and Shared Architecture

**Owner:** Lead  
**Goal:** Create a common technical base before feature work starts.

| Key | Jira story | Assignee | Priority | Acceptance criteria |
|---|---|---|---|---|
| CRM-1 | Define system architecture | Lead | High | A diagram shows Flutter app, .NET API, database, SignalR, FCM, and optional AI service. |
| CRM-2 | Create repository structure | Lead | High | Repository has `mobile_crm`, `crm_api`, documentation, environment templates, and a clear README. |
| CRM-3 | Define database model | Backend | High | ERD covers companies, users, devices, pairing tokens, clients, orders, parcels, calls, transcripts, notifications, settings, and outbox operations. |
| CRM-4 | Define API contract | Lead + Backend | High | OpenAPI/Swagger documents pairing, sync, customer, device, notification, and call endpoints. |
| CRM-5 | Configure code quality checks | Lead | Medium | Flutter analysis, Flutter tests, .NET build, .NET tests, and formatting are documented or run in CI. |
| CRM-6 | Create demo seed data | Backend | Medium | A demo company, agent, customers, orders, and calls can be loaded locally. |

### Epic B: Security, Tenants, and QR Pairing

**Owners:** Lead and Backend  
**Goal:** A user can securely link one mobile phone to their company account.

| Key | Jira story | Assignee | Priority | Acceptance criteria |
|---|---|---|---|---|
| CRM-10 | Add tenant ownership to data model | Backend | High | Every tenant-owned table has `company_id`; queries are filtered using company ID from the authenticated session. |
| CRM-11 | Implement user and device records | Backend | High | Users have a role; devices store user, company, platform, model, push token, pairing time, and last-seen time. |
| CRM-12 | Generate QR pairing tokens | Backend | High | Token is UUID-based, valid for five minutes, single-use, and replaces any previous active token for the same user. |
| CRM-13 | Create QR scan screen | Lead | High | Flutter screen scans a QR payload containing token, API URL, and company ID; invalid payload shows a clear error. |
| CRM-14 | Implement pairing API | Backend | High | `POST /auth/pair` validates the token, creates/updates a device, and returns session credentials and device ID. |
| CRM-15 | Store session securely | Lead | High | Mobile app saves access token and device metadata using `flutter_secure_storage`; secrets never go into normal preferences. |
| CRM-16 | Implement logout and revoke device | Lead + Backend | Medium | Logout removes local credentials and informs server; revoked device cannot synchronize or connect again. |
| CRM-17 | Test pairing security | Backend | High | Tests cover expired, reused, invalid, cross-tenant, and revoked pairing tokens. |

### Epic C: Local Data and Customer Management

**Owner:** Frontend  
**Goal:** Agents can work with customer data even while temporarily offline.

| Key | Jira story | Assignee | Priority | Acceptance criteria |
|---|---|---|---|---|
| CRM-20 | Configure Isar local database | Frontend | High | Collections exist for clients, orders, calls, transcripts, notifications, settings, and outbox operations. |
| CRM-21 | Normalize phone numbers | Frontend | High | Spaces, country prefix, and local Romanian number formats normalize to one searchable format. |
| CRM-22 | Build customer list and search | Frontend | High | User can search stored customers by name or phone without a network request. |
| CRM-23 | Build customer profile screen | Frontend | High | Profile shows customer details, status, last order, order history, previous calls, notes, and available AI score. |
| CRM-24 | Build order and parcel views | Frontend | Medium | Each order displays number, status, amount, date, and AWB/parcel information when available. |
| CRM-25 | Create post-call note flow | Frontend | High | Agent can save a call note locally; it is queued when the device is offline. |
| CRM-26 | Test local queries | Frontend | Medium | Tests cover database mapping, customer search, phone normalization, and migrations. |

### Epic D: Sync and Real-Time Updates

**Owner:** Backend, with Frontend integration  
**Goal:** Mobile and platform data remain consistent.

| Key | Jira story | Assignee | Priority | Acceptance criteria |
|---|---|---|---|---|
| CRM-30 | Implement full synchronization endpoint | Backend | High | First device sync returns tenant-scoped customers, recent orders, calls, and server timestamp. |
| CRM-31 | Implement delta synchronization endpoint | Backend | High | Later sync receives a timestamp and returns only changes and deleted IDs. |
| CRM-32 | Implement local sync engine | Frontend | High | App loads Isar data immediately, then runs initial/delta sync in the background. |
| CRM-33 | Implement outbox queue | Frontend | High | Offline notes and call activity are stored with retry count and sent automatically after reconnection. |
| CRM-34 | Implement batch sync API | Backend | High | `POST /sync/batch` processes a list of valid operations transactionally and returns success/failure per operation. |
| CRM-35 | Define conflict rule | Backend | Medium | Last-write-wins uses timestamps and is documented with an example. |
| CRM-36 | Add SignalR device hub | Backend | High | Authenticated devices join only their own device channel. |
| CRM-37 | Process real-time events | Frontend | High | Customer, order, parcel, notification, and call events update Isar and refresh the UI. |
| CRM-38 | Show connection status | Frontend | Medium | UI indicates connected, reconnecting, or offline; reconnect uses exponential backoff. |
| CRM-39 | Test tenant isolation in sync | Backend | High | Automated tests prove one company cannot obtain another company’s records or SignalR events. |

### Epic E: Notifications and Click-to-Call

**Owner:** Backend, with Frontend integration  
**Goal:** The platform can notify an agent and request a call.

| Key | Jira story | Assignee | Priority | Acceptance criteria |
|---|---|---|---|---|
| CRM-40 | Configure Firebase Cloud Messaging | Backend | High | Firebase projects and Android/iOS configuration are available; test message reaches a real device. |
| CRM-41 | Register device push token | Frontend + Backend | High | App sends token after pairing and again when FCM refreshes it. |
| CRM-42 | Implement notification preferences | Frontend | Medium | Agent can enable/disable normal categories; click-to-call remains enabled. |
| CRM-43 | Implement call trigger API | Backend | High | Authorized platform request selects the agent device and returns `websocket`, `fcm`, or `not_found`. |
| CRM-44 | Deliver foreground call trigger | Backend + Frontend | High | SignalR event contains client ID and phone number; app opens the relevant customer context. |
| CRM-45 | Deliver background call trigger | Backend + Frontend | High | FCM notification is shown when app is backgrounded; action opens the app and call flow. |
| CRM-46 | Launch native phone intent | Frontend | Medium | Agent can start `tel:` call from an explicit user action. |

### Epic F: Caller ID and Call Tracking

**Owner:** Frontend, with Lead review  
**Goal:** Identify known callers using local customer data and save call activity.

| Key | Jira story | Assignee | Priority | Acceptance criteria |
|---|---|---|---|---|
| CRM-50 | Research native caller-ID feasibility | Lead + Frontend | High | Short document lists supported Android APIs, iOS limitations, permissions, store-policy risks, and chosen implementation. |
| CRM-51 | Implement Android incoming-call detection | Frontend | Medium | On supported Android versions, detected number is normalized and searched locally. |
| CRM-52 | Build caller context view | Frontend | Medium | Known caller view shows name, status, latest order, latest note, and prior satisfaction score. |
| CRM-53 | Build unknown-caller view | Frontend | Low | Unknown number screen offers a route to create/select a customer. |
| CRM-54 | Track calls locally | Frontend | High | Completed/missed calls include customer, start/end, duration, and optional note; records enter sync outbox. |
| CRM-55 | Implement iOS-compatible caller approach | Frontend | Medium | Only CallKit/Call Directory capabilities permitted by iOS are implemented and documented. |

### Epic G: Dashboard, Reports, and Export

**Owner:** Frontend  
**Goal:** Agents can inspect performance without needing an active connection.

| Key | Jira story | Assignee | Priority | Acceptance criteria |
|---|---|---|---|---|
| CRM-60 | Implement period selector | Frontend | Medium | Today, week, month, and custom date ranges filter all dashboard data. |
| CRM-61 | Build summary metrics | Frontend | High | Dashboard calculates calls, total/average duration, unique customers, operator score, and customer satisfaction from local calls. |
| CRM-62 | Build charts | Frontend | Medium | Call trend, call-duration distribution, and contacted-customer-status distribution render correctly. |
| CRM-63 | Build customer report tab | Frontend | Medium | Per-customer page shows call count, duration, score trend, notes, and orders. |
| CRM-64 | Build attention rankings | Frontend | Low | Top customers by discussion time, lowest score, and call count are shown for selected period. |
| CRM-65 | Export report as PDF | Frontend | Medium | PDF includes agent, date range, metrics, and charts. |
| CRM-66 | Share exported report | Frontend | Low | Generated PDF opens the Android/iOS native share sheet. |

### Epic H: Settings, Language, and Accessibility

**Owner:** Lead, with Frontend support  
**Goal:** Store agent preferences locally and make the app usable for more people.

| Key | Jira story | Assignee | Priority | Acceptance criteria |
|---|---|---|---|---|
| CRM-70 | Implement theme settings | Lead | Medium | Light, dark, and system modes apply immediately and persist in local settings. |
| CRM-71 | Implement sync settings | Frontend | Medium | Agent can select sync interval, Wi-Fi-only mode, retention period, forced sync, and cache cleanup. |
| CRM-72 | Implement account/device screen | Lead | Medium | Screen shows agent, company, role, device ID, pairing date, and last successful synchronization. |
| CRM-73 | Add Romanian and English translations | Lead + Frontend | Medium | All visible strings are translatable and language choice persists. |
| CRM-74 | Add accessibility settings | Frontend | Low | Text size, reduced animation, and high contrast preferences are applied across the app. |

### Epic I: Optional AI Conversation Analysis

**Owner:** Backend  
**Goal:** Analyze calls only after the core application is complete and legal requirements are understood.

| Key | Jira story | Assignee | Priority | Acceptance criteria |
|---|---|---|---|---|
| CRM-80 | Define recording consent and privacy rules | Lead + Backend | High | Team documents consent text, data retention, access control, deletion process, and encryption requirements. |
| CRM-81 | Implement recording consent flow | Frontend | Medium | Agent must explicitly confirm consent before recording starts. |
| CRM-82 | Implement secure audio upload | Backend + Frontend | Medium | Audio is linked to tenant, agent, and call; upload can retry after network failure. |
| CRM-83 | Implement transcription provider | Backend | Medium | Backend can call one provider such as Whisper, Azure Speech, or Google Speech and save transcript. |
| CRM-84 | Implement analysis endpoint | Backend | Medium | API produces operator score, satisfaction score, summary, keywords, and recommended action. |
| CRM-85 | Display AI result | Frontend | Low | Authorized users can see transcript results in customer profile and reports. |

### Epic J: Testing, Documentation, and Presentation

**Owner:** Lead  
**Goal:** Make the project demonstrable and easy to evaluate.

| Key | Jira story | Assignee | Priority | Acceptance criteria |
|---|---|---|---|---|
| CRM-90 | Write end-to-end test checklist | Lead | High | Checklist covers pairing, sync, real-time update, offline note, reconnect, customer search, report, logout, and tenant protection. |
| CRM-91 | Prepare API deployment configuration | Backend | Medium | Secrets and connection strings are environment variables and not stored in Git. |
| CRM-92 | Prepare Android test build | Frontend | High | App installs on a real Android device with required permissions explained. |
| CRM-93 | Prepare iOS test build | Frontend | Medium | If Apple hardware/account is available, required entitlements and platform limitations are documented. |
| CRM-94 | Write technical documentation | Lead | High | README includes setup, architecture, ERD, API details, test accounts, role allocation, and known limitations. |
| CRM-95 | Prepare final presentation | All | High | Each student demonstrates their owned area and explains one technical decision and one limitation. |

## 5. Recommended Implementation Order

Complete the project in this order to avoid building UI that cannot yet receive data.

1. **Foundation:** CRM-1 through CRM-6.
2. **Security and pairing:** CRM-10 through CRM-17.
3. **Database and core customer UI:** CRM-20 through CRM-26.
4. **Synchronization:** CRM-30 through CRM-39.
5. **Notifications and click-to-call:** CRM-40 through CRM-46.
6. **Dashboard and settings:** CRM-60 through CRM-74.
7. **Caller ID feasibility and implementation:** CRM-50 through CRM-55.
8. **Optional AI:** CRM-80 through CRM-85.
9. **Release work:** CRM-90 through CRM-95.

## 6. Critical Technical Risks

These should be tracked as Jira risks from the beginning.

| Risk | Why it matters | Mitigation |
|---|---|---|
| iOS caller-ID restrictions | iOS does not allow the same overlay behavior available on Android. | Do a feasibility spike first; document a reduced iOS feature set. |
| Background automatic calls | Android and iOS may block automatic calls from background apps. | Use an actionable notification and explicit agent action where required. |
| Push delivery timing | FCM is not guaranteed to arrive within one second in every network condition. | Prefer SignalR in foreground and use FCM only as background fallback. |
| Audio recording legality | Recording calls without consent can be illegal. | Make the AI module optional, require explicit consent, and define retention rules. |
| Tenant data leakage | A missing tenant filter can expose another company’s data. | Derive tenant from authenticated server session, never trust `company_id` from mobile payload alone, and add automated isolation tests. |
| Offline synchronization conflicts | Mobile and server can modify the same item. | Use timestamps, last-write-wins rules, idempotent operation IDs, and visible sync error handling. |

## 7. Definition of Done for Any Story

A Jira story is complete only when all of these are true:

- The acceptance criteria are met on a local development environment.
- The code is reviewed by at least one other team member.
- Relevant automated tests or a documented manual test were added.
- Errors show understandable messages and do not expose secrets.
- Tenant-scoped data was considered for any backend endpoint or database query.
- The README or technical documentation is updated when setup, API, or behavior changes.
- The feature works with the project demo data.

## 8. Current Prototype Note

The existing Flutter and .NET code in this folder is a basic prototype only. It demonstrates screens and endpoint shapes, but it does not yet include production-ready authentication, database persistence, Isar storage, Firebase configuration, native caller-ID behavior, or AI integrations. Use this plan to turn the prototype into the actual assignment implementation.
