import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1992-muhammad-v-state-1766805/case.md`, formalized. -/

namespace Cases.C1766805

#date "the trial (16 May 1990)" (date 1990 5 16)
/-- The offense date is not given; it matters only for organized crime. -/
def offense : Day := date 1990 1 1
def trialDay : Day := date 1990 5 16

/-- Aggravated robbery (listed in former art. 42.12, § 3g(a)(1)), first degree,
one enhancement paragraph found true. -/
def conviction : Convicted :=
  { grade := .first, enhancement := .s1242bcd, listed42A054 := true }

#rules conviction offense trialDay

#claim "The trial court properly gave the § 4(a) parole instruction" :
  paroleCharge offense trialDay conviction = .quarterOrFifteenNoCredit

end Cases.C1766805
