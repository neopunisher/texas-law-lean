import TxLaw.Cases.Harness
import TxLaw.Rules.PE.EvadingArrest
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/invented-evading-arrest/case.md`, formalized.
An invented example, not a decided case. -/

namespace Cases.InventedEvadingArrest

#date "the flights happen (invented)" (date 2026 3 6)

def runs : PE.EvadingArrest.Conduct :=
  { intentionallyFlees := true, knowsWhoPursuerIs := true, lawfulAttempt := true,
    knowsAttemptingArrestOrDetention := true, attemptIsArrest := true }
def stays : PE.EvadingArrest.Conduct := { runs with intentionallyFlees := false }

def hal : PE.EvadingArrest.Facts := {}
def ida : PE.EvadingArrest.Facts := { usedVehicle := true }
def jo : PE.EvadingArrest.Facts := { priorConviction := true }
def kit : PE.EvadingArrest.Facts := { usedVehicle := true, sbiFromApprehension := true }
def lee : PE.EvadingArrest.Facts := { usedVehicle := true, deathFromApprehension := true }

#rules runs stays hal ida jo kit lee

#claim "Hal, Ida, Jo, Kit and Lee all commit the offense in (a)" :
  PE.EvadingArrest.a runs = true

#claim "Max, who stays put, does not" :
  PE.EvadingArrest.a stays = false

#claim "Hal: a Class A misdemeanor" :
  PE.EvadingArrest.bGrade .v2 hal = Grade.classA

#claim "Ida: a vehicle in flight is a third degree felony" :
  PE.EvadingArrest.bGrade .v2 ida = Grade.third

#claim "Jo: a prior conviction makes it a state jail felony" :
  PE.EvadingArrest.bGrade .v2 jo = Grade.stateJail

#claim "Kit: serious bodily injury from the officer's attempt is a third degree felony" :
  PE.EvadingArrest.bGrade .v2 kit = Grade.third

#claim "Lee: a death from the officer's attempt is a second degree felony" :
  PE.EvadingArrest.bGrade .v2 lee = Grade.second

end Cases.InventedEvadingArrest
