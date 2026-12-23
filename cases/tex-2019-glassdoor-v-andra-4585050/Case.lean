import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C4585050

open TxLaw.Rules.CP.CivilLimitations

#date "the claims accrued (latest possible discovery)" (date 2015 8 31)

def libel : Facts := { claim := { action := .libel }, start := date 2015 8 31 }

/-- Business disparagement, placed under § 16.003(a) as the court placed it. -/
def disparagement : Facts :=
  { claim := { action := .trespassInjuryToProperty }, start := date 2015 8 31 }

/-- The day of the decision. -/
def decided : Day := date 2019 1 25

#rules libel
#rules disparagement

#claim "A libel suit would have been too late on the day of decision" :
  (lastDay libel).map (fun d => decide (d < decided)) = some true

#claim "A business disparagement suit would have been too late on the day of decision" :
  (lastDay disparagement).map (fun d => decide (d < decided)) = some true

#claim "Both were barred no later than two years after discovery" :
  [libel, disparagement].all (fun f =>
    (lastDay f).any (fun d => decide (d ≤ date 2017 8 31))) = true

#rejected "A potential claim was still open on 25 January 2019" :
  [libel, disparagement].any (fun f =>
    (lastDay f).any (fun d => decide (decided ≤ d))) = true

end Cases.C4585050
