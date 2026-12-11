import TxLaw.Cases.Harness
import TxLaw.Rules.IN.InsurancePromptPayment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2007-state-farm-life-v-martinez/case.md`, formalized. -/

namespace Cases.StateFarmLifeVMartinez

#date "the claims were received (September 2002)" (date 2002 9 10)

/-- Veterans Day 2002, a national holiday (§ 662.003(a)). -/
def veteransDay : Nat := day 2002 11 11

/-- Real weekdays (`day` counts plain days, and
`weekday d < 5` is Monday–Friday), less Veterans Day. -/
def open_ (d : Nat) : Bool := decide (weekday d < 5) && d != veteransDay

def cal : IN.InsurancePromptPayment.Calendar := ⟨open_, open_, fun _ h => h⟩

/-- Toni Martinez's claim on Ed Martinez's $500,000 State Farm life policy. -/
def claim : IN.InsurancePromptPayment.Claim :=
  { noticeOfClaim := day 2002 9 10,
    allItemsReceived := day 2002 9 10,
    accepted := false,
    paid := none,
    lifeAdverseClaim := true,          -- Lisa's (2 Sept) and Linda's (5 Sept) rival claims
    interpleaded := some (day 2002 11 22),
    liableForClaim := true }

#rules claim cal IN.InsurancePromptPayment.OtherStatutes.thisSubchapterCounts

#claim "State Farm did not pay within the prompt-payment deadline before it interpleaded (penalties for the 12 days)" :
  IN.InsurancePromptPayment.s058 .thisSubchapterCounts cal claim = false

#claim "The 60-day deadline of § 542.058(a) was missed" :
  IN.InsurancePromptPayment.s058_a60 cal claim = false

end Cases.StateFarmLifeVMartinez
