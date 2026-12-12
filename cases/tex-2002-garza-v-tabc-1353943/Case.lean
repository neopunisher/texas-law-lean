import TxLaw.Cases.Harness
import TxLaw.Rules.GV.ComputationOfTime
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2002-garza-v-tabc-1353943/case.md`, formalized. -/

namespace Cases.C1353943

#date "the appeal to the district court was filed" (date 1998 1 9)

/-- The appeal was filed in the 268th District Court. -/
def filed : GV.ComputationOfTime.Date := ⟨1998, 1, 9⟩

/-- § 11.67(b)(2): "within 10 days from the date it is filed". -/
def tenDays : Nat := 10

/-- The legal holiday in the window: 19 January 1998, Martin Luther King, Jr., Day. -/
def holidays (d : Nat) : Bool := d == GV.ComputationOfTime.Date.serial ⟨1998, 1, 19⟩

#rules filed tenDays holidays

#claim "The ten-day period from 9 January 1998 runs to 20 January 1998" :
  GV.ComputationOfTime.daysDeadline holidays filed tenDays
    = some (GV.ComputationOfTime.Date.serial ⟨1998, 1, 20⟩)

#claim "A rendition on 20 January 1998 would have been timely" :
  (GV.ComputationOfTime.daysDeadline holidays filed tenDays).any
    (fun last => decide (GV.ComputationOfTime.Date.serial ⟨1998, 1, 20⟩ ≤ last)) = true

#claim "The judgment signed 28 January 1998 was outside the ten-day period" :
  (GV.ComputationOfTime.daysDeadline holidays filed tenDays).any
    (fun last => decide (GV.ComputationOfTime.Date.serial ⟨1998, 1, 28⟩ ≤ last)) = false

#claim "The hearing of 16 January 1998 was within the ten days" :
  (GV.ComputationOfTime.daysDeadline holidays filed tenDays).any
    (fun last => decide (GV.ComputationOfTime.Date.serial ⟨1998, 1, 16⟩ ≤ last)) = true

end Cases.C1353943
