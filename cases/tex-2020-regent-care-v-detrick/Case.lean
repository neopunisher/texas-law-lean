import TxLaw.Cases.Harness
import TxLaw.Rules.CP.ProportionateResponsibility
import TxLaw.Rules.CP.HealthCareLiabilityCaps
open TxLaw.Rules TxLaw.Cases

/-! Regent Care of San Antonio, L.P. v. Detrick, 610 S.W.3d 1 (Tex. 2020),
No. 19-0117. The facts of `case.md`, formalized. -/

namespace Cases.RegentCareVDetrick

-- A health care liability claim under ch. 74 (filed after 1 Sept 2003); the
-- filing date is not stated; 1 January 2014 is assumed.
#date "the suit was filed (not stated; assumed)" (date 2014 1 1)

/-! ### Settlement credit and joint liability (ch. 33) -/

/-- Regent Care, the nursing facility: 55%. -/
def regentCare : CP.ProportionateResponsibility.Defendant := { pct := 55 }

/-- The settling defendants (two doctors, their practices, Mobilex, Dr. Wagner)
together: $1,850,000; the jury found each negligent, and the remaining 45% of
responsibility is theirs (individual shares not stated). -/
def settlors : CP.ProportionateResponsibility.Settling := { pct := 45, amount := 1_850_000_00 }

/-- Jury: economic $3,635,000 ($3,000,000 future medical, $390,000 past medical,
$245,000 household services); noneconomic $10,250,000. Regent Care elected the
dollar-for-dollar credit. -/
def hcl : CP.ProportionateResponsibility.Case :=
  { damages := 13_885_000_00, claimant := 0, defendants := [regentCare],
    settling := [settlors], healthCareClaim := true, elections := [.c1] }

#rules hcl regentCare

#claim "Regent Care elected the dollar-for-dollar credit, § 33.012(c)(1)" :
  CP.ProportionateResponsibility.s012d hcl = .c1

#claim "Regent Care (55%) is jointly and severally liable; § 33.013(a)'s limit does not apply" :
  CP.ProportionateResponsibility.s013b1 regentCare = true

#claim "Detrick's recovery after the credit: $3,149,371 economic + $8,937,004 noneconomic = $12,086,375" :
  CP.ProportionateResponsibility.s012 hcl = 12_086_375_00

/-! ### The noneconomic cap (§ 74.301) -/

/-- Judgment against one health care institution: noneconomic damages capped at
$250,000. -/
def judgment : CP.HealthCareLiabilityCaps.Noneconomic := { institutions := [250_000_00] }
/-- The noneconomic damages left after the credit, before the cap. -/
def uncapped : CP.HealthCareLiabilityCaps.Noneconomic := { institutions := [8_937_004_00] }

#rules judgment
#rules uncapped

#claim "Judgment: $250,000 noneconomic damages against Regent Care is within § 74.301" :
  CP.HealthCareLiabilityCaps.S301.within judgment = true

#claim "The $8,937,004 of noneconomic damages left after the credit had to be capped" :
  CP.HealthCareLiabilityCaps.S301.within uncapped = false

end Cases.RegentCareVDetrick
