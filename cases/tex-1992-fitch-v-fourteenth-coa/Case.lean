import TxLaw.Cases.Harness
import TxLaw.Rules.EL.PrimaryFilingFeeAndPetition
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1992-fitch-v-fourteenth-coa/case.md`, formalized. -/

namespace Cases.FitchVFourteenthCoa

#date "the application for the March 1992 primary was filed (deadline 2 Jan 1992)" (date 1992 1 2)

/-- Judge of the 152nd District Court, a judicial district wholly contained in
Harris County (1990 census: 2,818,199). -/
def office : EL.PrimaryFilingFeeAndPetition.Facts :=
  { office := .districtJudge, countyPopulation := 2_818_199,
    districtWhollyInCounty := true, largestCountyInAppealsDistrict := 2_818_199 }

/-- Total vote for governor in Harris County in 1990. Not in the opinion; any
figure of 25,000 or more gives the same minimum (500, the cap). -/
def V : Nat := 600_000

#rules office V

#claim "The office falls within § 172.024(a)(10)" :
  (EL.PrimaryFilingFeeAndPetition.a10 office).isSome = true

#claim "500 signatures would otherwise be required (§ 172.025)" :
  EL.PrimaryFilingFeeAndPetition.required office.office V = 500

#claim "The statutory minimum for the petition in lieu was 750 (500 + 250 under § 172.021(e))" :
  EL.PrimaryFilingFeeAndPetition.requiredInLieu office V = 750

#claim "Fitch's 2,058 signatures were well beyond the statutory minimum" :
  EL.PrimaryFilingFeeAndPetition.requiredInLieu office V ≤ 2_058

end Cases.FitchVFourteenthCoa
