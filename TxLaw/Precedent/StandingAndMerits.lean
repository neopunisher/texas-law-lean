import TxLaw.Authority

/-!
# Standing or merits: does the objection reach jurisdiction?

*Pike v. Texas EMC Management*, 610 S.W.3d 763 (Tex. 2020): whether a plaintiff
satisfies what a statute (or, as *Liberty County* applies it, a contract)
requires for recovery goes to the merits, not to subject-matter jurisdiction.
For standing the court accepts the legal claim as valid (*FEC v. Ted Cruz for
Senate*, 596 U.S. 289 (2022), not formalized).

The stem file `610_SW3d_763.txt` holds only the partial dissent; the majority is
`610_SW3d_763__10018446.txt`.
-/

namespace TxLaw.Precedent.StandingAndMerits

open TxLaw.Authority

def pike : Node :=
  { key := "610_SW3d_763", kind := .precedent
    cite := "Pike v. Tex. EMC Mgmt., LLC, 610 S.W.3d 763, 774-75 (Tex. 2020)"
    supplies := "Failure to meet statutory requirements for recovering a measure of damages goes to the merits and does not strip the court of subject-matter jurisdiction."
    source := "data/raw/scotx/precedents/610_SW3d_763__10018446.txt"
    words := "go to the merits of the claim; they do not strip a court of subject-matter jurisdiction"
    alsoRelies := ["Dubai Petroleum Co. v. Kazi, 12 S.W.3d 71 (Tex. 2000)",
      "FEC v. Ted Cruz for Senate, 596 U.S. 289 (2022)"] }

/-- A challenge to a plaintiff's standing. -/
structure Challenge where
  /-- Taking the plaintiff's legal claim as valid, it alleges a concrete injury
  (a pocketbook loss, an invasion of privacy). -/
  injuryIfClaimValid : Bool
  /-- The injury exists today (constitutional ripeness). -/
  presentToday : Bool
  /-- The defendant says an assignment or statute leaves the plaintiff no right to recover. -/
  noRightToRecover : Bool := false
  deriving DecidableEq, Repr

/-- Whether the courts have jurisdiction. The right to recover is deliberately
not consulted. -/
def jurisdiction (c : Challenge) : Bool := c.injuryIfClaimValid && c.presentToday

/-- Where a "no right to recover" objection is decided. -/
def objectionGoesToMerits (c : Challenge) : Bool := c.noRightToRecover && jurisdiction c

/-- However strong the objection that the plaintiff cannot recover, jurisdiction
is unaffected. -/
theorem merits_objection_irrelevant (c : Challenge) (b : Bool) :
    jurisdiction { c with noRightToRecover := b } = jurisdiction c := rfl

/-- A plaintiff with a present injury on its own theory gets a merits ruling. -/
theorem present_injury_reaches_merits (c : Challenge) (h1 : c.injuryIfClaimValid = true)
    (h2 : c.presentToday = true) (h3 : c.noRightToRecover = true) :
    objectionGoesToMerits c = true := by
  simp [objectionGoesToMerits, jurisdiction, h1, h2, h3]

end TxLaw.Precedent.StandingAndMerits
