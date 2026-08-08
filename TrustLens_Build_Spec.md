# TrustLens — Build Specification
**AI-Driven Customer Risk Profiling for Digital Onboarding**
Track 2 (Sponsored by Mobilink) — Kifayat ki Rah, AISeekho Builders Day Islamabad 2026

---

## 0. Prerequisites (MUST BE DONE MANUALLY BEFORE STARTING — Antigravity cannot do these)

These require browser login and cannot be automated by the coding agent. Complete all of these first.

- [ ] Create Supabase project at supabase.com
- [ ] Copy `Project URL` (Settings → API) — format: `https://xxxxx.supabase.co`
- [ ] Copy `anon public` key (Settings → API)
- [ ] Create Gemini API key at aistudio.google.com
- [ ] Test the Gemini key works by running one prompt directly in AI Studio's playground
- [ ] Toggle OFF Row Level Security (RLS) on the `applications` table in Supabase (after table is created — see Step 1 below) for demo speed. Note in README this is a known limitation, not production-ready.

Once these values are in hand, everything below can be executed.

---

## 1. Project Context (for Antigravity's understanding)

- This is a hackathon build with a ~5 hour window, one demo run, single device.
- The goal is a working Flutter APK, not a production system.
- Speed and demo reliability outrank code elegance. Favor simple, working solutions over abstracted/scalable ones.
- Persistence is required (Supabase) so the app survives a crash/restart during rehearsal, but no auth system is needed — this is an internal demo tool, not a real banking app.

---

## 2. Tech Stack

| Layer | Tool |
|---|---|
| Mobile app | Flutter |
| State management | `provider` (ChangeNotifier) |
| HTTP client | `dio` |
| Database | Supabase (Postgres) via `supabase_flutter` |
| AI reasoning | Gemini (`google_generative_ai`), model: `gemini-2.0-flash` |
| Charts | `fl_chart` |
| Icons | `lucide_icons` |
| Env management | `flutter_dotenv` |
| UI design reference | Google Stitch (design screens separately, translate to Flutter — see Step 3) |

---

## 3. Supabase Table Schema

Table name: `applications`

| Column | Type | Notes |
|---|---|---|
| id | uuid | primary key, default `gen_random_uuid()` |
| created_at | timestamptz | default `now()` |
| name | text | |
| cnic | text | |
| income | numeric | monthly declared income (PKR) |
| employment_type | text | salaried / self_employed / unemployed / student |
| purpose | text | receiving_payments / savings / business / personal |
| expected_volume | numeric | expected monthly transaction volume (PKR) |
| city | text | |
| risk_level | text | Low / Medium / High — nullable until Gemini responds |
| confidence_score | numeric | nullable |
| reasoning | text | nullable |
| edd_recommended | boolean | default false |
| status | text | default `pending` — pending / approved / rejected / escalated |

RLS: OFF for this demo.

---

## 4. Directory Structure

```
/lib
  /models
    applicant_model.dart
  /services
    gemini_risk_service.dart
    supabase_service.dart
    cnic_validator.dart
  /providers
    onboarding_provider.dart
  /screens
    onboarding_screen.dart
    officer_dashboard_screen.dart
    case_review_modal.dart
  /widgets
    risk_badge.dart
    risk_distribution_chart.dart
  app_theme.dart
  main.dart
.env
.gitignore
```

---

## 5. Step-by-Step Build Plan

### Step 1: Environment Setup & Project Scaffolding

- Run `flutter create trustlens`
- Add to `pubspec.yaml`:
  ```yaml
  dependencies:
    flutter:
      sdk: flutter
    google_generative_ai: ^latest
    supabase_flutter: ^latest
    provider: ^latest
    dio: ^latest
    lucide_icons: ^latest
    flutter_dotenv: ^latest
    fl_chart: ^latest
  ```
- Run `flutter pub get`
- Create `.env` file with:
  ```
  GEMINI_API_KEY=<paste value>
  SUPABASE_URL=<paste value>
  SUPABASE_ANON_KEY=<paste value>
  ```
- **Add `.env` to `.gitignore` immediately, before first commit.**
- Create directory structure as listed in Section 4.
- Build `app_theme.dart`: Material Design 3, primary color Pakistani Green (`#01411C`), background off-white/white, risk accent colors: Low = green, Medium = amber, High = red.
- Set up top-level navigation: a simple bottom nav or button toggle between "Customer Onboarding" and "Compliance Dashboard" screens.
- Initialize Supabase in `main.dart` using values from `.env` (via `flutter_dotenv`).

**Checkpoint:** App builds and runs with a blank home screen showing both nav destinations, no errors.

---

### Step 2: Data Model, Validation & Gemini Integration

**`applicant_model.dart`**
- Fields matching the Supabase table exactly: `id`, `name`, `cnic`, `income`, `employmentType`, `purpose`, `expectedVolume`, `city`, `riskLevel`, `confidenceScore`, `reasoning`, `eddRecommended`, `status`, `createdAt`
- Include `fromJson` / `toJson` methods matching Supabase's snake_case column names.

**`cnic_validator.dart`**
- RegEx: `^\d{5}-\d{7}-\d{1}$`
- Simple validator function returning bool + error message for form use.

**`supabase_service.dart`**
- `insertApplication(ApplicantModel)` → inserts row, returns generated id
- `updateApplicationRisk(id, riskLevel, confidenceScore, reasoning, eddRecommended)` → updates row after Gemini responds
- `updateApplicationStatus(id, status)` → for officer approve/reject/escalate actions
- `fetchAllApplications()` → returns list of all applications, used to hydrate provider on app start
- Wrap every call in try-catch. On failure, do not crash — return null/throw a custom exception the provider can catch and handle gracefully (e.g., queue for retry, show "sync pending" state).

**`gemini_risk_service.dart`**
- Function `assessRisk(ApplicantModel)` → calls `gemini-2.0-flash` with the prompt below → parses JSON response → returns a result object with `riskLevel`, `confidenceScore`, `reasoning`, `eddRecommended`

**CRITICAL — Gemini prompt specification (this is the core differentiator, follow exactly):**

```
You are a compliance risk analyst for a digital wallet onboarding system in Pakistan.

Analyze the following applicant information as a WHOLE, not as isolated fields:
- Name: {name}
- Employment Type: {employmentType}
- Declared Monthly Income (PKR): {income}
- Expected Monthly Transaction Volume (PKR): {expectedVolume}
- Purpose of Account: {purpose}
- City: {city}

IMPORTANT REASONING RULES:
1. Distinguish between signals that are UNUSUAL BUT PLAUSIBLE versus signals that are
   UNUSUAL AND INCONSISTENT.
   - Example of plausible: a self-employed shopkeeper with modest declared income and a
     transaction volume consistent with a small retail business. This should NOT be
     automatically flagged High risk. Informal and cash-based income is common and
     legitimate in Pakistan's economy.
   - Example of inconsistent: declared income does not plausibly support the expected
     transaction volume (e.g., income of 15,000 PKR with expected volume of 2,000,000 PKR),
     or purpose of account contradicts employment type and expected behavior.
2. Do not default to High risk purely because income is informal, low, or self-employed.
3. Your reasoning must reference the SPECIFIC field values from this applicant, not a
   generic template sentence. Do not reuse the same explanation across different applicants.
4. If signals are genuinely ambiguous or insufficient to confidently classify, say so
   explicitly rather than forcing a confident bucket.

Return ONLY valid JSON, no markdown formatting, no preamble, in this exact schema:
{
  "riskLevel": "Low" | "Medium" | "High",
  "confidenceScore": <number 0-100>,
  "reasoning": "<specific, field-referencing explanation, 2-3 sentences>",
  "eddRecommended": <true if riskLevel is High, false otherwise>
}
```

**Offline/error fallback logic:**
Build a fallback function used only if the Gemini API call fails (network issue, timeout, quota). Do NOT return one static response for every applicant. Implement simple rule-based fallback tiers based on the ratio of `expectedVolume` to `income`:
- ratio > 20 → fallback High, with reasoning referencing the specific income/volume mismatch
- ratio between 5–20 → fallback Medium
- ratio < 5 → fallback Low
Always include a note in the fallback reasoning string that this was a fallback assessment (e.g., "Assessed via fallback logic due to connectivity issue" — useful for demo transparency, judges will respect the honesty).

**`onboarding_provider.dart`** (ChangeNotifier)
- On init: call `fetchAllApplications()`, populate local list, `notifyListeners()`
- `submitApplication(ApplicantModel)`: insert to Supabase → call Gemini service → update Supabase with result → update local list → `notifyListeners()`
- `updateStatus(id, newStatus)`: update Supabase → update local list → `notifyListeners()`
- Expose computed getters: `pendingApplications`, `eddQueue` (filter: `riskLevel == High && status == pending`), `riskDistribution` (counts per Low/Medium/High for the chart)

**Checkpoint (mandatory — do not proceed to Step 3 until this passes):**
Test with these 4 profiles directly against `gemini_risk_service.dart` (can be a simple debug print, doesn't need UI yet):

1. **Kamran-type:** self-employed, income 40,000 PKR, expected volume 150,000 PKR, purpose = receiving_payments → expect Low or Medium, reasoning should explicitly note this is consistent with small retail activity
2. **Clearly legit:** salaried, income 80,000 PKR, expected volume 60,000 PKR, purpose = personal → expect Low
3. **Clearly inconsistent:** unemployed, income 10,000 PKR, expected volume 3,000,000 PKR, purpose = business → expect High
4. **Ambiguous:** self-employed, income 50,000 PKR, expected volume 400,000 PKR, purpose = business → expect Medium, reasoning should acknowledge some uncertainty

If any of these produce generic, non-field-specific, or clearly wrong-direction reasoning, revise the prompt before proceeding. This is the single most important quality gate in the whole build.

---

### Step 3: UI Screens

**Before building in Flutter:** design both screens in Google Stitch first, export the designs (this is a required checkpoint deliverable — screenshots or Stitch links must be included in the final submission/repo). Then translate the design intent into Flutter widgets below.

**`onboarding_screen.dart`** (Applicant Onboarding)
- Form fields: Name, CNIC (with live validation using `cnic_validator.dart`), Employment Type (dropdown), Declared Income (numeric input, PKR formatted), Expected Transaction Volume (numeric input, PKR formatted), Purpose of Account (dropdown), City (text input)
- Submit button → calls `provider.submitApplication()`
- Loading state while awaiting Gemini response (spinner + "Evaluating application..." text)
- On success: simple confirmation screen ("Application received — under review")
- Wrap form in `SingleChildScrollView` to avoid overflow on smaller screens

**`officer_dashboard_screen.dart`** (Compliance Officer Dashboard)
- Top summary cards: total applications, risk distribution (`fl_chart` pie or bar chart via `riskDistributionChart` widget), EDD queue count
- List/EDD Queue section: shows only High-risk, pending-status applications, each as a card with name, risk badge (`risk_badge.dart` — color coded Low/Medium/High), confidence score, tap to open `case_review_modal.dart`
- Also show a secondary list of all applications (Low/Medium included) for completeness, but EDD queue is the primary focus

**`case_review_modal.dart`** (Case Review)
- Full applicant details
- Gemini's reasoning text, displayed prominently and legibly (this is your key differentiator — make sure it's not truncated or hidden in a tooltip)
- Three action buttons: Approve / Reject / Escalate → each calls `provider.updateStatus(id, newStatus)`, closes modal, dashboard refreshes automatically via `notifyListeners()`

**State sync check:** confirm that after any officer action, the dashboard summary cards and chart update immediately without needing a manual refresh or app restart. This satisfies the "show impact / before-after" requirement.

---

### Step 4: Polish, Error Audit & APK Build

- Wrap all scrollable screens in `SingleChildScrollView` to eliminate `RenderFlex overflowed` warnings
- Audit all import paths, resolve all Dart analyzer warnings/errors — target zero errors
- Test the full flow end-to-end at least twice with all 4 test profiles from Step 2, plus a live UI walkthrough (form → dashboard → case review → action → dashboard update)
- Test the offline fallback path deliberately: turn off wifi/data mid-submission, confirm the app doesn't crash and returns a sensible fallback risk assessment
- Run `flutter build apk --release`
- Confirm output at `build/app/outputs/flutter-apk/app-release.apk`
- Install the APK on a physical test device (not just emulator) and run through the full demo flow once before the actual pitch

---

## 6. Deliverables Checklist (do not submit without all of these)

- [ ] Working APK (mobile-first) — tested on physical device
- [ ] GitHub repository — `.env` excluded, README included
- [ ] Visual architecture diagram (Excalidraw or draw.io, exported as image/PDF) — showing: onboarding input → Supabase storage → Gemini risk-profiling logic → decision/flagging → EDD routing → dashboard output
- [ ] Stitch-designed UI/UX screens (exported, included in repo or submission)
- [ ] Pitch deck
- [ ] Demo video (3–5 minutes)
- [ ] LinkedIn post — tag GDG Islamabad, NIC Islamabad, Mobilink; hashtags #AISeekhoBuildersDay2026 #GDG #NIC #IndependenceDayHackathon
- [ ] README including:
  - Assumptions made
  - How AI Studio and Stitch were used
  - What's mocked vs real (be explicit: no real CNIC verification, no real transaction history, RLS disabled, single-device demo, LLM-based reasoning as a stand-in for a trained ML model)
  - Research basis, 1-2 lines each, citing:
    - MDPI (2024) explainable AI credit risk study, Pakistani nonfinancial enterprises: https://www.mdpi.com/2227-9091/12/10/164
    - CMSR Journal (2025) AI-enhanced credit scoring for financial inclusion in Pakistan: https://cmsrjournal.com/index.php/Journal/article/view/523
  - Note on real-world precedent: this demo mirrors the explainable, alternative-data risk-scoring approach used in production by companies like MNT-Halan and EarlySalary, simplified for hackathon scope (LLM reasoning instead of a trained model, no live regulatory audit trail).

---

## 7. Explicitly Out of Scope — do not build these even if suggested mid-session

- Real CNIC/government ID verification
- Real transaction history integration
- Multi-language support
- User login/authentication system
- Real SMS/notification delivery
- Any trained ML model (this is LLM-prompt-based reasoning by design, not a gap to fix)
- Multi-device real-time sync (single-device demo only, per current plan)

---

## 8. Known Limitations (state these honestly if asked by judges)

- RLS is disabled on Supabase for demo speed — not production-appropriate
- Gemini API key is bundled in the client app — acceptable for a hackathon demo, not for production (would require a backend proxy)
- Risk assessment uses single-shot LLM reasoning per application, not a trained/audited model with fairness monitoring — this demonstrates the reasoning pattern, not a production-grade fairness-tested system
- No persistence testing at scale — built and tested for a small number of demo applications, not production volume
