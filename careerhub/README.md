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