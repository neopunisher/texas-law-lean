import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.HabeasCorpus

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1715610

#date "the application was filed (stand-in day)" (date 1988 1 1)

/-- The parole-law charge, unconstitutional under the Texas Constitution. -/
def roseClaim : Claim := { ground := .constitutional, couldHaveAppealed := true }

def writ (day : Day) : Application := { filed := day, claim := roseClaim }

/-- The stand-in filing day, named so that the claims read the text of that day. -/
def filed : Day := date 1988 1 1

#rules (writ filed) roseClaim

#claim "The Rose claim is not cognizable under art. 11.07" :
  screen1107 (writ filed) = .notCognizable

#disputed "The application is ordered dismissed"
  "Art. 11.07 names no order for a non-cognizable ground; the block follows Carter (2017), which denied." :
  (screen1107 (writ filed)).dismisses = true

end Cases.C1715610
