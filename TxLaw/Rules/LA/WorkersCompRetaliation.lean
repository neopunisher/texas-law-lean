import TxLaw.Rules.Core

/-!
# Labor Code §§ 451.001–451.003: retaliation for a workers' compensation claim

From the official text, current through 2025 (not amended since its 1993
codification).

**What turns on the words.** Good faith is asked of filing a claim (1) and of
instituting a proceeding (3), not of hiring a lawyer (2) or of testifying (4).
Telling the employer of an injury is not listed, but *Duhon v. Bone & Joint
Physical Therapy Clinics* (Tex. App.—Beaumont, No. 09-96-152-CV, June 26, 1997)
held that it invokes the section; this file follows that
(`CaseLaw.reportingInjury`).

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
  /-- Told the employer of an on-the-job injury. Not one of the four as listed. -/
  | reportedInjury (goodFaith : Bool)
  deriving DecidableEq, Repr

/-- § 451.001(1)–(4): is the act one the section protects? **A choice:** a report
of an injury in good faith counts as causing a proceeding to be instituted; see
`CaseLaw.reportingInjury`. -/
def protected_ : Act → Bool
  | .filedClaim g | .institutedProceeding g | .reportedInjury g => g
  | .hiredLawyer | .testified => true

/-- "discharge or in any other manner discriminate against". -/
inductive Action where
  | discharge | otherDiscrimination | none
  deriving DecidableEq, Repr

structure Facts where
  /-- Each thing the employee did, with whether the action was taken "because the
  employee has" done it. The burden of proof "is on the employee". § 451.002(c) -/
  acts : List (Act × Bool)
  action : Action
  /-- "for cause shown". § 451.003 -/
  causeShown : Bool := false
  deriving DecidableEq, Repr

/-- § 451.001: an action taken because of a protected act. -/
def violation (f : Facts) : Bool :=
  f.acts.any (fun p => protected_ p.1 && p.2) && f.action != .none

/-- The remedies §§ 451.002–451.003 give. -/
inductive Remedy where
  /-- "reasonable damages incurred by the employee as a result". § 451.002(a) -/
  | reasonableDamages
  /-- "reinstatement in the former position", for a discharge. § 451.002(b) -/
  | reinstatement
  /-- "A district court may restrain, for cause shown, a violation". § 451.003
  Listed when cause is shown; the court "may" grant it. -/
  | injunction
  deriving DecidableEq, Repr

def remedies (f : Facts) : List Remedy :=
  if violation f then
    .reasonableDamages :: ((if f.action == .discharge then [.reinstatement] else []) ++
      (if f.causeShown then [.injunction] else []))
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
  · cases ha : f.action <;> cases hc : f.causeShown <;> simp [ha, hc] at h ⊢
  · simp at h

/-- A lawyer hired or testimony given protects with no inquiry into good faith;
a claim filed in bad faith does not protect. -/
theorem good_faith_only_in_1_and_3 :
    protected_ .hiredLawyer = true ∧ protected_ .testified = true ∧
    protected_ (.filedClaim false) = false ∧
    protected_ (.institutedProceeding false) = false := by decide

/-- Without a protected act that moved the employer there is no violation. -/
theorem no_protected_act_no_violation (f : Facts)
    (h : f.acts.any (fun p => protected_ p.1 && p.2) = false) : violation f = false := by
  simp [violation, h]

example : remedies { acts := [(.filedClaim true, true)], action := .discharge }
    = [.reasonableDamages, .reinstatement] := by decide
example : remedies {
    acts := [(.hiredLawyer, true)], action := .otherDiscrimination,
    causeShown := true } = [.reasonableDamages, .injunction] := by decide
example : violation { acts := [(.filedClaim true, false)], action := .discharge } = false := by
  decide
example : violation { acts := [(.reportedInjury true, true)], action := .discharge } = true := by
  decide
/-- Once testified, but discharged for something else protected by no subdivision. -/
example : violation {
    acts := [(.testified, false), (.filedClaim false, true)],
    action := .discharge } = false := by decide

namespace CaseLaw

/-- `protected_ .reportedInjury`. -/
def reportingInjury : OpenQuestion where
  sections := [(.LA, "451.001")]
  question := "§ 451.001 protects an employee who filed a claim, hired a lawyer, instituted or \
    caused to be instituted a proceeding, or testified. Is an employee discharged after only \
    telling the employer of an on-the-job injury protected?"
  assumed := "Yes, when the report is in good faith (`protected_`), following Duhon v. Bone & \
    Joint Physical Therapy Clinics (Tex. App.-Beaumont, No. 09-96-152-CV, 1997), read on \
    FindLaw. Its reporter citation, publication and later history were not checked, and no \
    Supreme Court of Texas answer was found, so this stays open."

theorem reportingInjury_settled : Settled reportingInjury := sorry

end CaseLaw

end TxLaw.Rules.LA.WorkersCompRetaliation
