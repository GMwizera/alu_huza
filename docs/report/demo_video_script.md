# HUZA — Demo Video Script (7–10 min)

**Setup before recording:**
- Emulator open, `flutter run` running, hot restart done (`R`) so the code is fresh.
- Three accounts pre-registered: `mamengisele@gmail.com` (admin), one startup founder, one `@alustudent.com` student. Each already through onboarding.
- The startup is **already verified** and has **already posted at least one opportunity** ("Flutter Developer" at "EcoRuka"). This saves precious minutes.
- The student has **not yet applied** — that's what we demo live.
- Screen recorder is on (QuickTime → New Movie Recording, source = your emulator; or Android's native Screen Record).
- Firebase Console open in a browser tab in a second recording source or picture-in-picture: **Firestore → Data view**.

**Speaking style:** clear, unhurried, ~130 words per minute. Don't script every word — bullet the key phrases and speak naturally around them.

---

## Scene 1 — 0:00 to 0:45 — Problem & Introduction

**On-screen:** Emulator on the login screen.

**Say:**
> "Hi, I'm Gisele Mwizera. This is HUZA — a Flutter application I built for the ALU ecosystem. It solves a specific problem: at ALU, students want internship experience but rarely find roles at established organisations, while student-led startups on campus need help across engineering, design, marketing, and operations but don't have a formal channel to hire from. HUZA is where those two sides meet."

> "The application is built with Flutter and Riverpod on the front end, and Firebase Authentication and Cloud Firestore on the backend. Real-time updates are baked in from day one. Let me walk you through it."

---

## Scene 2 — 0:45 to 2:00 — Auth, onboarding, three roles

**On-screen:** Register a fresh test account or use one already set up.

**Say:**
> "Everything starts with authentication. HUZA has three roles — student, startup founder, and admin. When you sign up, you pick your role. This is the onboarding role-picker screen."

*Tap Student → next.*

> "Students share their location, interests, and skills. The skills feed into a real recommendation engine, not just a decoration — you'll see it drive the Home screen."

*Show the student's Home screen.*

> "This is the student's Home. You'll notice three sections: **Recommended** — these gradient cards are filtered by the student's skills. **Browse by category**. And **Recent opportunities**. Every list you see is a Firestore stream, not a fetch — meaning when a founder posts a new opportunity, this feed updates in real time with no pull-to-refresh."

---

## Scene 3 — 2:00 to 3:30 — Startup verification workflow (originality feature)

**On-screen:** Sign out. Register a new founder account. Fill Create Startup form.

**Say:**
> "One of the challenges the assignment called out is: only startups actually recognised by ALU should appear on the platform. HUZA solves this with an admin verification workflow — the first of two features I added beyond the minimum requirement."

*Complete Create Startup form and submit.*

> "When a founder creates a startup, it starts with `status = pending`. Look at the dashboard — this yellow banner says 'Awaiting verification', and the 'New opportunity' button is disabled. So a founder cannot post anything until an admin approves them."

**Sign out. Sign in as `mamengisele@gmail.com`.**

> "The admin account is auto-detected at registration and routed to the Verification Queue. Here's the pending startup we just created — with all the details the admin needs to make a decision."

*Tap Approve.*

**Sign out. Sign in as founder.**

> "Now watch the founder's dashboard. Notice the banner just turned green — 'Verified' — and the FAB is now active. The founder can post opportunities."

*Optional: point to the Firestore Console showing the startup doc's `status` field change from `pending` to `verified`.*

---

## Scene 4 — 3:30 to 5:00 — Opportunity posting and real-time discovery

**On-screen:** In the founder's account, tap the FAB.

**Say:**
> "The founder fills a Create Opportunity form — title, description, category, commitment, location, skills. The skills chip-input is important because HUZA uses those skills to match students."

*Complete and submit the form.*

> "Now — this is the key moment. Let me open the student's side."

**Split screen or quick sign-out/sign-in.** On the student's Home:

> "There's the new opportunity — no refresh, no reload. This is Firestore's snapshot stream feeding through a Riverpod `StreamProvider` all the way to the widget. Behind the scenes, when the founder committed the write, Firestore pushed the change to every subscribed client. That's what 'real-time' means in this codebase."

---

## Scene 5 — 5:00 to 6:15 — Search, filter, apply

**On-screen:** Tap Explore.

**Say:**
> "On Explore, students can search by keyword and filter by category, commitment, or location. Each of these filters maps to a Firestore composite index — I deployed ten indexes in the schema, and the app never does client-side filtering of large result sets."

*Type a search term to demonstrate.*

*Tap an opportunity card → detail screen.*

> "The detail screen shows the full description, skill tags, metadata, and the applicant count. Notice the top-right — students can bookmark from here, from Home, or from Explore."

*Tap Apply Now → cover message form → submit.*

> "The application is submitted. Behind the scenes, HUZA writes the application document with a denormalised `startupOwnerUid` field — that was a specific engineering decision to make Firestore's list queries work efficiently under security rules. It's documented in the report."

*Tap Applications tab.*

> "And here on My Applications, the tabbed view — Applied, Interview, Accepted, All — shows the status coming straight from the applications stream."

---

## Scene 6 — 6:15 to 7:15 — Founder response, real-time back to student

**On-screen:** Sign out. Sign back in as founder. Tap the opportunity → applicants.

**Say:**
> "The founder now has an applicant. Cover message is visible. And these buttons let the founder move the application through the pipeline: Under Review, Interview, Accepted, Rejected. Only the founder can change status; the security rules block students from touching it."

*Tap 'Interview'.*

> "Now, the round trip. The student's My Applications screen — again with no refresh — reflects the new status. That's the whole two-sided marketplace working in real time."

**Show student side updating live.**

---

## Scene 7 — 7:15 to 9:00 — Architecture & technical justification

**On-screen:** Open your IDE or `architecture.md` to show the layered diagram.

**Say:**
> "Let me quickly explain the architecture, because the assignment weighs this heavily. HUZA uses a four-layer architecture: presentation, application (Riverpod providers), domain (pure Dart models), and data (repositories that own the Firebase imports). The domain layer has zero Firebase imports — it's testable in pure Dart."

> "Why Riverpod? Three reasons. One — it's compile-safe. Two — StreamProvider maps one-to-one onto Firestore's `.snapshots()` cursors, which is exactly what a real-time app needs. Three — family providers like `opportunityByIdProvider(id)` let each screen ask for exactly the data it needs, keyed by an argument."

*Show the folder tree quickly.*

> "The codebase is feature-first, not layer-first. Adding a new feature — say, chat — means creating a new `features/chat/` folder with its own data, domain, and presentation slice. Existing features don't need to change. That's how the architecture scales."

*Optionally show `firestore.rules`.*

> "On the backend side — security rules enforce every access decision. Startups can't self-verify; students can't tamper with their application status; the applicationCount can be bumped only by that exact field, nothing else. And the applications rule is a pure per-doc field check, not a cross-collection `get()` — which is what makes Firestore list queries scale."

---

## Scene 8 — 9:00 to 10:00 — Wrap up and challenges

**On-screen:** Emulator on any screen.

**Say:**
> "The application meets every minimum requirement — auth, startup profiles, opportunity posting, search, application submission, real-time updates, Firebase persistence, and proper state management. Beyond that, I added three originality features: the startup verification workflow, skill-matched recommendations, and bookmarking."

> "The biggest challenge I hit was a subtle Firestore rules issue — using `get()` inside a rule works for single-document reads but breaks on list queries because of a per-query budget. I fixed it by denormalising the startup's owner UID onto each application, which reduces the rule to a pure per-doc field check. It's the kind of trade-off you only learn by hitting it."

> "The full report has the architecture diagram, the Firestore schema, the security rules, all challenges and lessons, and future improvements. Thanks for watching."

---

## Post-recording checklist

- Video length: 7–10 min (aim for 8:30 as a safe middle).
- Export as MP4 or MOV.
- File name: `Mwizera_FinalFlutterProject_demo.mp4`.
- If uploading to Google Drive or YouTube (unlisted), grab the shareable link and paste it into the Canvas submission alongside the PDF and repo link.
