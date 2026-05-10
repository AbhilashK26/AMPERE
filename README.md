# AMPERE — Real-Time Energy Monitor (Flutter App)

Non-Intrusive Load Monitoring (NILM) mobile client.  
Reads raw power from a NodeMCU, reconstructs per-appliance loads via a Hugging Face inference endpoint, and persists everything to a Turso (LibSQL) cloud database.

---

## Quick Start

### 1. Install dependencies

```bash
cd flutter_app
flutter pub get
```

### 2. Generate Isar schema code

Isar uses code generation. Run this once (and again whenever you edit `isar_raw_reading.dart`):

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 3. Create the environment file

Copy the example and fill in your credentials:

### 5. Wire Isar into `main.dart`

After running build_runner (step 2), uncomment the `Isar.open()` call in `lib/main.dart` to activate the local queue.

### 6. Run the app

```bash
flutter run
```

---

## Folder Structure

```
flutter_app/
├── .env                          # Local secrets (git-ignored)
├── pubspec.yaml
├── merged_training_data.csv      # CSV used to derive mock appliance readings
│
└── lib/
    ├── main.dart                 # App entry — loads .env, opens Isar, starts app
    │
    ├── app/
    │   ├── app.dart              # MaterialApp.router root widget
    │   ├── router.dart           # GoRouter: all named routes
    │   └── theme.dart            # Dark theme tokens
    │
    ├── core/
    │   ├── constants/
    │   │   └── app_constants.dart        # Typed env-var accessors
    │   ├── database/
    │   │   └── turso_client.dart         # LibSQL client init (embedded replica)
    │   └── mock/
    │       ├── mock_raw_readings.dart    # 40 mock RawPowerReadings (branches 1-8)
    │       ├── mock_reconstructed_readings.dart  # 40 matching reconstructions
    │       ├── mock_merged_readings.dart # Zipped merged list
    │       └── mock_seeder.dart          # Safe one-time Turso seed
    │
    ├── domain/                   # Pure Dart — no Flutter, no packages
    │   ├── entities/
    │   │   ├── raw_power_reading.dart         # NodeMCU sample
    │   │   ├── reconstructed_power_reading.dart  # HF API result
    │   │   ├── merged_power_reading.dart      # raw + reconstructed combined
    │   │   ├── appliance.dart                 # Appliance display model
    │   │   └── alert_item.dart                # Alert / notification model
    │   └── repositories/
    │       └── power_reading_repository.dart  # Abstract interface
    │
    ├── features/
    │   ├── power_monitoring/
    │   │   ├── data/
    │   │   │   ├── datasources/
    │   │   │   │   ├── nodemcu_datasource.dart          # GET /data or mock cycle
    │   │   │   │   ├── hf_reconstruction_api.dart       # POST /reconstruct
    │   │   │   │   ├── local_power_queue_datasource.dart  # Isar queue (pending→synced)
    │   │   │   │   └── turso_power_datasource.dart      # LibSQL cloud write
    │   │   │   ├── models/
    │   │   │   │   └── isar_raw_reading.dart            # Isar-annotated model
    │   │   │   └── repositories/
    │   │   │       └── power_reading_repository_impl.dart  # Orchestrates all sources
    │   │   └── presentation/
    │   │       ├── controllers/
    │   │       │   ├── power_dashboard_controller.dart  # Riverpod StateNotifier
    │   │       │   └── dashboard_state.dart             # Immutable UI state
    │   │       ├── screens/
    │   │       │   └── dashboard_screen.dart            # Main dashboard
    │   │       └── widgets/
    │   │           ├── circular_gauge.dart              # Current-draw ring
    │   │           ├── appliance_card.dart              # Per-appliance tile
    │   │           ├── live_telemetry_chart.dart        # Raw vs AI-dense chart
    │   │           ├── energy_summary_card.dart
    │   │           └── power_chart.dart
    │   │
    │   ├── analytics/
    │   │   └── presentation/screens/
    │   │       └── analytics_screen.dart     # Period charts + appliance breakdown
    │   │
    │   ├── alerts/
    │   │   └── presentation/screens/
    │   │       └── alerts_screen.dart        # Actionable alert list
    │   │
    │   ├── appliance_detail/
    │   │   └── presentation/screens/
    │   │       └── appliance_detail_screen.dart  # Per-device telemetry + events
    │   │
    │   ├── onboarding/
    │   │   └── presentation/screens/
    │   │       └── splash_screen.dart
    │   │
    │   └── settings/
    │       └── presentation/screens/
    │           └── settings_screen.dart
    │
    └── shared/
        └── widgets/
            └── ampere_bottom_nav.dart   # Persistent bottom navigation bar
```

---

## Data Flow

```
NodeMCU (HTTP GET /data)
        │
        ▼
nodemcu_datasource.dart          ← mock fallback if NODEMCU_IP unset
        │  RawPowerReading
        ▼
local_power_queue_datasource.dart  (Isar — status: pending)
        │
        ▼  background sync
hf_reconstruction_api.dart         POST /reconstruct
        │  ReconstructedPowerReading
        ▼
turso_power_datasource.dart        INSERT into power_readings (LibSQL/Turso)
        │
        ▼
MergedPowerReading                 raw + reconstructed zipped → UI
        │
        ▼
Riverpod (power_dashboard_controller)  →  DashboardState  →  UI screens
```

**Retry logic:** Isar queue tracks `SyncStatus` (pending → processing → synced / failedRetryable / failedPermanent). Failed items retry with exponential backoff (`2^n` seconds, max 60 s, up to 5 attempts).

---

## Appliance → Branch Mapping

| Branch | Appliance         | Typical Draw |
|--------|-------------------|-------------|
| 1      | Living Room (TV + standby) | 300–320 W |
| 2      | Kitchen (Refrigerator)     | 430–1840 W |
| 3      | AC / HVAC                  | 1655–1680 W |
| 4      | Water Heater               | 0 / 2850 W |
| 5      | Washing Machine (CSV)      | 405–2337 W |
| 6      | Electric Iron (CSV)        | 150–2001 W |
| 7      | LED TV circuit (CSV)       | 11–128 W   |
| 8      | CFL Lamp bank (CSV)        | 8–30 W     |

---
