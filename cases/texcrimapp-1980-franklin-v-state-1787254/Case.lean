import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1980-franklin-v-state-1787254/case.md`, formalized. -/

namespace Cases.C1787254

open PE.RepeatFelonyOffenders

#date "the offense was committed (28 July 1977)" (date 1977 7 28)

/-- Aggravated robbery with two previous felonies, found by the jury. The priors'
dates are not in the opinion; they are taken to be in the sequence § 12.42(d)
asks, as the unchallenged indictment alleged them. -/
def franklin : Facts :=
  { grade := .first,
    priors := [{ offenseDay := day 1965 1 1, daysToFinal := 365 },
               { offenseDay := day 1970 1 1, daysToFinal := 365 }] }

#rules franklin

#claim "If both priors are found true the penalty is fixed by law at life (§ 12.42(d))" :
  punishment franklin = .life

#claim "No shorter term was open for a jury to assess" :
  minimum (punishment franklin) = .life

end Cases.C1787254
