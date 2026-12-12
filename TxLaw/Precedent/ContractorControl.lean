import TxLaw.Authority
import TxLaw.Precedent.Waiver

/-!
# The duty of one who hires an independent contractor: contractual control

No duty to see that the contractor works safely unless the hirer has
contractual or actual control over the manner and details of the work
(Restatement (Second) of Torts § 414). Only contractual control is modelled.
The right must reach the means, methods or details, so that the contractor is
not entirely free to do the work its own way (*Koch*, *Dow*), and must relate
to the activity that caused the injury (*Olivo*). Rights to start and stop
work, say where and when, or say what in general terms are not enough (*Koch*,
*Fifth Club*, *AEP*); required safety rules give only a narrow duty about the
rules themselves (*Koch*, *JLB*). A contract is read whole (*MCI*, in
`TxLaw.Precedent.Waiver`).

Which kind of right a clause gives is the court's construction, a question of
law, and is an input. *JLB Builders* is not on disk: its node quotes the 4
December 2026 opinion (*Baird/Williams v. Martinez*, No. 25-1097).
-/

namespace TxLaw.Precedent.ContractorControl

open TxLaw.Authority
open TxLaw.Precedent

def olivo : Node :=
  { key := "952_SW2d_523", kind := .precedent
    cite := "Clayton W. Williams, Jr., Inc. v. Olivo, 952 S.W.2d 523, 528 (Tex. 1997)"
    supplies := "The retained control must relate to the condition or activity that caused the injury."
    source := "data/raw/scotx/precedents/952_SW2d_523.txt"
    words := "its supervisory control must relate to the condition or activity that caused the injury."
    alsoRelies := ["Redinger v. Living, Inc., 689 S.W.2d 415, 418 (Tex. 1985)",
      "Restatement (Second) of Torts § 414 (1965)"] }

def koch : Node :=
  { key := "11_SW3d_153", kind := .precedent
    cite := "Koch Ref. Co. v. Chapa, 11 S.W.3d 153, 155-56 (Tex. 1999)"
    supplies := "Liability needs a retained right such that the contractor is not entirely free to do the work its own way; general directions are not enough."
    source := "data/raw/scotx/precedents/11_SW3d_153.txt"
    words := "There must be such a retention of a right of supervision that the contractor is not entirely free to do the work in his own way."
    restsOn := ["952_SW2d_523"]
    alsoRelies := ["Restatement (Second) of Torts § 414 cmt. c"] }

def dow : Node :=
  { key := "89_SW3d_602", kind := .precedent
    cite := "Dow Chem. Co. v. Bright, 89 S.W.3d 602, 606-07 (Tex. 2002)"
    supplies := "Contractual control must cover the means, methods or details of the work; requiring compliance with safety rules does not confer it."
    source := "data/raw/scotx/precedents/89_SW3d_602.txt"
    words := "it must have the right to control the means, methods, or details of the independent contractor’s work."
    restsOn := ["11_SW3d_153", "952_SW2d_523"]
    alsoRelies := ["Elliott-Williams Co. v. Diaz, 9 S.W.3d 801, 804 (Tex. 1999)"] }

def fifthClub : Node :=
  { key := "196_SW3d_788", kind := .precedent
    cite := "Fifth Club, Inc. v. Ramirez, 196 S.W.3d 788, 791-92 (Tex. 2006)"
    supplies := "Directing when and where work is done, and asking for reports, is not control over its details or methods."
    source := "data/raw/scotx/precedents/196_SW3d_788.txt"
    words := "Employers can direct when and where an independent contractor does the work and can request information and reports about the work"
    restsOn := ["11_SW3d_153"] }

def aep : Node :=
  { key := "612_SW3d_289", kind := .precedent
    cite := "AEP Tex. Cent. Co. v. Arredondo, 612 S.W.3d 289, 295-96 (Tex. 2020)"
    supplies := "A general right to order work started and stopped or to give unspecified instructions is not contractual control."
    source := "data/raw/scotx/precedents/612_SW3d_289.txt"
    words := "no duty of care arose with respect to an independent contractor’s work by virtue of the employer’s general right to order work started and stopped"
    restsOn := ["11_SW3d_153", "196_SW3d_788", "89_SW3d_602", "952_SW2d_523", "995_SW2d_647"]
    alsoRelies := ["Shell Oil Co. v. Khan, 138 S.W.3d 288, 295 (Tex. 2004)"] }

def jlb : Node :=
  { key := "622_SW3d_860", kind := .precedent
    cite := "JLB Builders, LLC v. Hernandez, 622 S.W.3d 860, 867, 869 (Tex. 2021)"
    supplies := "A general contractor that promulgates mandatory safety rules owes only a narrow duty that they not unreasonably increase the risk of injury."
    source := "data/raw/scotx/2026-12-04/txt/251097.txt"
    words := "A general contractor that promulgates mandatory safety requirements and procedures owes only a narrow duty"
    restsOn := ["11_SW3d_153"] }

/-- What a contract clause gives the hirer a right to do. -/
inductive Right where
  /-- Order the work stopped or resumed. -/
  | startStop
  /-- Say when and where it is done. -/
  | whenAndWhere
  /-- Set a completion date. -/
  | deadline
  /-- Say what is to be done, in general terms or by specifications. -/
  | whatToDo
  /-- Inspect, and receive reports. -/
  | inspectAndReport
  /-- Require compliance with safety rules. -/
  | safetyRules
  /-- Stop unsafe work until the contractor corrects it. -/
  | stopUnsafeWork
  /-- Prescribe the means, methods or details of performance. -/
  | meansMethodsDetails
  deriving DecidableEq, Repr

structure Clause where
  right : Right
  /-- The right reaches the condition or activity that caused the injury. -/
  reachesInjuryActivity : Bool
  deriving DecidableEq, Repr

/-- The clauses of one contract that give the hirer any right over the work. -/
structure Contract where
  clauses : List Clause
  deriving DecidableEq, Repr

/-- *Koch*, *Dow*, *Olivo*: some clause reaches how the work is done, in the
activity that injured. -/
def contractualControl (k : Contract) : Bool :=
  k.clauses.any fun c => c.right == .meansMethodsDetails && c.reachesInjuryActivity

/-- *Koch*, *JLB*: rules the hirer requires carry a narrow duty that they not
increase the risk. -/
def narrowSafetyRuleDuty (k : Contract) : Bool := k.clauses.any fun c => c.right == .safetyRules

/-- In this model rights of other kinds, however many, are not control: some
clause, as construed with the whole contract, must itself reach the means,
methods or details. -/
theorem no_accumulation (k : Contract) (h : ∀ c ∈ k.clauses, c.right ≠ .meansMethodsDetails) :
    contractualControl k = false := by
  unfold contractualControl
  rw [List.any_eq_false]
  intro c hc
  simp [h c hc]

/-- Control over an unrelated activity imposes no duty (*Olivo*). -/
theorem unrelated_control_no_duty (k : Contract)
    (h : ∀ c ∈ k.clauses, c.reachesInjuryActivity = false) : contractualControl k = false := by
  unfold contractualControl
  rw [List.any_eq_false]
  intro c hc
  simp [h c hc]

end TxLaw.Precedent.ContractorControl
