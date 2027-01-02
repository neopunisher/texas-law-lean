import TxLaw.Rules.Core

/-!
# Penal Code § 8.04: intoxication

From the official text, current through 2025 (last amended by Acts 1993, 73rd
Leg., ch. 900).

**Modelled.** (a), (b), (c), the definition in (d), and, from case law, that
involuntary intoxication is a defense only by meeting the insanity test of
§ 8.01(a) (*Mendenhall v. State*, 77 S.W.3d 815 (Tex. Crim. App. 2002);
`CaseLaw.involuntaryIntoxication_ruling`), which `PE.InsanityDefense` computes.

**Not modelled.** When intoxication is involuntary (taken with "no independent
judgment or volition", a finding); *Mendenhall*'s rule that one unconscious or
semi-conscious has no insanity defense; insanity under § 8.01 from any other
cause; what the evidence "tends to show" (a finding). A reading aid, not legal
advice.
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
  /-- Involuntary intoxication: a defense only if it meets the insanity test of
  § 8.01(a) (*Mendenhall*). -/
  | underInsanityTest
  /-- No intoxication: the section says nothing. -/
  | notAddressed
  deriving DecidableEq, Repr

/-- (a), and *Mendenhall* for the involuntary kind. -/
def defense (f : Facts) : Defense :=
  if !f.intoxicated then .notAddressed
  else if f.voluntary then .noDefense else .underInsanityTest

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
example : defense { voluntary := false } = .underInsanityTest := by decide
example : defense { intoxicated := false } = .notAddressed := by decide
example : admissibleInMitigation {} = false := by decide

namespace CaseLaw

/-- `defense` for involuntary intoxication. -/
def involuntaryIntoxication : OpenQuestion where
  sections := [(.PE, "8.04"), (.PE, "8.01")]
  question := "§ 8.04(a) says voluntary intoxication is no defense. Is involuntary intoxication \
    one, and under what test?"
  assumed := "Only through the insanity test of § 8.01(a) (`Defense.underInsanityTest`), following \
    Mendenhall v. State; first written as no answer, § 8.04 not addressing it."

def involuntaryIntoxication_ruling : Ruling involuntaryIntoxication where
  citation := "Mendenhall v. State, 77 S.W.3d 815, 817-18 (Tex. Crim. App. 2002)"
  opinion := 2099891
  court := .highest
  words := "It is now an affirmative defense to prosecution that, at the time of the alleged offense, \
    the defendant, as a result of a severe mental defect caused by involuntary intoxication, did \
    not know that his conduct was wrong. It is no longer an affirmative defense to prosecution \
    that, at the time of the alleged offense, the defendant, as a result of a mental defect \
    caused by involuntary intoxication, was incapable of conforming his conduct to the \
    requirements of the law he allegedly violated."
  holding := "Yes, as a form of insanity under § 8.01(a): as a result of a severe mental defect caused by \
    involuntary intoxication, the actor did not know that his conduct was wrong. Intoxication is \
    involuntary if the actor exercised no independent judgment or volition in taking the \
    intoxicant. The defense is not available to one who was unconscious or semi-conscious, whose \
    answer lies in the absence of a culpable mental state or of a voluntary act."
  changed := true
  currency := "§ 8.01(a) was last amended in substance in 1983 and recodified in 1994, and § 8.04 in 1994, \
    all before the opinion. The Court of Criminal Appeals applies the same test in Farmer v. \
    State (2013)."

/-- `admissibleInMitigation`. -/
def involuntaryMitigation : OpenQuestion where
  sections := [(.PE, "8.04")]
  question := "§ 8.04(a) speaks of voluntary intoxication and (b) of 'intoxication'. Does (b) \
    reach temporary insanity from involuntary intoxication too?"
  assumed := "Yes: (b) does not say 'voluntary' (`admissibleInMitigation`)."

def involuntaryMitigation_statute : StatuteAnswer involuntaryMitigation where
  citation := "Tex. Penal Code § 8.04(b), (d)"
  code := .PE
  sect := "8.04"
  words := "Evidence of temporary insanity caused by intoxication may be introduced by the actor in \
    mitigation of the penalty ... means disturbance of mental or physical capacity resulting \
    from the introduction of any substance into the body."
  holding := "(b) says 'intoxication' without 'voluntary', unlike (a). (d) defines the word for this \
    section as disturbance of capacity resulting from the introduction of any substance into \
    the body, without regard to whether it was voluntary, so (b) covers involuntary \
    intoxication."
  changed := false

end CaseLaw

end TxLaw.Rules.PE.VoluntaryIntoxication
