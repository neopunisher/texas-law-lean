import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1997-deloitte-v-fourteenth-court-of-appeals-2382270/case.md`, formalized. -/

namespace Cases.C2382270

open TxLaw.Rules.CP.AppellateJurisdiction

def filed : Day := date 1993 6 1
def signed : Day := date 1994 6 1

#date "the trial court denied certification (placeholder day)" (date 1994 6 1)

def certificationDenied (d : Day) : Order :=
  { signed := d, actionFiled := filed, motion := .classCertification, outcome := .denied }

def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := filed, interlocutory := true, under51_014a := [3] }

#rules (certificationDenied signed)
#rules (review signed)

#claim "The order was appealable, § 51.014(a)(3)" :
  subdivisions (certificationDenied signed) = [3]

#claim "The court of appeals' judgment was final there" :
  finalInCourtOfAppeals (review signed) = true

#claim "No petition for review lay" :
  supremeCourtHasJurisdiction (review signed) = false

end Cases.C2382270
