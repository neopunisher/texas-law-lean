import TxLaw.Cases.Harness
import TxLaw.Rules.GV.ComputationOfTime
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2026-cockrell-v-middle-pecos-gcd-10808397/case.md`, formalized. -/

namespace Cases.C10808397

#date "the District granted the 2017 permit" (date 2017 7 18)

def granted2017 : GV.ComputationOfTime.Date := ⟨2017, 7, 18⟩
/-- "requested rehearing 10 days later" -/
def requested2017 : GV.ComputationOfTime.Date := ⟨2017, 7, 28⟩
def granted2020 : GV.ComputationOfTime.Date := ⟨2020, 6, 16⟩
/-- "Exactly 20 days later" -/
def requested2020 : GV.ComputationOfTime.Date := ⟨2020, 7, 6⟩

/-- Rule 4.9: days until a request is denied by operation of law. -/
def rule49Days : Nat := 45
/-- Days after the grant to ask for rehearing. -/
def requestDays : Nat := 20

/-- Independence Day and Labor Day of 2017 and 2020. -/
def holidays (d : Day) : Bool :=
  d == GV.ComputationOfTime.Date.serial ⟨2017, 7, 4⟩ ||
  d == GV.ComputationOfTime.Date.serial ⟨2017, 9, 4⟩ ||
  d == GV.ComputationOfTime.Date.serial ⟨2020, 7, 3⟩ ||
  d == GV.ComputationOfTime.Date.serial ⟨2020, 9, 7⟩

#rules requested2017 rule49Days holidays

#claim "The 2017 request, 10 days after the grant, was timely" :
  (GV.ComputationOfTime.daysDeadline holidays granted2017 requestDays).any
    (fun last => decide (requested2017.serial ≤ last)) = true

#claim "The first request was denied by operation of law on 11 September 2017" :
  GV.ComputationOfTime.daysDeadline holidays requested2017 rule49Days
    = some (GV.ComputationOfTime.Date.serial ⟨2017, 9, 11⟩)

#claim "The first suit, 74 days after the request, was filed after the denial" :
  (GV.ComputationOfTime.daysDeadline holidays requested2017 rule49Days).any
    (fun last => decide (last < requested2017.serial.plus 74)) = true

#date "the District granted the 2020 permit" (date 2020 6 16)

#claim "The 2020 request, exactly 20 days after the grant, was timely" :
  (GV.ComputationOfTime.daysDeadline holidays granted2020 requestDays).any
    (fun last => decide (requested2020.serial ≤ last)) = true

#claim "The second request was denied by operation of law on 20 August 2020" :
  GV.ComputationOfTime.daysDeadline holidays requested2020 rule49Days
    = some (GV.ComputationOfTime.Date.serial ⟨2020, 8, 20⟩)

#claim "The second suit, 67 days after the request, was filed after the denial" :
  (GV.ComputationOfTime.daysDeadline holidays requested2020 rule49Days).any
    (fun last => decide (last < requested2020.serial.plus 67)) = true

end Cases.C10808397
