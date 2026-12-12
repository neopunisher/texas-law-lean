import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2018-arroyo-v-state-6242989/case.md`, formalized. -/

namespace Cases.C6242989

-- The opinion gives no offense date; see case.md.
#date "the offense was committed (assumed)" (date 2006 1 1)
def committed : Day := date 2006 1 1

/-- Touching the breast area of the nine-year-old. -/
def breast : Facts :=
  { victimAge := 9, intentToArouse := true, touchedBreast := true, monthsActorOlder := 240 }

/-- Touching her genitals. -/
def genitals : Facts :=
  { victimAge := 9, intentToArouse := true, touchedAnusOrGenitals := true,
    monthsActorOlder := 240 }

#rules breast committed
#rules genitals committed

#claim "Touching a nine-year-old's breast is indecency by contact, second degree" :
  offense2111On committed breast = some true ∧ grade2111On committed breast = some .second

#claim "Touching her genitals is indecency by contact, second degree" :
  offense2111On committed genitals = some true ∧ grade2111On committed genitals = some .second

#claim "Breast and genital touching are separate offenses" :
  separateOffenses (.contact .breast .hand false) (.contact .sexualOrgan .hand false) = some true

#claim "The breast need not belong to a female or be developed" :
  offense2111On committed { breast with victimMale := true } = some true

#claim "Under the 1974 definition the breast of a nine-year-old did not count" :
  offense2111On (date 1978 1 1) breast = some false

end Cases.C6242989
