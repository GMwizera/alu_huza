# HUZA — Firestore Schema

HUZA connects ALU students seeking internship experience with student-led startups on campus. This document defines the Firestore data model, indexes, and security rules.

## Design principles

1. **Denormalize for read performance.** Opportunity documents carry a copy of the startup's name and logo URL so the feed does not need per-item lookups.
2. **Never expose emails cross-role.** A student browsing opportunities cannot read startup owner emails; a startup reading applications sees the applicant's public profile only.
3. **Verification gates writes.** Only startups with `status = "verified"` can create opportunities. Enforced in security rules, not just the client.
4. **Soft-delete over hard-delete.** Opportunities carry an `isActive` flag rather than being removed, so student application histories keep working.

## Collections

### `users/{uid}`
One document per authenticated user. Created on first sign-in.

| Field | Type | Notes |
|---|---|---|
| `uid` | string | Mirrors the doc ID; convenient for queries. |
| `email` | string | ALU-issued email required for students; any email for startup founders. |
| `displayName` | string | Full name shown across the app. |
| `photoUrl` | string? | Firebase Storage URL. |
| `role` | string | `"student"` \| `"startup"` \| `"admin"`. Chosen at onboarding; admin is set server-side. |
| `location` | string? | e.g. "Kigali, Rwanda". |
| `skills` | string[] | Used for opportunity recommendations. |
| `interests` | string[] | Free-form categories. |
| `bookmarks` | string[] | Opportunity IDs the user has saved. |
| `createdAt` | timestamp | Server-set. |
| `updatedAt` | timestamp | Server-set on every write. |

**Rationale.** Bookmarks live on the user rather than in a separate collection because the list is small and always read together with the profile.

### `startups/{startupId}`
One document per registered startup. The founder's `uid` owns it.

| Field | Type | Notes |
|---|---|---|
| `id` | string | Mirrors doc ID. |
| `name` | string | Display name. |
| `logoUrl` | string? | Firebase Storage URL. |
| `tagline` | string | One-liner shown on cards. |
| `description` | string | Full about text. |
| `category` | string | `"design"` \| `"engineering"` \| `"marketing"` \| `"data"` \| `"other"`. |
| `ownerUid` | string | The founder's user ID; only owner can edit. |
| `status` | string | `"pending"` \| `"verified"` \| `"rejected"`. Admin-controlled. |
| `website` | string? | Optional. |
| `foundedYear` | number? | Optional. |
| `createdAt` | timestamp | Server-set. |
| `updatedAt` | timestamp | Server-set on every write. |

**Rationale.** Verification status is stored here (not on the user) because one founder could in principle run multiple startups, and verification is per-venture.

### `opportunities/{opportunityId}`
One document per posted internship/opportunity.

| Field | Type | Notes |
|---|---|---|
| `id` | string | Mirrors doc ID. |
| `title` | string | e.g. "Flutter Developer". |
| `description` | string | Full role description. |
| `category` | string | Same enum as startup category. |
| `skills` | string[] | Used for skill-matched recommendations. |
| `commitment` | string | `"part-time"` \| `"full-time"` \| `"project-based"`. |
| `hoursPerWeek` | string? | Free text, e.g. "8-10 hrs/week". |
| `location` | string | `"on-campus"` \| `"remote"` \| `"hybrid"`. |
| `startupId` | string | FK to `startups/{id}`. |
| `startupName` | string | Denormalized for fast list rendering. |
| `startupLogoUrl` | string? | Denormalized. |
| `isActive` | boolean | Soft-delete flag. |
| `applicationCount` | number | Incremented via transaction on new application; drives startup dashboard. |
| `postedAt` | timestamp | Server-set. |
| `updatedAt` | timestamp | Server-set on every write. |

**Rationale.** `startupName` and `startupLogoUrl` are duplicated to remove an N+1 read pattern when rendering the feed. Reconciliation is handled by updating opportunities whenever the parent startup changes its brand.

### `applications/{applicationId}`
One document per student application to an opportunity.

| Field | Type | Notes |
|---|---|---|
| `id` | string | Mirrors doc ID. |
| `opportunityId` | string | FK to `opportunities/{id}`. |
| `opportunityTitle` | string | Denormalized for the student's list. |
| `startupId` | string | FK to `startups/{id}`. |
| `startupName` | string | Denormalized. |
| `startupOwnerUid` | string | Denormalized founder UID; enables pure per-doc auth checks (no `get()` in rules), which is required for list queries. |
| `studentUid` | string | FK to `users/{uid}`. |
| `studentName` | string | Denormalized for the startup's applicant list. |
| `studentEmail` | string | Contact channel for the startup. |
| `coverMessage` | string | Free-form applicant message. |
| `resumeUrl` | string? | Optional link. |
| `status` | string | `"applied"` \| `"under_review"` \| `"interview"` \| `"accepted"` \| `"rejected"`. |
| `appliedAt` | timestamp | Server-set. |
| `updatedAt` | timestamp | Server-set on every status change. |

**Rationale.** Applications are top-level rather than nested under opportunities so students can query "all my applications" with a single indexed read (`where studentUid == uid`) — the primary read pattern for the "My Applications" screen.

## Composite indexes

| Collection | Fields | Query supported |
|---|---|---|
| `opportunities` | `isActive` ASC + `postedAt` DESC | Home + Explore feed. |
| `opportunities` | `category` ASC + `isActive` ASC + `postedAt` DESC | Category filter. |
| `opportunities` | `startupId` ASC + `postedAt` DESC | Startup's own posts. |
| `applications` | `studentUid` ASC + `appliedAt` DESC | "My Applications" list. |
| `applications` | `studentUid` ASC + `status` ASC + `appliedAt` DESC | Tabbed applications view. |
| `applications` | `startupId` ASC + `appliedAt` DESC | Startup's inbound applications. |
| `startups` | `status` ASC + `createdAt` ASC | Admin pending queue. |

## Security rules v1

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

    // Users: own doc only, admins read all
    match /users/{userId} {
      allow read: if isSignedIn() && (uid() == userId || isAdmin());
      allow create: if isSignedIn() && uid() == userId;
      allow update: if isSignedIn() && uid() == userId;
      allow delete: if false;
    }

    // Startups: public read, owner write, admin controls status
    match /startups/{startupId} {
      allow read: if true;
      allow create: if isStartup() && request.resource.data.ownerUid == uid()
                    && request.resource.data.status == "pending";
      allow update: if (isSignedIn() && resource.data.ownerUid == uid()
                       && request.resource.data.status == resource.data.status)
                    || isAdmin();
      allow delete: if isAdmin();
    }

    // Opportunities: public read, verified startup owner write
    match /opportunities/{opportunityId} {
      allow read: if true;
      allow create: if isStartup()
                    && exists(/databases/$(database)/documents/startups/$(request.resource.data.startupId))
                    && get(/databases/$(database)/documents/startups/$(request.resource.data.startupId)).data.status == "verified"
                    && get(/databases/$(database)/documents/startups/$(request.resource.data.startupId)).data.ownerUid == uid();
      allow update: if isSignedIn() && (
                       // Startup owner can edit their opportunity
                       get(/databases/$(database)/documents/startups/$(resource.data.startupId)).data.ownerUid == uid()
                       ||
                       // Any signed-in user can bump the applicationCount (and updatedAt)
                       // — this is what fires when a student applies.
                       request.resource.data.diff(resource.data).affectedKeys().hasOnly(['applicationCount', 'updatedAt'])
                    );
      allow delete: if false;
    }

    // Applications: student owns their application, startup owner reads theirs.
    // We denormalise `startupOwnerUid` onto every application so the read/update
    // rule is a pure per-doc check (no get()), which is required for list queries
    // — Firestore forbids get() inside list-rule evaluation past a small budget.
    match /applications/{applicationId} {
      allow read: if isSignedIn() && (
                    resource.data.studentUid == uid()
                    || resource.data.startupOwnerUid == uid()
                    || isAdmin()
                  );
      allow create: if isStudent()
                    && request.resource.data.studentUid == uid();
      // Students cannot change status; only the target startup can.
      allow update: if isSignedIn()
                    && resource.data.startupOwnerUid == uid();
      allow delete: if false;
    }
  }
}
```

## Storage rules

- `avatars/{uid}.jpg` — writable only by the user themselves; readable by all signed-in users.
- `startup_logos/{startupId}.png` — writable only by the startup owner; publicly readable.

## Scalability notes

- Firestore charges per document read. The denormalized `startupName` / `startupLogoUrl` fields on opportunities remove a per-item lookup, so a 20-item feed is 20 reads instead of 40.
- Pagination uses `startAfterDocument` on `postedAt` — no offset scans.
- `applicationCount` is maintained with a transaction so the startup dashboard doesn't need to aggregate at read time.
- All list queries are backed by composite indexes above; none require client-side filtering of large result sets.
