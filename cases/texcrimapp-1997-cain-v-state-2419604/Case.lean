import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2419604

#date "the plea of guilty was taken (on 1993 indictments)" (date 1994 1 1)
def pleaDay : Day := date 1994 1 1
def decidedDay : Day := date 1997 6 18

def context : PleaContext := {}

/-- No deportation admonishment at all; the defendant is a citizen. -/
def complaint : Complaint :=
  { item := .deportation, delivery := .omitted, citizenship := .citizen }

#rules context complaint pleaDay decidedDay

#claim "The omitted admonishment was harmless to a citizen" :
  review context complaint pleaDay decidedDay = .harmless

#claim "The conviction stands" :
  (review context complaint pleaDay decidedDay).upheld = some true

#rejected "Court of appeals: the omission was substantial compliance" :
  review context complaint pleaDay decidedDay = .substantialCompliance

#rejected "Appellant (and Morales): the omission requires reversal" :
  review context complaint pleaDay decidedDay = .reversible

end Cases.C2419604
