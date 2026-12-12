import TxLaw.CourtRules.SettledAndMootCases
import TxLaw.Precedent.Mootness

/-!
# Mootness and partial settlement on appeal

* *Morath v. Lewis*, 601 S.W.3d 785 (Tex. 2020): total abandonment of the
  claims extinguishes jurisdiction; the Court decides what happens to the
  lower court's opinion. Its node is in `Precedent/Mootness`.
* *DFPS v. Grassroots Leadership*, 717 S.W.3d 854 (Tex. 2025): the party
  asserting mootness must show that no effectual relief is possible, and courts
  may go on adjudicating whatever remains justiciable.
* *Young v. United States*, 315 U.S. 257 (1942): agreement or confession of
  error after a lower court has ruled does not itself dispose of its judgment
  (not on disk; taken from *Zody*).
* *Zody v. Aran & Franklin* (Tex. Dec. 4, 2026): settling only the issues on
  appeal, while the judgment under review still bars the live claims, does not
  moot the appeal.
-/

namespace TxLaw.Precedent.MootnessSettlement

open TxLaw.Authority

def grassroots : Node :=
  { key := "717_SW3d_854", kind := .precedent
    cite := "Tex. Dep't of Fam. & Protective Servs. v. Grassroots Leadership, Inc., 717 S.W.3d 854, 869-77 (Tex. 2025)"
    supplies := "Mootness requires that no effectual relief be possible; courts may continue to adjudicate whatever parts of a case remain justiciable."
    source := "data/raw/scotx/precedents/717_SW3d_854.txt"
    words := "Courts may continue to adjudicate any parts of a case that remain within their subject-matter jurisdiction and are otherwise justiciable."
    alsoRelies := ["In re Dallas County, 697 S.W.3d 142, 151 (Tex. 2024)"] }

/-- Source: the Dec. 4 opinion's statement of *Young*. -/
def young : Node :=
  { key := "315_US_257", kind := .precedent
    cite := "Young v. United States, 315 U.S. 257, 258-59 (1942)"
    supplies := "Parties cannot supplant a lower court's judgment on the merits by settling an issue or confessing error."
    source := "data/raw/scotx/2026-12-04/txt/250374.txt"
    words := "It has long been established that parties cannot supplant a lower court’s judgment on the merits by means of tactics like settling as to an issue or confessing error." }

/-- Where a case on review stands after the parties report an agreement. -/
structure Posture where
  /-- The claims themselves are settled or abandoned. -/
  wholeCaseSettled : Bool
  /-- The parties have agreed only about the issues on appeal; the claims are
  still pressed. -/
  appealIssuesSettled : Bool
  /-- The judgment under review, left standing, bars prosecuting the claims. -/
  judgmentBarsClaims : Bool
  deriving DecidableEq, Repr

/-- Is the appeal moot? `none`: a partial settlement with nothing in the way of
the claims, which *Zody* says often could moot an appeal. -/
def moot (p : Posture) : Option Bool :=
  if p.wholeCaseSettled then some true
  else if p.appealIssuesSettled && !p.judgmentBarsClaims then none
  else some false

/-- May the Court decide the merits? It has jurisdiction only when the appeal
is not moot; whether to use it is its discretion, which no motion removes.
`none` where `moot` is open. -/
def mayDecideMerits (p : Posture) : Option Bool := (moot p).map (!·)

/-- What the Court might do with the granted petition. -/
inductive Course where
  /-- Dismiss the petition and leave the judgment below. -/
  | dismissPetition
  /-- Vacate the opinion only, leaving the judgment. -/
  | vacateOpinionOnly
  /-- Set the judgment aside without deciding the merits. -/
  | setAsideUnexplained
  /-- Decide the merits (and here, reverse). -/
  | decideAndReverse
  deriving DecidableEq, Repr

/-- After this course, can the parties go on in the trial court? -/
def canProceedBelow (p : Posture) : Course → Bool
  | .dismissPetition | .vacateOpinionOnly => !p.judgmentBarsClaims
  | .setAsideUnexplained | .decideAndReverse => true

/-- With the whole case gone, there is nothing to decide. -/
theorem settled_case_is_moot (p : Posture) (h : p.wholeCaseSettled = true) :
    mayDecideMerits p = some false := by
  simp [mayDecideMerits, moot, h]

/-- What the parties in *Zody* asked for cannot all be had: with the judgment
left standing they cannot proceed. -/
theorem request_is_impossible (p : Posture) (h : p.judgmentBarsClaims = true) :
    canProceedBelow p .dismissPetition = false := by
  simp [canProceedBelow, h]

end TxLaw.Precedent.MootnessSettlement
