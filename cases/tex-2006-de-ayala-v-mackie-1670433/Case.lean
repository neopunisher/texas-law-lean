import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2006-de-ayala-v-mackie-1670433/case.md`, formalized. -/

namespace Cases.C1670433

#date "the suit was filed" (date 2000 8 3)

def filed : Day := date 2000 8 3
/-- Stand-in: the signing day is not stated. -/
def signed : Day := date 2002 6 1

/-- The order refusing to remove the executor. -/
def order (d : Day) : Order :=
  { signed := d, actionFiled := filed, court := .county,
    motion := .removeExecutor, outcome := .denied }

/-- A permissive appeal of that order, with everything but the date assumed in
favour of allowing it. -/
def permissive (f : Day) : Permissive :=
  { signed := signed, actionFiled := f, court := .district, writtenPermission := true,
    allPartiesAgree := true, questionOfLaw := true, controlsTheCase := true,
    courtsDisagree := true, couldAdvanceEnd := true }

#rules (order signed)
#rules (permissive filed)

#claim "The refusal to remove the executor was not appealable by right" :
  appealableByRight (order signed) = false

#claim "No permissive appeal in a suit filed before September 1, 2001" :
  d_mayBePermitted (permissive filed) = false

end Cases.C1670433
