import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1936-daniel-v-tyrrell-garth-4188970/case.md`, formalized. -/

namespace Cases.C4188970

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the Act conferring the power took effect" (date 1929 2 27)

/-- The district court to which § 3 of the Act gave the power. -/
def actor : Branch := .judicial

/-- "fixing such rates as may be proper": rate-making, a legislative power. -/
def fixRates : Power := .makeLaw

/-- Judging whether the Board's rate order is unjust or illegal. -/
def reviewRates : Power := .decideCases

#rules actor fixRates false

#claim "Letting the district court fix title insurance rates violates art. II, § 1" :
  usurps actor fixRates false = true

#claim "A court may review the Board's rates without exercising another department's power" :
  usurps actor reviewRates false = false

end Cases.C4188970
