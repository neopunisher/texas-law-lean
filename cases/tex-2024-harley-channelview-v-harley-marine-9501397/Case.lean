import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2024-harley-channelview-v-harley-marine-9501397/case.md`, formalized. -/

namespace Cases.C9501397

def signed : Day := date 2021 9 1

def conveyanceOrder : Order :=
  { signed := signed, actionFiled := date 2020 6 1, motion := .summaryJudgment,
    outcome := .granted, ordersDemandedRelief := true, operatesPendingSuit := true }

#date "the order to convey was signed" (date 2021 9 1)

#rules conveyanceOrder

#claim "The order to convey is appealable as a temporary injunction, (a)(4)" :
  subdivisions { conveyanceOrder with signed := signed } = [4]

#rejected "Court of appeals: not a temporary injunction, so no jurisdiction" :
  appealableByRight { conveyanceOrder with signed := signed } = false

#claim "The appeal does not stay the trial (b)" :
  b_staysTrial { conveyanceOrder with signed := signed } = false

end Cases.C9501397
