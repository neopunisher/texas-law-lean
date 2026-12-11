import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 33, Article VII: historic preservation

Written from the printed code (Supplement No. 92; Article VII as amended by
Ord. Nos. 2010-814 and 2015-967). Written out:

* § 33-201: working days, places of worship; § 33-202: scope;
* § 33-203: the $50–$500 per-day fine and the two- and ten-year limits after
  an unlawful demolition;
* §§ 33-211, 33-212: the HAHC's thirteen positions, terms, absences, quorum;
* §§ 33-222 to 33-229: designation: who may apply, the 10% / 67% owner
  thresholds for districts, the protected status pending designation (181,
  211 or 241 days, plus 60), the 50-year rule, the deemed recommendation at
  60 days, notice periods, the certificate of non-designation (35 / 70 days,
  ten years), protected-landmark eligibility;
* §§ 33-236 to 33-256: what needs a certificate of appropriateness, the
  exemptions, signs, the three-meeting deemed approval, administrative
  approval of additions, new construction, relocation, demolition, the
  90-day waiver, mandatory repair, appeals (10 days, or 90 to 120 days for
  demolition; 45 days to decide), demolition by neglect, two-year validity;
* §§ 33-266 to 33-268, 33-275: design guidelines and the Old Sixth Ward.

Days are numbered, day `0` a Sunday; money in cents.

What the text leaves open, each stated as a theorem:

* **Two cross-references to a subsection that does not exist.** § 33-253(b)
  times a demolition appeal from the 90 days "provided for in section
  33-247(f)", and § 33-243(b) relies on alternatives identified "pursuant to
  section 33-247(f)"; § 33-247 ends at (e), which holds the 90-day period
  (`section_33_247_has_no_f`).
* **A quorum of six voters.** § 33-212(d) makes seven a quorum and counts the
  non-voting executive secretary toward it, so six of the thirteen voting
  members suffice (`hahc_quorum_six_voters`).
* **"Architectural site".** § 33-250(d) denies tax benefits to "any landmark
  or architectural site" granted a waiver; the article defines and uses
  "archaeological site" (`architectural_site_is_undefined`). Since (c) grants
  waivers only to landmarks, archaeological sites and places of worship, the
  word is almost surely a slip for "archaeological".
* **The additions rule removes itself.** § 33-241.1(g)'s second sentence, as
  printed, says design guidelines "remove the administrative approval of
  additions provided in subsection (a)"; read without "may", no district with
  guidelines keeps (a) (`guidelines_remove_additions_as_printed`).
* **60 days per council deferral, or once?** § 33-223(b)(3)c. adds "60 days"
  if the council "defers the application or remands" it; two deferrals give
  either 120 days or 60 (`council_deferrals_two_readings`).

Not a finding: § 33-250(c) runs the 90 days from "the scheduled submittal
deadline at which a complete application ... was received", and (e) says they
do "not begin until a completed application ... is filed". (e) is a floor, not
a start: the submittal deadline at which an application is received is never
before its filing, so (c) always meets (e) (`waiver_deadline_meets_filing_rule`).

Not modelled: the criteria that call for judgment (character, compatibility,
"unreasonable economic hardship", "unusual and compelling circumstance"),
each a Bool input; the HAHC's responsibilities (§ 33-214); the contents of
applications (§ 33-238); Appendices G and H (the Old Sixth Ward map). A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch33HistoricPreservation

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Local Government Code § 315.006 (recovery of damages and restoration,
cited by § 33-203(a)), § 211.003 (zoning regulations of historic places), and
§ 54.001 (enforcement). -/
def cites : List (Code × String) := [(.LG, "315.006"), (.LG, "211.003"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["33-201", "33-202", "33-203", "33-211", "33-212", "33-222", "33-222.1", "33-223", "33-224",
   "33-225", "33-226", "33-227", "33-228", "33-229", "33-236", "33-237", "33-238.1", "33-239",
   "33-240", "33-241", "33-241.1", "33-242", "33-243", "33-244", "33-245", "33-246", "33-247",
   "33-250", "33-251", "33-253", "33-254", "33-255", "33-266", "33-267", "33-268", "33-275"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## § 33-201: working days, places of worship -/

/-- § 33-201 "Working day means a day other than a Saturday, Sunday or official
city holiday." Day `0` is a Sunday. -/
-- unlike Common.isBusinessDay, on bare day numbers with day 0 a Sunday, not on `Day`.
def workingDay (holiday : Nat → Bool) (d : Nat) : Bool := d % 7 != 0 && d % 7 != 6 && !holiday d

/-- The day `n` working days after `d`. `fuel` bounds the search. -/
def addWorking (holiday : Nat → Bool) : Nat → Nat → Nat → Nat
  | d, 0, _ => d
  | d, _, 0 => d
  | d, n + 1, f + 1 =>
    if workingDay holiday (d + 1) then addWorking holiday (d + 1) n f
    else addWorking holiday (d + 1) (n + 1) f

/-- No city holidays, on this file's day numbers (Common's `noHolidays` is on `Day`). -/
def noCityHolidays : Nat → Bool := fun _ => false

/-- Three working days from a Friday (day 5) end on Wednesday (day 10);
§ 33-222(a)'s ten from that Friday end two Fridays later (day 19). -/
example : addWorking noCityHolidays 5 3 30 = 10 ∧ addWorking noCityHolidays 5 10 30 = 19 := by decide

/-- § 33-201 "Place of worship": owned "by a nonprofit religious organization
for a period of ten years prior to the later of October 13, 2010 or the date an
application for designation ... is filed", used primarily for worship. Years
of ownership before that date. -/
def placeOfWorship (nonprofitReligious primarilyWorship : Bool) (yearsOwned : Nat) : Bool :=
  nonprofitReligious && primarilyWorship && decide (10 ≤ yearsOwned)

/-! ## § 33-202: scope -/

/-- What a property is, for Article VII. -/
inductive Status where
  | landmark | protectedLandmark | archaeologicalSite
  | contributing | noncontributing
  | none_
  deriving DecidableEq, Repr

/-- § 33-202(a): the article reaches landmarks, protected landmarks, property
in a historic district or an archaeological site; (b), (c): not use, and not
interiors unless an interior change alters an exterior feature. -/
def inScope (s : Status) (interiorOnly changesExterior : Bool) : Bool :=
  s != .none_ && (!interiorOnly || changesExterior)

/-! ## § 33-203: penalties and the demolition bar -/

/-- § 33-203(c): "a fine of not less than $50.00 nor more than $500.00 for each
violation. Each day ... a separate offense." -/
def fineRange (days : Nat) : Cents × Cents := (perDay (dollars 50) days, perDay (dollars 500) days)

/-- What may be built after an unlawful demolition, § 33-203(d). -/
inductive AfterDemolition where
  /-- no permit at all -/
  | nothing
  /-- new construction "substantially similar, and not larger" -/
  | similarNotLarger
  /-- "without the limitation" -/
  | unrestricted
  deriving DecidableEq, Repr

/-- § 33-203(d): no permit "for a period of two years after the date of the
demolition"; then only similar and not larger; "After a period of ten years
... without the limitation". Months. -/
def afterDemolition (months : Nat) : AfterDemolition :=
  if months < 24 then .nothing else if months < 120 then .similarNotLarger else .unrestricted

theorem demolition_bar_steps :
    afterDemolition 23 = .nothing ∧ afterDemolition 24 = .similarNotLarger ∧
    afterDemolition 119 = .similarNotLarger ∧ afterDemolition 120 = .unrestricted := by decide

/-! ## §§ 33-211, 33-212: the HAHC -/

/-- § 33-211(a): "13 members"; the director "non-voting, ex officio member and
... executive secretary"; the library archivist ex officio, without a vote. -/
def hahcVoting : Nat := 13

/-- § 33-211(d): "The terms of each even-numbered position shall end on March 1
of even-numbered years, and ... odd-numbered ... odd-numbered years." -/
def termEndsIn (position year : Nat) : Bool := position % 2 == year % 2

/-- § 33-211(c): "At least four members ... shall own or reside in a historic
landmark or contributing structure". -/
def ownerResidentsOk (count : Nat) : Bool := decide (4 ≤ count)

/-- § 33-212(b): a position is vacant if the member "is absent ... three times
within the period of a year, unless those absences are judged to be excusable
by the director". -/
def hahcVacant (unexcusedAbsencesInYear : Nat) : Bool := decide (3 ≤ unexcusedAbsencesInYear)

/-- § 33-212(d): "Seven members ... shall constitute a quorum ... The executive
secretary shall be counted". -/
def hahcQuorum (votingPresent : Nat) (secretaryPresent : Bool) : Bool :=
  decide (7 ≤ votingPresent + if secretaryPresent then 1 else 0)

theorem hahc_quorum_six_voters :
    hahcQuorum 6 true = true ∧ 2 * 6 < hahcVoting := by decide

/-! ## §§ 33-222 to 33-229: designation -/

/-- § 33-222.1(a)(1): a district application by "Ten percent of the owners of
tracts in the proposed district". -/
def districtInitiated (initiatingOwners owners : Nat) : Bool := decide (owners ≤ 10 * initiatingOwners)

/-- § 33-222.1(f): "owners of 67 percent of all the tracts ... support",
public land, easements and streets not counted; a tract with several owners
needs one signature. -/
def districtSupported (supportingTracts countedTracts : Nat) : Bool :=
  decide (67 * countedTracts ≤ 100 * supportingTracts)

example : districtSupported 67 100 = true ∧ districtSupported 66 100 = false := by decide

/-- § 33-222.1(d)(1), (e): notice "Within 30 days after determining the
application is initially complete"; response forms "not later than the
thirtieth day after the date on the notice". -/
def within30 (start day : Nat) : Bool := withinDaysStrict ⟨start⟩ ⟨day⟩ 30

/-- § 33-222.1(g): property left out of a district "shall be ineligible for
inclusion ... for a period of one year". Months. -/
def eligibleAgain (monthsSinceExclusion : Nat) : Bool := decide (12 ≤ monthsSinceExclusion)

/-- A pending application, § 33-223. -/
structure Pending where
  isDistrict : Bool
  /-- day the director found a district application initially complete -/
  completeDay : Nat
  hahcDeferrals : Nat
  councilDeferrals : Nat
  rejectedDay : Option Nat
  withdrawnDay : Option Nat
  failedDay : Option Nat
  deriving DecidableEq, Repr

def optMin : Option Nat → Nat → Nat
  | some a, b => min a b
  | none, b => b

/-- § 33-223(b): protection "ends on the earliest of" the day after rejection,
withdrawal or failure, and for a district "the 181st day after the director
determines the application is initially complete", "211th" after one HAHC
deferral, "241st" after two or more, "60 days will be added" for a council
deferral or remand. `perDeferral`: 60 days for each council deferral, or 60
once. Days far off stand in for "no end". -/
def protectionEnds (perDeferral : Bool) (p : Pending) : Nat :=
  let base := if p.hahcDeferrals = 0 then 181 else if p.hahcDeferrals = 1 then 211 else 241
  let extra := if perDeferral then 60 * p.councilDeferrals else if p.councilDeferrals = 0 then 0 else 60
  let byCount := if p.isDistrict then p.completeDay + base + extra else 1000000
  -- (b)(2) withdrawal counts only for a landmark or archaeological site,
  -- (b)(4) failure only for a district
  let withdrawn := if p.isDistrict then none else p.withdrawnDay
  let failed := if p.isDistrict then p.failedDay else none
  optMin (p.rejectedDay.map (· + 1)) (optMin (withdrawn.map (· + 1))
    (optMin (failed.map (· + 1)) byCount))

theorem council_deferrals_two_readings :
    let p : Pending := ⟨true, 0, 1, 2, none, none, none⟩
    protectionEnds true p = 331 ∧ protectionEnds false p = 271 := by decide

/-- A rejection on day 100 ends the protection on day 101 under either reading. -/
example : protectionEnds true ⟨true, 0, 3, 5, some 100, none, none⟩ = 101 := by decide

/-- § 33-224(b): "no building ... less than 50 years old shall be designated as
a landmark ...; and no area in which the majority of buildings ... is less than
50 years old ... as an historic district, unless ... of extraordinary
importance". -/
def ageOkLandmark (years : Nat) (extraordinary : Bool) : Bool := decide (50 ≤ years) || extraordinary
def ageOkDistrict (young total : Nat) (extraordinary : Bool) : Bool :=
  decide (2 * young ≤ total) || extraordinary

/-- Exactly half under 50 is not "the majority". -/
example : ageOkDistrict 5 10 false = true ∧ ageOkDistrict 6 10 false = false := by decide

/-- § 33-225(a): "if the HAHC does not act ... within 60 days of the public
hearing ..., the HAHC shall be deemed to have recommended the designation". -/
def deemedRecommended (hearingDay today : Nat) (acted : Bool) : Bool :=
  !acted && !withinDaysStrict ⟨hearingDay⟩ ⟨today⟩ 60

/-- § 33-226(a), (c): notice "not less than 30 days before the date of the
public hearing"; (b): a letter "no later than the fifth day before"; (c)(3):
signs "in at least four locations". -/
def noticeOk (noticeDay hearingDay : Nat) : Bool := daysBefore 30 ⟨noticeDay⟩ ⟨hearingDay⟩
def letterOk (letterDay hearingDay : Nat) : Bool := daysBefore 5 ⟨letterDay⟩ ⟨hearingDay⟩
def districtSignsOk (signs : Nat) : Bool := decide (4 ≤ signs)

/-- § 33-227(c): the director notifies the owner of a reclassification "not
later than 15 days before the meeting". -/
def reclassNoticeOk (noticeDay meetingDay : Nat) : Bool := daysBefore 15 ⟨noticeDay⟩ ⟨meetingDay⟩

/-- § 33-228(b): HAHC considers a certificate of non-designation "within 35
days" of a complete application; if it "does not act ... within the later of
70 days from the date the application is filed ... or 35 days after the date
mutually agreed", the application "shall be deemed approved". -/
def ndDeemedApproved (filedDay : Nat) (agreedDay : Option Nat) (today : Nat) (acted : Bool) : Bool :=
  let limit := match agreedDay with
    | some a => max (filedDay + 70) (a + 35)
    | none => filedDay + 70
  !acted && limit < today

/-- § 33-228(d): "shall expire ten years after the date of its issuance";
(g): a designation of the property "shall not be effective until the
expiration". Months. -/
def ndInForce (monthsSinceIssue : Nat) : Bool := decide (monthsSinceIssue < 120)
def designationEffective (ndMonths : Option Nat) : Bool :=
  match ndMonths with
  | some m => !ndInForce m
  | none => true

/-- § 33-228(c): no certificate if a designation is pending or the property is
eligible. -/
def ndGranted (pending eligible : Bool) : Bool := !pending && !eligible

/-- § 33-229(a): recommend a protected landmark if the property "(1) Meets at
least three of the criteria ...; (2) Was constructed more than 100 years
before ...; (3) Is listed ... on the National Register ...; or (4) Is
recognized ... as a Recorded State Historical Landmark". -/
def protectedLandmarkEligible (criteriaMet age : Nat) (nationalRegister rthl ownerApplied : Bool) :
    Bool :=
  ownerApplied && (decide (3 ≤ criteriaMet) || decide (100 < age) || nationalRegister || rthl)

/-- By the "or", a 101-year-old building meeting no § 33-224 criterion qualifies. -/
example : protectedLandmarkEligible 0 101 false false true = true := by decide

/-! ## §§ 33-236, 33-237: what needs a certificate -/

/-- Activities, § 33-236. -/
inductive Activity where
  | alterExterior | relocateWithinOrInto | relocateOut | demolish | excavate | mandatoryRepair
  deriving DecidableEq, Repr

/-- § 33-236(a)–(h): when a certificate of appropriateness is needed. A
noncontributing structure may be moved out (f) and, by § 33-237(c), demolished. -/
def needsCOA (s : Status) (a : Activity) : Bool :=
  match s, a with
  | .none_, _ => false
  | .noncontributing, .relocateOut => false
  | .noncontributing, .demolish => false
  | _, .excavate => s == .archaeologicalSite
  | _, _ => true

/-- § 33-237(a): exemptions. -/
inductive Work where
  | ordinaryMaintenance | reroofInKind | hiddenByOriginal | gutterEtc | fence | removeEquipment
  | rearRoofEquipment | frontRoofEquipment | paintNonMasonry | paintUnpaintedMasonry | other
  deriving DecidableEq, Repr

/-- § 33-237(a): no certificate for ordinary maintenance, in-kind reroofing,
alterations hidden by the original structure, gutters and the like, fences,
removals, "roof equipment installed on the rear half of the roof", painting
non-masonry or repainting painted masonry. Unpainted masonry is an
"alteration" by § 33-201. (e): district guidelines may take an item back. -/
def exempt (w : Work) (guidelinesRequire : Bool) : Bool :=
  !guidelinesRequire &&
  match w with
  | .frontRoofEquipment | .paintUnpaintedMasonry | .other => false
  | _ => true

/-- Roof equipment: rear half exempt (§ 33-237(a)(6)); front half by the
director (§ 33-241.1(c)(4)c.). -/
example : exempt .rearRoofEquipment false = true ∧ exempt .frontRoofEquipment false = false := by decide

/-- § 33-237(b): reconstruction after unintended damage, "within the same
footprint and ... the same exterior features". -/
def reconstructionExempt (notIntentional sameFootprint sameFeatures : Bool) : Bool :=
  notIntentional && sameFootprint && sameFeatures

/-- § 33-236(j): defense where the building official found the work necessary
for life safety, the only means, and that the article should be waived. -/
def lifeSafetyDefense (necessary onlyMeans waive : Bool) : Bool := necessary && onlyMeans && waive

/-- An offense under § 33-236. -/
def offense236 (s : Status) (a : Activity) (hasCOA : Bool) (w : Work) (guidelinesRequire : Bool)
    (lifeSafety : Bool) : Bool :=
  needsCOA s a && !hasCOA && !(a == .alterExterior && exempt w guidelinesRequire) && !lifeSafety

/-! ## § 33-238.1: signs -/

/-- § 33-238.1(a)(1): for demolition, relocation or appeal, signs "a minimum of
four by eight feet", "no more than 15 feet from the street", "not less than ten
days before the date of the meeting"; (2): others "within three days of
submission". -/
def bigSignOk (wFt hFt fromStreet postedDay meetingDay : Nat) : Bool :=
  decide ((4 ≤ wFt ∧ 8 ≤ hFt) ∨ (8 ≤ wFt ∧ 4 ≤ hFt)) && decide (fromStreet ≤ 15) &&
  daysBefore 10 ⟨postedDay⟩ ⟨meetingDay⟩

def yardSignOk (fromStreet submittedDay postedDay : Nat) : Bool :=
  decide (fromStreet ≤ 15) && withinDaysStrict ⟨submittedDay⟩ ⟨postedDay⟩ 3

/-- § 33-238.1(a): one sign facing each bordering street; beyond four, the
director may approve an alternative. -/
def signsRequired (streets : Nat) : Nat := max 1 streets

/-! ## § 33-239: deemed approval -/

/-- § 33-239: "If the HAHC does not act ... within the next two meetings ...
after the first meeting ... for a total of three meetings ..., the application
shall be deemed approved, unless the applicant consents in writing". -/
def coaDeemedApproved (meetingsConsidered : Nat) (acted consented : Bool) : Bool :=
  !acted && !consented && decide (3 ≤ meetingsConsidered)

/-! ## §§ 33-240 to 33-242: criteria -/

/-- § 33-240(a)(3): "In the event of a conflict between the criteria in this
division and the design guidelines, more restrictive criteria shall control";
§ 33-267(b)(3): guidelines "may be stricter ... and shall not be more
lenient". For an upper limit, the lower controls: Common's `controllingCeiling`. -/
example : controllingCeiling 35 30 = 30 := rfl

/-- § 33-241: all eleven criteria, "as applicable", each a finding (a Bool). -/
def alterationCOA (criteria : List Bool) : Bool := criteria.all id

/-- § 33-241.1(a)(2): a side addition set back "at least 30 percent of the
distance between the front of the wall ... to the rear", "not wider than half
the distance that the addition is set back", not taller, one wall, not past the
rear. Feet. -/
def sideAdditionOk (wallLength setback width : Nat) (notTaller oneWall noPriorAddition : Bool) :
    Bool :=
  decide (3 * wallLength ≤ 10 * setback) && decide (2 * width ≤ setback) &&
  notTaller && oneWall && noPriorAddition

/-- The text's own example: "if the addition is set back 20 feet ..., the
addition may not be wider than ten feet". -/
theorem side_addition_example :
    sideAdditionOk 60 20 10 true true true = true ∧ sideAdditionOk 60 20 11 true true true = false := by
  decide

/-- § 33-241.1(a)(1): a rear addition no taller, set back as far as the walls,
no wider than the wall it joins, roof pitch no steeper, no prior addition. -/
def rearAdditionOk (height existingHeight width wallWidth pitch existingPitch : Nat)
    (setbackOk noPriorAddition : Bool) : Bool :=
  decide (height ≤ existingHeight) && decide (width ≤ wallWidth) && decide (pitch ≤ existingPitch) &&
  setbackOk && noPriorAddition

/-- § 33-241.1(a)(3): a partial second story set back "at least half the
distance between the front wall ... and the farthest point of the rear", plate
height no more than the story below. -/
def secondStoryOk (depth setback plate plateBelow : Nat) (oneStory inFootprint noPriorAddition : Bool) :
    Bool :=
  oneStory && inFootprint && decide (depth ≤ 2 * setback) && decide (plate ≤ plateBelow) &&
  noPriorAddition

/-- § 33-241.1(b): for a noncontributing structure, removal of structural
elements "within 67 percent or more of the structure" goes to the HAHC. -/
def ncToHAHC (pctStructural : Nat) : Bool := decide (67 ≤ pctStructural)

/-- § 33-241.1(c)(5), (7): a garage of "600 square feet or less" at the rear;
signs "25 square feet or less". -/
def garageAdmin (sqFt : Nat) (atRear : Bool) : Bool := decide (sqFt ≤ 600) && atRear
def signAdmin (sqFt : Nat) (noHarm : Bool) : Bool := decide (sqFt ≤ 25) && noHarm

/-- § 33-241.1(e): if the director does not approve "within 15 business days",
the application goes to the HAHC. -/
def referredToHAHC (receivedDay today : Nat) (approved : Bool) : Bool :=
  !approved && addWorking noCityHolidays receivedDay 15 60 < today

/-- § 33-241.1(g), second sentence as printed: "Design guidelines for an
individual historic district remove the administrative approval of additions
provided in subsection (a)". `may`: read with "may". -/
def additionsAdministrative (may hasGuidelines guidelinesRemove : Bool) : Bool :=
  !hasGuidelines || (may && !guidelinesRemove)

theorem guidelines_remove_additions_as_printed :
    additionsAdministrative false true false = false ∧ additionsAdministrative true true false = true := by
  decide

/-- § 33-242(a)(4)b.: "A new construction shall not be constructed with more
than one story in a historic district that is comprised entirely of one-story
contributing structures, except as provided for in design guidelines". -/
def storiesOk (stories : Nat) (allOneStory guidelinesAllow : Bool) : Bool :=
  !allOneStory || decide (stories ≤ 1) || guidelinesAllow

/-! ## §§ 33-243 to 33-247: relocation, excavation, demolition -/

/-- § 33-243(a)(2), (3): moving a contributing structure out of its district
needs the in-district criteria and "an unreasonable economic hardship". -/
def relocationOutOk (inDistrictCriteria hardship : Bool) : Bool := inDistrictCriteria && hardship

/-- § 33-244: a noncontributing structure moved within or into a district is
judged "as if it were new construction" under § 33-242. -/
def ncRelocationOk (newConstructionCriteria : Bool) : Bool := newConstructionCriteria

/-- §§ 33-245, 33-246: no destabilized resources; excavation monitored by a
professional archaeologist; a review of resources "within a one-mile radius".
Feet. -/
def excavationOk (monitored mitigate : Bool) (inventoryRadiusFt : Nat) : Bool :=
  monitored && mitigate && decide (5280 ≤ inventoryRadiusFt)

/-- § 33-247(a): demolition "only if (1) ... seriously deteriorated to an
unusable state and is beyond reasonable repair; and (2) ... an unreasonable
economic hardship ... or ... an unusual and compelling circumstance"; (c):
hardship needs all of (1)–(3), or for a nonprofit (4). -/
def demolitionOk (deteriorated noReturn noOtherUse triedToSell nonprofit missionPrevented compelling : Bool) :
    Bool :=
  deteriorated &&
  ((if nonprofit then missionPrevented else noReturn && noOtherUse && triedToSell) || compelling)

/-- A building that earns nothing but is sound cannot be demolished. -/
example : demolitionOk false true true true false false true = false := by decide

/-- The subsections of § 33-247 as printed. -/
def subsections247 : List Char := ['a', 'b', 'c', 'd', 'e']

/-- § 33-247(e): after a denied demolition, "90 days for which to explore
alternatives"; "The applicant may not appeal ... during this period". -/
def alternativesDays : Nat := 90

theorem section_33_247_has_no_f : 'f' ∉ subsections247 ∧ 'e' ∈ subsections247 := by decide

/-! ## § 33-250: the 90-day waiver -/

/-- § 33-250(a)–(c): never for a protected landmark or in the Old Sixth Ward
(also § 33-275); in a district only for a place of worship; otherwise for
landmarks and archaeological sites outside districts. -/
def waiverEligible (s : Status) (inDistrict inOSWPHD worship : Bool) : Bool :=
  !inOSWPHD && s != .protectedLandmark &&
  (if inDistrict then worship else (s == .landmark || s == .archaeologicalSite))

theorem waiver_never_protected (d w : Bool) : waiverEligible .protectedLandmark d false w = false := by
  cases d <;> cases w <;> decide

/-- § 33-250(c): the waiver is due "on or before the ninetieth day following
the scheduled submittal deadline at which a complete application ... was
received". -/
def waiverDayFromDeadline (deadlineDay : Nat) : Nat := deadlineDay + 90

/-- § 33-250(e): "the 90-day period ... shall not begin until a completed
application ... is filed": the earliest the waiver can fall due. -/
def waiverDayFromFiling (filedDay : Nat) : Nat := filedDay + 90

/-- The deadline at which an application is received is on or after its
filing, so the (c) day never comes before (e)'s floor. -/
theorem waiver_deadline_meets_filing_rule (filed deadline : Nat) (h : filed ≤ deadline) :
    waiverDayFromFiling filed ≤ waiverDayFromDeadline deadline := by
  simp only [waiverDayFromFiling, waiverDayFromDeadline]; omega

/-- Terms the article defines, for § 33-250(d). -/
inductive Defined where
  | landmark | archaeologicalSite | historicDistrict | protectedLandmark
  deriving DecidableEq, Repr

def defines (term : String) : Option Defined :=
  if term == "landmark" then some .landmark
  else if term == "archaeological site" then some .archaeologicalSite
  else if term == "historic district" then some .historicDistrict
  else if term == "protected landmark" then some .protectedLandmark
  else none

theorem architectural_site_is_undefined :
    defines "architectural site" = none ∧ defines "archaeological site" = some .archaeologicalSite := by
  decide

/-! ## § 33-251: mandatory repair -/

/-- § 33-251(d): if the director does not issue the certificate "within three
working days following receipt" (or an agreed later date), the HAHC takes it. -/
def repairToHAHC (holiday : Nat → Bool) (receivedDay today : Nat) (issued : Bool) : Bool :=
  !issued && addWorking holiday receivedDay 3 30 < today

/-- Received on a Friday: Wednesday is the last working day for the director. -/
example : repairToHAHC noCityHolidays 5 10 false = false ∧ repairToHAHC noCityHolidays 5 11 false = true := by
  decide

/-! ## § 33-253: appeals -/

/-- § 33-253(b): a notice of appeal "within ten days following the date the
HAHC renders its decision", or for demolition "not earlier than 90 days after
the denial ... and not later than 120 days". -/
def appealTimely (demolition : Bool) (decisionDay filedDay : Nat) : Bool :=
  if demolition then decisionDay + 90 ≤ filedDay && withinDaysStrict ⟨decisionDay⟩ ⟨filedDay⟩ 120
  else withinDaysStrict ⟨decisionDay⟩ ⟨filedDay⟩ 10

example : appealTimely true 0 89 = false ∧ appealTimely true 0 90 = true ∧ appealTimely true 0 121 = false := by
  decide

/-- § 33-253(c): "If the HPAB does not make a decision on the appeal within 45
days ..., the decision of the HAHC ... shall be deemed affirmed"; (d): notice
"no less than ten days before". -/
def hpabDeemedAffirmed (filedDay today : Nat) (decided : Bool) : Bool :=
  !decided && !withinDaysStrict ⟨filedDay⟩ ⟨today⟩ 45
def hpabNoticeOk (noticeDay meetingDay : Nat) : Bool := daysBefore 10 ⟨noticeDay⟩ ⟨meetingDay⟩

/-- § 33-253(a): the HPAB's five members; "Three members ... shall constitute a
quorum". -/
def hpabQuorum (present : Nat) : Bool := decide (3 ≤ present)

/-! ## §§ 33-254 to 33-256: neglect, validity -/

/-- § 33-254(b): "Failure to prepare a plan acceptable to the director or to
comply with ... an approved plan shall be a violation". -/
def neglectViolation (repairsRequired planAccepted complied : Bool) : Bool :=
  repairsRequired && (!planAccepted || !complied)

/-- § 33-255: "valid for two years from its effective date". Months. -/
def coaValid (monthsSinceEffective : Nat) : Bool := decide (monthsSinceEffective < 24)

/-! ## §§ 33-266 to 33-268, 33-275: design guidelines -/

/-- § 33-266(b)(2), § 33-268(a): notice to owners "not less than 15 days
before" each meeting or hearing; (a): guidelines prepared "within one year
after the creation of an historic district" if applicants submit none. -/
def guidelinesNoticeOk (noticeDay meetingDay : Nat) : Bool := daysBefore 15 ⟨noticeDay⟩ ⟨meetingDay⟩

/-- § 33-275: "The director shall not issue a 90-day waiver certificate for any
property located within the OSWPHD." -/
theorem oswphd_no_waiver (s : Status) (d w : Bool) : waiverEligible s d true w = false := by
  simp [waiverEligible]

/-! ### Questions for case law -/

namespace CaseLaw

def councilDeferral : OpenQuestion where
  sections := [(.LG, "211.003")]
  question := "Houston Code § 33-223(b)(3)c.: are 60 days added for each council \
    deferral or remand, or once?"
  assumed := "Both modelled (`protectionEnds true`, `protectionEnds false`)."

def guidelinesRemoveAdditions : OpenQuestion where
  sections := [(.LG, "211.003")]
  question := "Houston Code § 33-241.1(g): do design guidelines remove the administrative \
    approval of additions in every district, as printed, or only where they so provide?"
  assumed := "Both modelled (`additionsAdministrative`)."

theorem councilDeferral_settled : Settled councilDeferral := sorry
theorem guidelinesRemoveAdditions_settled : Settled guidelinesRemoveAdditions := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch33HistoricPreservation
