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
of the evidence; how much evidence that takes is not modelled.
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
  /-- (j)(1): age now, in years. -/
  ageNow : Nat
  /-- (j)(2): age when the offense is alleged to have been committed. -/
  ageAtOffense : Nat
  offense : OffenseClass
  /-- (j)(3): an adjudication was made, or an adjudication hearing conducted. The
  text says "no adjudication ... has been made or no adjudication hearing ... has
  been conducted"; it is read, as *L.H.* reads it, so that either one bars. -/
  adjudicationMadeOrHeld : Bool := false
  /-- The court's finding that the case could have moved to adjudication before
  the 18th birthday. -/
  couldHaveAdjudicatedBefore18 : Bool := false
  /-- The State took some other step before the 18th birthday, such as seeking
  transfer under § 54.02(a). -/
  otherStepBefore18 : Bool := false
  /-- (j)(4)(A): the reason it was not practicable was beyond the State's control. -/
  reasonBeyondStateControl : Bool := false
  /-- (j)(4)(B): the State used due diligence. -/
  dueDiligence : Bool := false
  /-- (j)(4)(B)(i): no probable cause then, new evidence found since the 18th
  birthday. -/
  newEvidenceAfter18 : Bool := false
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

/-- Whether it was practicable to proceed before 18. -/
def practicable (p : Respondent) (to : ProceedTo) : Bool :=
  p.couldHaveAdjudicatedBefore18 || (to == .anyStep && p.otherStepBefore18)

/-- (j)(4)(A). -/
def groundBeyondControl (p : Respondent) (to : ProceedTo) : Bool :=
  !practicable p to && p.reasonBeyondStateControl

/-- (j)(4)(B). -/
def groundDiligence (p : Respondent) (to : ProceedTo) : Bool :=
  p.dueDiligence && !practicable p to &&
    (p.newEvidenceAfter18 || p.couldNotBeFound || p.previousTransferReversed)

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
  /-- (1): filed while the respondent was younger than 18 (19). -/
  filedBeforeAge : Bool
  /-- (2): the proceeding was complete before that birthday. -/
  completeBeforeAge : Bool := false
  /-- (3): the court found the prosecutor used due diligence. -/
  diligenceFound : Bool := false
  deriving DecidableEq, Repr

/-- § 51.0412: jurisdiction is retained. A § 54.02(j) proceeding is not on the
list; it needs no retention. -/
def retained (x : Pending) : Bool :=
  x.proceeding != .waiverUnder54_02j && x.filedBeforeAge && !x.completeBeforeAge && x.diligenceFound

/-! ## Citations -/

def cites : List (Code × String) := [(.FA, "54.02"), (.FA, "51.0412")]

#guard citesExist cites

/-! ## Statements -/

/-- Read as moving toward adjudication, "practicable" does not turn on whether
the State tried a transfer first. -/
theorem other_steps_irrelevant (p : Respondent) (b : Bool) :
    mayTransfer { p with otherStepBefore18 := b } .adjudication = mayTransfer p .adjudication :=
  rfl

/-- **The court of appeals' reading would empty (j)(4)(B)(iii)** for a transfer
ordered before 18 and later reversed: the earlier transfer attempt is itself a
step, so it was "practicable to proceed" and no ground remains. -/
theorem any_step_reading_defeats_reversed_transfer (p : Respondent)
    (h : p.otherStepBefore18 = true) : mayTransfer p .anyStep = false := by
  simp [mayTransfer, groundBeyondControl, groundDiligence, practicable, h]

/-- Once there has been an adjudication hearing there is no (j) transfer. -/
theorem no_transfer_after_adjudication (p : Respondent) (to : ProceedTo)
    (h : p.adjudicationMadeOrHeld = true) : mayTransfer p to = false := by
  simp [mayTransfer, h]

/-- Without a diligence finding nothing is retained under § 51.0412. -/
theorem retention_needs_diligence (x : Pending) (h : x.diligenceFound = false) :
    retained x = false := by
  simp [retained, h]

end TxLaw.Rules.FA.JuvenileTransfer
