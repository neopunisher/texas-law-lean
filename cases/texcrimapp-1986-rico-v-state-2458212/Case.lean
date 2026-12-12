import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1986-rico-v-state-2458212/case.md`, formalized. -/

namespace Cases.C2458212

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the judgment on rehearing" (date 1986 4 16)
def decided : Day := date 1986 4 16

def tried : Day := date 1980 12 16
def firstDecided : Day := date 1983 6 29

def review : Review :=
  { trial := tried, appealDecided := decided, complaint := none,
    convictsOnUnallegedTheory := true }

#rules review

#claim "Original submission (1983, withdrawn): reversed as fundamental error" :
  reversal { review with appealDecided := firstDecided } = some true

#claim "On rehearing the record must be weighed for harm; nothing settles it outright" :
  reversal { review with appealDecided := decided } = none

#rejected "Automatic reversal under Cumbie survives Almanza" :
  reversal { review with appealDecided := decided } = some true

#claim "Unobjected: some harm does not reverse" :
  s3619 (preserved tried none) .some = false

#claim "Unobjected: egregious harm would" :
  s3619 (preserved tried none) .egregious = true

end Cases.C2458212
