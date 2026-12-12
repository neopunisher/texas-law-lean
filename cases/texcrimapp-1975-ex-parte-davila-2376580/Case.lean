import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1975-ex-parte-davila-2376580/case.md`, formalized. -/

namespace Cases.C2376580

#date "the new Penal Code and its savings provision took effect" (date 1974 1 1)

/-- Intercourse on 8 December 1973 with a consenting female of 17, not the
actor's wife. -/
def act : PE.SexualOffenses.Facts :=
  { victimAge := 17, penetratedSexualOrgan := true, consented := true }

#rules act

#claim "Consensual intercourse with a female of 17 is not an offense under the new Code" :
  PE.SexualOffenses.sexualAssault act = false

#rejected "Conviction (set aside): the conduct may still be prosecuted as rape of a child" :
  PE.SexualOffenses.sexualAssault act = true

end Cases.C2376580
