import TxLaw.Cases.Harness
import TxLaw.Precedent.TaxpayerStanding
import TxLaw.Precedent.ContractVoidness
import TxLaw.Rules.GV.PrevailingWage
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.GV.PrevailingWage
open TxLaw.Precedent

/-! The facts of `cases/tex-2026-clark-v-rodriguez/case.md`, formalized. -/

namespace Cases.ClarkVRodriguez

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-clark-v-rodriguez", kind := .decision
    cite := "Clark v. Rodriguez, No. 25-0182 (Tex. Dec. 4, 2026)"
    supplies := "Members who allege only that a district set prevailing wage rates by the wrong procedure, affecting no wage and no spending, have neither individual nor taxpayer standing; chapter 2258 does not void the contracts for that defect."
    source := "data/raw/scotx/2026-12-04/txt/250182.txt"
    words := "We hold that the members lack standing to bring this suit because they alleged neither a personal injury nor an illegal expenditure."
    restsOn := ["GV-2258.021", "GV-2258.022", "740_SW3d_463", "372_SW3d_134", "646_SW3d_318",
      "653_SW3d_191", "739_SW3d_825"]
    alsoRelies := ["Heckman v. Williamson County, 369 S.W.3d 137 (Tex. 2012)",
      "Osborne v. Keith, 177 S.W.2d 198 (Tex. 1944)",
      "Tex. Dep't of State Health Servs. v. Sky Mktg. Corp., 733 S.W.3d 689 (Tex. 2026)"] }

#date "the decision (the opinion does not date the contracts or the suit)" (date 2026 12 4)

/-- A member as pleaded: only one who "may be employed" on the District's work,
not alleged to be or imminently to be employed there at lower wages. -/
def member : Worker := { employedByContractor := false }

/-- The member's injury is whatever underpayment the wage right could give;
traceability and redressability are assumed for him. -/
def memberShowing : Standing.Showing :=
  { concreteParticularized := s021_underpaid member
    actual := s021_underpaid member
    traceable := true
    redressable := true }

/-- Bond money is spent on school improvements; the illegality alleged is in
how the rates were determined; the members concede the budget was fixed and the
determination added nothing. -/
def challenge : TaxpayerStanding.Challenge :=
  { taxpayer := true, fundsSpent := true, allegedIllegal := true
    addsExpenditure := false, directedElsewhere := false }

/-- What the members allege about the determination (compliance is disputed and
not decided). -/
def determination : Determination :=
  { localSimilarSurvey := false, usedDavisBacon := false, ratesInCallAndContract := true }

/-- Chapter 2258: no voiding clause, and authority to contract is not
conditioned on the procedure. -/
def chapter2258 : ContractVoidness.Statute := {}

/-- Chapter 2254's § 2254.110, the Court's contrast. -/
def chapter2254 : ContractVoidness.Statute := { saysVoid := true }

#rules member determination

#rules memberShowing challenge

#claim "The members allege no injury-in-fact under the ordinary test" :
  Standing.individual memberShowing = false

#claim "Nor any illegal expenditure that taxpayer standing reaches" :
  TaxpayerStanding.taxpayerStanding challenge = false

#claim "The members lack standing on either route" :
  TaxpayerStanding.standing memberShowing challenge = false

#claim "Failing to follow chapter 2258's method does not void the public works contracts" :
  ContractVoidness.voids chapter2258 = false ∧ ContractVoidness.voids chapter2254 = true

#rejected "Court of appeals (reversed): the members have standing as taxpayers under Jones v. Turner" :
  TaxpayerStanding.taxpayerStanding challenge = true

end Cases.ClarkVRodriguez
