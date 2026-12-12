import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.HabeasCorpus

/-! The facts of `cases/texcrimapp-2008-denbow-2941121/case.md`, formalized. -/

namespace Cases.C2941121

#date "the application was filed (stand-in)" (date 2007 6 1)

def filed : Day := date 2007 6 1

/-- The double jeopardy claim on the court's condition that the violation is
apparent on the face of the record: the record therefore allowed it to be
raised on appeal, and it was not. -/
def apparentOnRecord (d : Day) : Application :=
  { filed := d,
    claim := { ground := .constitutional, couldHaveAppealed := true } }

#rules (apparentOnRecord filed)

#disputed "A double jeopardy violation apparent on the record may be decided on habeas"
  "The exception to forfeiture is case law (Gonzalez v. State); art. 11.07 has no words on it and the block does not model it." :
  screen1107 (apparentOnRecord filed) = .merits

end Cases.C2941121
