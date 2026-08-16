# HabotConnect – LSA Verification Flutter Assignment

**Candidate:** Arunima Das  
**Role:** Flutter Mobile App Developer – Digivir / HabotConnect  
**Submission Deadline:** 17-Aug-2026

---

## What This Is

A focused Flutter implementation of the **LSA Onboarding Gate** — a secure, stateless profile verification screen that demonstrates:

- Figma-accurate UI with modular "Byt" atomic components
- Fail-closed security gate (invalid data never reaches the API)
- Data lineage validation via `predecessor_id`
- Per-request metadata injection (`x-trace-id` UUID, `x-logic-hash` SHA-256)
- UI friction tracking on the consent code field (>5 second stall detection)

---

## Setup

**Requirements:** Flutter 3.x, Dart 3.x

```bash
git clone https://github.com/tatseek/Habot.git
cd Habot
flutter pub get
flutter run
```

---

## Architecture

```
Presentation (StatelessWidget UI)
       ↓
VerificationController (orchestrator)
       ↓
VerificationValidator (domain rules)
       ↓
FailClosedGuard (security gate) ← throws on invalid, stops execution
       ↓
MetadataGenerator (trace_id + logic_hash)
       ↓
VerificationApiService (HTTP POST with metadata headers)

FrictionTrackingService (independent, monitors parent_consent_code field)
```

### Byt Component Boundaries

| Component | File | Responsibility |
|---|---|---|
| `ProfileHeader` | `widgets/profile_header.dart` | Title + subtitle display |
| `VerificationField` | `widgets/verification_field.dart` | Reusable labeled input atom |
| `StatusBanner` | `widgets/status_banner.dart` | Real-time system state display |
| `SubmitButton` | `widgets/submit_button.dart` | Submit action with locked/loading states |

---

## API Contract

**Endpoint:** `POST https://api.habotconnect.com/v1/compliance/verify`

**Headers:**
```
Content-Type: application/json
x-trace-id: <UUID v4 per request>
x-logic-hash: <SHA-256 of canonical payload>
```

**Body:**
```json
{
  "predecessor_id": "PRED-9982-XYZ",
  "lsa_id": "LSA-7049",
  "parent_consent_code": "PCC-2026-9901",
  "timestamp_utc": "2026-08-07T11:30:00Z"
}
```

**logic_hash canonical input:** `{predecessor_id}|{lsa_id}|{parent_consent_code}|{timestamp_utc}`

---

## Three Demo Scenarios

| # | Setup | Expected Outcome |
|---|---|---|
| **Case 1** | Fill `parent_consent_code = PCC-2026-9901`, tap Verify & Submit | API called, banner shows **Success** |
| **Case 2** | Tap "Case 2: Remove Lineage" (clears predecessor_id), tap Submit | `LineageException` thrown, banner shows **Quarantined (Fail-Closed)**, no API call |
| **Case 3** | Leave `parent_consent_code` empty or enter `WRONG-FORMAT`, tap Submit | `FailClosedException` thrown, banner shows **Quarantined (Fail-Closed)**, no API call |

---

## Friction Tracking

Focus the **Parent Consent Code** field and do not type for >5 seconds.

Console output:
```
[UI_FRICTION_LOG] Timestamp: 2026-08-07T11:31:05Z | Field: parent_consent_code | Hesitation Duration: 5.2s
```

A SnackBar also appears in the UI during demo.

---

## Running Tests

```bash
flutter test
```

Test coverage:
- `test/validators/` — all 3 validation cases (valid, missing lineage, fail-closed fields)
- `test/security/` — FailClosedGuard throws correct exception types, API never called on invalid data
- `test/api/` — MetadataGenerator produces valid UUID, valid SHA-256, unique trace IDs per request

---

## Project Structure

```
lib/
├── main.dart
├── app/app.dart
├── core/
│   ├── constants/          # API + app constants
│   ├── errors/             # Custom exceptions (LineageException, etc.)
│   ├── security/           # MetadataGenerator, FailClosedGuard
│   └── utils/              # HashUtils (SHA-256)
├── features/lsa_verification/
│   ├── data/               # VerificationRequest model, VerificationApiService
│   ├── domain/             # VerificationData entity, VerificationValidator
│   └── presentation/       # Screen, widgets, controller
└── services/
    └── friction_tracking_service.dart
```
