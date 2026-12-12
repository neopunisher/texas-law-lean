import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! The facts of `case.md` (CourtListener cluster 2944994), formalized. -/

namespace Cases.C2944994

#date "the offense was committed (assumed; not stated)" (date 2008 1 1)
def committed : Day := date 2008 1 1

/-- Two previous felonies; the second offense was committed before the first
conviction became final. Day numbers are illustrative: only the order is stated. -/
def delivery : Facts :=
  { grade := .third,
    priors := [{ offenseDay := 0, daysToFinal := 400 }, { offenseDay := 100, daysToFinal := 500 }] }

#rules delivery committed

#claim "The priors are not sequential, so § 12.42(d) does not apply" :
  Dated.dIn .v2007 committed delivery = false

#claim "On these priors the offense is punishable as a second degree felony at most" :
  punishmentOn committed delivery = some (.forGrade .second)

#claim "A second degree felony carries at most 20 years, so 25 years is not authorized" :
  maxConfinement .second = .years 20

#claim "The same under every version from 1994 to 2011" :
  [date 1994 9 1, date 1995 9 1, date 1996 1 1, date 1997 9 1, date 2007 9 1].all
    (fun d => punishmentOn d delivery == some (.forGrade .second)) = true

#rejected "The habitual range of 25 to 99 years or life" :
  punishmentOn committed delivery = some (.lifeOrTerm 25)

end Cases.C2944994
