import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1877619

#date "the plea of guilty was taken (day not stated)" (date 2000 1 1)
def pleaDay : Day := date 2000 1 1
def decidedDay : Day := date 2002 10 30

def context : PleaContext := {}

/-- No admonishment on the range; he heard it throughout voir dire. -/
def complaint : Complaint := { item := .range, delivery := .omitted, knewAnyway := true }

#rules context complaint pleaDay decidedDay

#rejected "Wholly omitting the range admonishment could count as substantial compliance" :
  review context complaint pleaDay decidedDay = .substantialCompliance

#claim "The omission was harmless" :
  review context complaint pleaDay decidedDay = .harmless

#rejected "Court of appeals: the omission affected substantial rights and requires reversal" :
  review context complaint pleaDay decidedDay = .reversible

end Cases.C1877619
