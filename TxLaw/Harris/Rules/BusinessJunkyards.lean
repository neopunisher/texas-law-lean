import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 28, Subchapter 28D: junkyards and automotive wrecking and salvage yards

The county's licensing ordinance for junkyards and automotive wrecking and
salvage yards (adopted 9-15-2009, effective 1-1-2010, amended 9-24-2013,
5-11-2021 and 5-16-2023), made under Transportation Code ch. 396. Written from
`data/derived/harris/text.jsonl` in the three passes of `TxLaw.Rules.Theft`:

1. **Types** – the facts the ordinance asks about.
2. **The text, clause by clause** – each test named after its section.
3. **Statements and proofs** – what follows, where the text is open, and where
   it disagrees with itself.

Units: money in cents, distances in feet (fence heights and footers in
inches, sign characters in tenths of a millimetre), periods in days, weights
in pounds, calendar dates as `yyyymmdd` numbers.

Findings stated as theorems rather than settled silently:
* §§ 4.02(3), 4.04(a)(1) and 4.05(a) split facilities by start date with
  "before June 1, 1987", "after January 1, 2010" and "after June 1, 1987 but
  prior to January 1, 2010". A yard that began on exactly June 1, 1987 or
  exactly January 1, 2010 falls in none of the three (`start_date_gaps`).
* § 4.04(a)(2) makes enlargement a New Facility only for automotive wrecking
  and salvage yards, not junkyards (`junkyard_enlargement_not_new`), though
  § 5.03 licenses an increase in land area for both.
* § 6.02 obliges the operator of "a junkyard or automotive wrecking and
  salvage yard" to screen "the automotive wrecking and salvage yard"; read
  literally a junkyard need not be screened under § 6.02
  (`screening_readings_differ`), though § 8.01 suspends an unscreened junkyard.
* § 6.03's screening exceptions (recycling business, yard entirely in a
  regulated municipality) are already outside the ordinance by § 4.02, so
  § 6.03 changes nothing (`screening_exception_redundant`).
* § 6.08(a) applies the 150-foot drinking water well rule to every yard
  established on or after June 1, 2021, and § 6.08(g) applies it to every
  automotive wrecking and salvage yard whatever its date; a junkyard
  established 2010–2021 is free of it, a salvage yard of the same date is not
  (`well_rule_by_kind`).
* § 6.08(a)'s burden of proof names church, school, residence, park,
  hospital and nursing home but not residential subdivision
  (`burden_omits_subdivision`).
* § 6.04(e) lets a fence end up to three inches above the ground; § 7.02
  requires facilities permitted after June 1, 2021 to have no gap at all
  (`fence_gap_rules_differ`).
* § 7.01 states character size as "4 inches (102 mm)"; 4 inches is 101.6 mm,
  so a 101.8 mm character meets one figure and not the other
  (`sign_units_disagree`).
* § 4.06 says the County Engineer "may issue" a renewal; § 5.04 says the
  County Engineer "shall renew" once the requirements are met
  (`renewal_may_vs_shall`).
* § 8.04 gives a hearing "before the Commissioners' Court" and in the next
  sentence sets it "before either the County Judge or a Hearing Examiner"
  (`hearing_forum_conflict`). § 8.03 is headed and worded as notice of
  revocation but is triggered by suspension too.
* § 9.01(b) speaks of a location "approved by commissioners court"; every
  other section has the County Engineer approve the location. Transportation
  Code § 396.041(c)(3) allows either (`location_approver_mismatch`).
* Part 11's $500 fee is the most § 396.041(c)(2)(B) allows a county of 3.3
  million or more (`fee_at_state_cap`).
* § 2.10 excludes land within 2,500 feet of the Houston Ship Channel's
  centerline from the Unincorporated Area, so a yard there outside any city
  needs no county license (`ship_channel_yard_unlicensed`).

Values the text does not give are parameters: the fire and life safety
inspection fee (set by Commissioners Court under Local Government Code chs.
233 and 352), NFPA 10 and the Harris County Fire Code, TCEQ General Permit
TXR050000, the content of statutory screening under Transportation Code ch.
397, and the statutory fine range (which § 9.01 says follows the statute if
amended). A reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BusinessJunkyards

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The two kinds of facility the ordinance licenses. -/
inductive Kind where
  | junkyard
  | salvageYard
  deriving DecidableEq, Repr

/-- The legal forms § 2.07 lists as a "Person" ("in addition to an
individual ... and any other legal entity"). -/
inductive PersonForm where
  | individual | corporation | organization | government | governmentalSubdivision
  | agency | businessTrust | estate | trust | partnership | association | otherLegalEntity
  deriving DecidableEq, Repr

/-- Officers named by the ordinance. -/
inductive Officer where
  | countyEngineer | commissionersCourt | countyJudge | hearingExaminer
  | fireMarshal | pollutionControl | flood
  deriving DecidableEq, Repr

/-- Facts about a place, for the Part 2 definitions. -/
structure Place where
  /-- The place is outdoors. -/
  outdoor : Bool := true
  /-- Vehicles stored there for dismantling or wrecking to remove parts for
  sale or for use in automotive repair or rebuilding. -/
  vehiclesForParts : Nat := 0
  /-- A business there owns junk and is operated to store, buy or sell it. -/
  junkBusiness : Bool := false
  /-- That business keeps all or part of the junk outdoors until disposal. -/
  junkOutdoors : Bool := false
  deriving DecidableEq, Repr

/-- Material, for § 2.04 "Junk". -/
structure Material where
  /-- Copper, brass, iron, steel, rope, rags, batteries, tires, "or other
  material": every material qualifies, so the list is illustrative. -/
  discardedOrNominal : Bool
  /-- A wrecked vehicle is excluded from "junk". -/
  isWreckedVehicle : Bool := false
  deriving DecidableEq, Repr

/-- A vehicle, for § 2.11. -/
structure Vehicle where
  automotive : Bool := true
  discardedJunkedDamagedOrWorn : Bool
  lawfullyOperable : Bool
  deriving DecidableEq, Repr

/-- The activities that make a § 2.09 Recycling Business. -/
structure RecyclingActivity where
  /-- (a) converting material into raw material products with prepared grades
  and economic value. -/
  converting : Bool := false
  /-- (b) using raw material products to produce new products. -/
  producing : Bool := false
  /-- (c) obtaining or storing material for (a) or (b). -/
  obtainingForAB : Bool := false
  /-- The business is *primarily* engaged in these. -/
  primarily : Bool := false
  deriving DecidableEq, Repr

/-- Where a facility sits, for §§ 1.02, 2.10 and 4.02. -/
structure Location where
  /-- Within an incorporated city, town or village. -/
  inCity : Bool := false
  /-- Entirely within a municipality and subject to its regulation (§ 4.02(2)). -/
  entirelyInRegulatingCity : Bool := false
  /-- Distance from the centerline of the Houston Ship Channel, in feet. -/
  shipChannelFeet : Nat
  deriving DecidableEq, Repr

/-- The facts about a yard that decide which rules apply. -/
structure Yard where
  kind : Kind
  location : Location
  recycling : Bool := false
  /-- Date business operations began (yyyymmdd). -/
  began : Nat
  /-- The working or storage area has been enlarged by any amount. -/
  enlarged : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Header, Part 1 -/

/-- Header (`Ordinance_Of_Harris_County...`): adopted September 15, 2009,
effective January 1, 2010. The later amendments (effective June 1, 2021 and
May 16, 2023) change the text, not the start of the ordinance. -/
def effectiveDate : Nat := 20100101

/-- § 1.01: the authority is Transportation Code ch. 396, and the ordinance
"may be amended at any time by a majority vote of Commissioners Court". The
text does not say a majority of what; this reads it as a majority of the
members voting (the open choice). -/
def mayAmend (yeas votesCast : Nat) : Bool := decide (2 * yeas > votesCast)

/-- § 2.10: the Unincorporated Area is Harris County outside every city, town
or village and not "within 2500 feet of the centerline of the Houston Ship
Channel". -/
def unincorporated (l : Location) : Bool :=
  !l.inCity && decide (l.shipChannelFeet > 2500)

/-- § 1.02: the ordinance applies in Unincorporated Areas after its effective
date. -/
def applies (l : Location) (today : Nat) : Bool :=
  unincorporated l && decide (today ≥ effectiveDate)

/-! ### Part 2: definitions -/

/-- § 2.01: an Applicant is a person preparing or having filed an application. -/
def isApplicant (preparing filed : Bool) : Bool := preparing || filed

/-- § 2.02: an automotive wrecking and salvage yard is an outdoor place storing
three or more vehicles for dismantling or wrecking for parts. -/
def isSalvageYard (p : Place) : Bool := p.outdoor && decide (p.vehiclesForParts ≥ 3)

/-- § 2.03: the County Engineer is the statutory officer or an employee the
County Engineer designates for a task. -/
def actsAsCountyEngineer (isOfficeHolder designatedForTask : Bool) : Bool :=
  isOfficeHolder || designatedForTask

/-- § 2.04: junk is material discarded or sold at a nominal price by a previous
owner, not a wrecked vehicle. -/
def isJunk (m : Material) : Bool := m.discardedOrNominal && !m.isWreckedVehicle

/-- § 2.05: a junkyard is a place where a business owning junk, operated to
store, buy or sell junk, keeps some of it outdoors until disposal. -/
def isJunkyard (p : Place) : Bool := p.junkBusiness && p.junkOutdoors

/-- § 2.06: "License" covers any license under the ordinance, for an existing
or new facility, initial or renewal, "unless the context requires
otherwise". -/
structure License where
  facility : Kind
  forNewFacility : Bool
  renewal : Bool
  /-- The § 2.08 Proposed Yard: the land the license specifies, as an id. -/
  proposedYard : Nat
  /-- Effective date and termination (yyyymmdd, or days; see `termDays`). -/
  start : Nat
  deriving DecidableEq, Repr

/-- § 2.07: every listed form, and any other legal entity, is a Person. -/
def isPerson : PersonForm → Bool := fun _ => true

/-- § 2.08: the Proposed Yard is the land specified in the license; a yard is
operated lawfully only on that land (see also § 6.08(h)). -/
def onProposedYard (lic : License) (landId : Nat) : Bool := lic.proposedYard == landId

/-- § 2.09: a Recycling Business is primarily engaged in (a), (b) or (c). -/
def isRecyclingBusiness (r : RecyclingActivity) : Bool :=
  r.primarily && (r.converting || r.producing || r.obtainingForAB)

/-- § 2.11: a wrecked vehicle is a discarded, junked, damaged or worn-out
automotive vehicle not in condition to be lawfully operated on a public road. -/
def isWreckedVehicle (v : Vehicle) : Bool :=
  v.automotive && v.discardedJunkedDamagedOrWorn && !v.lawfullyOperable

/-! ### Part 3: administration -/

/-- § 3.01: the duties the County Engineer is responsible for. -/
inductive Duty where
  | administration | issuance | enforcement | records
  deriving DecidableEq, Repr

/-- § 3.01, § 3.02: the County Engineer is responsible for every duty and
administrative decision "except as specifically stated otherwise"; the
exceptions stated are the Commissioners Court's exemption decision (§ 4.07)
and the County Judge's revocation hearing (§ 8.04). -/
def responsible : Duty → Officer := fun _ => .countyEngineer

/-- § 3.02: the County Engineer "may seek and secure the assistance of other
officials of Harris County". -/
def mayAssist : Officer → Bool
  | .countyEngineer => false
  | _ => true

/-- § 10.01 (Part 10): forms are promulgated by the County Engineer. -/
def formsPromulgatedBy : Officer := .countyEngineer

/-- § 9.02: any person with knowledge of a violation may complain to the
County Engineer. -/
def mayComplain (hasKnowledge : Bool) : Bool := hasKnowledge

def complaintsGoTo : Officer := .countyEngineer

/-! ### Part 4: who needs a license -/

/-- § 4.02: the ordinance does not apply to (1) a recycling business, (2) a
yard located entirely in a municipality that regulates it, or (3) a yard in
operation before June 1, 1987. -/
def excepted (y : Yard) : Bool :=
  y.recycling || y.location.entirelyInRegulatingCity || decide (y.began < 19870601)

/-- § 4.01 with § 1.02 and § 4.02: operating needs a license in the
unincorporated area unless excepted. -/
def licenseRequired (y : Yard) (today : Nat) : Bool :=
  applies y.location today && !excepted y

/-- § 4.04(a): a New Facility began operations after January 1, 2010, or is an
automotive wrecking and salvage yard that enlarged its working or storage
area by any amount. -/
def isNewFacility (y : Yard) : Bool :=
  decide (y.began > 20100101) || (y.kind == .salvageYard && y.enlarged)

/-- § 4.05(a): an Existing Facility began operations after June 1, 1987 but
prior to January 1, 2010. -/
def isExistingFacility (y : Yard) : Bool :=
  decide (y.began > 19870601) && decide (y.began < 20100101)

/-- §§ 4.04(b), 4.05(b), 4.06: every license, new, existing or renewal, is in
effect for one year (here 365 days; the text says "one year"). -/
def termDays : Nat := 365

/-- § 4.03: the steps and clocks of the application procedure. Days count from
the event named. -/
structure Procedure where
  /-- (a) on the County Engineer's form. -/
  onPrescribedForm : Bool
  /-- (b)–(c) day of the notice of the preliminary determination that other
  County and Flood Control District reviews are met. -/
  preliminaryNotice : Nat
  /-- (c)(1) day the sign is posted at the proposed location. -/
  signPosted : Nat
  /-- The sign names the Applicant, the Project No. and Harris County
  Engineering contacts, is readable from the nearest public right of way, and
  stays up for the rest of the permitting process. -/
  signContentsOk : Bool
  /-- The sign is in English and Spanish (and any other language the County
  deems necessary: `extraLanguagesOk`). -/
  englishAndSpanish : Bool
  extraLanguagesOk : Bool := true
  /-- Day the photograph and drawing of the sign go to the County. -/
  signPhotoSent : Nat
  /-- (c)(2) day notices are mailed first class. -/
  mailed : Nat
  /-- Radius of the owners notified, in feet. -/
  mailRadiusFeet : Nat
  /-- The notice is in an approved format, in English and Spanish (and others
  as deemed necessary). -/
  noticeFormatOk : Bool
  /-- Day the affidavit of mailing is submitted. -/
  affidavit : Nat
  /-- Day of the public hearing (testimony recorded). -/
  hearing : Nat
  deriving DecidableEq, Repr

/-- § 4.03(c)(1)–(2): the Applicant's notice duties. -/
def applicantNoticeOk (p : Procedure) : Bool :=
  p.onPrescribedForm &&
  decide (p.preliminaryNotice ≤ p.signPosted) &&
  decide (p.signPosted ≤ p.preliminaryNotice + 5) &&
  p.signContentsOk && p.englishAndSpanish && p.extraLanguagesOk &&
  decide (p.signPosted ≤ p.signPhotoSent) && decide (p.signPhotoSent ≤ p.signPosted + 1) &&
  decide (p.mailed + 30 ≤ p.hearing) &&
  decide (p.mailRadiusFeet ≥ 1000) && p.noticeFormatOk &&
  decide (p.mailed ≤ p.affidavit) && decide (p.affidavit ≤ p.mailed + 5)

/-- § 4.03(c)(3): the County Engineer *may* also post notice on an approved
social media outlet; it is never required. -/
def socialMediaRequired : Bool := false

/-- § 4.03(d): any Harris County Department asked to coordinate, review
records or investigate responds within 15 days. -/
def departmentTimely (asked answered : Nat) : Bool := decide (answered ≤ asked + 15)

/-- § 4.03(e)–(f): the County Engineer may ask for more information when
unable to decide, and shall issue a License once every County review and
regulation requirement is met. -/
def engineerMustIssue (allCountyRequirementsMet : Bool) : Bool := allCountyRequirementsMet

def mayRequestMoreInfo (ableToDetermine : Bool) : Bool := !ableToDetermine

/-- Distances from a yard, in feet, as § 6.08(a) measures them (from the wall
of the church, school or residence, or the subdivision's property line, to
the yard's fence). `none` means there is none. -/
structure Surroundings where
  church : Option Nat := none
  school : Option Nat := none
  /-- Residences not owned by the yard's owner (§§ 4.05(c)(4), 6.08(a) exempt
  the owner's own residence). -/
  residence : Option Nat := none
  subdivision : Option Nat := none
  park : Option Nat := none
  hospital : Option Nat := none
  nursingHome : Option Nat := none
  well : Option Nat := none
  /-- Distance to the right-of-way of a public street or state highway. -/
  rightOfWay : Option Nat := none
  /-- Nearest downstream lake, river, creek, tributary or pond, not counting
  detention ponds. -/
  downstreamWater : Option Nat := none
  /-- In the 1% or 0.2% floodplain, or floodway. -/
  inFloodplainOrFloodway : Bool := false
  deriving DecidableEq, Repr

/-- "not within `d` feet": absent, or farther than `d`. -/
def clear (x : Option Nat) (d : Nat) : Bool :=
  match x with
  | none => true
  | some f => decide (f > d)

/-- Findings the County Engineer makes, which the text does not reduce to
measurements. -/
structure Findings where
  noEnvironmentalHazard : Bool
  notDetrimental : Bool
  /-- All reviews/approvals of other County and Flood Control District
  regulations are met. -/
  otherReviewsMet : Bool
  /-- Statutory screening under Transportation Code ch. 397 is met (content of
  ch. 397 is outside this block). -/
  statutoryScreening : Bool
  /-- Part 7 is complied with (`part7Ok`). -/
  part7 : Bool
  deriving DecidableEq, Repr

/-- § 4.05(c): location requirements for a License for Existing Facility. A
junkyard must be more than 50 feet from the right-of-way of a public street
or state highway and from a residence; a salvage yard must not have been
established within 300 feet of an existing church, school or residence. -/
def existingLocationOk (k : Kind) (s : Surroundings) (f : Findings) : Bool :=
  f.noEnvironmentalHazard && f.notDetrimental &&
  (match k with
   | .junkyard => clear s.rightOfWay 50 && clear s.residence 50
   | .salvageYard => clear s.church 300 && clear s.school 300 && clear s.residence 300) &&
  f.otherReviewsMet && f.statutoryScreening && f.part7

/-- What a nearby use is, for the burden-of-proof clauses. -/
inductive Feature where
  | church | school | residence | subdivision | park | hospital | nursingHome | well
  deriving DecidableEq, Repr

/-- § 4.05(d) and § 6.08(a): the operator bears the burden of proving a use now
within the distance was built after the facility was established, for the
uses those sentences name. -/
def burdenOnOperator (newFacility : Bool) : Feature → Bool
  | .church | .school | .residence => true
  | .park | .hospital | .nursingHome => newFacility
  | .subdivision | .well => false

/-- § 4.06: what a renewal needs. -/
structure RenewalFacts where
  originalRequirementsStillMet : Bool
  part7 : Bool
  /-- Passed the annual Fire Marshal inspection under the current Harris County
  Fire Code (also § 5.05). -/
  passedFireInspection : Bool
  sameLandAndLocation : Bool
  revokedSuspendedOrExpired : Bool
  inOperation : Bool
  deriving DecidableEq, Repr

/-- § 4.06 (a)–(c). -/
def renewalEligible (r : RenewalFacts) : Bool :=
  r.originalRequirementsStillMet && r.part7 && r.passedFireInspection &&
  r.sameLandAndLocation && !r.revokedSuspendedOrExpired && r.inOperation

/-- § 4.06: a renewal runs one year from the termination of the prior License. -/
def renewalEnds (priorEnds : Nat) : Nat := priorEnds + termDays

/-- § 4.07: an exemption request. -/
structure ExemptionRequest where
  written : Bool
  statesNature : Bool
  statesReason : Bool
  suppliesRequestedInfo : Bool
  deriving DecidableEq, Repr

def validExemptionRequest (r : ExemptionRequest) : Bool :=
  r.written && r.statesNature && r.statesReason && r.suppliesRequestedInfo

/-- § 4.07: the Commissioners Court's written answer. -/
structure ExemptionDecision where
  granted : Bool
  inWriting : Bool
  reasonsGiven : Bool
  deriving DecidableEq, Repr

/-- § 4.07(a)–(b): who acts on a valid request: the County Engineer notifies,
the Commissioners Court decides. -/
def exemptionNotifier : Officer := .countyEngineer
def exemptionDecider : Officer := .commissionersCourt

/-- § 4.07: the decision is written, and a denial gives reasons. -/
def exemptionDecisionOk (d : ExemptionDecision) : Bool :=
  d.inWriting && (d.granted || d.reasonsGiven)

/-! ### Part 5: issuance -/

/-- What issuance under Part 5 turns on. -/
structure Issuance where
  feePaid : Bool
  completeApplication : Bool
  locationApproved : Bool
  /-- § 5.05: passed the annual fire and life safety inspection. -/
  passedFireInspection : Bool
  deriving DecidableEq, Repr

/-- §§ 5.01, 5.02, 5.05 (and § 4.04(c) for new salvage yards): an initial
license may issue only on the fee, a complete application, an approved
location and a passed fire inspection. -/
def mayIssueInitial (i : Issuance) : Bool :=
  i.feePaid && i.completeApplication && i.locationApproved && i.passedFireInspection

/-- § 5.03: the same conditions for an increase in land area, change in
location or other modification. -/
def mayIssueModification (i : Issuance) : Bool := mayIssueInitial i

/-- § 5.04 with § 5.05: the County Engineer *shall* renew after fee and
complete application if all requirements are met. -/
def mustRenew (i : Issuance) (requirementsMet : Bool) : Bool :=
  i.feePaid && i.completeApplication && i.passedFireInspection && requirementsMet

/-- § 4.06's wording: the County Engineer *may* renew; returns whether renewal
is permitted, not required. -/
def mayRenew (r : RenewalFacts) : Bool := renewalEligible r

/-- § 5.06: the license is posted on site visibly to the public. -/
def postingOk (posted visibleToPublic : Bool) : Bool := posted && visibleToPublic

/-! ### Part 6: new facilities -/

/-- § 6.01: Part 6 applies to a yard seeking or operating under a New Facility
license. -/
def part6Applies (newFacilityLicense : Bool) : Bool := newFacilityLicense

/-- § 6.02: the screening fence. Heights in inches. -/
structure Fence where
  solidBarrier : Bool
  heightInches : Nat
  earthTone : Bool
  /-- Any sign on its surface other than the business name. -/
  otherSigns : Bool
  /-- § 6.04(a), (d): continuous outer surface, without spaces. -/
  continuous : Bool
  /-- § 6.04(b): sides by material; each side is one of the listed materials. -/
  materialsListed : Bool
  /-- § 6.04(c): if chain link, galvanized with slats through all links. -/
  chainLink : Bool := false
  galvanizedSlatted : Bool := false
  /-- § 6.04(e): gap between the bottom of the fence and the ground, inches. -/
  groundGapInches : Nat
  plumbAndSquare : Bool
  /-- § 7.02: depth of the footer below ground, inches. -/
  footerInches : Nat := 0
  deriving DecidableEq, Repr

/-- § 6.02: solid barrier at least eight feet (96 inches) high, earth tone, no
sign but the business name. -/
def screeningOk (f : Fence) : Bool :=
  f.solidBarrier && decide (f.heightInches ≥ 96) && f.earthTone && !f.otherSigns

/-- § 6.02 read literally: the duty is to screen "the automotive wrecking and
salvage yard", so it reaches junkyards only on the broader reading. -/
def mustScreenLiteral : Kind → Bool
  | .junkyard => false
  | .salvageYard => true

def mustScreenBroad : Kind → Bool := fun _ => true

/-- § 6.03: the screening requirement does not apply to a recycling business
or a yard entirely in a regulating municipality. -/
def screeningExcepted (y : Yard) : Bool := y.recycling || y.location.entirelyInRegulatingCity

/-- § 6.04 (a)–(e): construction and maintenance. -/
def constructionOk (f : Fence) : Bool :=
  f.continuous && f.materialsListed &&
  (!f.chainLink || f.galvanizedSlatted) &&
  decide (f.groundGapInches ≤ 3) && f.plumbAndSquare

/-- § 6.04(d): a properly built and maintained slatted chain link fence counts
as continuous for (a). -/
def continuousDeemed (f : Fence) : Bool := f.continuous || (f.chainLink && f.galvanizedSlatted)

/-- § 6.05: a wall or door of a completely enclosed building may be part of the
fence if built and maintained as a fence must be. -/
def wallMayServe (enclosedBuilding builtAsFence : Bool) : Bool := enclosedBuilding && builtAsFence

/-- § 6.06: every access opening has a gate built like the fence, closed and
locked except during normal daytime business hours. -/
def gateOk (hasGate builtAsFence closedAndLocked duringDaytimeHours : Bool) : Bool :=
  hasGate && builtAsFence && (duringDaytimeHours || closedAndLocked)

/-- § 6.07: no display, storage or work on a junked or wrecked vehicle, part,
accessory or junk outside or above the fence. -/
def displayViolation (outsideFence aboveFence : Bool) : Bool := outsideFence || aboveFence

/-- § 6.08(a): the distance from church, school, residence and residential
subdivision required of a yard established on `est` (yyyymmdd); 0 before
2010, when § 6.08(a) sets none. -/
def sensitiveSetback (est : Nat) : Nat :=
  if est ≥ 20130901 then 600 else if est ≥ 20100101 then 300 else 0

/-- § 6.08 (a)–(g): the location rules for a New Facility. (a)'s 2021 clause
adds parks, hospitals and nursing homes at 600 feet and wells at 150 feet;
(b) 50 feet from the right-of-way; (c) out of the floodplain and floodway;
(d)–(g) for salvage yards: not detrimental, no environmental hazard, 1,500
feet from downstream water and 150 feet from a well. -/
def newLocationOk (k : Kind) (est : Nat) (s : Surroundings) (f : Findings) : Bool :=
  let d := sensitiveSetback est
  clear s.church d && clear s.school d && clear s.residence d && clear s.subdivision d &&
  (est < 20210601 ||
    (clear s.park 600 && clear s.hospital 600 && clear s.nursingHome 600 && clear s.well 150)) &&
  clear s.rightOfWay 50 &&
  !s.inFloodplainOrFloodway &&
  (match k with
   | .junkyard => true
   | .salvageYard =>
      f.notDetrimental && f.part7 && f.noEnvironmentalHazard &&
      clear s.downstreamWater 1500 && clear s.well 150)

/-- § 6.08(h): meeting the minimum standards does not guarantee a license, and
a license is conditioned on operating only at the approved location. -/
def operatingLawfully (licensed atApprovedLocation : Bool) : Bool := licensed && atApprovedLocation

/-! ### Part 7: existing and new facilities -/

/-- § 7.01: the premise identification sign. Character sizes in tenths of a
millimetre. -/
structure IdSign where
  legibleAndVisibleFromStreet : Bool
  contrasting : Bool
  arabicOrLetters : Bool
  spelledOut : Bool
  heightTenthMm : Nat
  strokeTenthMm : Nat
  maintained : Bool
  deriving DecidableEq, Repr

/-- § 7.01 read by the millimetre figures: height ≥ 102 mm, stroke ≥ 12.7 mm. -/
def idSignOkMm (s : IdSign) : Bool :=
  s.legibleAndVisibleFromStreet && s.contrasting && s.arabicOrLetters && !s.spelledOut &&
  decide (s.heightTenthMm ≥ 1020) && decide (s.strokeTenthMm ≥ 127) && s.maintained

/-- § 7.01 read by the inch figures: 4 in = 101.6 mm, 1/2 in = 12.7 mm. -/
def idSignOkInches (s : IdSign) : Bool :=
  s.legibleAndVisibleFromStreet && s.contrasting && s.arabicOrLetters && !s.spelledOut &&
  decide (s.heightTenthMm ≥ 1016) && decide (s.strokeTenthMm ≥ 127) && s.maintained

/-- § 7.02: a facility permitted after June 1, 2021 has full ground contact,
no gap, and a footer at least six inches deep. -/
def fence2021Ok (permitted : Nat) (f : Fence) : Bool :=
  permitted ≤ 20210601 || (f.groundGapInches == 0 && decide (f.footerInches ≥ 6))

/-- § 7.03: the fire access road and gate. -/
structure Access where
  loadPounds : Nat
  reachesAllParts : Bool
  widthFeet : Nat
  knoxLock : Bool
  deriving DecidableEq, Repr

def accessOk (a : Access) : Bool :=
  decide (a.loadPounds ≥ 75000) && a.reachesAllParts && decide (a.widthFeet ≥ 20) && a.knoxLock

/-- § 7.04: portable extinguishers throughout and along the normal paths of
travel, selected, installed and maintained per NFPA 10. NFPA 10 is not in the
data: `nfpa10` is the parameter deciding compliance. -/
def extinguishersOk (nfpa10 : α → Bool) (setup : α) (throughoutAndOnPaths : Bool) : Bool :=
  throughoutAndOnPaths && nfpa10 setup

/-- § 7.05: hot work requires a Harris County Fire Code operational permit. -/
def hotWorkOk (doesHotWork hasOperationalPermit : Bool) : Bool := !doesHotWork || hasOperationalPermit

/-- § 7.06: the stormwater pollution prevention plan (SWP3). -/
structure SWP3 where
  /-- Developed and implemented before the Application is submitted. -/
  beforeApplication : Bool
  approvedByPollutionControl : Bool
  /-- (a) a drainage area site map meeting TCEQ General Permit TXR050000 and
  showing every listed item (outfalls, sampling points, flow, MS4
  connections, structures, controls, area, receiving waters, maintenance
  areas, non-stormwater discharges, spills in the 3 years before the
  application, run-on, process and storage areas, exposed materials). -/
  siteMapComplete : Bool
  /-- How many years before the application the spill history covers. -/
  spillLookbackYears : Nat
  /-- (b) fluids in impervious containers with secondary containment. -/
  fluidsContained : Bool
  /-- (c) days after receipt of a vehicle its mercury switches and batteries
  were removed; mercury devices stored in secondary containers. -/
  mercuryRemovalDays : Nat
  mercuryContained : Bool
  /-- (d) covered, bermed, concrete consolidated processing area with drain and
  sump. -/
  processingArea : Bool
  /-- (e) berms, curbing or dikes around storage areas. -/
  berms : Bool
  /-- (f) oil/water separators treat discharges. -/
  oilWaterSeparators : Bool
  deriving DecidableEq, Repr

def swp3Ok (p : SWP3) : Bool :=
  p.beforeApplication && p.approvedByPollutionControl && p.siteMapComplete &&
  decide (p.spillLookbackYears ≥ 3) && p.fluidsContained &&
  decide (p.mercuryRemovalDays ≤ 5) && p.mercuryContained &&
  p.processingArea && p.berms && p.oilWaterSeparators

/-- Part 7 as a whole. -/
structure Part7 where
  sign : IdSign
  fence : Fence
  permitted : Nat
  access : Access
  extinguishersOk : Bool
  hotWork : Bool
  hotWorkPermit : Bool
  swp3 : SWP3
  deriving DecidableEq, Repr

def part7Ok (p : Part7) : Bool :=
  idSignOkMm p.sign && fence2021Ok p.permitted p.fence && accessOk p.access &&
  p.extinguishersOk && hotWorkOk p.hotWork p.hotWorkPermit && swp3Ok p.swp3

/-! ### Part 8: suspension and revocation -/

/-- § 8.01: an unscreened yard's license *shall* be suspended, until screened. -/
def mustSuspend (screenedPerStatuteAndOrdinance : Bool) : Bool := !screenedPerStatuteAndOrdinance

/-- § 8.02: a license suspended more than 14 days without compliance is
automatically revoked. -/
def autoRevoked (daysSuspended : Nat) (compliant : Bool) : Bool :=
  decide (daysSuspended > 14) && !compliant

/-- § 8.03: written notice by certified mail, return receipt requested, to the
business address in the application, for suspension or revocation. -/
structure Notice where
  written : Bool
  certifiedReturnReceipt : Bool
  toApplicationAddress : Bool
  deriving DecidableEq, Repr

def noticeOk (n : Notice) : Bool := n.written && n.certifiedReturnReceipt && n.toApplicationAddress

/-- § 8.04: a written hearing request to the County Judge within 30 days of
receipt of the notice of revocation. -/
def hearingTimely (noticeReceived requested : Nat) (written : Bool) : Bool :=
  written && decide (requested ≤ noticeReceived + 30)

/-- § 8.04: outcomes of the hearing. -/
inductive Outcome where
  | upheld | reinstated
  deriving DecidableEq, Repr

/-- § 8.04: without a timely request there is no reinstatement; further
operation needs a new license as a New Facility. -/
def mustReapplyAsNew (timely : Bool) : Bool := !timely

/-- § 8.04, first sentence: the hearing is "before the Commissioners' Court". -/
def hearingForumFirst : List Officer := [.commissionersCourt]

/-- § 8.04, second and third sentences: the County Judge sets it before the
County Judge or a Hearing Examiner the Judge appoints, who decides. -/
def hearingForumSecond : List Officer := [.countyJudge, .hearingExaminer]

/-! ### Part 9: enforcement -/

/-- § 9.01(a): the fine range for each offense, in cents. The ordinance
quotes Transportation Code § 396.045 ($100 to $500) and says an amended
statute governs, so the range is a parameter with the quoted default. -/
structure FineRange where
  minCents : Nat := 10000
  maxCents : Nat := 50000
  deriving DecidableEq, Repr

/-- § 9.01(a): each day a violation continues is a separate offense, so `days`
of violation expose the operator to a fine within `days` times the range. -/
def fineWithin (r : FineRange) (days fine : Nat) : Bool :=
  decide (days * r.minCents ≤ fine) && decide (fine ≤ days * r.maxCents)

/-- § 9.01(b): an unscreened yard, or one operated away from the location
"approved by commissioners court", *may* be suspended or revoked. -/
def maySuspendOrRevoke (screened atApprovedLocation : Bool) : Bool :=
  !screened || !atApprovedLocation

/-- § 9.01(b): who approves the location, by that subsection's words. -/
def locationApprover901 : Officer := .commissionersCourt

/-- §§ 4.03(f), 5.02, 5.03, 6.08(h): who approves the location elsewhere. -/
def locationApprover : Officer := .countyEngineer

/-- § 9.01(c): the County is entitled to an injunction against a violation or
threatened violation. -/
def injunctionAvailable (violation threatened : Bool) : Bool := violation || threatened

/-- § 9.01(d): other remedies under other law are preserved. -/
def otherRemediesPreserved : Bool := true

/-! ### Part 11: fees -/

/-- Part 11: the fees. -/
structure Fees where
  /-- Non-refundable fee on approval of issuance, renewal or modification,
  in cents: $500. -/
  license : Nat := 50000
  /-- The annual fire and life safety inspection fee, in cents, on the schedule
  Commissioners Court sets under Local Government Code chs. 233 and 352 (not
  in the data). -/
  fireInspection : Nat
  deriving DecidableEq, Repr

/-- Part 11: the license fee is due before the license is issued or takes
effect, and is not refunded. -/
def refundable : Bool := false

/-- Part 11: what an Applicant pays for one issuance, renewal or modification. -/
def amountDue (f : Fees) : Nat := f.license + f.fireInspection

/-- Part 11: fees are deposited to the general fund (Transp. Code § 396.041(d)). -/
inductive Fund where
  | general | other
  deriving DecidableEq, Repr

def feeDeposit : Fund := .general

/-- Transportation Code § 396.041(c)(2)(B): the most a county of 3.3 million
or more may charge, in cents. -/
def stateCapLargeCounty : Nat := 50000

/-! ## 3. Statements and proofs -/

/-- § 1.01: three of five commissioners voting carry an amendment; two do not. -/
example : mayAmend 3 5 = true := by decide
example : mayAmend 2 5 = false := by decide

/-- § 2.10: land within 2,500 feet of the ship channel centerline is not
Unincorporated Area, so a yard there outside any city needs no county
license under this ordinance. -/
theorem ship_channel_yard_unlicensed (y : Yard) (today : Nat)
    (h : y.location.shipChannelFeet ≤ 2500) : licenseRequired y today = false := by
  simp [licenseRequired, applies, unincorporated]
  intro _ h2; omega

/-- §§ 4.02(3), 4.04(a)(1), 4.05(a): a yard that began on exactly June 1, 1987
or exactly January 1, 2010 is neither excepted as pre-1987, nor Existing,
nor (unless an enlarged salvage yard) New. -/
theorem start_date_gaps (k : Kind) (l : Location) :
    (∀ d, d = 19870601 ∨ d = 20100101 →
      let y : Yard := { kind := k, location := l, began := d }
      decide (y.began < 19870601) = false ∧ isExistingFacility y = false ∧ isNewFacility y = false) := by
  intro d hd
  rcases hd with rfl | rfl <;> simp [isExistingFacility, isNewFacility]

/-- The gaps are exactly those two days among licensed yards that are neither
recycling nor enlarged. -/
theorem every_other_date_classified (y : Yard) (h1 : y.began ≠ 19870601) (h2 : y.began ≠ 20100101) :
    decide (y.began < 19870601) = true ∨ isExistingFacility y = true ∨ isNewFacility y = true := by
  simp [isExistingFacility, isNewFacility]; omega

/-- § 4.04(a)(2): enlarging a junkyard does not make it a New Facility. -/
theorem junkyard_enlargement_not_new (l : Location) (d : Nat) (h : d ≤ 20100101) :
    isNewFacility { kind := .junkyard, location := l, began := d, enlarged := true } = false := by
  simp [isNewFacility]; omega

/-- ...while enlarging a salvage yard of any date does. -/
theorem salvage_enlargement_new (l : Location) (d : Nat) :
    isNewFacility { kind := .salvageYard, location := l, began := d, enlarged := true } = true := by
  simp [isNewFacility]

/-- § 6.02: literally, only salvage yards must be screened; the readings differ
on junkyards. -/
theorem screening_readings_differ : mustScreenLiteral .junkyard ≠ mustScreenBroad .junkyard := by
  decide

/-- § 6.03 is redundant: any yard it excepts from screening is already outside
the ordinance under § 4.02. -/
theorem screening_exception_redundant (y : Yard) (today : Nat) (h : screeningExcepted y = true) :
    licenseRequired y today = false := by
  simp [screeningExcepted] at h
  simp only [licenseRequired, excepted]
  rcases h with h | h <;> simp [h]

/-- § 6.08(a), (g): a well 100 feet away bars a salvage yard established in
2015 but not a junkyard established the same day, all else clear. -/
theorem well_rule_by_kind (f : Findings) (hd : f.notDetrimental = true) (hp : f.part7 = true)
    (he : f.noEnvironmentalHazard = true) :
    newLocationOk .junkyard 20150101 { well := some 100 } f = true ∧
    newLocationOk .salvageYard 20150101 { well := some 100 } f = false := by
  simp [newLocationOk, clear, hd, hp, he]

/-- For yards established on or after June 1, 2021 the well rule binds both
kinds. -/
theorem well_rule_after_2021 (k : Kind) (est : Nat) (h : est ≥ 20210601) (s : Surroundings)
    (f : Findings) (w : Nat) (hw : w ≤ 150) (hs : s.well = some w) :
    newLocationOk k est s f = false := by
  have h1 : ¬ est < 20210601 := by omega
  cases k <;> simp [newLocationOk, clear, hs, h1] <;> intros <;> omega

/-- § 6.08(a): the setback doubles from 300 to 600 feet on September 1, 2013. -/
theorem setback_steps : sensitiveSetback 20130831 = 300 ∧ sensitiveSetback 20130901 = 600 := by
  decide

/-- § 6.08(a): the burden-of-proof sentence leaves out residential
subdivisions, which the distance rule protects. -/
theorem burden_omits_subdivision : burdenOnOperator true .subdivision = false := rfl

/-- § 6.04(e) vs § 7.02: a fence two inches off the ground passes the first
and fails the second for a facility permitted after June 1, 2021. -/
theorem fence_gap_rules_differ :
    let f : Fence := { solidBarrier := true, heightInches := 96, earthTone := true,
                       otherSigns := false, continuous := true, materialsListed := true,
                       groundGapInches := 2, plumbAndSquare := true, footerInches := 6 }
    constructionOk f = true ∧ fence2021Ok 20220101 f = false := by
  decide

/-- § 7.01: 101.8 mm characters meet "4 inches" but not "102 mm". -/
theorem sign_units_disagree :
    let s : IdSign := { legibleAndVisibleFromStreet := true, contrasting := true,
                        arabicOrLetters := true, spelledOut := false,
                        heightTenthMm := 1018, strokeTenthMm := 127, maintained := true }
    idSignOkInches s = true ∧ idSignOkMm s = false := by
  decide

/-- The millimetre reading is the stricter: whatever meets it meets the
inch reading. -/
theorem mm_reading_stricter (s : IdSign) (h : idSignOkMm s = true) : idSignOkInches s = true := by
  unfold idSignOkMm at h
  unfold idSignOkInches
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  obtain ⟨⟨⟨⟨⟨⟨a, b⟩, c⟩, d⟩, e⟩, f⟩, g⟩ := h
  exact ⟨⟨⟨⟨⟨⟨a, b⟩, c⟩, d⟩, by omega⟩, f⟩, g⟩

/-- § 4.06 vs § 5.04: § 4.06 *permits* renewal when eligible; § 5.04 *requires*
it once fee, application and requirements are in. The same facts give a
duty under one and only a discretion under the other. -/
theorem renewal_may_vs_shall (r : RenewalFacts) (i : Issuance) (h : renewalEligible r = true)
    (hf : i.feePaid = true) (ha : i.completeApplication = true) (hi : i.passedFireInspection = true) :
    mayRenew r = true ∧ mustRenew i true = true := by
  simp [mayRenew, mustRenew, h, hf, ha, hi]

/-- § 8.04: the two sentences name different forums. -/
theorem hearing_forum_conflict : ∀ o ∈ hearingForumFirst, o ∉ hearingForumSecond := by
  decide

/-- § 9.01(b) vs §§ 4.03(f), 5.02, 6.08(h): different approvers of the
location. -/
theorem location_approver_mismatch : locationApprover901 ≠ locationApprover := by decide

/-- Part 11: the $500 fee is the state ceiling for a county of 3.3 million or
more; it cannot be raised without a change in state law. -/
theorem fee_at_state_cap : ({ fireInspection := 0 } : Fees).license = stateCapLargeCounty := rfl

/-- Part 11: whatever the inspection fee, an Applicant pays at least $500. -/
theorem amount_at_least_500 (x : Nat) : amountDue { fireInspection := x } ≥ 50000 := by
  simp [amountDue]

/-- § 8.02: suspension of exactly 14 days does not revoke; 15 days does. -/
theorem revocation_after_14 : autoRevoked 14 false = false ∧ autoRevoked 15 false = true := by
  decide

/-- § 8.01 with § 8.02: an unscreened yard's license must be suspended, and if
still unscreened after 14 days is revoked. -/
theorem unscreened_path (d : Nat) (h : d > 14) :
    mustSuspend false = true ∧ autoRevoked d false = true := by
  simp [mustSuspend, autoRevoked]; omega

/-- § 8.04: missing the 30-day window forces a New Facility application. -/
example : mustReapplyAsNew (hearingTimely 100 131 true) = true := by decide
example : mustReapplyAsNew (hearingTimely 100 130 true) = false := by decide

/-- § 9.01(a) with the statute's default range: ten days of violation can draw
at most $5,000 in fines and at least $1,000. -/
theorem ten_days_range :
    fineWithin ({} : FineRange) 10 500000 = true ∧ fineWithin ({} : FineRange) 10 500001 = false ∧ fineWithin ({} : FineRange) 10 99999 = false := by
  decide

/-- § 9.01(a): for every statutory range, the total fine is at most the
number of days times the maximum. -/
theorem fine_bound (r : FineRange) (days fine : Nat) (h : fineWithin r days fine = true) :
    fine ≤ days * r.maxCents := by
  simp [fineWithin] at h; exact h.2

/-- § 4.03: the latest the sign photo can arrive is six days after the notice
of the preliminary determination. -/
theorem photo_deadline (p : Procedure) (h : applicantNoticeOk p = true) :
    p.signPhotoSent ≤ p.preliminaryNotice + 6 := by
  simp [applicantNoticeOk] at h; omega

/-- § 4.03: the affidavit of mailing can come as late as 25 days before the
hearing, but no later than that if mailing was at the deadline. -/
theorem affidavit_before_hearing (p : Procedure) (h : applicantNoticeOk p = true) :
    p.affidavit + 25 ≤ p.hearing := by
  simp [applicantNoticeOk] at h; omega

/-- A compliant notice timeline. -/
example : applicantNoticeOk
    { onPrescribedForm := true, preliminaryNotice := 0, signPosted := 4, signContentsOk := true,
      englishAndSpanish := true, signPhotoSent := 5, mailed := 10, mailRadiusFeet := 1000,
      noticeFormatOk := true, affidavit := 14, hearing := 40 } = true := by decide

/-- A mailing only 29 days before the hearing fails. -/
example : applicantNoticeOk
    { onPrescribedForm := true, preliminaryNotice := 0, signPosted := 4, signContentsOk := true,
      englishAndSpanish := true, signPhotoSent := 5, mailed := 11, mailRadiusFeet := 1000,
      noticeFormatOk := true, affidavit := 14, hearing := 40 } = false := by decide

/-- § 4.05(c)(3): a junkyard 40 feet from a highway right-of-way cannot get an
Existing Facility license; a salvage yard at the same spot can (the 50-foot
rule in § 4.05 is for junkyards only). -/
theorem existing_row_rule_by_kind (f : Findings) (h1 : f.noEnvironmentalHazard = true)
    (h2 : f.notDetrimental = true) (h3 : f.otherReviewsMet = true) (h4 : f.statutoryScreening = true)
    (h5 : f.part7 = true) :
    existingLocationOk .junkyard { rightOfWay := some 40 } f = false ∧
    existingLocationOk .salvageYard { rightOfWay := some 40 } f = true := by
  simp [existingLocationOk, clear, h1, h2, h3, h4, h5]

/-- § 6.08(b): every New Facility must be more than 50 feet from the
right-of-way, whatever its kind or date. -/
theorem new_row_rule (k : Kind) (est : Nat) (s : Surroundings) (f : Findings) (d : Nat)
    (hd : d ≤ 50) (h : s.rightOfWay = some d) : newLocationOk k est s f = false := by
  have : ¬ d > 50 := by omega
  cases k <;> simp [newLocationOk, clear, h, this]

/-- § 6.08(c): no New Facility in a floodplain or floodway. -/
theorem no_floodplain (k : Kind) (est : Nat) (s : Surroundings) (f : Findings)
    (h : s.inFloodplainOrFloodway = true) : newLocationOk k est s f = false := by
  cases k <;> simp [newLocationOk, h]

/-- § 4.06: a revoked, suspended or expired license cannot be renewed. -/
theorem no_renewal_if_lapsed (r : RenewalFacts) (h : r.revokedSuspendedOrExpired = true) :
    renewalEligible r = false := by
  simp [renewalEligible, h]

/-- § 4.06: renewals chain year on year from the prior termination. -/
example : renewalEnds (renewalEnds 0) = 2 * termDays := by decide

/-- § 4.07: a written denial without reasons is not a valid decision. -/
example : exemptionDecisionOk { granted := false, inWriting := true, reasonsGiven := false } = false := by
  decide

/-- § 7.06(c): mercury switches removed on day 6 fail the plan. -/
theorem mercury_five_days (p : SWP3) (h : p.mercuryRemovalDays = 6) : swp3Ok p = false := by
  simp [swp3Ok, h]

/-- § 7.03: a 19-foot gate fails. -/
example : accessOk { loadPounds := 75000, reachesAllParts := true, widthFeet := 19, knoxLock := true } = false := by
  decide

/-- § 6.06: outside business hours an unlocked gate fails. -/
example : gateOk true true false false = false := by decide

/-- § 4.02(3): a yard operating since 1980 needs no license. -/
example : licenseRequired (Yard.mk .junkyard { shipChannelFeet := 10000 } false 19800101 false)
    20240101 = false := by decide

/-- § 4.01: a 2015 salvage yard in the unincorporated area needs a license. -/
example : licenseRequired (Yard.mk .salvageYard { shipChannelFeet := 10000 } false 20150101 false)
    20240101 = true := by decide

/-- Definitions: two vehicles for parts are not a salvage yard; three are. -/
example : isSalvageYard { vehiclesForParts := 2 } = false ∧ isSalvageYard { vehiclesForParts := 3 } = true := by
  decide

/-- § 2.04: a wrecked vehicle is never junk. -/
theorem wrecked_not_junk (m : Material) (h : m.isWreckedVehicle = true) : isJunk m = false := by
  simp [isJunk, h]

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(28, "Ordinance_Of_Harris_County,_Texas_Regarding_Licensing_Of_Junkyards_And_Automotive_Wrecking_And_Salvage_Yards"),
   (28, "Sec_1.01_Authority_To_Regulate"),
   (28, "Sec_1.02_Area_Covered_By_Ordinance"),
   (28, "Sec_2.01_Applicant"),
   (28, "Sec_2.02_Automotive_Wrecking_And_Salvage_Yard"),
   (28, "Sec_2.03_County_Engineer"),
   (28, "Sec_2.04_Junk"),
   (28, "Sec_2.05_Junkyard"),
   (28, "Sec_2.06_License"),
   (28, "Sec_2.07_Person"),
   (28, "Sec_2.08_Proposed_Yard"),
   (28, "Sec_2.09_Recycling_Business"),
   (28, "Sec_2.10_Unincorporated_Area"),
   (28, "Sec_2.11_Wrecked_Vehicle"),
   (28, "Sec_3.01_Administration_By_The_County_Engineer_(Subchapter_28D)"),
   (28, "Sec_3.02_Responsibility_Of_Other_Officials"),
   (28, "Sec_4.01_License_Required"),
   (28, "Sec_4.02_Exception"),
   (28, "Sec_4.03_Application_And_Approval_Procedure_For_License"),
   (28, "Sec_4.04_License_Requirements_For_New_Facility"),
   (28, "Sec_4.05_License_Requirements_For_Existing_Facility"),
   (28, "Sec_4.06_License_Renewal_Requirements"),
   (28, "Sec_4.07_Request_For_Exemption"),
   (28, "Sec_5.01_Issuance_Of_Licenses"),
   (28, "Sec_5.02_Initial_Licenses"),
   (28, "Sec_5.03_Licenses_For_Increase_In_Land_Area_\\_Change_In_Location"),
   (28, "Sec_5.04_Annual_Renewal_Of_Licenses"),
   (28, "Sec_5.05_Required_Fire_And_Life_Safety_Inspection"),
   (28, "Sec_5.06_Posting_Of_Licenses"),
   (28, "Sec_6.01_Applicability"),
   (28, "Sec_6.02_Screening_Requirements"),
   (28, "Sec_6.03_Exception_To_Screening_Requirements"),
   (28, "Sec_6.04_Construction_And_Maintenance_Of_Screening"),
   (28, "Sec_6.05_Wall_Or_Door_As_Part_Of_Fence"),
   (28, "Sec_6.06_Gate_Required"),
   (28, "Sec_6.07_Display_Or_Outside_Fence_Prohibited"),
   (28, "Sec_6.08_Location_Of_Yard"),
   (28, "Sec_7.01_Premise_Identification"),
   (28, "Sec_7.02_Fencing_Requirements"),
   (28, "Sec_7.03_Access_Road"),
   (28, "Sec_7.04_Fire_Extinguishers"),
   (28, "Sec_7.05_Cutting,_Welding_Or_Other_Hot_Works_Operations"),
   (28, "Sec_7.06_Stormwater_Pollution_Plan_(SWP3)"),
   (28, "Sec_8.01_Suspension_Of_License_Screening_Requirement"),
   (28, "Sec_8.02_Revocation_Of_License"),
   (28, "Sec_8.03_Notice_Of_Revocation"),
   (28, "Sec_8.04_Hearing_On_Revocation"),
   (28, "Sec_9.01_Enforcement"),
   (28, "Sec_9.02_Violation_Of_Conditions_Of_Ordinance"),
   (28, "Part_10_Forms_And_Records"),
   (28, "Part_11_Fees")]

#guard countyCitesExist countyCites

/-- State sections the ordinance rests on or cites. -/
def cites : List (Code × String) :=
  [(.TN, "396.001"), (.TN, "396.041"), (.TN, "396.045"), (.TN, "397.001")]

#guard citesExist cites

end TxLaw.Harris.Rules.BusinessJunkyards
