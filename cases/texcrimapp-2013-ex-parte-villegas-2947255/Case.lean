import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2013-ex-parte-villegas-2947255/case.md`, formalized. -/

namespace Cases.C2947255

open TxLaw.Rules.CR.HabeasCorpus

#date "the application was filed (assumed)" (date 2009 1 1)
def filed : Day := date 2009 1 1

/-- Capital murder, life imprisonment, affirmed in 1997. -/
def judgment : Judgment := { felony := true, disposition := .sentence }

def ineffective (filed : Day) : Application :=
  { judgment := judgment, filed := filed,
    claim := { ground := .constitutional, newEvidence := true } }

def innocence (filed : Day) : Application :=
  { judgment := judgment, filed := filed,
    claim := { ground := .actualInnocence, newEvidence := true } }

#rules (ineffective filed)

#claim "Article 11.07 is the vehicle for a life sentence for capital murder" :
  vehicle judgment = .art1107

#claim "The ineffective-assistance ground is not barred as subsequent" :
  barred1107 (ineffective filed) = false

#claim "The ineffective-assistance ground is open to a decision on the merits" :
  screen1107 (ineffective filed) = .merits

#claim "The actual-innocence ground is open to a decision on the merits" :
  screen1107 (innocence filed) = .merits

end Cases.C2947255
