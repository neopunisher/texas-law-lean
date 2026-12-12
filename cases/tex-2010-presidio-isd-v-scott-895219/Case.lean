import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2010-presidio-isd-v-scott-895219/case.md`, formalized. -/

namespace Cases.C895219

#date "the trial court signed the order (stand-in)" (date 2007 6 1)

/-- The day the trial court signed the order (stand-in). The block's rules read
the day from the facts; naming it in a claim tells the checker so. -/
def signedOn : Day := date 2007 6 1

/-- The denial of the Commissioner's plea to the jurisdiction. -/
def order : Order :=
  { signed := date 2007 6 1, actionFiled := date 2006 6 1, motion := .pleaToJurisdiction,
    movant := .stateOrAgency,
    grounds := { missed := some { inStatute := true, required := true, dueBeforeSuit := true } },
    outcome := .denied }

/-- The petition for review: an interlocutory (a)(8) appeal with a dissent below. -/
def review : Review :=
  { orderSigned := date 2007 6 1, actionFiled := date 2006 6 1, interlocutory := true,
    under51_014a := [8], dissent := true, statuteConstruction := true }

#rules order
#rules review

#claim "The denial of the Commissioner's plea was appealable under § 51.014(a)(8)" :
  subdivisions { order with signed := signedOn } = [8]

#claim "A dissent in the court of appeals keeps its judgment from being final" :
  finalInCourtOfAppeals { review with orderSigned := signedOn } = false

#claim "The Supreme Court had jurisdiction over the interlocutory appeal" :
  supremeCourtHasJurisdiction { review with orderSigned := signedOn } = true

end Cases.C895219
