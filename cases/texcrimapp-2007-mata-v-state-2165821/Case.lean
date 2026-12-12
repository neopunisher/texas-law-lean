import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-2007-mata-v-state-2165821/case.md`, formalized. -/

namespace Cases.C2165821

#date "the offense was committed" (date 2000 12 31)
def committed : Day := date 2000 12 31
/-- Stand-in: the opinion gives no trial date. -/
def tried : Day := date 2002 1 1

/-- Murder, first degree, a prior felony alleged, punishment by the jury. -/
def mata : Convicted :=
  { grade := .first, enhancement := .s1242bcd, listed42A054 := true,
    juryAssesses := true }

#rules mata committed tried

#claim "The § 4(a) parole instruction (half or 30 years) was the one required" :
  paroleCharge committed tried mata = .halfOrThirty

end Cases.C2165821
