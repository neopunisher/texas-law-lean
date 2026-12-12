import TxLaw.Cases.Harness
import TxLaw.Rules.HS.Abortion
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.HS.Abortion

/-! The facts of `cases/tex-2024-state-v-zurawski/case.md`, formalized. -/

namespace Cases.Tex2024StateVZurawski

#date "the appeal was decided; the injunction looked forward" (date 2024 5 31)
def committed : Day := date 2024 5 31

/-- A physician's abortion for rupture of membranes before viability: the
court's example of preterm pre-labor rupture, at Ms. Zurawski's seventeen
weeks. -/
def forRupture : Act :=
  { byLicensedPhysician := true, respondsTo := .previableRupture,
    treatedWithReasonableMedicalJudgment := true }

/-- The experts agreed an abortion is recommended to prevent death or serious
bodily injury; not imminent, nothing yet impaired. -/
def rupture : Judgments :=
  [{ physicalCondition := true, fromPregnancy := true, lifeThreatening := true,
     riskOfDeath := true, riskOfImpairment := true, imminent := false, alreadyImpaired := false }]

def manner : Manner := {}

/-- An abortion for a fatal fetal diagnosis (anencephaly, Ms. Casiano's) with no
life-threatening condition of the mother. -/
def forDiagnosis : Act := { byLicensedPhysician := true, fetalDiagnosis := true }

/-- An "unsafe" pregnancy that is not a life-threatening condition. -/
def unsafeOnly : Judgments :=
  [{ physicalCondition := true, fromPregnancy := true, lifeThreatening := false,
     riskOfDeath := false, riskOfImpairment := false }]

#rules forRupture committed rupture manner

#claim "An abortion for preterm pre-labor rupture of membranes is within the exception, before death is imminent or harm is done" :
  violates170AOn committed forRupture rupture manner = false

#claim "The Legislature since gave a separate defense for that diagnosis (H.B. 3058)" :
  hb3058Defence committed forRupture = true ∧
    offense170AOn committed forRupture [] manner = none

#claim "One reasonably prudent physician's judgment is enough: the State must prove none would have concluded it" :
  violates170AOn committed forRupture
    (rupture ++ [{ physicalCondition := true, fromPregnancy := true, lifeThreatening := false,
                   riskOfDeath := false, riskOfImpairment := false }]) manner = false

#claim "A fetal diagnosis does not permit an abortion where the mother's condition is not life-threatening" :
  violates170AOn committed forDiagnosis unsafeOnly manner = true

#claim "Coupled with a life-threatening condition of the mother, the abortion is permitted despite the diagnosis being of the child" :
  violates170AOn committed forDiagnosis rupture manner = false

#rejected "Injunction: a good-faith judgment is enough" :
  violates170AOn committed { byLicensedPhysician := true, goodFaithBelief := true } [] manner = false

#rejected "Injunction: any complication that makes continuing the pregnancy unsafe" :
  violates170AOn committed { byLicensedPhysician := true } unsafeOnly manner = false

#rejected "Injunction: a fetus unlikely to survive and sustain life after birth" :
  violates170AOn committed forDiagnosis [] manner = false

#claim "A woman who obtains an abortion cannot be prosecuted" :
  offense170AOn committed { byThePregnantWoman := true } [] manner = none

#claim "The Attorney General may not enforce the Heartbeat Act" :
  barredBy207On committed .attorneyGeneral .civilAction .subchapterH = true

/- The court's summary, taken as a rule for every case: once (b)(2) is found,
the physician may perform the abortion, however it is done. -/
#disputed "A physician may perform an abortion if, exercising reasonable medical judgment, the physician determines that the (b)(2) condition exists"
  "The text then in force also required former (b)(3), the manner giving the unborn child the best chance unless riskier; footnote 38 says the opinion's paraphrases do not supplant the text" :
  violates170AOn committed forRupture rupture { bestChanceForChild := false } = false

end Cases.Tex2024StateVZurawski
