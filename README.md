# HUZA — connecting ALU students with campus startups

A Flutter mobile application submitted for **Individual Assignment 2, Mobile Application Development**, African Leadership University.

HUZA is a two-sided marketplace scoped to the ALU ecosystem. Verified student-led startups on campus post opportunities; ALU students discover them, apply, and track their applications through a shared status pipeline in real time.

## Author

**Gisele Mwizera** — [gisele@esicia.rw](mailto:gisele@esicia.rw)

## What's in this repository

```
FORMATIVE_ASSIGNMENT/
├── docs/                              ← Architecture, schema, technical report
│   ├── architecture.md                ← Layered architecture + Riverpod justification
│   ├── schema.md                      ← Firestore data model + security rules
│   ├── FIREBASE_SETUP.md              ← One-time backend setup steps
│   └── report/
│       ├── report.md                  ← Full IEEE-style technical report
│       ├── demo_video_script.md       ← 7–10 min demo script
│       └── SUBMISSION_CHECKLIST.md    ← Pre-submission task list
└── huza/                              ← The Flutter application
    ├── lib/                           ← All Dart code (see huza/lib/README.md)
    ├── test/                          ← 29 unit + widget tests
    ├── firebase.json                  ← Firebase project config
    ├── firestore.rules                ← Deployed security rules
    └── firestore.indexes.json         ← Deployed composite indexes
```

## Tech stack

| Layer | Choice |
|---|---|
| Framework | Flutter (Dart 3.11) |
| State management | Riverpod 3 |
| Backend | Firebase Auth + Cloud Firestore |
| Routing | `go_router` with auth-aware redirect |
| Typography | Google Fonts (Plus Jakarta Sans) |
| Testing | `flutter_test` |

## Core features

- Email/password authentication with role-based onboarding (student / startup founder / admin)
- Startup verification workflow — only ALU-verified ventures can post opportunities
- Skill-matched opportunity recommendations
- Real-time feed powered by Firestore streams
- Search + category / commitment / location filters
- Application submission with cover-message form
- Application status pipeline (Applied → Under Review → Interview → Accepted / Rejected)
- Bookmarking
- Admin verification queue

## Running the project locally

```bash
cd huza
flutter pub get
flutterfire configure     # points the app at your own Firebase project
flutter run
```

Full setup instructions live in [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md).

## Reading the code

The whole codebase is flat and organised so any file can be located from its name alone:

- `huza/lib/screens/*` — every UI screen
- `huza/lib/models/*` — Firestore data classes
- `huza/lib/providers/*` — Repositories + Riverpod providers
- `huza/lib/widgets/*` — Reusable widgets
- `huza/lib/{theme,router,validators,status_views,main,app}.dart` — Cross-cutting utilities

A more detailed code map lives at [`huza/lib/README.md`](huza/lib/README.md).

## Documentation

- [Technical report](docs/report/report.md) — full architecture, schema, testing strategy, and engineering challenges
- [Firestore schema](docs/schema.md) — collections, indexes, and security rules
- [Architecture](docs/architecture.md) — layered structure and Riverpod rationale
