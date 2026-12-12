import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

namespace Cases.C2407038

#date "the plea was taken (stand-in; not stated)" (date 1973 1 1)
def pleaDay : Day := date 1973 1 1

def state : PleaState := { askedAboutFear := false, askedAboutPersuasion := true }

#rules state pleaDay

#claim "The plea could not be received" : mayAcceptPlea state pleaDay = false

#rejected "The questions asked were sufficient" : mayAcceptPlea state pleaDay = true

end Cases.C2407038
