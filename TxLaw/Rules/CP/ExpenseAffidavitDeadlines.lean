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

Modelled: the service deadlines; the supplement deadlines; the rule that the
affidavit proves reasonableness and necessity but never causation ((b), (f)).

Not modelled: who may make an affidavit and what it must contain ((c), (f)); the
filing of the notices ((d-2), (g)); whether a counteraffidavit is made by a
qualified person; the Rules of Civil Procedure's own expert-designation dates
(taken as facts, `ruleDate`); an agreement or leave to change a deadline ((i)) is
a `Bool` finding. This is a reading aid, not legal advice.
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
  /-- "the date ... must designate any expert witness as required by the Texas Rules
  of Civil Procedure". (d)(3), (d-1)(2) -/
  ruleDate : Option Day := none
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

/-- § 18.001(d): serve the affidavit "by the earlier of: (1) 90 days after the
date the defendant files an answer; (2) the date the offering party must designate
any expert witness under a court order; or (3) ... under the Texas Rules of Civil
Procedure." A designation date that does not exist is not a deadline. -/
def s18001_d (c : Case) : Day :=
  match earliest [some (c.answerFiled.plus 90), c.orderDate, c.ruleDate] with
  | some d => d
  | none => c.answerFiled.plus 90

/-- § 18.001(d-1): for services "provided for the first time by a provider after the
date the defendant files an answer", the answer's 90 days drop out: the earlier of
the order date and the rule date. If neither exists the text sets no deadline here
(`none`). -/
def s18001_d1 (c : Case) : Option Day := earliest [c.orderDate, c.ruleDate]

/-- § 18.001(e): the counteraffidavit is due "by the earlier of: (1) 120 days after
the date the defendant files its answer; (2) the date the party offering the
counteraffidavit must designate expert witnesses under a court order; or (3) ... as
required by the Texas Rules of Civil Procedure." -/
def s18001_e (c : Case) : Day :=
  match earliest [some (c.answerFiled.plus 120), c.orderDate, c.ruleDate] with
  | some d => d
  | none => c.answerFiled.plus 120

/-- § 18.001(e-1): where the affidavit was served under (d-1), the counteraffidavit
is due "by the later of: (1) 30 days after service of the affidavit ...; (2) the date
... under a court order; or (3) ... the Texas Rules of Civil Procedure." -/
def s18001_e1 (c : Case) (affidavitServed : Day) : Day :=
  match latest [some (affidavitServed.plus 30), c.orderDate, c.ruleDate] with
  | some d => d
  | none => affidavitServed.plus 30

/-- § 18.001(h)(1): continuing services after a deadline: supplement the affidavit "on
or before the 60th day before the date the trial commences". -/
def s18001_h1 (c : Case) : Day := c.trialStart.minus 60

/-- § 18.001(h)(2): supplement the counteraffidavit "on or before the 30th day before
the date the trial commences". -/
def s18001_h2 (c : Case) : Day := c.trialStart.minus 30

/-- § 18.001(d), timely: served on or before the deadline. **A choice:** "by the
earlier of" is read as on or before that day. See `CaseLaw.byMeansOnOrBefore`. -/
def timelyAffidavit (c : Case) (served : Day) : Bool := served ≤ s18001_d c

/-- § 18.001(e), timely counteraffidavit. -/
def timelyCounter (c : Case) (served : Day) : Bool := served ≤ s18001_e c

/-- § 18.001(b): what an unchallenged affidavit supports. `true` = the affidavit is
sufficient evidence of that element. Causation is never supported ((b), (f)). -/
inductive Element where
  | reasonableness | necessity | causation
  deriving DecidableEq, Repr

def affidavitSupports (timely controverted : Bool) : Element → Bool
  | .causation => false
  | _ => timely && !controverted

/-! ## 3. Citations -/

/-- The sections this file reads. -/
def cites : List (Code × String) := [(.CP, "18.001")]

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
example : s18001_d plain = date 2026 4 15 := by decide

/-- An earlier court-ordered designation date overrides the 90 days. -/
example : s18001_d (withOrder (date 2026 3 1)) = date 2026 3 1 := by decide

/-- A later designation date does not extend the 90 days. -/
example : s18001_d (withRule (date 2026 9 1)) = date 2026 4 15 := by decide

/-- The affidavit deadline is never later than 90 days after the answer. -/
theorem affidavit_deadline_le_90 (c : Case) : s18001_d c ≤ c.answerFiled.plus 90 := by
  rcases h1 : c.orderDate with _ | o <;> rcases h2 : c.ruleDate with _ | r <;>
    simp [s18001_d, earliest, h1, h2, Day.le_def, LawCore.Day.plus] <;>
    (repeat' split) <;> simp_all <;> omega

/-- Counteraffidavit: the answer plus 120 days, unless a designation comes first. -/
example : s18001_e plain = date 2026 5 15 := by decide

/-- (e-1): the later of 30 days after service and the designation dates. -/
example : s18001_e1 (withOrder (date 2026 8 1)) (date 2026 6 1) = date 2026 8 1 := by decide

example : s18001_e1 (withOrder (date 2026 6 5)) (date 2026 6 1) = date 2026 7 1 := by decide

/-- (h): trial on 11 January 2027: affidavit supplement by 12 November 2026,
counteraffidavit by 12 December 2026. -/
example : s18001_h1 plain = date 2026 11 12 ∧ s18001_h2 plain = date 2026 12 12 := by decide

/-- The counteraffidavit supplement date is never earlier than the affidavit's. -/
theorem supplement_order (c : Case) : s18001_h1 c ≤ s18001_h2 c := by
  simp only [s18001_h1, s18001_h2, Day.le_def, LawCore.Day.minus]
  omega

/-- Causation is never proved by the affidavit, however timely and unchallenged. -/
theorem never_causation (t k : Bool) : affidavitSupports t k .causation = false := rfl

/-- Timely and unchallenged: reasonableness and necessity are supported. -/
example : affidavitSupports true false .reasonableness = true ∧
    affidavitSupports true false .necessity = true ∧
    affidavitSupports true true .necessity = false := by decide

/-- Served on the 90th day is in time; the 91st is not. -/
example : timelyAffidavit plain (date 2026 4 15) = true ∧
    timelyAffidavit plain (date 2026 4 16) = false := by decide

/-! ## 5. What the text leaves open -/

namespace CaseLaw

/-- `timelyAffidavit`, `timelyCounter`. -/
def byMeansOnOrBefore : OpenQuestion where
  sections := [(.CP, "18.001")]
  question := "Subsections (d) and (e) say the affidavit must be served 'by the earlier of' \
    several dates. Is service on the deadline day itself timely?"
  assumed := "Yes: 'by' a date includes that date (`served ≤ deadline`), as Subsection (h) says \
    'on or before' where it means that."

theorem byMeansOnOrBefore_settled : Settled byMeansOnOrBefore := sorry

/-- `s18001_d1` returns `none` when no designation date exists. -/
def d1WithoutDesignation : OpenQuestion where
  sections := [(.CP, "18.001")]
  question := "Subsection (d-1) names only the two designation dates as deadlines for a \
    provider who first treats after the answer. If no order or rule sets a designation date, \
    is there any deadline for that affidavit?"
  assumed := "No deadline from (d-1) itself: `s18001_d1` is `none`, and the 90-day rule of \
    (d) does not apply because (d-1) begins 'Notwithstanding Subsection (d)'."

theorem d1WithoutDesignation_settled : Settled d1WithoutDesignation := sorry

end CaseLaw

end TxLaw.Rules.CP.ExpenseAffidavitDeadlines
