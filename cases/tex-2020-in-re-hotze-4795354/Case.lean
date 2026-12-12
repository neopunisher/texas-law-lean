import TxLaw.Cases.Harness
import TxLaw.Rules.EL.EarlyVotingPeriod
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2020-in-re-hotze-4795354/case.md`, formalized. -/

namespace Cases.C4795354

open TxLaw.Rules.EL

/-- A day number in the block's convention (Monday is `0` mod 7). -/
def dayNo (y m d : Nat) : Nat := day y m d + 2

example : dayNo 2020 11 3 % 7 = 1 := by decide  -- a Tuesday

#date "the election was held" (date 2020 11 3)

/-- The general election of 3 November 2020. -/
def general : EarlyVotingPeriod.Election := { day := dayNo 2020 11 3 }

#rules general ([] : List Nat) EarlyVotingPeriod.Version.prior

#claim "By statute early voting for the 3 November 2020 election began on 19 October" :
  (EarlyVotingPeriod.period [] .prior general).first = dayNo 2020 10 19

end Cases.C4795354
