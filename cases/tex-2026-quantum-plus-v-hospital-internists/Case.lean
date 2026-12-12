import TxLaw.Cases.Harness
import TxLaw.Precedent.LostProfits
import TxLaw.Precedent.CorporateControl
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2026-quantum-plus-v-hospital-internists/case.md`,
formalized. -/

namespace Cases.QuantumPlusVHospitalInternists

open TxLaw.Precedent.LostProfits TxLaw.Precedent.CorporateControl

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-quantum-plus-v-hospital-internists", kind := .decision
    cite := "Quantum Plus, LLC v. Hosp. Internists of Austin, P.A., No. 25-0579 (Tex. Dec. 4, 2026)"
    supplies := "A contract either side may end without cause on notice cannot support lost profits for the time after the notice period."
    source := "data/raw/scotx/2026-12-04/txt/250579.txt"
    words := "We hold that there can be no reasonable certainty of lost profits flowing from such a contract after the notice period, which means that lost profits after the notice period are not a permissible remedy for breach of such a contract."
    restsOn := ["520_SW3d_848", "638_SW3d_179", "714_SW3d_536"]
    alsoRelies := ["Pura-Flo Corp. v. Clanton, 635 S.W.3d 637 (Tex. 2021)",
      "Pura-Flo Corp. v. Clanton, 609 S.W.3d 320 (Tex. App.—Houston [14th Dist.] 2020) (Frost, C.J., dissenting)",
      "Renaissance Med. Found. v. Lugo, 719 S.W.3d 505 (Tex. 2025)",
      "Tex. Occ. Code § 151.002(a)(13)"] }

#date "the notice of termination" (date 2018 2 8)

/-- Either party may end the agreement without cause on 120 days' notice; the
2016 amendment removed the penalty; Hospital Internists gave notice on
8 February 2018. -/
def agreement : Termination :=
  { eitherWithoutCause := true, penalty := false, noticeDays := 120,
    noticeGiven := some (day 2018 2 8) }

#rules agreement

/-- The § 24 proof, taken at its best. The Court assumes only the amount ("even
if we were to assume" the expert's figure); `factCertain` stands for the best
the other evidence could show, leaving the notice clause to decide. -/
def bestProof : Proof := { factCertain := true, amountCertain := true }

/-- The $4,517,623 claimed: from termination to the end of the renewal year. -/
def claimedFrom : Nat := day 2018 6 8
def claimedTo : Nat := day 2019 2 1

#claim "The relationship ended on 8 June 2018, 120 days after the notice" :
  cutoff agreement = some (day 2018 6 8)

#claim "No lost profits for the period after the notice period, however good the proof of amount" :
  openDays agreement claimedFrom claimedTo = 0 ∧
    recoverable agreement bestProof claimedFrom claimedTo = false

#rejected "Court of appeals (reversed): the § 24 lost profits were proved with reasonable certainty" :
  recoverable agreement bestProof claimedFrom claimedTo = true

#claim "Losses while the relationship was still in effect could have been sought" :
  recoverable agreement bestProof (day 2018 2 8) (day 2018 6 8) = true

/-- The jury charge's definition. -/
def charge : Instruction := inAnyWay

#claim "A charge making any direction or control a violation is deficient" :
  deficient charge = true

#rejected "Court of appeals (disapproved, as guidance): the instruction was not erroneous" :
  deficient charge = false

/-- The claims in the trial court's judgment that could carry fees: § 24, if it
stands; § 8, on which no judgment was rendered; conspiracy, which carries none. -/
def feeClaims : List Bool :=
  [recoverable agreement bestProof claimedFrom claimedTo, false, false]

#claim "With § 24 gone, the judgment holds nothing to support the fee award" :
  feePredicate feeClaims = false

end Cases.QuantumPlusVHospitalInternists
