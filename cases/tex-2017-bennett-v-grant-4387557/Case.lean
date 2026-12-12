import TxLaw.Cases.Harness
import TxLaw.Rules.CP.ExemplaryDamagesCap
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.ExemplaryDamagesCap

/-! The facts of `cases/tex-2017-bennett-v-grant-4387557/case.md`, formalized. -/

namespace Cases.C4387557

#date "the indictment was procured (date not in the opinion; stand-in)" (date 2004 1 1)

/-- Grant's claim: $5,703 attorney fees (economic) and $5,000 mental anguish,
conduct under § 32.46 at state jail grade, committed intentionally. -/
def prosecution : Claim :=
  { findings := { economic := 5_703_00, noneconomic := 5_000_00 },
    conduct := some { item := .c11, grade := .stateJail, mental := .intentional } }

/-- The same conduct graded as a misdemeanor (a pecuniary interest under $2,500). -/
def asMisdemeanor : Claim :=
  { prosecution with
    conduct := some { item := .c11, grade := .classA, mental := .intentional } }

#rules prosecution

#claim "The cap does not apply to the $512,109 awards" :
  limit prosecution = none ∧ withinLimit prosecution 512_109_00 = true

#rejected "Petitioners: the statutory cap applies" : applies prosecution = true

-- Not a holding: the exception turns on the § 32.46 grade being a felony.
#claim "At a misdemeanor grade the cap would be $200,000" :
  limit asMisdemeanor = some 200_000_00

end Cases.C4387557
