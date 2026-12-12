import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1973-knapp-v-state-1730944/case.md`, formalized. -/

namespace Cases.C1730944

#date "the offense was committed (May 1970)" (date 1970 5 25)

/-- A state representative's theft of the State's stamps, drawn on his own requisition. -/
def theft : CR.CriminalLimitations.Facts :=
  { kind := .theft, grade := .third, publicServant := true }

#rules theft (CR.CriminalLimitations.periodOf theft)

#claim "Charge approved: the offense must be within five years before the indictment" :
  CR.CriminalLimitations.periodOf theft = .fromCommission 5

#claim "Theft apart from the public-servant clause: five years" :
  CR.CriminalLimitations.periodOf { theft with publicServant := false } = .fromCommission 5

end Cases.C1730944
