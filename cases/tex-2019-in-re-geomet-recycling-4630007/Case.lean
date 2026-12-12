import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2019-in-re-geomet-recycling-4630007/case.md`,
formalized. -/

namespace Cases.C4630007

#date "the trial court denied the TCPA motion (date not stated)" (date 2018 3 1)

/-- The denial of Geomet's TCPA motion to dismiss. -/
def denial : Order :=
  { signed := date 2018 3 1, actionFiled := date 2017 10 1, motion := .tcpaDismissal,
    outcome := .denied }

#rules denial

#claim "The denial is appealable under § 51.014(a)(12)" : subdivisions denial = [12]

#claim "The appeal stays the commencement of a trial" : b_staysTrial denial = true

#claim "The appeal stays all other proceedings in the trial court" : b_staysAll denial = true

#rejected "Court of appeals: it may lift the stay so the trial court can hear a temporary injunction and contempt motion" :
  b_appealsCourtMayLiftStay denial = true

end Cases.C4630007
