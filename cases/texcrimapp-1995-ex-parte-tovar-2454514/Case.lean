import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.HabeasCorpus

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2454514

#date "the application was filed (stand-in day)" (date 1995 1 1)

/-- The missing deportation admonishment, pleaded as a due process violation. -/
def admonishment : Claim := { ground := .constitutional, couldHaveAppealed := true }

def writ (day : Day) : Application := { filed := day, claim := admonishment }

/-- The stand-in filing day, named so that the claims read the text of that day. -/
def filed : Day := date 1995 1 1

#rules (writ filed) admonishment

#claim "No habeas relief for the missing admonishment alone" :
  screen1107 (writ filed) = .notCognizable

end Cases.C2454514
