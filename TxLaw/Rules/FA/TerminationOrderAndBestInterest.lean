import TxLaw.Rules.Core

/-!
# Family Code: ending parental rights

§§ 107.013, 161.206, 263.307 and 263.405, from the official text, current
through 2025.

**Modelled.** Who must be given an attorney ad litem (§ 107.013(a), (b), (e)),
what an order terminating must rest on and say (§ 161.206(a), (a-1), (b), (d)),
the best-interest factors (§ 263.307) and the appeal notice (§ 263.405).

**Not modelled.** The grounds themselves (§ 161.001), § 161.2061 agreements,
and how the factors are weighed, which the text does not say: they are listed,
not scored. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.TerminationOrder

/-! ## § 107.013: attorney ad litem for a parent -/

structure Parent where
  indigent : Bool := false
  opposes : Bool := false
  /-- (a)(2). -/
  citedByPublication : Bool := false
  allegedFather : Bool := false
  registeredPaternity : Bool := false
  /-- (a)(3): "identity or location is unknown". -/
  identityOrLocationUnknown : Bool := false
  /-- (a)(4): personal service tried at every known address and failed. -/
  personalServiceFailed : Bool := false
  deriving DecidableEq, Repr

/-- § 107.013(a). `governmentSuit` is a Subtitle E suit by a governmental
entity asking for termination or a conservator. -/
def mustAppoint (governmentSuit : Bool) (p : Parent) : Bool :=
  governmentSuit &&
    ((p.indigent && p.opposes) || p.citedByPublication ||
      (p.allegedFather && !p.registeredPaternity && p.identityOrLocationUnknown) ||
      (p.allegedFather && p.registeredPaternity && p.personalServiceFailed))

/-- (b): one attorney for both parents. -/
def oneAttorneyForBoth (governmentSuit : Bool) (p q : Parent)
    (interestsConflict familyViolence : Bool) : Bool :=
  mustAppoint governmentSuit p && mustAppoint governmentSuit q &&
    !interestsConflict && !familyViolence

/-! ## § 161.206: the order -/

structure TerminationCase where
  /-- Clear and convincing evidence of grounds, for each parent sought. -/
  groundsProved : List Bool
  /-- (a-1) reaches a DFPS suit against more than one parent. -/
  filedByDfps : Bool
  deriving DecidableEq, Repr

/-- (a) and (a-1): may parent `i`'s rights be terminated? A choice for suits
(a-1) does not reach: the finding must still be of grounds against that parent,
since § 161.001(b) speaks of "a parent" and what "the parent" did. -/
def mayTerminate (c : TerminationCase) (i : Nat) : Bool := c.groundsProved[i]?.getD false

/-- (b): what survives between parent and child. -/
structure Survives where
  childInheritsFromParent : Bool
  parentInheritsFromChild : Bool
  deriving DecidableEq, Repr

/-- "except that the child retains the right to inherit from and through the
parent unless the court otherwise provides". -/
def afterTermination (courtOtherwise : Bool) : Survives :=
  { childInheritsFromParent := !courtOtherwise, parentInheritsFromChild := false }

/-- (d)(1)–(2): the two findings the order must include. -/
def orderHasFindings (ccjRequested allNotified : Bool) : Bool := ccjRequested && allNotified

/-! ## § 263.307: best interest -/

/-- (b)(1)–(13). (12)'s six parts are one factor. -/
inductive Factor where
  | ageAndVulnerability | outOfHomePlacements | harm | repeatedHarm | childFearful
  | evaluations | abusiveHistory | substanceAbuse | perpetratorIdentified
  | counselingAndSupervision | positiveChange | parentingSkills | supportSystem
  deriving DecidableEq, Repr

def factors : List Factor :=
  [.ageAndVulnerability, .outOfHomePlacements, .harm, .repeatedHarm, .childFearful,
   .evaluations, .abusiveHistory, .substanceAbuse, .perpetratorIdentified,
   .counselingAndSupervision, .positiveChange, .parentingSkills, .supportSystem]

example : factors.length = 13 := by decide

/-- (c): the transition-to-independent-living guideline applies from age 16. -/
def transitionGuidelineApplies (age : Nat) : Bool := 16 ≤ age

/-! ## § 263.405: appeal -/

/-- (b): the order carries the notice, set off in one of three ways. -/
def noticeSufficient (hasStatement boldface capitals underlined : Bool) : Bool :=
  hasStatement && (boldface || capitals || underlined)

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.FA, "107.013"), (.FA, "161.206"), (.FA, "161.001"), (.FA, "161.2061"),
   (.FA, "263.307"), (.FA, "263.405")]

#guard citesExist cites

/-- **No one gets an appointment under this section in a private suit.** -/
theorem private_suit_no_appointment (p : Parent) : mustAppoint false p = false := by
  simp [mustAppoint]

/-- **Publication is enough by itself**: no indigence or opposition needed. -/
theorem publication_suffices (p : Parent) (h : p.citedByPublication = true) :
    mustAppoint true p = true := by simp [mustAppoint, h]

/-- **An indigent parent who does not oppose gets no appointment** on that ground. -/
example : mustAppoint true { indigent := true } = false := by decide

/-- **Proof against one parent does not reach the other.** -/
theorem each_parent_separately :
    mayTerminate ⟨[true, false], true⟩ 0 = true ∧ mayTerminate ⟨[true, false], true⟩ 1 = false := by
  decide

/-- **The parent never keeps inheritance from the child**, whatever the court provides. -/
theorem inheritance_one_way (x : Bool) : (afterTermination x).parentInheritsFromChild = false := rfl

example : mustAppoint true { indigent := true, opposes := true } = true := by decide
example : oneAttorneyForBoth true { citedByPublication := true } { citedByPublication := true }
    false true = false := by decide
example : noticeSufficient true false false false = false := by decide
example : transitionGuidelineApplies 16 = true := by decide

namespace CaseLaw

/-- `factors`. -/
def factorsAndHolley : OpenQuestion where
  sections := [(.FA, "263.307")]
  question := "§ 263.307(b) lists factors that 'should be considered' without saying they are \
    the only ones or how they weigh. May a court rest best interest on a consideration not listed?"
  assumed := "Yes: the list is not exclusive."

def factorsAndHolley_ruling : Ruling factorsAndHolley where
  citation := "In re T.T.F., 331 S.W.3d 461, 486 (Tex. App.--Fort Worth 2010)"
  opinion := 3126246
  court := .appeals
  words := "These factors are not exhaustive; some listed factors may be inapplicable to some cases; \
    other factors not on the list may also be considered when appropriate"
  holding := "The § 263.307(b) list is not exclusive. The court said so of that list and affirmed best \
    interest partly on considerations outside it, such as the foster parents' wish to adopt \
    and the stability of their home. In re C.H., 89 S.W.3d 17, 27 (Tex. 2002), holds the \
    Holley considerations are not exhaustive but does not mention § 263.307."
  changed := false
  currency := "§ 263.307 was last amended in 2015 by a general conforming act (S.B. 219). The 'should be \
    considered' wording of (b) that the court read is still there."

end CaseLaw

end TxLaw.Rules.FA.TerminationOrder
