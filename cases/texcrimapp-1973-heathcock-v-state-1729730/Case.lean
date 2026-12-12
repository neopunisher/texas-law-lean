import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

namespace Cases.C1729730

#date "the pleas were taken (stand-in; not stated)" (date 1972 1 1)
def pleaDay : Day := date 1972 1 1

def state : PleaState := { askedAboutFear := true, askedAboutPersuasion := false }

#rules state pleaDay

#claim "The pleas could not be received" : mayAcceptPlea state pleaDay = false

#rejected "The inquiry, taken as a whole, was sufficient" : mayAcceptPlea state pleaDay = true

end Cases.C1729730
