import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Family Code §§ 54.02(j), 51.0412: transfer of a respondent who has turned 18,
and the juvenile court's continuing jurisdiction

§ 54.02(j) lets the juvenile court send a person who is now 18 or older to
criminal court, if no adjudication was made or heard and, among other things,
"it was not practicable to proceed in juvenile court before the 18th birthday".
The text does not say proceed to what. That is an argument of the rules here
(`ProceedTo`). The Supreme Court of Texas read it as proceeding toward
adjudication on 4 December 2026 (*In re L.H.*, No. 25-0229; see
`cases/tex-2026-in-the-matter-of-lh`).

The findings a court makes (practicable, beyond the State's control, due
diligence, probable cause) are inputs. § 54.02(j)(4) asks for a preponderance
of the evidence; how much evidence that takes is not modelled. What the text
dates is computed: "before the 18th birthday" and "since the 18th birthday"
compare a day with the birthday, and § 51.0412 compares the day of filing and
the day of completion with the day the respondent "becomes 18 or 19".
-/

namespace TxLaw.Rules.FA.JuvenileTransfer

open TxLaw.Rules TxLaw.Authority

/-! ## Authorities -/

def s54_02 : Node :=
  { key := "FA-54.02", kind := .statute, cite := "Tex. Fam. Code § 54.02(j)"
    supplies := "When a juvenile court may transfer to criminal court a person who is now 18 or older."
    source := "data/derived/text/FA.jsonl"
    words := "The juvenile court may waive its exclusive original jurisdiction and transfer a person to the appropriate district court or criminal district court for criminal proceedings if:" }

def s51_0412 : Node :=
  { key := "FA-51.0412", kind := .statute, cite := "Tex. Fam. Code § 51.0412"
    supplies := "The juvenile court keeps jurisdiction over an incomplete proceeding filed in time if the prosecutor used due diligence."
    source := "data/derived/text/FA.jsonl"
    words := "The court retains jurisdiction over a person, without regard to the age of the person, who is a respondent in an adjudication proceeding" }

/-! ## § 54.02(j) -/

/-- The classes § 54.02(j)(2) sorts offenses into. -/
inductive OffenseClass where
  | capitalFelony
  /-- An offense under Penal Code § 19.02. -/
  | murder
  | aggravatedControlledSubstance
  /-- A first degree felony other than murder. -/
  | firstDegree
  | secondDegree
  | thirdDegree
  | stateJail
  deriving DecidableEq, Repr

/-- What "proceed in juvenile court" means in § 54.02(j)(4). -/
inductive ProceedTo where
  /-- Move toward adjudication. -/
  | adjudication
  /-- Do anything in the case, a transfer hearing included. -/
  | anyStep
  deriving DecidableEq, Repr

structure Respondent where
  /-- (j)(1): age now, in completed years. -/
  ageNow : Nat
  /-- (j)(2): age, in completed years, "at the time the person is alleged to
  have committed" the offense. -/
  ageAtOffense : Nat
  offense : OffenseClass
  /-- "the 18th birthday of the person", the day (j)(4) measures from. -/
  birthday18 : Day
  /-- (j)(3): an adjudication was made, or an adjudication hearing conducted. The
  text says "no adjudication ... has been made or no adjudication hearing ... has
  been conducted"; it is read, as *L.H.* reads it, so that either one bars. -/
  adjudicationMadeOrHeld : Bool := false
  /-- The court's finding of the first day on which the case could have moved
  toward adjudication; `none` if it found no such day. Whether that was
  "practicable" is the finding; (j)(4) asks only whether the day came "before
  the 18th birthday". -/
  practicableToAdjudicateFrom : Option Day := none
  /-- The day the State first took some other step in juvenile court, such as
  seeking transfer under § 54.02(a); `none` if it took none. -/
  otherStep : Option Day := none
  /-- (j)(4)(A): the reason it was not practicable was "beyond the control of
  the state". -/
  reasonBeyondStateControl : Bool := false
  /-- (j)(4)(B): the State used due diligence. -/
  dueDiligence : Bool := false
  /-- (j)(4)(B)(i): "the state did not have probable cause to proceed in
  juvenile court". -/
  lackedProbableCause : Bool := false
  /-- (j)(4)(B)(i): the day "new evidence has been found"; `none` if none was. -/
  newEvidenceFound : Option Day := none
  /-- (j)(4)(B)(ii): the person could not be found. -/
  couldNotBeFound : Bool := false
  /-- (j)(4)(B)(iii): a previous transfer order was reversed or set aside. -/
  previousTransferReversed : Bool := false
  /-- (j)(5): probable cause to believe the person committed the offense. -/
  probableCause : Bool := false
  deriving DecidableEq, Repr

/-- (j)(2)(A)-(C). -/
def ageAtOffenseEligible (p : Respondent) : Bool :=
  let a := p.ageAtOffense
  match p.offense with
  | .capitalFelony | .murder => 10 ≤ a && a < 17
  | .aggravatedControlledSubstance | .firstDegree => 14 ≤ a && a < 17
  | .secondDegree | .thirdDegree | .stateJail => 15 ≤ a && a < 17

/-- "before the 18th birthday of the person": the day came, and came before it. -/
def before18 (p : Respondent) (d : Option Day) : Bool := d.any (· < p.birthday18)

/-- Whether it was practicable to proceed before 18. -/
def practicable (p : Respondent) (to : ProceedTo) : Bool :=
  before18 p p.practicableToAdjudicateFrom || (to == .anyStep && before18 p p.otherStep)

/-- (j)(4)(A). -/
def groundBeyondControl (p : Respondent) (to : ProceedTo) : Bool :=
  !practicable p to && p.reasonBeyondStateControl

/-- (j)(4)(B)(i): "the state did not have probable cause to proceed in juvenile
court and new evidence has been found since the 18th birthday of the person".
**A choice:** "since the 18th birthday" is read as on or after it, the days that
are not "before the 18th birthday" (`CaseLaw.sinceThe18thBirthday`). -/
def newEvidenceSince18 (p : Respondent) : Bool :=
  p.lackedProbableCause && p.newEvidenceFound.any (p.birthday18 ≤ ·)

/-- (j)(4)(B). -/
def groundDiligence (p : Respondent) (to : ProceedTo) : Bool :=
  p.dueDiligence && !practicable p to &&
    (newEvidenceSince18 p || p.couldNotBeFound || p.previousTransferReversed)

/-- § 54.02(j): the court may transfer. -/
def mayTransfer (p : Respondent) (to : ProceedTo) : Bool :=
  18 ≤ p.ageNow && ageAtOffenseEligible p && !p.adjudicationMadeOrHeld &&
    (groundBeyondControl p to || groundDiligence p to) && p.probableCause

/-! ## § 51.0412 -/

inductive Proceeding where
  | adjudication
  | disposition
  | modifyDisposition
  | waiverUnder54_02a
  | determinateSentenceProbationTransfer
  | waiverUnder54_02j
  deriving DecidableEq, Repr

structure Pending where
  proceeding : Proceeding
  /-- The day the respondent "becomes 18 or 19 years of age, as applicable".
  Which of the two applies this section does not say; the birthday that does is
  given. -/
  birthday : Day
  /-- (1): the day "the petition or motion was filed". -/
  filed : Day
  /-- (2): the day the proceeding was complete; `none` while it is not. -/
  completed : Option Day := none
  /-- (3): the court found the prosecutor used due diligence. -/
  diligenceFound : Bool := false
  deriving DecidableEq, Repr

/-- (1): "filed while the respondent was younger than 18 or 19 years of age,
as applicable". -/
def filedBeforeAge (x : Pending) : Bool := x.filed < x.birthday

/-- The proceeding was complete "before the respondent becomes 18 or 19 years
of age, as applicable"; (2) asks that it was not. -/
def completeBeforeAge (x : Pending) : Bool := x.completed.any (· < x.birthday)

/-- § 51.0412: jurisdiction is retained. A § 54.02(j) proceeding is not on the
list; it needs no retention. -/
def retained (x : Pending) : Bool :=
  x.proceeding != .waiverUnder54_02j && filedBeforeAge x && !completeBeforeAge x && x.diligenceFound

/-! ## Citations -/

def cites : List (Code × String) := [(.FA, "54.02"), (.FA, "51.0412")]

#guard citesExist cites

/-! ## Statements -/

/-- Read as moving toward adjudication, "practicable" does not turn on whether
the State tried a transfer first. -/
theorem other_steps_irrelevant (p : Respondent) (d : Option Day) :
    mayTransfer { p with otherStep := d } .adjudication = mayTransfer p .adjudication :=
  rfl

/-- **The court of appeals' reading would empty (j)(4)(B)(iii)** for a transfer
ordered before 18 and later reversed: the earlier transfer attempt is itself a
step, so it was "practicable to proceed" and no ground remains. -/
theorem any_step_reading_defeats_reversed_transfer (p : Respondent) (d : Day)
    (h : p.otherStep = some d) (hd : d < p.birthday18) : mayTransfer p .anyStep = false := by
  simp [mayTransfer, groundBeyondControl, groundDiligence, practicable, before18, h, hd]

/-- Once there has been an adjudication hearing there is no (j) transfer. -/
theorem no_transfer_after_adjudication (p : Respondent) (to : ProceedTo)
    (h : p.adjudicationMadeOrHeld = true) : mayTransfer p to = false := by
  simp [mayTransfer, h]

/-- Without a diligence finding nothing is retained under § 51.0412. -/
theorem retention_needs_diligence (x : Pending) (h : x.diligenceFound = false) :
    retained x = false := by
  simp [retained, h]

/-- A respondent who turned 18 on 15 June 2022, charged with a murder alleged
at 16, where the State has probable cause and nothing else is found. -/
private def r : Respondent :=
  { ageNow := 19, ageAtOffense := 16, offense := .murder, birthday18 := date 2022 6 15
    probableCause := true }

/-- **"Before the 18th birthday" is a date.** On the any-step reading a step
the day before the birthday defeats the transfer; the same step on the birthday
does not. -/
example :
    mayTransfer { r with reasonBeyondStateControl := true, otherStep := some (date 2022 6 14) }
      .anyStep = false ∧
    mayTransfer { r with reasonBeyondStateControl := true, otherStep := some (date 2022 6 15) }
      .anyStep = true := by decide

/-- On either reading, a case that could have moved toward adjudication the day
before the birthday cannot be transferred under (j); one that first could on
the birthday can. -/
example :
    mayTransfer { r with reasonBeyondStateControl := true
                         practicableToAdjudicateFrom := some (date 2022 6 14) } .adjudication = false ∧
    mayTransfer { r with reasonBeyondStateControl := true
                         practicableToAdjudicateFrom := some (date 2022 6 15) } .adjudication = true := by
  decide

/-- (j)(4)(B)(i): evidence found the day before the birthday is not "since"
it, and new evidence does nothing if the State had probable cause all along. -/
example :
    let b := { r with dueDiligence := true, lackedProbableCause := true }
    mayTransfer { b with newEvidenceFound := some (date 2022 6 14) } .adjudication = false ∧
    mayTransfer { b with newEvidenceFound := some (date 2022 6 15) } .adjudication = true ∧
    mayTransfer { b with newEvidenceFound := some (date 2022 6 15), lackedProbableCause := false }
      .adjudication = false := by decide

/-- § 51.0412(1)–(2): a petition filed the day before the birthday is filed in
time and one filed on the birthday is not; a proceeding finished the day before
the birthday leaves nothing to retain, and one finished on it was "not complete
before" it. -/
example :
    let x : Pending := { proceeding := .adjudication, birthday := date 2022 6 15
                         filed := date 2022 6 14, diligenceFound := true }
    retained x = true ∧
    retained { x with filed := date 2022 6 15 } = false ∧
    retained { x with filed := date 2022 1 10, completed := some (date 2022 6 14) } = false ∧
    retained { x with filed := date 2022 1 10, completed := some (date 2022 6 15) } = true := by
  decide

/-! ## Questions the text leaves open -/

namespace CaseLaw

def sinceThe18thBirthday : OpenQuestion where
  sections := [(.FA, "54.02")]
  question := "In § 54.02(j)(4)(B)(i), 'new evidence has been found since the 18th birthday of \
    the person': does evidence found on the birthday itself count?"
  assumed := "Yes (`newEvidenceSince18`): 'since the 18th birthday' is every day that is not \
    'before the 18th birthday', so the birthday and each day after it."

theorem sinceThe18thBirthday_settled : Settled sinceThe18thBirthday := sorry

end CaseLaw

end TxLaw.Rules.FA.JuvenileTransfer
