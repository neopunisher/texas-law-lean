import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! *Ex parte Smith*, 650 S.W.2d 68 (Tex. Crim. App. 1981–1982). Facts in `case.md`. -/

namespace Cases.C1502667

#date "the application was filed (stand-in day)" (date 1980 6 1)
def filed : Day := date 1980 6 1

/-- Murder tried on an information with no waiver of indictment; first raised
after the conviction was affirmed. -/
def application (d : Day) : CR.HabeasCorpus.Application :=
  { filed := d, claim := { ground := .jurisdiction, couldHaveAppealed := true } }

#rules (application filed)

#claim "The jurisdictional complaint is heard on its merits though raised for the first time after appeal" :
  CR.HabeasCorpus.screen1107 (application filed) = .merits

#rejected "Convicting court: the allegation raises nothing that would entitle him to relief now the conviction is final" :
  CR.HabeasCorpus.screen1107 (application filed) = .notCognizable

end Cases.C1502667
