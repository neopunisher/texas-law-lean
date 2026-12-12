import TxLaw.Authority
import TxLaw.CourtRules.JuryCharge

/-!
# The reach of an order granting a directed verdict

*Fort Bend County Drainage District v. Sbrusch*, 818 S.W.2d 392 (Tex. 1991);
*Lone Star Cement Corp. v. Fair*, 467 S.W.2d 402 (Tex. 1971); Tex. R. Civ.
P. 268.

Neither precedent holds, in terms, that a court may not grant a directed verdict
on a ground the motion did not present. *Sbrusch* holds that a judgment n.o.v.
granted without stated reasons is affirmed if any ground stated in the motion
sustains it; the 4 December 2026
opinion in No. 24-0825 reads Rule 268 and that case together to reach the rule
(`grantedOnUnpresentedGround`). *Lone Star* states how an ambiguous order is
read, in a case whose record held no written motion.
-/

namespace TxLaw.Precedent.DirectedVerdict

open TxLaw.Authority

def sbrusch : Node :=
  { key := "818_SW2d_392", kind := .precedent
    cite := "Fort Bend Cnty. Drainage Dist. v. Sbrusch, 818 S.W.2d 392, 394 (Tex. 1991)"
    supplies := "A judgment n.o.v., proper only where a directed verdict would have been, is affirmed, when the trial court states no reason for it, if any ground asserted in the motion sustains it."
    source := "data/raw/scotx/precedents/818_SW2d_392.txt"
    words := "if the judgment of the trial court can be upheld on any of the four grounds asserted in the District's motion for judgment n.o.v., the judgment must be affirmed"
    alsoRelies := ["Tex. R. Civ. P. 301", "McKelvy v. Barber, 381 S.W.2d 59 (Tex. 1964)"] }

def loneStar : Node :=
  { key := "467_SW2d_402", kind := .precedent
    cite := "Lone Star Cement Corp. v. Fair, 467 S.W.2d 402, 404-05 (Tex. 1971)"
    supplies := "An ambiguous order is generally construed in light of the motion on which it was granted; without the motion in the record, other rules of construction apply."
    source := "data/raw/scotx/precedents/467_SW2d_402.txt"
    words := "Generally, an ambiguous order may be construed in light of the motion upon which it was granted but this record contains no written motion to dismiss any party or cause." }

/-- What the order's own words say about a ground. -/
inductive OrderWords where
  | covers | excludes | ambiguous
  deriving DecidableEq, Repr

/-- One ground, and the order said to have decided it. -/
structure Ground where
  orderWords : OrderWords
  /-- The record shows the contents of the motion, written or oral. -/
  motionInRecord : Bool := true
  /-- The motion presented this ground. -/
  motionStates : Bool := false
  /-- With no motion in the record: what the record as a whole shows. -/
  restOfRecordShows : Bool := false
  /-- What was done after the ruling (the charge, closing argument) suggests the
  ground was decided. -/
  laterConductSuggests : Bool := false
  deriving DecidableEq, Repr

/-- Whether the order decided the ground. -/
def reaches (g : Ground) : Bool :=
  match g.orderWords with
  | .covers => true
  | .excludes => false
  | .ambiguous => if g.motionInRecord then g.motionStates else g.restOfRecordShows

/-- Rule 268: relief on a ground the motion did not present. -/
def grantedOnUnpresentedGround (g : Ground) : Bool :=
  reaches g && g.motionInRecord && !g.motionStates

/-- For contrast only, the approach the Court rejected in No. 24-0825: resolve
the ambiguity from the parties' and the court's later conduct. -/
def reachesByLaterConduct (g : Ground) : Bool :=
  match g.orderWords with
  | .covers => true
  | .excludes => false
  | .ambiguous => g.laterConductSuggests || g.restOfRecordShows

/-- With the motion in the record, an ambiguous order never grants more than the
motion asked, and so never errs under Rule 268. -/
theorem ambiguity_never_enlarges (g : Ground) (ha : g.orderWords = .ambiguous)
    (hm : g.motionInRecord = true) :
    reaches g = g.motionStates ∧ grantedOnUnpresentedGround g = false := by
  cases hs : g.motionStates <;> simp [grantedOnUnpresentedGround, reaches, ha, hm, hs]

/-- The two approaches part exactly over a ground the motion did not state but
later conduct suggests. -/
theorem approaches_differ :
    reaches { orderWords := .ambiguous, laterConductSuggests := true } = false ∧
    reachesByLaterConduct { orderWords := .ambiguous, laterConductSuggests := true } = true := by
  decide

end TxLaw.Precedent.DirectedVerdict
