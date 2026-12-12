import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1992-state-v-boseman-1766556/case.md`, formalized. -/

namespace Cases.C1766556

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the complaints were dismissed" (date 1989 10 13)
def dismissed : Day := date 1989 10 13

def order : Order := { kind := .dismissesCharge }

def asFiled : Notice := { filed := date 1989 10 18, signer := .otherLawyer }

def ratified : Notice := { filed := date 1989 11 13, signer := .expresslyAuthorized }

#rules order asFiled dismissed

#claim "The assistant city attorney's notice did not make the State's appeal" :
  mayAppeal dismissed order asFiled = false

#claim "Authorization on 13 November came after the time to appeal had run" :
  timely dismissed ratified = false ∧ mayAppeal dismissed order ratified = false

#rejected "Court of appeals: the State timely and properly filed its appeal" :
  mayAppeal dismissed order asFiled = true

end Cases.C1766556
