import TxLaw.Cases.Harness
import TxLaw.Rules.CP.SupersedeasSecurityCap
open TxLaw.Rules TxLaw.Cases

/-! In re Kay (Tex. 2025), No. 24-0149. The facts of `case.md`, formalized. -/

namespace Cases.InReKay

-- The supersedeas order's date is not stated; it followed a 2022 appraisal and
-- the 2023 rule amendments, so 1 December 2023 is assumed.
#date "the supersedeas order (not stated; assumed)" (date 2023 12 1)

/-- "roughly $54 million in actual damages"; interest and costs not stated. -/
def judgment : CP.SupersedeasSecurityCap.Judgment := { compensatory := 54_000_000_00 }

/-- The trial court found Kay's net worth $147 million; it denied his request to
lower the amount for substantial hardship, which he then abandoned. -/
def kay : CP.SupersedeasSecurityCap.Debtor := { netWorth := 147_000_000_00, harmless := none }

/-- Kay's own affidavit: net worth $754,373. -/
def kayAsSworn : CP.SupersedeasSecurityCap.Debtor := { netWorth := 754_373_00 }

#rules judgment kay

#claim "Trial court (net worth undisturbed): $25 million bond or deposit" :
  CP.SupersedeasSecurityCap.security judgment kay = some 25_000_000_00

#claim "Kay deposited half of his asserted net worth" :
  CP.SupersedeasSecurityCap.b1 kayAsSworn = 377_186_50

#claim "A debtor worth $147 million is outside § 52.007 (net worth under $10 million)" :
  CP.SupersedeasSecurityCap.s52_007a kay = false

end Cases.InReKay
