import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1927-beaumont-v-fall-4160155/case.md`, formalized. -/

namespace Cases.C4160155

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "Beaumont adopted its home rule charter (1919; month and day assumed)" (date 1919 7 1)

/-- A four-year limit on suits for city taxes, against a general statute that
lets no delinquent taxpayer rely on any limitation. -/
def taxLimitation : Ordinance :=
  { cannotObeyBoth := true, statuteOnSameSubject := true }

#rules taxLimitation

#claim "The home rule charter's limitation on city tax suits is invalid" :
  ordinanceValid taxLimitation = false

#rejected "The city's limitation provision is valid and bars the old taxes" :
  ordinanceValid taxLimitation = true

end Cases.C4160155
