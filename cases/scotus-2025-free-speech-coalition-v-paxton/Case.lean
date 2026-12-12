import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AgeVerification
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.AgeVerification

/-! Free Speech Coalition, Inc. v. Paxton, 606 U.S. 461 (2025), No. 23-1122. See case.md. -/

namespace Cases.Scotus2025FreeSpeechCoalitionVPaxton

#date "H.B. 1181 took effect (the challenge was brought before enforcement)" (date 2023 9 1)
def committed : Day := date 2023 9 1

/-- A stand-in for the class of site the statute reaches, not a party's site:
two of every three units harmful to minors. -/
def coveredSite : Site :=
  { entity := .corporation
    publishesOrDistributes := true
    knowingAndIntentional := true
    harmfulUnits := 2
    totalUnits := 3 }

/-- The methods the Court called legitimate. -/
def idGate : Gate :=
  { routes := [.systemGovernmentID, .systemTransactionalData .otherExchangeRecords true]
    refusesUnder18 := true }

def noGate : Gate := { routes := [], refusesUnder18 := false }

def searchEngine : Access :=
  { role := .searchEngine, solelyProvidesAccess := true, responsibleForCreation := false }

def oneDayWithAMinor : PenaltyFacts := { daysInViolation := 1, minorsAccessed := 1 }

#rules coveredSite idGate committed

#claim "A covered website must use reasonable age verification methods" :
  siteMustVerifyOn committed coveredSite = some true

#claim "Government-issued identification and transactional data are permitted methods" :
  reasonableMethod .systemGovernmentID = true ∧
    reasonableMethod (.systemTransactionalData .otherExchangeRecords true) = true

#claim "A covered site using those methods is not in violation" :
  siteViolatesOn committed coveredSite idGate = some false

#claim "A covered site with no check falls short of the requirement the Court upheld" :
  siteViolatesOn committed coveredSite noGate = some true

#claim "On the day the Act took effect the district court's order, not yet stayed, was in force" :
  verificationOrderInForceOn committed = true

#claim "Up to $10,000 a day, and up to $250,000 more if a minor gets access" :
  penaltyCeiling oneDayWithAMinor = 260_000_00

#claim "Search engines are exempted" : s129B005b searchEngine = true

end Cases.Scotus2025FreeSpeechCoalitionVPaxton
