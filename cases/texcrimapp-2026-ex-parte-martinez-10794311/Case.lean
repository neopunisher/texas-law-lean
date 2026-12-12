import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CapitalMurder
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2026-ex-parte-martinez-10794311/case.md`, formalized. -/

namespace Cases.C10794311

#date "the offense was committed" (date 2009 10 1)
def committed : Day := date 2009 10 1

/-- A capital murder charge against an actor who was sixteen. -/
def charge : PE.CapitalMurder.Charge := { deaths := [], actorAge := 16 }

#rules charge committed

#claim "The sentence is life (with parole)" :
  PE.CapitalMurder.alternativeOn committed charge = .life

#rejected "Life without parole (the sentence imposed)" :
  PE.CapitalMurder.alternativeOn committed charge = .lifeWithoutParole

end Cases.C10794311
