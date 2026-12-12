import TxLaw.Cases.Harness
import TxLaw.Precedent.BankruptcyExemption
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2026-canada-v-sherman/case.md`, formalized. -/

namespace Cases.CanadaVSherman

open TxLaw.Rules.BO.ChargingOrder TxLaw.Precedent.BankruptcyExemption
open TxLaw.Rules.PR

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-canada-v-sherman", kind := .decision
    cite := "Canada v. Sherman, No. 26-0127 (Tex. Dec. 4, 2026)"
    supplies := "Bus. Orgs. Code § 101.112 is not an exemption law: an LLC membership interest is not exempt property in a federal bankruptcy proceeding under it."
    source := "data/raw/scotx/2026-12-04/txt/260127.txt"
    words := "An LLC membership interest is not exempt property in a federal bankruptcy proceeding under Section 101.112."
    restsOn := ["BO-101.106", "BO-101.112", "PR-42.001", "PR-42.002", "USC-11-541a1",
      "USC-11-522b", "379_BR_670", "672_SW3d_830"]
    alsoRelies := ["Tex. Const. art. V, § 3-c(a)", "Tex. Bus. Orgs. Code § 1.002(54)",
      "Tex. Civ. Prac. & Rem. Code § 31.002",
      "Pajooh v. Royal W. Invs. LLC, 518 S.W.3d 557 (Tex. App.—Houston [1st Dist.] 2017, no pet.)",
      "Reed v. City of Arlington, 650 F.3d 571 (5th Cir. 2011)"] }

#date "the Chapter 7 petition (filed 2023)" (date 2023 6 1)

/-- The 70% membership interest in DAD Drilling: personal property (§ 101.106(a))
that no paragraph of Prop. Code § 42.002(a) names. Its value is not stated and
does not matter here. -/
def interestItem : PersonalPropertyExemption.Item := { kind := .other, fmv := 0 }

/-- Whether §§ 42.001–42.002 would keep it from seizure, even if designated. -/
def chapter42Keeps : Bool := PersonalPropertyExemption.protects {} interestItem true

/-- Canada's claim in the bankruptcy: Texas exemptions. -/
def canadasClaim : Claim :=
  { interestAtCommencement := true, scheme := .domicileState,
    stateExempts := TxLaw.Rules.BO.ChargingOrder.exempt chapter42Keeps }

#rules canadasClaim

#claim "Property Code chapter 42 does not list an LLC membership interest" :
  PersonalPropertyExemption.s002a interestItem.kind = false ∧ chapter42Keeps = false

#claim "The interest is in the estate and is not exempt" :
  inEstate canadasClaim = true ∧ withdrawn canadasClaim = false ∧
    availableToTrustee canadasClaim = true

#rejected "Canada: the exclusivity of the charging order makes the interest exempt, taking it out of the estate" :
  withdrawn canadasClaim = true

#claim "A judgment creditor may have a charging order, not turnover of the interest" :
  permits .judgmentCreditor .chargingOrder = some true ∧
    permits .judgmentCreditor .turnoverOrSale = some false

#claim "The section says nothing of what a bankruptcy trustee may do" :
  permits .bankruptcyTrustee .turnoverOrSale = none

end Cases.CanadaVSherman
