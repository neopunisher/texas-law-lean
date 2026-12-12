import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

namespace Cases.C2412295

#date "the plea was taken (stand-in; not stated)" (date 1967 1 1)
def pleaDay : Day := date 1967 1 1
def decided : Day := date 1968 2 21

def context : PleaContext := { charge := .felony }
def complaint : Complaint := { item := .range, delivery := .omitted }

#rules context complaint pleaDay

#claim "Accepting the plea without stating the punishment is reversible error" :
  review context complaint pleaDay decided = .reversible

#rejected "The conviction stands" :
  (review context complaint pleaDay decided).upheld = some true

end Cases.C2412295
