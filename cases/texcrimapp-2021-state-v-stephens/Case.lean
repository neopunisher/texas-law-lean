import TxLaw.Cases.Harness
import TxLaw.Rules.EL.AttorneyGeneralProsecution
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.EL.AttorneyGeneralProsecution

/-! The facts of `cases/texcrimapp-2021-state-v-stephens/case.md`, formalized. -/

namespace Cases.StateVStephens

#date "the offenses were committed (in the 2016 campaign)" (date 2016 11 8)
def committed : Day := date 2016 11 8

/-- Count I: tampering with a governmental record (Penal Code § 37.10) by the way
a $5,000 cash contribution was reported. The District Attorney declined to
prosecute. -/
def countI : Charge := { offense := (.PE, "37.10") }

/-- Counts II and III: accepting cash contributions over $100 (Election Code
§ 253.033). -/
def countII : Charge := { offense := (.EL, "253.033") }

/-- The same count had the District Attorney asked for the Attorney General's help. -/
def countIIOnRequest : Charge := { countII with localRequestOrDeputization := true }

/-- Count I with the District Attorney's consent, and a hypothetical Medicaid
record with and without it, to separate the two conditions of § 37.10(i). -/
def countIOnRequest : Charge := { countI with localRequestOrDeputization := true }
def medicaidTamperingOnRequest : Charge := { countIOnRequest with involvesMedicaid := true }
def medicaidTamperingAlone : Charge := { countI with involvesMedicaid := true }

#rules countI committed
#rules countII committed

#claim "Section 273.021's words reach counts II and III" :
  textAuthorizes committed countII = true

#claim "CCA: the Attorney General may not prosecute counts II and III" :
  mayProsecute committed countII = false

#claim "CCA: the Attorney General may not prosecute count I (Penal Code § 37.10)" :
  mayProsecute committed countI = false

#claim "CCA: under § 37.10 the Attorney General's jurisdiction does not reach count I, even with consent" :
  s37_10i countI = false ∧ s37_10i countIOnRequest = false

#claim "CCA: a Medicaid record under § 37.10 needs both the Medicaid link and the consent" :
  s37_10i medicaidTamperingOnRequest = true ∧ s37_10i medicaidTamperingAlone = false

#rejected "Court of appeals: the Attorney General may prosecute counts II and III on his own authority" :
  aloneEnforceable committed countII = true

#rejected "Court of appeals: he may prosecute the count I tampering charge" :
  aloneEnforceable committed countI = true

#claim "CCA: with the local prosecutor's request the Attorney General may take part" :
  mayProsecute committed countIIOnRequest = true

end Cases.StateVStephens
