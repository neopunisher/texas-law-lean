import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 33, Articles VIII–XI: super neighborhoods, major plans, heritage and conservation districts

Written from the printed code (Supplement No. 92). Written out:

* § 33-324: the super neighborhood alliance's vote;
* §§ 33-374, 33-376, 33-377: the thoroughfare plan's September deadline, the
  two-year bar after a disapproved amendment or an approved alternative
  alignment, 20-day notice and its exemption;
* §§ 33-402, 33-403, 33-405, 33-407: the bicycle advisory committee (twenty
  voting, three ex officio), terms, quorum, quarterly meetings;
* §§ 33-421, 33-423 to 33-425: the walkable places plan: the 50% frontage
  petition, the 100% waiver of the informational meeting, the five-year bar,
  widths, notice;
* §§ 33-441, 33-443 to 33-446: the transit-oriented development plan: the
  one-year bar, the half-mile eligibility and its exclusions, primary streets,
  notice;
* §§ 33-504, 33-505: heritage district size and applicants;
* §§ 33-602, 33-603, 33-604, 33-605, 33-607, 33-609: conservation districts:
  51% support, 30-day response, the 181/211/241-day pause on permits, the
  60-day HAHC review, the penalty.

Lengths in feet; days and years as counts.

What the text leaves open, each stated as a theorem:

* **"Article II" for the general plan.** §§ 33-421(b) and 33-441(b) require
  consistency with "the general plan described in article II of this chapter";
  Article II is the planning commission, the general plan is Article III, as
  §§ 33-371 and 33-391 say (`general_plan_article_mismatch`).
* **§ 33-505(e) checks the wrong subsection.** It reviews an application
  against "the criteria set forth in section 33-505(b)", which lists what an
  application contains; the criteria are in § 33-504 (`heritage_criteria_reference`).
* **Short connectors: primary and not primary.** § 33-445(b): a TOD street "300
  feet or less" connecting primary streets "will be designated as a primary TOD
  street"; (c)(2): a street over 50% heavy industrial "shall not be" one
  (`short_industrial_connector_conflict`).
* **The bicycle committee's quorum.** § 33-405 "A majority of the committee
  members"; § 33-402 has twenty voting and three ex officio members, so 11 or 12
  (`bicycle_quorum_two_readings`); and vacancies lower it
  (`bicycle_vacancy_lowers_quorum`, two of them; one is enough only when the ex
  officio members are not counted), the opposite of § 33-19's planning
  commission rule.
* **A conservation application is never "deemed complete".** § 33-605 extends
  the pause on permits to "211" or "241 calendar days after the application is
  deemed complete". § 33-603 speaks of "the application" (§ 33-602(a) only
  says no "formal application or petition is required"), but no step deems it
  complete or dates that (`conservation_extension_anchor`). The 181 days
  themselves have no stated start either; the notice placed in the permitting
  system (§ 33-603(b)), which § 33-605 names, is the likely one.
* **Council deferrals.** § 33-605 counts HAHC deferrals ("once", "two or more
  times") but says of council only that "60 days will be added" if it "defers
  ... or remands"; read as 60 days once (`council_deferrals_add_once`).
* **Ordinary maintenance.** § 33-606(b)(1) protects work "which does not
  involve a structural change or the outward appearance thereof"; read as no
  structural change and no change in outward appearance
  (`maintenance_needs_both`).

Also stated, not findings: § 33-424(e) (on a major thoroughfare the MTFP
right-of-way width prevails over the walkable places plan) and § 33-441(c)
(the walkable places plan prevails over the TOD plan) are consistent; the
waiting periods differ by plan, two years after a disapproved MTFP amendment
or an approved alternative alignment (§ 33-376(d)), five after a denied walkable
places petition (§ 33-423(h)), one
after a TOD amendment that evaluated the street (§ 33-443(c)) (`bars_differ`).

Not modelled: the super neighborhood councils' formation (judgment of the
mayor), plan contents, design-guideline topics (§ 33-603(a)(4)), the
conservation district criteria (§ 33-604, each a Bool). A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.Houston.Ch33PlansAndDistricts

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Local Government Code § 211.003 (zoning regulations), § 211.007 (zoning
commission notice and hearing, which § 33-603(h), (j), (k) incorporate through
"Chapter 211"), § 54.001 (penalties, reached through § 33-609 and § 1-6). -/
def cites : List (Code × String) := [(.LG, "211.003"), (.LG, "211.007"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["33-324", "33-374", "33-376", "33-377", "33-402", "33-403", "33-405",
   "33-407", "33-421", "33-423", "33-424", "33-425", "33-441", "33-443", "33-444", "33-445",
   "33-446", "33-504", "33-505", "33-602", "33-603", "33-604", "33-605", "33-606", "33-607",
   "33-609"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## § 33-324: the alliance -/

/-- § 33-324: "A majority vote of the alliance members present and voting,
constituting a quorum". The quorum itself is in a 2003 memorandum, not the
code; it is an input. -/
def allianceAdopts (quorumPresent : Bool) (yes no : Nat) : Bool := quorumPresent && decide (no < yes)

/-! ## The general plan's article -/

/-- Chapter 33's articles, by number. -/
def articleTitle : Nat → String
  | 1 => "IN GENERAL"
  | 2 => "PLANNING COMMISSION"
  | 3 => "GENERAL PLAN"
  | 4 => "CITY SURVEYS"
  | _ => "other"

/-- §§ 33-371, 33-391 say "article III"; §§ 33-421(b), 33-441(b) "article II". -/
def generalPlanArticleCited : List (String × Nat) :=
  [("33-371", 3), ("33-391", 3), ("33-421", 2), ("33-441", 2)]

theorem general_plan_article_mismatch :
    (generalPlanArticleCited.filter fun p => articleTitle p.2 != "GENERAL PLAN").map (·.1) =
      ["33-421", "33-441"] := by decide

/-! ## §§ 33-374 to 33-377: the major thoroughfare and freeway plan -/

/-- § 33-374(b): "on or before the last day of September". Months 1–12. -/
def mtfpTimely (month : Nat) : Bool := decide (month ≤ 9)

/-- § 33-377(a), (c): mail and publication "no later than 20 days before the
date of the public hearing"; (d): mail notice is not needed for a city,
governmental or transit-authority application presented "at no fewer than two
public meetings held with civic clubs, super neighborhood councils, or other
groups representing property owners within the area". `ownerGroupMeetings`
counts only meetings held with such groups. -/
def mtfpMailNoticeNeeded (publicApplicant : Bool) (ownerGroupMeetings : Nat) : Bool :=
  !(publicApplicant && decide (2 ≤ ownerGroupMeetings))

def mtfpNoticeOk (noticeDay hearingDay : Nat) : Bool := daysBefore 20 ⟨noticeDay⟩ ⟨hearingDay⟩

/-- The ineligibility bars, in years: § 33-376(d) "two years" (after a
disapproval or an approved alternative alignment), § 33-423(h) "five years",
§ 33-443(c) "one year". -/
def barYears : String → Nat
  | "MTFP" => 2
  | "WPP" => 5
  | "TODP" => 1
  | _ => 0

/-- The exceptions. § 33-423(h) bars only inclusion "in a new petition", so not
an amendment the planning official initiates (§ 33-423(a)(1)), and the official
"may allow" a new petition on "new information unknown at the time of the prior
petition or substantially changed circumstances". § 33-443(c) excepts a transit
station "added to or removed from" the plan within one-half mile, and an error
the planning official determines. § 33-376(d) has none. -/
inductive BarException where
  | cityInitiated | officialAllowed | stationAddedOrRemoved | errorFound
  deriving DecidableEq, Repr

def exceptsBar : String → BarException → Bool
  | "WPP", .cityInitiated => true
  | "WPP", .officialAllowed => true
  | "TODP", .stationAddedOrRemoved => true
  | "TODP", .errorFound => true
  | _, _ => false

/-- A street may be put forward again after the bar, or under an exception. -/
def eligibleAgain (plan : String) (yearsSince : Nat) (exception : Option BarException := none) : Bool :=
  decide (barYears plan ≤ yearsSince) || exception.any (exceptsBar plan)

example : eligibleAgain "WPP" 2 (some .officialAllowed) = true ∧
    eligibleAgain "TODP" 0 (some .stationAddedOrRemoved) = true ∧
    eligibleAgain "MTFP" 0 (some .officialAllowed) = false := by decide

/-- § 33-376(d): "If the commission votes to disapprove an application ... or if
the commission approves an alternative street alignment, any street included in
the application is ineligible". -/
def mtfpBarred (disapproved alternativeApproved : Bool) (yearsSince : Nat) : Bool :=
  (disapproved || alternativeApproved) && !eligibleAgain "MTFP" yearsSince

example : mtfpBarred false true 0 = true ∧ mtfpBarred false false 0 = false := by decide

theorem bars_differ :
    eligibleAgain "MTFP" 2 = true ∧ eligibleAgain "WPP" 2 = false ∧ eligibleAgain "TODP" 1 = true := by
  decide

/-! ## §§ 33-402 to 33-407: the bicycle advisory committee -/

/-- § 33-402(a): "twenty voting members and three nonvoting ex officio members". -/
def bikeVoting : Nat := 20
def bikeExOfficio : Nat := 3

/-- § 33-405: "A majority of the committee members shall constitute a quorum
...; however, in the event of a vacancy ..., a majority of the remaining
members". `countExOfficio`: whether the three count among "committee members". -/
def bikeQuorum (countExOfficio : Bool) (vacancies : Nat) : Nat :=
  let members := bikeVoting - vacancies + (if countExOfficio then bikeExOfficio else 0)
  members / 2 + 1

theorem bicycle_quorum_two_readings : bikeQuorum false 0 = 11 ∧ bikeQuorum true 0 = 12 := by decide

theorem bicycle_vacancy_lowers_quorum : bikeQuorum false 2 = 10 ∧ bikeQuorum false 2 < bikeQuorum false 0 := by
  decide

/-- One vacancy lowers it only when the ex officio members are not counted. -/
example : bikeQuorum false 1 < bikeQuorum false 0 ∧ bikeQuorum true 1 = bikeQuorum true 0 := by decide

/-- § 33-403(b): even positions' terms expire January 1, 2018 and every second
year after; odd positions January 1, 2019 and every second year after. -/
def bikeTermExpires (position year : Nat) : Bool :=
  decide (2018 ≤ year) && position % 2 == year % 2

/-- § 33-402(b)(2): voting members "at least 18 years of age". -/
def bikeMemberAgeOk (age : Nat) : Bool := decide (18 ≤ age)

/-- § 33-407(a): "at least once per quarter during a calendar year". Meetings
held in each quarter. -/
def bikeMeetingsOk (perQuarter : List Nat) : Bool := perQuarter.length == 4 && perQuarter.all (0 < ·)

/-! ## §§ 33-423 to 33-425: the walkable places plan -/

/-- § 33-423(a)(2): a petition of owners "representing at least fifty percent
of the total linear street frontage along each street segment". Pairs of
(petitioners' frontage, total frontage), one per segment. -/
def wppPetitionOk (segments : List (Nat × Nat)) : Bool :=
  segments.all fun (p, t) => decide (t ≤ 2 * p)

/-- § 33-423(d): "Unless requested by the petitioners, an informational meeting
shall not be required for a petition by property owners representing 100%". -/
def wppInfoMeetingNeeded (cityInitiated : Bool) (segments : List (Nat × Nat)) (requested : Bool) : Bool :=
  cityInitiated || requested || !(segments.all fun (p, t) => p == t)

/-- 50% on each segment is needed: 90% overall does not carry a segment at 40%. -/
example : wppPetitionOk [(900, 1000), (40, 100)] = false := by decide

/-- § 33-424(c): pedestrian realm widths; (d): sidewalk widths. -/
def realmFromPropertyLine : List Nat := [0, 5, 10, 15, 20]
def realmFromCurb : List Nat := [10, 12, 15, 18, 20]
def sidewalkWidths : List Nat := [6, 8, 10]

/-- § 33-424(e): "When a WP street is also a major thoroughfare, the minimum
right-of-way width established by the major thoroughfare and freeway plan shall
prevail." -/
def rowWidth (wpp mtfp : Nat) (isMajorThoroughfare : Bool) : Nat := if isMajorThoroughfare then mtfp else wpp

/-- § 33-424(b): a secondary street "may only be designated if the street
segment connects to a primary WP street directly or indirectly". -/
def secondaryOk (connectsToPrimary : Bool) : Bool := connectsToPrimary

/-- § 33-425(a), (d): mail and website "no later than 30 days before"; (c): "at
least two notification signs on each street segment ... no later than 15 days
before", but the planning official may "approve an alternative to the number and
location of signs". `approvedAlternative`: one was approved and the signs posted
as it says. -/
def wppNoticeOk (mailDay webDay signDay meetingDay signs : Nat) (approvedAlternative : Bool := false) :
    Bool :=
  daysBefore 30 ⟨mailDay⟩ ⟨meetingDay⟩ && daysBefore 30 ⟨webDay⟩ ⟨meetingDay⟩ &&
  daysBefore 15 ⟨signDay⟩ ⟨meetingDay⟩ && (decide (2 ≤ signs) || approvedAlternative)

example : wppNoticeOk 0 0 0 40 1 = false ∧ wppNoticeOk 0 0 0 40 1 true = true := by decide

/-! ## §§ 33-441 to 33-446: the transit-oriented development plan -/

/-- § 33-444(a): "within a one-half mile walking distance" of a station. -/
def potentiallyEligible (walkFt : Nat) : Bool := decide (walkFt ≤ 2640)

/-- A potentially eligible segment, § 33-444(b). Percentages of its length. -/
structure Segment where
  walkFt : Nat
  lengthFt : Nat
  pctSingleFamily : Nat
  /-- abutting single-family on lots of 3,500 square feet or more -/
  pctSFLarge : Nat
  majorThoroughfare : Bool
  /-- in a special minimum lot size or special minimum building line block, or
  within a special minimum lot size area -/
  specialMinLot : Bool
  gradeSeparated : Bool
  inCBD : Bool
  frontageRoad : Bool
  capped : Bool
  meetsDesignManual : Bool
  /-- "plans approved by the city engineer showing the location of the
  back-of-curb or edge of roadway after roadway reconstruction" -/
  approvedReconstructionPlans : Bool
  connected : Bool
  pctHeavyIndustrial : Nat
  /-- the station `walkFt` away exists, or is proposed "with a contract for
  construction approved by METRO" (§ 33-445(a)) -/
  stationExistingOrContracted : Bool
  deriving DecidableEq, Repr

/-- § 33-444(b)(1)–(7) and the last paragraph: excluded if "More than 75%"
single-family, or "More than 50%" single-family on lots of 3,500 square feet or
more, not on a major thoroughfare; a special minimum lot size or building line
block or lot size area; grade-separated; in the central business district; a
frontage road unless capped; a roadway that "does not meet" the design manual's
width standards "or have plans approved by the city engineer" for
reconstruction; not connected. -/
def todEligible (s : Segment) : Bool :=
  potentiallyEligible s.walkFt &&
  !(decide (75 < s.pctSingleFamily) && !s.majorThoroughfare) &&
  !(decide (50 < s.pctSFLarge) && !s.majorThoroughfare) &&
  !s.specialMinLot && !s.gradeSeparated && !s.inCBD && !(s.frontageRoad && !s.capped) &&
  (s.meetsDesignManual || s.approvedReconstructionPlans) && s.connected

/-- § 33-445(a): primary if within 1,000 feet of an "existing transit station or
proposed transit station with a contract for construction approved by METRO" in
a qualifying area (one of (1)–(5), a Bool); (b): a connector "300 feet or less in length"
between primary streets "will be designated as a primary TOD street"; (c):
"shall not be a primary TOD street if" more than a quarter mile long or "More
than 50%" heavy industrial. `cFirst`: whether (c) overrides (b). -/
def todPrimary (cFirst : Bool) (s : Segment) (qualifyingArea connectsPrimaries : Bool) : Bool :=
  let a := decide (s.walkFt ≤ 1000) && s.stationExistingOrContracted && qualifyingArea
  let b := decide (s.lengthFt ≤ 300) && connectsPrimaries
  let c := decide (1320 < s.lengthFt) || decide (50 < s.pctHeavyIndustrial)
  todEligible s && (if cFirst then (a || b) && !c else b || (a && !c))

/-- A 200-foot connector between two primary streets, 80% heavy industrial. -/
def shortIndustrial : Segment :=
  { walkFt := 800, lengthFt := 200, pctSingleFamily := 0, pctSFLarge := 0, majorThoroughfare := false,
    specialMinLot := false, gradeSeparated := false, inCBD := false, frontageRoad := false,
    capped := false, meetsDesignManual := true, approvedReconstructionPlans := false,
    connected := true, pctHeavyIndustrial := 80, stationExistingOrContracted := true }

/-- A proposed station with no approved contract makes no primary street, and
approved reconstruction plans answer § 33-444(b)(7). -/
example :
    todPrimary false { shortIndustrial with pctHeavyIndustrial := 0, stationExistingOrContracted := false }
      true false = false ∧
    todEligible { shortIndustrial with meetsDesignManual := false, approvedReconstructionPlans := true } = true ∧
    todEligible { shortIndustrial with meetsDesignManual := false } = false := by decide

theorem short_industrial_connector_conflict :
    todPrimary false shortIndustrial false true = true ∧ todPrimary true shortIndustrial false true = false := by
  decide

/-- § 33-444(c): an eligible segment not primary is secondary. -/
inductive TodClass where
  | primary | secondary | notTod
  deriving DecidableEq, Repr

def todClass (cFirst : Bool) (s : Segment) (qualifyingArea connectsPrimaries : Bool) : TodClass :=
  if todPrimary cFirst s qualifyingArea connectsPrimaries then .primary
  else if todEligible s then .secondary else .notTod

/-- § 33-441(c): "When a street segment on the walkable places plan is eligible
for transit-oriented development street designation ..., the designation and
development standards under the WPP shall prevail." -/
def governingPlan (onWPP todEligible : Bool) : String :=
  if onWPP then "WPP" else if todEligible then "TODP" else "none"

/-- § 33-446(a), (c): mail and website "no later than 30 days before". -/
def todNoticeOk (mailDay webDay meetingDay : Nat) : Bool :=
  daysBefore 30 ⟨mailDay⟩ ⟨meetingDay⟩ && daysBefore 30 ⟨webDay⟩ ⟨meetingDay⟩

/-! ## §§ 33-504, 33-505: heritage districts -/

/-- § 33-504(a): "The minimum size for a heritage district is one block. There
is no maximum size"; contiguous, bordered by public rights-of-way; (b): one or
more elements of preservation. -/
def heritageOk (blocks elements : Nat) (contiguous bordered sharedHistory : Bool) : Bool :=
  decide (1 ≤ blocks) && decide (1 ≤ elements) && contiguous && bordered && sharedHistory

/-- § 33-505(a): applicants. (1) "A community-based organization that is
fiscally sound; in good standing with the state; and has documented work within
the proposed heritage district that aligns with the community's values and the
city's strategic plan for community improvement"; (2) "A community-based entity
that demonstrates fiscal capacity and the ability to implement and sustain its
vision and strategic plan for the proposed heritage district"; (3) "A civic
association". -/
inductive Applicant where
  | communityOrganization (fiscallySound goodStanding documentedAlignedWork : Bool)
  | communityEntity (fiscalCapacity canImplementAndSustain : Bool)
  | civicAssociation
  | other
  deriving DecidableEq, Repr

def mayApply : Applicant → Bool
  | .communityOrganization sound standing work => sound && standing && work
  | .communityEntity capacity sustain => capacity && sustain
  | .civicAssociation => true
  | .other => false

example : mayApply (.communityOrganization true false false) = false ∧
    mayApply (.communityOrganization true true true) = true ∧
    mayApply (.communityEntity true false) = false := by decide

/-- The subsections of § 33-505 as printed, with what each holds. -/
def section505 : List (Char × String) :=
  [('a', "who may apply"), ('b', "application contents"), ('c', "where to get forms"),
   ('d', "completeness"), ('e', "review"), ('f', "notice of approval")]

/-- § 33-505(e): "the criteria set forth in section 33-505(b)". (b) holds the
application's required contents, which (d) already checks for completeness;
the standards for designation are in § 33-504, the likely target. -/
theorem heritage_criteria_reference :
    section505.lookup 'b' = some "application contents" := by decide

/-- § 33-505(f): notice of approval on the website "within 30 days". -/
def heritageNoticeOk (approvedDay postedDay : Nat) : Bool := withinDaysStrict ⟨approvedDay⟩ ⟨postedDay⟩ 30

/-! ## §§ 33-602 to 33-609: conservation districts -/

/-- § 33-603(e)(1): notice "No more than 60 days after the documents ... are
in draft form"; (2): "A minimum of 30 days ... between the date of the notice
and the deadline". -/
def conservationNoticeOk (draftDay noticeDay : Nat) : Bool := withinDaysStrict ⟨draftDay⟩ ⟨noticeDay⟩ 60
def responseWindowOk (noticeDay deadlineDay : Nat) : Bool := daysBefore 30 ⟨noticeDay⟩ ⟨deadlineDay⟩

/-- § 33-603(f): "51% or more of the owners to whom notice was sent"; (e)(4):
public land counts only if a landmark or protected landmark. -/
def conservationSupported (supporting noticed : Nat) : Bool := decide (51 * noticed ≤ 100 * supporting)

example : conservationSupported 51 100 = true ∧ conservationSupported 50 100 = false := by decide

/-- § 33-604: the HAHC and council "must find" all four common features
(streetscapes, property sizes and uses, pattern of improvements, scale), and
"one of the following": an area developed by or for historically
underrepresented communities, or community sentiment or public pride. -/
def conservationCriteria (common : List Bool) (underrepresented sentiment : Bool) : Bool :=
  common.length == 4 && common.all id && (underrepresented || sentiment)

/-- § 33-605: no plat or permit "until" the HAHC's negative recommendation,
council's refusal, or "181 calendar days has elapsed, whichever is less";
"211" after one HAHC deferral, "241 calendar days after the application is
deemed complete" after two; "If council defers the application or remands the
application back to HAHC for reconsideration, 60 days will be added".
`councilDeferrals` counts deferrals and remands. **A choice:** 60 days once
however many; the text counts repetitions only for HAHC. `anchor`: the day
counted from: the notice day (the trigger the section names) or a
deemed-complete day (which no provision fixes). -/
def pauseEnds (anchor hahcDeferrals councilDeferrals : Nat) (hahcNo councilNo : Option Nat) : Nat :=
  let base := if hahcDeferrals = 0 then 181 else if hahcDeferrals = 1 then 211 else 241
  let byDays := anchor + base + (if councilDeferrals = 0 then 0 else 60)
  match hahcNo, councilNo with
  | some h, some c => min (min h c) byDays
  | some h, none => min h byDays
  | none, some c => min c byDays
  | none, none => byDays

/-- § 33-605(d), (e): permits applied for before the notice, or within the
proposed guidelines, proceed. -/
def permitMayIssue (day noticeDay : Nat) (end_ : Nat) (appliedBeforeNotice withinGuidelines : Bool) : Bool :=
  day < noticeDay || end_ ≤ day || appliedBeforeNotice || withinGuidelines

/-- What can anchor the 211 / 241 days: § 33-603 has "the application", but no
provision of the article deems it complete. -/
def conservationHasCompletenessStep : Bool := false

theorem conservation_extension_anchor :
    conservationHasCompletenessStep = false ∧ pauseEnds 0 1 0 none none = 211 ∧
    pauseEnds 0 2 1 none none = 301 := by decide

theorem council_deferrals_add_once :
    pauseEnds 0 0 1 none none = 241 ∧ pauseEnds 0 0 2 none none = 241 := by decide

/-- § 33-606(b): a district ordinance cannot prevent (1) "Ordinary maintenance,
repair or replacement of any exterior feature ... which does not involve a
structural change or the outward appearance thereof"; (2) landscaping; (3)
partial reconstruction after "fire, storm or other disaster". **A choice:** (1)
means no structural change and no change in outward appearance. -/
inductive CdWork where
  | maintenance (structuralChange changesOutwardAppearance : Bool)
  | landscaping | disasterReconstruction | other
  deriving DecidableEq, Repr

def cdProtected : CdWork → Bool
  | .maintenance structural appearance => !structural && !appearance
  | .landscaping => true
  | .disasterReconstruction => true
  | .other => false

theorem maintenance_needs_both :
    cdProtected (.maintenance true false) = false ∧ cdProtected (.maintenance false true) = false ∧
    cdProtected (.maintenance false false) = true := by decide

/-- § 33-607(d): HAHC review "completed in no more than 60 days", no deferral
without the applicant's consent. `completedDay`: `none` while still open. -/
def cdReviewLate (submittedDay today : Nat) (completedDay : Option Nat) : Bool :=
  !withinDaysStrict ⟨submittedDay⟩ ⟨completedDay.getD today⟩ 60

example : cdReviewLate 0 90 (some 90) = true ∧ cdReviewLate 0 90 (some 60) = false ∧
    cdReviewLate 0 61 none = true := by decide

/-- § 33-609: "intentionally, knowingly, recklessly, or with criminal
negligence" — any culpable mental state — then the § 1-6 fine. -/
inductive Culpability where
  | intentional | knowing | reckless | negligent | none_
  deriving DecidableEq, Repr

def cdOffense (violated : Bool) (m : Culpability) : Bool := violated && m != .none_

/-- § 33-609's fine is § 1-6(a)'s, each day a separate offense. -/
def cdMaxFine (days : Nat) : Cents := generalMaxFine days

/-! ### Questions for case law -/

namespace CaseLaw

def bicycleQuorum : OpenQuestion where
  sections := [(.LG, "211.007")]
  question := "Houston Code § 33-405: do the three ex officio members count among \
    the 'committee members' whose majority is a quorum?"
  assumed := "Both modelled (`bikeQuorum`)."

def shortConnector : OpenQuestion where
  sections := [(.LG, "211.003")]
  question := "Houston Code § 33-445(b), (c)(2): is a short connector between primary \
    streets that is over 50% heavy industrial a primary TOD street?"
  assumed := "Both modelled (`todPrimary`)."

def conservationAnchor : OpenQuestion where
  sections := [(.LG, "211.007")]
  question := "Houston Code § 33-605: from what day do the 211 and 241 calendar days run \
    for a conservation district, whose application no provision deems complete?"
  assumed := "The day the notice is placed in the permitting system (`pauseEnds`)."

def councilDeferralDays : OpenQuestion where
  sections := [(.LG, "211.007")]
  question := "Houston Code § 33-605: are 60 days added once, or for each council deferral \
    or remand?"
  assumed := "Once (`pauseEnds`)."

def ordinaryMaintenance : OpenQuestion where
  sections := [(.LG, "211.003")]
  question := "Houston Code § 33-606(b)(1): what does 'does not involve a structural change \
    or the outward appearance thereof' exclude?"
  assumed := "Any structural change and any change in outward appearance (`cdProtected`)."

theorem councilDeferralDays_settled : Settled councilDeferralDays := sorry
theorem ordinaryMaintenance_settled : Settled ordinaryMaintenance := sorry
theorem bicycleQuorum_settled : Settled bicycleQuorum := sorry
theorem shortConnector_settled : Settled shortConnector := sorry
theorem conservationAnchor_settled : Settled conservationAnchor := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch33PlansAndDistricts
