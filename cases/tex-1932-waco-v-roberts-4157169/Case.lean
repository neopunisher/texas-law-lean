import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1932-waco-v-roberts-4157169/case.md`, formalized. -/

namespace Cases.C4157169

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the channel was cut" (date 1924 1 1)

/-- The new creek channel and embankment that flooded the property. -/
def channel : Harm :=
  { taker := .politicalSubdivision, knewDamageSubstantiallyCertain := true, forPublicUse := true }

/-- Thirty days allowed; no claim presented in that time. -/
def charterNotice : Notice := { daysAllowed := 30, daysTaken := 31, takingClaim := true }

#rules channel

#rules charterNotice

#claim "The flooding was a taking or damaging compensable under art. I § 17" :
  compensableHarm channel = true

#claim "The city could not take before paying or depositing the money" :
  mayTakePossession false false false false = false

#claim "The thirty-day charter notice does not bar the suit for the taking" :
  noticeBars charterNotice = false

end Cases.C4157169
