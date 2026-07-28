# CareerHub — Week 1, Day 1: The Job Model & First Widget

## Part 1 — Written Decisions

### Question 1 — Nullability decisions

| Field | Decision | Domain justification |
|---|---|---|
| `title` | Non-nullable | A listing without a title isn't a listing a JobSeeker can identify or search for — CareerHub cannot publish a job with no name. |
| `company` | Non-nullable | Every job belongs to an Employer account that created it; a job with no company is an orphaned record, not a real posting. |
| `location` | Non-nullable | Every published listing must state where the work happens, even if the answer is "Remote" — CareerHub treats "location not yet decided" as a draft, not a live job, so a `Job` instance always has one. |
| `salary` | Nullable | An employer may choose not to disclose salary to keep negotiating room or match local hiring norms of pay confidentiality. |
| `closingDate` | Nullable | Some employers run rolling/ongoing recruitment with no fixed deadline — this isn't missing data, it's a deliberate hiring pattern for a fully live, non-draft listing. |
| `description` | Non-nullable | A listing without a description gives a JobSeeker nothing to evaluate; CareerHub requires the role to be described before it counts as a real, publishable job. |
| `employmentType` | Non-nullable | A JobSeeker filters and decides whether to apply based on full-time/part-time/contract — this is core enough that CareerHub should require it before a listing goes live. |
| `isOpen` | Non-nullable | Every job, at every moment, is either accepting applications or not — there is no real-world "unknown" status for whether a listing is open. |

**Note on this revision:** `location` and `description` were initially modeled as nullable to cover in-progress drafts. On reflection, that conflates two different things: "a job that genuinely has no fixed answer for this field" (true of `closingDate`, for rolling recruitment) versus "a job that isn't finished being written yet" (true of drafts). A `Job` in this model represents a published, live listing — an incomplete draft is a different concern that would be better modeled as its own type later, rather than by relaxing `Job`'s required fields. Under that framing, `closingDate` stays nullable on its own merits, while `location` and `description` are required.

**Most dangerous field to render without a null check:** `salary`. If a developer forgets to check for null and instead interpolates the raw field directly (e.g. `"R$salary per month"`), a JobSeeker browsing listings would see literally **"R null per month"** on the job card. This is worse than a crash in one specific way: it doesn't fail loudly, it fails silently and looks like a real number — a candidate could reasonably read "null" as a currency figure they don't recognize, or assume the company is being deliberately evasive, damaging trust in both the listing and the platform. A `closingDate` null-check failure would likely throw at the format-call site and be caught in QA; a rendered "null" string ships straight to production users.

### Question 2 — The salary type decision

**Chosen type: `double?`**

I predict the CareerHub API will return salary as a numeric field (or `null`) rather than a pre-formatted string, because backend systems that model money almost always keep the raw number as the source of truth — it's what lets the database index, aggregate, and range-filter on pay ("jobs paying above R30,000"), none of which is possible if the API bakes formatting and currency symbols into a string server-side. A `String` field would force every consumer of the API (web, mobile, future admin dashboards) to parse the same formatted text back out if they ever need the number again, which is fragile and duplicative.

Keeping `salary` as `double?` on the model means the raw number stays available for Week 3 sorting/filtering features, while the **user never touches the raw field directly** — they see the output of `displaySalary`, a getter that owns all formatting logic in one place. When salary is confidential, the API is expected to simply omit the field or return `null`, which maps directly onto Dart's `null` — no magic sentinel values like `-1` or `"N/A"` are needed. `displaySalary` checks for `null` and returns `"Market-related"`; everywhere else in the app that needs a number (sorting, filtering, min/max range display) can use `salary` directly without re-parsing a string.

### Question 3 — Status representation

**Chosen approach: `bool isOpen`**

**Main limitation:** A boolean can only distinguish two states, but CareerHub actually has four (`Active`, `Closed`, `Draft`, `Expired`). Collapsing all of "closed by employer," "expired past its closing date," and "still being drafted" into a single `isOpen = false` throws away information the UI needs — an Employer reviewing their own listings has no way to tell *why* a job isn't currently open, and a JobSeeker could theoretically see a `Draft` job if a filter only checks `isOpen == true` incorrectly, since drafts and closed jobs are indistinguishable by this field alone.

**Week 2 Day 2 feature that fixes this:** an **`enum`** (e.g. `enum JobStatus { active, closed, draft, expired }`). It is better because it lets the model represent exactly the fixed set of real-world states as named, type-checked values, and Dart's exhaustive `switch` will force every place that branches on status to explicitly handle all four cases — so a new status can never silently fall through unhandled the way an extra `bool` combination could.

### Question 4 — Named constructor justification

**`Job.closed`** — When an employer manually closes a listing (position filled) or its closing date passes, CareerHub needs to guarantee `isOpen` is set to `false` every time this happens; a named constructor encodes that state transition as a single guaranteed step, rather than relying on every call site to remember to pass `isOpen: false` explicitly alongside the default constructor.

**`Job.remote`** — When a company posts a fully remote role, CareerHub's business rule is that the listing has no physical office regardless of where the company itself is headquartered; a named constructor enforces `location` is always exactly `"Remote"` for this class of job, preventing inconsistent free-text entries like `"remote"`, `"Remote (SA)"`, or `"WFH"` that would break location-based filtering later.

## Part 3 — Theming

**Seed colour: `Colors.teal`.** I picked teal over the default Flutter blue because a job platform needs to read as trustworthy and calm (blue's territory, since users are making career decisions) without feeling as generic and corporate-cold as pure blue — teal keeps that trust while adding a touch of green's association with growth and opportunity, which fits a platform about advancing someone's career.

---

# Assignment-1.2 — CareerHub: Responsive List & Adaptive Theme

## Part 1 — Written Decisions

### Question 1 — The constraint your current layout depends on

`Scaffold` gives its `body` a **bounded but loose** constraint — a finite `maxHeight`/`maxWidth` equal to the available screen space (minus the app bar, bottom nav, etc.), with `minHeight: 0`. A `ListView.builder` placed directly as that `body` uses that bounded `maxHeight` as its viewport extent and scrolls internally — it never needs to know its *total* content height in advance, only how tall a window onto that content should be, and `Scaffold` hands it exactly that.

The moment `ListView.builder` is nested inside a `Column` instead, the rule changes: `Column` passes each non-flexible child a **loose constraint with unbounded `maxHeight`** along the main axis, because it has no default way to decide how much of its own bounded height budget to give any one child — it tells each child "take whatever height you need." A scrolling viewport cannot resolve that: it needs a finite extent to compute how much content fits in the visible window, and being told "your height can be infinite" produces the runtime error *"Vertical viewport was given unbounded height."* The chip row survives specifically because `SingleChildScrollView` wrapping a `Row` sizes itself to its own intrinsic content height regardless of an unbounded axis — `ListView` cannot do the same.

**The fix:** wrap `ListView.builder` in **`Expanded`**. `Expanded` forces `Column` to compute the remaining bounded space (screen height minus the chip row's height) and hand that down as a *tight*, bounded constraint — restoring the same kind of constraint `ListView.builder` had when it was `Scaffold`'s direct child.

### Question 2 — The grid cell problem

**2a. Content inventory.** Required (always rendered): title, company, location, employment type, and `displaySalary` (never blank — it's either a formatted number or the literal string "Market-related," but the `Text` widget itself is always present). Conditional: only `job.closingDate`, the sole nullable field remaining on the model.

One finding worth flagging: in the current layout, salary and closing-date sit in the *same* `Row` (`mainAxisAlignment: spaceBetween`), and a `Row`'s height is set by its tallest child — the salary text (14px, bold) is already taller than the closing-date text (12px). So that row's height doesn't change whether `closingDate` is present or absent; only its width usage does. The real source of height variance is `description`, which has `maxLines: 2` but no minimum, so it renders as 1 line or 2 depending on content length. Separately, this audit surfaced a real defect: `title` has **no `maxLines` cap at all** — an unusually long title could wrap past any fixed cell height.

Rough estimate (16px outer padding × 2, font-size × ~1.2 line-height, plus each `SizedBox` gap in the file):

| Region | Height |
|---|---|
| Outer padding (16 + 16) | 32px |
| Title row (18px font, chip ~22px) | ~24px |
| Gap | 2px |
| Company (14px font) | ~17px |
| Gap | 10px |
| Location/type row | ~16px |
| Gap | 8px |
| Description — 1 line vs 2 lines | ~16px vs ~31px |
| Gap | 10px |
| Salary/closing row | ~17px |

**Minimum height ≈ 152px. Maximum ≈ 167px** — a ~15px swing, much smaller than a typical estimate, precisely because `location`/`description` are non-nullable on this model and `displaySalary`'s fallback keeps that row always populated.

**2b. childAspectRatio.** The brief's own numbers conflict: the grid only replaces the list at ≥600px, but asks for sizing based on a 390px phone width — a width the grid will never actually render at. Sizing from the real breakpoint instead: at exactly 600px with 2 columns, 16px outer padding, and 8px inter-item spacing, each cell's width is `(600 − 32 − 8) / 2 = 280px`. Target cell height: the maximum card content height (167px) + `Card` margin (6px top + 6px bottom = 12px) + a small buffer against estimate error (~10px) ≈ **190px**.

`childAspectRatio = 280 ÷ 190 ≈ 1.47` → chosen value: **1.5** (a clean number, slightly generous rather than a tight fit).

**2c. Overflow behaviour.** Unlike `ListView`, which sizes itself to content, `GridView` forces every cell to the same fixed height derived from `childAspectRatio`. If a card's real content exceeds that fixed height, Flutter cannot let it spill gracefully — the inner `Column` overflows its bounds, producing the yellow-and-black debug overflow warning, or silently painting past the cell boundary in release mode. **This is not acceptable** — it's the same "must not break for any valid Job" standard from Assignment 1.1, just manifesting as a layout defect instead of a crash. Fix: add `maxLines: 1, overflow: TextOverflow.ellipsis` to the title, matching what `description` already does — once every variable-height element has a hard cap, minimum and maximum height converge, and the overflow scenario becomes structurally impossible rather than something the aspect-ratio math has to hope it avoided.

### Question 3 — Dark mode breakage audit

**Already theme-referenced:** the title, company, and location/employment-type `TextStyle`s specify only `fontSize`/`fontWeight`, no `color` — they inherit through `DefaultTextStyle` from `Theme.of(context).textTheme`, which is itself derived from `colorScheme`. These adapt to dark mode automatically with no code change.

**Hardcoded, need fixing:**

| Hardcoded value | Where | Replace with | Why this role is semantically correct |
|---|---|---|---|
| `Colors.black54` | company caption, closing-date text | `colorScheme.onSurfaceVariant` | M3's designated role for lower-emphasis supporting text on a surface — the specific slot reserved for de-emphasized metadata, which is exactly what a caption line is. |
| `Colors.black45` | location/work-type icons | `colorScheme.onSurfaceVariant` | Pairing icons to the same role as the muted text beside them keeps icon+label reading as one visual unit at one emphasis level, rather than two greys that could drift apart under a different theme. |
| `Colors.black87` | description body text | `colorScheme.onSurface` | Primary readable content directly on the card's surface — the role M3 reserves for full-emphasis text meant to be read, not skimmed. |
| `Colors.green.shade700` | `_StatusChip` (open) | `colorScheme.tertiary` | M3 has no dedicated "success" role — its four accent roles are primary/secondary/tertiary/error. `tertiary` is explicitly meant for an accent distinct from the brand's primary color, the standard place for a positive/affirmative signal that is neither the brand color nor an error. |
| `Colors.red.shade700` | `_StatusChip` (closed) | `colorScheme.error` | Exact, not approximate: `error` exists specifically for a blocked/negative state the user needs to notice — precisely what "you cannot apply to this job" is. |
| `color.withOpacity(0.1)` background | `_StatusChip` container | `colorScheme.tertiaryContainer` / `colorScheme.errorContainer` | The bigger fix: M3 ships pre-computed "container" tones designed exactly for badge/chip backgrounds, tuned per-brightness. A manually computed `withOpacity(0.1)` on a fixed color looks fine in light mode and reads as a barely-visible smudge in dark mode, since opacity math doesn't account for the surface underneath going dark. |

The actual fix for `_StatusChip` isn't a straight red/green → error/tertiary swap — it's replacing the background+border with the matching `*Container` roles and text/icon color with the matching `on*Container` role, which is the idiomatic M3 pattern for a chip like this.

### Question 4 — The extraction decision

**Candidate: `_StatusChip`** — already partially extracted as a private class inside `job_card.dart`, so Part 3's job is to promote it, not invent it.

1. **Single responsibility, under 5 words:** ✓ — "displays open/closed status."
2. **Rendered in more than one place:** ✓ — the same open/closed signal will be needed the moment there's an Employer-facing "manage my listings" screen, a search-results view, or an application-tracking dashboard.
3. **Testable in isolation:** ✓ — it takes a single `bool`, not a `Job`; a widget test can render `_StatusChip(isOpen: true)` and `_StatusChip(isOpen: false)` directly with no dependency on `JobCard`'s state or a real `Job` instance.

All three criteria are satisfied.

**Cost of not extracting:** not line count — consistency risk. The color-role mapping from Question 3 exists in exactly one place today. The moment a second screen needs the same badge, that logic either gets copy-pasted (and the two copies will drift the first time someone tweaks one without remembering the other exists), or that screen has to pull in the whole `JobCard` just to borrow a fragment of it. A single visual vocabulary for "is this thing open" either lives in one testable, reusable place, or it doesn't — there's no middle ground once it's needed twice.

## Part 3 — System-Aware Theming

### 3a/3b — Implementation notes

- `main.dart` now declares both `theme` and `darkTheme` from the **same seed colour** (`Colors.teal`, matching Assignment 1.1's choice), differing only in `brightness`, with `themeMode: ThemeMode.system` so the app follows the device setting automatically.
- `JobStatusBadge` was promoted out of `job_card.dart` into its own file, `lib/widgets/job_status_badge.dart`, per the Question 4 extraction decision. Its background/text colours moved from the `withOpacity(0.1)` + hand-picked green/red from Assignment 1.1 to `colorScheme.tertiaryContainer`/`onTertiaryContainer` (open) and `colorScheme.errorContainer`/`onErrorContainer` (closed) — the M3-native container roles identified in the Question 3 audit, which are pre-tuned per brightness rather than being opacity math applied to a fixed colour.
- `JobCard` no longer contains any `Colors.*` literal or any `TextStyle(fontSize: ..., fontWeight: ...)` construction. Every text element now pulls from `Theme.of(context).textTheme` (`titleMedium` for the job title, `bodyMedium` for company/description/salary, `bodySmall` for location/employment type/closing date), with `colorScheme.onSurfaceVariant` layered on via `.copyWith()` for the de-emphasized captions (company name, closing date) and the two icons.

### 3c — Dark mode verification

I can't run an Android emulator from this environment, so this checklist is what to confirm locally (Settings → Display → Dark theme on the emulator, or your device), rather than a claim that it's already been verified:

- [ ] App bar, card backgrounds, and screen background all switch to their dark M3 tonal variants when the system theme changes — with no code change needed, since none of these are hardcoded.
- [ ] `JobStatusBadge` stays legible in dark mode — `tertiaryContainer`/`errorContainer` are computed per-brightness by `ColorScheme.fromSeed`, so this should hold, but confirm no "light text on light background" surprises.
- [ ] No card element shows a jarring hardcoded colour against the dark surface — since `grep` confirms zero `Colors.*` literals remain in `job_card.dart`, this should be structurally guaranteed, but a visual check catches anything the grep-level audit could have missed (e.g. a default widget colour that isn't obviously theme-derived).
- [ ] Switch back to light mode and confirm the light theme still renders correctly, with nothing left in a dark-mode-only state.

*(Screenshot placeholder — attach here once verified on-device.)*

---

# Assignment-1.3 — CareerHub: Live State & Reactive Filters

*Date: 2026-07-12*

## Part 1 — Written Decisions

### Question 1 — `ref.watch` versus `ref.read`

The distinction exists because `build()` and a callback like `onSelected` have fundamentally different lifetimes and purposes: `build()` runs to *describe the current UI for the current state*, and needs to be re-run automatically whenever that state changes, while a callback runs *once, in response to a single user action*, and its job is to cause a state change, not to keep displaying one. `ref.watch` subscribes the widget to the provider — it registers "rebuild me whenever this value changes" — which is exactly right inside `build()` but actively wrong inside `onSelected`, because a callback is not a widget lifecycle method Riverpod can safely re-invoke; calling `ref.watch` there would try to add a subscription every time the chip is tapped, leaking listeners and throwing in debug mode, since watching is only valid during the widget's own build. `ref.read`, by contrast, does the opposite: it reaches in once, right now, grabs the current value, and creates no subscription at all — perfectly fine for "read the value once so I can update it" inside a callback, but useless inside `build()`, because the widget would render once with whatever the value happened to be at that moment and then never rebuild again when it changed. If I got it backwards, the user would observe two different failures: with `watch` inside `onSelected`, the app would likely crash or throw an assertion error the moment a chip is tapped; with `read` inside `build()`, the app wouldn't crash at all — it would just look broken, since tapping a filter chip would silently do nothing to the visible list, because the widget that renders the jobs was never told to listen for the filter changing.

### Question 2 — Choosing the right provider for each piece of state

| State | Provider type | Justification |
|---|---|---|
| Full list of jobs (async, simulated delay) | `FutureProvider<List<Job>>` | It's a one-shot asynchronous load with no ongoing stream of updates, so it needs exactly the provider type that wraps a `Future` and automatically exposes it to the UI as `AsyncValue<List<Job>>` (loading/data/error) without me writing that state machine by hand. |
| Selected filter chip label | `StateProvider<String>` | It's a single, simple, synchronously-mutable piece of UI state with no async work and no derivation involved, which is precisely the narrow case `StateProvider` exists for. |
| Filtered list (derived) | `Provider<AsyncValue<List<Job>>>` | It's pure computation from two other providers with no state of its own — a plain `Provider` recomputes automatically whenever either of its watched dependencies changes, which is exactly what a derived value should do, and it never needs to be written to directly. |

**The `StateProvider<List<Job>>` + manual update suggestion:** this introduces a **stale-state / cache-invalidation bug** — specifically, a **derived-state synchronization bug**, where a value that should always be a pure function of its inputs is instead stored as its own independent copy that someone has to remember to update, and eventually forgets to. Concretely, in CareerHub: imagine the jobs list refreshes (Week 2's live API call, or even just this week's simulated reload) while the "Full-time" filter is selected. If the filtered list is its own manually-managed `StateProvider`, the developer has to remember to re-run the filter and write the new result into it *every single place* the jobs list can change — miss even one (a pull-to-refresh handler, a retry-after-error button, a background poll), and the user now sees a filtered list that reflects the *old* jobs data even though the underlying job list has already moved on, with no error, no warning, just quietly wrong information sitting on screen until something eventually forces a full rebuild.

### Question 3 — `AsyncValue` and your UI contract

| `AsyncValue` state | What the UI renders | Why |
|---|---|---|
| Loading | A centered `CircularProgressIndicator` | It respects the user by honestly signaling that work is in progress, rather than showing an empty list that could be mistaken for "there are no jobs." |
| Data | The list/grid of `JobCard`s built from the loaded jobs | This is the entire point of the screen — once the data is ready, get out of the way and show it. |
| Error | A centered error message (and, ideally, a retry action) | It respects the user by telling them plainly that something went wrong instead of leaving them staring at a blank or frozen screen with no explanation. |

**The fourth condition:** an **empty result set** — the data arrived successfully, but the *filtered* list has zero items (e.g. a chip is selected whose label matches no job in the current data). If I forget to check for this, the user sees a screen that has silently gone blank the instant they tapped a chip, indistinguishable from a bug or a crash, with nothing telling them whether the app is broken, still loading, or genuinely just has no matching jobs. I handle it by checking `list.isEmpty` inside the `data` branch and rendering an explicit "No jobs match this filter" message instead of an empty `ListView`.

### Question 4 — What your test is about to break, and why

**Note:** the current `test/` file in this project is actually the untouched default Flutter counter-app template (`0`/`1`/`Icons.add`), not a test of `HomeScreen` or job cards — so, strictly, it doesn't check for job cards at all yet. The two failure modes below describe what would happen — and now does happen, in the replacement test — once a real test that pumps `HomeScreen` and checks for job cards exists.

**Failure mode 1 — architecture change to `ConsumerWidget`.** `HomeScreen` (and `_FilterChipRow` under it) now call `ref.watch(...)`, which requires a `WidgetRef` sourced from a `ProviderScope` somewhere above them in the tree. `main.dart` already wraps `CareerHubApp` in `ProviderScope`, so a test that pumps `CareerHubApp` is fine — but a test that pumps `HomeScreen` in isolation (`tester.pumpWidget(const HomeScreen())`) would throw immediately, since there's no `ProviderScope` ancestor to resolve the provider reads. **Fix:** any test pumping `HomeScreen` alone must wrap it — `tester.pumpWidget(const ProviderScope(child: MaterialApp(home: HomeScreen())))` — so the widget tree satisfies the same contract `main.dart` provides in the real app.

**Failure mode 2 — the async loading delay.** The job list now arrives via `FutureProvider` after a simulated 1.5s delay, so the very first frame after `pumpWidget` is the **loading** state — no `JobCard`s exist yet. A test that pumps once and immediately asserts on job cards is checking the UI at the exact moment it's designed to show a spinner, not data — `find.text('Senior Flutter Developer')` (or similar) returns `findsNothing` there, and the test fails, correctly, since the code is honoring the loading state as intended. **Fix:** after `pumpWidget`, call `await tester.pump(const Duration(seconds: 2))` (long enough to clear the 1.5s delay) before asserting the job cards are present — the assertion has to move to after that extra pump, not immediately after the first one.

## Part 2 — Provider Architecture

- `flutter_riverpod` added to `pubspec.yaml`.
- `runApp` in `main.dart` wrapped in `ProviderScope`.
- `lib/providers/job_providers.dart` created, holding all three providers justified in Question 2: `jobsProvider` (`FutureProvider<List<Job>>`), `selectedFilterProvider` (`StateProvider<String>`), and `filteredJobsProvider` (`Provider<AsyncValue<List<Job>>>`).
- The job list is no longer a field on `HomeScreen` — it lives entirely in `jobsProvider`. `HomeScreen` is now a `ConsumerWidget`.
- The simulated network delay is 1.5 seconds (`Future.delayed`), satisfying the "loading state visible for at least one second" requirement.
- The filter predicate matches real `Job` fields: `"Remote"` matches `job.location == 'Remote'`, `"Full-time"` matches `job.employmentType == 'Full-time'`. The seed data guarantees at least one job matches each — `Backend Engineer` (`Job.remote`) satisfies both simultaneously, and `Senior Flutter Developer` / `Marketing Coordinator` also satisfy `"Full-time"`.
- `test/home_screen_test.dart` replaces the default counter-app stub with tests that account for both failure modes above.

---

# CareerHub — Routing Decisions

## Part 1 — Written Decisions
**Date: 2026-07-13 (corrected 2026-07-14 to match the implemented router — see note below)**

**Correction note:** the version of this section originally written on 2026-07-13 described a three-tab design (Jobs/Saved/Profile) with the job detail screen pushed *outside* the shell via `parentNavigatorKey`, and claimed GoRouter needed an extra `pump()` to resolve its initial route. Neither matches what was actually built: the shipped router has **two tabs** (Jobs, Profile), the job detail route is nested **inside** the Jobs branch (no `parentNavigatorKey`, NavigationBar stays visible), and the widget test asserts the loading spinner immediately after `pumpWidget` with no extra resolution pump required. This revision replaces those answers with ones that match the code as built.

These decisions are made based on the actual Riverpod/Job model codebase
(`Job`, `jobsProvider`, `selectedFilterProvider`, `filteredJobsProvider`,
`HomeScreen`, `JobCard`) and the router as implemented in
`lib/router/app_router.dart` and `lib/widgets/scaffold_with_nav_bar.dart`.

---

### QUESTION 1 — Route Tree

CareerHub currently has two top-level destinations, each an always-reachable
tab (Jobs, Profile), plus one drill-in screen (job detail) that is nested
under the Jobs tab rather than being a separate top-level destination.

```
StatefulShellRoute  (bottom NavigationBar lives here)                       [SHELL ROOT]
│
├── Branch 0 — Jobs tab
│   └── /jobs                              HomeScreen                      [INSIDE shell]
│         └── /jobs/:jobId                 JobDetailScreen                  [INSIDE shell]
│                                           (nested under /jobs, rendered
│                                            in the jobs branch's own
│                                            navigator — NavigationBar
│                                            stays visible)
│
└── Branch 1 — Profile tab
    └── /profile                           ProfileScreen                  [INSIDE shell]
```

**Table form:**

| Path            | Screen              | Inside / Outside Shell |
|-----------------|----------------------|-------------------------|
| `/jobs`         | HomeScreen            | Inside (Jobs tab)      |
| `/jobs/:jobId`  | JobDetailScreen       | Inside (Jobs tab)      |
| `/profile`      | ProfileScreen         | Inside (Profile tab)   |

There is no `/` route or redirect declared — `GoRouter.initialLocation` is
set directly to `/jobs`, so the app never actually resolves a bare `/` in
normal use. There is also no Saved tab yet; that's a future addition, not
part of this build.

**Is the job detail screen inside or outside the shell?**

Inside. The `NavigationBar` stays visible on the job detail screen.

*Justification (UX, not code):* Keeping the tab bar present on the detail screen means the user is never trapped one level deep with only a back arrow as their exit — they can jump straight to the Profile tab from the middle of reading a job's details, without first backing out through the list. Job detail here is a lightweight, frequently-opened screen (the user is expected to tap into several job cards per session while comparing them), so forcing a full "back out first" round-trip through the list for every tab switch adds friction to a screen this shallow and this often-visited, for no real benefit in return.

*Real app comparison:* **X (Twitter).** Tapping a tweet opens its detail/thread view, and the bottom tab bar (Home, Search, Notifications, Messages) stays visible the entire time. X's tab bar exists to keep every top-level destination one tap away no matter how deep the user has scrolled into a thread, rather than treating detail views as a fenced-off, tab-bar-free zone. CareerHub's job detail plays the same role: a place the user drops in and out of quickly and often, not a place that needs to fence off the rest of the app.

**What URL is active when the user first opens the app?**
`/jobs` — set directly as `initialLocation` on the `GoRouter`, with no redirect involved.

**What URL is active when they are reading the detail for the third job in the list?**
`/jobs/:jobId`, where `:jobId` is that job's actual `id` field — e.g. `/jobs/3` if the third job happens to carry `id: 3`. It is never the job's position in the currently filtered list (see Question 3 for why those are different things).

**What does the system back button do from the detail screen?**
It pops `/jobs/:jobId` off the Jobs branch's own navigator, revealing `/jobs` underneath — same scroll position, same selected filter chip, NavigationBar visible the entire time since it was never covered, only added to.

**What if the user opened the app directly to `/jobs/3` via a notification tap, then pressed back — where should they land, and does the route tree support it?**

They should land on `/jobs` (the Jobs list). This is supported because `/jobs/:jobId` is declared as a *child* route of `/jobs` inside the branch (as shown in the tree above), not as an unrelated top-level route — GoRouter builds the navigation stack from the URL's route hierarchy, so a direct deep link to `/jobs/3` causes GoRouter to synthesize the full ancestor stack (`/jobs` first, then `/jobs/3` on top) even though the user never manually visited `/jobs` in that session. Without that parent/child relationship, a cold deep link to `/jobs/3` would have nothing beneath it on the stack, and back would exit the app instead of revealing the list.

---

### QUESTION 2 — `context.go` vs `context.push`

| # | Action | Method | Why (in terms of back-button expectation) |
|---|--------|--------|--------------------------------------------|
| a | Tap a job card → detail slides in | `context.go` | Implemented as `context.go('/jobs/${job.id}')`. Because `/jobs/:jobId` is nested under `/jobs`, GoRouter reconstructs the ancestor `/jobs` screen underneath it in the stack even though `go` was used rather than `push` — so the user still gets exactly what they expect: one back-press returns them to the list, unchanged. |
| b | Tap "Profile" tab in NavigationBar | `navigationShell.goBranch(index, ...)` | Not `context.go`/`context.push` at all — `StatefulShellRoute` provides its own API specifically for switching branches. The user expects tapping a tab to switch to that tab's independent stack without stacking a new page on top or losing their place in the tab they're leaving, which is exactly what `goBranch` does. |
| c | "Log Out" button | `context.go` (to `/login`), replacing the whole stack | Once logged out, there is no authenticated state to "undo" back into — `go` moves to a new top-level location and discards the previous stack, so pressing back from the login screen can't reveal a screen that requires a session that no longer exists. |
| d | "Browse Similar Roles" → jobs list with a filter pre-applied | `context.go` to `/jobs` (setting the filter state) | Treated as a repositioning of the one tab the user is already in, not a drill-down — see below for why the alternative is the wrong one. |

**For (d), the wrong choice:** using `context.push` to shove a *second* instance of the jobs-list route on top of the existing `/jobs → /jobs/:jobId` stack. If you do this, the back stack becomes `/jobs → /jobs/:jobId → /jobs (filtered)`, and pressing the system back button from that new filtered list doesn't take the user to their tab — it takes them back to the *original job detail* they just came from, and only after backing out of that again do they reach the original, unfiltered list. The user experiences a "why do I have two job lists stacked on top of each other" moment: repeated back presses feel like they're not going anywhere, filters seem to "stick" across list screens that are actually different route instances, and the stack grows unbounded every time they tap "Browse Similar Roles" from a new detail screen.

---

### QUESTION 3 — Why IDs in URLs, Not Objects or Indices

At the product level, using the job's position in the *currently filtered* list as the URL parameter breaks the one guarantee a URL is supposed to give you: that the same URL means the same thing every time you visit it. A list position is a property of *the view*, not of the job — it changes the instant the filter, sort order, or underlying data changes, while the URL string itself stays exactly the same.

**Scenario 1 — filter chips (Assignment 1.3):** With the "All" chip selected, position 2 (the third card) is *Marketing Coordinator*. Tap the "Full-time" chip — the list re-filters, and position 2 is now *Backend Engineer* (a completely different job, different company, different salary). If the URL for "the third item" were `/jobs/2` in both cases, that single URL string would silently point at two unrelated jobs depending on which chip happened to be selected the moment someone navigated it — including if the app is relaunched with the default filter reset to "All" while a saved/shared link assumed "Full-time" was still active.

**Scenario 2 — data changes underneath the list:** Suppose the user opens the app, sees *Marketing Coordinator* at position 2 under "All," and backgrounds the app to check something else. A new job is posted while they're away, or an existing one is closed and removed from the open-jobs default view. When they return and the list re-fetches, everything shifts by one slot — position 2 is now a brand-new listing that has nothing to do with the *Marketing Coordinator* the user originally meant. Same index, different job, with no filter chip even involved this time.

**Push notification paragraph:** For a position-based URL like "position 2" to correctly reopen *Senior Flutter Developer*'s detail screen from a notification, the app would need to guarantee that, at the exact moment the notification is tapped, the jobs list is loaded with precisely the same underlying data set, in precisely the same order, under precisely the same filter selection that was active when the notification was generated — with no jobs added, removed, reordered, or re-sorted in the interim, and with the app not having been killed and relaunched to its default filter state in between. None of that can be guaranteed: the notification might arrive hours or days after it was generated, the user might tap it after the app process was fully killed (so it launches fresh with the default "All" filter and a brand-new network fetch), and the backend job list is not static — postings close, new ones appear, and sort order can depend on things like "recently posted" that change every time the list is fetched. A stable `id` field on `Job`, independent of any view state, is the only thing that survives all of that.

---

### QUESTION 4 — What the Test Is About to Break, and Why

**What changes when `MaterialApp` becomes `MaterialApp.router`:** `MaterialApp` builds its widget tree directly from a `home` widget — the test's very first pumped frame contains that widget and everything under it, with a single, synchronously-built `Navigator`. `MaterialApp.router` instead hands navigation off to GoRouter's `RouterDelegate`/`RouteInformationParser` pair: the widget that actually gets shown is resolved by GoRouter parsing a location string and building a page for it — one more layer of indirection than a hard-coded `home` widget, plus, with `StatefulShellRoute.indexedStack` in the mix, an added `ScaffoldWithNavBar` layer that introduces genuinely new widgets into the tree (the `NavigationBar` and its "Jobs"/"Profile" labels) alongside the screen the test already knew about.

**Where does the test land, and does it match assertions?** With `initialLocation: '/jobs'` and no redirect logic anywhere in the router, GoRouter resolves straight to `HomeScreen` within the same build pass — confirmed directly by the widget test, which asserts `CircularProgressIndicator` is present immediately after `pumpWidget`, with no extra pump inserted beforehand for route resolution. So the test lands on the correct first screen with no timing gap to account for on the routing side; the only pump still required is the pre-existing one that advances past `jobsProvider`'s simulated 1.5s delay, unchanged from before routing was added.

**Does the test need changes to see the jobs list?** No — the same `find.text(...)`/`find.byType(...)` calls for job cards, status badges, and filter chips still apply once the (already-resolved) route's data loads, since the underlying screen and its Riverpod providers are unchanged. What *did* need to change was adding new assertions for the widgets the shell introduces — confirming `NavigationBar` and its "Jobs"/"Profile" labels are present — and checking those don't collide with any existing `find.text(...)` call (they don't: the AppBar title is the whole string `'CareerHub Jobs'`, not the bare word `'Jobs'`, and `'Profile'` doesn't appear anywhere else in the tree).

---

# Assignment-2.1 — CareerHub: HTTP, Repositories & Code Generation

## Part 1 — Written Decisions

### Question 1 — Why a DTO, not `fromJson` on the Job model

**Field mismatches — API response vs. Flutter `Job` model:**

| API field name | `Job` model field | File that breaks if the API renames this tomorrow (no DTO) |
|---|---|---|
| `job_title` | `title` | `job_card.dart`, `job_detail_screen.dart`, `home_screen.dart` (AppBar/search), `job_providers.dart` (filter predicate) |
| `company_name` | `company` | `job_card.dart`, `job_detail_screen.dart` |
| `job_location` | `location` | `job_card.dart`, `job_detail_screen.dart`, `job_providers.dart` (`"Remote"` filter predicate) |
| `salary_range` | `salary` | `job_card.dart` (`displaySalary` getter), `job_detail_screen.dart`, any future sort/filter-by-pay feature |
| `application_deadline` | `closingDate` | `job_card.dart`, `job_detail_screen.dart` |
| `job_description` | `description` | `job_detail_screen.dart` |
| `job_type` | `employmentType` | `job_card.dart`, `job_providers.dart` (`"Full-time"` filter predicate) |
| `is_active` | `isOpen` | `job_card.dart` (`JobStatusBadge`), `job_providers.dart` |

**Why a DTO limits the blast radius.** With a `JobDto` sitting between the wire format and `Job`, the API's naming choices are only ever read in one place: `JobDto.fromJson`. If the API renames `job_title` to `title` tomorrow, exactly **one file** changes — `job_dto.dart` — because the DTO's job is to absorb whatever the API calls things and hand back a shape whose *names* are decided by me, not by the backend team. `Job` itself, and everything downstream of it (`JobCard`, `HomeScreen`, `JobDetailScreen`, `job_providers.dart`, every widget test), never reads a JSON key at all — they only ever read `Job.title`, which hasn't moved.

Without a DTO — `fromJson` written directly on `Job`, meaning `Job`'s own field names *are* the wire format — the rename forces a choice: either leave `Job.title` mismatched from what the API now calls the field (which defeats the point of ever aligning names in the first place), or rename the Dart field to match, at which point **every file that reads `job.title`** has to change too, because the field itself no longer exists under its old name. That's `job_card.dart`, `job_detail_screen.dart`, `home_screen.dart`, `job_providers.dart`, and every test that constructs or asserts against a `Job`. The DTO turns an app-wide rename into a one-file, one-line diff; skipping it turns the same API change into a multi-file refactor, because the model was never actually insulated from the API — it just looked like it was until the API changed.

**Should the DTO capture fields the `Job` model doesn't expose?** Yes. The API surface and the Week 1 UI decision about what to *show* are two separate concerns, and conflating them means the DTO's shape is only ever "whatever `Job` currently needs," not "what the API actually returns." Six months from now, when a feature like "views this listing has received" or "number of applicants" gets requested, the alternative — a DTO that silently dropped those fields — means re-opening the parsing layer from scratch: re-reading the raw API docs, re-checking exact key names and types, and re-verifying nothing else in that response shape has quietly changed in the interim. Capturing the full API response in the DTO now means that day's work is just "add a field to `Job` and read `dto.viewCount` in the mapper" — the parsing risk is paid once, at the boundary, rather than being re-paid every time a Week 1 decision about what to display gets revisited.

---

### Question 2 — Why the repository owns Dio, not the provider

**Classes calling `ref.watch(jobsProvider)` or `ref.watch(filteredJobsProvider)`:** `HomeScreen` (via `filteredJobsProvider`, to build the list/grid) and `JobDetailScreen` (via `jobsProvider`, to look up a single job by the `:jobId` route parameter — since the URL carries an id, not a `Job` object, per the routing section's Question 3). Of these two callers, **zero** need to know whether the data came from an HTTP call, a local database, or a hardcoded list — both only ever consume `AsyncValue<List<Job>>` and never see a `Dio`, a `Response`, or a JSON map.

**Switching HTTP clients.**

| | Files that change |
|---|---|
| **With repository pattern** | `jobs_repository.dart` (the `Dio` instance and the request/parsing call) — 1 file. If the `Dio` instance itself is constructed in a separate `dio_client.dart` for reuse across repositories, that file changes too — 2 files at most. |
| **Without repository (Dio used directly in `JobsNotifier`)** | `jobs_notifier.dart` changes (the fetch call itself), *and* the widget test's provider override has to change if it was mocking Dio-specific behavior rather than a clean repository interface, *and* any other notifier that happened to construct its own `Dio` instance inline (since there's no single shared place for it) — 2–3+ files, and the count grows with every additional notifier that talks to the network. |

The repository-pattern list is shorter because it draws a hard line between "how do I get the data" (the repository's only job) and "what do I do with the data once I have it" (the notifier's only job) — swapping the *how* never touches the *what*. That distinction matters most on a team: two people can work on `jobs_notifier.dart` (state, filtering logic) and `jobs_repository.dart` (networking) in the same afternoon without ever touching the same file, so there's no merge conflict and no need to coordinate who's editing what. Without the repository, both concerns live in one file, so a networking change and a state-logic change from two different people collide in the same diff.

---

### Question 3 — What `@riverpod` generates, and why the red underline is expected

**What `_$JobsNotifier` is.** It's a base class that doesn't exist yet at the moment the annotation is written — it's the class the `build_runner` code generator is going to produce inside `jobs_notifier.g.dart`, based on reading the `@riverpod` annotation and the shape of the hand-written `JobsNotifier` class beneath it. The red underline is the analyzer correctly reporting that `_$JobsNotifier` has no declaration anywhere in the project *yet* — the code is not broken, the generated file simply hasn't been generated yet. The underline disappears the moment `dart run build_runner build --delete-conflicting-outputs` is run (or, during active development, `dart run build_runner watch --delete-conflicting-outputs` runs it automatically on every save) — that command creates `jobs_notifier.g.dart`, `_$JobsNotifier` exists on disk, and the analyzer resolves it.

**What the generator reads.** Opening `jobs_notifier.g.dart` after running the command shows the generated provider declaration, e.g. `AutoDisposeAsyncNotifierProvider<JobsNotifier, List<Job>>`. The second type parameter, `List<Job>`, is not typed anywhere by hand in the generated file — it's read directly from the **declared return type of `JobsNotifier.build()`** in the hand-written class (`Future<List<Job>> build() { ... }`). The generator strips the `Future`/`FutureOr` wrapper and uses the inner type as the notifier's state type; the class name `JobsNotifier` itself becomes the first type parameter.

**A pre-codegen manual mistake.** Before code generation, a developer writing that provider declaration by hand could type the state type parameter as `AsyncValue<List<Job>>` instead of plain `List<Job>` — i.e., double-wrapping the type the notifier already wraps in `AsyncValue` internally. This compiles cleanly, because `AsyncValue<List<Job>>` is a perfectly valid generic type argument and nothing at compile time checks it against what `build()` actually returns. The bug only surfaces at runtime, the first time a consumer calls `.value` on the resulting `AsyncValue<AsyncValue<List<Job>>>` and gets back another `AsyncValue` instead of a `List<Job>`, throwing a cast error deep inside a widget that expected a list. The generator makes this mistake impossible because there is only ever **one** source of truth for the state type — `build()`'s own return type — and the generated declaration is mechanically derived from it, rather than being a second, independently hand-typed declaration that a person has to remember to keep in sync with the first.

---

### Question 4 — Why the test overrides the provider instead of mocking the network

**The failure path with no API server available.** `Dio` attempts the request, gets no response (no server listening on that host/port in the test environment), and throws — typically a `DioException` wrapping a connection/socket error. That exception propagates up out of the repository call and out of `JobsNotifier.build()`, which is an `async` method. Riverpod's `AsyncNotifier` machinery wraps `build()` in its own try/catch internally, so the thrown exception is **caught by Riverpod itself**, not left as an unhandled exception crashing the test run — the provider's state becomes `AsyncValue.error(...)` rather than the app crashing outright. The widget tree then renders whatever branch the UI has wired up for the error case (an error message, or, if no error branch has been written yet, whatever the `data`/`loading` code falls through to by default). So the test does not fail on an unhandled exception — it fails on an **assertion**: `find.text('Senior Flutter Developer')` (or similar) returns `findsNothing`, because the actual rendered tree is the error state, not the data state the assertion expected.

**What `overrideWith` does, in one sentence.** `overrideWith` replaces only `jobsNotifierProvider`'s own implementation — swapping the real network-backed `build()` for a fake one that returns canned data synchronously — while leaving every other provider and every widget that reads it (`HomeScreen`, `JobDetailScreen`, `filteredJobsProvider`) completely untouched; they keep calling `ref.watch(jobsProvider)` exactly as before and simply receive the override's data instead of a real HTTP response.

**The widget test's single responsibility:** to verify that `HomeScreen` renders the correct widget tree for a given `AsyncValue<List<Job>>` state — loading spinner for loading, job cards for data, error message for error.

Two things it is explicitly **not** responsible for testing:
1. Whether `JobDto.fromJson` correctly maps the API's actual field names onto `Job` — that's a **unit test** on `JobDto`/the repository's parsing logic, run against sample JSON, with no widget tree involved at all.
2. Whether the real CareerHub API actually returns the response shape the DTO expects, and whether the app behaves correctly against the live network — that's an **integration test** (or manual QA against a staging server), since a widget test's `ProviderScope` override deliberately never touches the real network.

## Assignment 2.3 — Local Persistence and Offline-First
_Answered 2026-07-21, before any Part 5+ code was written._

### QUESTION 1 — The two persistence mechanisms and why they are not interchangeable

**Why the jobs list can't live in SharedPreferences.** SharedPreferences only accepts `String`, `bool`, `int`, `double`, and `List<String>` — a `List<Job>` isn't any of those, so the only way to force it in is to serialize it: `jsonEncode` a `List<Map<String, dynamic>>` derived from every `Job` into a single `String`, store that one string under one key, and on every read, `jsonDecode` that string back into a `List<dynamic>` before mapping each entry back into a `Job`. Both `jsonEncode` and `jsonDecode` are synchronous, CPU-bound calls that run on whatever isolate calls them — for a UI app, that's the main isolate, the same one responsible for building widgets, laying out, painting, and responding to touch input. If the jobs list is large, decoding it blocks that isolate for the entire duration of the decode. If the user happens to navigate to the jobs screen while a previous decode is still running (e.g., a background refresh triggered a re-cache write/read cycle), the UI simply cannot process that navigation — no frames get built, no gestures get handled — until the synchronous decode finishes, which shows up to the user as a frozen, unresponsive app rather than a graceful loading state.

**Why the jobs list can't be an arbitrary `List<Job>` in Isar without a schema class.** Isar's storage engine is a binary column store, not a JSON document store — it needs to know, at compile time, the exact byte layout of every field (its type, its offset, whether it's indexed) so it can read and write records without runtime reflection, which Dart's AOT-compiled release builds don't support. The `@collection` annotation plus the code generator are what produce that byte layout: the generator emits a `Schema` object describing every property and its Isar type, a `serialize`/`deserialize` pair that knows how to convert between the Dart object and that binary layout, and a type-safe query-builder extension (`where()`, `filter()`, etc.) built against those exact field names. A plain Dart class has none of this — Isar has no annotation to read, so it has no schema, no generated (de)serializer, and no query API to call against it at all.

**Why a third class, not `@collection` on `JobDto` or `Job`.** `@freezed` generates an abstract class whose real implementation (`_Job`) has a private, generated constructor and exclusively `final` fields — there is no way for external code (including Isar's generator) to construct a bare instance and assign fields onto it after the fact, which is exactly what Isar's generated deserializer needs to do. `@collection`, conversely, requires a plain class with mutable, directly-assignable fields and a default constructor it can call itself. These two requirements are mutually exclusive on the same class, so a fourth, dedicated schema class (`JobCache`) is the only way to satisfy Isar's storage-layer constraints without breaking `Job`'s immutability guarantees.

### QUESTION 2 — Isar's type limitations and your conversion strategy

**Enum handling.** Our `Job` model doesn't currently use a native Dart `enum` for `employmentType` — it's deliberately modeled as a validated `String` with a fixed whitelist (`_validEmploymentTypes`) and a manual fallback (`Job._validateEmploymentType`), which collapses anything unrecognized into `'Unknown'` rather than throwing. This is functionally the same problem the question describes, just solved a layer earlier: rather than storing a Dart enum in Isar and mapping the stored index/name back to an enum member on read (Isar's usual approach via `@enumerated`, which persists the enum's `.name` as a `String` and requires a reverse lookup on deserialization), our schema (`JobCache.employmentType`) stores the already-validated `String` directly, and `_jobFromCache` simply passes it straight back into `Job(...)`. If we did introduce a genuine Dart enum in a future revision, the equivalent strategy would be: annotate the field `@enumerated`, store the enum's name as a string, and on read, look it up against `EnumType.values` with a `.firstWhere(..., orElse: () => EnumType.unknown)` fallback — never a bare `.firstWhere` with no `orElse`, since a stored value from an older app version (before an enum case existed, or after one was renamed/removed) must never crash the read path. A fallback is required, not optional, because the on-device cache can easily grow stale relative to the currently-installed app code — the write happened under one version's enum definition, the read happens under a possibly-different one — and a corrupted single cached record throwing an uncaught error would be a far worse failure mode than silently degrading that one record to an "Unknown" sentinel.

**DateTime handling.** Isar natively supports `DateTime` fields and internally normalizes them to UTC before writing to disk, converting back to local time on read — the `isUtc`/`isLocal` distinction is preserved as part of the type itself, not left for application code to track separately. The risk with the alternative — storing a raw epoch-millisecond `int` — is that an `int` carries no self-describing timezone context at all; it's just a number. The specific failure scenario: suppose a `closingDate` is constructed once via a *local* `DateTime` (e.g., `DateTime(2026, 8, 1)`, interpreted as midnight in whatever the device's timezone happened to be at write time), and its `millisecondsSinceEpoch` is cached as a bare int. If the device's timezone setting later changes — the user travels, or a DST transition occurs between the write and a subsequent read — reconstructing that int via `DateTime.fromMillisecondsSinceEpoch(epoch)` reinterprets it using the device's *current* offset, not the offset in effect when it was written. The result can silently shift the displayed date by an hour (DST) or more (travel across timezones) without any error or warning — the UI just quietly shows the wrong day. Isar's native `DateTime` field avoids this because the UTC/local conversion is handled consistently by the library at both the write and read boundary, rather than depending on an app-code convention that's easy to apply inconsistently across different call sites.

### QUESTION 3 — Initialization order and the provider override pattern

**`WidgetsFlutterBinding.ensureInitialized()`.** This call constructs and registers the singleton `WidgetsBinding` (which composes `GestureBinding`, `SchedulerBinding`, `ServicesBinding`, `PaintingBinding`, `SemanticsBinding`, and `RendererBinding`). Among other things, `ServicesBinding` is what sets up the platform-channel machinery — the `BinaryMessenger` that routes method calls between Dart and the underlying Android/iOS/Windows/etc. native code. Plugins like `path_provider`, `shared_preferences`, and Isar's native storage bindings all communicate through platform channels, so none of them have anywhere to route a call until this binding exists. Calling `getApplicationDocumentsDirectory()` before `ensureInitialized()` throws a `MissingPluginException`, with a message along the lines of `No implementation found for method getApplicationDocumentsDirectory on channel plugins.flutter.io/path_provider` — because the channel the plugin call would normally go out on was never registered, so the engine has no route to hand the invocation to.

**Why placeholder providers throw instead of returning null/a default.** Throwing `UnimplementedError` fails loudly, immediately, and at the exact call site the first time the provider is read without an override — the stack trace points directly at the missing override, which is the fastest possible path to fixing the actual bug. Returning `null` would push the failure downstream to wherever that null eventually gets dereferenced, which could be several layers away from the real cause and would surface as a vague `NoSuchMethodError` instead of a clear "you forgot to override this" message. Returning a plausible-looking default (e.g., a fresh in-memory `SharedPreferences`/`Isar` instance) is worse still — the app would appear to run correctly in testing, with no crash at all, while silently never persisting anything, which is precisely the failure mode this whole assignment exists to prevent, and it would only be discovered much later, likely by a confused user rather than a failing test.

Regarding override timing: `overrideWithValue` takes effect the moment the `ProviderContainer` backing the `ProviderScope` is constructed — in `main()`, `ProviderScope(overrides: [...], child: MyApp())` builds that container with the override list already applied before `runApp()` even hands control to the widget tree. So yes — if some provider's `build()` calls `ref.watch(isarProvider)` synchronously, the override is already visible at that moment, because the override table is populated at container-creation time, strictly before any widget (and therefore any provider read triggered by that widget tree) gets a chance to execute.

**Why not a lazy `FutureProvider<Isar>` instead.** First, it would force every single consumer of `Isar` — not just the one place `Isar.open()` actually happens — to unwrap an `AsyncValue<Isar>` (handling loading/error/data) even though opening only needs to happen once, at startup; that's needless boilerplate spreading an async concern throughout the app for something that's conceptually a one-time setup step. Second, and specifically a runtime-only failure: with the eager pattern, if `Isar.open()` fails (corrupted database file, disk full, schema migration error), that failure happens in one predictable place — `main()`, before `runApp()` — and is immediately visible on every single app launch. With a lazy `FutureProvider`, the same failure would only manifest whenever some widget first happens to read that provider, which could be deep in the navigation stack, at an unpredictable and possibly much later point in the user's session — turning a guaranteed, easy-to-catch startup precondition into a rare, timing-dependent, hard-to-reproduce runtime bug.

### QUESTION 4 — The cache-then-network contract with Riverpod's state machine

**The three state transitions.**

1. **`AsyncLoading()` → `AsyncData(cachedJobs)`** — caused by the line `state = AsyncData(cachedJobs);` (only reached when `getCachedJobs()` returned a non-empty list). This triggers a rebuild of everything watching `jobsProvider` — `filteredJobsProvider` recomputes off the new cached list, and the jobs screen's `.when()` switches from its `loading` arm (`CircularProgressIndicator`) to its `data` arm (the `ListView`/`GridView`), now showing the cached jobs.
2. **`AsyncData(cachedJobs)` → `AsyncData(freshJobs)`** — caused by `build()` completing and returning `data` from the `Success` branch of the `switch`. This is a second, distinct rebuild: the screen never returns to the spinner (it's already showing the `data` arm from transition 1), it just re-renders the same `ListView`/`GridView` with the fresh server data replacing the cached data.
3. **`AsyncLoading()` → `AsyncError(exception)`** — the alternate path, reached only when the cache was empty (nothing was assigned in transition 1) *and* the network call fails, so `build()` throws inside the `Failure` branch. This triggers a rebuild into the `.when()`'s `error` arm — the "Could not load jobs" message and retry button — since there was never any cached or fresh data to fall back on. (Contrast: if the cache *was* non-empty and the network call then fails, there is no third transition at all — the `Failure` branch returns the already-cached list, `build()` settles on the same value it already emitted in transition 1, and the screen shows no visible change whatsoever.)

**What would happen if the notifier threw regardless of a warm cache.** `filteredJobsProvider` derives its value via `jobsAsync.whenData(...)` — `whenData` only transforms the `data` case; `loading` and `error` states pass through completely untouched. So if `JobsNotifier` threw on every network failure (no cache fallback), `filteredJobsProvider` would resolve to `AsyncError(exception)` as well, and the jobs screen's `.when()` would render its `error` arm — replacing a perfectly good, already-visible cached list with the "Could not load jobs" message and a retry button. That would be a real regression: the user had working (if slightly stale) data on screen, and a transient network hiccup would yank it away and show an error instead. Throwing would be the *more* correct choice only in the one case already implemented: when the cache is empty and the network genuinely fails — there, an error is the only honest thing to show, since there's nothing else to offer.

**`isOfflineProvider`'s state at first render, on a cold boot, while already offline.** Since `connectivity_plus`'s stream only emits on a *change* in connectivity — never an initial reading on subscription — `connectivityStreamProvider` starts in `AsyncLoading()` and, critically, if the device was already offline before the app launched (no transition occurs after subscribing), that stream may never emit at all until some future connectivity *change* happens (e.g., toggling airplane mode off and back on). `isOfflineProvider`'s `.when()` returns `false` for the `loading` arm, so at the very first render — and potentially for as long as the device's connectivity state doesn't change again — `isOfflineProvider` evaluates to `false`. The practical effect: on a cold boot while already offline, the user sees the cached job list (correctly, via the cache-then-network path) but with **no offline banner**, since the banner is gated on `isOfflineProvider` being `true`. This is a genuine limitation of the current design worth being upfront about, rather than a scenario it actually handles.

## Assignment-3.2 — Coverage Analysis
**Date:** 2026-07-27

Coverage data below is read directly from `coverage/lcov.info`, generated
by `flutter test --coverage` (widget + unit tests only — the Patrol
integration test in `integration_test/` is not included in this run, per
its own coverage instrumentation requirements).

### Coverage percentages

| File | Lines Found (LF) | Lines Hit (LH) | Coverage |
|---|---|---|---|
| `lib/providers/jobs_notifier.dart` | 12 | 11 | **91.7%** |
| `lib/providers/job_providers.dart` (`filteredJobsProvider`) | 7 | 7 | **100%** |
| `lib/widgets/job_card.dart` | 45 | 36 | **80.0%** |
| `lib/screens/apply_screen.dart` | 51 | 38 | **74.5%** |

### Why each file sits where it does

**`jobs_notifier.dart` — 91.7%.** Only one line (line 22) shows `DA:22,0`
(zero executions) while every surrounding line is hit at least once.
This is the kind of narrow gap mocktail-based unit tests (Parts 3–4) are
supposed to close: the mocktail tests stub `JobsRepository.getJobs()`
with `when()` and can force either a `Success` or a `Failure` result on
demand, so a single uncovered line here almost certainly means one
specific branch — most likely the `Failure` → thrown-exception path, or
one arm of a conditional — wasn't asserted against with `verify()`. This
is the cheapest possible gap to close: a single additional mocktail test
case that stubs the repository to return `Failure` and asserts the
notifier's resulting `AsyncError` state should bring this file to 100%.

**`job_providers.dart` — 100%.** Every line in `filteredJobsProvider`
was executed at least once. This makes sense given the widget test suite
(`test/widget_test.dart`): the first test renders the full, unfiltered
job list (exercising the `'All'` branch), and the second test taps the
`Remote` filter chip (exercising the `'Remote'` branch and, by process of
elimination given four fake jobs of mixed types, the `switch`'s default
`employmentType`-matching arm as well). One caveat: **line** coverage is
not **branch** coverage — the `switch` expression's three case arms sit
on very few physical lines, so 100% line coverage here doesn't
guarantee every individual `case` was independently exercised, only that
every line containing them was reached at least once.

**`job_card.dart` — 80.0%.** The uncovered block is concentrated around
a conditional branch (`DA:98,0`–`DA:105,0`, plus `DA:117,0`–`DA:120,0`)
that never executes with the fake data used in `test/widget_test.dart`.
All four fake jobs in `_FakeJobsNotifier` are created with
`closingDate: null`, so any code path in `JobCard` that only renders when
a job *has* a closing date (e.g. a "Closes on ..." label) is
structurally unreachable with the current fake dataset — not because the
code is broken, but because no widget test supplies a job with a
non-null `closingDate`. Closing this gap doesn't need Patrol or a new
test layer — it needs one more entry in `_FakeJobsNotifier`'s hardcoded
list with a real `closingDate` value.

**`apply_screen.dart` — 74.5%.** This is the most structurally
significant gap, and it splits cleanly along the same line the
assignment's Question 3 draws between widget tests and Patrol.

Uncovered lines fall into two groups:

1. **The successful-submission branch inside `submit()`** — the lines
   that only run when `formKey.currentState!.saveAndValidate()` returns
   `true`: building the `values` map, the `debugPrint`, the
   `ScaffoldMessenger.showSnackBar` call, and `Navigator.pop()`. The
   coverage data shows `saveAndValidate()` itself *was* called (its own
   line has hits), but every line inside the `if (isValid)` block has
   zero — meaning every widget-test attempt to submit resulted in an
   *invalid* form, and the success path never ran.

2. **The business-rule bodies of three custom field validators**: the
   non-negative-number check inside `years_experience`'s validator, the
   past-date check inside `start_date`'s validator, and the
   must-be-checked check inside the `terms` checkbox's validator. All
   three sit behind `FormBuilderValidators.compose([required(), ...])`
   (or an equivalent required check), which short-circuits — if the
   field is left empty, `required()` fails first and the custom closure
   after it never runs at all.

Both groups trace back to the same root cause: **no widget test ever
successfully sets the `start_date` field**, because doing so means
tapping into a real `FormBuilderDateTimePicker`/`showDatePicker` calendar
grid and selecting a specific day cell — exactly the interaction Question
3 identifies as unreliable in a headless widget-test engine, since
`tester.tap()` can't reliably target a day cell across different screen
sizes, calendar layouts, and current dates without either the real
platform rendering a Patrol test runs against, or fragile hardcoded
coordinates that break the moment the current date rolls into a
different calendar layout. Without a real date ever entered, the form
can never fully validate, `submit()`'s success branch can never run, and
the two other business-rule validators downstream of it never get
exercised either.

This is precisely the boundary the test pyramid is supposed to enforce,
not paper over: the **Patrol integration test** (Part 7) is what
actually drives a real date-picker selection against the compiled app
and confirms `ApplyScreen`'s full valid-submission flow end-to-end,
including the `'Application submitted!'` `SnackBar`. Widget tests are
the right tool for asserting `ApplyScreen`'s static structure, field
labels, and validation-error *messages* in isolation; they are the wrong
tool for asserting the date picker's actual selection behavior, and this
coverage gap is the expected, correct division of labor between the two
layers — not a deficiency to be closed by writing more widget tests.

---

# Assignment-3.3 — CareerHub: CI/CD Release Pipeline

## Part 1 — Written Decisions

### Question 1 — The asset-extraction risk in a `--dart-define` release pipeline

**Tool:** `apktool` (or, in the simplest case, plain `unzip` — an APK/AAB is a
zip archive, and its asset directory is not encrypted). Either one decompiles
a shipped release build back into its component files in seconds, with no
access to the app's source and no special privileges beyond having downloaded
the public build.

**The risk, specifically.** `--dart-define-from-file=config.prod.json` only
*reads* that file at build time to populate `String.fromEnvironment`/
`bool.fromEnvironment` compile-time constants that get baked directly into
the Dart AOT snapshot — the JSON file itself is never copied anywhere in that
path, and nothing in the shipped binary contains it verbatim. Declaring the
same file under `pubspec.yaml`'s `flutter: assets:` list instead — an easy
mistake for a future contributor to make "for convenience," since Flutter
assets are the familiar way to bundle any other file — ships the literal
file, byte-for-byte, inside `assets/flutter_assets/` in the public APK/AAB.
`apktool` (or `unzip`) then extracts it in plain text from any downloaded
copy of the app, no reverse engineering of compiled code required at all.

**CareerHub scenario.** `config.prod.json` carries `API_BASE_URL` today, and
will carry crash-reporting configuration once Part 7's commented-out
`FirebaseCrashlytics`/Sentry call is wired up. If it were ever added to
`assets:`, extracting it from a public release build would hand an attacker
CareerHub's exact production API endpoint — enough to probe `/api/v1/*`
routes directly, bypassing whatever assumptions the app's own request
shaping makes about client behaviour — and, once Part 7 is filled in, a live
crash-reporting DSN, which is usually not treated as secret by Firebase/Sentry
themselves but is enough to flood that project's event quota with fabricated
crash reports.

**Downstream systems affected:** the production API server (direct,
unthrottled-by-app-logic probing becomes trivial) and, once crash reporting
is wired up, the Firebase Crashlytics/Sentry project backing it (event-quota
abuse from a leaked DSN).

**CI safeguard already in place.** `config.dev.json` and `config.prod.json`
are both listed in `.gitignore` and are written fresh from GitHub secrets by
`release.yml` at build time — they never touch git history, so they can't
leak via `git clone` or a GitHub code search.

**What `.gitignore` doesn't cover, and the additional prevention step.**
`.gitignore` only stops the file from being *committed* — it does nothing to
stop a developer from later adding a `config.prod.json` entry under
`flutter: assets:` in `pubspec.yaml`, at which point the release workflow
would happily bundle real production secrets into a public download without
the file ever appearing in git history at all. The additional safeguard:
a CI step in `release.yml`, run before the build step, that greps
`pubspec.yaml`'s `assets:` block for `config.dev.json`/`config.prod.json`
and fails the job immediately if either is found — turning an easy-to-miss
code-review oversight into a hard CI failure the moment someone makes that
mistake, instead of relying on someone thinking to run `apktool` against an
already-shipped release build to catch it after the fact.

### Question 2 — Status code → message → navigation mapping

| Status | Message shown | Navigation / UI action | User-recoverable? |
|---|---|---|---|
| `null` + `DioExceptionType.connectionError` | "Could not reach the server. Check your internet connection." | Stay on screen, show retry | Yes — reconnect, retry |
| `null` + `DioExceptionType.connectionTimeout` / `receiveTimeout` | "The connection timed out. Please try again." | Stay on screen, show retry | Yes — likely transient, retry |
| `400` | "This submission contains invalid data." | Stay on the form, surface inline | Yes — correct the form fields and resubmit |
| `401` | "Your session has expired. Please log in again." | Auto-redirect to `/login` (Part 5) | Yes — but by re-authenticating, not by retrying the same request |
| `403` | "You don't have permission to do that." | Stay on screen, no retry offered | No — retrying as the same account changes nothing |
| `404` | "No jobs were found." | Stay on screen, render as an empty state, not an error banner | N/A — not a failure so much as an empty result |
| `409` | "You have already applied for this position." | Stay on screen, disable/hide Apply | No — the conflict is a true, current state, not something a retry resolves |
| `422` | "This listing is no longer accepting applications." | Stay on screen, disable the form | No — the listing's state changed server-side |
| `503` | "The server is temporarily unavailable. Please try again shortly." | Stay on screen, show retry | Yes — transient server-side outage |
| other non-null | "Something went wrong (status {code})." | Stay on screen, generic retry | Depends on the code |

**Recoverability categorisation.** Two genuinely different buckets, not one
sliding scale: *"the same request will likely succeed if retried"*
(`null`+connection error, `null`+timeout, `503` — nothing about the request
itself was wrong, the network or server was just unavailable a moment ago)
versus *"retrying the identical request changes nothing"* (`400`, `403`,
`409`, `422` — the request itself, the account's permissions, or the
resource's server-side state is the actual problem, and no amount of
retrying fixes any of those). `401` sits in its own third bucket: not
recoverable by retrying the same request, but recoverable by a *different*
action — re-authenticating — which is exactly why it gets a navigation
action (redirect to `/login`) instead of a retry button.

**Why `null` statusCode isn't one case.** A `null` `statusCode` means Dio
never got a response to read a status code *from* — but that collapses two
distinguishable failures that `DioException.type` still tells apart:
`DioExceptionType.connectionError` (no route to the host at all — DNS
failure, airplane mode, no network interface up) versus
`DioExceptionType.connectionTimeout`/`receiveTimeout` (the host was reached,
but didn't respond in time — a slow network or an overloaded server).
Collapsing both into one generic "network error" message loses information
a user could actually act on: "check your connection" only makes sense for
the first case, while the second is better read as "try again in a moment."

### Question 3 — Real-time updates: polling vs. push notifications vs. WebSocket

| Approach | Battery | Bandwidth | Latency |
|---|---|---|---|
| **Polling** (e.g. `Timer.periodic` re-fetching every 30s) | Poor — wakes the network stack on a fixed schedule regardless of whether anything changed | Poor — re-fetches and re-parses the *entire* applications list every interval, even when nothing changed | Bounded by the poll interval; tightening it to cut latency directly worsens battery and bandwidth, so the three properties fight each other |
| **Push notifications** (FCM data message → app wakes → fetch) | Best — rides the OS's single, always-on push channel shared by every app on the device, so CareerHub adds no incremental persistent connection | Good — nothing sent until there's a real update | Good once woken, but the payload is typically just a signal — the app still has to make a follow-up HTTP fetch to get the actual data, and this requires standing up an entire FCM backend integration (device-token registration, server-side push-sending logic) that doesn't exist in this project yet |
| **WebSocket / SignalR** (chosen) | Worse than push (an app-owned persistent socket, not a shared OS channel) but far better than polling — no bytes move at all while nothing is happening, versus polling's fixed-interval re-fetch regardless of change | Best for "notice a change" — the server pushes only on a real state change, no wasted "nothing changed" round trips | Best — sub-second, the server pushes the instant `ApplicationStatusUpdated` fires server-side, with no polling-interval floor and no dependence on a third-party push service's delivery latency |

**Chosen approach and deciding factor:** SignalR over a WebSocket
(`signalr_netcore`). The deciding factor is that the assignment's own
backend already exposes a SignalR hub at `/hubs/applications` — meaning the
backend-side investment this needs (a hub) is already the given direction,
versus push notifications which would additionally require FCM device-token
infrastructure that doesn't exist anywhere in this project. The
`/applications` screen is also the one place in the app where "did this
change while I'm looking at it" genuinely matters in near-real-time (an
Employer updating an application's status while the JobSeeker has the screen
open) — polling's interval floor is a bad fit for that specific UX, and push
notifications would still need a companion fetch to get the actual updated
data anyway. The hub connection is scoped to the `/applications` screen's
own provider lifetime (`ref.onDispose` → `disconnect()`), so its battery
cost only applies while the one screen where real-time value exists is
actually open — not as a permanently backgrounded connection.

**The offline tunnel scenario.** A JobSeeker has `/applications` open on a
train that enters a tunnel — connectivity drops mid-session, then returns a
minute later. Without reconnection handling, the `HubConnection` would
silently die the moment the socket closes, and the screen would never
receive another real-time update for the rest of that session, even after
connectivity returns — with nothing visibly telling the user that real-time
updates have quietly stopped working. The fix is `.withAutomaticReconnect()`
on the `HubConnectionBuilder` in `ApplicationHubService` (Part 6.2): it
detects the dropped connection, retries with backoff, and transparently
re-establishes the hub connection once connectivity returns — with no user
action and no need to leave and re-enter the `/applications` screen to
"reset" it.

### Question 4 — Two different kinds of uncaught error, and why each needs its own hook

**Flutter framework error example, specific to CareerHub.**
`ApplicationsScreen`'s `switch` on `AsyncValue` has a branch —
`AsyncError() when asyncApplications.hasValue => _ApplicationsList(applications: asyncApplications.value!)`
— that force-unwraps `asyncApplications.value!` on the assumption `hasValue`
guarantees it's non-null. If a future refactor changed that guard's
condition without updating the unwrap (an easy one-line slip), the `!`
would throw a null-check-operator error *during `build()`* — a Flutter
framework error, caught by `FlutterError.onError`, not by
`runZonedGuarded`'s zone handler, because it happens synchronously inside
the widget framework's own build pass rather than inside an unmanaged
`Future`.

**Dart async error example, specific to CareerHub.**
`ApplicationHubService.connect()`'s `HubConnection.start()` call is
deliberately wrapped in try/catch per Part 6.2's own spec, precisely because
starting a hub connection is exactly the kind of `Future` that can reject
for reasons outside the app's control (hub not configured on the API side,
network unavailable at connect time). If that try/catch were ever removed,
or a future async call were added to `applicationHubProvider`'s body without
a matching `await`+try/catch — remember it's a *plain* `Provider`, not an
async one, per Part 6.3 — the resulting rejected `Future` would have no
handler anywhere in the call chain. That's precisely the class of error
`runZonedGuarded`'s second argument exists to catch: Dart's zone mechanism
is the only thing that can observe a `Future` that rejects with genuinely no
listener attached.

**The dev vs. prod gate.** `_reportError` checks `AppConfig.isProduction`
first. In dev, it `debugPrint`s the error (and the stack trace, if present)
to the terminal and returns — no attempt to reach a real crash-reporting
backend, since a local dev machine hitting Crashlytics/Sentry constantly
from stale test data or a deliberately-triggered test error (Step 7.4) would
pollute the real production error dashboard with noise that has nothing to
do with an actual user's experience. In prod, the equivalent branch is left
as a commented-out `// TODO: FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: true)`
rather than actually wired up, since neither Firebase nor Sentry is
configured in this project yet — calling an unconfigured SDK would itself
throw, defeating the point of an error handler.

**Why `AppConfig.isProduction` being a compile-time constant matters here.**
`AppConfig.environment` is `String.fromEnvironment('ENVIRONMENT', defaultValue: 'dev')`,
which can only be assigned to a `static const` — so `environment`, and the
`isProduction` getter derived from it, are resolved once, at compile time,
from whatever `--dart-define-from-file` was passed to that specific build.
That's a correctness guarantee: a production build (built with
`config.prod.json`) can never accidentally evaluate the dev branch at
runtime, because the branch condition isn't a value any runtime state, stray
CI-runner environment variable, or config-parsing bug could flip — it's
baked into the compiled AOT snapshot before the app ever runs. It's also
what makes it safe for the prod branch to stay commented out at all: if
`isProduction` were instead read at runtime (e.g. from `SharedPreferences`),
a build could be made to report itself as production by manipulating local
state alone, silently disabling dev's `debugPrint` output with no
crash-reporting SDK actually configured to take its place — and errors
would go completely unlogged anywhere.

## Release Pipeline

`.github/workflows/release.yml` runs on every push to `main`, as a
separate job from the `flutter_test.yml` quality gate. It installs
dependencies, writes `config.prod.json` and `config.dev.json` from
GitHub secrets, runs `flutter analyze` and `flutter test` (against the
**dev** config only — tests must never run against the production API),
then builds a release Android App Bundle with
`flutter build appbundle --release --dart-define-from-file=config.prod.json`
and uploads it as a workflow artifact named `android-release-aab`
(30-day retention).

**The AAB this workflow produces is unsigned.** The Play Store rejects
unsigned bundles, so signing is documented here as the next step rather
than implemented in this assignment.

### What signing will require

Two pieces of information will need to be stored as GitHub secrets:

1. **The base64-encoded keystore file** — the `.jks`/`.keystore` file
   used to sign release builds, encoded as base64 text so it can be
   stored as a secret (e.g. `KEYSTORE_BASE64`) and safely passed through
   GitHub's secrets mechanism, which only accepts text values.
2. **The keystore credentials** — the keystore password, the key alias,
   and the key password (e.g. `KEYSTORE_PASSWORD`, `KEY_ALIAS`,
   `KEY_PASSWORD`), stored as separate secrets so the keystore file
   alone is useless without them.

### Where these get decoded and consumed

In a future workflow step, `KEYSTORE_BASE64` would be decoded back into
a binary keystore file on the runner (e.g. via `base64 -d` into
`android/app/keystore.jks`), written just before the build step and not
committed to the repository.

On the Gradle side, `android/app/build.gradle.kts` (or `build.gradle`)
is where these values get consumed: a `signingConfigs { release { ... } }`
block would reference the keystore file path and the three credential
values, and the `buildTypes { release { signingConfig = signingConfigs.getByName("release") } }`
block would apply that signing config to release builds. Conventionally,
the credential values themselves aren't hardcoded into `build.gradle.kts`
directly — they're read from environment variables or a local, gitignored
`key.properties` file, which the CI workflow would populate at build
time from the GitHub secrets, so the signing values never appear in the
repository or in Gradle files in plaintext.

## Local verification note

This repository/environment was used to write and review the workflow
files above, but `flutter analyze` and `flutter test` were not run
locally as part of this step — verify both commands pass on your own
machine (or confirm the workflow run in the Actions tab) before
considering Step 3.4 complete.

## Part 4 — HTTP Status Code Handling

### 4.1 audit — what each catch block returned before this change

Both `JobsRepository.getJobs()` and (the then-nonexistent)
`ApplicationsRepository` submission path shared the same generic pattern: a
private `_messageForDioException` that branched only on `DioException.type`
(timeout / bad response / cancel / connection error / bad certificate /
unknown), never on the actual HTTP status code, and every non-2xx response —
401, 404, 409, 422, 503, anything — fell through to the same one-size-fits-all
`"The server returned an error (status $code)."`/`"An unexpected error occurred..."`
text. `JobsRepository` had no `getJob(id)` method to audit (job detail is
resolved client-side from the already-loaded `jobsProvider` list, not a
second network call), and `ApplicationsRepository` had no `submitApplication()`
method at all yet — `ApplyScreen`'s "submit" flow only ever `debugPrint`s the
form values today (see the WebSocket section below for why this matters for
Part 6 too). Both were exactly the kind of generic, code-blind handling this
part exists to replace.

### 4.2/4.3 — the new mapping

`JobsRepository._failureForException` (used by `getJobs()`) and
`ApplicationsRepository._failureForException` (used by
`fetchAndCacheApplications()` and the newly-added `submitApplication()`) both
now branch on the actual status code first, falling back to
`DioException.type` only when there's no response to read a status code from:

| Status | Repository | Message |
|---|---|---|
| `null` + `connectionError` | both | "Could not reach the server. Check your internet connection." |
| `null` + `connectionTimeout`/`sendTimeout`/`receiveTimeout` | both | "The connection timed out. Please try again." |
| `400` | applications | "This submission contains invalid data." |
| `401` | both | "Your session has expired. Please log in again." (`statusCode: 401`) |
| `404` | jobs | "No jobs were found." |
| `409` | applications | **"You have already applied for this position."** |
| `422` | applications | "This listing is no longer accepting applications." |
| `503` | both | "The server is temporarily unavailable. Please try again shortly." |
| any other non-null code | both | "The server returned an error (status {code})." |

Every other status code (and the `DioExceptionType.cancel`/`badCertificate`/
`unknown` cases) still falls back to the original generic
`_messageForDioException` text — so the change is additive: specific codes
that matter for user-facing recovery got specific messages, everything else
kept its previous generic-but-still-informative fallback.

### 4.4 — 409 verification

**Not verified against a live backend in this environment** — there is no
running CareerHub API instance reachable here to actually apply twice to the
same job and observe the response. Before considering this step complete:
run the app against your real API, apply to a job, then tap **Apply for this
job** on that same job's detail screen again, and confirm the message shown
is *"You have already applied for this position."*, not the generic
fallback. If your API returns something other than `409` for a duplicate
application (e.g. `400` with a body message, or silently allows a second
application), that's a real API-side gap: the fix needed is for the API to
return `409 Conflict` specifically for "applicant has already applied to
this job listing" so the Flutter-side mapping added in this part has a
status code to key off — right now, anything other than a literal `409`
response falls through to the generic "invalid data" (`400`) or "unexpected
error" message instead of the duplicate-specific one, since Dio has no way
to distinguish "duplicate application" from any other validation failure
without a distinct status code (or a documented error body shape) from the
API to check against.

Separately: `submitApplication()` itself is not yet called from anywhere in
the app — `ApplyScreen`'s submit handler still only `debugPrint`s the form
values (a pre-existing gap noted during the earlier merge review, not
introduced by this part). Wiring `ApplyScreen` to actually call
`submitApplication()` is a prerequisite for observing any of Part 4.3's
submission-side messages (`400`/`409`/`422`) in the running app at all, and
is out of this part's declared file scope (`jobs_repository.dart`,
`applications_repository.dart` only).

## Part 6 — WebSocket Real-Time Updates

### Dependency version correction

The assignment text specifies `signalr_netcore: ^2.1.0`. That version does
not exist — `pub.dev`'s full published-version history for this package
goes `1.4.2 → 1.4.3 → 1.4.4`, with no `2.x` release ever published. Adding
`^2.1.0` verbatim would fail `flutter pub get` immediately with a "version
solving failed" error, so `pubspec.yaml` uses `^1.4.4` (the actual latest)
instead, with a comment at the dependency explaining the substitution.

### Connection details

- **URL:** `AppConfig.apiBaseUrl + '/hubs/applications'` — reuses the same
  `AppConfig.apiBaseUrl` that `jobsRepository`/`applicationsRepository`'s
  Dio instances use, so the hub always points at whichever environment
  (`config.dev.json`/`config.prod.json`) the app was built with.
- **Event name:** `'ApplicationStatusUpdated'` — registered via
  `HubConnection.on(...)` before `start()` is called, per the required
  handler-registration order in `ApplicationHubService.connect()`.
- **Reconnection:** `.withAutomaticReconnect()` on the `HubConnectionBuilder`
  — this is what resolves the offline-tunnel scenario from Part 1's
  Question 3: the client detects a dropped socket, retries with backoff,
  and transparently re-establishes the connection once connectivity
  returns, with no user action needed.

### Which outcome was observed

**Neither outcome was observed in this environment** — there is no running
CareerHub API instance reachable here to actually attempt the SignalR
handshake against. `ApplicationHubService.connect()`'s `start()` call is
wrapped in the required try/catch specifically so that, whichever outcome
occurs on your machine, it degrades gracefully rather than crashing the
`/applications` screen:

- If the hub is configured on the API side, the terminal should show
  `ApplicationHubService: connected to {apiBaseUrl}/hubs/applications`.
- If it isn't yet, the terminal should show
  `ApplicationHubService: connection failed: {error}` followed by
  `ApplicationHubService: real-time updates are unavailable — falling back to manual refresh.`

Run the app against your real API and record which of the two you actually
see here.

### Employer dashboard (Step 6.6)

**Not applicable — no Employer dashboard screen exists in this app.**
There is no `/dashboard` route, and no screen anywhere in `lib/` that shows
application counts for an Employer role. Per Step 6.6's own conditional
("required only if your app has a working Employer dashboard screen"), the
`NewApplicationReceived` handler and its accompanying provider were not
added. This is a known gap, not an oversight: building an Employer
dashboard was never in scope for any earlier part of this project, so there
is nothing for a second hub handler to update yet.

## Part 8 — Accessibility Audit and Release Build

### Accessibility Audit

**Method note:** there is no Android emulator or connected device in this
environment, and the Widget Inspector's Accessibility Scanner overlay is an
IDE GUI feature this environment can't drive — so the findings below come
from a manual, code-level read-through of every widget on the four
required screens (`/jobs`, `/jobs/:id`, `/apply/:jobId`, `/applications`),
not a live scanner run. Treat these counts as a starting point; run the
actual Accessibility Scanner in VS Code/Android Studio against a real
device to confirm them and catch anything a static read can miss (contrast
ratios, actual rendered hit-test sizes, focus order).

**Findings, before fixes:**

| Category | Count | Where |
|---|---|---|
| Tap targets below 48×48dp | **4** | `FilledButton`/`ElevatedButton` instances with no explicit `minimumSize`, which default to Material 3's `Size(64, 40)` — 8dp short of the minimum: "Apply for this job" (`job_detail_screen.dart`), "Submit application" (`apply_screen.dart`), the error-state "Retry" button (`job_detail_screen.dart`), the error-state "Retry" button (`applications_screen.dart`'s `_ErrorState`) |
| Icon buttons lacking an accessible label | **1** | The logout `IconButton` in `home_screen.dart`'s `AppBar` — icon-only, no `tooltip` |
| Decorative images lacking `ExcludeSemantics` | **0** | No `Image` widget of any kind exists anywhere in `lib/` — every visual element is either `Icon` (paired with adjacent text) or theme-driven color/shape, so this category is genuinely not applicable here |
| Status indicators conveying state via color/icon alone | **2 found, pattern present but text-labeled** | `ApplicationStatusBadge` (`/applications`) and `JobStatusBadge` (`/jobs`) both already render their status as visible `Text` next to the color, so a screen reader already gets the state via the `Text` widget's own implicit semantics — but neither had an *explicit* `semanticsLabel`/`Semantics` wrapper stating the status name as its own accessible node |

### Fixes applied (three, as required)

1. **`home_screen.dart`** — the logout `IconButton` now sets `tooltip: 'Log out'`. `IconButton` has no bare `semanticsLabel` parameter of its own; `tooltip` is the actual mechanism that feeds an icon-only button's accessible name into the semantics tree (and doubles as a visible long-press/hover hint) — this is the idiomatic Flutter fix for "icon button, no visible text."
2. **`job_detail_screen.dart`** — the "Apply for this job" `FilledButton` now sets `style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48))`, meeting the 48×48dp minimum tap target explicitly named in Step 8.2.
3. **`application_status_badge.dart`** — `ApplicationStatusBadge` is now wrapped in `Semantics(label: status.displayLabel, child: ExcludeSemantics(...))`, giving the badge one explicit, literal accessible name statement ("Rejected", "Offered", etc.) instead of depending on the inner `Text`'s implicit semantics being read as expected. `ExcludeSemantics` around the original content stops the same label from being announced twice.

### Remaining, unresolved findings

- The other three sub-48dp buttons ("Submit application", and both error-state "Retry" buttons) were not touched — Step 8.2 only names the Apply button specifically, and fixing the rest would mean auditing/restyling every button in the app, which is out of "at minimum three."
- `JobStatusBadge` (`/jobs` screen) has the identical color+text pattern as `ApplicationStatusBadge` but sits outside the `/applications` screen this step's required fix names, so it was left as-is.
- Optional fixes from Step 8.2 (decorative-image `ExcludeSemantics`, heading semantics, form-field label/input association) were not pursued: there are no decorative images to wrap, and `apply_screen.dart`'s `FormBuilderTextField`s already carry visible `InputDecoration(labelText: ...)` values, which `flutter_form_builder` already associates with their inputs by default.

### Release build evidence

**Not completed in this environment — build attempts OOM'd.**

`flutter build apk --release --analyze-size --target-platform android-arm64 --dart-define-from-file=config.prod.json`
was run twice against this machine's Android SDK 36.1.0 (confirmed present
via `flutter doctor`, no emulator needed for a build-only step):

- **Attempt 1** ran for ~74 minutes, then the Gradle daemon crashed with a
  JVM native-memory allocation failure (`hs_err_pid*.log`: *"There is
  insufficient memory for the Java Runtime Environment to continue... Native
  memory allocation (mmap) failed"*) — the machine ran out of physical
  RAM/swap partway through Gradle's `assembleRelease`/R8 shrinking step,
  under the default `org.gradle.jvmargs=-Xmx8G` in `android/gradle.properties`.
- **Attempt 2** lowered the Gradle heap to `-Xmx2G` and retried, but was
  stopped before completion to avoid spending another ~hour-plus on a build
  that may hit the same ceiling — `gradle.properties` was reverted back to
  its original `-Xmx8G` afterward, since the lower value was only a
  workaround for a build this environment couldn't finish, not something
  that should ship as a permanent project setting.

This is a genuine resource constraint of this specific machine/environment
(building a release APK with R8 for a dependency-heavy app — Isar, Drift,
sqlite3, SignalR, and everything else pulled in across this assignment — is
memory-hungry), not a code defect. **To get real numbers for this section**,
run the two commands below on a machine with more headroom (or in the CI
runner `release.yml` already targets) and record here:

```
flutter build apk --release --analyze-size --dart-define-from-file=config.prod.json
flutter build appbundle --release --dart-define-from-file=config.prod.json
```

Once run, this section should record: the total uncompressed APK size, the
three largest packages from the `--analyze-size` output, whether the total
is above or below the 10 MB recommended threshold, and — if above — one
dependency that could be swapped for something lighter or deferred to a
feature module. The AAB build (`build\app\outputs\bundle\release\app-release.aab`)
should also be confirmed to exist and its size noted; it's expected to be
smaller than the APK since Google Play generates per-device APKs from it at
distribution time. Step 8.5's `AppConfig.environment`/`apiBaseUrl`
temporary-widget verification is likewise unverified here for the same
reason — no completed release build to inspect.

### Incidental change from the build attempt

`android/app/build.gradle.kts` was auto-upgraded by Flutter's own tooling
during the first build attempt: `minSdk = 23` became
`minSdk = flutter.minSdkVersion`. This wasn't a deliberate edit — Flutter's
build process detected the hardcoded value was out of date against this
project's plugin set and rewrote it automatically. Left in place rather than
reverted, since going back to a hardcoded `minSdk` Flutter's own tooling
flagged as needing an update would very plausibly break the build for real
(several plugins in this project — Isar, sqlite3 — tend to require a newer
minimum SDK than 23), not just leave it untested.