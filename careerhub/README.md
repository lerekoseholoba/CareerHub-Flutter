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