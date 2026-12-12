import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.HabeasCorpus

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1663938

#date "the application was filed (stand-in day)" (date 1988 11 3)

def death : Judgment := { felony := true, disposition := .death, appealOpen := false }

/-- The restricted voir dire question; not raised on direct appeal. -/
def voirDire : Claim := { ground := .constitutional, couldHaveAppealed := true }

def writ (day : Day) : Application :=
  { judgment := death, filed := day,
    priors := [{ filed := date 1987 2 1 }, { filed := date 1987 3 1 }],
    claim := voirDire }

/-- The stand-in filing day, named so that the claims read the text of that day. -/
def filed : Day := date 1988 11 3

#rules (writ filed) death voirDire

#claim "A death-sentenced applicant proceeded under art. 11.07 (1988-1990)" :
  vehicleOn filed death = .art1107

#disputed "Art. 11.07: the voir dire ground is decided on the merits"
  "Art. 11.07 has no words on cognizability. The block applies today's forfeiture rule (Townsend, 2004) whatever the filing day." :
  screen1107 (writ filed) = .merits

#disputed "The voir dire claim is cognizable on habeas corpus"
  "Art. 11.07 has no words on cognizability. The block applies today's forfeiture rule (Townsend, 2004) whatever the filing day." :
  cognizable filed voirDire = true

#claim "Two earlier denials did not bar the application" :
  barred1107 (writ filed) = false

end Cases.C1663938
