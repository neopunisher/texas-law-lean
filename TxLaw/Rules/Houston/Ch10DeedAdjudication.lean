import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 10, Articles XV–XX: deed restrictions, adopt-a-lot, off-premise signs, administrative adjudication, child-care homes, hoarding

Written from the printed code (Supplement No. 92), Chapter 10, Article XV (Deed
Restriction Compliance, §§ 10-551 to 10-556), XVI (Adopt-a-Lot, §§ 10-601 to
10-605), XVII (Off-Premise Signs, §§ 10-651 to 10-655), XVIII (Alternative
Administrative Adjudication, §§ 10-701 to 10-713), XIX (Child-Care Homes,
§§ 10-731 to 10-737) and XX (Hoarding, §§ 10-751 to 10-757).

What is written out: what a "restriction" is (§ 10-551); the $1,000-a-day civil
penalty and the false-affidavit offense (§ 10-552); the limits on the city
attorney and the building official (§§ 10-553, 10-554); the stop order on a void
permit (§ 10-555); the notice of deed restrictions at sale, its exceptions, and the
$500 fine per seller per sale (§ 10-556); the adopt-a-lot two-year commitment and
release (§§ 10-602 to 10-604); off-premise signs within 5,000 feet, 30 days to
abate, 10 days to ask for a hearing (§§ 10-652 to 10-655); the administrative
citation, its service, answer, hearing and appeal clocks, the double bond, the
financial-inability test at 50% of median income, and the penalty amounts
(§§ 10-701 to 10-713); child-care home inspections and their 30-day clocks and
$2,000 daily penalty (§§ 10-731 to 10-737); and the hoarding rule, its scope, the
warning before a citation and the $200–$500 fine (§§ 10-751 to 10-755).

Findings, each stated as a theorem:

* **A stale citation, and where it leads.** § 10-556(a)(1) defines "deed
  restrictions" by "Section 230.002 of the Local Government Code, as amended";
  there is no such section now (`section_230_002_missing`). The reference is
  stale rather than broken: § 212.152's own history records it was "Renumbered
  from Local Government Code, Sec. 230.002", and "as amended" carries the
  reference there. Followed, it gives § 10-556 a wider definition than § 10-551
  gives the rest of Article XV: § 212.152 reaches architecture, landscaping and
  maintenance (and, expressly, activities such as keeping animals, which
  § 10-551(1)'s "character of the use" may or may not reach), so the sale notice
  covers restrictions the city's own enforcement does not (`state_definition_wider`).
* **Administrative and criminal penalties part ways.** § 10-713(a): administrative
  penalties "will be the same as those provided for criminal penalties"; (b): where
  "no specific penalty is provided" and the violation "pertains to fire, safety, or
  public health and sanitation", up to $2,000. The criminal penalty for the same
  violation is § 1-6(a)'s $500, so the administrative ceiling is four times the
  criminal one (`admin_exceeds_criminal`). Read as a specific exception to (a),
  (b) governs; the two still do not say "the same". And "safety" reaches past Local
  Government Code § 54.001(b)(1), which lifts the $500 cap only for "fire safety,
  zoning, or public health and sanitation" (`general_safety_over_state_cap`).
* **The record can outlive its retention.** § 10-709(l) keeps a hearing record "not
  less than 45 days after the last day of the administrative hearing"; § 10-712(a)
  allows an appeal "within 30 days after the date the hearing officer's
  administrative order is filed", and nothing fixes when the order is filed. An
  order filed 20 days after the hearing can be timely appealed on day 50, after the
  record may be destroyed (`record_can_expire_before_appeal`); § 10-712(d)'s remand
  for an unavailable record helps only one who asked for a record.
* **The inspector request and the hearing date.** A hearing is "no sooner than 30
  days after" filing, and the request for the inspector is due "at least 15 days
  before"; the two always leave the person at least 15 days from filing to ask
  (`inspector_window`).
* **The deed-restriction limits are odd.** § 10-554(a)(3), (b)(3) bar the city from
  acting on the complaint of anyone who "has applied for a building permit for a
  commercial building" in a residential-only subdivision, whether or not the permit
  has anything to do with the complaint (`applicant_cannot_complain`).

Stale references, noted: § 10-732 defines child-care homes by "40 Tex. Admin. Code
§§ 747.109, 747.111", rules since moved to Title 26. Not modelled: the adopt-a-lot
services list (§ 10-602(d)) and contract (§ 10-605); the Sign Code's own tests
(§§ 4603, 4612 of the Sign Code), taken as inputs. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch10DeedAdjudication

open TxLaw TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections: Local Government Code § 54.001 (fine caps), § 54.017 (the
$1,000-a-day civil penalty), § 54.032 and § 214.001 (administrative adjudication),
§§ 212.152, 212.153, 212.155 (deed-restriction enforcement and notice). -/
def cites : List (Code × String) :=
  [(.LG, "54.001"), (.LG, "54.017"), (.LG, "54.032"), (.LG, "214.001"), (.LG, "212.152"),
   (.LG, "212.153"), (.LG, "212.155")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["10-551", "10-552", "10-553", "10-554", "10-555", "10-556",
   "10-602", "10-603", "10-604",
   "10-651", "10-652", "10-653", "10-654", "10-655",
   "10-701", "10-702", "10-703", "10-704", "10-705", "10-706", "10-707", "10-708", "10-709",
   "10-710", "10-711", "10-712", "10-713",
   "10-731", "10-733", "10-734", "10-735", "10-737",
   "10-751", "10-752", "10-753", "10-754", "10-755"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## Article XV: deed restrictions -/

/-- The kinds of limitation a recorded instrument may impose. -/
inductive Limitation where
  | use | setback | lotOrStructures | orientation | fence
  /-- activities (animals, parking, commercial activity) -/
  | activities
  /-- architectural features, landscaping, garbage, noise -/
  | architecture
  /-- maintenance of a lot or structure -/
  | maintenance
  deriving DecidableEq, Repr

/-- § 10-551 "Restriction" (1)–(5): use, setback, lot or structures, orientation,
fence construction; never one based on race, color, religion, sex or national
origin, nor one expired by its terms. -/
def isRestriction (l : Limitation) (discriminatory terminated : Bool) : Bool :=
  !discriminatory && !terminated &&
  match l with
  | .use | .setback | .lotOrStructures | .orientation | .fence => true
  | _ => false

/-- Local Government Code § 212.152(1)–(6). -/
def isStateRestriction (l : Limitation) : Bool :=
  match l with
  | .orientation => false
  | _ => true

/-- A recorded maintenance covenant (and, on the narrow reading of § 10-551(1),
a ban on keeping livestock) is a "restriction" under § 212.152 but not under
§ 10-551. -/
theorem state_definition_wider :
    isStateRestriction .activities = true ∧ isRestriction .activities false false = false ∧
    isStateRestriction .maintenance = true ∧ isRestriction .maintenance false false = false := by decide

/-- § 10-556(a)(1)'s source of "restriction": Local Government Code § 230.002. -/
def cited10_556 : List (Code × String) := [(.LG, "230.002")]

-- That section is not in the Local Government Code (checked against the corpus);
-- § 212.152's history says it was renumbered from § 230.002.
#guard citesExist cited10_556 == false
-- The section that now defines "restriction" is.
#guard citesExist [(.LG, "212.152")]

/-- Whether the section § 10-556(a)(1) names exists, as the `#guard` above found. -/
def lg230_002Exists : Bool := false

theorem section_230_002_missing : lg230_002Exists = false ∧ cited10_556 = [(.LG, "230.002")] :=
  ⟨rfl, rfl⟩

/-- § 10-552(a): after notice, an owner who "fails to comply with any recorded
restriction" is liable to "civil penalties of not more than $1,000.00 per day";
each day separate. Cents for `days` days. Local Government Code § 54.017(b):
"may not exceed $1,000 a day". -/
def civilPenaltyMax (noticed : Bool) (days : Nat) : Cents :=
  if noticed then perDay (dollars 1_000) days else 0

theorem civil_penalty_within_state (d : Nat) : civilPenaltyMax true d ≤ perDay (dollars 1_000) d := by
  simp [civilPenaltyMax]

/-- § 10-552(b): unlawful to build or use property under a permit affidavit when the
activity violates a recorded restriction and the signer swore it did not. -/
def falseAffidavitOffense (violatesRestriction sworeNoViolation : Bool) : Bool :=
  violatesRestriction && sworeNoViolation

/-- § 10-553(a): no suit if, "after a careful investigation", no cause of action
could be alleged and proved. -/
def maySue (causeOfAction : Bool) : Bool := causeOfAction

/-- § 10-554(a)(1)–(4), (b)(1)–(4): complainants on whose complaint the city attorney
may not sue and the building official may not refuse or revoke a permit. -/
structure Complainant where
  defendantInCitySuit : Bool
  defendantInIntervention : Bool
  appliedCommercialPermitInResidentialSubdivision : Bool
  suedToVoidResidentialRestriction : Bool
  deriving DecidableEq, Repr

def Complainant.barred (c : Complainant) : Bool :=
  c.defendantInCitySuit || c.defendantInIntervention ||
  c.appliedCommercialPermitInResidentialSubdivision || c.suedToVoidResidentialRestriction

/-- Having once applied for a commercial permit bars a complaint about anything. -/
theorem applicant_cannot_complain :
    Complainant.barred ⟨false, false, true, false⟩ = true := by decide

/-- § 10-555: on the city attorney's advice that work is under a void permit, the
building official "shall order the building work stopped". -/
def mustStopWork (attorneyAdvisesVoid : Bool) : Bool := attorneyAdvisesVoid

/-- § 10-556(a)(2): what is not a "sale or conveyance". -/
inductive Transfer where
  | ordinarySale
  | foreclosureDeed | deedInLieu | deedOfTrust | courtAuction | toGovernment
  /-- an executory contract, with its performance period in months -/
  | executory (months : Nat)
  deriving DecidableEq, Repr

def isSaleOrConveyance : Transfer → Bool
  | .ordinarySale => true
  | .executory m => decide (6 < m)
  | _ => false

/-- § 10-556(b), (c): each seller must give the notice, signed by all and recorded;
failing that, "a fine of not more than $500.00", each seller and each sale
separately. Cents, maximum. -/
def noticeFineMax (t : Transfer) (sellers : Nat) (noticeGivenSignedRecorded : Bool) : Cents :=
  if isSaleOrConveyance t && !noticeGivenSignedRecorded then dollars 500 * sellers else 0

example : noticeFineMax .ordinarySale 2 false = dollars 1_000 := by decide
example : noticeFineMax (.executory 6) 1 false = 0 ∧ noticeFineMax (.executory 7) 1 false = dollars 500 := by
  decide

/-! ## Article XVI: adopt-a-lot -/

/-- § 10-602(b), (c): an organization takes part only if it meets every criterion,
and works only on abandoned or vacant private lots after the owner is notified. -/
def mayAbateLot (meetsCriteria vacantOrAbandoned ownerNotified : Bool) : Bool :=
  meetsCriteria && vacantOrAbandoned && ownerNotified

/-- § 10-603(b): "a minimum of two years" of participation; (c) community support,
enough volunteers, technical ability. Months committed. -/
def organizationQualifies (monthsCommitted : Nat) (support volunteers ability : Bool) : Bool :=
  decide (24 ≤ monthsCommitted) && support && volunteers && ability

/-- § 10-604(a): members release the city for liability "in excess of the insurance
coverage". What the city bears for a loss, given the coverage. Cents. -/
def cityBears (loss coverage : Cents) : Cents := min loss coverage

/-! ## Article XVII: off-premise signs -/

/-- § 10-652: the sign administrator acts on an unauthorized sign "within the limits
of the city or within 5,000 feet outside the limits"; the notice allows "not less
than 30 days" to abate. Feet outside the city (0 inside). -/
def signInReach (feetOutside : Nat) : Bool := feetOutside ≤ 5_000

def signAbatementTimeOk (days : Nat) : Bool := 30 ≤ days

/-- § 10-653: a hearing request "within ten days following the date the city mails
the required notice". -/
def signHearingTimely (days : Nat) : Bool := days ≤ 10

/-- § 10-654: abatement requires "complete removal of the sign structure". -/
def signAbated (structureRemoved : Bool) : Bool := structureRemoved

/-- § 10-655: the remedy is "not ... a bar against, nor a prerequisite for" any other. -/
def signRemedyExclusive : Bool := false

/-! ## Article XVIII: administrative adjudication -/

/-- § 10-701, § 10-703(a): administrative prosecution is available for violations
described by Local Government Code § 54.032 or adopted under § 214.001(a)(1). -/
def adminAvailable (described54_032 adopted214 : Bool) : Bool := described54_032 || adopted214

/-- § 10-702: "Day means a calendar day". -/
def calendarDays : Bool := true

/-- § 10-703(a)(1)–(7): the citation's contents. -/
def citationItems : Nat := 7

/-- § 10-704, § 10-709(c): the citation "is rebuttable proof of the facts it states". -/
def citationProves (rebutted : Bool) : Bool := !rebutted

/-- § 10-705(a)(1): substitute service on "any person who is 16 years of age or
older" at the residence (or, an employee or agent, at the business); (3) posting,
with (b) a mailed copy and (c) a photograph forwarded. -/
inductive Service where
  | personal
  | residence (age : Nat)
  | business (age : Nat) (employeeOrAgent : Bool)
  | certifiedMail
  | posting (mailedCopy photographed : Bool)
  deriving DecidableEq, Repr

def serviceValid : Service → Bool
  | .personal | .certifiedMail => true
  | .residence a => decide (16 ≤ a)
  | .business a e => decide (16 ≤ a) && e
  | .posting m p => m && p

example : serviceValid (.residence 15) = false ∧ serviceValid (.residence 16) = true := by decide

/-- § 10-706, § 10-707(a): payment or failure to appear is an admission of liability. -/
inductive Answer where
  | paid | appeared | noShow
  deriving DecidableEq, Repr

def admitsLiability : Answer → Bool
  | .appeared => false
  | _ => true

/-- The clock of an administrative case, each in days. -/
structure Clock where
  /-- filing of the citation to the hearing: "no sooner than 30 days" (§ 10-709(a)) -/
  hearing : Nat
  /-- filing to the inspector request: "no later than 15 days before the hearing" -/
  inspectorRequest : Nat
  /-- filing to the record or translator request: "at least five days before" -/
  recordRequest : Nat
  deriving DecidableEq, Repr

def Clock.ok (c : Clock) : Bool :=
  decide (30 ≤ c.hearing) && decide (c.inspectorRequest + 15 ≤ c.hearing) &&
  decide (c.recordRequest + 5 ≤ c.hearing)

/-- The person always has at least 15 days from filing to ask for the inspector. -/
theorem inspector_window (h : Nat) (hh : 30 ≤ h) : (⟨h, 15, 25⟩ : Clock).ok = true := by
  simp [Clock.ok]; omega

/-- § 10-707(c)(2), (3), § 10-712(a): appeal and payment each "within 30 days" of
filing of the order; § 10-707(d): a copy mailed "Within seven days". -/
def appealTimely (daysAfterOrderFiled : Nat) : Bool := daysAfterOrderFiled ≤ 30

/-- § 10-709(l): the record is kept "for not less than 45 days after the last day of
the administrative hearing". Days after the hearing; may it be gone? -/
def recordMayBeGone (daysAfterHearing : Nat) : Bool := 45 < daysAfterHearing

/-- An order filed 20 days after the hearing may be appealed on day 50 after the
hearing (30 days after filing), when the record need no longer exist. -/
theorem record_can_expire_before_appeal :
    appealTimely (50 - 20) = true ∧ recordMayBeGone 50 = true := by decide

/-- If the order is filed within 15 days of the hearing, the record outlasts the
appeal period. -/
theorem record_survives_if_filed_promptly (filed a : Nat) (hf : filed ≤ 15) (ha : appealTimely a = true) :
    recordMayBeGone (filed + a) = false := by
  simp [appealTimely, recordMayBeGone] at *; omega

/-- § 10-712(a): the appeal bond is "twice the amount of the administrative
penalties, costs, and fees", unless waived for inability to pay. Cents. -/
def appealBond (assessed : Cents) (waived : Bool) : Cents := if waived then 0 else 2 * assessed

/-- § 10-712(d): an unavailable record means reversal and remand, but only if the
person "timely requested a record" and is not at fault. -/
def remandForMissingRecord (requested recordUnavailable personAtFault : Bool) : Bool :=
  requested && recordUnavailable && !personAtFault

/-- § 10-712(e): relief only if substantial rights were prejudiced by one of four
errors. -/
def appealRelief (prejudiced constitutional excessAuthority unlawfulProcedure otherError : Bool) : Bool :=
  prejudiced && (constitutional || excessAuthority || unlawfulProcedure || otherError)

/-- § 10-712(f): the judge rules "within 30 days after receiving the record". -/
def rulingTimely (daysAfterRecord : Nat) : Bool := daysAfterRecord ≤ 30

/-- § 10-708(a), (b): a hearing officer serves two years and must be a city
resident, a citizen, a licensed attorney in good standing, with "two or more years
of experience practicing law in the State of Texas". -/
def hearingOfficerQualified (resident citizen licensed : Bool) (yearsPractice : Nat) : Bool :=
  resident && citizen && licensed && decide (2 ≤ yearsPractice)

/-- § 10-708(c)(6): payment may be suspended "not to exceed one year". Days. -/
def suspensionOk (days : Nat) : Bool := days ≤ 365

/-- § 10-710(a)–(c): financial inability: a resident; the sole owner (or a co-owner
whose co-owners cannot be found or also cannot pay); income "not exceed 50 percent
of the Houston Area Median Family Income"; claimed before the hearing ends. Income
and median in dollars. -/
def financiallyUnable (resident soleOwner coOwnersUnavailableOrUnable : Bool)
    (income median : Nat) (claimedBeforeEnd : Bool) : Bool :=
  resident && (soleOwner || coOwnersUnavailableOrUnable) && decide (2 * income ≤ median) &&
  claimedBeforeEnd

example : financiallyUnable true true false 40_000 80_000 true = true := by decide
example : financiallyUnable true true false 40_001 80_000 true = false := by decide
/-- A non-resident landlord never qualifies. -/
example : financiallyUnable false true false 0 80_000 true = false := by decide

/-- § 10-711: an order is enforced by civil suit or injunction. -/
inductive Enforcement where
  | civilSuit | injunction
  deriving DecidableEq, Repr

/-- § 10-712(c): unpaid 30 days after the order is filed, the debt may go to a
collection agency, its cost added. Cents. -/
def amountOwed (assessed collectionCost : Cents) (daysAfterFiling : Nat) (referred : Bool) : Cents :=
  if referred && decide (30 < daysAfterFiling) then assessed + collectionCost else assessed

/-- What the violation pertains to, for § 10-713(b). -/
inductive Subject where
  | fireSafety | publicHealth | zoning
  /-- "safety" other than fire safety -/
  | otherSafety
  | other
  deriving DecidableEq, Repr

/-- § 1-6(a): the criminal ceiling where no specific penalty is provided. -/
def criminalDefaultMax (_s : Subject) : Cents := generalFineCap

/-- § 10-713(b): the administrative ceiling where no specific penalty is provided:
$2,000 for "fire, safety, or public health and sanitation". **A choice:** other
subjects take § 10-713(a)'s criminal figure. -/
def adminDefaultMax : Subject → Cents
  | .fireSafety | .publicHealth | .otherSafety => dollars 2_000
  | s => criminalDefaultMax s

/-- The Local Government Code § 54.001(b) class of each subject, for Common's
`stateCap` ($2,000 for "fire safety, zoning, or public health and sanitation";
$500 otherwise). Safety other than fire safety is ordinary. -/
def Subject.penaltySubject : Subject → PenaltySubject
  | .fireSafety => .fireSafety
  | .publicHealth => .publicHealthSanitation
  | .zoning => .zoning
  | .otherSafety | .other => .ordinary

/-- For a fire-safety violation with no specific penalty, the administrative
ceiling is four times the criminal one, though § 10-713(a) says they are the same. -/
theorem admin_exceeds_criminal :
    adminDefaultMax .fireSafety = 4 * criminalDefaultMax .fireSafety := by decide

/-- For a general safety violation, § 10-713(b)'s $2,000 is over the state cap. -/
theorem general_safety_over_state_cap :
    stateCap Subject.otherSafety.penaltySubject < adminDefaultMax .otherSafety := by decide

/-- Elsewhere the administrative ceiling is within the state cap. -/
theorem admin_within_cap_elsewhere (s : Subject) (h : s ≠ .otherSafety) :
    adminDefaultMax s ≤ stateCap s.penaltySubject := by
  cases s <;> first | (exact absurd rfl h) | decide

/-! ## Article XIX: child-care homes -/

/-- § 10-731: the fire department "may inspect each ... child-care home ... at least
once every 12 months". Months since the last inspection. -/
def inspectionDue (monthsSinceLast : Nat) : Bool := 12 ≤ monthsSinceLast

/-- § 10-733, § 10-734: after written notice, the care giver returns the form and fees
"within 30 days of the date of the notice". -/
def careGiverLate (daysSinceNotice : Nat) (returned : Bool) : Bool :=
  decide (30 < daysSinceNotice) && !returned

/-- § 10-735(a): problems remedied "within 30 days of the initial inspection"; the
follow-up "on the 30th day" or earlier on notice of a fix; the first follow-up
free; a third inspection charged. Inspections so far, and whether the next is
charged. -/
def reinspectionCharged (inspectionNumber : Nat) : Bool := 3 ≤ inspectionNumber

theorem follow_up_free : reinspectionCharged 2 = false ∧ reinspectionCharged 3 = true := by decide

/-- § 10-735: the follow-up day matches the remedy deadline: day 30 after the initial
inspection. -/
def followUpDay (fixReportedOn : Option Nat) : Nat := min 30 (fixReportedOn.getD 30)

example : followUpDay none = 30 ∧ followUpDay (some 12) = 12 := by decide

/-- § 10-735(a), (b): a home found a fire hazard goes to Article VIII instead of the
30-day remedy. -/
def thirtyDayRemedyApplies (fireHazard : Bool) : Bool := !fireHazard

/-- § 10-737: "not more than $2,000.00 for each day". Cents. -/
def childCareMax (days : Nat) : Cents := perDay (dollars 2_000) days

/-! ## Article XX: hoarding -/

/-- § 10-751: an "Occupant" is "an individual at least eighteen years old having
lawful possession". -/
def isOccupant (age : Nat) (lawfulPossession : Bool) : Bool := decide (18 ≤ age) && lawfulPossession

/-- § 10-752(a): the article applies to a property with two or more dwelling units,
a unit sharing an interior wall with another, or a condominium unit. -/
def inScope (unitsOnProperty : Nat) (sharesWall condo : Bool) : Bool :=
  decide (2 ≤ unitsOnProperty) || sharesWall || condo

/-- A detached single-family house is outside the article, however full. -/
example : inScope 1 false false = false := by decide

/-- § 10-753: an occupant's accumulation "reasonably likely to create a hazard to the
safety or health of an occupant of another dwelling unit" (a judgment, an input),
"even if ... not visible from a public place". -/
def hoardingOffense (age : Nat) (lawful : Bool) (units : Nat) (wall condo hazardToNeighbors : Bool) :
    Bool :=
  isOccupant age lawful && inScope units wall condo && hazardToNeighbors

/-- A 17-year-old in lawful possession commits no § 10-753 offense: not an
"occupant". -/
example : hoardingOffense 17 true 4 false false true = false := by decide

/-- § 10-754(a): "not less than $200.00 nor more than $500.00", each day separate;
(b) a citation only after a written warning and a reasonable chance to cure. -/
def hoardingFine (days : Nat) : Cents × Cents := (perDay (dollars 200) days, perDay (dollars 500) days)

def mayCiteHoarding (warned cureTimePassed stillViolating : Bool) : Bool :=
  warned && cureTimePassed && stillViolating

/-- § 10-755(b)–(d): entry with an occupant's permission; else a warrant; or a
reasonably believed "serious and immediate hazard". -/
def hoardingEntryLawful (permission warrant hazardBelief : Bool) : Bool :=
  permission || warrant || hazardBelief

/-- The hoarding fine stays within the $500 general cap of § 54.001(b). -/
theorem hoarding_within_general_cap : withinStateCap .ordinary (hoardingFine 1).2 = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def adminPenaltyCeiling : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 10-713: where no specific penalty is provided, is an \
    administrative penalty for a fire, safety or health violation limited to the $500 \
    criminal penalty of § 1-6(a) (subsection (a)) or to $2,000 (subsection (b))?"
  assumed := "Subsection (b) as written (`adminDefaultMax`), with the conflict stated \
    (`admin_exceeds_criminal`)."

def deedRestrictionDefinition : OpenQuestion where
  sections := [(.LG, "212.152")]
  question := "Houston Code § 10-556(a)(1): does the reference to Local Government Code \
    § 230.002 now mean § 212.152, with its wider definition of 'restriction'?"
  assumed := "Not assumed: both the § 10-551 and the § 212.152 definitions are modelled."

theorem adminPenaltyCeiling_settled : Settled adminPenaltyCeiling := sorry
theorem deedRestrictionDefinition_settled : Settled deedRestrictionDefinition := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch10DeedAdjudication
