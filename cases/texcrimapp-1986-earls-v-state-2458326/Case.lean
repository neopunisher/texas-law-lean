import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1986-earls-v-state-2458326/case.md`, formalized. -/

namespace Cases.C2458326

open TxLaw.Rules.CR

def committed : Day := date 1981 2 14
#date "the offense was committed" committed

/-- Money handed over by the cashier; the amount is not stated. -/
def taking : Theft.Facts := { value := 50_00, fromPersonCorpseOrGrave := true }

#rules taking

#claim "Theft from a person is a felony regardless of value" :
  (Theft.grade taking).isFelony = true ∧
    (Theft.grade { taking with value := 1_00 }).isFelony = true

#claim "Theft from a person was a third degree felony" :
  Theft.grade taking = .third

/-- Robbery as charged under § 29.02(a)(2). -/
def robbery : JuryChargeAndPunishment.Offense :=
  { mental := .knowing,
    elements := ["theft: unlawful appropriation with intent to deprive",
                 "intent to obtain or maintain control of the property",
                 "places another in fear of imminent bodily injury or death"] }

/-- Theft from a person, § 31.03: theft plus the taking from the person. -/
def theftFromPerson : JuryChargeAndPunishment.Offense :=
  { mental := .knowing,
    elements := ["theft: unlawful appropriation with intent to deprive",
                 "the property taken from the person of another"] }

#rules theftFromPerson robbery

#disputed "Theft from a person is a lesser included offense of the robbery charged"
  "Art. 37.09(1) asks for the same or less than all the facts required to establish the offense charged; robbery does not require a taking from the person. The court relied on the proof at trial." :
  JuryChargeAndPunishment.lesserIncluded theftFromPerson robbery = true

end Cases.C2458326
