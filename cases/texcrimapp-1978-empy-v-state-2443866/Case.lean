import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-empy-v-state-2443866/case.md`, formalized. -/

namespace Cases.C2443866

open CR.PleasAndWaivers

#date "the plea of guilty (date not given; assumed)" (date 1976 1 1)

def plea : Day := date 1976 1 1

/-- A plea of guilty to a Class A misdemeanor theft. -/
def misdemeanorPlea : PleaContext := { charge := .misdemeanor }

#rules misdemeanorPlea plea

#claim "No art. 26.13 admonishment had to precede the misdemeanor plea" :
  requiredList misdemeanorPlea plea = []

#claim "Art. 26.13 refers to felonies only" :
  s2613Applies misdemeanorPlea.charge = false

end Cases.C2443866
