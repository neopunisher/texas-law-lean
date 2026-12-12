import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1967-bruce-v-state-1672026/case.md`, formalized. -/

namespace Cases.C1672026

#date "the plea was taken (stand-in)" (date 1966 6 1)
def pleaded : Day := date 1966 6 1

/-- Felony theft reduced to misdemeanor theft; plea of guilty, jury waived. -/
def waiver : Waiver := { charge := .misdemeanor, pleadingGuilty := true }

#rules waiver pleaded

#claim "Art. 1.13 did not have to be complied with after the reduction to a misdemeanor" :
  s113Reaches waiver pleaded = false

/-- No transcript of evidence came up with the record. -/
def conviction : Conviction := { waiver := waiver, elements := ["theft"], evidence := [] }

#claim "Punishment could be assessed with or without evidence: art. 1.15 asks for none" :
  evidenceSatisfied conviction pleaded = true

#claim "The ground urged does not present error: judgment affirmed" :
  waiverReversed { waiver := waiver } pleaded (date 1967 10 25) = false

end Cases.C1672026
