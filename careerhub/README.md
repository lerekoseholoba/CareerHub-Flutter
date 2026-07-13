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

# CareerHub — Routing Decisions

## Part 1 — Written Decisions
**Date: 2026-07-13**

These decisions are made *before* any router code is written, based on the
existing Riverpod/Job model codebase (`Job`, `jobsProvider`,
`selectedFilterProvider`, `filteredJobsProvider`, `HomeScreen`, `JobCard`).

---

### QUESTION 1 — Route Tree

CareerHub has three top-level destinations that make sense as permanent,
always-reachable tabs (Jobs, Saved, Profile), plus one screen that only
exists as a "drill-in" from a list: the job detail screen.

```
/                                          redirect → /jobs                    [n/a]

StatefulShellRoute  (bottom NavigationBar lives here)                          [SHELL ROOT]
│
├── Branch 0 — Jobs tab
│   └── /jobs                              JobsListScreen                     [INSIDE shell]
│         └── /jobs/:jobId                 JobDetailScreen                    [OUTSIDE shell]
│                                           (pushed on the root Navigator,
│                                            on top of the shell — full
│                                            screen, no NavigationBar)
│
├── Branch 1 — Saved tab
│   └── /saved                             SavedJobsScreen                    [INSIDE shell]
│         └── /saved/:jobId                JobDetailScreen (same screen,      [OUTSIDE shell]
│                                            reused route, different parent)
│
└── Branch 2 — Profile tab
    └── /profile                           ProfileScreen                     [INSIDE shell]
```

**Table form:**

| Path            | Screen              | Inside / Outside Shell |
|-----------------|----------------------|-------------------------|
| `/`             | (redirect to `/jobs`) | n/a                    |
| `/jobs`         | JobsListScreen        | Inside (Jobs tab)      |
| `/jobs/:jobId`  | JobDetailScreen       | Outside                |
| `/saved`        | SavedJobsScreen       | Inside (Saved tab)     |
| `/saved/:jobId` | JobDetailScreen       | Outside                |
| `/profile`      | ProfileScreen         | Inside (Profile tab)   |

**Is the job detail screen inside or outside the shell?**

Outside. No NavigationBar on the detail screen.

*Justification (UX, not code):* The NavigationBar exists to let the user
jump between top-level destinations that they treat as *places they live*
— the jobs feed, their saved list, their profile. The detail screen is not
a place the user lives; it's a temporary, focused read of one job's
content that they arrived at from a list and expect to leave the same way
they came. Keeping the NavigationBar visible on the detail screen would
imply the user could tap "Saved" or "Profile" mid-read and expect to come
*back* to that same job — but that's not how anyone uses a job board.
Removing the tab bar also reclaims vertical space for the thing the user
actually asked to see (the description, requirements, salary), signals
"you have drilled into something," and matches the system back gesture's
job: undo exactly one step, back to the list, nothing else.

*Real app comparison:* **LinkedIn.** Tapping a job posting in the Jobs
feed opens a full-screen job detail page — no bottom tab bar — with a
back arrow in the top-left. Switching to the "Home" or "Notifications" tab
is only possible after backing out of that detail view first. LinkedIn
never lets you jump tabs while sitting inside a single job's detail,
because that detail is a temporary focus state, not a destination.

**What URL is active when the user first opens the app?**
`/jobs` (via the `/` → `/jobs` redirect).

**What URL is active when they are reading the detail for the third job in
the list?**
`/jobs/:jobId`, where `:jobId` is that job's actual `id` field — e.g.
`/jobs/3` — *not* its position in the currently filtered list (see
Question 3 for why those are different things).

**What does the system back button do from the detail screen?**
It pops `/jobs/:jobId` off the root Navigator, revealing `/jobs`
underneath exactly as it was left — same scroll position, same selected
filter chip — because the shell branch's navigator was never destroyed,
only covered.

**What if the user opened the app directly to `/jobs/3` via a notification
tap, then pressed back — where should they land, and does the route tree
support it?**

They should land on `/jobs` (the Jobs list, "All" filter, top of list) —
not on a closed app, and not on a blank screen. This is exactly what
Airbnb does: tap a "your reservation was confirmed" notification, land
straight on that listing's full detail page, press back, and you're on
the *Explore* list, not dumped out of the app.

This route tree supports it **only if `/jobs/:jobId` is declared as a
child route of `/jobs` inside the shell's branch** (as shown in the tree
above), rather than as an unrelated top-level route. GoRouter builds the
navigation stack from the URL's route hierarchy, so a direct deep link to
`/jobs/3` causes GoRouter to synthesize the full ancestor stack —
`/jobs` first, then `/jobs/3` on top — even though the user never
manually visited `/jobs` in that session. The detail route itself still
uses a `parentNavigatorKey` pointing at the *root* navigator (not the
branch's own navigator) so that it renders full-screen, outside the
shell's chrome, while GoRouter's logical route tree still treats it as
"underneath is `/jobs`." Without that parent/child relationship, a cold
deep link to `/jobs/3` would have nothing beneath it on the stack, and
back would exit the app instead of revealing the list.

---

### QUESTION 2 — `context.go` vs `context.push`

| # | Action | Method | Why (in terms of back-button expectation) |
|---|--------|--------|--------------------------------------------|
| a | Tap a job card → detail slides in | `context.push` | The user expects back to undo *this one step* and return to the list exactly as they left it — `push` adds a new page on top rather than replacing, so the list is preserved underneath. |
| b | Tap "Saved" tab in NavigationBar | `context.go` | Switching tabs is changing *where you are*, not drilling into something — the user does not expect back to cycle backwards through every tab they've visited, so `go` updates the current location without growing the stack. |
| c | "Log Out" button | `context.go` (to `/login`), replacing the whole stack | Once logged out, there is no authenticated state to "undo" back into — `go` moves to a new top-level location and discards the previous stack, so pressing back from the login screen can't reveal a screen that requires a session that no longer exists. |
| d | "Browse Similar Roles" → jobs list with a filter pre-applied | `context.go` to `/jobs` (setting the filter state) | Treated as a repositioning of the one tab the user is already in, not a drill-down — see below for why the alternative is the wrong one. |

**For (d), the wrong choice:** using `context.push` to shove a *second*
instance of the jobs-list route on top of the existing
`/jobs → /jobs/:jobId` stack. If you do this, the back stack becomes
`/jobs → /jobs/:jobId → /jobs (filtered)`, and pressing the system back
button from that new filtered list doesn't take the user to their tab —
it takes them back to the *original job detail* they just came from, and
only after backing out of that again do they reach the original,
unfiltered list. The user experiences a "why do I have two job lists
stacked on top of each other" moment: repeated back presses feel like
they're not going anywhere, filters seem to "stick" across list screens
that are actually different route instances, and the tab bar's own
back-stack grows unbounded every time they click "Browse Similar Roles"
from a new detail screen.

---

### QUESTION 3 — Why IDs in URLs, Not Objects or Indices

At the product level, using the job's position in the *currently
filtered* list as the URL parameter breaks the one guarantee a URL is
supposed to give you: that the same URL means the same thing every time
you visit it. A list position is a property of *the view*, not of the
job — it changes the instant the filter, sort order, or underlying data
changes, while the URL string itself stays exactly the same.

**Scenario 1 — filter chips (Assignment 1.3):** With the "All" chip
selected, position 2 (the third card) is *Marketing Coordinator*. Tap the
"Full-time" chip — the list re-filters, and position 2 is now
*Backend Engineer* (a completely different job, different company,
different salary). If the URL for "the third item" were `/jobs/2` in
both cases, that single URL string would silently point at two unrelated
jobs depending on which chip happened to be selected the moment someone
navigated it — including if the app is relaunched with the default
filter reset to "All" while a saved/shared link assumed "Full-time" was
still active.

**Scenario 2 — data changes underneath the list:** Suppose the user opens
the app, sees *Marketing Coordinator* at position 2 under "All," and
backgrounds the app to check something else. A new job is posted while
they're away, or an existing one is closed and removed from the open-jobs
default view. When they return and the list re-fetches, everything shifts
by one slot — position 2 is now a brand-new listing that has nothing to
do with the *Marketing Coordinator* the user originally meant. Same
index, different job, with no filter chip even involved this time.

**Push notification paragraph:** For a position-based URL like "position
2" to correctly reopen *Senior Flutter Developer*'s detail screen from a
notification, the app would need to guarantee that, at the exact moment
the notification is tapped, the jobs list is loaded with precisely the
same underlying data set, in precisely the same order, under precisely
the same filter selection that was active when the notification was
generated — with no jobs added, removed, reordered, or re-sorted in the
interim, and with the app not having been killed and relaunched to its
default filter state in between. None of that can be guaranteed: the
notification might arrive hours or days after it was generated, the user
might tap it after the app process was fully killed (so it launches fresh
with the default "All" filter and a brand-new network fetch), and the
backend job list is not static — postings close, new ones appear, and
sort order can depend on things like "recently posted" that change every
time the list is fetched. A stable `id` field on `Job`, independent of
any view state, is the only thing that survives all of that.

---

### QUESTION 4 — What the Test Is About to Break, and Why

**What changes when `MaterialApp` becomes `MaterialApp.router`:**
`MaterialApp` builds its widget tree directly from a `home` widget — the
test's very first pumped frame contains that widget and everything under
it, with a single, synchronously-built `Navigator`. `MaterialApp.router`
instead hands navigation off to a `RouterDelegate`/`RouteInformationParser`
pair (GoRouter): the widget that actually gets shown is resolved by
GoRouter parsing a location string and building a page for it, which is
one more layer of indirection than a hard-coded `home` widget. The test
engine still finds widgets the same way (by walking the built tree after
a pump), but *what's in that tree on the first pump* now depends on
GoRouter having resolved `initialLocation` into a concrete page — if
GoRouter does any redirect logic or needs a frame to settle, the widget
the test finds immediately after `pumpWidget` may not yet be the one the
old test assumed.

**Where does the test land, and does it match assertions?**
With `initialLocation: '/jobs'`, GoRouter resolves straight to the
`JobsListScreen` (the same screen `HomeScreen` was serving before), so the
test still lands on the jobs list — the same widgets (`CircularProgressIndicator`,
then job cards, status badges, filter chips) are still the first thing
built. As long as the widget previously named `HomeScreen` is simply
mounted at the `/jobs` route (rather than the app requiring, say, a login
redirect before reaching `/jobs`), the existing assertions still describe
the correct first screen.

**Does the test need changes to see the jobs list?**
Structurally, no extra assertions are needed to *see* the jobs list — the
same `find.text(...)`/`find.byType(...)` calls still apply once the route
resolves, because the underlying screen and its Riverpod providers are
unchanged. What *does* need to change is the pump call: `tester.pumpWidget(const ProviderScope(child: CareerHubApp()))`
now pumps an app whose root widget is a `Router`, not a `Navigator`
directly holding `HomeScreen` — so an additional `await tester.pump();`
immediately after the initial `pumpWidget` is the safe way to let
GoRouter's delegate finish resolving `initialLocation` and build the
`/jobs` page before the loading-state assertions run. Without that extra
pump, a test that asserts on the very first frame risks catching GoRouter
mid-resolution rather than the `JobsListScreen`'s own `CircularProgressIndicator`.