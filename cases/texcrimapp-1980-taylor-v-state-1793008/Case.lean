import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1980-taylor-v-state-1793008/case.md`, formalized. -/

namespace Cases.C1793008

open CR.PleasAndWaivers

#date "the latest day the robbery can have been committed (the indictment, 15 February 1977)" (date 1977 2 15)

/-- Aggravated robbery, first degree, with two previous felony convictions, the
second for an offense after the first had become final (stipulated). The dates
of the priors are not in the opinion; only their order is. -/
def taylor : PE.RepeatFelonyOffenders.Facts :=
  { grade := .first,
    priors := [{ offenseDay := day 1965 1 1, daysToFinal := 365 },
               { offenseDay := day 1970 1 1, daysToFinal := 365 }] }

#rules taylor

#claim "The stipulated priors are in the sequence § 12.42(d) asks" :
  PE.RepeatFelonyOffenders.sequenced taylor.priors = true

#claim "Punishment on the two proven priors is life, with no term of years (both opinions)" :
  PE.RepeatFelonyOffenders.punishment taylor = .life

#date "the plea of guilty was taken (14 March 1978)" (date 1978 3 14)

def plea : Day := date 1978 3 14
def decided : Day := date 1980 1 9

/-- The charge: an ordinary felony plea. -/
def felonyPlea : PleaContext := {}

/-- What the judge himself said: "up to life imprisonment", "the lowest ... five
years". The true range on the two priors was life and nothing else; the sentence
was life (life is written as 100 years). No one showed that Taylor did not know
the consequences or was misled (the finding on rehearing). -/
def rangeAdmonishment : Complaint :=
  { item := .range, delivery := .inaccurate,
    rangeTold := some { actualMin := 100, actualMax := 100, statedMin := 5, statedMax := 100,
                        sentence := 100 } }

#rules felonyPlea rangeAdmonishment plea

#claim "Rehearing: the admonishment on the range substantially complied with art. 26.13" :
  review felonyPlea rangeAdmonishment plea decided = .substantialCompliance

#claim "Judgment affirmed: the plea stands" :
  (review felonyPlea rangeAdmonishment plea decided).upheld = some true

#rejected "Original submission: the plea must be set aside for failure to admonish on automatic life" :
  (review felonyPlea rangeAdmonishment plea decided).upheld = some false

end Cases.C1793008
