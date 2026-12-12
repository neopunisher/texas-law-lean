import TxLaw.Cases.Harness
import TxLaw.Rules.HS.Abortion
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.HS.Abortion

/-! The facts of `cases/tex-2023-in-re-state-cox/case.md`, formalized. -/

namespace Cases.Tex2023InReStateCox

#date "the mandamus was decided; the proposed abortion was prospective" (date 2023 12 11)
def committed : Day := date 2023 12 11

/-- The abortion proposed for Ms. Cox: by her physician, about twenty weeks,
after a diagnosis of trisomy 18; the physician pleaded a good-faith belief. -/
def proposed : Act :=
  { byLicensedPhysician := true, fetalDiagnosis := true, goodFaithBelief := true }

/-- What the verified pleading asserted (the opinion, p. 2). -/
def pleading : Pleading :=
  { assertsGoodFaithBelief := true
    assertsReasonableMedicalJudgment := false
    assertsLifeThreateningCondition := false
    -- the opinion does not say; taken in the pleading's favor, so it decides nothing
    assertsArisingFromPregnancy := true
    assertsRiskWithoutAbortion := false }

/-- No finding by anyone that reasonable medical judgment sees the condition. -/
def not_shown : Judgments := []
def manner : Manner := {}

/-- Not a fact of the case: the situation the court says would need no court
order. A qualifying condition that is not imminent. -/
def ifShown : Judgments :=
  [{ physicalCondition := true, fromPregnancy := true, lifeThreatening := true,
     riskOfDeath := false, riskOfImpairment := true, imminent := false }]

#rules proposed committed not_shown manner pleading

#claim "The pleading did not assert what the exception requires" :
  pleadingShowsB2On committed pleading = false

#rejected "Trial court: on a good-faith belief the abortion falls within the medical exception" :
  violates170AOn committed proposed not_shown manner = false

#claim "If reasonable medical judgment finds the condition, the law does not prohibit the abortion, imminent or not" :
  violates170AOn committed proposed ifShown manner = false

#claim "Not every doctor need reach the same conclusion" :
  violates170AOn committed proposed
    (ifShown ++ [{ physicalCondition := false, fromPregnancy := false, lifeThreatening := false,
                   riskOfDeath := false, riskOfImpairment := false }]) manner = false

#claim "The Attorney General has no authority to enforce subchapter H of chapter 171" :
  barredBy207On committed .attorneyGeneral .civilAction .subchapterH = true

#claim "The Attorney General's civil penalty under chapter 170A (at least $100,000) would attach to this abortion outside the exception" :
  civilPenaltyMinimumOn committed proposed not_shown manner = 100_000_00

end Cases.Tex2023InReStateCox
