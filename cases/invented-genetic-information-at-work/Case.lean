import TxLaw.Cases.Harness
import TxLaw.Rules.OC.GeneticInformation
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.OC.GeneticInformation

/-! The invented facts of `cases/invented-genetic-information-at-work/case.md`, formalized. -/

namespace Cases.InventedGeneticInformationAtWork

#date "the acts were done" (date 2025 3 10)

def company : Actor := .employer { weeksWith15 := 52 }

def cancerVariantTest : Test := { statisticallyIncreasedRisk := true, predisposition := true }
def resultInfo : Info := { fromDetermination := true, fromTestResult := true }
def historyOnly : Info := { fromFamilyHistory := true }
def healthPolicy : Plan := {}
def sample : Sample := { purposeAccomplished := true }

#rules cancerVariantTest
#rules healthPolicy

#claim "The test is a genetic test for an employer" :
  geneticTest .employment cancerVariantTest = true

#claim "Refusing to hire on the result is an unlawful employment practice" :
  unlawfulEmploymentPractice company .hireOrDischarge .geneticInformation = true

#claim "Refusing to hire for withholding a family history is not one under § 21.402" :
  unlawfulEmploymentPractice company .hireOrDischarge .refusedFamilyHistory = false

#claim "The board may not deny a license for refusing a test" :
  licensingForbidden .denyApplication (.refusal .submitToTest) = true

#claim "§ 58.051 does not forbid a denial on the test's results" :
  licensingForbidden .denyApplication .testResults = false

#claim "Family history is not genetic information under ch. 546" :
  geneticInformation .healthPlan historyOnly = false

#claim "§ 546.052 does not forbid raising the premium on family history" :
  insurerForbidden healthPolicy .raisePremium historyOnly false = false

#claim "§ 546.052 forbids raising it on the test result" :
  insurerForbidden healthPolicy .raisePremium resultInfo false = true

#claim "§ 546.103(a) permits disclosure under a court order" :
  mayDisclose .healthPlan { exception := some .courtOrder } = true

#claim "§ 546.102(c) does not permit the issuer to redisclose without authorization" :
  issuerMayRedisclose false .other true = false

#claim "The laboratory must destroy the sample" : mustDestroyPromptly sample = true

end Cases.InventedGeneticInformationAtWork
