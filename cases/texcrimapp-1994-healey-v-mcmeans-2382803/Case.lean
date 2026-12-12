import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1994-healey-v-mcmeans-2382803/case.md`, formalized. -/

namespace Cases.C2382803

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the subpoenas were quashed" (date 1993 7 9)
def quashedOn : Day := date 1993 7 9

def quashedSubpoenas : Order := { kind := .otherRuling }

def wouldBeNotice : Notice := { filed := date 1993 7 16 }

#rules quashedSubpoenas wouldBeNotice quashedOn

#claim "The State could not appeal the orders quashing the newsmen's subpoenas" :
  mayAppeal quashedOn quashedSubpoenas wouldBeNotice = false

end Cases.C2382803
