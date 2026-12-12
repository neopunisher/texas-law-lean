import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AgeVerification
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.AgeVerification

/-! Free Speech Coalition, Inc. v. Paxton, 95 F.4th 263 (5th Cir. 2024), No. 23-50627. See case.md. -/

namespace Cases.Ca52024FreeSpeechCoalitionVPaxton

#date "H.B. 1181 took effect (the challenge was brought before enforcement)" (date 2023 9 1)
def committed : Day := date 2023 9 1

/-- A stand-in for the class of site the statute reaches, not a party's site. -/
def coveredSite : Site :=
  { entity := .corporation
    publishesOrDistributes := true
    knowingAndIntentional := true
    harmfulUnits := 2
    totalUnits := 3 }

def noGate : Gate := { routes := [], refusesUnder18 := false }

def noNotices : Notices := { landingPagePoint := 0, everyPagePoint := 0 }

/-- Every notice shown, in 14-point. -/
def allNotices : Notices :=
  { landingPagePoint := 14, advertisementPoint := some 14, everyPagePoint := 14 }

/-- The advertisements carry the warnings in smaller type. -/
def smallAdNotices : Notices := { allNotices with advertisementPoint := some 12 }

def vendorKeeps : Retention := { verifier := .thirdParty, retainsIdentifyingInformation := true }

def onceEach : PenaltyFacts :=
  { daysInViolation := 1, retentionInstances := 1, minorsAccessed := 1 }

#rules coveredSite noNotices committed

#claim "The words require age verification: a site with no check is in violation" :
  siteViolatesOn committed coveredSite noGate = some true

#claim "The district court's order was in force on 1 September 2023 and stayed from 19 September" :
  verificationOrderInForceOn committed = true ∧
    verificationOrderInForceOn (date 2023 9 19) = false

#claim "The words require the warnings: a site without them falls short of § 129B.004" :
  warningsTextViolatedOn committed coveredSite noNotices = some true

#claim "The warnings may not be enforced: the injunction is affirmed as to them" :
  warningsEnforceableOn committed coveredSite noNotices = some false

#claim "The words ask for 14-point warnings on advertisements too" :
  warningsTextViolatedOn committed coveredSite smallAdNotices = some true ∧
    warningsTextViolatedOn committed coveredSite allNotices = some false

#claim "Whoever performs the verification may not retain identifying information" :
  s129B002bSite coveredSite vendorKeeps = true

#claim "$10,000 a day, $10,000 an instance of retention, and $250,000 for a minor's access, at most" :
  penaltyCeiling onceEach = 270_000_00

end Cases.Ca52024FreeSpeechCoalitionVPaxton
