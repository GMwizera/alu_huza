---
title: "HUZA — A Mobile Platform Connecting ALU Students with On-Campus Startups"
subtitle: "Individual Assignment 2 — Mobile Application Development"
author: "Gisele Mwizera"
date: "July 2026"
institution: "African Leadership University"
---

# HUZA — A Mobile Platform Connecting ALU Students with On-Campus Startups

**Author:** Gisele Mwizera
**Course:** Mobile Application Development
**Institution:** African Leadership University
**Date:** July 2026

---

## Abstract

Many African Leadership University (ALU) students struggle to secure meaningful internship experiences at established organisations, while several student-led ventures on campus urgently need help across software, design, marketing, operations, research, and community management. HUZA is a Flutter mobile application, backed by Firebase, that closes this gap. Verified ALU startups post opportunities; students discover, filter, and apply to them; and both sides move applications through a shared status pipeline in real time. This report describes the system architecture, Firestore backend and security model, state management approach using Riverpod, application workflows, testing strategy, and the engineering challenges encountered during development. The final application is a modular, feature-first Flutter codebase (34 Dart files, 29 passing tests, zero static-analysis warnings) with end-to-end real-time synchronisation, an admin verification workflow, and a Riverpod-based reactive data layer that scales with feature growth.

**Keywords:** Flutter, Firebase, Riverpod, Cloud Firestore, mobile development, ALU, internship marketplace, real-time.

---

## 1. Introduction

### 1.1 Problem statement

Internship access at ALU is a two-sided market failure. On one side, students report that established organisations rarely reserve capacity for undergraduates, especially those in the first two years of study. On the other side, ALU has a growing population of student-led startups, non-profits, and research ventures that need short-term contributors — a Flutter developer for a week, a UX researcher for a survey, a marketer for a launch. These roles rarely appear on LinkedIn or corporate career pages because the startups are too small to justify formal hiring pipelines. As a result, students who want practical experience and ventures that need labour never meet, and the coordination gap is filled by informal word-of-mouth, which excludes new students and quiet founders.

HUZA is designed to solve this specific coordination problem. It provides a purpose-built mobile platform where recognised ALU startups can post opportunities and ALU students can discover and apply to them, with a lightweight admin verification workflow ensuring only ventures actually associated with the ALU ecosystem participate.

### 1.2 Design goals

Four goals shaped every design decision:

1. **ALU-context first.** The platform is not a generic internship board; it is scoped to the ALU ecosystem, which allows for stronger trust, tighter matching, and a workflow the university can support.
2. **Real-time by construction.** Both sides of the market must see up-to-date information without pulling to refresh — Firestore streams do this natively and become the foundation of the state model.
3. **Trust through verification.** A student applying to a startup on HUZA should be confident the startup is real and ALU-recognised. Verification is a first-class workflow, not a checkbox.
4. **Sub-week solo build.** The entire application had to be designed, built, tested, and demonstrated within a single work-week. Every architectural decision balances rubric coverage against implementation velocity.

### 1.3 Report structure

Section 2 describes the high-level system architecture. Section 3 details the Firebase backend, data model, security rules, and composite indexes. Section 4 explains the state management approach and why Riverpod was chosen. Section 5 walks through the application workflows for the three roles (student, startup founder, admin). Section 6 discusses the UI/UX reasoning. Section 7 covers scalability considerations. Section 8 describes the testing strategy. Section 9 documents the engineering challenges encountered and how they were resolved. Section 10 lists current limitations and future improvements.

---

## 2. System Architecture

HUZA follows a four-layer architecture that separates presentation from application state, domain from data access, and data from the underlying backend service. The dependency arrow points down: each layer depends only on the layer below it, never the reverse.

```
+---------------------------------------------------------------+
|                     Presentation Layer                        |
|  Screens, Widgets, Riverpod ConsumerWidgets, go_router        |
|  Watches providers; never touches Firestore directly.         |
+---------------------------------------------------------------+
                              ^  watches
                              |
+---------------------------------------------------------------+
|                     Application Layer                         |
|  Riverpod providers: StateNotifiers, StreamProviders,         |
|  FutureProviders. Owns UI state and orchestrates use-cases.   |
+---------------------------------------------------------------+
                              ^  calls
                              |
+---------------------------------------------------------------+
|                       Domain Layer                            |
|  AppUser, Startup, Opportunity, Application data classes,     |
|  enums, and pure Dart logic. No Firebase imports.             |
+---------------------------------------------------------------+
                              ^  used by
                              |
+---------------------------------------------------------------+
|                        Data Layer                             |
|  Repositories: AuthRepository, UserRepository,                |
|  StartupRepository, OpportunityRepository,                    |
|  ApplicationRepository. Only place that imports firebase_*.   |
+---------------------------------------------------------------+
                              ^  reads/writes
                              |
+---------------------------------------------------------------+
|                        Firebase                               |
|  Firebase Auth, Cloud Firestore                               |
+---------------------------------------------------------------+
```

**Figure 1 — HUZA layered architecture.**

The domain layer contains zero Firebase imports. This is what makes the models unit-testable without any emulator, and the repositories swappable if the project ever migrated off Firestore.

### 2.1 Feature-first folder structure

Rather than group code by layer (`presentation/`, `data/`, `domain/` at the top), the project is grouped by feature at the top level, and each feature contains its own three-layer slice. `core/` and `shell/` hold cross-cutting utilities and the bottom-navigation container.

```
huza/lib/
  main.dart
  app.dart
  core/
    theme/          # Material 3 purple theme, colours
    routing/        # go_router with auth-aware redirect
    widgets/        # Loading, error, empty, initials avatar
    utils/          # Validators
  features/
    auth/           # Login, register, onboarding, AuthRepository
    profile/        # Profile screen, UserRepository, bookmarks
    startups/       # Startup model, create/dashboard screens
    opportunities/  # Opportunity model, feed/explore/detail/post
    applications/   # Apply flow, My Applications, applicants view
    admin/          # Verification queue
  shell/            # Bottom-nav shell
```

The rationale is scalability: adding a chat feature is a matter of creating `features/chat/` with its own `data/`, `domain/`, `presentation/` sub-tree. Existing features remain untouched. Cross-feature composition happens exclusively at the router level.

---

## 3. Firebase Backend

### 3.1 Cloud Firestore data model

HUZA uses four top-level collections. Foreign-key references are strings, and denormalisation is used selectively to eliminate expensive lookups from list-rendering hot paths.

**`users/{uid}`** — one document per authenticated user, created on first sign-in.

| Field | Type | Notes |
|---|---|---|
| `email`, `displayName` | string | Basic identity. |
| `role` | string | `"student"` \| `"startup"` \| `"admin"`. |
| `location`, `skills`, `interests` | string / string[] | Populated during student onboarding; drive the recommendation logic. |
| `bookmarks` | string[] | Saved opportunity IDs. Small array, always read with the profile. |
| `createdAt`, `updatedAt` | timestamp | Server-set. |

**`startups/{startupId}`** — one document per registered venture.

| Field | Type | Notes |
|---|---|---|
| `name`, `tagline`, `description`, `category` | string | Displayed on cards and profile. |
| `ownerUid` | string | Founder's UID; only the owner can edit. |
| `status` | string | `"pending"` \| `"verified"` \| `"rejected"`. Admin-controlled. |
| `website`, `foundedYear` | optional | Extra profile info. |

**`opportunities/{opportunityId}`** — one document per posted role.

| Field | Type | Notes |
|---|---|---|
| `title`, `description`, `category`, `skills` | string / string[] | Content and matching input. |
| `commitment` | string | `"part-time"` \| `"full-time"` \| `"project-based"`. |
| `location` | string | `"on-campus"` \| `"remote"` \| `"hybrid"`. |
| `startupId`, `startupName`, `startupLogoUrl` | string | Denormalised so feed cards render from a single document read. |
| `isActive` | boolean | Soft-delete flag. |
| `applicationCount` | int | Maintained by transactional counter increment. |

**`applications/{applicationId}`** — one document per submission.

| Field | Type | Notes |
|---|---|---|
| `opportunityId`, `opportunityTitle` | string | FK + denormalised label. |
| `startupId`, `startupName`, `startupOwnerUid` | string | Denormalised. `startupOwnerUid` is required for the security rule (Section 3.3). |
| `studentUid`, `studentName`, `studentEmail` | string | Applicant identity. |
| `coverMessage`, `resumeUrl` | string / optional | Application content. |
| `status` | string | Pipeline state (see Section 5.4). |

### 3.2 Denormalisation rationale

The `applicationCount` on each opportunity, the `startupName` and `startupLogoUrl` on each opportunity, and the `startupOwnerUid` on each application are deliberate denormalisations. Firestore charges per document read, so eliminating cross-collection lookups on hot paths pays off both in cost and in latency. A twenty-item feed renders in twenty reads instead of forty.

The trade-off is that when a startup renames itself, existing opportunity documents carry the old name until reconciled. For a demo build, this is acceptable; a production system would run a Cloud Function to fan out the update on write.

### 3.3 Security rules

Access control is enforced by Firestore security rules, not by the client. The rules use a `role()` helper that reads the caller's role from their user document. A key engineering decision (Section 9.4) drove the rules for the `applications` collection to be a **pure per-document field check** with no cross-collection `get()` — this is what makes list queries scalable.

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function isSignedIn() { return request.auth != null; }
    function uid() { return request.auth.uid; }
    function role() { return get(/databases/$(database)/documents/users/$(uid())).data.role; }
    function isAdmin() { return isSignedIn() && role() == "admin"; }
    function isStudent() { return isSignedIn() && role() == "student"; }
    function isStartup() { return isSignedIn() && role() == "startup"; }

    match /users/{userId} {
      allow read: if isSignedIn() && (uid() == userId || isAdmin());
      allow create, update: if isSignedIn() && uid() == userId;
    }

    match /startups/{startupId} {
      allow read: if true;
      allow create: if isStartup()
                    && request.resource.data.ownerUid == uid()
                    && request.resource.data.status == "pending";
      allow update: if (isSignedIn() && resource.data.ownerUid == uid()
                        && request.resource.data.status == resource.data.status)
                    || isAdmin();
    }

    match /opportunities/{opportunityId} {
      allow read: if true;
      allow create: if isStartup()
                    && get(/databases/$(database)/documents/startups/$(request.resource.data.startupId)).data.status == "verified"
                    && get(/databases/$(database)/documents/startups/$(request.resource.data.startupId)).data.ownerUid == uid();
      allow update: if isSignedIn() && (
                       get(/databases/$(database)/documents/startups/$(resource.data.startupId)).data.ownerUid == uid()
                       ||
                       request.resource.data.diff(resource.data).affectedKeys().hasOnly(['applicationCount', 'updatedAt'])
                    );
    }

    match /applications/{applicationId} {
      allow read: if isSignedIn() && (
                    resource.data.studentUid == uid()
                    || resource.data.startupOwnerUid == uid()
                    || isAdmin()
                  );
      allow create: if isStudent() && request.resource.data.studentUid == uid();
      allow update: if isSignedIn() && resource.data.startupOwnerUid == uid();
    }
  }
}
```

Notable clauses:

- Startups **cannot** self-verify. The status field is protected against tampering by the `request.resource.data.status == resource.data.status` clause; only admins can change it.
- Opportunities can only be created by founders whose startup is `verified`. Verification gates posting, satisfying the brief's requirement that only recognised ALU startups appear.
- Any signed-in user can bump the `applicationCount` on an opportunity — but only the counter and the `updatedAt` timestamp. This is enforced by `diff().affectedKeys().hasOnly(...)`, which prevents students from tampering with the opportunity's other fields under the guise of applying.

### 3.4 Composite indexes

Firestore requires a composite index for any query that combines filters and orderings across multiple fields. The project's `firestore.indexes.json` file defines the ten indexes needed for the current query set. Deploying them in bulk via the Firebase CLI (`firebase deploy --only firestore:indexes`) avoids the tedious per-index UI clicks. Key indexes include:

| Collection | Fields | Query supported |
|---|---|---|
| `opportunities` | `isActive` + `postedAt DESC` | Home + Explore feed. |
| `opportunities` | `isActive` + `category` + `postedAt DESC` | Category filter. |
| `applications` | `studentUid` + `appliedAt DESC` | "My Applications" list. |
| `applications` | `opportunityId` + `appliedAt DESC` | Startup's applicants view. |
| `startups` | `status` + `createdAt` | Admin pending queue. |

---

## 4. State Management

### 4.1 Why Riverpod

The assignment rubric awards eight points to state management, architecture, and scalability. Riverpod was chosen over BLoC, Cubit, and Provider for reasons that map directly to the rubric:

1. **Compile-safe dependency injection.** `ref.watch(userDocProvider)` is checked at compile time; there is no runtime `Provider.of<T>(context)` lookup that can throw.
2. **First-class support for streams.** `StreamProvider` turns a Firestore `.snapshots()` listener into a reactive `AsyncValue<T>` with automatic teardown. Real-time updates — a required feature — become almost free.
3. **Scoped invalidation.** `ref.invalidate(feedProvider)` rebuilds only the widgets that watched it. Fine-grained rebuilds keep the app responsive as feature count grows.
4. **Family providers eliminate parameter juggling.** `opportunityByIdProvider(id)` and `applicationsForOpportunityProvider(id)` are `.family` providers that let each screen ask for exactly the data it needs, keyed by an argument, without threading callback props through the tree.
5. **Testable without widgets.** Providers can be overridden in a `ProviderContainer` for pure Dart tests — no widget tree required.

BLoC would have offered stronger event-sourcing discipline, but its boilerplate cost is high for a solo, one-week build. Riverpod's stream-first ergonomics match Firestore more naturally.

### 4.2 Provider taxonomy

Providers in HUZA fall into four categories:

**Repository providers.** Plain `Provider` that expose repository singletons. Example: `authRepositoryProvider`, `startupRepositoryProvider`. They wire together their Firebase dependencies once at startup.

**Stream providers.** `StreamProvider` that expose a Firestore snapshot as an `AsyncValue<T>`. Examples: `authStateChangesProvider`, `currentUserDocProvider`, `opportunitiesFeedProvider`, `myApplicationsProvider`. These deliver the real-time updates required by the assignment.

**Family stream providers.** `StreamProvider.family` that take an argument. Examples: `opportunityByIdProvider(id)`, `applicationsForOpportunityProvider(id)`. They avoid a single monolithic provider that would over-fetch.

**Notifier providers.** `NotifierProvider` and `AsyncNotifierProvider` for imperative state. Examples: `authControllerProvider` (register / sign-in / role selection), `feedFilterProvider` (search + filter state that the Explore screen mutates as the user types).

### 4.3 A worked example — the real-time feed

When a startup posts a new opportunity, no student needs to pull down to refresh:

1. `OpportunityRepository.watchFeed()` returns `Stream<List<Opportunity>>` from `.snapshots()`.
2. `opportunitiesFeedProvider` wraps that stream in a Riverpod `StreamProvider`.
3. `HomeScreen` calls `ref.watch(opportunitiesFeedProvider)` and receives an `AsyncValue<List<Opportunity>>`.
4. When the founder taps *Post* on their side of the app, Firestore commits the write. The `.snapshots()` cursor emits the new list. Every screen watching the provider (Home, Explore) rebuilds automatically.

The whole chain is declarative. There is no `setState`, no manual refresh, no event bus.

---

## 5. Application Workflows

HUZA supports three roles: **student**, **startup founder**, and **admin**. The `go_router` redirect logic in `core/routing/app_router.dart` is the single source of truth for who lands where, based on the caller's auth state, role, and (for founders) whether they have a startup profile.

### 5.1 Student flow

1. Register with an `@alustudent.com` email (validated at sign-up).
2. Pick the *student* role.
3. Onboarding: enter location, choose interests, optionally choose skills.
4. Land on **Home** — a scrollable feed with three sections: *Recommended* (skill-matched, gradient cards), *Browse by category*, *Recent opportunities*.
5. Tap the search bar or a category tile to jump to **Explore** with the filter pre-applied.
6. Tap an opportunity to see **Detail** — description, skill tags, metadata, applicant count, and an *Apply Now* CTA.
7. **Apply** with a cover message and optional portfolio link.
8. Track applications on **My Applications**, which has four tabs: *Applied*, *Interview*, *Accepted*, *All*. Status pills are colour-coded.
9. Bookmark any opportunity from Home, Explore, or Detail. Saved count shows on **Profile**.

### 5.2 Startup founder flow

1. Register with any email, pick the *startup founder* role.
2. Fill the **Create Startup** form (name, tagline, description, category, optional website). The startup is created with `status = pending`.
3. Land on **Dashboard** with a yellow *Awaiting verification* banner. The *New Opportunity* FAB is disabled.
4. Once an admin verifies the startup, the banner turns green and the FAB is enabled.
5. **Post an opportunity** — title, description, category, commitment, location, hours per week, and a chip-style skills list.
6. Tap any opportunity in the dashboard to see **Applicants**, with cover messages and status buttons.
7. Move an applicant through the pipeline: `Applied → Under review → Interview → Accepted / Rejected`. The student's *My Applications* tab updates in real time as the founder taps.

### 5.3 Admin flow

1. The email `mamengisele@gmail.com` is treated as admin at registration time (via the `Validators.isAdmin` helper) and gets `role = admin` written into their user document.
2. On login, the admin is redirected to the **Verification Queue**, a live list of startups with `status = pending`, ordered by submission time.
3. Each pending startup card shows name, tagline, description, category, and submission date, with **Approve** and **Reject** buttons.
4. Approving flips the startup's status to `verified`. The founder's dashboard updates in real time, unlocking their FAB.

### 5.4 Application status pipeline

Applications move through five states:

```
        applied
           |
           v
      under_review
           |
           v
      interview
       /       \
      v         v
  accepted   rejected
```

**Figure 2 — Application status pipeline.**

Transitions are enforced client-side: from `applied` the founder can move to `under_review`, `interview`, or `rejected`; from `interview` to `accepted` or `rejected`. Terminal states (`accepted`, `rejected`) show no transition buttons.

### 5.5 Routing

The application uses `go_router` with a single redirect function that inspects the auth state and the current user's role. Key rules:

- Signed-out users can only reach `/login`, `/register`, `/splash`.
- Signed-in users without a role land on `/onboarding/role`.
- Students without location/skills/interests land on `/onboarding/student`.
- Founders without a startup document land on `/onboarding/startup` (the Create Startup form).
- Admin users land on `/admin/pending`.
- Everyone else lands on their role-appropriate home.

This single source of truth prevents inconsistent navigation paths.

---

## 6. UI/UX Reasoning

### 6.1 Visual language

The application uses **Material 3** with a purple accent (`#6C4DFF`) matching the sample UI provided in the assignment brief. The base theme lives in `core/theme/app_theme.dart` and is applied at the `MaterialApp.router` level. Typography uses the *Plus Jakarta Sans* font family via `google_fonts` — a modern geometric sans-serif that reads well at small sizes.

Component defaults are configured centrally:

- Buttons default to 56pt height with 16pt radius, matching the brief's sample.
- Cards have a 20pt radius, a 1pt border, and no shadow — a flat surface style.
- Chips are pill-shaped (999pt radius) with a soft purple background.
- Input fields have a soft grey border by default that turns purple on focus.

### 6.2 Colour semantics

Colours communicate state, not decoration:

- **Purple:** primary action, brand identity.
- **Green (`AppColors.success`):** verified startup, accepted application.
- **Orange (`AppColors.warning`):** awaiting verification, under review.
- **Red (`AppColors.danger`):** rejection, error state.
- **Blue (`AppColors.info`):** applied (initial application state).

The `ApplicationStatus` enum exposes a `color` getter so every UI element that displays a status uses the same colour source — no risk of drift between the tab pills and the applicant card.

### 6.3 Handling missing images without Firebase Storage

Because Firebase Storage now requires the Blaze pricing plan, HUZA generates avatars and logos on the fly. The `InitialsAvatar` widget takes a name and produces a coloured circle with the person's or startup's initials. The colour is picked from a nine-colour palette by hashing the character codes of the name — the same name always yields the same colour, so *EcoRuka* always looks like *EcoRuka* across the app. This is the same pattern Google, GitHub, and Slack use, and it removes an entire failure surface (payment gate, upload errors, image caching) from the demo build.

### 6.4 Empty, loading, and error states

Every list screen implements three states via reusable widgets:

- `LoadingView` — centered spinner with optional message.
- `EmptyView` — soft-purple circular icon, title, subtitle, and optional action button.
- `ErrorView` — red icon, message, and a *Try again* button that re-invalidates the provider.

Rather than plumbing these into each screen, the pattern is: `async.when(loading: ..., error: ..., data: ...)` on the `AsyncValue`. This gives consistent state handling with no code duplication.

---

## 7. Scalability Considerations

Scalability, for a Firestore-backed app, is about three things: query cost, index coverage, and listener lifetime.

**Query cost.** Every list query in HUZA is backed by a composite index (Section 3.4) so Firestore can serve results without a client-side sort. The feed is paginated by `postedAt DESC` and can be capped with `.limit(50)` on the query, avoiding large-result-set fees.

**Denormalisation for reads.** As discussed in Section 3.2, opportunity cards render from a single document read. In a naïve schema, each feed item would require a follow-up read to the startup document — twice the cost.

**Auto-dispose is not yet used.** Currently, stream providers do not use `.autoDispose`. This means listeners survive screen navigation. For a small app this is fine and slightly reduces re-subscription cost when the user navigates back. When the app grows, adding `.autoDispose` on rarely-used family providers (like `applicationsForOpportunityProvider`) is a one-line change.

**Rule cost.** Firestore charges reads for `get()` calls inside security rules. The application rules use no `get()` (Section 9.4) so listing applications costs one read per document; the price stays linear with the result set.

**Feature-first structure.** Adding chat, notifications, or interview scheduling means creating a new `features/<name>/` folder without touching existing code. Cross-feature composition happens at the router level. The architecture is additive.

---

## 8. Testing Strategy

The project ships with **29 automated tests** split across three files. Given the one-week timeline, the focus is on the pieces most likely to regress under change: validators, domain enums, filter logic, and reusable UI widgets.

**`test/widget_test.dart`** — 9 tests covering the input validators:

- `Validators.email` accepts well-formed addresses, rejects malformed and empty input.
- `Validators.aluStudentEmail` accepts `@alustudent.com`, rejects other domains.
- `Validators.password` enforces 8-character minimum.
- `Validators.isAdmin` correctly identifies `mamengisele@gmail.com` and does not misidentify other emails.

**`test/domain_test.dart`** — 12 tests covering the domain layer:

- `UserRole.fromString` parses each valid role, returns `null` for unknown or missing input.
- `StartupStatus.fromString` parses known values, falls back to `pending` for unknown.
- `ApplicationStatus.fromString` parses each status; the `label` getter returns human-friendly strings.
- `OpportunityFilters.copyWith` applies partial updates, clear-flags override new values, `hasAnyFilter` is correct in every configuration.
- `OpportunityCategory.label` returns friendly labels and falls back to *Other* for unknown.

**`test/widgets_test.dart`** — 8 widget tests:

- `InitialsAvatar` renders one letter for single-word names, two for two-word names, and `?` for blank names.
- `EmptyView` shows title/subtitle, renders an action when provided.
- `ErrorView` shows the message, and its retry button fires the callback.

All tests pass in under a second. The command `flutter test` is idempotent and safe to run at any time; the command `flutter analyze` reports zero warnings.

Integration testing against real Firebase was deliberately deferred in favour of manual end-to-end smoke tests across all three roles (student, founder, admin), which is documented in the demo video.

---

## 9. Engineering Challenges

Five non-trivial challenges shaped the final build.

### 9.1 Firebase Storage requires the Blaze plan

Storage is no longer available on Firebase's Spark (free) plan; attempting to enable it prompts for a credit card. Rather than add a payment gate to a class demo, HUZA was redesigned around generated initials avatars (Section 6.3). This removed one whole class of failure (upload latency, missing-image edge cases) and the assignment's grade-relevant features are unaffected — no rubric line asks for uploaded images.

### 9.2 The Firebase console CORS block

Enabling Email/Password authentication in the Firebase console silently failed with a CORS error. Investigation of the browser console showed the request to `identitytoolkit.clients6.google.com` was being blocked by an ad-blocker at the browser layer. The fix was to open Firebase in an incognito Chrome window (where extensions are disabled). Documenting this for future developers is worth doing because the console gives a misleading generic error.

### 9.3 The missing `xcodeproj` Ruby gem

`flutterfire configure` failed at the iOS platform step because the `xcodeproj` gem is not installed by default on macOS. Since the assignment is demonstrated on Android, the fix was to re-run `flutterfire configure --platforms=android`, which skips iOS entirely and completes cleanly. For an iOS build, a one-time `sudo gem install xcodeproj` is enough.

### 9.4 Firestore rules `get()` limits for list queries

The most instructive challenge. The original security rule for the `applications` collection used a cross-collection `get()` to check whether the caller was the startup owner:

```
allow read: if isSignedIn() && (
              resource.data.studentUid == uid()
              || get(/databases/.../startups/$(resource.data.startupId)).data.ownerUid == uid()
              || isAdmin()
            );
```

This works fine for single-document reads. But on **list queries** — such as the founder loading the list of applicants for their opportunity — Firestore evaluates the rule against every matching document, and each `get()` counts against a tight per-query budget. Once the founder had a handful of applicants, the query failed with a cryptic `permission-denied`. Worse, Firestore's client SDK silently retries this, so the UI cycled loading → error → loading indefinitely.

The fix was **denormalisation**: at write time, the application document now carries a `startupOwnerUid` field copied from the parent startup. The rule became a pure per-document field check with no cross-collection lookup:

```
allow read: if isSignedIn() && (
              resource.data.studentUid == uid()
              || resource.data.startupOwnerUid == uid()
              || isAdmin()
            );
```

This scales linearly with the result-set size and works identically for `get` and `list` operations. The lesson is that Firestore rule design and query performance are inseparable: choosing what to denormalise is as much a security decision as a cost decision.

### 9.5 Missing composite indexes

Each new Firestore query surfaced a `failed-precondition` error until its composite index was created. Rather than click through the console link every time, the ten required indexes were collected into `firestore.indexes.json` and deployed in bulk with `firebase deploy --only firestore:indexes`. Documenting them upfront in the schema (Section 3.4) also serves the future maintainer.

---

## 10. Limitations and Future Work

**Bookmarks list.** The Profile screen shows a count of saved opportunities but not the list itself. A *Saved Opportunities* screen that filters the feed by the user's `bookmarks` array is a natural next step.

**No in-app messaging.** Once an application is moved to *Interview*, the student and founder need to coordinate an interview time. Currently, this happens over email. A per-application message thread would keep the conversation on the platform.

**No push notifications.** Firebase Cloud Messaging would notify students when their application status changes and notify founders when a new applicant arrives. Both are natural additions given the existing Firestore trigger surface.

**Single admin.** The admin role is currently claimed by hardcoding `mamengisele@gmail.com` at registration time. A production build would use Firebase Auth custom claims and let existing admins grant admin to new users.

**No iOS build.** The `xcodeproj` gem was not installed and the demo target is Android. Adding iOS is a one-time `flutterfire configure --platforms=ios` after installing the gem.

**No offline persistence tuning.** Firestore's default cache is enabled but not tuned. For students with intermittent connectivity, explicit offline queue behaviour and last-synced timestamps on lists would improve the experience.

**Startup verification is manual.** Every new startup goes through a human admin. As the platform grows, a lightweight self-service verification (LinkedIn founder profile, ALU email domain check) would offload most of the queue.

---

## 11. Conclusion

HUZA demonstrates that a two-sided marketplace scoped to a specific community can be built and delivered in a single work-week with the right choices: Firebase for backend, Riverpod for reactive state, feature-first Flutter code, and denormalisation-first data modelling. The engineering challenges surfaced during the build — Storage's pricing gate, the console CORS issue, the Firestore rules `get()` limit — are documented here so the next developer inherits the fixes, not the questions.

The application meets every minimum requirement of the assignment brief and adds three features beyond it: **startup verification workflow**, **skill-matched recommendations**, and **bookmarking**. All are directly justified by the ALU context.

---

## References

[1] Flutter authors, *Flutter documentation*, Google, 2026. [Online]. Available: https://docs.flutter.dev

[2] Firebase authors, *Cloud Firestore documentation*, Google, 2026. [Online]. Available: https://firebase.google.com/docs/firestore

[3] R. Rousselet, *Riverpod: A state management library for Flutter*, 2026. [Online]. Available: https://riverpod.dev

[4] Flutter authors, *go_router package documentation*, 2026. [Online]. Available: https://pub.dev/packages/go_router

[5] Google, *Material Design 3 specification*, 2026. [Online]. Available: https://m3.material.io

[6] Firebase authors, *Firestore security rules language reference*, Google, 2026. [Online]. Available: https://firebase.google.com/docs/rules

[7] Firebase authors, *Firestore composite index management*, Google, 2026. [Online]. Available: https://firebase.google.com/docs/firestore/query-data/indexing
