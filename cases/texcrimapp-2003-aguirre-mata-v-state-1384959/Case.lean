import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1384959

#date "the plea of guilty was taken (day not stated)" (date 1997 1 1)
def pleaDay : Day := date 1997 1 1
def decidedDay : Day := date 2003 5 14

def context : PleaContext := {}

def complaint : Complaint := { item := .range, delivery := .omitted, knewAnyway := true }

#rules context complaint pleaDay decidedDay

#claim "The omitted range admonishment was harmless" :
  review context complaint pleaDay decidedDay = .harmless

#rejected "First court of appeals and dissent: the complete failure to admonish requires reversal" :
  review context complaint pleaDay decidedDay = .reversible

end Cases.C1384959
