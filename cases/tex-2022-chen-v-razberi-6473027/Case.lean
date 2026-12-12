import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2022-chen-v-razberi-6473027/case.md`, formalized. -/

namespace Cases.C6473027

#date "the trial court denied the special appearances (date not stated)" (date 2019 6 1)

/-- The denial of Chen's and DynaColor's special appearances. -/
def denial : Order :=
  { signed := date 2019 6 1, actionFiled := date 2018 6 1, motion := .specialAppearance,
    outcome := .denied }

#rules denial

#claim "The denial of the special appearance is appealable under § 51.014(a)(7)" :
  subdivisions denial = [7]

#claim "The appeal automatically stayed the commencement of trial" : b_staysTrial denial = true

#claim "Other trial-court proceedings were not automatically stayed" : b_staysAll denial = false

end Cases.C6473027
