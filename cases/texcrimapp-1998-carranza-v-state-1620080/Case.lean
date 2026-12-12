import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1620080

#date "the plea of guilty was taken (day not stated)" (date 1993 6 1)
def pleaDay : Day := date 1993 6 1
def decidedDay : Day := date 1998 11 25

def context : PleaContext := {}

/-- No deportation admonishment; a noncitizen with an expired green card. -/
def complaint : Complaint :=
  { item := .deportation, delivery := .omitted, citizenship := .notCitizen,
    removableAnyway := true, removableForStatusOnly := true, didNotKnow := true }

#rules context complaint pleaDay decidedDay

#claim "The omission harmed him and the conviction is reversed" :
  review context complaint pleaDay decidedDay = .reversible

#rejected "State: admonishing on the range of punishment was substantial compliance" :
  review context complaint pleaDay decidedDay = .substantialCompliance

#rejected "State: already deportable, so the omission was harmless" :
  (review context complaint pleaDay decidedDay).upheld = some true

end Cases.C1620080
