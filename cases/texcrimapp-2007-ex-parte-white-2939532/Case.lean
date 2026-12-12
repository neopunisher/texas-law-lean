import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.RepeatFelonyOffenders

/-! The facts of `cases/texcrimapp-2007-ex-parte-white-2939532/case.md`, formalized. -/

namespace Cases.C2939532

#date "the offense was committed" (date 2001 1 6)
def committed : Day := date 2001 1 6

/-- The indecency by contact count, with the one Delaware conviction. The court's
similarity holding is taken as given (`c2B`). -/
def indecencyCount : TxLaw.Rules.PE.RepeatFelonyOffenders.Facts :=
  { grade := .second, priors := [{ kind := .other }],
    c2A := true, c2AListedSince := date 2007 9 1,
    c2B := true, c2BListedSince := date 1997 9 1 }

#rules indecencyCount committed

#disputed "The sex-offender finding mandated life on each count, including indecency by contact"
  "§ 21.11(a)(1) joined § 12.42(c)(2)(A) only on 1 September 2007 (H.B. 8); in 2001 (A)(i) listed §§ 22.021 and 22.011" :
  punishmentOn committed indecencyCount = some .life

end Cases.C2939532
