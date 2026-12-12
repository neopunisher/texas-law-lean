import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-2022-rios-v-state-9329153/case.md`, formalized. -/

namespace Cases.C9329153

#date "the bench trial began" (date 2019 2 28)
def tried : Day := date 2019 2 28

/-- No written waiver, nothing said in open court. -/
def waiver : Waiver :=
  { charge := .felony, pleadingGuilty := false, inWriting := false, inOpenCourt := false }

def appeal : WaiverAppeal := { waiver := waiver, saidInCourt := false }

#rules waiver tried

#claim "Art. 1.13(a) was violated" : validWaiver waiver tried = false

#claim "Reversed for a new trial: no express waiver, structural error" :
  waiverReversed appeal tried (date 2022 12 7) = true

#rejected "Court of appeals: the art. 1.13 error was harmless and the conviction stands" :
  waiverReversed appeal tried (date 2022 12 7) = false

end Cases.C9329153
