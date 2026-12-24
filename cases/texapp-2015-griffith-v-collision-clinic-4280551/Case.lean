import TxLaw.Cases.Harness
import TxLaw.Rules.LG.PublicPurchasingThresholds

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.LG.PublicPurchasingThresholds

/-! *Griffith v. Collision Clinic* (2015); see `case.md`. -/

namespace Cases.C4280551

#date "the wrecker contracts were made" (date 2014 6 1)

def wrecker : MuniPurchase :=
  { expenditure := 0, made := date 2014 6 1, method := .proposals }

#rules wrecker

#claim "§ 252.021(a) does not require a competitive method" :
  s252_021a wrecker = false

#claim "The contracts do not fail § 252.021" :
  complies252_021 wrecker = true

#rejected "Collision Clinic: using bidding-like steps brought the contracts under the statute" :
  s252_021a wrecker = true

end Cases.C4280551
