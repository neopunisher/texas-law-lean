import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! The facts of `case.md` (CourtListener cluster 3172906), formalized. -/

namespace Cases.C3172906

#date "the offense was committed (assumed; not stated)" (date 2010 1 1)
def committed : Day := date 2010 1 1

/-- A prior committed in year `y`, month `m` (less a month) and final that
month. The listed months stand for finality; only the sequence is stated. -/
def priorOf (y m : Nat) : Prior :=
  { kind := .other, offenseDay := (date y m 1).n - 30, daysToFinal := 30 }

def fourPriors : List Prior :=
  [priorOf 1978 10, priorOf 1987 12, priorOf 1992 5, priorOf 1998 1]

def countI : Facts := { grade := .stateJail, priors := fourPriors }
def countII : Facts := { grade := .second, priors := fourPriors }

#rules countII committed

#claim "Count I as enhanced was punishable as a second degree felony" :
  punishmentOn committed countI = some (.forGrade .second)

#claim "Count II as indicted: 25 to 99 years or life" :
  punishmentOn committed countII = some (.lifeOrTerm 25)

#claim "Dropping any one paragraph leaves the habitual range" :
  (List.range 4).all (fun i =>
    punishmentOn committed { countII with priors := fourPriors.eraseIdx i }
      == some (.lifeOrTerm 25)) = true

#rejected "Dropping one paragraph gives a first degree range" :
  punishmentOn committed { countII with priors := fourPriors.eraseIdx 0 }
    = some (.forGrade .first)

#rejected "Dropping one paragraph gives a second degree range" :
  punishmentOn committed { countII with priors := fourPriors.eraseIdx 0 }
    = some (.forGrade .second)

end Cases.C3172906
