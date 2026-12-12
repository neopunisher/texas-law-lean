import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

namespace Cases.C1741415

#date "the plea was taken (between January and June 1966)" (date 1966 3 1)
def pleaDay : Day := date 1966 3 1
def decided : Day := date 1967 6 7

def context : PleaContext := { charge := .capitalDeathSought }
def complaint : Complaint := { item := .range, delivery := .omitted }

#rules context complaint pleaDay

#claim "Accepting the plea without stating the punishment is reversible error" :
  review context complaint pleaDay decided = .reversible

#rejected "The judgment reciting an admonishment stands" :
  (review context complaint pleaDay decided).upheld = some true

end Cases.C1741415
