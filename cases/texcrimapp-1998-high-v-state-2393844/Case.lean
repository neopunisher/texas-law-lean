import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2393844

#date "the plea of guilty was taken (day not stated)" (date 1996 1 1)
def pleaDay : Day := date 1996 1 1
def decidedDay : Day := date 1998 3 11

def context : PleaContext := {}

def complaint : Complaint := { item := .range, delivery := .omitted }

#rules context complaint pleaDay decidedDay

#claim "The omission calls for a harm analysis on the record" :
  review context complaint pleaDay decidedDay = .weighed

#rejected "Court of appeals: a complete failure to admonish on the range is automatic reversible error" :
  review context complaint pleaDay decidedDay = .reversible

end Cases.C2393844
