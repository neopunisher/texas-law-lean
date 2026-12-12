import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-neely-v-state-2443849/case.md`, formalized. -/

namespace Cases.C2443849

open CR.JuryChargeAndPunishment

#date "the car was borrowed (10 January 1976)" (date 1976 1 10)

/-- Theft of Alex's car, § 31.03(a), (b)(1). -/
def theftOfCar : Offense :=
  { mental := .intentional,
    elements := ["exercises control over the property", "without the owner's effective consent",
      "the property is a motor vehicle", "intent to deprive the owner"] }

/-- Unauthorized use of the same car, § 31.07(a): operating it is exercising
control over it. -/
def unauthorizedUse : Offense :=
  { mental := .knowing,
    elements := ["exercises control over the property", "without the owner's effective consent",
      "the property is a motor vehicle"] }

#rules unauthorizedUse theftOfCar

#claim "Unauthorized use of a motor vehicle is a lesser included offense of theft of it" :
  lesserIncluded unauthorizedUse theftOfCar = true

#claim "It is so because proof of the same or less than all the facts establishes it (art. 37.09(1))" :
  s3709_1 unauthorizedUse theftOfCar = true

#claim "Theft has the added element, so it is not included in unauthorized use" :
  lesserIncluded theftOfCar unauthorizedUse = false

end Cases.C2443849
