import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1993-ramos-v-state-2446869/case.md`, formalized. -/

namespace Cases.C2446869

open TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the offense was committed (year not stated; stand-in before the 1991 appeal)" (date 1990 1 1)

/-- The victim's account: taken by force and threats of stabbing and death. -/
def victimVersion : Facts :=
  { penetratedSexualOrgan := true, threatenedForceOnVictim := true,
    victimBelievedPresentAbility := true, threatenedForceOnAnyPerson := true,
    victimBelievedAbility := true, threatenedDeathInjuryKidnap := true }

/-- Ramos's account: she consented, and he made no threat. -/
def ramosVersion : Facts := { penetratedSexualOrgan := true, consented := true }

/-- Sexual assault as the indictment's averments give it. -/
def sexualAssaultElements : Offense :=
  { mental := .knowing, elements := ["penetration", "without consent"] }

/-- Aggravated sexual assault: the same, and the threat. -/
def aggravatedElements : Offense :=
  { mental := .knowing,
    elements := ["penetration", "without consent", "threat of death or serious bodily injury"] }

/-- The victim disputes nothing the State must prove. -/
def victimAccount : Account := {}

/-- Ramos disputes both lack of consent and the threat. -/
def ramosAccount : Account :=
  { denies := ["without consent", "threat of death or serious bodily injury"] }

#rules victimVersion
#rules sexualAssaultElements aggravatedElements

#claim "Sexual assault is a lesser included offense of the aggravated sexual assault charged (step one)" :
  lesserIncluded sexualAssaultElements aggravatedElements = true

#claim "The victim's account is aggravated sexual assault, first degree" :
  aggravated victimVersion = true ∧ grade22021 victimVersion = some .first

#claim "Ramos's account is neither sexual assault nor aggravated sexual assault" :
  sexualAssault ramosVersion = false ∧ aggravated ramosVersion = false

#claim "No evidence that, if guilty, he was guilty only of sexual assault (step two)" :
  secondStep sexualAssaultElements aggravatedElements [victimAccount, ramosAccount] = false

#rejected "Court of appeals: the jury should have been charged on sexual assault" :
  defenseEntitled true sexualAssaultElements aggravatedElements [victimAccount, ramosAccount] = true

end Cases.C2446869
