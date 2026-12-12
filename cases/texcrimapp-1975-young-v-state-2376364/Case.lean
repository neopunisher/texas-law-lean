import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SelfDefense
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1975-young-v-state-2376364/case.md`, formalized. -/

namespace Cases.C2376364

open PE.SelfDefense

#date "the offense was committed (21 January 1974)" (date 1974 1 21)

/-- Young's own account: attacked with a broom and kicked at the deceased's
home, he backed up and shot twice, in fear for his life. -/
def account : Encounter :=
  { place := .elsewhereWithPermission, capableOfDeathOrSBI := true,
    believedForceNecessary := true, believedDeadlyNecessary := true,
    foundReasonable := false }

/-- The same, with the handgun carried there in violation of the 1974 § 46.02. -/
def armed : Encounter := { account with soughtDiscussionUnlawfullyArmed := true }

#rules armed

#claim "His testimony raised self-defense" :
  selfDefenseRaised account = true

#claim "Arming himself and going to seek an explanation did not cut off his right of self-defense" :
  selfDefenseRaised armed = true

end Cases.C2376364
