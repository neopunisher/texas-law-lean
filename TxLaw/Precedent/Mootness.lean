import TxLaw.Authority
import TxLaw.Rules.CP.DeclaratoryAndAbortionSuitFees
import TxLaw.CourtRules.MootCases

/-!
# Mootness: what keeps a case alive, and what a dismissal takes with it

* A concrete injury is required: *Grassroots Leadership v. Texas Dep't of
  Family & Protective Services*, 646 S.W.3d 815 (Tex. 2022).
* When a fee claim "breathes life" into an otherwise moot case: *State ex rel.
  Best v. Harper*, 562 S.W.3d 1 (Tex. 2018). A filing is judged by its
  substance, not its label: *In re J.Z.P.*, 484 S.W.3d 924 (Tex. 2016).
* Vacating the court of appeals' opinion, not only its judgment: *Morath v.
  Lewis*, 601 S.W.3d 785 (Tex. 2020), a discretionary equitable remedy.

The exceptions to mootness (capable of repetition, collateral consequences) are
not modelled.
-/

namespace TxLaw.Precedent.Mootness

open TxLaw.Authority
open TxLaw.Rules.CP.DeclaratoryAndAbortionSuitFees

def grassroots : Node :=
  { key := "646_SW3d_815", kind := .precedent
    cite := "Grassroots Leadership, Inc. v. Tex. Dep't of Fam. & Protective Servs., 646 S.W.3d 815, 820 (Tex. 2022)"
    supplies := "Standing requires a concrete injury, threatened or actual, not hypothetical."
    source := "data/raw/scotx/precedents/646_SW3d_815.txt"
    words := "To satisfy standing's requirements, the alleged injury must be concrete."
    alsoRelies := ["Heckman v. Williamson County, 369 S.W.3d 137 (Tex. 2012)"] }

def harper : Node :=
  { key := "562_SW3d_1", kind := .precedent
    cite := "State ex rel. Best v. Harper, 562 S.W.3d 1, 7-8 (Tex. 2018)"
    supplies := "A fee claim under a statute allowing fees to either side keeps a case alive; under a prevailing-party statute only if the claimant prevailed before the case became moot."
    source := "data/raw/scotx/precedents/562_SW3d_1.txt"
    words := "the claim for fees always breathes life into a case that has otherwise become moot"
    alsoRelies := ["Allstate Ins. Co. v. Hallman, 159 S.W.3d 640 (Tex. 2005)",
      "Camarena v. Tex. Emp't Comm'n, 754 S.W.2d 149 (Tex. 1988)"] }

def jzp : Node :=
  { key := "484_SW3d_924", kind := .precedent
    cite := "In re J.Z.P., 484 S.W.3d 924, 925 (Tex. 2016) (per curiam)"
    supplies := "A court gives effect to the substance of the relief a filing seeks, not its styling."
    source := "data/raw/scotx/precedents/484_SW3d_924.txt"
    words := "should acknowledge the substance of the relief sought despite the"
    alsoRelies := ["Ryland Enter., Inc. v. Weatherspoon, 355 S.W.3d 664 (Tex. 2011)"] }

def morathLewis : Node :=
  { key := "601_SW3d_785", kind := .precedent
    cite := "Morath v. Lewis, 601 S.W.3d 785, 790-92 (Tex. 2020)"
    supplies := "Vacating a court of appeals' opinion in a moot case is a discretionary equitable remedy, used when the public interest is served, as when the prevailing party's own act mooted an important question."
    source := "data/raw/scotx/precedents/601_SW3d_785.txt"
    words := "we will approach vacatur of a court of appeals opinion in a moot case as a discretionary equitable remedy"
    restsOn := ["TRAP-56.2"]
    alsoRelies := ["Tex. R. App. P. 56.3",
      "U.S. Bancorp Mortg. Co. v. Bonner Mall P'ship, 513 U.S. 18 (1994)"] }

/-- One claim for attorney's fees pending in a case said to be moot. -/
structure FeeClaim where
  basis : Basis
  /-- Not withdrawn, judging the withdrawing filing by its substance (*J.Z.P.*). -/
  pending : Bool
  /-- First asked for after the underlying claims were asserted to be moot. -/
  firstRaisedAfterMoot : Bool := false
  /-- The claimant had prevailed before the underlying claims became moot. -/
  prevailedBeforeMoot : Bool := false
  deriving DecidableEq, Repr

/-- The fee claim keeps the case alive. The rule on a request made late is
*Van Stean*'s, stated for a § 37.009 request; under a prevailing-party statute
*Harper* asks only whether the claimant prevailed in time. -/
def keepsAlive (c : FeeClaim) : Bool :=
  c.pending &&
    match c.basis with
    | .equitableEitherSide => !c.firstRaisedAfterMoot
    | .prevailingPartyOnly => c.prevailedBeforeMoot

/-- Whether anything is left to decide about the merits of the request. -/
structure Controversy where
  /-- The plaintiff had standing when the suit was filed. -/
  hadStanding : Bool
  /-- A concrete injury the requested relief would still remedy. -/
  concreteInjuryNow : Bool
  deriving DecidableEq, Repr

def justiciable (c : Controversy) : Bool := c.hadStanding && c.concreteInjuryNow

/-- The case stays in court: a controversy, or a live fee claim. -/
def live (c : Controversy) (fees : List FeeClaim) : Bool :=
  justiciable c || fees.any keepsAlive

/-- **With no present injury the question of past standing does not matter.** -/
theorem standing_either_way (s : Bool) (fees : List FeeClaim) :
    live ⟨s, false⟩ fees = fees.any keepsAlive := by
  simp [live, justiciable]

/-- **A withdrawn fee claim keeps nothing alive**, whatever statute it is
under. -/
theorem withdrawn (c : FeeClaim) (h : c.pending = false) : keepsAlive c = false := by
  simp [keepsAlive, h]

/-- **A belated request for equitable fees revives nothing.** -/
theorem late_equitable (c : FeeClaim) (hb : c.basis = .equitableEitherSide)
    (h : c.firstRaisedAfterMoot = true) : keepsAlive c = false := by
  simp [keepsAlive, hb, h]

/-- How the court of appeals' opinion is treated. -/
inductive OpinionFate where
  | vacated
  /-- Settlement: the default is that the opinion stands (Tex. R. App. P. 56.3). -/
  | presumptivelyKept
  /-- No rule here; the Court's equitable discretion. -/
  | discretionary
  deriving DecidableEq, Repr

structure MootedAppeal where
  bySettlement : Bool := false
  /-- The party who prevailed below mooted the case or asks for its dismissal. -/
  prevailingPartyMoots : Bool
  /-- The legal questions are of public importance. -/
  publicImportance : Bool
  deriving DecidableEq, Repr

/-- What the cases have done in two situations; everything else is left open.
Vacatur is discretionary (*Morath* at 790-92): `.vacated` records the result the
Court has reached when the winner below moots a publicly important question
(*Morath*, *Van Stean*), not a duty to reach it. -/
def opinionFate (a : MootedAppeal) : OpinionFate :=
  if a.bySettlement then .presumptivelyKept
  else if a.prevailingPartyMoots && a.publicImportance then .vacated
  else .discretionary

/-- **On those facts, a winner below does not keep an important opinion by
abandoning the case.** -/
theorem winner_cannot_keep : opinionFate ⟨false, true, true⟩ = .vacated := rfl

end TxLaw.Precedent.Mootness
