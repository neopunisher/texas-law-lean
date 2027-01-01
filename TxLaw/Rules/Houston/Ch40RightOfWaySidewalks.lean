import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 40, Articles XXI–XXII: facilities in the
# public right-of-way, and the Sidewalk Network Ordinance

Written from the printed code (Supplement No. 92), §§ 40-481 to 40-582. Written out:
for facilities in the right-of-way, the authorization offense (§ 40-482); the
permit clocks: 180 days to withdrawal, 30 days to resubmit, 90 days to decide,
14 days to appeal, noon the next business day after emergency work, five
business days to report a new attacher (§ 40-483); approvals in design and
historic districts, underground utility districts and parks (§§ 40-484 to
40-488); the 300-foot preference (§ 40-489); signs of at most 4 by 6 inches
unless law or the director requires otherwise (§ 40-491); graffiti in 14 days (§ 40-492); no generators (§ 40-493); 14 days'
notice of routine work (§ 40-495); interference (§ 40-496); decorative poles
(§ 40-497); abandonment after 90 days (§ 40-498); the removal clocks (§ 40-499);
fees by January 31 (§ 40-501); strict liability and the $500 fine
(§§ 40-502, 40-503); Local Government Code § 283.057 indemnity (§ 40-504); and
grandfathering (§ 40-505). For sidewalks: the thirteen triggers (§ 40-553), the
two ways to comply (§ 40-554), the 15-business-day review (§ 40-555), the
required sidewalk and its nine exceptions (§ 40-556), the eight-foot clearance
(§ 40-557), the unanimous committee (§ 40-558), modifications (§ 40-559), the
fee-in-lieu tests (§§ 40-560, 40-561), the penalty (§ 40-562), and the fund's
70 percent rule, ten-plus-five-year clock and refund (§ 40-581).

What the text leaves open. Some points are stated as theorems. The drafting errors
in §§ 40-485, 40-486(c), 40-552 and 40-561(c) are readings of the printed text that
the kernel does not check: the theorems named beside them only confirm that the
sections are among those read, that two spellings differ, or that two modelled
clocks are both 15 business days.

* **Fourteen days to finish what may start on day thirty.** § 40-499(b): removal
  must "commence" within 10 days for violations of §§ 40-494 and 40-496 and
  within 30 days for others, but must be complete "by the 14th day after
  receiving notice", "unless otherwise approved by the director". For other
  violations, an owner who starts on day 20 is timely in starting and, without
  the director's approval, late in finishing (`removal_clocks_conflict`,
  `commence_allowance_idle`). The director's approval can reconcile the two in a
  given case, but the text itself does not.
* **"Historic districts designated under section 40-484".** § 40-486(c); § 40-484
  is about design districts and designates nothing; historic
  districts are defined in § 40-481 by reference to Local Government Code chapter
  284 (noted beside `historic_district_reference`).
* **Section 40-485 cites itself.** (c) admits "An entity described in subsection
  40-485", naming no subsection (the entities are in (b)), and (e) tells council
  to act "consistent with the criteria of subsection (b)", while the criteria are
  in (d) (noted beside `design_district_cross_references`).
* **"Whichever is greater" across units.** § 40-553(a)(7): reconstruction of "more
  than ten parking spaces or 25% of the total area, whichever is greater". With
  uniform spaces the two compare; the trigger is then the larger
  (`parking_reconstruction_threshold`).
* **A refund owed to one person, claimed by another.** § 40-581(f) makes the
  "current property owner" entitled to the refund, mails the notice to "the
  applicant's name and address", and bars the claim unless "The applicant"
  responds within a year. When the lot has been sold, the owner entitled is not
  the person who can claim (`refund_owner_vs_applicant`).
* **"Received by the director".** § 40-561(c) counts 15 business days from receipt
  "by the director"; Article XXII defines no director (it is administered by the
  planning official), and § 40-559(f) counts from submission "to the planning
  official" (noted beside `fee_review_clock_reference`).
* **"MOO official".** § 40-552 defines a "MOO official"; §§ 40-551, 40-558 use "MOD
  official" (noted beside `mod_official_typo`).
* **Section 40-583 is missing.** The reserved range ends at § 40-580, §§ 40-581 and
  40-582 follow, and the next reserved range starts at § 40-584
  (`sec_40_583_not_in_data`). Nothing in the article cites § 40-583, so this is
  a numbering gap in the printed code (or a section lost in extraction), with
  no effect on the rules written out here.

Choices, each marked "**A choice:**" where made: "within N days" includes day N.
Years are calendar years (§ 1-2 "Year, month").

Not modelled: the definitions (§§ 40-481, 40-552) except as used; the director's
rulemaking (§ 40-502(a)) and stop-work orders (§ 40-500); covering wires
(§ 40-490); maintenance and environmental duties (§ 40-494); the article's scope
and administration (§ 40-551); the contents of a sidewalk plan (§ 40-555(a));
fund administration (§ 40-582). Design-manual widths are inputs. Judgment
standards ("imminent danger", "technically or otherwise infeasible",
"disproportionate") are Bool inputs. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch40RightOfWaySidewalks

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 40-481 adopts Local Government Code chapter 284's definitions; § 40-495(a)(2)
uses § 284.157's "substantially similar"; § 40-504 applies § 283.057; § 40-551(e)
makes sidewalk duties subject to chapter 212's proportionality review. -/
def cites : List (Code × String) :=
  [(.LG, "284.002"), (.LG, "284.157"), (.LG, "283.057"), (.LG, "212.904")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["40-482", "40-483", "40-484", "40-485", "40-486", "40-487", "40-488", "40-489",
   "40-491", "40-492", "40-493", "40-495", "40-496", "40-497", "40-498", "40-499",
   "40-501", "40-502", "40-503", "40-504", "40-505",
   "40-553", "40-554", "40-555", "40-556", "40-557", "40-558", "40-559", "40-560",
   "40-561", "40-562", "40-581"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Article XXI: facilities in the public right-of-way -/

/-- § 40-505(a): the article "does not apply to facilities installed ... before
the passage of this article under a franchise, license, and other agreements". -/
def articleApplies (preexistingUnderAgreement : Bool) : Bool := !preexistingUnderAgreement

/-- § 40-482(a)–(b): facilities need authorization by law or an agreement; a
collocation on a city pole needs an agreement. -/
def placementOffense (authorizedByLaw agreement collocatesOnCityPole : Bool) : Bool :=
  (!authorizedByLaw && !agreement) || (collocatesOnCityPole && !agreement)

/-- § 40-483(c): an application may be treated as withdrawn if information is not
received "within 180 days after the date the director sends notice". -/
def mayTreatWithdrawn (noticeDay today : Nat) (received : Bool) : Bool :=
  !received && noticeDay + 180 < today

/-- § 40-483(i): resubmission "not later than 30th day after the date on the
director's denial document" without a new fee; decision "not later than the 90th
day" after receipt. -/
def freeResubmission (denialDay resubmitDay : Nat) : Bool := resubmitDay ≤ denialDay + 30
def resubmissionDecisionTimely (receivedDay decidedDay : Nat) : Bool := decidedDay ≤ receivedDay + 90

/-- § 40-483(j): an appeal "not more than 14 days after the date the written notice". -/
def facilityAppealTimely (noticeDay requestDay : Nat) : Bool := requestDay ≤ noticeDay + 14

/-- § 40-483(k): emergency repair without a permit, applying "not later than noon
the next city business day", "except if the work performed falls under section
40-495(a)" (routine maintenance, like-size node replacement, micro node work), for
which no application is due under this clause. Hours counted from midnight
starting the work day; `nextBusinessDayStart` is the hour the next business day
begins. -/
def emergencyPermitTimely (nextBusinessDayStart applicationHour : Nat)
    (fallsUnder40495a : Bool := false) : Bool :=
  fallsUnder40495a || applicationHour ≤ nextBusinessDayStart + 12

/-- § 40-483(m): a new attacher reported "within five business days". -/
def attacherNoticeTimely (businessDays : Nat) : Bool := businessDays ≤ 5

/-- §§ 40-484, 40-486, 40-487, 40-488: written approvals needed before
installing in a design district with decorative poles, a historic district, at or
above ground in an underground utility district, or (for a new pole) in a park. -/
inductive Zone where
  | designDistrictDecorative | historic | undergroundAboveGround | parkNewPole | parkAdjacent | ordinary
  deriving DecidableEq, Repr

inductive Approver where
  | director | parksDirectorConsent | parksDirectorNotice | none
  deriving DecidableEq, Repr

def approvalNeeded : Zone → Approver
  | .designDistrictDecorative => .director
  | .historic => .director
  | .undergroundAboveGround => .director
  | .parkNewPole => .parksDirectorConsent
  | .parkAdjacent => .parksDirectorNotice
  | .ordinary => .none

/-- § 40-489(a)(1): node poles "should be spaced at least 300 feet apart"; (b):
"The director may not deny a permit application solely for not meeting the
city's preferences." -/
def meetsSpacingPreference (feet : Nat) : Bool := 300 ≤ feet

def mayDenySolelyForPreference : Bool := false

/-- § 40-491(b): signage "shall not exceed 4 × 6 inches, unless otherwise
required by law (for example, RF ground notification signs) or the director".
`otherwiseRequired`: law or the director requires this larger sign. Inches. -/
def facilitySignOk (w h : Nat) (otherwiseRequired : Bool := false) : Bool :=
  otherwiseRequired || (w ≤ 4 && h ≤ 6) || (w ≤ 6 && h ≤ 4)

/-- § 40-492(b): graffiti removed "not later than 14 days" after notice. -/
def graffitiTimely (noticeDay removedDay : Nat) : Bool := removedDay ≤ noticeDay + 14

/-- § 40-493: "shall not install any generators in the public right-of-way". -/
def generatorAllowed : Bool := false

/-- § 40-495(a): written notice "fourteen days prior to" routine work, like-size
node replacement, or micro node work. -/
def routineNoticeOk (noticeDay workDay : Nat) : Bool := noticeDay + 14 ≤ workDay

/-- § 40-496(c): "unlawful for the facilities owner to continue to operate the
facilities that are causing interference after notice from the city", except
coordinated intermittent testing under (b)(1). Once the interference is
eliminated, operating is no offense. -/
def interferenceOffense (noticed operating coordinatedTesting causingInterference : Bool) : Bool :=
  noticed && operating && causingInterference && !coordinatedTesting

example : interferenceOffense true true false false = false ∧
    interferenceOffense true true false true = true ∧
    interferenceOffense true true true true = false := by decide

/-- § 40-497: on a decorative pole only "specially designed informational or
directional signage or temporary holiday or special event attachments", and only
with the pole owner's permission. -/
inductive Attachment where
  | informationalSign | holidayTemporary | networkNode | advertising
  deriving DecidableEq, Repr

def decorativePoleAttachmentOk (a : Attachment) (ownerPermission : Bool) : Bool :=
  ownerPermission && (a == .informationalSign || a == .holidayTemporary)

/-- § 40-498: unused "for more than 90 consecutive days": may be considered abandoned. -/
def facilityAbandoned (idleDays : Nat) (ownerProvesOtherwise : Bool) : Bool :=
  90 < idleDays && !ownerProvesOtherwise

/-- § 40-499(b): commence removal "not later than 10 days" for violations of
§§ 40-494 and 40-496, "not later than 30 days" for others; "complete removal by
the 14th day"; restoration "by the 90th day". -/
def commenceDeadline (maintenanceOrInterference : Bool) : Nat :=
  if maintenanceOrInterference then 10 else 30

def completeDeadline : Nat := 14
def restoreDeadline : Nat := 90

def removalTimely (maintenanceOrInterference : Bool) (startDay doneDay restoredDay : Nat)
    (directorExtended : Bool) : Bool :=
  startDay ≤ commenceDeadline maintenanceOrInterference &&
    (directorExtended || doneDay ≤ completeDeadline) && restoredDay ≤ restoreDeadline

/-- § 40-499(c): the director removes after "30 calendar days' written notice",
unless imminent danger (also (a)); (d): reimbursement "Within 30 days after
receiving an invoice"; (f): the owner's own removal on "not less than 10 business
days" notice; (g): retrieval "within 30 days". -/
def directorMayRemove (imminentDanger : Bool) (noticeDay today : Nat) (ownerComplied : Bool) : Bool :=
  imminentDanger || (!ownerComplied && noticeDay + 30 ≤ today)

def reimbursementTimely (invoiceDay paidDay : Nat) : Bool := paidDay ≤ invoiceDay + 30
def ownRemovalNoticeOk (businessDaysBefore : Nat) : Bool := 10 ≤ businessDaysBefore
def mayDisposeStored (noticeDay today : Nat) (retrieved : Bool) : Bool := !retrieved && noticeDay + 30 < today

/-- § 40-501: fees remitted "not later than January 31 after permits are granted".
Day of the following year (1 = January 1). -/
def feeTimely (dayOfFollowingYear : Nat) (agreementOtherwise : Bool) : Bool :=
  agreementOtherwise || dayOfFollowingYear ≤ 31

/-- § 40-502(b): "strict liability offenses"; no culpable mental state need be
alleged or proved. -/
def culpableMentalStateRequired : Bool := false

/-- § 40-503(a)(1): "a fine not to exceed $500.00 for each offense. Each day a
violation continues shall constitute a separate offense"; (b): an agreement's own
penalties apply where it has the same provision and is not silent. Cents. -/
def facilityMaxFine (days : Nat) (agreementPenalty : Option Cents) : Cents :=
  match agreementPenalty with
  | some p => p
  | none => perDay (dollars 500) days

/-! ## 2. Article XXII: the Sidewalk Network Ordinance -/

/-- § 40-553(a): the triggers that require a sidewalk plan. -/
inductive Trigger where
  | newSidewalk | sidewalkRepair (linearFeet : Nat) | newSingleFamily (secondaryUnit : Bool)
  | developmentPlat | newParkingLot | parkingAddition (spaces : Nat)
  | parkingReconstruction (spaces totalSpaces : Nat) | offSiteParkingRoute
  | todAlteration (singleFamilyResidential withinFifteenFeet : Bool) (addedSqFt : Nat)
  | exteriorIncrease (singleFamilyResidential : Bool) (pctTimes100 : Nat) | newRoadway | roadwayExpansion | sidewalkRemoval
  deriving Repr

/-- § 40-553(a)(7): "more than ten parking spaces or 25% of the total area,
whichever is greater". **A choice:** spaces of uniform size, so 25 percent of the
area is a quarter of the spaces. -/
def parkingReconstructionTriggers (spaces totalSpaces : Nat) : Bool :=
  10 < spaces && totalSpaces < 4 * spaces

/-- § 40-553(a). (9) and (10) reach only alterations to a "non-single-family
residential building or improvement". **A choice:** that is any building or
improvement that is not single-family residential, commercial ones included, not
only a residential one of another kind. -/
def triggers : Trigger → Bool
  | .newSidewalk => true
  | .sidewalkRepair ft => 20 ≤ ft
  | .newSingleFamily secondary => !secondary
  | .developmentPlat => true
  | .newParkingLot => true
  | .parkingAddition n => 10 < n
  | .parkingReconstruction n total => parkingReconstructionTriggers n total
  | .offSiteParkingRoute => true
  | .todAlteration singleFamily near sqft => !singleFamily && near && 250 ≤ sqft
  | .exteriorIncrease singleFamily pct => !singleFamily && 2500 < pct
  | .newRoadway => true
  | .roadwayExpansion => true
  | .sidewalkRemoval => true

/-- § 40-553(b): governmental repair or rehabilitation is outside the article if
the disturbed sidewalk is replaced as good or better, or its width and location are
not fundamentally altered. -/
def governmentRepairExempt (governmental replacedAsGood notFundamentallyAltered : Bool) : Bool :=
  governmental && (replacedAsGood || notFundamentallyAltered)

/-- § 40-555(b): review "within 15 business days" of a complete application;
(c)–(d): no permit without an approved plan, no certificate of occupancy without
construction or the fee. -/
def planReviewTimely (businessDays : Nat) : Bool := businessDays ≤ 15

def mayIssueCO (planApproved built feePaid : Bool) : Bool := planApproved && (built || feePaid)

/-- § 40-556(b): the nine exceptions. (1): "an existing sidewalk in good repair
that was built to the minimum width"; (2): "an existing sidewalk in good repair"
built by a governmental project "not more than five years before the date the
sidewalk plan is filed", five calendar years; (7): cost "more than 50% of the
total cost" of the action, not for triggers (1), (2), (8), the CBD, or
walkable-place and TOD streets. -/
structure ExceptionFacts where
  /-- (1), (2): the existing sidewalk is "in good repair" -/
  existingInGoodRepair : Bool := false
  existingFullWidth : Bool := false
  /-- (2): the day a governmental construction project built it -/
  govBuiltDay : Option Day := none
  /-- (2): the day the sidewalk plan is filed -/
  planFiledDay : Option Day := none
  pedestrianPlanAlternative : Bool := false
  easementAlternative : Bool := false
  freewayCondition : Bool := false
  noRoadwayConfirmed : Bool := false
  sidewalkCost : Cents := 0
  projectCost : Cents := 0
  otherwiseDisproportionate : Bool := false
  costWaiverBarred : Bool := false
  fourthWard : Bool := false
  feeInLieuPaid : Bool := false

def sidewalkExcused (e : ExceptionFacts) : Bool :=
  (e.existingInGoodRepair &&
    (e.existingFullWidth ||
      match e.govBuiltDay, e.planFiledDay with
      | some b, some f => decide (f ≤ plusYears b 5)
      | _, _ => false)) ||
  e.pedestrianPlanAlternative || e.easementAlternative || e.freewayCondition ||
  e.noRoadwayConfirmed ||
  (!e.costWaiverBarred && (2 * e.sidewalkCost > e.projectCost || e.otherwiseDisproportionate)) ||
  e.fourthWard || e.feeInLieuPaid

/-- § 40-557(c): "minimum unobstructed vertical clearance ... shall be eight feet". Inches. -/
def verticalClearanceOk (inches : Nat) : Bool := 96 ≤ inches

/-- § 40-558: "The unanimous consent of all members is required"; members: the
planning official, the city engineer and the MOD official. -/
def committeeApproves (votes : List Bool) : Bool := votes.length == 3 && votes.all id

/-- § 40-559(b): the committee "may modify, but not eliminate, the sidewalk
width" and may modify or eliminate the safety buffer "when ... the standards of
section 40-557 are technically or otherwise infeasible solely due to the presence
of existing permitted" physical conditions (the buffer test is not computed
here). `modificationAllowed` is only the limit on the width granted; whether to approve at all is (e), `modificationApproved`.
Widths in inches. -/
def modificationAllowed (requiredWidth grantedWidth : Nat) : Bool :=
  0 < grantedWidth && grantedWidth ≤ requiredWidth

/-- § 40-559(e): the committee "shall approve the application ... if the
committee finds that all the following conditions exist". -/
structure ModificationFacts where
  /-- the § 40-553 activity that applies the article -/
  trigger : Trigger
  /-- (1)a: nearby pathways or sidewalks give reasonably sufficient access -/
  nearbyPathways : Bool := false
  /-- (1)b: nearby conditions make use of the sidewalk unsafe -/
  unsafeConditions : Bool := false
  /-- (1)c: the cost is disproportionate to the total cost of the action -/
  costDisproportionate : Bool := false
  /-- (1)c: and the development "is unlikely to contribute to an increase in
  pedestrian traffic or otherwise create an adverse impact" -/
  unlikelyToAddTrafficOrImpact : Bool := false
  /-- (2): the circumstances result from hardship or a condition the applicant
  created or imposed -/
  applicantCreated : Bool
  /-- (3): the alternative furthers the intent and purposes of the article -/
  furthersIntent : Bool

/-- § 40-559(e)(1)c: "Section 40-553, subsections (1), (2), and (8) shall not
qualify for a modification under this condition." -/
def costGroundBarred : Trigger → Bool
  | .newSidewalk | .sidewalkRepair _ | .offSiteParkingRoute => true
  | _ => false

def modificationApproved (m : ModificationFacts) : Bool :=
  (m.nearbyPathways || m.unsafeConditions ||
    (m.costDisproportionate && m.unlikelyToAddTrafficOrImpact && !costGroundBarred m.trigger)) &&
  !m.applicantCreated && m.furthersIntent

/-- The cost ground fails for a sidewalk repair, and a self-made hardship fails
on any ground. -/
def costOnly (t : Trigger) : ModificationFacts :=
  ⟨t, false, false, true, true, false, true⟩

example : modificationApproved (costOnly .newParkingLot) = true ∧
    modificationApproved (costOnly (.sidewalkRepair 40)) = false ∧
    modificationApproved ⟨.newParkingLot, true, false, false, false, true, true⟩ = false := by decide

/-- § 40-559(f), § 40-561(c): decisions "within 15 business days". -/
def committeeDecisionTimely (businessDays : Nat) : Bool := businessDays ≤ 15

/-- § 40-560(b)(1): the planning official's fee-in-lieu test. Lot share of the
blockface in percent; distance to the nearest sidewalk on the blockface in feet. -/
structure FeeLot where
  newSingleFamily : Bool
  platAfterOct2020 : Bool
  localNonWalkableStreet : Bool
  cornerLot : Bool
  blockfacePct : Nat
  nearestSidewalkFeet : Option Nat
  schoolOnBlock : Bool
  deriving Repr

def officialMayAllowFee (l : FeeLot) : Bool :=
  l.newSingleFamily && !l.platAfterOct2020 && l.localNonWalkableStreet && !l.cornerLot &&
    l.blockfacePct ≤ 20 &&
    (match l.nearestSidewalkFeet with
     | some d => 500 < d
     | none => true) &&
    !l.schoolOnBlock

/-- § 40-561(d)(3): a public project "at 60% or more of the design stage". -/
def designStageQualifies (pct : Nat) : Bool := 60 ≤ pct

/-- § 40-561(e): the application fee "shall be credited to the fee-in-lieu". -/
def feeInLieuDue (feeInLieu applicationFee : Cents) : Cents := feeInLieu - applicationFee

/-- § 40-562(a): "punishable as provided by section 1-6", each day separate: the § 1-6(a) general fine. Cents. -/
def sidewalkMaxFine (days : Nat) : Cents := generalMaxFine days

/-- § 40-581(a): "A minimum of seventy percent of the fee collected shall be
allocated for use ... within the corresponding sidewalk service area". -/
def serviceAreaShareOk (fee allocatedInArea : Cents) : Bool := 70 * fee ≤ 100 * allocatedInArea

/-- § 40-581(b): obligated "within ten years after the date of deposit"; an
extension "not to exceed an additional five years", requested "at least 60 days
prior". The last day for obligating, in calendar years. -/
def obligationDeadline (depositDay : Day) (extensionYears : Nat) : Day :=
  plusYears depositDay (10 + min extensionYears 5)

def extensionRequestTimely (daysBeforeExpiry : Nat) : Bool := 60 ≤ daysBeforeExpiry

/-- § 40-581(f): notice of refund eligibility "Within 30 days of the final
expiration", to "the current property owner", mailed to the applicant; "Notice
shall be deemed given on the date the notice is mailed"; the applicant must ask
"within one year of the notice". -/
structure RefundFacts where
  applicantIsCurrentOwner : Bool
  noticeMailedDay : Day
  requestDay : Day
  requestedBy : Bool   -- true: the applicant asked; false: the current owner asked

def entitledPerson (r : RefundFacts) : String :=
  if r.applicantIsCurrentOwner then "applicant" else "current owner"

def claimNotBarred (r : RefundFacts) : Bool :=
  r.requestedBy && decide (r.requestDay ≤ plusYears r.noticeMailedDay 1)

/-! ## 3. Statements and proofs -/

/-- § 40-499(b): for a violation other than §§ 40-494 and 40-496, starting on
day 20 meets the commencement deadline and misses the completion deadline. -/
theorem removal_clocks_conflict :
    20 ≤ commenceDeadline false ∧ ¬ (20 ≤ completeDeadline) ∧
    removalTimely false 20 20 60 false = false := by decide

/-- Without an extension, only the 14-day completion clock binds for other
violations: the 30-day commencement allowance is never usable past day 14. -/
theorem commence_allowance_idle (s d r : Nat) (h : removalTimely false s d r false = true) :
    d ≤ 14 := by
  unfold removalTimely commenceDeadline completeDeadline at h
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, Bool.false_eq_true,
    ite_false, false_or] at h
  omega

/-- § 40-486(c) cites § 40-484 for designated historic districts; § 40-484
concerns design districts. That is read from the text; the theorem checks only
that both sections are among those read. -/
theorem historic_district_reference :
    houstonCites.contains "40-484" = true ∧ houstonCites.contains "40-486" = true := by decide

/-- § 40-485(c) cites "subsection 40-485" and (e) "the criteria of subsection
(b)"; the criteria are in (d). That is read from the text; the theorem checks only
that the section is among those read. -/
theorem design_district_cross_references : houstonCites.contains "40-485" = true := by decide

/-- § 40-483: clocks. -/
example : mayTreatWithdrawn 0 181 false = true ∧ freeResubmission 0 30 = true ∧
    freeResubmission 0 31 = false ∧ facilityAppealTimely 0 14 = true := by decide

/-- § 40-483(k): work begun Friday, next business day Monday at hour 72: apply by
hour 84. -/
example : emergencyPermitTimely 72 84 = true ∧ emergencyPermitTimely 72 85 = false ∧
    emergencyPermitTimely 72 500 true = true := by decide

/-- § 40-488: a new pole in a park needs consent; next to a park only notice. -/
example : approvalNeeded .parkNewPole = .parksDirectorConsent ∧
    approvalNeeded .parkAdjacent = .parksDirectorNotice := by decide

/-- § 40-489: a pole 200 feet from another misses the preference, which alone
cannot sink the permit. -/
example : meetsSpacingPreference 200 = false ∧ mayDenySolelyForPreference = false := by decide

/-- § 40-491: a 4 by 6 inch placard is fine; 5 by 5 is not; an 8 by 10 RF notice
that law requires is. -/
example : facilitySignOk 6 4 = true ∧ facilitySignOk 5 5 = false ∧
    facilitySignOk 8 10 = false ∧ facilitySignOk 8 10 true = true := by decide

/-- § 40-497: a node on a decorative pole is not allowed even with permission. -/
example : decorativePoleAttachmentOk .networkNode true = false ∧
    decorativePoleAttachmentOk .holidayTemporary true = true := by decide

/-- § 40-498: 90 idle days are not yet abandonment. -/
example : facilityAbandoned 90 false = false ∧ facilityAbandoned 91 false = true := by decide

/-- § 40-503: ten days of violation, $5,000 at most, absent an agreement's penalty. -/
example : facilityMaxFine 10 none = dollars 5_000 := by decide

/-- § 40-553(a)(7) with uniform spaces: in a 100-space lot, 20 spaces is not
enough (a quarter is 25); 26 is. In a 30-space lot, 10 spaces is not enough (not
"more than ten"); 11 is. -/
theorem parking_reconstruction_threshold :
    parkingReconstructionTriggers 20 100 = false ∧ parkingReconstructionTriggers 26 100 = true ∧
    parkingReconstructionTriggers 10 30 = false ∧ parkingReconstructionTriggers 11 30 = true := by
  decide

/-- § 40-553(a)(2): 19 feet of repair needs no plan, 20 does. -/
example : triggers (.sidewalkRepair 19) = false ∧ triggers (.sidewalkRepair 20) = true := by decide

/-- § 40-553(a)(9)–(10): a house enlarged by 30 percent is not caught; another
building is. -/
example : triggers (.exteriorIncrease true 3000) = false ∧
    triggers (.exteriorIncrease false 3000) = true ∧
    triggers (.todAlteration true true 250) = false ∧
    triggers (.todAlteration false true 250) = true := by decide

/-- § 40-556(b)(7): a $6,000 sidewalk on a $10,000 project is excused; in the CBD
it is not. -/
example : sidewalkExcused { sidewalkCost := dollars 6_000, projectCost := dollars 10_000 } = true ∧
    sidewalkExcused { sidewalkCost := dollars 6_000, projectCost := dollars 10_000,
                      costWaiverBarred := true } = false ∧
    sidewalkExcused { sidewalkCost := dollars 5_000, projectCost := dollars 10_000 } = false := by
  decide

/-- § 40-556(b)(2): a city sidewalk in good repair built four years before the
plan excuses, as does one five calendar years old to the day (1,826 days); six
years does not, and neither does a broken one. -/
def cityBuilt (goodRepair : Bool) (built filed : Day) : ExceptionFacts :=
  { existingInGoodRepair := goodRepair, govBuiltDay := some built, planFiledDay := some filed }

example : sidewalkExcused (cityBuilt true (date 2022 1 1) (date 2026 1 1)) = true ∧
    sidewalkExcused (cityBuilt true (date 2026 1 1) (date 2031 1 1)) = true ∧
    sidewalkExcused (cityBuilt true (date 2020 1 1) (date 2026 1 1)) = false ∧
    sidewalkExcused (cityBuilt false (date 2022 1 1) (date 2026 1 1)) = false := by decide

/-- § 40-556(b)(1): a full-width sidewalk excuses only if in good repair. -/
example : sidewalkExcused { existingFullWidth := true } = false ∧
    sidewalkExcused { existingFullWidth := true, existingInGoodRepair := true } = true := by decide

/-- § 40-558: two of three votes is not approval. -/
example : committeeApproves [true, true, false] = false ∧ committeeApproves [true, true, true] = true := by
  decide

/-- § 40-559(b): the width can be narrowed, never taken to zero. -/
theorem width_never_eliminated (w : Nat) : modificationAllowed w 0 = false := by
  simp [modificationAllowed]

/-- § 40-560(b)(1): a mid-block lot 15 percent of the blockface, nearest sidewalk
600 feet away, qualifies; at 400 feet it does not. -/
example : officialMayAllowFee ⟨true, false, true, false, 15, some 600, false⟩ = true ∧
    officialMayAllowFee ⟨true, false, true, false, 15, some 400, false⟩ = false := by decide

/-- § 40-581(a): 70 of 100 in the service area is enough; 69 is not. -/
example : serviceAreaShareOk (dollars 100) (dollars 70) = true ∧
    serviceAreaShareOk (dollars 100) (dollars 69) = false := by decide

/-- § 40-581(b): at least 10 and at most 15 calendar years in all. -/
theorem obligation_at_most_fifteen_years (deposit : Day) (e : Nat) :
    ∃ k, 10 ≤ k ∧ k ≤ 15 ∧ obligationDeadline deposit e = plusYears deposit k :=
  ⟨10 + min e 5, by omega, by omega, rfl⟩

/-- A deposit of 1 January 2026 must be obligated by 1 January 2036, or by 2041
with the longest extension. -/
example : obligationDeadline (date 2026 1 1) 0 = date 2036 1 1 ∧
    obligationDeadline (date 2026 1 1) 9 = date 2041 1 1 := by decide

/-- § 40-581(f): after a sale, the current owner is entitled, but only the
applicant's request keeps the claim alive. -/
theorem refund_owner_vs_applicant :
    entitledPerson ⟨false, date 2027 3 1, date 2027 6 9, false⟩ = "current owner" ∧
    claimNotBarred ⟨false, date 2027 3 1, date 2027 6 9, false⟩ = false ∧
    claimNotBarred ⟨false, date 2027 3 1, date 2027 6 9, true⟩ = true := by decide

/-- A request on the anniversary of the notice, 366 days on, is within one year;
the next day is not. -/
example : claimNotBarred ⟨true, date 2027 3 1, date 2028 3 1, true⟩ = true ∧
    claimNotBarred ⟨true, date 2027 3 1, date 2028 3 2, true⟩ = false := by decide

/-- § 40-561(c) counts from receipt "by the director"; Article XXII's sections
use the planning official. That is read from the text; the theorem checks only
that the two clocks modelled here are both 15 business days. -/
theorem fee_review_clock_reference :
    committeeDecisionTimely 15 = true ∧ planReviewTimely 15 = true := by decide

/-- § 40-552 defines "MOO official"; the term used elsewhere is "MOD official".
The theorem checks only that the two spellings differ. -/
theorem mod_official_typo : ("MOO official" == "MOD official") = false := by decide

set_option maxRecDepth 100000 in
/-- § 40-583 is not printed: the code has §§ 40-581, 40-582 and then the reserved
§§ 40-584—40-600. -/
theorem sec_40_583_not_in_data :
    (TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == "40-583") = false ∧
    (TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == "40-582") = true := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

def removalDeadline : OpenQuestion where
  sections := [(.LG, "284.002")]
  question := "Houston Code § 40-499(b): for violations other than §§ 40-494 and 40-496, \
    does the 30-day commencement period displace the 14-day completion deadline?"
  assumed := "Not decided; `removalTimely` applies both, so only day 14 binds."

def refundClaimant : OpenQuestion where
  sections := [(.LG, "212.904")]
  question := "Houston Code § 40-581(f): after a sale, who may claim a fee-in-lieu \
    refund, the current owner it names as entitled or the applicant it requires to respond?"
  assumed := "Modelled literally: only the applicant's request avoids the bar."

def nonSingleFamilyBuilding : OpenQuestion where
  sections := [(.LG, "212.904")]
  question := "Houston Code § 40-553(a)(9)-(10): does \"non-single-family residential \
    building or improvement\" take in commercial and other nonresidential buildings, or \
    only residential buildings that are not single-family?"
  assumed := "Every building or improvement that is not single-family residential."

theorem removalDeadline_settled : Settled removalDeadline := sorry
theorem nonSingleFamilyBuilding_settled : Settled nonSingleFamilyBuilding := sorry
theorem refundClaimant_settled : Settled refundClaimant := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch40RightOfWaySidewalks
