import TxLaw.Rules.Core

/-!
# Penal Code § 8.04: intoxication

From the official text, current through 2025 (last amended by Acts 1993, 73rd
Leg., ch. 900).

**Modelled.** (a), (b), (c) and the definition in (d).

**Not modelled.** Involuntary intoxication, which the section does not speak to
(`Defense.notAddressed`, `CaseLaw.involuntaryIntoxication`); insanity under
§ 8.01 from any other cause; what the evidence "tends to show" (a finding). A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.VoluntaryIntoxication

structure Facts where
  /-- "disturbance of mental or physical capacity resulting from the introduction
  of any substance into the body". (d) -/
  intoxicated : Bool := true
  voluntary : Bool := true
  /-- The intoxication caused "temporary insanity". (b) -/
  temporaryInsanity : Bool := false
  /-- "temporary insanity is relied upon as a defense". (c) -/
  reliedUponAsDefense : Bool := false
  /-- "the evidence tends to show that such insanity was caused by
  intoxication". (c) -/
  evidenceShowsCause : Bool := false
  deriving DecidableEq, Repr

/-- What (a) says about a defense. -/
inductive Defense where
  /-- "does not constitute a defense to the commission of crime". -/
  | noDefense
  /-- The section says nothing. -/
  | notAddressed
  deriving DecidableEq, Repr

/-- (a). -/
def defense (f : Facts) : Defense :=
  if f.intoxicated && f.voluntary then .noDefense else .notAddressed

/-- (b): evidence of temporary insanity caused by intoxication "may be
introduced by the actor in mitigation of the penalty". **A choice:** (b) does
not say "voluntary", so it is not asked; see `CaseLaw.involuntaryMitigation`. -/
def admissibleInMitigation (f : Facts) : Bool := f.intoxicated && f.temporaryInsanity

/-- (c): the court "shall charge the jury in accordance with the provisions of
this section". -/
def chargeRequired (f : Facts) : Bool := f.reliedUponAsDefense && f.evidenceShowsCause

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) := [(.PE, "8.04"), (.PE, "8.01")]

#guard citesExist cites

/-- **Voluntary intoxication is no defense even when it causes temporary
insanity**; that goes to the penalty. -/
theorem insanity_from_drink_only_mitigates :
    let f : Facts := { temporaryInsanity := true, reliedUponAsDefense := true,
                       evidenceShowsCause := true }
    defense f = .noDefense ∧ admissibleInMitigation f = true ∧ chargeRequired f = true := by
  decide

example : defense {} = .noDefense := by decide
example : defense { voluntary := false } = .notAddressed := by decide
example : admissibleInMitigation {} = false := by decide

namespace CaseLaw

/-- `defense` for involuntary intoxication. -/
def involuntaryIntoxication : OpenQuestion where
  sections := [(.PE, "8.04"), (.PE, "8.01")]
  question := "§ 8.04(a) says voluntary intoxication is no defense. Is involuntary intoxication \
    one, and under what test?"
  assumed := "Nothing: the block reports that § 8.04 does not address it (`Defense.notAddressed`). \
    The case law has not been searched for this block."

theorem involuntaryIntoxication_settled : Settled involuntaryIntoxication := sorry

/-- `admissibleInMitigation`. -/
def involuntaryMitigation : OpenQuestion where
  sections := [(.PE, "8.04")]
  question := "§ 8.04(a) speaks of voluntary intoxication and (b) of 'intoxication'. Does (b) \
    reach temporary insanity from involuntary intoxication too?"
  assumed := "Yes: (b) does not say 'voluntary' (`admissibleInMitigation`)."

theorem involuntaryMitigation_settled : Settled involuntaryMitigation := sorry

end CaseLaw

end TxLaw.Rules.PE.VoluntaryIntoxication
