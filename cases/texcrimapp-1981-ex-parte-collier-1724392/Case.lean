import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! *Ex parte Collier*, 614 S.W.2d 429 (Tex. Crim. App. 1981). Facts in `case.md`. -/

namespace Cases.C1724392

#date "the plea and jury waiver" (date 1978 5 30)
def plea : Day := date 1978 5 30

def waiver : CR.PleasAndWaivers.Waiver := { stateSigned := false }

#rules waiver plea

#claim "The only defect in the waiver: the State's written consent is not signed" :
  CR.PleasAndWaivers.defects waiver plea = [.stateConsentNotSigned]

#date "the application was filed (stand-in day)" (date 1980 1 1)
def filed : Day := date 1980 1 1

def application (d : Day) : CR.HabeasCorpus.Application :=
  { filed := d, claim := { ground := .statutoryOnly } }

#rules (application filed)

#claim "The missing signature alone is no ground for habeas relief: relief denied" :
  CR.HabeasCorpus.screen1107 (application filed) = .notCognizable

end Cases.C1724392
