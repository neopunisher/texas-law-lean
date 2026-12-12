import TxLaw.Cases.Harness
import TxLaw.Rules.IN.InsurancePromptPayment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.IN.InsurancePromptPayment

/-! The facts of `cases/tex-2019-barbara-technologies-v-state-farm-4635540/case.md`,
formalized. -/

namespace Cases.C4635540

#date "the claim was filed (17 October 2013)" (date 2013 10 17)

/-- Real weekdays (`weekday`, Monday 0). -/
def wk (d : Nat) : Bool := decide (weekday d < 5)
def cal : Calendar := ⟨wk, wk, fun _ h => h⟩

/-- The claim if State Farm turns out to be liable on the policy: rejected on
4 November 2013, appraisal award paid on 25 August 2015. -/
def ifLiable : Claim :=
  { noticeOfClaim := day 2013 10 17,
    acknowledged := some (day 2013 10 31),
    investigationBegun := some (day 2013 10 31),
    itemsBelievedRequired := false,
    allItemsReceived := day 2013 11 4,
    decision := some (day 2013 11 4),
    accepted := false,
    rejectionStatesReasons := true,
    paid := some (day 2015 8 25),
    liableForClaim := true }

/-- The same history if State Farm is not liable on the policy. -/
def ifNotLiable : Claim := { ifLiable with liableForClaim := false }

#rules ifLiable cal OtherStatutes.thisSubchapterCounts

#claim "The appraisal payment came after the 60-day period of § 542.058(a)" :
  s058 .thisSubchapterCounts cal ifLiable = false

#claim "§ 542.060 damages turn on liability, so neither side wins on summary judgment" :
  s060_applies .thisSubchapterCounts cal ifLiable = true ∧
  s060_applies .thisSubchapterCounts cal ifNotLiable = false

#rejected "State Farm (lower courts, reversed): paying the appraisal award forecloses TPPCA damages" :
  s060_applies .thisSubchapterCounts cal ifLiable = false

#rejected "Barbara Tech: payment past 60 days alone entitles it to § 542.060 damages" :
  s060_applies .thisSubchapterCounts cal ifNotLiable = true

end Cases.C4635540
