import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

namespace Cases.C1729396

#date "the plea was taken" (date 1972 9 15)
def pleaDay : Day := date 1972 9 15
def decided : Day := date 1973 5 16

def context : PleaContext := { charge := .felony }
def complaint : Complaint := { item := .range, delivery := .inaccurate }
def state : PleaState := { askedAboutFear := false, askedAboutPersuasion := false }

#rules context complaint pleaDay
#rules state pleaDay

#claim "The wrong range of punishment is reversible error" :
  review context complaint pleaDay decided = .reversible

#claim "With no inquiry on fear or persuasion the plea could not be received" :
  mayAcceptPlea state pleaDay = false

#rejected "The conviction stands" :
  (review context complaint pleaDay decided).upheld = some true

end Cases.C1729396
