import TxLaw.Cases.Harness
import TxLaw.Rules.IN.InsurancePromptPayment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2021-hinojos-v-state-farm-lloyds/case.md`, formalized. -/

namespace Cases.HinojosVStateFarmLloyds

#date "the claim was reported (3 June 2013)" (date 2013 6 3)

/-- Real weekdays (`weekday`, Monday 0). No holiday falls
in the stretches that matter. -/
def wk (d : Nat) : Bool := decide (weekday d < 5)
def cal : IN.InsurancePromptPayment.Calendar := ⟨wk, wk, fun _ h => h⟩

/-- Hinojos's wind-and-hail claim. "Paid" is the day the amount owed was paid
in full: the appraisal payment, about two and a half years after the claim
(exact date not given; 1 December 2015 is used). -/
def claim : IN.InsurancePromptPayment.Claim :=
  { noticeOfClaim := day 2013 6 3,
    investigationBegun := some (day 2013 6 12),
    allItemsReceived := day 2013 8 7,
    decision := some (day 2013 8 7),
    accepted := true,
    paid := some (day 2015 12 1),
    liableForClaim := true }

/-- The court of appeals' view: the claim counts as paid by the partial
payment of $1,995.11 enclosed with the 7 August 2013 letter. -/
def claimCoa : IN.InsurancePromptPayment.Claim := { claim with paid := some (day 2013 8 7) }

#rules claim cal IN.InsurancePromptPayment.OtherStatutes.thisSubchapterCounts

#claim "State Farm did not pay the amount that must be paid on the claim before the statutory deadline (§ 542.057)" :
  IN.InsurancePromptPayment.s057 cal claim = false

#claim "State Farm delayed payment past the deadline of § 542.058(a)" :
  IN.InsurancePromptPayment.s058 .thisSubchapterCounts cal claim = false

#rejected "Court of appeals (reversed): State Farm made a payment within the sixty-day limit and did not violate Chapter 542" :
  IN.InsurancePromptPayment.s058 .thisSubchapterCounts cal claim = true

#claim "On the court of appeals' view that the partial payment counts, § 542.058 is met" :
  IN.InsurancePromptPayment.s058 .thisSubchapterCounts cal claimCoa = true

end Cases.HinojosVStateFarmLloyds
