import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1724197

#date "the plea of guilty was taken" (date 1979 11 29)
def pleaDay : Day := date 1979 11 29
def decidedDay : Day := date 1981 4 8

def context : PleaContext := { charge := .misdemeanor }

def complaint : Complaint := { item := .range, delivery := .omitted }

def waiver : Waiver := { charge := .misdemeanor, pleadingGuilty := true, inWriting := true }

#rules context complaint pleaDay decidedDay
#rules waiver pleaDay

#claim "No admonishment on the range of punishment was owed on a misdemeanor plea" :
  required context pleaDay .range = false

#claim "The failure to explain the range was not error" :
  review context complaint pleaDay decidedDay = .noError

#rejected "Appellant: the court had to admonish him of the range before taking the plea" :
  required context pleaDay .range = true

#claim "The jury waiver complaint gives no ground for reversal" :
  waiverReversed { waiver := waiver, saidInCourt := false } pleaDay decidedDay = false

end Cases.C1724197
