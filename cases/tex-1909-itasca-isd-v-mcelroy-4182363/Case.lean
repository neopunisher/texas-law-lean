import TxLaw.Cases.Harness
import TxLaw.Rules.CN.LegislativeVoteThresholds
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1909-itasca-isd-v-mcelroy-4182363/case.md`, formalized. -/

namespace Cases.C4182363

open TxLaw.Rules.CN.LegislativeVoteThresholds

#date "the amendment was voted on" (date 1908 11 3)

/-- Illustrative counts: see case.md. -/
def yes : Nat := 90000
def no : Nat := 70000
def ballotsForGovernor : Nat := 200000

example : no < yes ∧ 2 * yes < ballotsForGovernor := by decide

#claim "The amendment was adopted by a majority of the votes cast on it" :
  art17_1c yes no = true

end Cases.C4182363
