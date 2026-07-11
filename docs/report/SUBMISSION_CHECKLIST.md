# HUZA — Submission Checklist

Everything to do before uploading to Canvas.

---

## 1. Take screenshots for the report (5 min)

You need at least these for the report. Run the app on emulator and press **Cmd+S** on the Android emulator to save each screenshot to your Desktop, then move all screenshots into `docs/report/screenshots/`.

Suggested screenshots (in order):
1. Login screen
2. Register + Onboarding role picker
3. Student onboarding (skills / interests picker)
4. Home screen with recommended cards populated
5. Explore screen with a filter active
6. Opportunity detail screen
7. Apply form (partially filled)
8. My Applications tabbed view (Applied tab)
9. Profile screen (with stats + skills)
10. Startup — Create Startup form
11. Startup — Dashboard (verified state, opportunity listed)
12. Startup — Post Opportunity form
13. Startup — Applicants view with a status change button
14. Admin — Verification queue (with a pending startup)
15. Firebase Console — Firestore data (showing a doc live in a collection)
16. Firebase Console — Firestore Rules tab (showing the deployed rules)

Rename each file after saving, e.g. `01_login.png`, `02_register.png`, etc.

---

## 2. Convert the report to PDF

The report is `docs/report/report.md`. Two options:

### Option A — Google Docs (fastest, recommended)

1. Open https://docs.google.com/document/create
2. Copy the **entire contents** of `report.md` into the doc
3. Manually apply formatting:
   - `#` headings → Heading 1
   - `##` → Heading 2
   - `###` → Heading 3
   - Code blocks: paste, select, change font to **Consolas** or **Courier New**, background to light grey
4. Insert your screenshots at the relevant sections (see the mapping below)
5. **File → Download → PDF (.pdf)**

**Where to insert each screenshot:**
- After Section 5.1 (Student flow): screenshots 4, 5, 6, 7, 8, 9
- After Section 5.2 (Startup founder flow): screenshots 10, 11, 12, 13
- After Section 5.3 (Admin flow): screenshot 14
- After Section 3.1 (Firestore data model): screenshot 15
- After Section 3.3 (Security rules): screenshot 16
- After Section 6 (UI/UX): screenshots 1, 2, 3

### Option B — Pandoc (if you have it or want a nicer look)

```bash
# One-time install
brew install pandoc basictex

# Convert
cd docs/report
pandoc report.md -o Mwizera_FinalFlutterProject.pdf \
  --pdf-engine=xelatex \
  -V geometry:margin=1in \
  -V mainfont="Helvetica Neue"
```

For screenshots, use Markdown image syntax in the report before running pandoc:
```markdown
![Home screen with recommendations](screenshots/04_home.png)
```

---

## 3. Rename everything per the assignment spec

The brief says filename format: `StudentName_FinalFlutterProject`.

- **PDF:** `Mwizera_FinalFlutterProject.pdf`
- **Video:** `Mwizera_FinalFlutterProject_demo.mp4` (or link)
- **GitHub repo name:** `Mwizera_FinalFlutterProject` — or keep `huza` and just link to it; either works.

---

## 4. Push to GitHub

From the terminal, in the project root:

```bash
cd /Users/mwizera/Desktop/DATA/ALU/SPECIALISATION/TRIMESTER-1/MOBILE-DEVELOPMENT/FORMATIVE_ASSIGNMENT

# If not already a repo
git init
git branch -M main

# .gitignore — make sure this exists (it should from flutter create)
# Confirm: huza/.gitignore already excludes build/, .dart_tool/, .flutter-plugins-dependencies

# But you MUST also ignore these secrets:
cat > .gitignore <<'EOF'
# macOS
.DS_Store

# Flutter build outputs (already covered in huza/.gitignore but repeat here)
huza/build/
huza/.dart_tool/
huza/.flutter-plugins
huza/.flutter-plugins-dependencies
huza/.metadata

# Firebase config — DO NOT commit google-services.json publicly if the repo is public,
# but for graded work with an unlisted repo it's fine.
# If your repo is public, uncomment the next two lines:
# huza/android/app/google-services.json
# huza/lib/firebase_options.dart

# The PDF assignment brief
"Individual Assignment 2.pdf"
EOF

git add .
git status  # review what's being staged
git commit -m "Initial commit — HUZA final Flutter project"

# Create the repo on GitHub via https://github.com/new
#   Repo name: Mwizera_FinalFlutterProject (or huza)
#   Description: Individual Assignment 2 — Mobile Development
#   Set: Private OR Public (either is fine for grading)

# Then push
git remote add origin git@github.com:YOUR-USERNAME/Mwizera_FinalFlutterProject.git
git push -u origin main
```

**Verify on GitHub:** README appears, `huza/lib/` folder is visible, `docs/` folder is visible.

---

## 5. Record the demo video

Follow `docs/report/demo_video_script.md` — it has a minute-by-minute script.

**Tools:**
- Emulator screen: QuickTime Player → File → New Movie Recording → set source to your Android emulator, or Android's built-in screen recording (swipe down → Screen record).
- If you want to include your voice: QuickTime lets you record system audio + your mic simultaneously.

**Length target:** 7–10 minutes. If under 7, add architecture explanation; if over 10, cut Scene 3 (verification) to be faster.

**Export:** Save as `.mp4` or `.mov`.

**Where to host:**
- Upload directly to Canvas as an attachment (check the file size limit)
- OR upload to Google Drive → get share link → set link to "Anyone with the link can view" → paste link into your Canvas submission
- OR upload as an unlisted video on YouTube

---

## 6. Canvas submission

The assignment brief lists three deliverables:

1. **GitHub repository link** — paste the URL from step 4
2. **Demo video (7–10 min)** — either an uploaded file or the share link
3. **Technical report (PDF)** — the file from step 2

Submit all three in the same submission.

---

## 7. Pre-flight checks (do these before you hit Submit)

- [ ] `flutter analyze` still reports "No issues found!"
- [ ] `flutter test` — all 29 tests pass
- [ ] `flutter run` boots successfully on the emulator
- [ ] End-to-end smoke test: register → onboarding → home → apply → applications tab all work
- [ ] Report PDF opens correctly, all screenshots visible, no missing sections
- [ ] Video plays end-to-end without cuts or audio drops
- [ ] GitHub repo link is accessible in a private window (not just because you're logged in)
- [ ] Filename convention: `Mwizera_FinalFlutterProject.pdf` and `_demo.mp4`
- [ ] `docs/schema.md` and the deployed rules match (they should — I kept them in sync)

---

## 8. If something breaks in the last hour

**Emulator won't start** → try `flutter emulators --launch <emulator-id>` from terminal, or `flutter devices` to see what's available. If Android Studio, open AVD Manager.

**Firebase permission errors** → confirm you're logged in as the right account: sign out of the app and start over.

**`flutter run` fails** → run `flutter clean && flutter pub get` and try again.

**Report PDF missing sections** → open the .md in a Markdown preview (VS Code has one built in — `Cmd+Shift+V`) to make sure the source is complete before copying to Docs.
