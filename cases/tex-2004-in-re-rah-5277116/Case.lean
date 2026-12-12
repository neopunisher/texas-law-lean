import TxLaw.Cases.Harness
import TxLaw.Rules.FA.ParentagePresumptionAndLimits
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.FA.ParentagePresumptionAndLimits

/-! The facts of `cases/tex-2004-in-re-rah-5277116/case.md`, formalized. -/

namespace Cases.C5277116

#date "the petition to contest paternity was filed" (date 2001 9 26)

/-- Adjudicated father, the decree signed 26 September 1997. Only the year of
birth (1995) is given. -/
def decree : Status := { birth := 1995_01_01, recognized := some (.adjudicated, 1997_09_26) }

/-- The same, dated from the hearing of 27 August 1997 (the court of appeals). -/
def hearing : Status := { birth := 1995_01_01, recognized := some (.adjudicated, 1997_08_27) }

/-- Jojola, not a party to the 1997 suit, files on 26 September 2001. -/
def jojola : Proceeding := { who := .otherIndividual, commenced := 2001_09_26 }

#rules decree jojola

#claim "Timely: filed not later than the fourth anniversary of the decree" :
  verdict decree jojola = some true

#rejected "The petition is untimely under § 160.609(b)" :
  verdict decree jojola = some false

#claim "Dated from the 27 August 1997 hearing, the petition would be late" :
  verdict hearing jojola = some false

end Cases.C5277116
