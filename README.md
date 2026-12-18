# Fieldnote — Field Visit Tracker

Fieldnote is an offline-first Flutter app for field agents to record shop visits quickly, review today's activity, and keep every visit on the device until it can be synchronized.

## Features

- Two main screens: **Today's Visits** and **Log a Visit**.
- Required shop name and outcome; optional visit notes.
- Local date/time, UUID, outcome, notes, and sync metadata stored in SQLite.
- Connectivity indicator in the header and per-visit sync status.
- Manual retry for failed visits and a retry-all action for queued visits.
- Local-first save: upload work starts only after SQLite confirms the record is saved.

## Technology

- Flutter and Dart
- Provider for UI state
- SQLite through `sqflite`
- Dio-shaped fake API boundary for the demo
- `connectivity_plus` for network-interface changes
- `uuid` for stable visit identifiers and `intl` for date/time formatting

## Architecture

```text
Screens → VisitProvider → VisitRepository → VisitDatabase → SQLite
                         └→ SyncService → FakeApiService
                                        └→ ConnectivityService
```

- **Screens/widgets** render the two workflows and send user actions to the provider.
- **VisitProvider** owns the current day's list, loading/error state, connectivity display, and refresh actions.
- **VisitRepository** is the persistence boundary for creating, querying, and updating visits.
- **VisitDatabase** creates `field_visit.db` and its `visits` table and indexes.
- **SyncService** moves records through pending, syncing, synced, and failed states, and prevents duplicate in-flight uploads for the same UUID.
- **FakeApiService** simulates latency and intermittent server failures. Replace this class with a real Dio endpoint when a backend exists.
- **ConnectivityService** reports the active network transport. Wi-Fi/Ethernet are displayed as “Strong connection” and mobile data as “Weak connection”; these labels are transport-based estimates, not measured signal strength. Network availability does not guarantee that a server is reachable.

## Local data and synchronization

The `visits` table stores `id`, `shop_name`, `outcome`, `note`, `created_at`, `sync_status`, `retry_count`, `last_sync_attempt`, `synced_at`, and `last_error`. Timestamps are stored in UTC and displayed in local time. Today's query uses local midnight boundaries converted to UTC.

New records are inserted as `pending` before any upload attempt. The UUID remains unchanged on retries and can serve as a server-side idempotency key. Successful uploads update the existing row; failures keep the row locally and record the error. Failed retries use exponential delays of 2, 4, 8, 16, then at most 30 seconds. A visit left in `syncing` by an app shutdown is returned to the pending queue at startup.

Automatic retries are triggered when connectivity returns while the app is open. Manual retry and retry-all are also available. The demo does not schedule background jobs and does not contact a real server.

## Run

Install Flutter 3.35 or later, then run:

```sh
flutter pub get
flutter run
```

Android and iOS runner scaffolding is included. Android can be built with `flutter build apk --debug`. iOS builds require macOS and Xcode.

## Verify

```sh
flutter analyze
flutter test
```

Tests cover visit serialization, SQLite repository ordering and interrupted-sync recovery, offline queuing, failed upload followed by a successful retry using the same ID, concurrent duplicate prevention, and sync-status badge rendering.

## Limitations and Future Improvements

### Current Limitations

- **Network reliability:** Device connectivity indicates whether a network interface is available, not whether the internet or remote API is reachable. The application relies on actual API responses to determine synchronization success.
- **Background synchronization:** Sync operations currently run while the application is active. Pending visits remain persisted locally if the app is closed, but automatic background synchronization is not configured.
- **Retry strategy:** Failed visits can be retried, but synchronization is not yet backed by a persistent background job scheduler. Retry behaviour may therefore be interrupted when the application is terminated.

### Next Steps

1. **Production API integration:** Replace the simulated service with a real backend supporting idempotency keys, server-side validation, and reliable response handling.
2. **Background task scheduling:** Introduce Android WorkManager to schedule synchronization of pending visits, including after the application is closed, subject to Android background execution constraints.
3. **Add Calender Widget:** To Introduce checking the activities of past visits.
4. **Expanded test coverage:** Add widget and integration tests for form validation, visit creation, status updates, retry interactions, offline scenarios, and application restart behaviour.