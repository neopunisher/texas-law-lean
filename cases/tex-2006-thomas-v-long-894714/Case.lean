import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2006-thomas-v-long-894714/case.md`, formalized. -/

namespace Cases.C894714

def signed : Day := date 2002 3 4
def filed : Day := date 2001 11 13

def denial : Order :=
  { signed := signed, actionFiled := filed, motion := .summaryJudgment,
    movant := .officialCapacity, grounds := { agencyFirst := true }, outcome := .denied }

def review : Review :=
  { orderSigned := signed, actionFiled := filed, interlocutory := true,
    under51_014a := [8], conflict := some { wouldOverrule := true } }

#date "the trial court signed its orders" (date 2002 3 4)

#rules denial
#rules review

#claim "The court of appeals had jurisdiction under (a)(8)" :
  subdivisions { denial with signed := signed } = [8]

#rejected "Court of appeals: (a) does not reach a denied summary judgment, so no appeal" :
  appealableByRight { denial with signed := signed } = false

#claim "Supreme Court jurisdiction for conflict" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C894714
