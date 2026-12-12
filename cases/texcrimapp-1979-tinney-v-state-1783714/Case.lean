import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1979-tinney-v-state-1783714/case.md`, formalized. -/

namespace Cases.C1783714

def trialDay : Day := date 1977 6 1
#date "the trial (assumed; not in the opinion)" trialDay

/-- No written election, no sworn motion for community supervision. -/
def tinney : Election := {}

#rules tinney

#claim "Affirmed: with no written election the judge assesses punishment" :
  juryAssesses tinney = false

#rejected "Appellant: the jury had to decide the prior-conviction allegations" :
  juryAssesses tinney = true

end Cases.C1783714
