import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code § 18.001: deadlines for the affidavit and counteraffidavit on the cost of services

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text subsection by subsection,
what follows.

A party may prove that a charge for a service was reasonable and the service
necessary by affidavit, unless a counteraffidavit is served in time. This block
computes the last day to serve each affidavit: § 18.001(d) and (d-1) for the
affidavit, (e) and (e-1) for the counteraffidavit, (h) for supplements.

Modelled: the service deadlines, with a period of days rolled past a weekend or
holiday (Gov't Code § 311.014(b)); a deadline altered by agreement or leave ((i));
the supplement deadlines; the sworn-account exclusion ((a)); the rule that the
affidavit proves reasonableness and necessity but never causation ((b), (f)).

Not modelled: who may make an affidavit and what it must contain ((c), (f)); the
filing of the notices ((d-2), (g)); whether a counteraffidavit is made by a
qualified person; the Rules of Civil Procedure's own expert-designation dates
(taken as facts). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.ExpenseAffidavitDeadlines

open TxLaw.Rules

/-! ## 1. Types -/

/-- The dates § 18.001 reads from a case. A designation date that no order or rule
sets is `none`. -/
structure Case where
  /-- "the date the defendant files an answer". (d)(1), (e)(1) -/
  answerFiled : Day
  /-- "the date the offering party must designate any expert witness under a court
  order". (d)(2), (d-1)(1) -/
  orderDate : Option Day := none
  /-- The same "as required by the Texas Rules of Civil Procedure". (d)(3), (d-1)(2) -/
  ruleDate : Option Day := none
  /-- "the date the party offering the counteraffidavit must designate expert
  witnesses under a court order". (e)(2), (e-1)(2) -/
  counterOrderDate : Option Day := none
  /-- The same under the Rules of Civil Procedure. (e)(3), (e-1)(3) -/
  counterRuleDate : Option Day := none
  /-- The services are "provided for the first time by a provider after the date
  the defendant files an answer". (d-1) -/
  newProvider : Bool := false
  /-- A different affidavit deadline set "by all parties ... by agreement or with
  leave of the court". (i) -/
  alteredAffidavitDeadline : Option Day := none
  /-- The same for the counteraffidavit. (i) -/
  alteredCounterDeadline : Option Day := none
  /-- "continuing services are provided after a relevant deadline". (h) -/
  continuingServices : Bool := false
  /-- The action is "an action on a sworn account". (a) -/
  swornAccount : Bool := false
  /-- "the date the trial commences". (h) -/
  trialStart : Day
  deriving DecidableEq, Repr

/-! ## 2. The text, subsection by subsection -/

/-- The earliest of the dates that exist; `none` if none does. -/
def earliest : List (Option Day) → Option Day
  | [] => none
  | none :: r => earliest r
  | some d :: r => match earliest r with
      | none => some d
      | some e => some (if d ≤ e then d else e)

/-- The latest of the dates that exist; `none` if none does. -/
def latest : List (Option Day) → Option Day
  | [] => none
  | none :: r => latest r
  | some d :: r => match latest r with
      | none => some d
      | some e => some (if e ≤ d then d else e)

/-- A period of days that ends on a weekend or holiday runs to the next day that
is neither. Gov't Code § 311.014(b) -/
def rolled (holiday : Holidays) (d : Day) : Day := d.rollPast fun x => isWeekend x || holiday x

/-- § 18.001(d): serve the affidavit "by the earlier of: (1) 90 days after the
date the defendant files an answer; (2) the date the offering party must designate
any expert witness under a court order; or (3) ... as required by the Texas Rules
of Civil Procedure." A designation date that does not exist is not a deadline. **A
choice:** only the period of days rolls, not a designation date; see
`CaseLaw.weekendDeadlines`. -/
def s18001_d (holiday : Holidays) (c : Case) : Day :=
  let ninety := rolled holiday (c.answerFiled.plus 90)
  match earliest [some ninety, c.orderDate, c.ruleDate] with
  | some d => d
  | none => ninety

/-- § 18.001(d-1): for services "provided for the first time by a provider after the
date the defendant files an answer", the answer's 90 days drop out: the earlier of
the order date and the rule date. If neither exists the text sets no deadline here
(`none`). -/
def s18001_d1 (c : Case) : Option Day := earliest [c.orderDate, c.ruleDate]

/-- § 18.001(e): the counteraffidavit is due "by the earlier of: (1) 120 days after
the date the defendant files its answer; (2) the date the party offering the
counteraffidavit must designate expert witnesses under a court order; or (3) ... as
required by the Texas Rules of Civil Procedure." -/
def s18001_e (holiday : Holidays) (c : Case) : Day :=
  let limit := rolled holiday (c.answerFiled.plus 120)
  match earliest [some limit, c.counterOrderDate, c.counterRuleDate] with
  | some d => d
  | none => limit

/-- § 18.001(e-1): where the affidavit was served under (d-1), the counteraffidavit
is due "by the later of: (1) 30 days after service of the affidavit ...; (2) the date
... under a court order; or (3) ... the Texas Rules of Civil Procedure." -/
def s18001_e1 (holiday : Holidays) (c : Case) (affidavitServed : Day) : Day :=
  let limit := rolled holiday (affidavitServed.plus 30)
  match latest [some limit, c.counterOrderDate, c.counterRuleDate] with
  | some d => d
  | none => limit

/-- The affidavit deadline in force: as altered under (i), else (d-1) for a new
provider, else (d). `none` if the text sets none. -/
def affidavitDeadline (holiday : Holidays) (c : Case) : Option Day :=
  match c.alteredAffidavitDeadline with
  | some d => some d
  | none => if c.newProvider then s18001_d1 c else some (s18001_d holiday c)

/-- The counteraffidavit deadline in force, given when the affidavit was served. -/
def counterDeadline (holiday : Holidays) (c : Case) (affidavitServed : Day) : Day :=
  match c.alteredCounterDeadline with
  | some d => d
  | none => if c.newProvider then s18001_e1 holiday c affidavitServed else s18001_e holiday c

/-- § 18.001(h)(1): continuing services after a deadline: supplement the affidavit "on
or before the 60th day before the date the trial commences". -/
def s18001_h1 (c : Case) : Day := c.trialStart.minus 60

/-- § 18.001(h)(2): supplement the counteraffidavit "on or before the 30th day before
the date the trial commences". -/
def s18001_h2 (c : Case) : Day := c.trialStart.minus 30

/-- A supplement to the affidavit is in time: there were continuing services, and
it is served on or before (h)(1)'s day. -/
def timelySupplementAffidavit (c : Case) (served : Day) : Bool :=
  c.continuingServices && served ≤ s18001_h1 c

/-- The same for the counteraffidavit, (h)(2). -/
def timelySupplementCounter (c : Case) (served : Day) : Bool :=
  c.continuingServices && served ≤ s18001_h2 c

/-- The affidavit is timely. **A choice:** "by the earlier of" is read as on or
before that day; see `CaseLaw.byMeansOnOrBefore`. -/
def timelyAffidavit (holiday : Holidays) (c : Case) (served : Day) : Bool :=
  match affidavitDeadline holiday c with
  | some d => served ≤ d
  | none => true

/-- A timely counteraffidavit. -/
def timelyCounter (holiday : Holidays) (c : Case) (affidavitServed served : Day) : Bool :=
  served ≤ counterDeadline holiday c affidavitServed

/-- § 18.001(b): what an affidavit supports. -/
inductive Element where
  | reasonableness | necessity | causation
  deriving DecidableEq, Repr

/-- `true` = the affidavit is sufficient evidence of that element: it is served in
time, and no counteraffidavit is "served as provided by this section". Not for an
action on a sworn account ((a)), and never for causation ((b), (f)). -/
def affidavitSupports (holiday : Holidays) (c : Case) (affidavitServed : Day)
    (counterServed : Option Day) : Element → Bool
  | .causation => false
  | _ => !c.swornAccount && timelyAffidavit holiday c affidavitServed &&
      !counterServed.any (timelyCounter holiday c affidavitServed)

/-! ## 3. Citations -/

/-- The sections this file reads. -/
def cites : List (Code × String) := [(.CP, "18.001"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ## 4. Statements and proofs -/

/-- A case answered 15 January 2026, tried 11 January 2027, with no designation dates. -/
def plain : Case := { answerFiled := date 2026 1 15, trialStart := date 2027 1 11 }

/-- The same, with a court-ordered designation date. -/
def withOrder (d : Day) : Case := { plain with orderDate := some d }

/-- The same, with a designation date from the Rules of Civil Procedure. -/
def withRule (d : Day) : Case := { plain with ruleDate := some d }

/-- With no designation date, the answer plus 90 days governs. -/
example : s18001_d noHolidays plain = date 2026 4 15 := by decide

/-- Answered 5 January 2026: day 90 is Sunday 5 April, so Monday the 6th. -/
example : s18001_d noHolidays { plain with answerFiled := date 2026 1 5 } = date 2026 4 6 := by
  decide

/-- An earlier court-ordered designation date overrides the 90 days. -/
example : s18001_d noHolidays (withOrder (date 2026 3 1)) = date 2026 3 1 := by decide

/-- A later designation date does not extend the 90 days. -/
example : s18001_d noHolidays (withRule (date 2026 9 1)) = date 2026 4 15 := by decide

/-- Each side's designation date binds only that side. -/
example :
    let c := { plain with orderDate := some (date 2026 3 2), counterOrderDate := some (date 2026 4 1) }
    s18001_d noHolidays c = date 2026 3 2 ∧ s18001_e noHolidays c = date 2026 4 1 := by decide

/-- Counteraffidavit: the answer plus 120 days, unless a designation comes first. -/
example : s18001_e noHolidays plain = date 2026 5 15 := by decide

/-- (e-1): the later of 30 days after service and the designation dates. -/
example : s18001_e1 noHolidays { plain with counterOrderDate := some (date 2026 8 3) }
    (date 2026 6 1) = date 2026 8 3 := by decide

example : s18001_e1 noHolidays { plain with counterOrderDate := some (date 2026 6 5) }
    (date 2026 6 1) = date 2026 7 1 := by decide

/-- (d-1): a provider first seen after the answer is not held to the 90 days. -/
example : timelyAffidavit noHolidays
    { plain with newProvider := true, orderDate := some (date 2026 8 3) } (date 2026 7 1)
    = true := by decide

/-- (h): trial on 11 January 2027: affidavit supplement by 12 November 2026,
counteraffidavit by 12 December 2026. -/
example : s18001_h1 plain = date 2026 11 12 ∧ s18001_h2 plain = date 2026 12 12 := by decide

/-- No continuing services, no supplement. -/
example : timelySupplementAffidavit plain (date 2026 11 1) = false := by decide

/-- The counteraffidavit supplement date is never earlier than the affidavit's. -/
theorem supplement_order (c : Case) : s18001_h1 c ≤ s18001_h2 c := by
  simp only [s18001_h1, s18001_h2, Day.le_def, LawCore.Day.minus]
  omega

/-- Causation is never proved by the affidavit, however timely and unchallenged. -/
theorem never_causation (holiday : Holidays) (c : Case) (a : Day) (k : Option Day) :
    affidavitSupports holiday c a k .causation = false := rfl

/-- A timely counteraffidavit defeats it; a late one does not. -/
example :
    affidavitSupports noHolidays plain (date 2026 4 1) none .necessity = true ∧
    affidavitSupports noHolidays plain (date 2026 4 1) (some (date 2026 5 1)) .necessity = false ∧
    affidavitSupports noHolidays plain (date 2026 4 1) (some (date 2026 6 1)) .necessity = true ∧
    affidavitSupports noHolidays { plain with swornAccount := true } (date 2026 4 1) none
      .necessity = false := by decide

/-- Served on the 90th day is in time; the 91st is not. -/
example : timelyAffidavit noHolidays plain (date 2026 4 15) = true ∧
    timelyAffidavit noHolidays plain (date 2026 4 16) = false := by decide

/-! ## 5. What the text leaves open -/

namespace CaseLaw

/-- `timelyAffidavit`, `timelyCounter`. -/
def byMeansOnOrBefore : OpenQuestion where
  sections := [(.CP, "18.001")]
  question := "Subsections (d) and (e) say the affidavit must be served 'by the earlier of' \
    several dates. Is service on the deadline day itself timely?"
  assumed := "Yes: 'by' a date includes that date (`served ≤ deadline`), as Subsection (h) says \
    'on or before' where it means that."

def byMeansOnOrBefore_statute : StatuteAnswer byMeansOnOrBefore where
  citation := "Tex. Civ. Prac. & Rem. Code § 18.001(d), (e)"
  code := .CP
  sect := "18.001"
  words := "must serve a copy of the affidavit on each other party to the case by the earlier of"
  holding := "Service on the deadline day is timely. 'By' a date means not later than that date, and for \
    the day-count branches Gov't Code § 311.014(a) (applied by CPRC § 1.002) includes the last \
    day. Subsection (e) uses the same 'by' for counteraffidavits."
  changed := false

/-- `s18001_d1` returns `none` when no designation date exists. -/
def d1WithoutDesignation : OpenQuestion where
  sections := [(.CP, "18.001")]
  question := "Subsection (d-1) names only the two designation dates as deadlines for a \
    provider who first treats after the answer. If no order or rule sets a designation date, \
    is there any deadline for that affidavit?"
  assumed := "No deadline from (d-1) itself: `s18001_d1` is `none`, and the 90-day rule of \
    (d) does not apply because (d-1) begins 'Notwithstanding Subsection (d)'."

theorem d1WithoutDesignation_settled : Settled d1WithoutDesignation := sorry

/-- `s18001_d`, `s18001_e`, `s18001_e1`, `s18001_h1`, `s18001_h2`. -/
def weekendDeadlines : OpenQuestion where
  sections := [(.CP, "18.001")]
  question := "Gov't Code § 311.014(b) extends 'the last day of any period' past a weekend \
    or holiday. Does it move a designation date fixed by order or rule, or the day counted \
    back from trial in Subsection (h)?"
  assumed := "Neither: only the periods counted forward in (d)(1), (e)(1) and (e-1)(1) roll."

theorem weekendDeadlines_settled : Settled weekendDeadlines := sorry

end CaseLaw

end TxLaw.Rules.CP.ExpenseAffidavitDeadlines
