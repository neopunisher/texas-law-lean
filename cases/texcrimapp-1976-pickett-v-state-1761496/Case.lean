import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1976-pickett-v-state-1761496/case.md`, formalized. -/

namespace Cases.C1761496

#date "the alleged violation of probation" (date 1974 2 14)

/-- Burglary of a building, § 30.02(a)(1). -/
def burglary : Offense :=
  { mental := .knowing, victim := "owner of the building",
    elements := ["entry of a building without the owner's effective consent",
                 "intent to commit a felony or theft"] }

/-- What the motion to revoke alleged: an attempt at it. -/
def attemptedBurglary : Offense := { burglary with attempt := true }

#rules burglary attemptedBurglary

#claim "Burglary is not a lesser included offense of the attempted burglary alleged" :
  lesserIncluded burglary attemptedBurglary = false

end Cases.C1761496
