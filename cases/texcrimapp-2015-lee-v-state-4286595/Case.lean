import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2015-lee-v-state-4286595/case.md`, formalized. -/

namespace Cases.C4286595

#date "the decision (the offense date is not stated)" (date 2015 11 12)

/-- The primary crime: assault on a public servant, a third degree felony. -/
def primary : CR.CriminalLimitations.Facts := { kind := .assault, grade := .third }

/-- Aggravated assault on a public servant. -/
def offense : CR.CriminalLimitations.Facts := { kind := .aggAssault, grade := .first }

#rules offense (CR.CriminalLimitations.periodOf offense)

#claim "Felony assault on a public servant: three years" :
  CR.CriminalLimitations.periodOf primary = .fromCommission 3

#claim "Aggravated assault on a public servant: three years" :
  CR.CriminalLimitations.periodOf offense = .fromCommission 3

#rejected "Appellant: a two-year limitation had run" :
  CR.CriminalLimitations.periodOf offense = .fromCommission 2

end Cases.C4286595
