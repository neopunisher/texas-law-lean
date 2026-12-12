import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AgeVerification
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.AgeVerification

/-! An invented example, not a real case. See case.md. -/

namespace Cases.InventedAgeVerification

#date "the sites and apps were operating (invented)" (date 2025 10 1)
def committed : Day := date 2025 10 1

def videoSite : Site :=
  { entity := .limitedLiabilityCompany
    publishesOrDistributes := true
    knowingAndIntentional := true
    harmfulUnits := 6_000
    totalUnits := 10_000 }

def forum : Site := { videoSite with harmfulUnits := 2_000 }

def buttonGate : Gate := { routes := [.selfDeclaration], refusesUnder18 := true }

def vendorGate : Gate := { routes := [.systemGovernmentID], refusesUnder18 := true }

def vendorKeeps : Retention :=
  { verifier := .thirdParty, retainsIdentifyingInformation := true, instances := 12 }

def noNotices : Notices := { landingPagePoint := 0, everyPagePoint := 0 }

def thirtyDays : PenaltyFacts :=
  { daysInViolation := 30, retentionInstances := 12, minorsAccessed := 2 }

def faceSwapApp : Tool :=
  { entity := .corporation
    websiteWithPublicTool := false
    publiclyAvailableApplication := true
    canCreateHarmful := true
    canCreateArtificial := true }

def limitedApp : Tool :=
  { faceSwapApp with
    termsProhibitArtificial := true
    acknowledgedBeforeAccess := true
    safeguards := [.filteringLikelySexualMaterial] }

def coworker : Source := { age := 30, consentedFace := false, consentedBody := false }

def travisSuit : Suit :=
  { broughtByAttorneyGeneral := true
    believesKnowingViolation := true
    inPublicInterest := true
    county := "Travis" }

def harrisSuit : Suit := { travisSuit with county := "Harris" }

#rules videoSite buttonGate committed
#rules faceSwapApp coworker committed

#claim "The video site had to verify age" : siteMustVerifyOn committed videoSite = some true

#claim "An 'I am 18' button does not do it" :
  siteViolatesOn committed videoSite buttonGate = some true

#claim "A vendor's government ID check meets the verification requirement" :
  siteViolatesOn committed videoSite vendorGate = some false

#claim "The vendor's keeping copies of IDs violates the no-retention rule" :
  s129B002bSite videoSite vendorKeeps = true

#claim "30 days, 12 retentions and minors getting in: at most $670,000" :
  penaltyCeiling thirtyDays = 670_000_00

#claim "The forum, one fifth harmful material, owes no verification" :
  siteMustVerifyOn committed forum = some false

#claim "The missing warnings fall short of the words" :
  warningsTextViolatedOn committed videoSite noNotices = some true

#claim "The missing warnings cannot be enforced" :
  warningsEnforceableOn committed videoSite noNotices = some false

#claim "The unrestricted face-swap app had to verify its users' age" :
  toolMustVerifyOn committed faceSwapApp = some true

#claim "Using the coworker without consent was a violation" :
  sourceViolationOn committed faceSwapApp coworker = some true

#claim "The app with the prohibition and filter owes neither duty" :
  toolMustVerifyOn committed limitedApp = some false ∧
    sourceViolationOn committed limitedApp coworker = some false

#claim "Before 1 September 2025 neither app duty existed" :
  toolMustVerifyOn (date 2025 8 31) faceSwapApp = some false ∧
    sourceViolationOn (date 2025 8 31) faceSwapApp coworker = some false

#claim "The suit may be brought in Travis County, not in Harris County" :
  s129B006a travisSuit = true ∧ s129B006a harrisSuit = false

end Cases.InventedAgeVerification
