import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1888-city-of-terrell-v-dessaint-5080257/case.md`, formalized. -/

namespace Cases.C5080257

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the note was executed" (date 1885 5 13)
def executed : Day := date 1885 5 13

/-- The city's $1,000 note of 13 May 1885, due two years after date, "payable
out of the tax of of one per cent, collected annually for general purposes". It
is not payable out of the year's revenues, and no provision for interest or a
sinking fund is mentioned. -/
def note : Obligation :=
  { principal := 1_000_00, payableFromCurrentRevenue := false,
    interestProvided := false, yearlySinkingFund := 0 }

#rules note executed

#claim "The city exceeded its powers: the two-year note is not a valid obligation" :
  obligationValid executed note = false

#rejected "The trial court: the note was created in accordance with law" :
  obligationValid executed note = true

end Cases.C5080257
