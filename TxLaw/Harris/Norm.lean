import TxLaw.Harris.Lines
import TxLaw.Harris.Rules.Core
import TxLaw.Entities

/-!
# Norms: one uniform, typed reading of every rule-bearing provision

The rules blocks in `TxLaw/Harris/Rules/` model regulations each in its own
style. This module fixes one shape that every provision of the county code is
translated into, so the whole code can be counted, searched, compared and
checked the same way: a list of `Norm`s per shard of the code
(`TxLaw/Harris/Norms/<id>.lean`, see `data/harris/norms/BRIEF.md`).

A `Norm` is one operative clause: who (`Party`) must / must not / may / is
empowered to do what (`act`), under which conditions (`cond`) and unless which
exceptions apply (`except`), with the numbers it states (`vals`, typed
`Qty`), its time limits (`timing`), its sanctions, the provisions and statutes
it refers to (`refs`), the rules-block definitions that model it (`model`,
double-backtick names so Lean checks they exist), and what the text leaves
open (`issues`). `src` says which provision and which of its lines the clause
comes from; one provision usually yields several norms.

Prose is allowed only where a structure would be false precision: `act`,
`Cond.fact`, the `gloss` strings. Numbers, parties, deontic force, time
limits, cross-references and sanctions are always structured.

`SameAs` records a provision (or some of its lines) that repeats another word
for word (after `tools/harris_dedup.py`'s normalization); `Aside` records lines
that carry no rule (history notes, editor's notes, captions, placeholders).
`Shard.problems` checks a shard: sources exist and line numbers are in range,
every county cross-reference resolves, every state citation exists in the
corpus, local `Ref.norm` links resolve, ids are unique, quantities are well
formed, each kind carries what it needs, and every non-blank line of every
provision of the shard is covered by a norm, a `SameAs` or an `Aside`.

The schema grew after the first run (additively: no constructor or field was
renamed or removed) so that the recurring approximations have a faithful
form: joint and alternative actors (`Party.anyOf`/`allOf`/`eachOf`), compound
and derived quantities (`Qty.sum`, `max`, `min`, `times`, `pctOf`, `var`,
`neg`, `ratio`, `grade`), set and open bounds (`Bound.oneOf`, `outside`,
`range`, `tol`, `positive`), clock windows and two-ended windows
(`Timing.daily`, `span`, `through`, `during`, `opensBefore`), administrative
and civil consequences (`Sanction.voidPermit`, `reject`, `discipline`,
`liability`, `asProvided`, `discretionary`, ...), new kinds (`validity`,
`liability`, `target`, `undertaking`, `contractTerm`, `designation`,
`ground`, `localAmendment`), tables (`Norm.table`) and more units. See
`data/harris/norms/BRIEF.md` section 4a.

Everything here is plain data and `Bool` functions, evaluated by `#guard`, so
a file of a few hundred norms elaborates in seconds.

The deontic part follows L4's regulative rules
(<https://legalese.com/l4/reference/regulative>): `who` is L4's `PARTY`,
`obligation` / `prohibition` / `permission` are `MUST` / `SHANT` / `MAY`,
`Timing.within` is `WITHIN`, and `sanctions` are what L4 writes after
`LEST`. `TxLaw.Harris.L4` gives the full correspondence, where the two
differ, and writes each such norm as an L4 rule.
-/

namespace TxLaw.Harris.Norm

open TxLaw TxLaw.Rules

/-! ## Sources -/

/-- Where a norm comes from: a provision of the county code, by chapter number
and the site's anchor name, and the lines of its text (1-based, as numbered by
`tools/harris_shards.py show`; line k is `text.split("\n")[k-1]`). `[]` means
the whole provision. -/
structure Src where
  chap : Nat
  name : String
  lines : List Nat := []
  deriving Repr, BEq

/-- `src 3 "Sec_5_Appointee_Eligibility" [1, 2]`. -/
def src (chap : Nat) (name : String) (lines : List Nat := []) : Src := ⟨chap, name, lines⟩

/-- Lines `a` to `b`, inclusive. -/
def lns (a b : Nat) : List Nat := List.range' a (b + 1 - a)

/-! ## Parties -/

/-- Who a norm addresses or empowers: L4's `PARTY`
(<https://legalese.com/l4/reference/regulative/PARTY>). The common county
actors have their own constructors; anything else is named by its title as
printed. -/
inductive Party where
  | commissionersCourt
  /-- Harris County as a body politic (owner, contracting party, "the County"). -/
  | county
  | countyJudge
  /-- A county commissioner, or "a member of the Court". -/
  | commissioner
  | countyAttorney
  | countyEngineer
  | countyClerk
  | countyAuditor
  | countyTreasurer
  | countyAdministrator
  | purchasingAgent
  | taxAssessorCollector
  | sheriff
  | constable
  | fireMarshal
  /-- Any peace officer / law enforcement officer as the provision defines it. -/
  | lawEnforcement
  /-- A county department, office or division, by name: "Office of County
  Administration", "Harris County Boards and Commissions Office", "Public Health". -/
  | dept (name : String)
  /-- A county official or employee by title, when not one of the above:
  "Agenda Director", "Director of Boards and Commissions", "Parliamentarian". -/
  | official (title : String)
  /-- A board, commission, committee, council, corporation or other body:
  "each County board or commission", "Harris County Historical Commission". -/
  | body (name : String)
  /-- A member (or officer, by `role`) of a body. -/
  | member (of_ : Party)
  /-- A state, federal or other outside agency, court or official: "TCEQ",
  "State Attorney General", "Texas Department of Transportation". -/
  | outside (name : String)
  /-- "Any person", "no person": the general public as regulated. -/
  | anyPerson
  /-- Members of the public as beneficiaries or participants (speakers, residents). -/
  | publicMember
  /-- A regulated role defined by the regulation: "applicant", "permittee",
  "owner", "operator", "tow truck operator", "contractor", "vendor". -/
  | role (name : String)
  /-- The text does not say (passive voice). -/
  | unspecified
  /-- Alternative actors, any one of whom acts: "the President or the
  Secretary", "the Chair or a majority vote of the Board", "the Tax
  Assessor-Collector's Office or any Peace Officer". -/
  | anyOf (ps : List Party)
  /-- Joint actors who act together, as one: "HCPID-AED and HCFCD" agreeing a
  plan, "the Chair and/or Executive Committee" when both must act. -/
  | allOf (ps : List Party)
  /-- Several actors each bound on their own: "Harris County and its
  subrecipients shall each ...", "the Purchasing Office and all vendors". -/
  | eachOf (ps : List Party)
  /-- An agent, designee or representative of `p`: "the County Attorney or its
  Agent" is `.anyOf [.countyAttorney, .agentOf .countyAttorney]`. -/
  | agentOf (p : Party)
  /-- The text does not name the actor (passive voice) and `p` is the reading
  the context supports. Say why in a `.gap` issue. Use `.unspecified` when no
  reading is safe. -/
  | inferred (p : Party)
  deriving Repr, BEq, Inhabited

/-! ## Quantities -/

/-- Units of measure. Money has its own constructor in `Qty`; `other` is for a
unit not listed (write it as printed). -/
inductive UoM where
  | count | percent
  | second | minute | hour | day | businessDay | week | month | year
  | inch | foot | yard | mile | millimeter | centimeter | meter | kilometer
  | sqInch | sqFoot | sqYard | acre | sqMile
  | cuFoot | cuYard | gallon | liter
  | gallonsPerDay | gallonsPerMinute | cfs
  | pound | ton
  | psi | degF | mph | decibel | volt | amp | watt
  /-- A quarter of a year (calendar or fiscal, as the text says; say which in
  the `Val`'s `what` or the event gloss when it matters). -/
  | quarter
  | fiscalYear
  /-- "calendar days", when the text says so (plain "days" stay `day`). -/
  | calendarDay
  /-- "working days" (`businessDay` stays for "business days"). -/
  | workingDay
  /-- A wire or sheet-metal gauge number. Gauge numbers run inverse to
  thickness: record the bound on the number as the words print it ("not less
  than 16 gauge" is `.ge (qty 16 .gauge)`) and add an `.ambiguous` issue when
  the text may mean the physical thickness. -/
  | gauge
  /-- Pounds per square foot. -/
  | psf
  | sqMeter | cuMeter
  | gram | kilogram
  | degC
  /-- Plane angle: degrees, minutes, seconds of arc. -/
  | degree | arcMinute | arcSecond
  | wattHour | kilowattHour
  | pH
  | hertz | megahertz
  | acreFoot | boardFoot
  /-- A sack (of cement), as printed. -/
  | sack
  /-- People: occupants, residents, population. -/
  | person
  /-- A pure number with no unit: a coefficient, a factor, a ratio's terms. -/
  | dimensionless
  /-- A multiple: "1.25 times" when what it multiplies is not stated; when it
  is, use `Qty.times`. -/
  | times
  /-- A counted thing named by the text: "tow", "animal", "renewal term",
  "regular court meeting", "door", "record". `.per (usd 60) (.item "tow")`. -/
  | item (name : String)
  /-- A compound unit `num / den`: feet per second is `.quot .foot .second`,
  acre-feet per acre is `.quot .acreFoot .acre`. -/
  | quot (num den : UoM)
  /-- A product unit: kilowatt-hour could be written `.prod .watt .hour`, but
  prefer a named unit when there is one. -/
  | prod (a b : UoM)
  | other (name : String)
  deriving Repr, BEq, Inhabited

/-- Cross-references. -/
inductive Ref where
  /-- Another county provision (some of its lines, or all of it). -/
  | county (chap : Nat) (name : String) (lines : List Nat := [])
  /-- A section of a state code in the corpus: `.state .GV "551.043"`. -/
  | state (c : Code) (sec : String)
  /-- A whole chapter of a state code: `.stateCh .GV "551"`. -/
  | stateCh (c : Code) (ch : String)
  /-- Another norm of the same file, by id. -/
  | norm (id : String)
  /-- Anything outside the data: federal law, the Texas Constitution's
  articles when not in the corpus, a model code, a manual, a form, a map, a
  web page, a section that cannot be found. Give it as printed. -/
  | ext (doc : String)
  /-- A government, body or office that `TxLaw.Entities` stubs, by its id:
  `.stub "LA"` for the State of Louisiana, `.stub "federal"`,
  `.stub "tx-senate"`. The check requires the id to exist; the stub's
  Wikipedia witness says what it is. Use this, not `.ext`, for an entity;
  `.ext` stays for documents. -/
  | stub (id : String)
  deriving Repr, BEq


/-- An exact decimal: `m / 10^e`. `⟨25, 1⟩` is 2.5. -/
structure Dec where
  m : Nat
  e : Nat := 0
  deriving Repr, BEq

/-- A quantity as printed. -/
inductive Qty where
  /-- Money in cents: `$150.00` is `.money 150_00` (or `usd 150`). -/
  | money (cents : Nat)
  /-- A number with a unit: `.num ⟨30, 0⟩ .day` (or `qty 30 .day`). -/
  | num (d : Dec) (u : UoM)
  /-- A fraction with a unit: "1/2 inch" is `.frac 1 2 .inch`. -/
  | frac (p q : Nat) (u : UoM)
  /-- A rate: "$500 per day" is `.per (usd 500) .day`; "two resolutions per
  meeting" is `.per (qty 2 .count) (.other "regular court meeting")`. -/
  | per (q : Qty) (u : UoM)
  /-- A calendar date, `yyyymmdd`: `20210427`. -/
  | date (yyyymmdd : Nat)
  /-- A day of the year, `mmdd`: "October 1 of each year" is `.dayOfYear 1001`. -/
  | dayOfYear (mmdd : Nat)
  /-- A time of day on the 24-hour clock, `hhmm`: "4:00 pm" is `.clock 1600`. -/
  | clock (hhmm : Nat)
  /-- A value the text leaves to be set elsewhere ("a fee set by Commissioners
  Court", "the amount in the current fee schedule"): named, with who sets it. -/
  | param (name : String) (setBy : Party)
  /-- A value fixed by another provision or statute. -/
  | paramRef (name : String) (r : Ref)
  /-- A negative quantity: "-40°F" is `.neg (qty 40 .degF)`. -/
  | neg (q : Qty)
  /-- A sum, for compound measures and "X plus Y": "7 feet 6 inches (7'6\")"
  is `.sum [qty 7 .foot, qty 6 .inch]`; "33 degrees, 41 minutes, 24 seconds"
  is `.sum [qty 33 .degree, qty 41 .arcMinute, qty 24 .arcSecond]`; "8:00"
  (minutes:seconds) is `.sum [qty 8 .minute, qty 0 .second]`; "300 feet plus
  one-half of the right-of-way" is `.sum [qty 300 .foot, .times ⟨5, 1⟩ (.var
  "width of the right-of-way")]`; "fifty percent plus one" of the members is
  `.sum [.pctOf ⟨50, 0⟩ (.var "appointed members"), qty 1 .count]`. -/
  | sum (qs : List Qty)
  /-- "The greater of X or Y", "whichever is more": `.max [x, y]`. -/
  | max (qs : List Qty)
  /-- "The lesser of X or Y", "whichever is less": `.min [x, y]`. -/
  | min (qs : List Qty)
  /-- `k` times another quantity: "five times the length of the dog" is
  `.times ⟨5, 0⟩ (.var "length of the dog")`; "twice the contributing area"
  is `.times ⟨2, 0⟩ (.var "contributing drainage area")`. -/
  | times (k : Dec) (q : Qty)
  /-- `p` percent of another quantity: "100% of the cost" is
  `.pctOf ⟨100, 0⟩ (.var "cost of the work")`. -/
  | pctOf (p : Dec) (q : Qty)
  /-- A quantity of the facts of the case that the rule measures against, not
  a number set by anyone: "the height of the structure", "the operating
  pressure", "the number of members present", "the final maturity of the
  bonds". (For a value someone sets, use `param`.) -/
  | var (name : String)
  /-- A number printed with a multiplier word: "3.3 million" persons is
  `.scaled (dec 33 1 .person) "million" 1_000_000`. -/
  | scaled (q : Qty) (word : String) (factor : Nat)
  /-- A ratio `a : b`: a slope "3:1" is `.ratio (qty 3 .dimensionless) (qty 1
  .dimensionless)`; "3H:1V" is `.ratio (qty 3 (.item "horizontal")) (qty 1
  (.item "vertical"))`; a drawing scale "1\" = 20'" is `.ratio (qty 1 .inch)
  (qty 20 .foot)`. -/
  | ratio (a b : Qty)
  /-- A rating on a named letter or class scale: A.M. Best "A-VII" is
  `.grade "A.M. Best" "A-VII"`. Bounds on it (`.ge`) compare on that scale. -/
  | grade (scale value : String)
  /-- A time of day in a named time zone: "2:00 p.m. CST" is
  `.clockIn 1400 "CST"`. -/
  | clockIn (hhmm : Nat) (zone : String)
  deriving Repr, BEq


def usd (dollars : Nat) : Qty := .money (dollars * 100)
def qty (n : Nat) (u : UoM) : Qty := .num ⟨n, 0⟩ u
/-- `dec 25 1 .inch` is 2.5 inches. -/
def dec (m e : Nat) (u : UoM) : Qty := .num ⟨m, e⟩ u
def date (y m d : Nat) : Qty := .date (y * 10000 + m * 100 + d)

/-- A bound on a quantity. `between` is inclusive at both ends unless the
text says otherwise (then say so in the `Val`'s `what`). -/
inductive Bound where
  | eq (q : Qty)
  | ge (q : Qty)
  | gt (q : Qty)
  | le (q : Qty)
  | lt (q : Qty)
  | between (lo hi : Qty)
  /-- One of a set of values: a faucet base plate "4\" or 8\"" is
  `.oneOf [qty 4 .inch, qty 8 .inch]`; "135 or 190 °F". -/
  | oneOf (qs : List Qty)
  /-- Outside a range (both ends excluded from the allowed set): a limit
  that applies "below 20 or above 600". -/
  | outside (lo hi : Qty)
  /-- A range whose ends are each inclusive or not, as printed: "at least 2%
  and less than 5%" is `.range (qty 2 .percent) (qty 5 .percent) true false`. -/
  | range (lo hi : Qty) (loIncl hiIncl : Bool)
  /-- A nominal value with a plus-or-minus tolerance: "±2%" of 50 psi is
  `.tol (qty 50 .psi) (qty 2 .percent)`. -/
  | tol (nominal plusMinus : Qty)
  /-- "Any amount": any positive quantity (table rows reading "Any Amount"). -/
  | positive
  deriving Repr, BEq

/-- A number the norm states, with what it measures: "maximum term",
"application fee", "setback from the right-of-way line", "members". -/
structure Val where
  what : String
  b : Bound
  deriving Repr, BEq

/-! ## Time -/

/-- Days of the week, for windows that differ by day. -/
inductive Weekday where
  | mon | tue | wed | thu | fri | sat | sun
  deriving Repr, BEq

/-- Time limits and dates. `event` is a short gloss of the triggering event.
A norm's `timing` list is a conjunction: every item applies. -/
inductive Timing where
  /-- No later than `d` after `event`. L4's `WITHIN`, except that L4 counts
  from the moment the rule becomes active
  (<https://legalese.com/l4/reference/regulative/consequences#within>). -/
  | within (d : Qty) (event : String)
  /-- No later than `d` before `event` ("sixty days prior to ..."). -/
  | before (d : Qty) (event : String)
  /-- Not earlier than `d` after `event` (waiting periods). -/
  | after (d : Qty) (event : String)
  /-- For a period of `d` (validity, term, retention, duration). -/
  | lasting (d : Qty)
  /-- On or by a date or day of year (`Qty.date`, `Qty.dayOfYear`, `Qty.clock`). -/
  | by_ (when_ : Qty)
  | on (when_ : Qty)
  | from_ (when_ : Qty)
  /-- Recurring: every `d` ("annually" is `.every (qty 1 .year)`). -/
  | every (d : Qty)
  /-- Immediately upon `event`. -/
  | upon (event : String)
  /-- Any other time expression, as printed. -/
  | other (gloss : String)
  /-- Not earlier than `d` before `event`: the window opens `d` before it
  ("not earlier than the 30th day before the permit expires"). -/
  | opensBefore (d : Qty) (event : String)
  /-- Before `event`, with no duration stated ("prior to occupancy", "before
  delivery of the compost"). -/
  | priorTo (event : String)
  /-- Until `d` after `event`: a bar or duty that lasts for a time after the
  event ("for one year thereafter", "no repeat petition for one year after
  denial"). -/
  | through (d : Qty) (event : String)
  /-- While a state of affairs lasts: "during tenure", "during construction",
  "while the permit is in effect". -/
  | during (period : String)
  /-- A window with both a start and an end: "not earlier than 20 days prior
  to the sale nor later than 48 hours after it" is
  `.span (.opensBefore (qty 20 .day) "the sale") (.within (qty 48 .hour) "the sale")`. -/
  | span (start end_ : Timing)
  /-- Alternatives, any one of which is the time: "during tenure or for one
  year thereafter" is
  `.anyOf [.during "tenure", .through (qty 1 .year) "the end of tenure"]`. -/
  | anyOf (ts : List Timing)
  /-- The latest of several times ("one year from the later of A or B"). -/
  | latest (ts : List Timing)
  /-- The earliest of several times ("whichever occurs first"). -/
  | earliest (ts : List Timing)
  /-- A daily clock window from `start` to `end_` (`Qty.clock` or
  `Qty.clockIn`); it wraps past midnight when `start` is later than `end_`:
  "between 10 p.m. and 6 a.m." is `.daily (.clock 2200) (.clock 600)`. -/
  | daily (start end_ : Qty)
  /-- `t` on the given days only: "Monday through Saturday, 7 a.m. to 9 p.m." is
  `.onDays [.mon, .tue, .wed, .thu, .fri, .sat] (.daily (.clock 700) (.clock 2100))`. -/
  | onDays (days : List Weekday) (t : Timing)
  /-- A reference date that fixes which version of a thing applies, not a
  time limit: "the FIRM effective June 18, 2007" is
  `.asOf (date 2007 6 18) "FIRM effective date"`. -/
  | asOf (when_ : Qty) (what : String)
  deriving Repr, BEq

/-! ## Conditions -/

/-- When a norm applies (`Norm.cond`, all must hold) or does not (`Norm.except`,
any one defeats it). -/
inductive Cond where
  /-- A fact stated in words, as close to the text as possible. -/
  | fact (gloss : String)
  /-- The addressee is (or is acting as) this party. -/
  | is (p : Party)
  /-- A measured quantity is within a bound: lot area ≥ 1 acre. -/
  | cmp (what : String) (b : Bound)
  /-- What another provision or statute provides: "unless statutory authority
  provides otherwise" is `.ref (.ext "statutory authority")` under `except`;
  "as provided in Section IV.B" is `.ref (.county 2 "Sec_IV_Agenda" [2])`. -/
  | ref (r : Ref)
  | not (c : Cond)
  | all (cs : List Cond)
  | any (cs : List Cond)
  /-- The time falls within `t`: "between the hours of 10 p.m. and 6 a.m." as
  a condition is `.time (.daily (.clock 2200) (.clock 600))`; "during the
  term of the permit" is `.time (.during "the term of the permit")`. -/
  | time (t : Timing)
  deriving Repr, BEq

/-! ## Sanctions -/

/-- What follows a violation: in L4, the `LEST` branch, whose default is
`BREACH` (<https://legalese.com/l4/reference/regulative/consequences#hence-and-lest>). -/
inductive Sanction where
  /-- A criminal offense, with its grade if the text gives one. -/
  | offense (g : Option Grade)
  | fine (b : Bound)
  | civilPenalty (b : Bound)
  | jail (b : Bound)
  /-- Each day of violation is a separate offense / violation. -/
  | eachDaySeparate
  | denyPermit | suspendPermit | revokePermit | refuseRenewal
  | injunction
  /-- Removal from an office, board, meeting or premises. -/
  | removal (gloss : String)
  | contempt
  | forfeiture (gloss : String)
  /-- The county may do the work and charge the cost / place a lien. -/
  | abatementAtCost (gloss : String)
  | other (gloss : String)
  /-- The sanction is the one a cited law provides, not set by this text:
  "subject to criminal penalties under Local Government Code ch. 176" is
  `.asProvided (.stateCh .LG "176") "criminal penalties"`. -/
  | asProvided (r : Ref) (gloss : String := "")
  /-- "Is a violation of <this Ordinance / the permit>", with no sanction
  stated at that place: name what is violated. -/
  | violationOf (r : Ref)
  /-- Each `unit` is a separate violation: "each door", "each hour", "each
  animal", "each record" (each day: `eachDaySeparate`). -/
  | eachSeparate (unit : String)
  /-- The sanction may (not must) follow; also "is grounds for": "may be
  subject to a failed inspection", "grounds for suspension or revocation" is
  `.discretionary .suspendPermit`, `.discretionary .revokePermit`. -/
  | discretionary (s : Sanction)
  /-- The permit, license or approval becomes void or invalid. -/
  | voidPermit
  /-- A submission is rejected or declared non-responsive (a protest, a bid,
  an application). -/
  | reject (what : String)
  /-- Rights are waived or remedies are barred ("failure to protest timely
  waives ...", "failure to exhaust administrative remedies"). -/
  | waiverOfRights (what : String)
  /-- Employment discipline, "up to and including termination", or
  unspecified "disciplinary action". -/
  | discipline (what : String)
  /-- Payment is withheld, or there is no entitlement to payment. -/
  | withhold (what : String)
  /-- Any other administrative consequence: delinquency listing, failed
  inspection, debarment, loss of a status. -/
  | administrative (what : String)
  /-- Civil liability: damages, costs, joint and several liability,
  indemnity owed by the violator. -/
  | liability (what : String)
  deriving Repr, BEq

/-! ## Kinds -/

/-- What a norm does. Pick the most specific kind; a clause that does two
things is two norms. -/
inductive Kind where
  /-- `term` means / includes / excludes `act`. -/
  | definition
  /-- How to read words or provisions (rules of construction, interpretation,
  computation of time, what governs in a conflict). -/
  | construction
  /-- To whom, where or to what a regulation applies or does not apply. -/
  | scope
  /-- Purpose, intent, findings, policy statements: no one is bound. -/
  | purpose
  /-- Creates a body, office, fund, program, district or position. -/
  | establishment
  /-- Membership, qualifications, number of members, terms, officers,
  quorum, voting rules of a body. -/
  | composition
  /-- Grants authority, jurisdiction or discretion ("is authorized to",
  "may ... at the discretion of", "has power to"). L4 has no modal for a
  power: its `MAY` is a liberty. -/
  | power
  /-- "shall", "must", "is required to", "will" (when mandatory). L4 `MUST`
  (<https://legalese.com/l4/reference/regulative/PARTY#must>). -/
  | obligation
  /-- "shall not", "no person may", "is prohibited". L4 `SHANT` / `MUST NOT`
  (<https://legalese.com/l4/reference/regulative/PARTY#shant-and-must-not>). -/
  | prohibition
  /-- "may" giving a liberty (not a power over others), "is permitted". L4
  `MAY` (<https://legalese.com/l4/reference/regulative/PARTY#may>). -/
  | permission
  /-- An exception, exemption, waiver or variance carving out of another norm
  (link it with `refs := [.norm "..."]` or a county ref). -/
  | exemption
  /-- What qualifies for a status, permit, benefit or appointment. -/
  | eligibility
  /-- A step of a process: application, review, notice, hearing, appeal, vote. -/
  | procedure
  /-- A time limit is the point of the clause. -/
  | deadline
  /-- A fee, charge, rate, price or reimbursement amount. -/
  | fee
  /-- A sanction for violation. -/
  | penalty
  /-- A technical specification a thing must meet (dimensions, materials,
  performance, design criteria). `who` is the responsible party if stated. -/
  | standard
  /-- Adopts an outside document by reference (a model code, manual, map). -/
  | adoption
  /-- Effective date, sunset, transition, vested rights in time. -/
  | effective
  /-- Amends, repeals, supersedes or saves other law (repealers, savings clauses). -/
  | amendment
  | severability
  /-- "should", "is encouraged", "we recommend": not binding. -/
  | recommendation
  /-- Records a fact with no rule: an address, a name, a list, a history recital. -/
  | record
  /-- How long a permit, license, approval or registration stays in force,
  or a term of a license (needs `timing`, usually `.lasting`). Not a
  `deadline`: no one has to act by then. -/
  | validity
  /-- Allocates, limits or excludes civil liability: "jointly and severally
  liable", "the County is not liable for ...", indemnity, immunity, "may be
  required by law to assume the risks" (with the law as a `Cond.ref`). -/
  | liability
  /-- A non-binding numeric goal or target ("an aspirational goal of 30%
  participation"): needs `vals`. -/
  | target
  /-- An undertaking a person assumes by signing a form, certification or
  affidavit ("by signing, the member certifies that ..."). -/
  | undertaking
  /-- A term an agreement or contract must contain (the X(J) towing agreement
  terms): `who` is the party the term binds. -/
  | contractTerm
  /-- Designates a person, place, agent or venue ("the County Judge is
  designated trustee", "venue lies in Harris County"). -/
  | designation
  /-- A ground on which a permit, license or application shall or may be
  denied, suspended or revoked: `act` states the ground, `sanctions` the
  consequence (`.denyPermit`, `.discretionary .revokePermit`). -/
  | ground
  /-- The county amends the text of an adopted model code ("Section 105.1.1
  of the IFC is amended to read as follows"): `refs` names the code and the
  section. (`amendment` stays for repeal / supersession of county law.) -/
  | localAmendment
  deriving Repr, BEq, Inhabited

/-! ## Issues -/

/-- What the text leaves open. Record it; never resolve it silently. -/
inductive Issue where
  /-- Two or more readings are possible. -/
  | ambiguous (gloss : String)
  /-- Conflicts with another provision or statute. -/
  | conflict (r : Ref) (gloss : String)
  /-- A near-duplicate of `canon` (a `dups.json` cluster member) that differs:
  say how. -/
  | differs (canon : Ref) (cluster : String) (gloss : String)
  /-- Refers to something that does not exist or cannot be found. -/
  | dangling (gloss : String)
  /-- A misprint, misnumbering or wrong word in the text. -/
  | typo (gloss : String)
  /-- Something the rule needs that the text does not say (who, when, how much). -/
  | gap (gloss : String)
  /-- Refers to a body, office, law or form that has since changed. -/
  | stale (gloss : String)
  deriving Repr, BEq

/-! ## Norms -/

/-- One row of a table a norm states: its label (as printed in the first
column), the conditions it applies under (the other key columns), its values
(the value columns, each `what` naming its column) and its footnotes, as
printed. -/
structure Row where
  label : String
  cond : List Cond := []
  vals : List Val := []
  notes : List String := []
  deriving Repr

/-- One operative clause of the county code. -/
structure Norm where
  /-- Unique within the file; short and stable, e.g. `"1.2.cfr"`, `"3.5.1.arrears"`. -/
  id : String
  src : Src
  kind : Kind
  /-- Who is bound, empowered, permitted, exempted, or what body is created. -/
  who : Party := .unspecified
  /-- To whom or over whom (the recipient of a notice, the object of a power). -/
  whom : Option Party := none
  /-- What is required, forbidden, permitted or done, in words as close to the
  text as a short gloss allows; for a definition, what the term means. -/
  act : String := ""
  /-- For a definition: the defined term, as printed. -/
  term : String := ""
  /-- All must hold for the norm to apply. -/
  cond : List Cond := []
  /-- Any one defeats the norm (exceptions, provisos, "unless", "except", "provided that ... not"). -/
  except : List Cond := []
  vals : List Val := []
  timing : List Timing := []
  sanctions : List Sanction := []
  /-- Every provision, statute or document the clause refers to. -/
  refs : List Ref := []
  /-- Definitions in `TxLaw.Harris.Rules.*` that model this clause, as
  double-backtick names: ``TxLaw.Harris.Rules.General.isPerson. -/
  model : List Lean.Name := []
  issues : List Issue := []
  gloss : String := ""
  /-- The norm leaves the act to the actor's discretion where the kind alone
  does not say so: a fee that "may be charged", a cost the County "may
  recover", a sanction that "may be imposed". -/
  discretionary : Bool := false
  /-- A table the clause states (one `Row` per printed row), instead of
  flattening it into `vals` and prose. -/
  table : List Row := []
  /-- L4's `WITHIN` (<https://legalese.com/l4/reference/regulative/consequences#within>):
  the ids of norms in this shard, usually of kind `deadline`, that set the
  time limit of this obligation, prohibition, permission, deadline or
  standard when another clause states it. -/
  within : List String := []
  /-- L4's `LEST` (<https://legalese.com/l4/reference/regulative/consequences#hence-and-lest>):
  the ids of norms in this shard that follow a breach of this obligation or
  prohibition: a `penalty`, a `ground` for denial or revocation, or a duty
  or power that the breach triggers (to correct, to pay, to revoke). -/
  lest : List String := []
  /-- L4's `HENCE`: the ids of norms in this shard that follow when this norm
  is complied with or the permission is used: the next step of a process (a
  duty to review once an application is filed, a permit to issue once the
  fee is paid). -/
  hence : List String := []
  deriving Repr

/-- `src` repeats `canon` word for word (after normalization): it is not
formalized again. `cluster` is the `dups.json` cluster id. -/
structure SameAs where
  src : Src
  canon : Src
  cluster : String := ""
  deriving Repr

/-- Kinds of line that carry no rule. -/
inductive AsideKind where
  /-- "(Order of 4-27-2021, § 5)", "Adopted April 27, 2021", "Amended by Ord. ..." -/
  | history
  /-- Editor's notes, "[Note: ...]", "State Law reference: ...", "Cross
  reference: ..." (no legal effect under Ch. 1 Sec 4 and Sec 6). -/
  | editorNote
  /-- A caption or sub-heading inside the text ("Applicant Review"). -/
  | caption
  /-- A drafting placeholder ("[^^placeholder ...]") or a figure/table/image
  stand-in with no content. -/
  | placeholder
  /-- An example or illustration that states no rule of its own. -/
  | example
  /-- Signature, seal, notary, jurat or attestation blocks ("ATTEST:",
  "Signed this ... day of ...", "County Clerk"). -/
  | attestation
  /-- Lists of sources, references, resources, acknowledgements: no rule (put
  what they cite in `refs` when it is a document the code relies on). -/
  | bibliography
  /-- Recitals and narrative background that state no rule ("WHEREAS ...",
  "Commissioners Court approved the creation of the Corporation on ...",
  histories of a program). Findings that state the regulation's purpose are
  `purpose` norms, not asides. -/
  | recital
  deriving Repr, BEq

/-- Lines that carry no rule. A line holding both a rule and a history note is
covered by the norm, not by an aside. -/
structure Aside where
  src : Src
  kind : AsideKind
  gloss : String := ""
  /-- What an editor's note or state law reference cites (checked like a
  norm's refs, though it has no legal effect). -/
  refs : List Ref := []
  /-- What the lines leave open (a worked example that disagrees with its
  rule, a footnote that differs from its near-duplicate). -/
  issues : List Issue := []
  /-- Rules-block definitions or theorems that model the lines (an example
  theorem for a worked example). -/
  model : List Lean.Name := []
  deriving Repr

/-- A shard's formalization. `items` is generated by
`python3 -I tools/harris_shards.py . lean <id>`. -/
structure Shard where
  id : String
  items : List (Nat × String)
  norms : List Norm
  sameAs : List SameAs := []
  asides : List Aside := []

/-! ## Checks -/

/-- The line table entry of a provision. -/
def lineInfo? (chap : Nat) (name : String) : Option LineInfo :=
  lineTable.find? fun i => i.chap == chap && i.name == name

/-- The provision exists and every line number is in range. -/
def srcOk (chap : Nat) (name : String) (lines : List Nat) : Bool :=
  match lineInfo? chap name with
  | none => false
  | some i => lines.all fun l => 1 ≤ l && l ≤ i.lines

def Src.ok (s : Src) : Bool := srcOk s.chap s.name s.lines

/-- Is the state chapter in the corpus? -/
def stateChapterExists (c : Code) (ch : String) : Bool :=
  (corpus c).any fun x => x.id == ch

def Ref.ok (ids : List String) : Ref → Bool
  | .county c n ls => srcOk c n ls
  | .state c s => citesExist [(c, s)]
  | .stateCh c ch => stateChapterExists c ch
  | .norm id => ids.contains id
  | .ext d => d != ""
  | .stub id => TxLaw.Entities.stubs.any (·.id == id)

def Qty.refs : Qty → List Ref
  | .per q _ => q.refs
  | .paramRef _ r => [r]
  | .neg q | .times _ q | .pctOf _ q | .scaled q _ _ => q.refs
  | .sum qs | .max qs | .min qs => qs.attach.flatMap fun ⟨q, _⟩ => q.refs
  | .ratio a b => a.refs ++ b.refs
  | _ => []

def Bound.qtys : Bound → List Qty
  | .eq q | .ge q | .gt q | .le q | .lt q => [q]
  | .between a b | .outside a b | .range a b _ _ | .tol a b => [a, b]
  | .oneOf qs => qs
  | .positive => []

def Timing.qtys : Timing → List Qty
  | .within d _ | .before d _ | .after d _ | .lasting d | .every d => [d]
  | .opensBefore d _ | .through d _ => [d]
  | .by_ q | .on q | .from_ q | .asOf q _ => [q]
  | .daily a b => [a, b]
  | .span a b => a.qtys ++ b.qtys
  | .onDays _ t => t.qtys
  | .anyOf ts | .latest ts | .earliest ts => ts.attach.flatMap fun ⟨t, _⟩ => t.qtys
  | _ => []

def Cond.refs : Cond → List Ref
  | .ref r => [r]
  | .cmp _ b => b.qtys.flatMap Qty.refs
  | .time t => t.qtys.flatMap Qty.refs
  | .not c => c.refs
  | .all cs => cs.attach.flatMap fun ⟨c, _⟩ => c.refs
  | .any cs => cs.attach.flatMap fun ⟨c, _⟩ => c.refs
  | _ => []

def Cond.qtys : Cond → List Qty
  | .cmp _ b => b.qtys
  | .time t => t.qtys
  | .not c => c.qtys
  | .all cs => cs.attach.flatMap fun ⟨c, _⟩ => c.qtys
  | .any cs => cs.attach.flatMap fun ⟨c, _⟩ => c.qtys
  | _ => []

/-- Every timing inside a condition (for `Timing.ok`). -/
def Cond.timings : Cond → List Timing
  | .time t => [t]
  | .not c => c.timings
  | .all cs => cs.attach.flatMap fun ⟨c, _⟩ => c.timings
  | .any cs => cs.attach.flatMap fun ⟨c, _⟩ => c.timings
  | _ => []

def Sanction.qtys : Sanction → List Qty
  | .fine b | .civilPenalty b | .jail b => b.qtys
  | .discretionary s => s.qtys
  | _ => []

def Sanction.refs : Sanction → List Ref
  | .asProvided r _ | .violationOf r => [r]
  | .discretionary s => s.refs
  | _ => []

def Issue.refs : Issue → List Ref
  | .conflict r _ => [r]
  | .differs r _ _ => [r]
  | _ => []

def Row.qtys (r : Row) : List Qty :=
  r.vals.flatMap (·.b.qtys) ++ r.cond.flatMap Cond.qtys

/-- Every quantity the norm states. -/
def Norm.qtys (n : Norm) : List Qty :=
  n.vals.flatMap (·.b.qtys) ++ n.cond.flatMap Cond.qtys ++ n.except.flatMap Cond.qtys ++
    n.timing.flatMap Timing.qtys ++ n.sanctions.flatMap Sanction.qtys ++
    n.table.flatMap Row.qtys

/-- Every reference the norm makes, wherever it is written. -/
def Norm.allRefs (n : Norm) : List Ref :=
  n.refs ++ n.cond.flatMap Cond.refs ++ n.except.flatMap Cond.refs ++
    n.qtys.flatMap Qty.refs ++ n.issues.flatMap Issue.refs ++
    n.sanctions.flatMap Sanction.refs ++ n.table.flatMap (·.cond.flatMap Cond.refs)

def validDate (d : Nat) : Bool :=
  let y := d / 10000
  let m := d / 100 % 100
  let dd := d % 100
  1800 ≤ y && y ≤ 2100 && 1 ≤ m && m ≤ 12 && 1 ≤ dd && dd ≤ 31

def validClock (hm : Nat) : Bool := hm / 100 ≤ 24 && hm % 100 < 60

/-- A unit is named (no empty `other` or `item`) all the way down. -/
def UoM.ok : UoM → Bool
  | .other n | .item n => n != ""
  | .quot a b | .prod a b => a.ok && b.ok
  | _ => true

def Qty.ok : Qty → Bool
  | .money _ => true
  | .num _ u => u != .other "" && u.ok
  | .frac _ q u => q != 0 && u != .other "" && u.ok
  | .per q u => q.ok && u != .other "" && u.ok
  | .date d => validDate d
  | .dayOfYear md => 1 ≤ md / 100 && md / 100 ≤ 12 && 1 ≤ md % 100 && md % 100 ≤ 31
  | .clock hm => validClock hm
  | .param n _ => n != ""
  | .paramRef n _ => n != ""
  | .neg q | .times _ q | .pctOf _ q => q.ok
  | .sum qs | .max qs | .min qs => !qs.isEmpty && qs.attach.all fun ⟨q, _⟩ => q.ok
  | .var n => n != ""
  | .scaled q w f => q.ok && w != "" && f != 0
  | .ratio a b => a.ok && b.ok
  | .grade s v => s != "" && v != ""
  | .clockIn hm z => validClock hm && z != ""

/-- Is this a time of day? -/
def Qty.isClock : Qty → Bool
  | .clock _ | .clockIn _ _ => true
  | _ => false

/-- Structural checks on a timing beyond its quantities: a daily window
runs between times of day, `onDays` names days, alternatives are not empty. -/
def Timing.ok : Timing → Bool
  | .daily a b => a.isClock && b.isClock
  | .onDays ds t => !ds.isEmpty && t.ok
  | .span a b => a.ok && b.ok
  | .anyOf ts | .latest ts | .earliest ts => !ts.isEmpty && ts.attach.all fun ⟨t, _⟩ => t.ok
  | .opensBefore _ e | .through _ e | .priorTo e | .during e => e != ""
  | .asOf _ w => w != ""
  | _ => true

/-- The value of a plain quantity as a fraction `(numerator, denominator)`,
for comparing the ends of a `between`; `none` when not comparable. -/
def Qty.ratio? : Qty → Option (Nat × Nat)
  | .money c => some (c, 1)
  | .num d _ => some (d.m, 10 ^ d.e)
  | .frac p q _ => some (p, q)
  | _ => none

/-- `lo ≤ hi` when both are plain quantities (otherwise not checked). -/
def ordered (lo hi : Qty) : Bool :=
  match lo.ratio?, hi.ratio? with
  | some (a, b), some (c, d) => a * d ≤ c * b
  | _, _ => true

def Bound.ok : Bound → Bool
  | .between lo hi | .outside lo hi | .range lo hi _ _ => lo.ok && hi.ok && ordered lo hi
  | .oneOf qs => !qs.isEmpty && qs.all Qty.ok
  | b => b.qtys.all Qty.ok

/-- Money, or a value standing for an amount of money (set elsewhere, or
derived: the greater of two amounts, a percentage of a price). -/
def Qty.isMoneyish : Qty → Bool
  | .money _ | .param _ _ | .paramRef _ _ | .pctOf _ _ => true
  | .per (.num _ .percent) _ => true
  | .per q _ | .times _ q | .scaled q _ _ => q.isMoneyish
  | .sum qs | .max qs | .min qs => qs.attach.any fun ⟨q, _⟩ => q.isMoneyish
  | _ => false

/-- The fields a kind cannot do without. -/
def Norm.shapeOk (n : Norm) : Bool :=
  match n.kind with
  | .definition => n.term != "" && n.act != ""
  | .obligation | .prohibition | .permission | .power | .procedure
  | .standard | .recommendation | .exemption | .eligibility
  | .liability | .undertaking | .contractTerm | .designation | .ground => n.act != ""
  | .fee => (n.vals.any fun v => v.b.qtys.any Qty.isMoneyish) ||
      (n.table.any fun r => r.vals.any fun v => v.b.qtys.any Qty.isMoneyish)
  | .penalty => !n.sanctions.isEmpty
  | .deadline | .validity => !n.timing.isEmpty
  | .adoption | .localAmendment => !n.refs.isEmpty
  | .target => !n.vals.isEmpty || !n.table.isEmpty
  | _ => n.act != "" || n.gloss != ""

/-- Every timing the norm states, including those inside conditions. -/
def Norm.timings (n : Norm) : List Timing :=
  n.timing ++ n.cond.flatMap Cond.timings ++ n.except.flatMap Cond.timings ++
    n.table.flatMap (·.cond.flatMap Cond.timings)

def Norm.ok (ids : List String) (n : Norm) : Bool :=
  n.id != "" && n.src.ok && n.shapeOk &&
  n.qtys.all Qty.ok &&
  n.vals.all (·.b.ok) &&
  n.table.all (fun r => r.label != "" && r.vals.all (·.b.ok)) &&
  n.timings.all Timing.ok &&
  n.allRefs.all (Ref.ok ids)

def Kind.label : Kind → String
  | .definition => "definition" | .construction => "construction" | .scope => "scope"
  | .purpose => "purpose" | .establishment => "establishment" | .composition => "composition"
  | .power => "power" | .obligation => "obligation" | .prohibition => "prohibition"
  | .permission => "permission" | .exemption => "exemption" | .eligibility => "eligibility"
  | .procedure => "procedure" | .deadline => "deadline" | .fee => "fee" | .penalty => "penalty"
  | .standard => "standard" | .adoption => "adoption" | .effective => "effective"
  | .amendment => "amendment" | .severability => "severability"
  | .recommendation => "recommendation" | .record => "record"
  | .validity => "validity" | .liability => "liability" | .target => "target"
  | .undertaking => "undertaking" | .contractTerm => "contractTerm"
  | .designation => "designation" | .ground => "ground"
  | .localAmendment => "localAmendment"

/-- Is `k` a kind L4 writes as a rule (`MUST`, `SHANT`, `MAY`)? Besides
obligations, prohibitions and permissions, a `deadline` (a timed duty: who
must do what by when) and a `standard` (what a thing must meet) are duties. -/
def Kind.deontic : Kind → Bool
  | .obligation | .prohibition | .permission | .deadline | .standard => true
  | _ => false

/-- Kinds a `lest` link may point to: what follows a breach. -/
def Kind.lestTarget : Kind → Bool
  | .penalty | .ground | .obligation | .prohibition | .permission | .power
  | .procedure | .liability | .deadline => true
  | _ => false

/-- Kinds a `hence` link may point to: what follows compliance. -/
def Kind.henceTarget : Kind → Bool
  | .obligation | .prohibition | .permission | .power | .procedure | .deadline
  | .standard | .validity | .eligibility | .fee => true
  | _ => false

/-- What is wrong with `n`'s `within`, `lest` and `hence` links, given the
shard's norms. A link must name another norm of the same shard, of a kind
that fits; only an obligation, prohibition or permission carries links; a
`within` target states a timing; a permission has no `lest` (in L4, not
using a permission is never a breach). -/
def Norm.linkProblems (find : String → Option Norm) (n : Norm) : List String :=
  let links := n.within ++ n.lest ++ n.hence
  if links.isEmpty then [] else
  let src := if n.kind.deontic then [] else [s!"only an obligation, prohibition, permission, deadline or standard carries within/lest/hence links"]
  let may := if n.kind == .permission && !n.lest.isEmpty then ["a permission has no lest"] else []
  let check (what : String) (ok : Norm → Bool) (ids : List String) : List String :=
    ids.filterMap fun i =>
      if i == n.id then some s!"{what} {i}: links to itself" else
      match find i with
      | none => some s!"{what} {i}: no such norm in the shard"
      | some m => if ok m then none else some s!"{what} {i}: a {m.kind.label} norm does not fit"
  src ++ may ++
    check "within" (fun m => !m.timing.isEmpty) n.within ++
    check "lest" (·.kind.lestTarget) n.lest ++
    check "hence" (·.kind.henceTarget) n.hence

/-- Ids that occur more than once. -/
def dupIds (ids : List String) : List String :=
  (ids.filter fun i => (ids.filter (· == i)).length > 1).eraseDups

/-- Lines of `(chap, name)` covered by a list of sources: `none` = all of them. -/
def coveredBy (chap : Nat) (name : String) (srcs : List Src) : Option (List Nat) :=
  let mine := srcs.filter fun s => s.chap == chap && s.name == name
  if mine.any (·.lines.isEmpty) then none else some (mine.flatMap (·.lines))

/-- Non-blank lines of a shard item no norm, `SameAs` or `Aside` covers. -/
def uncoveredLines (s : Shard) (chap : Nat) (name : String) : List Nat :=
  match lineInfo? chap name with
  | none => []
  | some i =>
    let srcs := s.norms.map (·.src) ++ s.sameAs.map (·.src) ++ s.asides.map (·.src)
    match coveredBy chap name srcs with
    | none => []
    | some ls => (lns 1 i.lines).filter fun l => !i.blank.contains l && !ls.contains l

/-- Everything wrong with a shard, as messages. A shard file ends with
`#guard shard.problems.isEmpty`; when that fails, `#eval shard.problems`
says why. -/
def Shard.problems (s : Shard) : List String :=
  let ids := s.norms.map (·.id)
  let items := s.items.filterMap fun (c, n) =>
    if (lineInfo? c n).isSome then none else some s!"shard item ({c}, {n}) is not a provision"
  let dups := (dupIds ids).map fun i => s!"duplicate norm id {i}"
  let bad := s.norms.filterMap fun n =>
    if n.ok ids then none else
      let why :=
        (if n.id == "" then ["empty id"] else []) ++
        (if n.src.ok then [] else ["bad src"]) ++
        (if n.shapeOk then [] else ["kind lacks its required fields"]) ++
        (if n.qtys.all Qty.ok && n.vals.all (·.b.ok) &&
            n.table.all (fun r => r.label != "" && r.vals.all (·.b.ok)) then []
          else ["malformed quantity or table row"]) ++
        (if n.timings.all Timing.ok then [] else ["malformed timing"]) ++
        (n.allRefs.filter (!Ref.ok ids ·)).map fun r => s!"unresolved ref {repr r}"
      some s!"norm {n.id}: {why}"
  let find := fun i => s.norms.find? (·.id == i)
  let links := s.norms.flatMap fun n => (n.linkProblems find).map fun m => s!"norm {n.id}: {m}"
  let same := s.sameAs.filterMap fun x =>
    if x.src.ok && x.canon.ok then none
    else some s!"sameAs {x.src.name} -> {x.canon.name}: bad source"
  let aside := s.asides.filterMap fun x =>
    if x.src.ok && (x.refs ++ x.issues.flatMap Issue.refs).all (Ref.ok ids) then none
    else some s!"aside {x.src.name} {x.src.lines}: bad source or unresolved ref"
  let outside := (s.norms.map (·.src) ++ s.sameAs.map (·.src) ++ s.asides.map (·.src)).filterMap
    fun x => if s.items.contains (x.chap, x.name) || (lineInfo? x.chap x.name).isNone then none
      else some s!"source ({x.chap}, {x.name}) is not in the shard (allowed only for narrative provisions you report)"
  let cover := s.items.filterMap fun (c, n) =>
    match uncoveredLines s c n with
    | [] => none
    | ls => some s!"({c}, {n}): lines {ls} not covered"
  items ++ dups ++ bad ++ links ++ same ++ aside ++ outside.eraseDups ++ cover

/-! ## Summaries -/

/-- How many norms of each kind, for reports: `#eval shard.byKind`. -/
def Shard.byKind (s : Shard) : List (String × Nat) :=
  let ks := (s.norms.map (·.kind.label)).eraseDups
  ks.map fun k => (k, (s.norms.filter (·.kind.label == k)).length)

/-! ## Self-checks of the extended constructors -/

#guard (Qty.sum [qty 7 .foot, qty 6 .inch]).ok
#guard (Qty.max [.times ⟨5, 0⟩ (.var "length of the dog"), qty 10 .foot]).ok
#guard (Qty.neg (qty 40 .degF)).ok
#guard (Qty.scaled (dec 33 1 .person) "million" 1_000_000).ok
#guard (Qty.ratio (qty 3 (.item "horizontal")) (qty 1 (.item "vertical"))).ok
#guard !(Qty.num ⟨1, 0⟩ (.item "")).ok
#guard (Timing.daily (.clock 2200) (.clock 600)).ok
#guard !(Timing.daily (qty 1 .day) (.clock 600)).ok
#guard (Timing.anyOf [.during "tenure", .through (qty 1 .year) "the end of tenure"]).ok
#guard (Bound.oneOf [qty 4 .inch, qty 8 .inch]).ok
#guard !(Bound.outside (qty 600 .count) (qty 20 .count)).ok
#guard (Bound.range (qty 2 .percent) (qty 5 .percent) true false).ok
#guard (Qty.per (dec 10 0 .percent) .year).isMoneyish
#guard (Cond.time (.daily (.clock 2200) (.clock 600))).qtys.length == 2
#guard (Sanction.discretionary (.asProvided (.ext "LGC ch. 176") "criminal penalties")).refs.length == 1

end TxLaw.Harris.Norm
