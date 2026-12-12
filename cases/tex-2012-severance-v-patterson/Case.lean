import TxLaw.Cases.Harness
import TxLaw.Rules.NR.OpenBeaches
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2012-severance-v-patterson/case.md`, formalized. -/

namespace Cases.SeveranceVPatterson

open TxLaw.Rules.NR.OpenBeaches

#date "the storm moved the line of vegetation (Hurricane Rita, September 2005)" (date 2005 9 24)
def afterRita : Day := date 2005 9 24

/-- The house and the lot under it on Kennedy Drive after the storm: privately
owned dry beach over which no easement had been established; the easement the
State had (the 1975 judgment) lay over a strip seaward of it. -/
def house : Spot :=
  { position := .dryBeach, established := [],
    provenSeaward := [.prescription, .dedication, .continuousRight],
    change := .avulsive, structureOnIt := true }

/-- The same ground had the line of vegetation arrived by gradual erosion. A
hypothetical the court's holding speaks to. -/
def houseIfEroded : Spot := { house with change := .gradual }

/-- The strip seaward of the house after the storm, now part of the wet beach.
No ground of acquisition is given: the claim tests the State's title alone. -/
def oldStrip : Spot := { position := .wetBeach }

#rules house afterRita

#claim "No rolling easement: after the storm the house is not on a public beach" :
  publicBeachOn afterRita house = some false

#claim "So no suit under § 61.018(a) lies to remove it on the strength of the old easement" :
  removableOn afterRita house = some false

#rejected "The State's position: the house is now on a public beach because the easement moved with the line of vegetation" :
  publicBeachOn afterRita house = some true

#claim "What the case turns on: under a rolling-easement reading the same facts would give the State its result" :
  publicBeachOn afterRita house .rolling = some true

#claim "An easement moves with gradual erosion without being proven again" :
  publicBeachOn afterRita houseIfEroded = some true

#claim "The wet beach is State-owned, so the public's use of it needs no proven easement" :
  publicBeachOn afterRita oldStrip = some true

end Cases.SeveranceVPatterson
