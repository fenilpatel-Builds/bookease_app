# BookEase — Clinic & Dental OPD Manager

An offline-first **Flutter** clinic and dental practice management app built for fast front-desk operations, clinical charting, billing, and patient follow-ups.

## Features

### Front Desk & OPD Queue
- **Live OPD Token Queue:** Auto-incremented tokens per doctor, per day.
- **2-Tap Fast Walk-in:** Quick bottom sheet (`Name + Phone + Doctor`) to issue a token immediately from the top bar.
- **One-Tap Status Flow:** Move patients through `Check In` → `Start Visit` → `Complete` directly on appointment cards.
- **AM / PM Scheduling:** Doctor-wise shifts, break windows, leave dates, weekly closed days, and recurring multi-session bookings.
- **Patient Autocomplete:** Suggests existing patients while booking to avoid duplicate records.

### Clinical & Dental Tools
- **Color-Coded Dental Chart (Odontogram):** Tappable FDI numbering (`11–48`) with legend for `Caries`, `RCT`, `Crown`, `Filling`, `Missing`, and `Extraction`.
- **Vitals Recording:** Capture BP, Pulse, Temperature, SpO₂, and Weight.
- **Digital Prescription (Rx) PDF:** Add medicines with dosage (`1-0-1`), duration, meal timing, and post-care advice, then share as a PDF.

### Billing, Reports & Retention
- **Billing Receipt / Invoice PDF:** Supports Cash, UPI, Card, and Insurance payment modes, discounts, partial payments, balance due, and optional GST/registration number.
- **6-Month Recall & Follow-Up Tracker:** Track overdue and upcoming dental scaling or chronic follow-ups with one-tap WhatsApp reminders and rebooking.
- **Petty Cash & Expenses Ledger:** Track consumables, lab fees, rent, salaries, and net profit alongside collected revenue.
- **CSV Export & Reports:** Filter by Today, Week, Month, or All and export OPD reports as CSV.
- **Dual No-Show Reminders:** Local notifications scheduled 24h and 2h before visits, plus one-tap WhatsApp and Call deep-links and optional webhook integration.

### Security, Localization & UX
- **4-Digit Admin PIN Lock:** Guards Reports, Expenses, and Clear Data (default PIN: `1234`).
- **3 Languages:** English, ગુજરાતી (Gujarati), and हिन्दी (Hindi).
- **Light & Dark Mode:** Material 3 theming with smooth tab transitions and an animated splash screen.
- **Local Backup & Restore:** Export and restore clinic data as `.json` files.
- **Demo & Reset:** One-tap sample clinic data loading for quick showcases.

## Tech Stack
- **Framework:** Flutter (Android, iOS, Web)
- **Persistence & Backup:** `shared_preferences`, `path_provider`, `file_picker`, `share_plus`
- **Documents & Printing:** `pdf`, `printing`
- **Notifications & Actions:** `flutter_local_notifications`, `timezone`, `url_launcher`, `http`
- **UI & Branding:** `intl`, `table_calendar`, `flutter_launcher_icons`, `flutter_native_splash`

## Getting Started

```bash
git clone [https://github.com/fenilpatel-Builds/bookease_app.git](https://github.com/fenilpatel-Builds/bookease_app.git)
cd bookease_app
flutter pub get
flutter run# bookease_app
