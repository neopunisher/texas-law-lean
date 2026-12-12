import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1992-fogo-v-state-1766905/case.md`, formalized. -/

namespace Cases.C1766905

open TxLaw.Rules.PE.CulpabilityAndParties

#date "the contribution was made" (date 1988 10 12)

/-- Granted for the State's party theory: the candidate accepted, and the giver
aided by giving and wanted the gift accepted. -/
def giving : Complicity :=
  { offenseCommitted := true, required := some .knowing, element := .nature,
    mind := { consciousObjective := true, aware := true }, acts := [.aided], wantedOffense := true }

def fogo : Party := { ownConduct := false, complicity := some giving }

#rules fogo giving

#disputed "The law of parties does not make the contributor guilty of the acceptance offense"
  "§ 7.02(a)(2) reaches one who, intending to promote the offense, aids it, with no exception for a participant the offense necessarily needs; the court supplied one from the Legislature's apparent intent in Election Code § 253.033(a)" :
  s7_01a fogo = false

end Cases.C1766905
