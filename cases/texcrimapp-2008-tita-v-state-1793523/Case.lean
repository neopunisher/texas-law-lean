import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR

/-! The facts of `cases/texcrimapp-2008-tita-v-state-1793523/case.md`, formalized. -/

namespace Cases.C1793523

/- The last day of the alleged scheme: limitations for aggregated theft runs
from the last theft (Graves v. State, as the opinion's footnote 1 states). -/
#date "the alleged scheme of thefts ended" (date 2000 10 31)

/-- Aggregated theft of more than $200,000. No fiduciary or public-servant fact
is stated. -/
def theft : CriminalLimitations.Facts := { kind := .theft, grade := .first }

/-- The indictment of 3 July 2006 read on its face: it pleaded no tolling fact,
so no days of absence or pendency are counted. -/
def onItsFace : CriminalLimitations.Dates :=
  { committed := date 2000 10 31, presented := date 2006 7 3 }

#rules theft onItsFace (CriminalLimitations.periodOf theft)

#claim "Aggregated theft carries the five-year period of art. 12.01(4)(A)" :
  CriminalLimitations.periodOf theft = .fromCommission 5

#claim "On its face, the 3 July 2006 indictment shows a prosecution barred by limitations" :
  CriminalLimitations.timely (CriminalLimitations.periodOf theft) onItsFace = false

#rejected "The motion to dismiss was rightly denied: the indictment as pleaded survives a limitations challenge" :
  CriminalLimitations.timely (CriminalLimitations.periodOf theft) onItsFace = true

end Cases.C1793523
