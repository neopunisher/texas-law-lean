import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1975-diamond-v-state-2376538/case.md`, formalized. -/

namespace Cases.C2376538

#date "the offense was committed (assumed; not in the opinion)" (date 1974 6 1)
def committed : Day := date 1974 6 1

/-- Theft of $20 to under $200, with two prior theft convictions. -/
def theft : Theft.Facts := { value := 100_00, priorTheftConvictions := 2 }

#rules theft committed

#claim "Two prior theft convictions bring a theft under $200 within the felony subdivision" :
  Theft.e4D theft = true

#claim "The priors make the offense a felony" :
  (Theft.grade theft).isFelony = true

#rejected "Appellant: the offense is a Class A misdemeanor" :
  Theft.grade theft = .classA

#claim "Third degree felony under former § 31.03(d)(4)(C)" :
  Theft.gradeOn committed theft = some .third

end Cases.C2376538
