import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2026-tracy-v-state-10978145/case.md`, formalized. -/

namespace Cases.C10978145

open TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules.PE

#date "the offense was committed" (date 2020 5 15)
def committed : Day := date 2020 5 15

/-- § 43.25(b): knowingly induces a child to engage in sexual conduct. -/
def performance : Offense :=
  { mental := .knowing,
    elements := ["induces a child under 18", "the child engages in sexual conduct"] }

def attempted : Offense := { performance with attempt := true }

#rules attempted performance

#claim "Attempted sexual performance of a child is a lesser included offense of the completed one" :
  lesserIncluded attempted performance = true

#claim "The attempt is a third degree felony" :
  CulpabilityAndParties.s15_01d committed .second = some .third

end Cases.C10978145
