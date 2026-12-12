import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
import TxLaw.Rules.HS.ControlledSubstanceDelivery
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! The facts of `cases/texcrimapp-2001-campbell-v-state-1463831/case.md`, formalized. -/

namespace Cases.C1463831

#date "the offense was committed (assumed)" (date 1998 1 1)
def committed : Day := date 1998 1 1

/-- "less than one gram" of cocaine, in milligrams. -/
def cocaine : HS.ControlledSubstanceDelivery.Facts := { group := .pg1, weight := 500 }

/-- A § 12.35(a) state jail felony with two sequential prior state jail felonies. -/
def campbell : Facts :=
  { grade := .stateJail,
    priors := [{ kind := .stateJail, offenseDay := 0, daysToFinal := 400 },
               { kind := .stateJail, offenseDay := 900, daysToFinal := 300 }] }

#rules campbell committed
#rules cocaine committed

#claim "Possession with intent to deliver less than one gram is a state jail felony" :
  HS.ControlledSubstanceDelivery.gradeOn committed cocaine.group cocaine.weight = some (some .stateJail)

#claim "Two prior state jail felonies: third degree punishment under § 12.42(a)(1)" :
  punishmentOn committed campbell = some (.forGrade .third)

#claim "The same if the two state jail felonies are not sequential" :
  punishmentOn committed { campbell with priors := [{ kind := .stateJail }, { kind := .stateJail }] }
    = some (.forGrade .third)

#rejected "Court of appeals: second degree under § 12.42(a)(2)" :
  punishmentOn committed campbell = some (.forGrade .second)

end Cases.C1463831
