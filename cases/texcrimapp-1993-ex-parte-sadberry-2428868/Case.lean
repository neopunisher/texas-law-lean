import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.HabeasCorpus

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2428868

#date "the application was filed (stand-in day)" (date 1992 1 1)

/-- No signed jury waiver, entered as a complaint about the jury right. -/
def waiverClaim : Claim := { ground := .constitutional, couldHaveAppealed := true }

def writ (day : Day) : Application := { filed := day, claim := waiverClaim }

/-- The stand-in filing day, named so that the claims read the text of that day. -/
def filed : Day := date 1992 1 1

#rules (writ filed) waiverClaim

#claim "No habeas relief for the unsigned jury waiver" :
  screen1107 (writ filed) = .notCognizable

end Cases.C2428868
