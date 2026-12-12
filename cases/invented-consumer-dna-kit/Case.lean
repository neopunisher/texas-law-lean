import TxLaw.Cases.Harness
import TxLaw.Rules.BC.GeneticTesting
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.BC.GeneticTesting

/-! The invented facts of `cases/invented-consumer-dna-kit/case.md`, formalized. -/

namespace Cases.InventedConsumerDnaKit

#date "the disclosures were made" (date 2025 3 10)

def kitSeller : Entity :=
  { offersTestingToConsumers := true, offersToTexasResidents := true,
    dataFromDtcProduct := true, providedByIndividual := true,
    dataFromOwnProducts := true, providedByTexasResident := true }

def ordinaryTesting : Activity := {}
def orderedByPhysician : Activity := { throughHealthCareProvider := true }

def toPolice : Disclosure := { recipient := .government, warrant := true }

def toLifeInsurer : Disclosure :=
  { recipient := .insurer, consent := { express := true } }

def practices : Practices :=
  { securityProgram := true, privacyOverview := true, privacyNotice := true,
    priorInformation := true, accessProcess := true, deleteProcess := true,
    destroyProcess := false }

#rules kitSeller ordinaryTesting
#rules toPolice

#claim "Ch. 503A applies to the kit seller" : applies kitSeller ordinaryTesting = true

#claim "It does not apply to testing offered through a health care provider" :
  applies kitSeller orderedByPhysician = false

#claim "The disclosure on a warrant is not prohibited by § 503A.007(a)" :
  prohibited007 toPolice = false

#claim "§ 503A.003 read alone forbids it" :
  breaches003 toPolice.isTestResults toPolice.consent = true

#claim "Read together (assumed), the warrant disclosure is lawful" :
  unlawfulDisclosure toPolice = false

#claim "Spoken consent does not let a life insurer have the data" :
  prohibited007 toLifeInsurer = true

#claim "A written consent alone would still not let the insurer have it" :
  unlawfulDisclosure { recipient := .insurer, consent := { written := true, express := true } }
    = true

#claim "Third-party marketing on genetic data needs a consent nobody gave (assumed reading)" :
  consent006Met .thirdPartyMarketingOnData {} = false

#claim "The one missing duty is destruction of the sample" :
  missingDuties practices = ["503A.005(c)(3) destruction of sample"]

#claim "Three violations carry at most $7,500" : maxCivilPenalty 3 = 7_500_00

end Cases.InventedConsumerDnaKit
