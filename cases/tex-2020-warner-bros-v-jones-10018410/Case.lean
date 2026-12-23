import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2020-warner-bros-v-jones-10018410/case.md`, formalized. -/

namespace Cases.C10018410

open TxLaw.Rules.CP.CivilLimitations

#date "the story was published" (date 2014 6 18)

def defamation : Facts := { claim := { action := .libel }, start := date 2014 6 18 }

/-- Jones's lawyer contacted TMZ the day the story appeared. -/
def requested : Day := date 2014 6 18

#rules defamation

#claim "The limitations period for the defamation claim is one year (§ 16.002(a))" :
  period defamation.claim = some { years := 1, clock := .accrual }

#claim "The request was made within the limitations period, so it was timely" :
  (lastDay defamation).map (fun d => decide (requested ≤ d)) = some true

end Cases.C10018410
