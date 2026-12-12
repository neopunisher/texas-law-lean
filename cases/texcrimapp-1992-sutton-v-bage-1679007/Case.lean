import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1992-sutton-v-bage-1679007/case.md`, formalized. -/

namespace Cases.C1679007

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the order quashing the indictment was signed" (date 1990 11 16)
def signed : Day := date 1990 11 16

def quashed : Order := { kind := .dismissesCharge }

def notice : Notice := { filed := date 1990 12 4 }

#rules quashed notice signed

#claim "The State's notice of appeal was not timely" : timely signed notice = false

#claim "The State could not maintain the appeal" : mayAppeal signed quashed notice = false

end Cases.C1679007
