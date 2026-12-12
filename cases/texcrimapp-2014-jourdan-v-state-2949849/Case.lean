import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2014-jourdan-v-state-2949849/case.md`. -/

namespace Cases.C2949849

#date "the offense was committed" (date 2010 9 23)
def committed : Day := date 2010 9 23

/-- Penile penetration, with violence and fear of imminent death or serious injury. -/
def byPenis : Facts :=
  { penetratedSexualOrgan := true, usedForceOrViolence := true,
    fearOfImminentDeathInjuryKidnap := true }

def penile : Act := .penetration .sexualOrgan .sexualOrgan
def digital : Act := .penetration .sexualOrgan .hand

#rules byPenis committed

#claim "Aggravated sexual assault, first degree (the act is penetration by either means)" :
  grade22021On committed byPenis = some .first

#claim "Penile and digital penetration of one orifice are one offense" :
  separateOffenses penile digital = some false

#rejected "Court of appeals: they are separate offenses needing unanimity" :
  separateOffenses penile digital = some true

end Cases.C2949849
