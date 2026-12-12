import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

namespace Cases.C1752288

#date "the plea was taken (stand-in; not stated)" (date 1971 1 1)
def pleaDay : Day := date 1971 1 1

/-- The reporter's notes: a question on force and fright, none on persuasion or
hope of pardon. -/
def state : PleaState := { askedAboutFear := true, askedAboutPersuasion := false }

#rules state pleaDay

#claim "The plea could not be received" : mayAcceptPlea state pleaDay = false

#rejected "The judgment's recital suffices and the plea was properly accepted" :
  mayAcceptPlea state pleaDay = true

end Cases.C1752288
