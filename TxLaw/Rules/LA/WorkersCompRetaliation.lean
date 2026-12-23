import TxLaw.Rules.Core

/-!
# Labor Code §§ 451.001–451.003: retaliation for a workers' compensation claim

From the official text, current through 2025 (not amended since its 1993
codification).

**What turns on the words.** Good faith is asked of filing a claim (1) and of
instituting a proceeding (3), not of hiring a lawyer (2) or of testifying (4).

**Modelled.** The four protected acts, discharge and other discrimination, and
the remedies.

**Not modelled.** What "because" requires, the employer's intent and any
neutral reason for the action (the finding `because`); damages' measure;
governmental immunity. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.LA.WorkersCompRetaliation

/-- What the employee did. § 451.001(1)–(4). -/
inductive Act where
  /-- "filed a workers' compensation claim". (1) -/
  | filedClaim (goodFaith : Bool)
  /-- "hired a lawyer to represent the employee in a claim". (2) -/
  | hiredLawyer
  /-- "instituted or caused to be instituted ... a proceeding under Subtitle A". (3) -/
  | institutedProceeding (goodFaith : Bool)
  /-- "testified or is about to testify in a proceeding under Subtitle A". (4) -/
  | testified
  /-- Only told the employer of an injury. Not one of the four as listed. -/
  | reportedInjury
  deriving DecidableEq, Repr

/-- § 451.001(1)–(4): is the act one the section protects? **A choice:** a bare
report of an injury is none of the four; see `CaseLaw.reportingInjury`. -/
def protected_ : Act → Bool
  | .filedClaim g | .institutedProceeding g => g
  | .hiredLawyer | .testified => true
  | .reportedInjury => false

/-- "discharge or in any other manner discriminate against". -/
inductive Action where
  | discharge | otherDiscrimination | none
  deriving DecidableEq, Repr

structure Facts where
  acts : List Act
  action : Action
  /-- The action was taken "because the employee has" done a protected act. The
  burden of proof "is on the employee". § 451.002(c) -/
  because : Bool
  deriving DecidableEq, Repr

/-- § 451.001: a violation. -/
def violation (f : Facts) : Bool :=
  f.acts.any protected_ && f.action != .none && f.because

/-- The remedies §§ 451.002–451.003 give. -/
inductive Remedy where
  /-- "reasonable damages incurred by the employee as a result". § 451.002(a) -/
  | reasonableDamages
  /-- "reinstatement in the former position", for a discharge. § 451.002(b) -/
  | reinstatement
  /-- "A district court may restrain, for cause shown, a violation". § 451.003 -/
  | injunction
  deriving DecidableEq, Repr

def remedies (f : Facts) : List Remedy :=
  if violation f then
    .reasonableDamages :: (if f.action == .discharge then [.reinstatement] else []) ++ [.injunction]
  else []

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.LA, "451.001"), (.LA, "451.002"), (.LA, "451.003")]

#guard citesExist cites

/-- **Reinstatement is for a discharge only.** -/
theorem reinstatement_only_on_discharge (f : Facts) (h : Remedy.reinstatement ∈ remedies f) :
    f.action = .discharge := by
  unfold remedies at h
  split at h
  · cases ha : f.action <;> simp [ha] at h ⊢
  · simp at h

/-- A lawyer hired or testimony given protects with no inquiry into good faith;
a claim filed in bad faith does not protect. -/
theorem good_faith_only_in_1_and_3 :
    protected_ .hiredLawyer = true ∧ protected_ .testified = true ∧
    protected_ (.filedClaim false) = false ∧
    protected_ (.institutedProceeding false) = false := by decide

/-- Without a protected act there is no violation, whatever the reason. -/
theorem no_protected_act_no_violation (f : Facts) (h : f.acts.any protected_ = false) :
    violation f = false := by
  simp [violation, h]

example : remedies { acts := [.filedClaim true], action := .discharge, because := true }
    = [.reasonableDamages, .reinstatement, .injunction] := by decide
example : remedies { acts := [.hiredLawyer], action := .otherDiscrimination, because := true }
    = [.reasonableDamages, .injunction] := by decide
example : violation { acts := [.filedClaim true], action := .discharge, because := false }
    = false := by decide
example : violation { acts := [.reportedInjury], action := .discharge, because := true }
    = false := by decide

namespace CaseLaw

/-- `protected_ .reportedInjury`. -/
def reportingInjury : OpenQuestion where
  sections := [(.LA, "451.001")]
  question := "§ 451.001 protects an employee who filed a claim, hired a lawyer, instituted a \
    proceeding or testified. Is an employee discharged after only telling the employer of an \
    on-the-job injury protected, for example as having 'caused to be instituted' a proceeding?"
  assumed := "No: a bare report is none of the four (`protected_`). Courts may well read it \
    otherwise; the case law has not been searched for this block."

theorem reportingInjury_settled : Settled reportingInjury := sorry

end CaseLaw

end TxLaw.Rules.LA.WorkersCompRetaliation
