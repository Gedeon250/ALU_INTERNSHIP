# ALU Internships

A Flutter mobile app connecting ALU students with student-led startups for internships and
opportunities — built for the Formative Assignment 2 final project.

## What's included

- **Auth & onboarding**: role selection (student/startup), email/password auth, onboarding carousel
- **Discover feed**: live Firestore search + category filters, verified-startup badges, Startup Founders showcase
- **Home**: application stats, skill-based recommendations, saved/bookmarked opportunities
- **Opportunity detail**: full role overview, required skills, startup mission
- **Apply flow**: pulls the student's CV/portfolio link from their profile; blocks applying with no CV; blocks a duplicate application to the same posting
- **Applications tracker**: live status timeline (Applied → Under Review → Interviewing → Accepted/Rejected), driven end-to-end by the startup's own review screen (not decorative)
- **In-app notifications**: unread-badged bell + notification feed + live toast the moment a startup changes an application's status, while staying on the free Firebase Spark plan (no Cloud Functions/FCM required)
- **Profile**: bio, skills, CV link, portfolio/GitHub/LinkedIn links, profile photo
- **Settings**: dark mode (persisted via `shared_preferences`), password reset, help/privacy info, logout
- **Startup onboarding**: signup walks a new startup straight into a required "Set up your startup" profile step (name/sector/location) before they can post
- **Startup dashboard**: post/close/delete opportunities, view and page through all applicants per posting
- **Applicant review**: tap an applicant to see their CV/portfolio links (tap to open) and cover note, and move them through Under Review → Interviewing → Accepted/Rejected
- **Admin dashboard**: role-gated "Pending Startups" queue to approve/reject a startup's verification request from inside the app — not a manual Firestore edit
- **Custom branding**: app icon + native splash screen (Android/iOS/web) matching the app's navy/red palette
- **Dark mode**: audited app-wide — theme-aware card/border/text colors throughout, not just a toggle that half-works
- **State management**: `provider` package throughout
- **Backend**: Firebase Auth, Cloud Firestore (Storage intentionally unused — see below)

## Why there's no file upload

This project deliberately stays on Firebase's free **Spark** plan. Firebase Storage requires the
paid **Blaze** plan even to enable it (a 2024 policy change), so CVs, portfolios, and logos are
**link fields** (paste a Google Drive/Dropbox share URL) instead of uploaded files — same UX
pattern as the GitHub/LinkedIn fields. Profile photo and startup logo upload code still exists in
`StorageService` for a future Blaze upgrade, but isn't reachable from any current screen.

## Project structure

```
lib/
  core/theme/        # Colors, text styles, ThemeData (light + dark, both theme-aware)
  models/             # UserProfile, Opportunity, Startup, JobApplication
  services/           # AuthService, FirestoreService, StorageService — all Firebase calls live here
  providers/           # ChangeNotifier classes screens actually talk to
  screens/
    splash/ onboarding/ auth/
    home/ discover/ applications/ notifications/ profile/
    startup/            # dashboard, post/edit-profile, applicant review
    admin/               # startup verification queue
    main_shell.dart     # Bottom nav container, role-based (student/startup/admin)
  widgets/             # Reusable UI: OpportunityCard, SkillChip, EmptyState, shimmer loaders
  main.dart
firestore.rules         # Security rules — role-gated (see below)
firestore.indexes.json  # Composite indexes the app's queries require
storage.rules           # Written for when Storage/Blaze gets enabled later
```

## Setup — from scratch in VS Code or GitHub Codespaces

### 1. Install Flutter (skip if already installed)
```bash
git clone https://github.com/flutter/flutter.git -b stable ~/flutter
export PATH="$PATH:~/flutter/bin"
flutter doctor
```

### 2. Get project dependencies
```bash
cd alu_internships
flutter pub get
```

### 3. Create a Firebase project
1. Go to https://console.firebase.google.com → **Add project**
2. Inside the project, enable:
   - **Authentication** → Sign-in method → Email/Password
   - **Firestore Database** → Create database, then deploy `firestore.rules` and `firestore.indexes.json` below
   - Storage is **not** required (see "Why there's no file upload" above) unless you upgrade to Blaze later for profile photos/logos

### 4. Connect this project to Firebase (generates `firebase_options.dart` for real)
```bash
npm install -g firebase-tools
firebase login

dart pub global activate flutterfire_cli
flutterfire configure
```
Pick your Firebase project, then select Android/iOS/Web as needed. This **overwrites**
`lib/firebase_options.dart` with your real project's config.

### 5. Deploy Firestore security rules and indexes
```bash
firebase deploy --only firestore:rules,firestore:indexes
```

### 6. Create your first admin account
Admin accounts can't be self-registered (by design — see Security below). Sign up a normal
account through the app, then in Firestore Console change that user's `users/{uid}.role` field
from `"student"`/`"startup"` to `"admin"`. Logging in with that account now shows the startup
verification queue as the Home tab.

### 7. Run the app
```bash
flutter run
```
Run on an emulator or physical device — this assignment requires the app to run natively,
not just in a browser.

## Firestore schema (for your technical report)

```
users/{uid}
  name, email, photoUrl, role ("student" | "startup" | "admin"), bio,
  skills: [string], cvUrl, portfolioUrl, linkedinUrl, githubUrl,
  major, yearOfStudy, startupId, onboardingComplete, createdAt

  users/{uid}/saved/{opportunityId}   -> savedAt   (bookmarks subcollection)

startups/{startupId}
  ownerUid, name, description, sector, location, logoUrl, coverImageUrl,
  website, status ("pending" | "verified" | "rejected"), createdAt

opportunities/{opportunityId}
  startupId, startupName, startupLogoUrl, startupVerified, title, description,
  category, skillsNeeded: [string], workMode, location, duration, isPaid,
  slotsAvailable, deadline, createdAt, isActive

applications/{applicationId}
  opportunityId, opportunityTitle, startupId, startupName, studentUid,
  studentName, studentPhotoUrl, studentCvUrl, studentPortfolioUrl, coverNote,
  status ("applied" | "underReview" | "interviewing" | "accepted" | "rejected"),
  appliedAt, updatedAt
```

**Why this shape:** opportunities denormalize `startupName`/`startupLogoUrl` so the Discover
feed can render cards without a second read per item. Applications similarly denormalize the
student's CV/portfolio at time of application, so a startup always sees exactly what the
student had on file when they applied — even if the student updates their profile afterward.
`opportunity.startupVerified` is captured at posting time from the startup's live verification
status, not read live — so verifying a startup only affects postings made after verification,
not retroactively (a documented, deliberate limitation for an app with no backend functions).

## Security rules — what's actually enforced

- **Role escalation is blocked**: `users/{uid}.role` can only be set to `student`/`startup` on
  signup and is immutable afterward via client writes — you cannot self-promote to admin by
  crafting a raw Firestore call. Promotion only happens via Firestore Console.
- **Startup self-verification is blocked**: a startup can edit its own profile fields (name,
  sector, location, etc.) but cannot change its own `status` field — only an account with
  `role == "admin"` can flip `pending` → `verified`/`rejected`.
- Applications, opportunities, and saved-bookmarks all scope reads/writes to the owning
  student/startup uid.

## Verification workflow (rubric requirement)

New startup accounts get a `startups/{uid}` document created automatically at signup
(`status: "pending"`), and are walked into a required setup screen to fill in name/sector/
location before reaching their dashboard. An admin account approves or rejects the request
from a dedicated in-app screen (`AdminDashboardScreen`) — not a manual Firestore edit.

## In-app notifications — why not push (FCM)

Real push notifications need something server-side (a Cloud Function watching Firestore) to
call the FCM API, which requires the paid Blaze plan — same constraint as Storage. Instead,
`NotificationsProvider` watches the same live application stream the Applications tab uses:
a bell icon shows an unread count, a notification feed lists status changes with timestamps,
and a toast fires immediately if a status changes while the app is open. This is real-time
while the app is running, but — unlike true push — silent if the app is closed.

## Known limitations (documented, not oversights)

- No file upload (CV/photo/logo) without a Blaze upgrade — see above.
- No true push notifications without a Blaze upgrade — see above.
- Verifying a startup doesn't retroactively update its already-posted opportunities' verified
  badge (no backend trigger to do that update).
- No screen to edit an already-posted opportunity's details — a startup can close or delete a
  posting and post a new one instead.
- Admin accounts must be provisioned by directly editing Firestore Console; there's no
  self-serve admin signup (by design, for security).

## Test accounts (seeded data)

All seeded accounts use the password `AluTest123!`:

| Role | Email | Notes |
|---|---|---|
| Admin | `admin@alutest.com` | Opens the Pending Startups verification queue |
| Startup | `nexusrobotics@alutest.com` | Verified, 5 posted opportunities |
| Student | `aline.student@alutest.com` | Python/Data Analysis/SQL/Machine Learning |
| Student | `eric.student@alutest.com` | Graphic Design/Figma/Branding/Social Media Marketing |
