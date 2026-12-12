import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2002-lubbock-county-v-trammels-bail-bonds-1768247/case.md`,
formalized. -/

namespace Cases.C1768247

#date "a bond charge was paid (the court's boundary day)" (date 1992 3 11)

/-- A claim to refund one charge, accruing on the day it was paid. -/
def paid (d : CP.CivilLimitations.Date) : CP.CivilLimitations.Facts :=
  { claim := { action := .takingOrDetaining }, start := d }

def paidBefore : CP.CivilLimitations.Facts := paid ⟨1992, 3, 10⟩
def paidOnLine : CP.CivilLimitations.Facts := paid ⟨1992, 3, 11⟩
def paidEarlier : CP.CivilLimitations.Facts := paid ⟨1991, 1, 1⟩

/-- Gomez and Allstate intervened. -/
def joined : CP.CivilLimitations.Date := ⟨1994, 3, 11⟩

#rules paidBefore

#claim "§ 16.003(a) gives two years for the taking of personal property" :
  CP.CivilLimitations.period paidBefore.claim = some { years := 2, clock := .accrual }

#claim "A charge paid before 11 March 1992 is barred" :
  (CP.CivilLimitations.lastDay paidBefore).map (fun d => decide (d < joined)) = some true

#claim "A charge paid on 11 March 1992 is not barred" :
  (CP.CivilLimitations.lastDay paidOnLine).map (fun d => decide (joined ≤ d)) = some true

#rejected "REVERSED (court of appeals): a charge paid 1 January 1991 is still open" :
  (CP.CivilLimitations.lastDay paidEarlier).map (fun d => decide (joined ≤ d)) = some true

end Cases.C1768247
