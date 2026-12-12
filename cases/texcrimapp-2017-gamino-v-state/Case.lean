import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SelfDefense
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SelfDefense

/-! The facts of `cases/texcrimapp-2017-gamino-v-state/case.md`, formalized. -/

namespace Cases.GaminoVState

#date "the confrontation" (date 2013 8 11)
def committed : Day := date 2013 8 11

/-- Gamino's own testimony: Khan stood and came at him; he took his pistol from
the truck, held it to his side, told Khan to get back, and put it away when
Khan retreated. The jury never decided reasonableness (it was not charged). -/
def defense : Encounter :=
  { place := .publicPlace, capableOfDeathOrSBI := true, threatOnly := true, onlyToWarn := true,
    believedForceNecessary := true, foundReasonable := false }

/-- The State's witnesses: words from Khan, then Gamino pointing the pistol. -/
def state : Encounter :=
  { defense with verbalProvocationOnly := true, onlyToWarn := false,
                 believedForceNecessary := false }

#rules defense committed

#claim "Showing the pistol only to warn is not deadly force, so § 9.31 applies" :
  deadlyForce defense = false

#rejected "State: a gun was used, so only § 9.32 applied, and on his account it was not met" :
  selfDefenseRaised defense = s9_32a { defense with foundReasonable := true }

#claim "He was entitled to a self-defense instruction on his own testimony" :
  selfDefenseRaised defense = true

/-! Not claims about what the court held. -/

-- On the State's account nothing justifies it.
example : selfDefenseRaised state = false := by decide

-- The § 9.04 purpose carries the result: without it the same display is deadly
-- force, and nothing shows Khan used or attempted deadly force.
example : selfDefenseRaised { defense with onlyToWarn := false } = false := by decide

end Cases.GaminoVState
