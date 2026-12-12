import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1981-jones-v-state-1679795/case.md`, formalized. -/

namespace Cases.C1679795

#date "the indictment was presented (stand-in day)" (date 1979 1 1)
def presented : Day := date 1979 1 1

/-- The indictment does not say to whom the card was presented: certainty and
notice. No motion to quash before trial. -/
def toWhom : Charging :=
  { presented := presented, defect := .form, objected := none, trialDay := date 1979 6 1 }

/-- The indictment does not name the cardholder: an element is missing. -/
def noCardholder : Charging := { toWhom with defect := .missingElement }

#rules toWhom

#claim "The complaint about the person presented to comes too late on appeal" :
  forfeited { toWhom with presented := presented } = true

#claim "The missing cardholder may be raised first on appeal (indictment dismissed)" :
  mayRaiseOnAppeal { noCardholder with presented := presented } = true

#rejected "The cardholder defect is forfeited too and the conviction stands" :
  mayRaiseOnAppeal { noCardholder with presented := presented } = false

end Cases.C1679795
