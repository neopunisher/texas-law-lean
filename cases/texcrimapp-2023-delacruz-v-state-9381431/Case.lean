import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2023-delacruz-v-state-9381431/case.md`, formalized. -/

namespace Cases.C9381431

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the offense was committed" (date 2014 9 2)

def capitalMurder : Offense :=
  { mental := .knowing, injury := 3, victim := "N.V.",
    elements := ["his conduct caused the death", "victim under ten years of age"] }

def manslaughter : Offense :=
  { mental := .reckless, injury := 3, victim := "N.V.",
    elements := ["his conduct caused the death"] }

def negligentHomicide : Offense := { manslaughter with mental := .criminalNegligence }

/-- His statements: Tanya was solely responsible. -/
def tanyaDidIt : Account := { denies := ["his conduct caused the death"] }

#rules manslaughter capitalMurder

#claim "Manslaughter is a lesser included offense of this capital murder" :
  lesserIncluded manslaughter capitalMurder = true

#claim "Criminally negligent homicide is a lesser included offense of this capital murder" :
  lesserIncluded negligentHomicide capitalMurder = true

#claim "No manslaughter instruction was owed" :
  defenseEntitled true manslaughter capitalMurder [tanyaDidIt] = false

#claim "No criminally negligent homicide instruction was owed" :
  defenseEntitled true negligentHomicide capitalMurder [tanyaDidIt] = false

end Cases.C9381431
