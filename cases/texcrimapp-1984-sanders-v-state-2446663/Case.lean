import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.Theft
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1984-sanders-v-state-2446663/case.md`, formalized. -/

namespace Cases.C2446663

open CR.JuryChargeAndPunishment

#date "the offense was committed (assumed; not in the opinion)" (date 1979 1 1)

/-- Theft from the person, § 31.03(d)(4)(B), as alleged. `injury := 1` is the
risk to the person that the original panel found in a taking from the person. -/
def fromPerson : Offense :=
  { mental := .intentional, injury := 1, victim := "Paul Gomez Martinez",
    elements := ["unlawfully appropriates the property with intent to deprive",
                 "the property is stolen from the person of another"] }

/-- Theft of property worth $5 or more but less than $20, § 31.03(d)(2)(A): the
requested charge. -/
def theftByValue : Offense :=
  { mental := .intentional, victim := "Paul Gomez Martinez",
    elements := ["unlawfully appropriates the property with intent to deprive",
                 "value $5 or more but less than $20"] }

/-- The appellant's testimony: he stole the money, but found it on the steps of
the bank and did not take it from anyone's person. -/
def foundOnSteps : Account := { denies := ["the property is stolen from the person of another"] }

/-- About $19, taken (on the State's evidence) from the complainant's person. -/
def sanders : Theft.Facts := { value := 19_00, fromPersonCorpseOrGrave := true }

#rules theftByValue fromPerson foundOnSteps
#rules sanders

#claim "The conduct on the State's evidence is a third degree felony, whatever the value" :
  Theft.grade sanders = .third

#claim "Rehearing: a less serious risk of injury is not the only difference (art. 37.09(2))" :
  s3709_2 theftByValue fromPerson = false

#rejected "Original submission: theft by value is a lesser included offense of theft from the person" :
  lesserIncluded theftByValue fromPerson = true

#claim "Affirmed: no entitlement to the requested charge, despite the appellant's testimony" :
  defenseEntitled true theftByValue fromPerson [foundOnSteps] = false

end Cases.C2446663
