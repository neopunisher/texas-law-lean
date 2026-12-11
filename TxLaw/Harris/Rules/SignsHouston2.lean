import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 42, Subchapter 42D: Houston sign code §§ 4604–4606

The City of Houston sign code as it is reproduced in Subchapter 42D of the
county code: administration and enforcement (§ 4604), permits (§ 4605) and
licences (§ 4606). Written from the text in `data/derived/harris/text.jsonl`.

1. **Types** – weekdays, the permit exceptions of § 4605(b), the existing-sign
   classes of § 4605(c), the licensee's insurance and vehicle marking.
2. **The text, clause by clause** – the sign administrator's powers (entry,
   stop orders, revocation, warrants), penalties, appeals, the Sign Advisory
   Council (§ 4604); permits, exceptions, applications, operating and
   construction permit periods, existing signs, destroyed signs, fees and bonds
   (§ 4605); licences, insurance, bonds, vehicle marking (§ 4606).
3. **Statements and proofs**, and worked examples.

**Units.** Money in cents; areas in square feet; heights in inches; periods in
calendar days unless said otherwise; times of day in minutes after midnight;
small lengths (letter strokes) in eighths of an inch.

**Definitions.** § 4602 (definitions) is encoded by another block; the few
terms needed here (on-premise, spectacular, portable, effective date) are
taken as given facts about a sign (`Bool` fields), not re-derived.

Findings stated as theorems: the appeal period is 30 days but written notice
must reach the city secretary within 10, so 10 days is the real deadline
(`appeal_real_deadline_is_ten_days`); whether a city employee barred from
voting counts as "present" changes the outcome of a vote
(`council_vote_depends_on_counting_employee`); Position 10 has no term expiry
(`position10_no_expiry`); a 30 ft ground sign needs no engineer but a roof
sign 30 ft above the roof does (`engineer_threshold_asymmetry`); the
size-limited directional exception (6 sq ft) is swallowed by the unlimited one
(`directional_exception_swallows_small`); the § 4605(c) cross-reference
"Section 4608(a) through (1)" must mean "(l)" (`conform_reference_reads_l`).

Not modelled: the content of the Building Code, Chapter 59 fees, the Texas
Litter Abatement Act and the 1972 federal–state outdoor advertising agreement
(all outside this text; parameters or `Bool` facts). This is a reading aid,
not legal advice.
-/

namespace TxLaw.Harris.Rules.SignsHouston2

open TxLaw.Rules

/-! ## 1. Types -/

inductive Weekday where
  | mon | tue | wed | thu | fri | sat | sun
  deriving DecidableEq, Repr

/-- Values the text leaves to other documents. -/
structure Params where
  /-- § 4605(h) "Fees": permit, plan examination, reinspection and plan
  reexamination fees "as set forth in Chapter 59 of the Building Code" (cents). -/
  permitFee : Nat
  planExamFee : Nat
  reinspectionFee : Nat
  planReexamFee : Nat
  deriving Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 4604(a)–(b): sign administrator and enforcement duties -/

/-- § 4604(a): the director of public works appoints the sign administrator;
the administrator may delegate to persons serving under him, who together form
the Sign Administration Section. -/
structure Administration where
  appointedByDirectorOfPublicWorks : Bool
  delegatesServeUnderAdministrator : Bool
  deriving DecidableEq, Repr

def validAdministration (a : Administration) : Bool :=
  a.appointedByDirectorOfPublicWorks && a.delegatesServeUnderAdministrator

/-- § 4604(b): on an inspection disclosing noncompliance, the administrator
"shall ... initiate appropriate action"; every complaint must be investigated. -/
def mustInitiateAction (inspectionDisclosesNoncompliance : Bool) : Bool :=
  inspectionDisclosesNoncompliance

def mustInvestigate (complaintReceived : Bool) : Bool := complaintReceived

/-! ### § 4604(c)1: inspection, including at the point of manufacture -/

/-- § 4604(c)1: a sign needing a permit is subject to inspection and approval;
it may be inspected at the point of manufacture if that point is "within or
adjacent to the sign code application area". -/
def mayInspectAtManufacture (permitRequired advisable withinOrAdjacent : Bool) : Bool :=
  permitRequired && advisable && withinOrAdjacent

/-! ### § 4604(c)2: entry onto premises -/

/-- The facts of an entry. -/
structure Entry where
  day : Weekday
  /-- Minutes after midnight. -/
  minute : Nat
  idPresented : Bool
  /-- Extreme hazard known to exist, possibly imminent injury, death or severe
  property damage. -/
  emergency : Bool
  /-- Owner, agent or tenant unavailable after a good-faith effort to locate. -/
  ownerUnavailableAfterEffort : Bool
  /-- Admission was denied. -/
  denied : Bool
  /-- A magistrate's warrant authorises the inspection. -/
  warrant : Bool
  deriving DecidableEq, Repr

/-- "between the hours of 8:00 a.m. and 5:00 p.m. Mondays through Saturdays"
(both ends included: a choice). -/
def ordinaryHours (d : Weekday) (minute : Nat) : Bool :=
  d != .sun && 8 * 60 ≤ minute && minute ≤ 17 * 60

/-- § 4604(c)2: when the administrator may enter. Once admission is denied,
"inspection shall be made only under authority of a warrant". -/
def mayEnter (e : Entry) : Bool :=
  if e.denied then e.warrant
  else e.idPresented &&
    (ordinaryHours e.day e.minute || (e.emergency && e.ownerUnavailableAfterEffort))

/-- § 4604(c)2: the affidavit for a warrant states the belief and reasons, the
location, and the name of the person believed to be owner/operator/occupant;
the magistrate issues only on probable cause. -/
structure WarrantApplication where
  statesBeliefOfViolation : Bool
  statesReasons : Bool
  designatesLocation : Bool
  namesOwnerOrOccupant : Bool
  deriving DecidableEq, Repr

def warrantIssues (w : WarrantApplication) (probableCause : Bool) : Bool :=
  w.statesBeliefOfViolation && w.statesReasons && w.designatesLocation &&
    w.namesOwnerOrOccupant && probableCause

/-! ### § 4604(c)3: stop orders -/

/-- § 4604(c)3: the stop order must be in writing unless an emergency exists,
and given to the property owner, his agent, or the person doing the work. -/
def stopOrderValid (written emergency toOwnerAgentOrWorker : Bool) : Bool :=
  (written || emergency) && toOwnerAgentOrWorker

/-- § 4604(c)3: after a stop order the administrator "shall initiate proceedings
to revoke" the permit unless the cause is resolved. -/
def mustStartRevocationAfterStop (causeResolved : Bool) : Bool := !causeResolved

/-! ### § 4604(c)4: revocation of licences and permits -/

/-- § 4604(c)4, ordinary revocation: a hearing before revocation, at least ten
calendar days' written notice, a chance to present facts and argument, and a
written opinion before any action. -/
def ordinaryRevocationProper (noticeDays : Nat) (writtenNotice heardFirst mayPresent
    writtenOpinion : Bool) : Bool :=
  10 ≤ noticeDays && writtenNotice && heardFirst && mayPresent && writtenOpinion

/-- § 4604(c)4, immediate revocation when health, safety or welfare is
endangered: the hearing follows "as soon as possible ... but in no case later
than three business days" after the revocation, unless the licensee asks in
writing for a later date. -/
def emergencyHearingTimely (businessDaysAfter : Nat) (requestedLaterInWriting : Bool) : Bool :=
  businessDaysAfter ≤ 3 || requestedLaterInWriting

/-! ### § 4604(c)5–6: regulations and state/federal agreements -/

/-- § 4604(c)5: the administrator may adopt regulations "required to implement"
the chapter. -/
def mayAdoptRegulation (requiredToImplement : Bool) : Bool := requiredToImplement

/-- § 4604(c)6: the administrator may enforce Art. IV of the Texas Litter
Abatement Act "pursuant to and in accordance with any agreement" between the
city and the state or United States. (The sentence naming the 1972
federal–state agreement that follows has no verb; it is read as a list of
further instruments under which the same authority runs.) -/
def mayEnforceStateSignLaw (agreementInForce : Bool) : Bool := agreementInForce

/-! ### § 4604(d): violations and penalties -/

/-- § 4604(d): fine per violation, in cents. -/
def fineMin : Nat := 150_00
def fineMax : Nat := 200_00

/-- A fine is within the permitted range for one offense. -/
def fineInRange (f : Nat) : Bool := fineMin ≤ f && f ≤ fineMax

/-- § 4604(d): "Each day in which any violation shall occur shall constitute a
separate offense": offenses = violations × days. -/
def offenses (violations days : Nat) : Nat := violations * days

def maxTotalFine (violations days : Nat) : Nat := offenses violations days * fineMax
def minTotalFine (violations days : Nat) : Nat := offenses violations days * fineMin

/-! ### § 4604(e): appeals -/

/-- § 4604(e): the appeal goes to the General Appeals Board "within 30 days
after the decision", but written notice of appeal must reach the city
secretary "within ten days following the decision". Days counted from the
decision. -/
def appealTimely (daysToAppeal daysToNotice : Nat) (noticeInWriting : Bool) : Bool :=
  daysToAppeal ≤ 30 && daysToNotice ≤ 10 && noticeInWriting

/-- § 4604(e): the appellant must comply with the decision pending appeal,
unless the administrator directs otherwise. -/
def mustComplyPendingAppeal (administratorDirectsOtherwise : Bool) : Bool :=
  !administratorDirectsOtherwise

/-! ### § 4604(f): Sign Advisory Council -/

/-- Ten positions. -/
def councilSize : Nat := 10
/-- "Six members at a meeting shall constitute a quorum." -/
def councilQuorum : Nat := 6
/-- Term of an appointed member, in years. -/
def councilTermYears : Nat := 2

/-- Who fills each position (§ 4604(f)1). -/
inductive Seat where
  | onPremiseIndustry | offPremiseIndustry | civic | atLargeChair | businessUser
  | landDeveloper | signAdministrator
  deriving DecidableEq, Repr

def seatOf : Nat → Option Seat
  | 1 => some .onPremiseIndustry
  | 2 => some .offPremiseIndustry
  | 3 | 4 => some .civic
  | 5 => some .atLargeChair
  | 6 | 7 => some .businessUser
  | 8 | 9 => some .landDeveloper
  | 10 => some .signAdministrator
  | _ => none

/-- § 4604(f)3: terms of Positions 1, 3, 5, 7, 9 expire on 2 January of odd
years; Positions 2, 4, 6, 8 on 2 January of even years. Position 10 is not
listed. `some true` = odd years. -/
def expiresOddYears : Nat → Option Bool
  | 1 | 3 | 5 | 7 | 9 => some true
  | 2 | 4 | 6 | 8 => some false
  | _ => none

/-- Does the term of position `p` expire on 2 January of year `y`? -/
def termExpiresIn (p y : Nat) : Bool :=
  match expiresOddYears p with
  | some odd => (y % 2 == 1) == odd
  | none => false

/-- § 4604(f)3: members hold over until a successor is appointed. -/
def inOffice (termExpired successorAppointed : Bool) : Bool :=
  !termExpired || !successorAppointed

/-- § 4604(f)4: a vacancy is filled by the mayor with City Council consent, for
the unexpired term; removal by the mayor needs no consent. Members are unpaid. -/
def vacancyFillValid (byMayor councilConsent forUnexpiredTerm : Bool) : Bool :=
  byMayor && councilConsent && forUnexpiredTerm

def removalValid (byMayor : Bool) : Bool := byMayor

def compensation : Nat := 0

/-- § 4604(f)5: a city employee member may not vote on proposed Sign Code
amendments (but may give a written opinion). -/
def mayVote (cityEmployee onSignCodeAmendment : Bool) : Bool :=
  !(cityEmployee && onSignCodeAmendment)

/-- § 4604(f)7: "A majority of the members ... present shall determine the
wishes of the Council", with a quorum of six. `present` is the head count the
reader chooses to use. -/
def carries (present yes : Nat) : Bool :=
  councilQuorum ≤ present && present < 2 * yes

/-- § 4604(f)6: recommendations on scenic or historic districts may be
submitted "at any time prior to final City Council action"; all reports are
advisory only. -/
def recommendationTimely (beforeFinalAction : Bool) : Bool := beforeFinalAction
def recommendationBinding : Bool := false

/-- § 4604(f)8: the agenda is prepared one week (7 days) before a regular
meeting and posted at City Hall and the Sign Administration Office. -/
def agendaTimely (daysBeforeMeeting : Nat) (postedCityHall postedSignOffice : Bool) : Bool :=
  7 ≤ daysBeforeMeeting && postedCityHall && postedSignOffice

/-! ### § 4605(a)–(b): permits and the exceptions -/

/-- The descriptions in § 4605(b), with the facts each one tests. -/
inductive Exception where
  /-- 1. painted on glass surfaces, windows or doors. -/
  | paintedOnGlass
  /-- 2. painted on a building wall, not over 200 sq ft. -/
  | paintedWall (area : Nat)
  /-- 3. wall sign not over 100 sq ft. -/
  | wallSign (area : Nat)
  /-- 4. erected by city, state (incl. counties, school districts), federal
  government, or their lessees. -/
  | governmental
  /-- 5. railroad signs. -/
  | railroad
  /-- 6. legal notices and house numbers. -/
  | legalNoticeOrHouseNumber
  /-- 7. building under construction/repair, or sale/rental, not over 40 sq ft. -/
  | constructionOrSale (area : Nat)
  /-- 8. authorised by the Houston Code of Ordinances. -/
  | cityCodeAuthorized
  /-- 9. banner: at most one per premises, flush and secure on an exterior
  wall, displayed on consecutive days. -/
  | banner (count : Nat) (flushSecure consecutive : Bool)
  /-- 10. temporary: at most two per premises, consecutive days, at most seven
  days in any 30-day period. -/
  | temporary (count : Nat) (consecutive : Bool) (maxDaysIn30 : Nat)
  /-- 11. required by federal, state or local law. -/
  | requiredByLaw
  /-- 12. on-premise, ≤ 6 sq ft and ≤ 5 ft (60 in) high, names/logos, parking
  or building directions, or traffic flow only. -/
  | smallOnPremise (area heightIn : Nat) (contentOk : Bool)
  /-- 13. on-premise directional/traffic signs, at most two per vehicular entrance. -/
  | directional (perEntrance : Nat)
  /-- 14. on motor vehicles, unless the vehicle is primarily for advertising. -/
  | vehicle (primarilyAdvertising : Bool)
  /-- 15. on aircraft. -/
  | aircraft
  /-- 16. on a building face (not above roof line) or integral to a canopy or
  marquee entrance, ≤ 200 sq ft, street number/proprietor/premises name only,
  no more than the number of entrances. -/
  | buildingFace (area : Nat) (belowRoofLine contentOk : Bool) (count entrances : Nat)
  /-- 17. provisional signs by a licensed contractor holding permits for the
  permanent signs, no more than those permits, until the permanent sign is up. -/
  | provisional (count permanentPermits : Nat) (licensedContractor permanentInstalled : Bool)
  /-- 18. light standard decorations (§ 4602). -/
  | lightStandardDecoration
  deriving DecidableEq, Repr

/-- Whether the facts meet the description. -/
def Exception.meets : Exception → Bool
  | .paintedOnGlass => true
  | .paintedWall a => a ≤ 200
  | .wallSign a => a ≤ 100
  | .governmental => true
  | .railroad => true
  | .legalNoticeOrHouseNumber => true
  | .constructionOrSale a => a ≤ 40
  | .cityCodeAuthorized => true
  | .banner n flush consec => n ≤ 1 && flush && consec
  | .temporary n consec d => n ≤ 2 && consec && d ≤ 7
  | .requiredByLaw => true
  | .smallOnPremise a h ok => a ≤ 6 && h ≤ 60 && ok
  | .directional n => n ≤ 2
  | .vehicle adv => !adv
  | .aircraft => true
  | .buildingFace a below ok n ents => a ≤ 200 && below && ok && n ≤ ents
  | .provisional n perms lic installed => lic && n ≤ perms && !installed
  | .lightStandardDecoration => true

/-- § 4605(a)–(b): a permit is needed to erect, reconstruct, alter or use a
sign, unless it is an on-premise sign meeting some exception and is neither
spectacular nor portable. -/
def permitRequired (onPremise spectacular portable : Bool) (excs : List Exception) : Bool :=
  !(onPremise && !spectacular && !portable && excs.any Exception.meets)

/-- § 4605(c)1: a professional engineer's certified drawing is required for a
new ground sign "exceeding 30 feet above ground level" or a new roof sign
"erected 30 feet above roof level" (read as: at least 30 ft). Inches. -/
inductive NewSign where
  | ground (heightIn : Nat)
  | roof (aboveRoofIn : Nat)
  | other
  deriving DecidableEq, Repr

def engineerRequired : NewSign → Bool
  | .ground h => 30 * 12 < h
  | .roof h => 30 * 12 ≤ h
  | .other => false

/-- § 4605(c)2: the application is verified under oath by the owner or
authorised lessee and, for an off-premise sign, also the sign company, with an
affidavit that no deed restriction is violated. -/
def applicationExecuted (ownerOrLessee signCompany offPremise affidavit : Bool) : Bool :=
  ownerOrLessee && (!offPremise || signCompany) && affidavit

/-- § 4605(c)3: operating permits run three years. -/
def operatingPermitYears : Nat := 3

/-- § 4605(c)3: renewal may be applied for "not less than 30 days nor more than
60 days prior to the conclusion" of the period. -/
def renewalWindowOpen (daysBeforeEnd : Nat) : Bool := 30 ≤ daysBeforeEnd && daysBeforeEnd ≤ 60

/-- § 4605(c)3: renewal issues when the application meets the law then in force. -/
def renewalIssues (inWindow meetsLaw executed feesPaid : Bool) : Bool :=
  inWindow && meetsLaw && executed && feesPaid

/-! ### § 4605(c) (existing signs) -/

/-- Where an existing sign stands, for the operating-permit schedule. -/
inductive Zone where
  | portable | southWestOfMain | southEastOfMain | northOfBayou
  deriving DecidableEq, Repr

/-- Days after the effective date by which an existing sign needs an
operating permit. -/
def operatingPermitDeadline : Zone → Nat
  | .portable => 180
  | .southWestOfMain => 180
  | .southEastOfMain => 270
  | .northOfBayou => 360

/-- Classes of existing sign for the conformity rules. -/
inductive Existing where
  | portable | spectacular | onPremise | other
  deriving DecidableEq, Repr

/-- § 4605(c): a sign in an area brought into the sign code area by annexation
or ETJ extension, which needed but lacked a county licence/permit, is not
"legally permitted". -/
def legallyPermitted (permittedOrExempt annexedLackingRequiredPermit : Bool) : Bool :=
  permittedOrExempt && !annexedLackingRequiredPermit

/-- § 4605(c): must an existing sign conform to the rest of the chapter (for
on-premise signs, § 4611; for other signs, height, location and size) when an
operating permit issues `years` after the effective date? Every existing sign
must conform to § 4607 and § 4608(a)–(l) in any case (`baseConformity`).
"Following six years after the effective date" is read as `6 ≤ years`. -/
def mustConformAtPermit (c : Existing) (legal : Bool) (years : Nat) : Bool :=
  match c with
  | .portable => true
  | .spectacular => 6 ≤ years
  | .onPremise | .other => !legal || 6 ≤ years

/-- Spectacular signs: § 4608(m)1 at the operating permit, everything else at
six years (whether or not a permit issues then). -/
def spectacularMustMeetM1AtPermit : Bool := true

/-- The subsections of § 4608, (a) Christmas displays to (o) flag signs. -/
def sec4608Subsections : List Char :=
  ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o']

/-- § 4605(c) requires conformity with "Section 4608(a) through (1)"; there is
no subsection (1) of § 4608, and since (m) is dealt with separately, "(1)" is
read as the letter "(l)": (a) through (l). -/
def baseConformity : List Char := sec4608Subsections.takeWhile (· != 'm')

/-- § 4605(c): this subsection does not apply to signs governed by § 4613. -/
def existingRulesApply (governedBy4613 : Bool) : Bool := !governedBy4613

/-! ### § 4605(c)–(d): destroyed signs and cabinets -/

/-- § 4605: a sign is destroyed if rebuilding costs "more than 60 percent" of a
new sign of the same size, type and construction at the same place (cents). -/
def destroyed (rebuildCost newCost : Nat) : Bool := newCost * 60 < rebuildCost * 100

/-- A destroyed, blown-down or removed sign (other than for maintenance or a
change of copy) may be rebuilt only in full conformance. -/
def mayRebuild (destroyedOrRemoved fullConformance : Bool) : Bool :=
  !destroyedOrRemoved || fullConformance

/-- § 4605: for on-premise signs a cabinet replacement is not a "change of
copy". A replacement must keep the permitted size and meet the structural
rules; a voluntary one (not incident to destruction) also needs the structure
rebuilt in full conformance. -/
def cabinetReplacementAllowed (sameSize structural incidentToDestruction
    structureConforming : Bool) : Bool :=
  sameSize && structural && (incidentToDestruction || structureConforming)

/-! ### § 4605(d)–(l): subterfuge, identification, construction permits, fees, bonds -/

/-- § 4605 Subterfuge: a permit secured through subterfuge "shall be revoked",
with § 4604(c)4 notice and hearing. -/
def mustRevokeForSubterfuge (subterfuge : Bool) : Bool := subterfuge

/-- § 4605 Identification: marked with owner/lessee/company name and a
city-issued numbered sticker visible from the adjacent street. -/
def identified (named sticker visibleFromStreet : Bool) : Bool :=
  named && sticker && visibleFromStreet

/-- § 4605 Construction permits: null and void unless the sign is completed
within 180 days, or within a further 180 after renewal. -/
def constructionPermitVoid (completionDay : Option Nat) (renewed : Bool) (today : Nat) : Bool :=
  let limit := if renewed then 360 else 180
  match completionDay with
  | some d => limit < d && limit < today
  | none => limit < today

/-- Renewal fee: "one half the original fee paid" (cents, rounded down). -/
def renewalFee (originalFee : Nat) : Nat := originalFee / 2

/-- § 4605 Fees: an operating permit fee not paid within thirty days of the bill
bears a 15 percent surcharge (cents, rounded down). -/
def operatingFeeDue (fee daysAfterBill : Nat) : Nat :=
  if 30 < daysAfterBill then fee + fee * 15 / 100 else fee

/-- The permit fee due under Chapter 59, a parameter. -/
def permitFeeDue (p : Params) : Nat := p.permitFee

/-- § 4605 Fees: all fees go to the Sign Permitting Fund, usable only for the
costs of enforcing the chapter (the mayor judges disputed costs). -/
def fundUseAllowed (enforcementCost mayorApproves disputed : Bool) : Bool :=
  enforcementCost && (!disputed || mayorApproves)

/-- § 4605 No Refund of Fees: nothing is refunded on revocation. -/
def refundOnRevocation (_paid : Nat) : Nat := 0

/-- § 4605 Deposit or Bond: $25,000.00 for work beyond the curbline or on or
above public property, posted before the permit issues. -/
def workBond : Nat := 25_000_00

def mayIssueWorkPermit (beyondCurbOrPublic : Bool) (bondOrDeposit : Nat) : Bool :=
  !beyondCurbOrPublic || workBond ≤ bondOrDeposit

/-- § 4605 Electrical Signs: conform to the Building Code and get a permit there. -/
def electricalSignOk (electrical buildingCodeOk buildingCodePermit : Bool) : Bool :=
  !electrical || (buildingCodeOk && buildingCodePermit)

/-! ### § 4606: licences -/

/-- § 4606(a): a licence is needed to engage in the business of leasing or
erecting signs. -/
def licenceRequired (leasingOrErectingBusiness : Bool) : Bool := leasingOrErectingBusiness

/-- § 4606(b): annual licence fee $400.00. -/
def annualLicenceFee : Nat := 400_00

/-- § 4606(c): an office in the sign code area on record, or an agent for
service there. -/
def serviceOk (localOfficeRecorded localAgentFiled : Bool) : Bool :=
  localOfficeRecorded || localAgentFiled

/-- § 4606(d): the insurance a licensee carries (cents). -/
structure Insurance where
  perPerson : Nat
  perOccurrence : Nat
  propertyDamage : Nat
  /-- Days of written notice to the administrator before cancellation. -/
  cancellationNoticeDays : Nat
  texasAuthorizedInsurer : Bool
  indemnifiesCity : Bool
  deriving DecidableEq, Repr

def insuranceOk (i : Insurance) : Bool :=
  100_000_00 ≤ i.perPerson && 300_000_00 ≤ i.perOccurrence &&
    100_000_00 ≤ i.propertyDamage && 10 ≤ i.cancellationNoticeDays &&
    i.texasAuthorizedInsurer && i.indemnifiesCity

/-- § 4606(d): on cancellation, all work under the policy stops immediately. -/
def mustStopWork (policyCancelled : Bool) : Bool := policyCancelled

/-- § 4606(e): removal bond or deposit of $25,000.00. -/
def removalBond : Nat := 25_000_00

def removalBondOk (amount : Nat) : Bool := removalBond ≤ amount

/-- § 4606(f): electrical sign work requires the electrical sign contractor
licence. -/
def electricalLicenceOk (usesElectricity passedExams : Bool) : Bool :=
  !usesElectricity || passedExams

/-- § 4606(g): how vehicle lettering is applied. -/
inductive Attachment where
  | painted | decal | permanentSign | nutsAndBolts | magnets
  deriving DecidableEq, Repr

def Attachment.permanent : Attachment → Bool
  | .painted | .decal | .permanentSign => true
  | .nutsAndBolts | .magnets => false

/-- § 4606(g): vehicle marking. Letter height and stroke in eighths of an inch:
at least 2 in (16) high and 3/8 in (3) stroke, on each side, contrasting. -/
structure Marking where
  companyAndLicence : Bool
  bothSides : Bool
  letterHeight : Nat
  stroke : Nat
  contrasting : Bool
  how : Attachment
  deriving DecidableEq, Repr

def markingOk (m : Marking) : Bool :=
  m.companyAndLicence && m.bothSides && 16 ≤ m.letterHeight && 3 ≤ m.stroke &&
    m.contrasting && m.how.permanent

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(42, "Sec_4604"), (42, "Sec_4605"), (42, "Sec_4606")]

#guard countyCitesExist countyCites

/-! ## 3. Statements and proofs -/

/-- Entry on a Sunday needs an emergency with the owner unavailable. -/
theorem sunday_entry_needs_emergency (e : Entry) (h : e.day = .sun) (hd : e.denied = false)
    (he : mayEnter e = true) : e.emergency = true ∧ e.ownerUnavailableAfterEffort = true := by
  simp [mayEnter, ordinaryHours, h, hd] at he
  exact ⟨he.2.1, he.2.2⟩

/-- Once admission is denied, nothing but a warrant permits entry, emergency or not. -/
theorem denied_needs_warrant (e : Entry) (hd : e.denied = true) :
    mayEnter e = e.warrant := by simp [mayEnter, hd]

/-- Nine days' notice is never enough for an ordinary revocation. -/
theorem nine_days_notice_short (a b c d : Bool) :
    ordinaryRevocationProper 9 a b c d = false := by simp [ordinaryRevocationProper]

/-- **The appeal deadline is really ten days.** § 4604(e) allows 30 days to
appeal, but no appeal is timely unless written notice reaches the city
secretary within ten days. -/
theorem appeal_real_deadline_is_ten_days (a n : Nat) (w : Bool) (h : appealTimely a n w = true) :
    n ≤ 10 := by
  simp [appealTimely] at h; omega

example : appealTimely 25 11 true = false ∧ appealTimely 25 9 true = true := by decide

/-- The fine for one violation lasting `d` days is at most `d × $200`. -/
theorem fine_scales_by_day (d : Nat) : maxTotalFine 1 d = d * 200_00 := by
  simp [maxTotalFine, offenses, fineMax]

/-- The quorum of six is a majority of the ten seats. -/
theorem quorum_is_majority : councilSize < 2 * councilQuorum := by decide

/-- Every position 1–10 has a seat and no other number does. -/
theorem seats_exactly_ten (p : Nat) : (seatOf p).isSome = (1 ≤ p && p ≤ 10) := by
  match p with
  | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 => rfl
  | n + 11 => simp [seatOf]

/-- **Position 10 never expires.** The staggering in § 4604(f)3 lists
Positions 1–9 only; the Sign Administrator sits ex officio, although the same
paragraph says "Members ... shall serve for a term of two years". -/
theorem position10_no_expiry (y : Nat) : termExpiresIn 10 y = false := rfl

/-- Five seats (1, 3, 5, 7, 9) turn over in odd years and four (2, 4, 6, 8) in
even years. -/
theorem stagger_counts :
    ((List.range 11).filter (fun p => termExpiresIn p 2027)).length = 5 ∧
      ((List.range 11).filter (fun p => termExpiresIn p 2028)).length = 4 := by decide

/-- **Counting the non-voting employee changes the result.** Six members
attend, including Position 10 (a city employee, barred from voting on a Sign
Code amendment); three vote yes. Counted as present, the motion fails;
counted out, it carries. § 4604(f)7 does not say which. -/
theorem council_vote_depends_on_counting_employee :
    carries 6 3 = false ∧ (councilQuorum ≤ 6 && 5 < 2 * 3) = true := by decide

/-- The administrator cannot vote on an amendment but can on a scenic-district
recommendation. -/
example : mayVote true true = false ∧ mayVote true false = true := by decide

/-- **Engineer threshold asymmetry.** A 30 ft ground sign needs no engineer;
a roof sign exactly 30 ft above the roof does (§ 4605(c)1 says "exceeding" for
one and "erected 30 feet above" for the other). -/
theorem engineer_threshold_asymmetry :
    engineerRequired (.ground 360) = false ∧ engineerRequired (.roof 360) = true := by decide

/-- A spectacular or portable sign always needs a permit, whatever exception it meets. -/
theorem spectacular_or_portable_need_permit (on s p : Bool) (excs : List Exception)
    (h : s = true ∨ p = true) : permitRequired on s p excs = true := by
  rcases h with h | h <;> simp [permitRequired, h]

/-- An off-premise sign gets nothing from § 4605(b). -/
theorem off_premise_needs_permit (s p : Bool) (excs : List Exception) :
    permitRequired false s p excs = true := by simp [permitRequired]

/-- **The directional exception swallows the small-sign one.** A 100 sq ft
on-premise directional sign is exempt under item 13 (count only) although item
12 limits such signs to 6 sq ft and 5 ft. -/
theorem directional_exception_swallows_small :
    Exception.meets (.smallOnPremise 100 48 true) = false ∧
      permitRequired true false false [.directional 1] = false := by decide

/-- Painting a 150 sq ft wall sign makes it exempt; the same sign mounted is not. -/
example : (Exception.paintedWall 150).meets = true ∧ (Exception.wallSign 150).meets = false := by
  decide

/-- An eighth day of a temporary sign in 30 days takes it out of the exception. -/
example : (Exception.temporary 1 true 8).meets = false ∧ (Exception.temporary 2 true 7).meets = true := by
  decide

/-- The renewal window is 31 days wide (30 through 60). -/
theorem renewal_window : ((List.range 100).filter renewalWindowOpen).length = 31 := by decide

/-- **§ 4605(c) "4608(a) through (1)".** Read as (l), the base conformity list is
(a)–(l), twelve subsections, stopping just before spectacular signs (m). -/
theorem conform_reference_reads_l :
    baseConformity = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l'] ∧
      'm' ∉ baseConformity := by decide

/-- A portable sign always conforms at its operating permit; a legally
permitted on-premise sign need not before six years. -/
example : mustConformAtPermit .portable true 0 = true ∧ mustConformAtPermit .onPremise true 5 = false ∧
    mustConformAtPermit .onPremise false 0 = true := by decide

/-- A sign annexed without the licence it needed is treated as unpermitted. -/
theorem annexed_unlicensed_not_legal (p : Bool) : legallyPermitted p true = false := by
  simp [legallyPermitted]

/-- Exactly 60 percent is not destroyed; one cent more is. -/
example : destroyed 600_00 1000_00 = false ∧ destroyed 600_01 1000_00 = true := by decide

/-- The deadline schedule is monotone south-west, south-east, north. -/
theorem schedule_order :
    operatingPermitDeadline .southWestOfMain < operatingPermitDeadline .southEastOfMain ∧
      operatingPermitDeadline .southEastOfMain < operatingPermitDeadline .northOfBayou := by decide

/-- A construction permit not completed is void on day 181 without renewal and
on day 361 with it. -/
example : constructionPermitVoid none false 180 = false ∧ constructionPermitVoid none false 181 = true ∧
    constructionPermitVoid none true 361 = true ∧ constructionPermitVoid (some 200) true 400 = false := by
  decide

/-- Renewal costs half the original fee, rounded down: twice the renewal fee never exceeds the original. -/
theorem renewal_fee_half (f : Nat) : 2 * renewalFee f ≤ f := by simp [renewalFee]; omega

/-- The surcharge starts on day 31: a $1,000 bill becomes $1,150. -/
example : operatingFeeDue 1000_00 30 = 1000_00 ∧ operatingFeeDue 1000_00 31 = 1150_00 := by decide

/-- Nothing is refunded on revocation. -/
theorem no_refund (p : Nat) : refundOnRevocation p = 0 := rfl

/-- The bond for public-property work and the licensee's removal bond are the
same $25,000. -/
theorem bonds_equal : workBond = removalBond := rfl

/-- Minimum insurance passes; $299,999.99 per occurrence fails. -/
example :
    insuranceOk ⟨100_000_00, 300_000_00, 100_000_00, 10, true, true⟩ = true ∧
      insuranceOk ⟨100_000_00, 299_999_99, 100_000_00, 10, true, true⟩ = false := by decide

/-- Magnetic signs never satisfy § 4606(g), whatever the lettering. -/
theorem magnets_fail (c b c' : Bool) (h s : Nat) :
    markingOk ⟨c, b, h, s, c', .magnets⟩ = false := by simp [markingOk, Attachment.permanent]

end TxLaw.Harris.Rules.SignsHouston2
