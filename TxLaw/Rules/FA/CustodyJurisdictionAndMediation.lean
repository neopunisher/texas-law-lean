import TxLaw.Rules.Core

/-!
# Family Code: initial custody jurisdiction and settlement

§§ 152.201 and 153.0071, from the official text, current through 2025.

**Modelled.** The four bases for an initial custody determination, when a
mediated settlement binds and when a court may refuse it, and the burden on an
arbitration award.

**Not modelled.** Temporary emergency jurisdiction (§ 152.204), "home state"
(§ 152.102(7); a finding here) and declining jurisdiction (§§ 152.207–.208). A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.CustodyJurisdiction

structure Connections where
  homeStateNow : Bool := false
  homeStateWithinSixMonths : Bool := false
  childAbsent : Bool := false
  parentStillHere : Bool := false
  /-- Another state has jurisdiction under the home-state rule. -/
  otherHomeState : Bool := false
  /-- That home state declined because Texas is more appropriate. -/
  homeStateDeclined : Bool := false
  significantConnection : Bool := false
  substantialEvidence : Bool := false
  allOthersDeclined : Bool := false
  /-- Some other state would have jurisdiction under (1)–(3). -/
  anotherStateQualifies : Bool := true
  /-- Present here, or personally served here. -/
  presentOrServed : Bool := false
  deriving Repr

/-- (a)(1). -/
def homeState (c : Connections) : Bool :=
  c.homeStateNow || (c.homeStateWithinSixMonths && c.childAbsent && c.parentStillHere)

/-- (a)(1)–(4). -/
def jurisdiction (c : Connections) : Bool :=
  homeState c ||
    ((!c.otherHomeState || c.homeStateDeclined) && c.significantConnection &&
      c.substantialEvidence) ||
    c.allOthersDeclined || !c.anotherStateQualifies

/-! ## § 153.0071 -/

structure Agreement where
  /-- (d)(1): the prominent statement that it is not subject to revocation. -/
  irrevocabilityProminent : Bool
  signedByEachParty : Bool
  /-- (d)(3): every attorney present at signing signed. -/
  attorneysPresentSigned : Bool
  deriving DecidableEq, Repr

/-- (d). -/
def binding (a : Agreement) : Bool :=
  a.irrevocabilityProminent && a.signedByEachParty && a.attorneysPresentSigned

/-- (e-1): may the court decline to enter judgment? -/
def mayDecline (victimImpaired accessToDangerousPerson notInBestInterest : Bool) : Bool :=
  (victimImpaired || accessToDangerousPerson) && notInBestInterest

/-- (e), (e-1): the party is entitled to judgment on the agreement. -/
def entitledToJudgment (a : Agreement) (victim access notBest : Bool) : Bool :=
  binding a && !mayDecline victim access notBest

/-- (b): a binding award is rendered unless shown not to be in the child's best
interest; the burden is on the party avoiding it. -/
def renderAward (shownNotInBestInterest : Bool) : Bool := !shownNotInBestInterest

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.FA, "152.201"), (.FA, "152.204"), (.FA, "152.207"), (.FA, "152.208"), (.FA, "153.0071")]

#guard citesExist cites

/-- **(c): presence is neither necessary nor sufficient.** -/
theorem presence_irrelevant (c : Connections) (x : Bool) :
    jurisdiction { c with presentOrServed := x } = jurisdiction c := rfl

/-- **Best interest alone does not undo a mediated agreement.** -/
theorem best_interest_not_enough (a : Agreement) (h : binding a = true) :
    entitledToJudgment a false false true = true := by simp [entitledToJudgment, mayDecline, h]

/-- A child gone from Texas for months, a parent still here. -/
def leftRecently : Connections :=
  { homeStateWithinSixMonths := true, childAbsent := true, parentStillHere := true }
example : jurisdiction leftRecently = true := by decide
example : jurisdiction { otherHomeState := true, significantConnection := true, substantialEvidence := true } = false := by
  decide
/-- Where no state qualifies, Texas may act. -/
example : jurisdiction { anotherStateQualifies := false } = true := by decide

end TxLaw.Rules.FA.CustodyJurisdiction
