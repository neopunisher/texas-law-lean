import TxLaw.Cases.Harness
import TxLaw.Rules.HS.ControlledSubstanceDelivery
open TxLaw.Rules TxLaw.Cases

/-! Parker v. State, PD-0388-21 (Tex. Crim. App. July 27, 2022). See case.md. -/

namespace Cases.ParkerVState

#date "the offense was committed (the package was delivered and searched)" (date 2017 6 9)
def committed : Day := date 2017 6 9

/-- Charged: possession with intent to deliver "four hundred grams or more" of
psilocybin, a Penalty Group 2 substance; 400 g stands for the band. -/
def charged : HS.ControlledSubstanceDelivery.Facts :=
  { group := .pg2, conduct := .possessWithIntent, weight := 400_000, childPresent := false }

/-- Pleaded to the reduced charge of "between one and four grams"; 1 g stands
for the band. -/
def pleaded : HS.ControlledSubstanceDelivery.Facts := { charged with weight := 1_000 }

#rules charged committed
#rules pleaded committed

#claim "The charge (400 g or more) is under § 481.113(e)" :
  HS.ControlledSubstanceDelivery.subOn committed charged.group charged.weight = some .e

#claim "The reduced charge (1 to 4 grams) is under § 481.113(c)" :
  HS.ControlledSubstanceDelivery.subOn committed pleaded.group pleaded.weight = some .c

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 481.112–481.114 as in force from 1 September 2011 (version v2011)" :
  HS.ControlledSubstanceDelivery.versionOn committed = some .v2011

end Cases.ParkerVState
