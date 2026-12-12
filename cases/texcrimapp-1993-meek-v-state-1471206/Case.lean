import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1993-meek-v-state-1471206/case.md`, formalized. -/

namespace Cases.C1471206

#date "the trial was held (stand-in)" (date 1990 6 1)
def tried : Day := date 1990 6 1

/-- Felony, plea of not guilty, no written waiver by the defendant. -/
def waiver : Waiver := { charge := .felony, pleadingGuilty := false, inWriting := false }

def appeal : WaiverAppeal := { waiver := waiver, saidInCourt := false }

#rules waiver tried

#claim "The waiver did not comply with art. 1.13" : validWaiver waiver tried = false

#claim "Reversed: no written waiver, and no harm analysis" :
  waiverReversed appeal tried (date 1993 4 7) = true

#rejected "Court of appeals: the recital stands and the conviction is affirmed" :
  waiverReversed appeal tried (date 1993 4 7) = false

end Cases.C1471206
