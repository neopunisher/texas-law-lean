import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1984-holmes-v-denson-2367218/case.md`, formalized. -/

namespace Cases.C2367218

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the dismissal orders were signed" (date 1983 10 26)
def first : Day := date 1983 10 26
def second : Day := date 1983 11 2

def dismissal : Order := { kind := .dismissesCharge }

def wouldBeNotice : Notice := { filed := date 1983 10 30 }
def wouldBeNotice2 : Notice := { filed := date 1983 11 6 }

#rules dismissal wouldBeNotice first

#claim "The State could not appeal the dismissal of 26 October 1983" :
  mayAppeal first dismissal wouldBeNotice = false

#claim "The State could not appeal the dismissal of 2 November 1983" :
  mayAppeal second dismissal wouldBeNotice2 = false

end Cases.C2367218
