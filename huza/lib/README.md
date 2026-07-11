# HUZA — code map

Everything lives in `lib/`. Four folders, six root files. Nothing is nested more than one level.

## Root files (6)

| File | What it does |
|---|---|
| `main.dart` | The entry point. Boots Firebase and runs the app. |
| `app.dart` | The `MaterialApp.router`. Applies the theme and the router. |
| `theme.dart` | All colours and the Material 3 theme in one file. |
| `router.dart` | `go_router` config. All routes + the auth-gate redirect that decides where each role lands. |
| `validators.dart` | Form-field validation (email, ALU domain, password, admin recognition). |
| `status_views.dart` | Three tiny reusable widgets — `LoadingView`, `ErrorView`, `EmptyView`. Used by every list screen. |

## `models/` (4 files, one per Firestore collection)

| File | Class | Notes |
|---|---|---|
| `app_user.dart` | `AppUser`, `UserRole` | The signed-in user's profile document. |
| `startup.dart` | `Startup`, `StartupStatus` | A venture posted by a founder. Status = `pending` \| `verified` \| `rejected`. |
| `opportunity.dart` | `Opportunity`, `OpportunityFilters`, category/commitment/location string constants | An open role posted by a startup. |
| `application.dart` | `Application`, `ApplicationStatus` | One student applying to one opportunity. Status runs through the pipeline. |

Each model has a `fromDoc(snapshot)` factory that turns a Firestore document into an object.

## `providers/` (5 files, one per feature area)

Every file follows the same pattern: **a repository class + Riverpod providers that expose it as streams**.

| File | Repository | Key providers |
|---|---|---|
| `auth_providers.dart` | `AuthRepository` + `AuthController` | `authStateChangesProvider`, `currentUserDocProvider`, `authControllerProvider` |
| `user_providers.dart` | `UserRepository` | Handles bookmark toggling. |
| `startup_providers.dart` | `StartupRepository` | `myStartupProvider`, `pendingStartupsProvider` (admin queue). |
| `opportunity_providers.dart` | `OpportunityRepository` + `FeedFilterNotifier` | `opportunitiesFeedProvider`, `filteredOpportunitiesProvider`, `opportunityByIdProvider(id)`. |
| `application_providers.dart` | `ApplicationRepository` | `myApplicationsProvider`, `applicationsForOpportunityProvider(id)`. |

**How to read a provider file:**
1. Top of the file: the `Provider` (repository) and `StreamProvider`s (the real-time feeds).
2. Below: the repository class, which is the only place that talks to `cloud_firestore`.

## `widgets/` (5 reusable widgets)

| File | Widget | Where it's used |
|---|---|---|
| `initials_avatar.dart` | `InitialsAvatar` | Coloured circle with initials; used wherever a user or startup name shows up. |
| `hero_card.dart` | `HeroGradientCard` | The purple gradient card with soft "blobs"; used on Onboarding, Profile, Startup dashboard, Admin queue. |
| `opportunity_card.dart` | `OpportunityCard` | The card each opportunity is rendered as, on Home + Explore. |
| `section_header.dart` | `SectionHeader` | The title-plus-"See all"-pill pattern used on Home. |
| `pill_segment_control.dart` | `PillSegmentControl` | The pill-shaped segmented control used for the My Applications tabs. |

## `screens/` (16 screens, one file each)

| File | Role | Purpose |
|---|---|---|
| `login_screen.dart` | anyone | Email + password sign in. |
| `register_screen.dart` | anyone | Create an account. |
| `onboarding_role_screen.dart` | new users | Choose student vs startup founder. |
| `onboarding_student_screen.dart` | students | Location + interests + skills. |
| `create_startup_screen.dart` | founders | Fill startup profile (starts as pending). |
| `home_screen.dart` | students | Curved gradient hero + recommended + category grid + recent list. |
| `explore_screen.dart` | students | Search + filter chips. |
| `opportunity_detail_screen.dart` | anyone | Full detail with Apply CTA. |
| `apply_screen.dart` | students | Cover-message form. |
| `my_applications_screen.dart` | students | Tabbed view of the student's applications. |
| `profile_screen.dart` | anyone | Gradient hero + stats + sign out. |
| `startup_dashboard_screen.dart` | founders | Brand card + verification banner + own opportunities. |
| `create_opportunity_screen.dart` | verified founders | Post a new role. |
| `startup_applicants_screen.dart` | founders | See who applied and move them through the pipeline. |
| `pending_startups_screen.dart` | admin | Approve / reject startups awaiting verification. |
| `root_shell.dart` | students | The floating pill bottom-nav bar. |

## Two rules you can explain in ten seconds

1. **Where does data come from?** A Riverpod `StreamProvider` that wraps a Firestore `.snapshots()` call. Every list on every screen is live — no pull-to-refresh needed.
2. **Where does the app decide who can go where?** `router.dart`'s `_redirect` function. It looks at the signed-in user, their role, and their onboarding state, and routes them accordingly. One place, one function.

## The three Riverpod provider types you'll see

- **`Provider`** — a plain instance (a repository). No streams.
- **`StreamProvider`** — wraps a Firestore snapshot. Returns an `AsyncValue<T>` that the UI reads with `.when(loading:, error:, data:)`.
- **`AsyncNotifierProvider` / `NotifierProvider`** — for imperative state changes (`AuthController` for sign-in/register; `FeedFilterNotifier` for the Explore filters).

That's it.
