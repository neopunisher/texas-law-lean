import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1996-van-hoang-v-state-2448464/case.md`, formalized. -/

namespace Cases.C2448464

#date "the offense was committed" (date 1986 1 29)

def offense : CR.CriminalLimitations.Facts := { kind := .aggRobbery, grade := .first }

/-- The reindictment of 7 August 1992, on its face. -/
def reindictment : CR.CriminalLimitations.Dates :=
  { committed := date 1986 1 29, presented := date 1992 8 7 }

/-- The first indictment, 21 August 1990. -/
def firstIndictment : CR.CriminalLimitations.Dates :=
  { committed := date 1986 1 29, presented := date 1990 8 21 }

#rules offense reindictment (CR.CriminalLimitations.periodOf offense)

#claim "Aggravated robbery: five years" :
  CR.CriminalLimitations.periodOf offense = .fromCommission 5

#claim "The 1992 indictment alleges on its face a barred offense" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) reindictment = false

#claim "The 1990 indictment was within the period" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) firstIndictment = true

end Cases.C2448464
