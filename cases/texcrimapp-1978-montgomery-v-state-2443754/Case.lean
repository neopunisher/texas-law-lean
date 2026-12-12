import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! The facts of `cases/texcrimapp-1978-montgomery-v-state-2443754/case.md`, formalized. -/

namespace Cases.C2443754

def committed : Day := date 1975 6 1
#date "the offense was committed (assumed; before the 1975 judgment)" committed

/-- The 1969 burglary conviction; the only prior left once the federal one is
held unusable. -/
def burglary1969 : Prior :=
  { kind := .other, offenseDay := day 1969 1 1, daysToFinal := 180 }

def montgomery : Facts := { grade := .third, priors := [burglary1969] }

#rules montgomery

#claim "Remanded for punishment under § 12.42(a): punished as a second degree felony" :
  punishment montgomery = .forGrade .second

#claim "§ 12.42(a) applies" : S42.a montgomery = true

#rejected "Trial court: mandatory life under § 12.42(d)" :
  S42.d montgomery = true

end Cases.C2443754
