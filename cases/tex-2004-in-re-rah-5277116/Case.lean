import TxLaw.Cases.Harness
import TxLaw.Rules.FA.ParentagePresumptionAndLimits
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.FA.ParentagePresumptionAndLimits

/-! The facts of `cases/tex-2004-in-re-rah-5277116/case.md`, formalized. -/

namespace Cases.C5277116

#date "the petition to contest paternity was filed" (date 2001 9 26)

/-- Adjudicated father, the decree signed 26 September 1997. Only the year of
birth (1995) is given. -/
def decree : Status := { birth := date 1995 1 1, recognized := some (.adjudicated, date 1997 9 26) }

/-- The same, dated from the hearing of 27 August 1997 (the court of appeals). -/
def hearing : Status := { birth := date 1995 1 1, recognized := some (.adjudicated, date 1997 8 27) }

/-- Jojola, not a party to the 1997 suit, files on 26 September 2001. -/
def jojola : Proceeding := { who := .otherIndividual, commenced := date 2001 9 26 }

#rules decree jojola

#claim "Timely: filed not later than the fourth anniversary of the decree" :
  verdict decree jojola = some true

#rejected "The petition is untimely under § 160.609(b)" :
  verdict decree jojola = some false

#claim "Dated from the 27 August 1997 hearing, the petition would be late" :
  verdict hearing jojola = some false

end Cases.C5277116
