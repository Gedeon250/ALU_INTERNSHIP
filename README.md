# ALU Internships

A Flutter mobile app connecting ALU students with student-led startups for internships and
opportunities — built for the Formative Assignment 2 final project.

## What's included

- **Auth & onboarding**: role selection (student/startup), email/password auth, onboarding carousel
- **Discover feed**: live Firestore search + category filters, matching the reference design
- **Home**: application stats, skill-based recommendations, saved/bookmarked opportunities
- **Opportunity detail**: full role overview, required skills, startup mission
- **Apply flow**: pulls the student's CV/portfolio from their profile; blocks applying with no CV
- **Applications tracker**: status timeline (Applied → Under Review → Interviewing → Accepted/Rejected)
- **Profile**: bio, skills, CV upload (Firebase Storage), portfolio/GitHub/LinkedIn links, profile photo
- **Settings**: dark mode (persisted via `shared_preferences`), logout
- **Startup dashboard**: post opportunities, view applicants per posting
- **State management**: `provider` package throughout
- **Backend**: Firebase Auth, Cloud Firestore, Firebase Storage

## Project structure

```
lib/
  core/theme/        # Colors, text styles, ThemeData (light + dark)
  models/             # UserProfile, Opportunity, Startup, JobApplication
  services/           # AuthService, FirestoreService, StorageService — all Firebase calls live here
  providers/           # ChangeNotifier classes screens actually talk to
  widgets/             # Reusable UI: OpportunityCard, SkillChip, EmptyState, shimmer loaders
  screens/
    splash/ onboarding/ auth/
    home/ discover/ applications/ profile/ startup/
    main_shell.dart    # Bottom nav container
  main.dart
firestore.rules         # Security rules — deploy these to your Firebase project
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
1. Go to https://console.firebase.google.com → **Add project** (e.g. `alu-internships`)
2. Inside the project, enable:
   - **Authentication** → Sign-in method → Email/Password
   - **Firestore Database** → Create database (start in test mode, then apply `firestore.rules` below)
   - **Storage** → Get started (for CVs, portfolio files, profile photos)

### 4. Connect this project to Firebase (generates `firebase_options.dart` for real)
```bash
npm install -g firebase-tools
firebase login

dart pub global activate flutterfire_cli
flutterfire configure
```
Pick your Firebase project, then select Android/iOS/Web as needed. This **overwrites**
`lib/firebase_options.dart` with your real project's config — the current file is only a
placeholder so the project compiles before you've connected Firebase.

### 5. Deploy Firestore security rules
```bash
firebase deploy --only firestore:rules
```
(Or paste the contents of `firestore.rules` directly into Firestore Console → Rules.)

### 6. Run the app
```bash
flutter run
```
Run on an emulator or physical device — this assignment requires the app to run natively,
not just in a browser.

## Firestore schema (for your technical report)

```
users/{uid}
  name, email, photoUrl, role ("student" | "startup" | "admin"), bio,
  skills: [string], cvUrl, cvFileName, portfolioUrl, linkedinUrl, githubUrl,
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

## Verification workflow (rubric requirement)

New startup accounts default to `status: "pending"` on their `startups/{id}` document. As
shipped, an admin can flip this to `"verified"` directly in Firestore Console — this is called
out in the report as a deliberate MVP simplification, with a proper admin review screen listed
under Future Improvements.

## Next features worth adding before submission

- Push notifications (FCM) when an application status changes
- In-app chat between student and startup
- Admin screen for startup verification (instead of manual Firestore edit)
- Analytics dashboard for startups (applicants over time)
