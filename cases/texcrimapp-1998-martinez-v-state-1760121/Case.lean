import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1760121

#date "the plea of guilty was taken (1992)" (date 1992 6 1)
def pleaDay : Day := date 1992 6 1
def decidedDay : Day := date 1998 12 9

def context : PleaContext := { bargain := true }

def told : RangeTold :=
  { actualMin := 2, actualMax := 10, statedMin := 2, statedMax := 100, sentence := 10 }

def complaint : Complaint :=
  { item := .range, delivery := .inaccurate, rangeTold := some told }

#rules context complaint pleaDay decidedDay

#claim "The misstated maximum was substantial compliance" :
  review context complaint pleaDay decidedDay = .substantialCompliance

#claim "The plea stands" :
  (review context complaint pleaDay decidedDay).upheld = some true

#rejected "Court of appeals: the erroneous maximum made the plea involuntary and requires reversal" :
  review context complaint pleaDay decidedDay = .reversible

end Cases.C1760121
