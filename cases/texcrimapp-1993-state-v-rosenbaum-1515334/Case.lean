import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1993-state-v-rosenbaum-1515334/case.md`, formalized. -/

namespace Cases.C1515334

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "part of the indictment was quashed (stand-in)" (date 1991 3 1)
def quashedOn : Day := date 1991 3 1

def order : Order := { kind := .dismissesCharge }

def notice : Notice := { filed := date 1991 3 8, signer := .specialProsecutor }

#rules order notice quashedOn

#claim "The special prosecutor, as prosecuting attorney, made an appeal the State could maintain" :
  madeByProsecutor notice = true ∧ mayAppeal quashedOn order notice = true

#rejected "Court of appeals: no jurisdiction without the district attorney's authorization" :
  mayAppeal quashedOn order notice = false

end Cases.C1515334
