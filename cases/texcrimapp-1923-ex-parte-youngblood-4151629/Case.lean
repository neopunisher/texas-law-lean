import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1923-ex-parte-youngblood-4151629/case.md`, formalized. -/

namespace Cases.C4151629

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the committee's contempt judgment was reviewed" (date 1923 5 7)

/-- The committee of legislators that adjudged contempt and ordered jail. -/
def actor : Branch := .legislative

/-- Adjudging a witness guilty of contempt and fixing imprisonment. -/
def power : Power := .decideCases

#rules actor power false

#claim "The committee's contempt judgment violates art. II, § 1" :
  usurps actor power false = true

#claim "A House itself, expressly permitted by art. III, § 15, does not violate art. II, § 1" :
  usurps actor power true = false

#rejected "Habeas denied: the committee may itself imprison for contempt" :
  usurps actor power false = false

end Cases.C4151629
