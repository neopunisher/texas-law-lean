import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: Harris County Historical Commission bylaws (committees and markers)

Articles X (the fourteen standing committees) and XI (marker provisions) of
the Harris County Historical Commission (HCHC) bylaws, Order of 7-29-2021.
The commission's membership, officers and procedure are in
`TxLaw.Harris.Rules.BoardsHistoricalCommission`.

Written in three passes as in `TxLaw.Rules.Theft`. Lengths in tenths of an
inch; ages in years; periods in days.

Findings stated as theorems rather than settled silently:
* Art X § 11 (THC markers) holds two paragraphs on distributing a reviewed
  application. The first sends it "for comment or approval" and lets "a
  majority of the voting members sending approvals and/or no-responses"
  approve it, a disagreement going to the Executive Committee "for
  recommendation/approval"; the second sends it "for review and comment"
  only, a disagreement going to the Executive Committee "for resolution".
  Under the first, silence is assent, so an application approves itself when
  nobody answers (`silence_approves_thc_application`).
* Art X § 6 (county markers) instead needs "a majority vote at any lawfully
  convened meeting", so the same silence approves a state marker application
  and not a county one (`county_and_state_rules_differ`).
* Art X § 11 also lets the HCHC Chair approve a THC marker application and
  send it to THC directly, by-passing both committee and membership
  (`chair_bypass`).
* Art X § 2 (Budget Committee chair) and Art VII § 7 (Vice Chair) both
  present "a financial report at each quarterly meeting, as well as an annual
  report at the first quarterly meeting following the close of the fiscal
  year"; the first lists "anticipated", the second "planned" expenses
  (`two_financial_reports`).
* Website work is coordinated with the "Harris County Information Technology
  Center" in Art IX § 2 and Art X § 9 but with "Harris County Universal
  Services" in Art X § 14 (`website_partner_names_differ`).
* Art VII § 7 makes the Vice Chair a member of "the THC and Harris County
  Marker Review Committees"; Art X has a Marker Review Committee for THC
  Markers (§ 11) and a County Marker Committee (§ 6), but no "Harris County
  Marker Review Committee".

Not modelled: the THC marker categories and processing calendar, and the
HCHC Procedures Guide, which the bylaws leave to those documents. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BoardsHistoricalCommittees

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

/-- The standing committees of Art X, in its (alphabetical) order. -/
inductive Committee where
  | advisory | budget | cemetery | communityOutreach | continuingEducation | countyMarker
  | historicalSurvey | markerDedication | markerInventory | markerMentor | markerReviewThc
  | publicity | texasTreasure | website
  deriving DecidableEq, Repr

/-- Art X: the standing committees, §§ 1–14. -/
def standingCommittees : List Committee :=
  [.advisory, .budget, .cemetery, .communityOutreach, .continuingEducation, .countyMarker,
   .historicalSurvey, .markerDedication, .markerInventory, .markerMentor, .markerReviewThc,
   .publicity, .texasTreasure, .website]

/-- A member's answer to an e-mailed marker application. -/
inductive Reply where
  | approve | object | noResponse
  deriving DecidableEq, Repr

/-- Kinds of marker (Art XI). -/
inductive MarkerKind where
  | thc | county | interpretivePanel | supplemental
  deriving DecidableEq, Repr

/-- County marker sizes (Art XI § 2). -/
inductive Size where
  | large | medium | small
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Art X § 1: Advisory Committee -/

/-- Art X § 1: membership is the advisory members (Art IV § 5); chaired by the
Vice Chair; meets at least once a year; its recommendations are non-binding. -/
def advisoryMinMeetingsPerYear : Nat := 1
def advisoryBinding : Bool := false

def advisoryCommitteeOk (meetingsThisYear : Nat) : Bool :=
  meetingsThisYear ≥ advisoryMinMeetingsPerYear

/-! ### Art X § 2: Budget Committee -/

/-- Art X § 2: the annual budget, adopted by HCHC at a quarterly meeting, is
presented once a year to Commissioners Court; financial reports at each
quarterly meeting and an annual report at the first quarterly meeting after
the fiscal year; copies to the county auditor or precinct budget director on
request. -/
structure BudgetYear where
  adoptedAtQuarterly : Bool
  presentationsToHccc : Nat
  quarterlyReports : Nat
  annualReportAtFirstQuarterly : Bool
  deriving DecidableEq, Repr

def BudgetYear.ok (b : BudgetYear) : Bool :=
  b.adoptedAtQuarterly && b.presentationsToHccc == 1 && b.quarterlyReports ≥ 4 &&
    b.annualReportAtFirstQuarterly

/-- Who presents the quarterly financial report: the Budget Committee chair
(Art X § 2) and the Vice Chair (Art VII § 7). -/
inductive Reporter where
  | budgetChair | viceChair
  deriving DecidableEq, Repr

def quarterlyFinancialReporters : List Reporter := [.budgetChair, .viceChair]

/-- The expense heading each list uses ("anticipated" in Art X § 2,
"planned" in Art VII § 7). -/
def expenseHeading : Reporter → String
  | .budgetChair => "anticipated expenses"
  | .viceChair => "planned expenses"

/-! ### Art X § 3: Cemetery Committee -/

/-- Art X § 3: an HTC application is forwarded to THC after local review
for accuracy, appropriateness and completeness and a report to the
membership. -/
structure Review where
  accurate : Bool
  appropriate : Bool
  complete : Bool
  deriving DecidableEq, Repr

def Review.passes (r : Review) : Bool := r.accurate && r.appropriate && r.complete

def htcForwardable (r : Review) (reportedToMembership : Bool) : Bool :=
  r.passes && reportedToMembership

/-- Art X § 3: the committee "should seek to" hold a yearly cemetery
symposium (aspirational; one a year). -/
def cemeterySymposiaPerYear : Nat := 1

/-! ### Art X § 4: Community Outreach Committee -/

/-- Art X § 4: student programs are for grades four through twelve. -/
def studentGradeOk (grade : Nat) : Bool := 4 ≤ grade && grade ≤ 12

/-- Art X § 4: the committee keeps a speakers list. -/
def keepsSpeakersList : Bool := true

/-! ### Art X § 5: Continuing Education Committee -/

/-- Art X § 5: the kinds of resource it surveys and reports on. -/
inductive Resource where
  | traditionalMedia | electronicMedia | exhibitions | publicEvents | skilledPersons
  deriving DecidableEq, Repr

def surveyedResources : List Resource :=
  [.traditionalMedia, .electronicMedia, .exhibitions, .publicEvents, .skilledPersons]

/-- Art X § 5: its discoveries are shared with the Community Outreach
Committee. -/
def sharesWith : Committee := .communityOutreach

/-! ### Art X § 6: County Marker Committee -/

/-- Art X § 6, quoting the HCCC Resolution of May 8, 2012: county markers
differ from THC markers in shape, background (blue, not black) and case
(upper and lower, not all upper). -/
structure MarkerLook where
  thcShape : Bool
  blueBackground : Bool
  mixedCase : Bool
  deriving DecidableEq, Repr

def thcLook : MarkerLook := ⟨true, false, false⟩
def countyLook : MarkerLook := ⟨false, true, true⟩

/-- Art X § 6: a county marker application is approved by the committee and
then "by HCHC by a majority vote at any lawfully convened meeting".
`quorumPresent` is the meeting being lawfully convened. -/
def countyMarkerApproved (committee : Review) (quorumPresent : Bool) (yes present : Nat) : Bool :=
  committee.passes && quorumPresent && carries yes present

/-- Votes a county marker gets from an e-mail round: none; e-mail replies
are "comment or approval" but approval is at a meeting. -/
def countyMarkerByEmail (_replies : List Reply) : Bool := false

/-! ### Art X § 7: Historical Survey and Preservation Committee -/

/-- Art X § 7: threats to a property the committee identifies. -/
inductive Threat where
  | neglect | deterioration | lackOfMaintenance | insufficientFunds | vandalism
  | encroachingDevelopment | other
  deriving DecidableEq, Repr

/-- Art X § 7: it answers THC requests for information "via the HCHC Chair". -/
def thcRequestChannel : String := "HCHC Chair"

/-- A property is threatened if any adverse force is present. -/
def threatened (ts : List Threat) : Bool := !ts.isEmpty

/-! ### Art X § 8: Marker Dedication Committee -/

/-- Art X § 8: the dedication tasks. -/
inductive DedicationTask where
  | selectDate | program | inviteMembers | notifyOfficials | proclamations
  | dignitaries | installation | deadlines | calendarPosting
  deriving DecidableEq, Repr

def dedicationTasks : List DedicationTask :=
  [.selectDate, .program, .inviteMembers, .notifyOfficials, .proclamations,
   .dignitaries, .installation, .deadlines, .calendarPosting]

/-! ### Art X § 9: Marker Inventory and Maintenance Committee -/

/-- Art X § 9: the marker types inventoried. -/
inductive InventoryType where
  | thcSubject | rthl | htc | stateArcheological | nationalRegister | nationalLandmark
  | harrisCounty | otherRelevant
  deriving DecidableEq, Repr

def inventoried : List InventoryType :=
  [.thcSubject, .rthl, .htc, .stateArcheological, .nationalRegister, .nationalLandmark,
   .harrisCounty, .otherRelevant]

/-- Art X § 9: an annual report of markers to the HCHC Chair. -/
def inventoryReportsPerYear : Nat := 1

/-- Art X § 9 and Art IX § 2: website partner for the inventory. -/
def inventoryWebPartner : String := "Harris County Information Technology Center"

/-! ### Art X § 10: Marker Mentor Committee -/

/-- Art X § 10: workshop topics. Workshops are held "throughout the
appointment term" and coordinated with the Marker Review and Cemetery
Committees. -/
inductive WorkshopTopic where
  | funding | mentorSponsor | research | mechanics | thcProcess | dedications
  deriving DecidableEq, Repr

def mentorCoordinatesWith : List Committee := [.markerReviewThc, .cemetery]

/-! ### Art X § 11: Marker Review Committee for THC Markers -/

/-- Art X § 11, first paragraph: "Failure to respond by the requested
deadline will constitute acceptance"; "A majority of the voting members
sending approvals and/or no-responses will approve the application". Reading:
the application is approved when approvals plus non-responses exceed half the
voting members polled. -/
def acceptCount (rs : List Reply) : Nat := (rs.filter (· != .object)).length

def thcApprovedByEmail (rs : List Reply) : Bool := carries (acceptCount rs) rs.length

/-- Art X § 11: a "material disagreement" sends the application to the
Executive Committee. -/
def goesToExecutive (materialDisagreement : Bool) : Bool := materialDisagreement

/-- Art X § 11 (end): the HCHC Chair "may approve marker applications and
submit them directly to THC" when appropriate and necessary. -/
def thcSubmittable (committee : Review) (rs : List Reply) (chairDirect : Bool) : Bool :=
  chairDirect || (committee.passes && thcApprovedByEmail rs)

/-- Art X § 11: applications go to THC "during the annual processing period";
marker payments go directly from sponsor to THC, never through HCHC. -/
def paymentThroughHchc : Bool := false

/-! ### Art X § 12: Publicity Committee -/

/-- Art X § 12: press releases need the HCHC Chair's approval; internal
communications belong to the Corresponding Secretary. -/
def releaseOk (chairApproved : Bool) : Bool := chairApproved

def handlesInternal (publicity : Bool) : Bool := !publicity

/-! ### Art X § 13: Texas Treasure Business Award Committee -/

/-- A business for the Texas Treasure Business Award (Art X § 13). -/
structure Business where
  yearsContinuousInTexas : Nat
  independent : Bool
  forProfit : Bool
  texasOwned : Bool
  sameFamily : Bool
  buildingAge : Nat
  sameBuildingContinuously : Bool
  architecturalIntegrity : Bool
  deriving DecidableEq, Repr

/-- Art X § 13: at least 50 years' continuous operation in Texas, still
independent, for-profit and Texas-owned. -/
def ttbaEligible (b : Business) : Bool :=
  b.yearsContinuousInTexas ≥ 50 && b.independent && b.forProfit && b.texasOwned

/-- Art X § 13: "additional recognition" for the same family throughout, or
operation from a building at least 50 years old that keeps its
architectural integrity. -/
def ttbaAdditional (b : Business) : Bool :=
  ttbaEligible b &&
    (b.sameFamily || (b.sameBuildingContinuously && b.buildingAge ≥ 50 && b.architecturalIntegrity))

/-! ### Art X § 14: Website Committee -/

/-- Art X § 14: directed by the Executive Committee; coordinates with
"Harris County Universal Services". -/
def websitePartner : String := "Harris County Universal Services"

/-! ### Art XI: marker provisions -/

/-- Art XI § 1: who may hold a marker. Displaced or damaged THC markers (state
property) and county markers or panels must be in a county facility, never
with a third party; a new marker awaiting installation may be kept by the
applicant or the county. -/
inductive Holder where
  | countyFacility | applicant | thirdParty
  deriving DecidableEq, Repr

def storageOk (displacedOrDamaged : Bool) : Holder → Bool
  | .countyFacility => true
  | .applicant => !displacedOrDamaged
  | .thirdParty => false

/-- Art XI § 2: county marker sizes, width × height in tenths of an inch. -/
def dims : Size → Nat × Nat
  | .large => (270, 420)
  | .medium => (260, 305)
  | .small => (160, 250)

def area (s : Size) : Nat := (dims s).1 * (dims s).2

/-- Art XI § 2: a county marker conforms if cast aluminum alloy with raised
letters, one of the three sizes, brilliant blue, with the county logo. Costs
fall on the applicant or sponsor. -/
structure CountyMarker where
  castAluminum : Bool
  raisedLetters : Bool
  widthHeight : Nat × Nat
  brilliantBlue : Bool
  countyLogo : Bool
  deriving DecidableEq, Repr

def CountyMarker.conforms (m : CountyMarker) : Bool :=
  m.castAluminum && m.raisedLetters && m.brilliantBlue && m.countyLogo &&
    [Size.large, .medium, .small].any (fun s => dims s == m.widthHeight)

/-- Art XI § 2: who pays for a county marker. -/
def countyMarkerPayer : String := "applicant or sponsor"

/-- Art XI § 3: an interpretive panel differs in shape and material from THC
and county markers and shows Harris County's and HCHC's logo. -/
structure Panel where
  differentShape : Bool
  differentMaterial : Bool
  illustrationsAndText : Bool
  logos : Bool
  deriving DecidableEq, Repr

def Panel.conforms (p : Panel) : Bool :=
  p.differentShape && p.differentMaterial && p.illustrationsAndText && p.logos

/-- Art XI § 4: a heritage trail's annual plan and budget, proposed by the
chair of an ad hoc Panel Committee, needs HCHC members' approval before it
becomes a line item in the HCHC budget. -/
def trailLineItem (membersApproved : Bool) : Bool := membersApproved

/-- Art XI §§ 5–6: replacement and supplemental markers are the joint work of
the Marker Review and the Marker Inventory and Maintenance Committees. -/
def jointCommittees : List Committee := [.markerReviewThc, .markerInventory]

/-- Art XI § 6: what a supplemental marker records. -/
inductive SupplementReason where
  | locationChange | factualChange
  deriving DecidableEq, Repr

/-! ## 3. Statements -/

theorem fourteen_standing : standingCommittees.length = 14 := rfl

/-- When no member answers, a THC marker application is approved. -/
theorem silence_approves_thc_application (n : Nat) (h : n > 0) :
    thcApprovedByEmail (List.replicate n .noResponse) = true := by
  unfold thcApprovedByEmail acceptCount carries
  simp
  omega

/-- The same silence never approves a county marker, which needs a vote at a
meeting. -/
theorem county_and_state_rules_differ :
    thcApprovedByEmail [.noResponse, .noResponse, .noResponse] = true ∧
      countyMarkerByEmail [.noResponse, .noResponse, .noResponse] = false := by decide

/-- A single objection among three does not stop a THC application. -/
example : thcApprovedByEmail [.object, .noResponse, .approve] = true := by decide
example : thcApprovedByEmail [.object, .object, .noResponse] = false := by decide

/-- The Chair can send a THC application that failed committee review. -/
theorem chair_bypass (r : Review) (rs : List Reply) : thcSubmittable r rs true = true := by
  simp [thcSubmittable]

theorem two_financial_reports :
    quarterlyFinancialReporters.length = 2 ∧
      expenseHeading .budgetChair ≠ expenseHeading .viceChair := by decide

theorem website_partner_names_differ : websitePartner ≠ inventoryWebPartner := by decide

theorem county_marker_looks_different : countyLook ≠ thcLook := by decide

theorem sizes_ordered : area .small < area .medium ∧ area .medium < area .large := by decide

example : (CountyMarker.mk true true (260, 305) true true).conforms = true := by decide
example : (CountyMarker.mk true true (270, 305) true true).conforms = false := by decide

/-- A damaged marker is never left with a third party or the applicant. -/
theorem damaged_stays_with_county (h : Holder) (hok : storageOk true h = true) :
    h = .countyFacility := by
  cases h <;> simp_all [storageOk]

theorem grades_four_to_twelve :
    studentGradeOk 3 = false ∧ studentGradeOk 4 = true ∧ studentGradeOk 12 = true ∧
      studentGradeOk 13 = false := by decide

/-- Additional TTBA recognition presupposes basic eligibility. -/
theorem additional_implies_eligible (b : Business) (h : ttbaAdditional b = true) :
    ttbaEligible b = true := by
  unfold ttbaAdditional at h; simp at h; simp [h.1]

example : ttbaEligible ⟨49, true, true, true, true, 80, true, true⟩ = false := by decide
example : ttbaAdditional ⟨50, true, true, true, false, 50, true, true⟩ = true := by decide

/-- A county marker needs a meeting with a quorum; committee approval and a
majority of the absent do not suffice. -/
theorem county_marker_needs_meeting (r : Review) (y p : Nat) :
    countyMarkerApproved r false y p = false := by simp [countyMarkerApproved]

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(3, "Section_1_Advisory_Committee"),
   (3, "Section_2_Budget_Committee"),
   (3, "Section_3_Cemetery_Committee"),
   (3, "Section_4_Community_Outreach_Committee"),
   (3, "Section_5_Continuing_Education_Committee"),
   (3, "Section_6_County_Marker_Committee"),
   (3, "Section_7_Historical_Survey_And_Preservation_Committee"),
   (3, "Section_8_Marker_Dedication_Committee"),
   (3, "Section_9_Marker_Inventory_And_Maintenance_Committee"),
   (3, "Section_10_Marker_Mentor_Committee"),
   (3, "Section_11_Marker_Review_Committee_For_THC_Markers"),
   (3, "Section_12_Publicity_Committee"),
   (3, "Section_13_Texas_Treasure_Business_Award_Committee"),
   (3, "Section_14_Website_Committee"),
   (3, "Section_1_Marker_Storage"),
   (3, "Section_2_Harris_County_Historical_Markers"),
   (3, "Section_3_Harris_County_Historical_Interpretive_Panels"),
   (3, "Section_4_Heritage_Trails"),
   (3, "Section_5_Marker_Replacement"),
   (3, "Section_6_Supplemental_Markers")]

#guard countyCitesExist countyCites

def cites : List (Code × String) := [(.LG, "318.006")]

#guard citesExist cites

end TxLaw.Harris.Rules.BoardsHistoricalCommittees
