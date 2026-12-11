import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 50, Subchapter 52B: Relocation Assistance Regulations

The county's relocation assistance regulations (Order of 6-12-2018, effective
July 1, 2018), written from the text in `data/derived/harris/text.jsonl`, in
three passes as in `TxLaw.Rules.Theft`:

1. **Types** – the facts the regulations ask about.
2. **The text, clause by clause** – Part 1 (authority, construction,
   eligibility, notice), Part 2 (definitions), Part 3 (residential
   relocations), Part 4 (business, farm, nonprofit and sign relocations),
   Part 5 (hearings and appeals) and Appendix A (statutory limits).
3. **Statements and proofs** – what follows, and where the text is open or
   disagrees with itself.

Units: money in cents (`$31,000.00` is `31_000_00`); distances in miles; dates
and periods in days, with "one (1) year" taken as 365 days; the 18-month claim
period in months; the appeal's "business day" periods as counts of business
days. Calendar dates are `yyyymmdd` numbers.

Findings, each a theorem below:

* § 4.01 caps the business fixed payment at "the Statutory Limit for a payment
  in lieu of actual cost" ($40,000); § 4.03 caps the same payment at "the
  Statutory Limit for a business reestablishment payment" ($25,000)
  (`fixed_payment_caps_conflict`). Appendix A's $40,000 in-lieu figure is used
  by no other clause than § 4.01.
* § 3.03's last paragraph lets an occupant of under 90 days get rental
  assistance when comparable rent exceeds 30 % of income; § 3.03(b) says an
  occupant "must have been in occupancy for at least 90 days" to be eligible
  (`rental_under_90_conflict`).
* § 3.03(c) gives a down payment to owners of under 90 days and tenants of 90
  days or more; § 3.03's summary of what each group "may be eligible" for does
  not list it (`down_payment_beyond_summary`).
* § 5.02 says hearing requests must be delivered "no less than 60 days after"
  notice of entitlements: read literally, a request is never timely before day
  60. The two readings agree only on day 60 (`hearing_request_readings`).
* § 5.02's 21-day hearing and 10-day notice mean the notice of hearing must go
  out within 11 days of the request (`hearing_notice_by_day_11`).
* § 3.01 puts the meeting, inspection and search for three comparables before
  the 90-day letter, which § 1.06 requires within 10 days of Initiation of
  Negotiations: all of it must fit in those 10 days (`meeting_within_ten_days`).
* § 5.03 deems the order delivered 3 days after mailing, while § 5.04's 30 days
  run from issuance: a person served by mail has at most 27 days after
  deemed delivery (`appeal_window_after_delivery`).
* § 5.04 says the Reviewing Court "is confined to the record" and also that
  the Displaced Person "may apply ... to present additional evidence"
  (`review_record_conflict`).
* § 4.04(d) caps sign search expenses at "the Statutory Limit" without saying
  which of Appendix A's four (`sign_search_cap_unnamed`).
* § 3.06 gives occupants "up to 30 days after closing to occupy the property";
  read as to remain in occupancy (vacate), the only sense consistent with the
  Acquiring Agency securing a vacant dwelling.

Not modelled beyond a flag: the URA's mortgage interest differential
computation (§ 3.03(a)(2), a parameter here), the fixed moving cost schedule
by rooms (§ 3.02(b), a parameter: the text gives no figures), and the
business fixed payment's earnings formula (§ 4.01, "based on the annual net
earnings", a parameter). This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.PropertyRelocation

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Owner or tenant of the displacement dwelling or site. -/
inductive Tenure where
  | owner | tenant
  deriving DecidableEq, Repr

/-- What § 1.05 and § 3.03 ask about a residential occupant. -/
structure Occupant where
  tenure : Tenure
  /-- Days of occupancy "immediately before the Initiation of Negotiations". -/
  daysBeforeInitiation : Nat
  /-- "lawfully present in the U.S." -/
  lawfullyPresent : Bool := true
  /-- Denial would cause "exceptional and extremely unusual hardship" to a
  spouse, parent or child who is a citizen or lawful permanent resident. -/
  hardshipToQualifiedRelative : Bool := false
  /-- Moved "prior to the date negotiations are initiated". -/
  movedBeforeInitiation : Bool := false
  /-- Received "a written notice of advanced relocation eligibility" before moving. -/
  advanceEligibilityNotice : Bool := false
  deriving DecidableEq, Repr

/-- The eight requirements of "Decent, safe and sanitary" (Part 2). -/
structure Dwelling where
  structurallySoundWeatherTightGoodRepair : Bool := true
  safeWiring : Bool := true
  /-- "a heating system capable of sustaining a healthful temperature of
  approximately 70 degrees" -/
  heatingAbout70 : Bool := true
  adequateSize : Bool := true
  bathroom : Bool := true
  kitchen : Bool := true
  groundEgress : Bool := true
  /-- Free of barriers, "in the case of a handicapped Displaced Person". -/
  barrierFree : Bool := true
  /-- Meets the Federal Guidelines and housing and occupancy codes. -/
  meetsCodes : Bool := true
  deriving DecidableEq, Repr

/-- The attributes "Comparable replacement" lists (Part 2). -/
structure ReplacementAttrs where
  similarRoomsAndSpace : Bool := true
  noUnreasonableAdverseEnvironment : Bool := true
  notLessDesirableLocation : Bool := true
  typicalSite : Bool := true
  availableAndAffordable : Bool := true
  adequateForOccupants : Bool := true
  functionallyEquivalent : Bool := true
  deriving DecidableEq, Repr

/-- Why someone moved, for "Displaced Person" (Part 2). -/
structure Move where
  dueToAcquisition : Bool := false
  dueToWrittenNoticeToVacate : Bool := false
  /-- Part of the real property only was acquired. -/
  partialAcquisition : Bool := false
  /-- "the County shall determine if a person is displaced as a direct result" -/
  countyFindsDirectResult : Bool := false
  deriving DecidableEq, Repr

/-- The kinds of replacement housing payment (§ 3.03). -/
inductive RHP where
  | purchaseSupplement | rentalAssistance | downPayment
  deriving DecidableEq, Repr

/-- Expenses named in §§ 3.03(a)(3) and 3.03(c). -/
inductive Incidental where
  | loanApplication | recordingFee | otherClosingCost
  | prepaidTaxes | prepaidInsurance | sellerCost | titleOrClosingAgentService
  | loanOriginationOrAssumption
  deriving DecidableEq, Repr

/-- Who is displaced in Part 4. -/
inductive Displacee where
  | business | farm | nonprofit | sign
  deriving DecidableEq, Repr

/-- What § 4.03(a) asks about a Business. -/
structure BusinessFacts where
  propertyMustBeMoved : Bool := true
  /-- Cannot be relocated "without a substantial loss of its existing patronage". -/
  wouldLosePatronage : Bool := true
  /-- Other entities not being acquired, under the same ownership and in the
  same or similar business. -/
  otherEntities : Nat := 0
  solelyRentsDwelling : Bool := false
  solelyRentsSite : Bool := false
  /-- Contributed materially to income in the two taxable years before. -/
  contributedMaterially : Bool := true
  deriving DecidableEq, Repr

/-- What § 4.04 asks about an outdoor advertising sign. -/
structure Sign where
  properlyPermittedCurrentOwner : Bool := true
  illegalOrAbandoned : Bool := false
  movedToUnlawfulSite : Bool := false
  ownedByDisplaceeOnSamePremises : Bool := false
  otherSamePurposePayment : Bool := false
  buried : Bool := false
  tenantOwned : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Subchapter 52B heading; Appendix A -/

/-- Subchapter 52B: "EFFECTIVE: JULY 1, 2018" (`yyyymmdd`). -/
def effectiveDate : Nat := 20180701

/-- The adopting order, "Order of 6-12-2018". -/
def orderDate : Nat := 20180612

/-- Appendix A: "Purchase Supplement: $31,000.00". -/
def purchaseSupplementLimit : Nat := 31_000_00
/-- Appendix A: "Rental Assistance Payment: $7,200.00". -/
def rentalAssistanceLimit : Nat := 7_200_00
/-- Appendix A: "Payment In Lieu of Actual Cost: $40,000.00". -/
def inLieuLimit : Nat := 40_000_00
/-- Appendix A: "Business Reestablishment Payment: $25,000.00". -/
def reestablishmentLimit : Nat := 25_000_00
/-- Appendix A: "In accordance with latest amendment to federal statutory
limits effective October 1, 2014". -/
def limitsAsOf : Nat := 20141001

/-! ### Part 1 -/

/-- § 1.01: the regulations "may be amended at any time by a majority vote of
Commissioners Court". The text does not say whether a majority of members or
of those voting; `members` is whichever count is meant. -/
def s1_01_mayAmend (ayes members : Nat) : Bool := members < 2 * ayes

/-- § 1.03: "Notwithstanding any provisions found herein, Harris County will
comply with the Texas Property Code and the [URA]". Reading: where a county
figure and a URA figure for the same benefit differ, the County pays at
least what the URA requires. `uraAmount` is the external figure. -/
def s1_03_owed (countyAmount uraAmount : Nat) : Nat := max countyAmount uraAmount

/-- § 1.04: "These regulations apply to all acquisitions handled by the County." -/
def s1_04_applies (handledByCounty : Bool) : Bool := handledByCounty

/-- § 1.05, first paragraph: lawful presence, or the hardship exception
(49 CFR § 24.203). -/
def s1_05_presenceOk (o : Occupant) : Bool :=
  o.lawfullyPresent || o.hardshipToQualifiedRelative

/-- § 1.05, second paragraph: an occupant who moves before negotiations are
initiated is ineligible for any payment "unless he or she receives a written
notice of advanced relocation eligibility before he or she moves". -/
def s1_05_timingOk (o : Occupant) : Bool :=
  !o.movedBeforeInitiation || o.advanceEligibilityNotice

/-- § 1.05: eligible for relocation payments. ("Relocation assistance applies
to tenants as well as owners": `tenure` plays no part.) -/
def s1_05_eligible (o : Occupant) : Bool := s1_05_presenceOk o && s1_05_timingOk o

/-- § 1.05: "Displaced Persons must provide the County with an advance written
notice of the approximate date of the planned move and a list of the items to
be moved", "to assure eligibility and prompt payment". -/
def s1_05_advanceNoticeGiven (dateGiven itemList : Bool) : Bool := dateGiven && itemList

/-- § 1.06: "The Relocation Agent shall mail a 90-day letter by certified mail
to the occupants within 10 days of Initiation of Negotiations." -/
def s1_06_letterTimely (initiationDay mailDay : Nat) : Bool :=
  initiationDay ≤ mailDay && mailDay ≤ initiationDay + 10

/-- § 1.06: "no person lawfully occupying real property will be required to
move from that site without at least a 90-day written notice" ("to the
greatest extent practicable"). -/
def s1_06_mayRequireMove (noticeDay moveDay : Nat) : Bool := noticeDay + 90 ≤ moveDay

/-! ### Part 2: definitions -/

/-- "Decent, safe and sanitary": codes plus the eight listed requirements;
`barrierFree` counts only for a handicapped Displaced Person. -/
def isDSS (d : Dwelling) (handicapped : Bool) : Bool :=
  d.meetsCodes && d.structurallySoundWeatherTightGoodRepair && d.safeWiring
    && d.heatingAbout70 && d.adequateSize && d.bathroom && d.kitchen && d.groundEgress
    && (!handicapped || d.barrierFree)

/-- "Comparable replacement": DSS, functionally equivalent, with the listed
attributes. The list is introduced by "certain attributes such as" and each
item by "should", so whether every item is required is open; this strict
reading requires all of them. -/
def isComparable (dss : Bool) (a : ReplacementAttrs) : Bool :=
  dss && a.functionallyEquivalent && a.similarRoomsAndSpace
    && a.noUnreasonableAdverseEnvironment && a.notLessDesirableLocation && a.typicalSite
    && a.availableAndAffordable && a.adequateForOccupants

/-- "Displaced Person": moves (or moves personal property) as the result of
the acquisition or of a written notice to vacate; in a partial acquisition,
only if the County determines it is a direct result. -/
def isDisplaced (m : Move) : Bool :=
  (m.dueToAcquisition || m.dueToWrittenNoticeToVacate)
    && (!m.partialAcquisition || m.countyFindsDirectResult)

/-- "Family": "two or more individuals living together in a single-family
dwelling" who are related (1) or "live together by mutual consent" (2). -/
def isFamily (count : Nat) (singleFamilyDwelling related mutualConsent : Bool) : Bool :=
  2 ≤ count && singleFamilyDwelling && (related || mutualConsent)

/-- "Business": a lawful activity, not a farm operation, conducted primarily
for property dealings, manufacture or marketing, or sale of services, or (for
the URA) an outdoor advertising display that must be moved. -/
def isBusiness (lawful farmOperation listedActivity displayMustMove : Bool) : Bool :=
  lawful && !farmOperation && (listedActivity || displayMustMove)

/-- "Farm": solely or primarily agricultural production for sale and home use,
in quantity "capable of contributing materially to the operator's support". -/
def isFarm (agricultural contributesMaterially : Bool) : Bool :=
  agricultural && contributesMaterially

/-- "Nonprofit organization": status established under Federal or State law
and exempt under Section 501 of the Internal Revenue Code. -/
def isNonprofit (statusEstablished exempt501 : Bool) : Bool := statusEstablished && exempt501

/-- "Small Business": "no more than 500 employees working at the site being
acquired" (repeated in § 4.02). -/
def isSmallBusiness (employeesAtSite : Nat) : Bool := employeesAtSite ≤ 500

/-- "Initiation of Negotiations": the day of the County's first written offer. -/
def initiationDay (writtenOfferDays : List Nat) : Option Nat := writtenOfferDays.min?

/-- "Acquiring Agency": the Real Property Division, or another agency with an
agreement approved by Commissioners Court. -/
def isAcquiringAgency (realPropertyDivision agreementApproved : Bool) : Bool :=
  realPropertyDivision || agreementApproved

/-! ### § 3.01: relocation meeting -/

/-- § 3.01: "search the market for three available comparable homes". -/
def comparablesToFind : Nat := 3

/-- § 3.01: the steps in the order the text gives them ("then ... then"), by
day: the meeting after Initiation of Negotiations, the market search, and the
90-day letter last. -/
def s3_01_inOrder (initiation meeting search letter : Nat) : Bool :=
  initiation ≤ meeting && meeting ≤ search && search ≤ letter

/-! ### § 3.02: residential moving costs -/

/-- § 3.02: the two options. -/
inductive MoveOption where
  | actual | fixedSchedule
  deriving DecidableEq, Repr

/-- § 3.02(a): "Reimbursement will be limited to a 50-mile distance." Miles
reimbursed. -/
def s3_02a_milesCovered (miles : Nat) : Nat := min miles 50

/-- § 3.02(a): an expense is reimbursed if necessary and reasonable (as the
County determines) and receipted; temporary storage only "with prior
approval". -/
def s3_02a_reimbursable (necessaryReasonable receipted isStorage priorApproval : Bool) : Bool :=
  necessaryReasonable && receipted && (!isStorage || priorApproval)

/-- § 3.02: the payment. `actualCost` and `relatedExpenses` are the receipted
amounts already limited by § 3.02(a); `schedule` is the fixed moving cost
schedule by number of rooms, which the text names but does not print. Under
§ 3.02(b) related expenses are not paid. -/
def s3_02_payment (schedule : Nat → Nat) (opt : MoveOption) (rooms actualCost relatedExpenses : Nat) :
    Nat :=
  match opt with
  | .actual => actualCost + relatedExpenses
  | .fixedSchedule => schedule rooms

/-! ### § 3.03: replacement housing payments -/

/-- § 3.03: "Owners who were in occupancy 90 days or more may be eligible for
either a purchase supplement ... or a rental assistance payment." -/
def s3_03_purchaseEligible (o : Occupant) : Bool :=
  o.tenure == .owner && 90 ≤ o.daysBeforeInitiation

/-- § 3.03, as summarized there: 90-day occupants (owners or tenants), and
under-90-day occupants "if Comparable Replacement rental housing is not
available at a monthly rental rate of 30% or less of their gross monthly
household income". -/
def s3_03_rentalEligible (o : Occupant) (comparableRent grossMonthlyIncome : Nat) : Bool :=
  90 ≤ o.daysBeforeInitiation || 30 * grossMonthlyIncome < 100 * comparableRent

/-- § 3.03(b): "To be eligible for a rental assistance payment, Displaced
Persons must have been in occupancy for at least 90 days". -/
def s3_03b_rentalEligible (o : Occupant) : Bool := 90 ≤ o.daysBeforeInitiation

/-- § 3.03(c): "Owner occupants of less than 90 days and tenants of 90 days or
more may be eligible for a down payment". -/
def s3_03c_downPaymentEligible (o : Occupant) : Bool :=
  (o.tenure == .owner && o.daysBeforeInitiation < 90)
    || (o.tenure == .tenant && 90 ≤ o.daysBeforeInitiation)

/-- § 3.03's summary paragraphs: what each group "may be eligible" for. -/
def s3_03_summary (o : Occupant) (rentShortage : Bool) : List RHP :=
  if 90 ≤ o.daysBeforeInitiation then
    if o.tenure == .owner then [.purchaseSupplement, .rentalAssistance] else [.rentalAssistance]
  else if rentShortage then [.rentalAssistance] else []

/-- § 3.03(a)(1): the price differential, "the amount by which the cost of a
replacement dwelling exceeds the acquisition cost", using the County's
comparable figure, or the actual price if lower. -/
def s3_03a1_priceDifferential (acquisitionCost comparableCost actualPrice : Nat) : Nat :=
  min comparableCost actualPrice - acquisitionCost

/-- § 3.03(a)(3): what the incidental expenses may include. -/
def s3_03a3_reimbursable : Incidental → Bool
  | .loanApplication | .recordingFee | .otherClosingCost => true
  | _ => false

/-- § 3.03(a): the purchase supplement "includes the price differential
amount, the mortgage interest differential payment, and the incidental
expenses", "not to exceed the Statutory Limit". `midp` is computed "according
to the terms found in the URA" (§ 3.03(a)(2)) and is an argument here. -/
def s3_03a_purchaseSupplement (priceDiff midp incidentals : Nat) : Nat :=
  min (priceDiff + midp + incidentals) purchaseSupplementLimit

/-- § 3.03(a): purchase and occupy within one year of the later of the date of
final payment for the displacement dwelling (or, in condemnation, the date
just compensation is deposited) and the date a comparable was made available.
Last day, with a year as 365 days. -/
def s3_03a_deadline (condemnation : Bool) (finalPayment deposit comparableAvailable : Nat) : Nat :=
  max (if condemnation then deposit else finalPayment) comparableAvailable + 365

/-- § 3.03(b): the monthly difference between the displacement rent and the
lesser of the County's comparable rent and the actual replacement rent. -/
def s3_03b_monthlyDifference (oldRent comparableRent actualRent : Nat) : Nat :=
  min comparableRent actualRent - oldRent

/-- § 3.03(b): "designed to enable Displaced Persons to rent a comparable DSS
replacement dwelling for a 42-month period", up to the Statutory Limit. The
text says the amount is "determined by calculating the difference" and does
not say to multiply by 42; the 42-month design is read as that multiplier. -/
def s3_03b_rentalAssistance (oldRent comparableRent actualRent : Nat) : Nat :=
  min (42 * s3_03b_monthlyDifference oldRent comparableRent actualRent) rentalAssistanceLimit

/-- § 3.03(b): rent and occupy a DSS replacement "within one (1) year from the
date he or she moves". -/
def s3_03b_timely (movedDay occupiedDay : Nat) : Bool := occupiedDay ≤ movedDay + 365

/-- § 3.03(c): loan origination or assumption fees count if "normal to real
estate transactions in the area" and not prepaid interest. -/
def s3_03c_reimbursable (e : Incidental) (normalInArea notPrepaidInterest : Bool) : Bool :=
  match e with
  | .loanOriginationOrAssumption => normalInArea && notPrepaidInterest
  | e => s3_03a3_reimbursable e

/-- § 3.03(c): "The combined amount of the down payment and incidental
expenses cannot exceed the Statutory Limit for a rental assistance payment." -/
def s3_03c_downPayment (downPayment incidentals : Nat) : Nat :=
  min (downPayment + incidentals) rentalAssistanceLimit

/-! ### § 3.04: continued occupancy incentive -/

/-- The facts §§ 3.04(a)–(d) ask about a residential tenant. -/
structure Incentive where
  /-- "On a project by project basis". -/
  projectApproved : Bool := true
  /-- § 3.04(b), (d): "solely at the election of the Displaced Person", noted in writing. -/
  electedInWriting : Bool := true
  eligible105 : Bool := true
  occupiedBeforeInitiation : Bool := true
  agreedToStay : Bool := true
  /-- Moved out before the County took possession. -/
  movedBeforePossession : Bool := false
  /-- Days from formal notice after possession to vacating. -/
  daysToVacate : Nat := 0
  deriving DecidableEq, Repr

/-- § 3.04(a): the four criteria, with the project approval of § 3.04 and the
election of § 3.04(b). -/
def s3_04a_qualifies (i : Incentive) : Bool :=
  i.projectApproved && i.electedInWriting && i.eligible105 && i.occupiedBeforeInitiation
    && i.agreedToStay && !i.movedBeforePossession && i.daysToVacate ≤ 30

/-- § 3.04(c): "current monthly rent ... multiplied by four months"; "no
provisions for a partial payment"; moving before possession "forfeits any
claim". -/
def s3_04c_payment (i : Incentive) (monthlyRent : Nat) : Nat :=
  if s3_04a_qualifies i then 4 * monthlyRent else 0

/-- § 3.04(b): the incentive "does not affect any entitlement to, or amount of
any other relocation benefits". Total paid. -/
def s3_04b_total (i : Incentive) (monthlyRent otherBenefits : Nat) : Nat :=
  otherBenefits + s3_04c_payment i monthlyRent

/-- § 3.04(b), (d): at possession the County checks the comparable's rent; "If
the cost of comparable housing has increased, a revision to the original
supplement will be computed". `compute` is § 3.03(b)'s computation from a
comparable rent. -/
def s3_04d_supplement (compute : Nat → Nat) (originalComparable comparableAtPossession : Nat) : Nat :=
  if originalComparable < comparableAtPossession then compute comparableAtPossession
  else compute originalComparable

/-- § 3.04(d): the tenant is told of the incentive "Prior to the issuance of
the 90-day notice". -/
def s3_04d_informedInTime (informedDay noticeDay : Nat) : Bool := informedDay < noticeDay

/-- § 3.04(d): the incentive goes in "a separate claim", as an "actual cost"
residential moving expense designated "incentive payment". -/
def s3_04d_claimLabel : String := "incentive payment"

/-! ### § 3.05: last resort housing -/

/-- § 3.05: Last Resort Housing is needed when comparable housing "is not
available, or it is not available within the Statutory Limits". -/
def s3_05_lastResort (comparableAvailable withinLimits : Bool) : Bool :=
  !comparableAvailable || !withinLimits

/-- § 3.05: in that case "it must be provided before the Displaced Person is
required to move". -/
def s3_05_mayRequireMove (lastResort housingProvided : Bool) : Bool :=
  !lastResort || housingProvided

/-- § 3.05: the cap on a replacement housing payment: the statutory limit,
except under Last Resort Housing, where the County "can, if necessary,
provide replacement housing payments in excess of the Statutory Limits"
(`none` = no cap). -/
def s3_05_cap (lastResort : Bool) (limit : Nat) : Option Nat :=
  if lastResort then none else some limit

/-- § 3.05: no one must accept a County-provided dwelling "without his/her
written consent"; one of their own choice must meet DSS standards. -/
def s3_05_placementOk (countyProvided writtenConsent dss : Bool) : Bool :=
  if countyProvided then writtenConsent else dss

/-! ### § 3.06: possession -/

/-- § 3.06: FEMA buyouts are vacant before closing; in all other purchases
occupants have "up to 30 days after closing". -/
def s3_06_ok (femaBuyout vacantAtClosing : Bool) (daysAfterClosingVacated : Nat) : Bool :=
  if femaBuyout then vacantAtClosing else vacantAtClosing || daysAfterClosingVacated ≤ 30

/-- § 3.06: the Acquiring Agency secures the dwelling once "notified that the
dwelling is vacant and has been purchased". -/
def s3_06_agencyMustSecure (notifiedVacant purchased : Bool) : Bool := notifiedVacant && purchased

/-! ### § 3.07: fair housing -/

/-- § 3.07: the bases on which the Fair Housing Act makes discrimination in
purchase and rental illegal, as the text lists them. -/
inductive Basis where
  | race | color | religion | sex | nationalOrigin
  deriving DecidableEq, Repr

/-- § 3.07: the minority-relocation policy "does not require the County to
provide a person a larger payment than is necessary to provide DSS
replacement dwelling". The required payment. -/
def s3_07_requiredPayment (necessaryForDSS : Nat) : Nat := necessaryForDSS

/-- § 3.07: "Whenever possible, minority persons shall be given reasonable
opportunities" to relocate outside areas of minority concentration, within
their means. -/
def s3_07_opportunityOwed (minority possible : Bool) : Bool := minority && possible

/-! ### § 3.08 and § 4.05: services -/

/-- The services §§ 3.08 and 4.05(b) promise. -/
structure Services where
  explainBenefits : Bool := true
  determineNeeds : Bool := true
  listings : Bool := false
  transportation : Bool := false
  counseling : Bool := true
  otherProgramsInfo : Bool := true
  assureComparableInAdvance : Bool := true
  deriving DecidableEq, Repr

/-- § 3.08: offered to "Any Displaced Person"; listings "if they desire",
transportation "If requested". -/
def s3_08_services (displaced desiresListings requestsTransport : Bool) : Option Services :=
  if displaced then some { listings := desiresListings, transportation := requestsTransport }
  else none

/-- § 4.05(b): the seven interview purposes, in the text's order. -/
def s4_05b_purposes : List String :=
  ["determine needs and preferences", "explain relocation benefits", "offer assistance",
   "offer transportation, if necessary", "assure the availability of a comparable property in advance",
   "supply information on other programs", "provide counseling"]

/-- § 4.05, § 4.05(a): services offered to "Any Business or Farm displaced";
the Relocation Agent maintains listings of commercial properties and farms. -/
def s4_05_services (displaced transportNeeded : Bool) : Option Services :=
  if displaced then some { listings := true, transportation := transportNeeded } else none

/-! ### Part 4: business relocations -/

/-- § 4.01(a), § 4.04(a): actual moving costs are paid if reasonable and
necessary (as the County determines) and supported by receipts. -/
def s4_01a_reimbursable (reasonableNecessary receipted : Bool) : Bool :=
  reasonableNecessary && receipted

/-- § 4.01(b): a negotiated self-move payment "not to exceed the lowest
acceptable bid or estimate", approved "before the start of the proposed
move". -/
def s4_01b_negotiatedOk (negotiated : Nat) (bids : List Nat) (approvalDay moveStart : Nat) : Bool :=
  match bids.min? with
  | some lo => negotiated ≤ lo && approvalDay < moveStart
  | none => false

/-- § 4.01(b): if "two acceptable bids or estimates cannot be obtained, or the
Displaced Person decides to move on an actual cost basis", the payment is the
receipted actual cost. Returns which basis applies (`true` = actual). -/
def s4_01b_actualBasis (acceptableBids : Nat) (electsActual : Bool) : Bool :=
  acceptableBids < 2 || electsActual

/-- § 4.01: a Nonprofit Organization's fixed payment "is the average of two (2)
years annual gross revenues less administrative costs". Read as the average
of the two years' (revenue − administrative cost), rounded down. -/
def s4_01_nonprofitBase (rev1 admin1 rev2 admin2 : Nat) : Nat :=
  ((rev1 - admin1) + (rev2 - admin2)) / 2

/-- § 4.01: fixed payment "up to the Statutory Limit for a payment in lieu of
actual cost". -/
def s4_01_fixedCap : Nat := inLieuLimit

/-- § 4.03: fixed payment "no less than $1,000.00 and no more than the
Statutory Limit for a business reestablishment payment". -/
def s4_03_fixedFloor : Nat := 1_000_00
def s4_03_fixedCap : Nat := reestablishmentLimit

/-- § 4.03: the fixed payment, from `base`, the earnings-based figure of
§ 4.01 ("based on the annual net earnings of the Business or Farm"; the text
gives no formula) or the nonprofit figure. -/
def s4_03_fixedPayment (base : Nat) : Nat := max s4_03_fixedFloor (min base s4_03_fixedCap)

/-- § 4.03: the application "must be filed with the County prior to the
Displaced Person's planned move". -/
def s4_03_applicationTimely (filedDay plannedMoveDay : Nat) : Bool := filedDay < plannedMoveDay

/-- § 4.03(a): the six findings for a Business. "more than three (3) other
entities" disqualifies. -/
def s4_03a_businessEligible (b : BusinessFacts) : Bool :=
  b.propertyMustBeMoved && b.wouldLosePatronage && b.otherEntities ≤ 3
    && !b.solelyRentsDwelling && !b.solelyRentsSite && b.contributedMaterially

/-- § 4.03(b): a Farm owner, displaced by total acquisition, or by partial
acquisition that displaced the operator or substantially changed the
operation. -/
def s4_03b_farmEligible (total partialAcq displacedOperator substantialChange : Bool) : Bool :=
  total || (partialAcq && (displacedOperator || substantialChange))

/-- § 4.03(c): a Nonprofit Organization must "furnish proof of its nonprofit
status". -/
def s4_03c_nonprofitEligible (proofFurnished : Bool) : Bool := proofFurnished

/-- § 4.03(a)–(c) together. -/
def s4_03_eligible (k : Displacee) (b : BusinessFacts) (farmOk proofFurnished : Bool) : Bool :=
  match k with
  | .business => s4_03a_businessEligible b
  | .farm => farmOk
  | .nonprofit => s4_03c_nonprofitEligible proofFurnished
  | .sign => false

/-- § 4.02: reestablishment for a Small Business (≤ 500 employees), Farm or
Nonprofit Organization. -/
def s4_02_eligible (k : Displacee) (employeesAtSite : Nat) : Bool :=
  match k with
  | .business => isSmallBusiness employeesAtSite
  | .farm | .nonprofit => true
  | .sign => false

/-- § 4.02: reasonable, necessary reestablishment expenses up to the limit. -/
def s4_02_payment (k : Displacee) (employeesAtSite actual : Nat) : Nat :=
  if s4_02_eligible k employeesAtSite then min actual reestablishmentLimit else 0

/-- § 4.02(a): direct loss of tangible personal property: the value "for
continued use at the displacement site less the proceeds from its sale or the
estimated cost of moving the item, whichever is the lesser". -/
def s4_02a_directLoss (valueInPlace saleProceeds moveCost : Nat) : Nat :=
  min (valueInPlace - saleProceeds) moveCost

/-- § 4.02(b): searching expenses "not to exceed the Statutory Limit for a
business reestablishment payment". -/
def s4_02b_search (actual : Nat) : Nat := min actual reestablishmentLimit

/-- § 4.02(b): broker fees to locate a site count, "exclusive of any fees or
commissions related to the purchase of such sites". -/
def s4_02b_feeCounts (toLocate relatedToPurchase : Bool) : Bool := toLocate && !relatedToPurchase

/-- § 4.04: who may be paid for a displaced outdoor advertising display: the
properly permitted current owner, unless one of the five exclusions applies
(a buried sign is excluded "unless the sign is tenant-owned"). -/
def s4_04_eligible (s : Sign) : Bool :=
  s.properlyPermittedCurrentOwner && !s.illegalOrAbandoned && !s.movedToUnlawfulSite
    && !s.ownedByDisplaceeOnSamePremises && !s.otherSamePurposePayment
    && !(s.buried && !s.tenantOwned)

/-- § 4.04(c): "the depreciated reproduction cost of the sign less the
proceeds from its sale; or the estimated cost of moving the sign without an
allowance for storage, whichever is the lesser". -/
def s4_04c_directLoss (depreciatedReproduction saleProceeds moveCostNoStorage : Nat) : Nat :=
  min (depreciatedReproduction - saleProceeds) moveCostNoStorage

/-- § 4.04(d): sign searching expenses "not to exceed the Statutory Limit".
Which limit is not said; `limit` is the one meant. -/
def s4_04d_search (limit actual : Nat) : Nat := min actual limit

/-- § 4.04(e): advance written notice of the move date with "a sketch of the
number of poles, type materials, lighting and advertisement". -/
def s4_04e_noticeOk (moveDateGiven sketchGiven : Bool) : Bool := moveDateGiven && sketchGiven

/-- § 4.01(c): advance written notice of the move and a list of items
("should"; compare § 1.05's "must"). -/
def s4_01c_noticeGiven (moveDateGiven listGiven : Bool) : Bool := moveDateGiven && listGiven

/-- § 4.05(c): "file a claim within eighteen (18) months after the
displacement property is vacated". Months. -/
def s4_05c_claimTimely (vacatedMonth filedMonth : Nat) : Bool := filedMonth ≤ vacatedMonth + 18

/-- § 4.05(c): relocation payments are not income for the Internal Revenue
Code or for eligibility under the Social Security Act or other Federal law.
Income counted for those purposes. -/
def s4_05c_countedIncome (otherIncome _relocationPayment : Nat) : Nat := otherIncome

/-- § 4.05(d): "No payment will be made ... if the Displaced Person is
eligible to receive another payment provided by law that has substantially
the same purpose and effect". -/
def s4_05d_payment (otherSamePurpose : Bool) (amount : Nat) : Nat :=
  if otherSamePurpose then 0 else amount

/-! ### Part 5: administrative adjudication -/

/-- § 5.01: the hearing examiner is "appointed by the Harris County Engineer"
and "shall not have had any involvement in the actions being disputed". -/
def s5_01_examinerOk (appointedByEngineer involved : Bool) : Bool :=
  appointedByEngineer && !involved

/-- § 5.01: a hearing may be requested on eligibility or the amount of a
payment, in writing. -/
def s5_01_mayRequest (disputesEligibilityOrAmount inWriting : Bool) : Bool :=
  disputesEligibilityOrAmount && inWriting

/-- § 5.02, literally: requests delivered "no less than 60 days after the
Displaced Person receives notice of relocation entitlements". -/
def s5_02_requestTimelyLiteral (noticeDay requestDay : Nat) : Bool := noticeDay + 60 ≤ requestDay

/-- § 5.02, as presumably meant: no later than 60 days after notice. -/
def s5_02_requestTimely (noticeDay requestDay : Nat) : Bool :=
  noticeDay ≤ requestDay && requestDay ≤ noticeDay + 60

/-- § 5.02: hearing "within twenty one (21) days of the receipt of request",
with "at least ten (10) days notice prior to a hearing". -/
def s5_02_hearingOk (receiptDay noticeOfHearingDay hearingDay : Nat) : Bool :=
  hearingDay ≤ receiptDay + 21 && noticeOfHearingDay + 10 ≤ hearingDay

/-- § 5.02: continuance requested "on or before the 7th day before" the
hearing, rescheduled "not later than thirty (30) days from the date of the
original hearing"; "Only one continuance may be granted." -/
def s5_02_continuanceOk (priorContinuances requestDay originalHearing newHearing : Nat) : Bool :=
  priorContinuances == 0 && requestDay + 7 ≤ originalHearing
    && originalHearing < newHearing && newHearing ≤ originalHearing + 30

/-- § 5.03: the written order "within twenty one (21) days of the hearing". -/
def s5_03_orderTimely (hearingDay orderDay : Nat) : Bool := orderDay ≤ hearingDay + 21

/-- § 5.03: "deemed delivered ... three (3) days after the date of deposit in
the United States Mail". -/
def s5_03_deemedDelivered (mailDay : Nat) : Nat := mailDay + 3

/-- § 5.03: rights at the hearing; counsel, court reporter and interpreter at
the Displaced Person's own expense. County cost of them. -/
def s5_03_countyCost (_counsel _reporter _interpreter : Nat) : Nat := 0

/-- § 5.03: "The Displaced Person shall be present in person at the hearing";
"The formal rules of evidence shall not apply." -/
def s5_03_hearingMayProceed (presentInPerson : Bool) : Bool := presentInPerson
def s5_03_formalEvidenceRules : Bool := false

/-- § 5.03: "if full relief is not granted, the Displaced Person may seek
judicial review". -/
def s5_03_mayAppeal (fullRelief : Bool) : Bool := !fullRelief

/-- § 5.04: petition "no later than the 30th day after date the final
decision ... has been issued", with the filing costs. -/
def s5_04_petitionTimely (issuedDay filedDay : Nat) (costsPaid : Bool) : Bool :=
  filedDay ≤ issuedDay + 30 && costsPaid

/-- § 5.04: a copy of the petition to Harris County, and any request for the
record, "no later than the 3rd business day after the filing". Arguments
are business days after filing. -/
def s5_04_copyTimely (businessDaysAfterFiling : Nat) : Bool := businessDaysAfterFiling ≤ 3
def s5_04_recordRequestTimely (businessDaysAfterFiling : Nat) : Bool := businessDaysAfterFiling ≤ 3

/-- § 5.04: "the sum of $125.00 for preparation of the record". -/
def s5_04_recordFee : Nat := 125_00

/-- § 5.04: the record is delivered to the Clerk "no later than the 30th day
after the date the petition ... was filed". -/
def s5_04_recordTimely (filedDay deliveredDay : Nat) : Bool := deliveredDay ≤ filedDay + 30

/-- § 5.04: the six grounds on which the Reviewing Court "Shall reverse, or
remand". -/
structure Defects where
  violatesLaw : Bool := false
  exceedsAuthority : Bool := false
  unlawfulProcedure : Bool := false
  otherErrorOfLaw : Bool := false
  noSubstantialEvidence : Bool := false
  arbitrary : Bool := false
  deriving DecidableEq, Repr

def Defects.any (d : Defects) : Bool :=
  d.violatesLaw || d.exceedsAuthority || d.unlawfulProcedure || d.otherErrorOfLaw
    || d.noSubstantialEvidence || d.arbitrary

/-- § 5.04: the review's outcome. -/
inductive Outcome where
  | reverseOrRemand | affirmOrPartlyAffirm
  deriving DecidableEq, Repr

/-- § 5.04: must reverse or remand "if substantial rights of the Displaced
Person have been prejudiced because" of a listed defect; otherwise it may
affirm (in whole or part). -/
def s5_04_outcome (substantialRightsPrejudiced : Bool) (d : Defects) : Outcome :=
  if substantialRightsPrejudiced && d.any then .reverseOrRemand else .affirmOrPartlyAffirm

/-- § 5.04: "sitting without a jury and is confined to the record". -/
def s5_04_jury : Bool := false
def s5_04_confinedToRecord : Bool := true
/-- § 5.04: "The Displaced Person may apply to the Reviewing Court to present
additional evidence." -/
def s5_04_mayApplyForAdditionalEvidence : Bool := true

/-! ## 3. Statements and proofs -/

/-- The regulations were adopted before they took effect, and the Appendix A
limits date from 2014. -/
theorem dates_in_order : orderDate < effectiveDate ∧ limitsAsOf < orderDate := by decide

/-- On a five-member court, three votes amend; two do not. -/
example : s1_01_mayAmend 3 5 = true ∧ s1_01_mayAmend 2 5 = false := by decide

/-- § 1.03: the County never pays less than the URA figure. -/
theorem ura_floor (c u : Nat) : u ≤ s1_03_owed c u := Nat.le_max_right c u

/-- § 1.05: an occupant who moved early without the advance notice gets
nothing, however long they lived there. -/
theorem early_mover_ineligible (o : Occupant) (h1 : o.movedBeforeInitiation = true)
    (h2 : o.advanceEligibilityNotice = false) : s1_05_eligible o = false := by
  simp [s1_05_eligible, s1_05_timingOk, h1, h2]

/-- § 1.06: with the letter mailed on time, a move can be required 100 days
after Initiation of Negotiations at the latest. -/
theorem move_by_day_100 (i m : Nat) (h : s1_06_letterTimely i m = true) :
    s1_06_mayRequireMove m (i + 100) = true := by
  simp [s1_06_letterTimely, s1_06_mayRequireMove] at *; omega

/-- § 3.01 with § 1.06: if the steps happen in § 3.01's order and the letter
is on time, the meeting and the search for three comparables all happen
within 10 days of Initiation of Negotiations. -/
theorem meeting_within_ten_days (i meet search letter : Nat)
    (ho : s3_01_inOrder i meet search letter = true) (ht : s1_06_letterTimely i letter = true) :
    meet ≤ i + 10 ∧ search ≤ i + 10 := by
  simp [s3_01_inOrder, s1_06_letterTimely] at *; omega

/-- A person with no handicap need not have a barrier-free dwelling. -/
theorem dss_barriers_only_if_handicapped (d : Dwelling) :
    isDSS d false = isDSS { d with barrierFree := true } false := by
  simp [isDSS]

/-- The "Family" definition's two arms together come to: two or more people
in a single-family dwelling who are related or there by consent; one person
is never a family. -/
theorem one_person_not_family (s r c : Bool) : isFamily 1 s r c = false := by
  simp [isFamily]

/-- A farm is never a "Business". -/
theorem farm_not_business (l a d : Bool) : isBusiness l true a d = false := by
  simp [isBusiness]

/-- Small Business: 500 employees qualify, 501 do not. -/
example : isSmallBusiness 500 = true ∧ isSmallBusiness 501 = false := by decide

/-- § 3.02(a): a 70-mile move is reimbursed for 50 miles. -/
example : s3_02a_milesCovered 70 = 50 := by decide

/-- § 3.02(b): under the fixed schedule related expenses add nothing. -/
theorem fixed_schedule_ignores_related (sch : Nat → Nat) (r a e e' : Nat) :
    s3_02_payment sch .fixedSchedule r a e = s3_02_payment sch .fixedSchedule r a e' := rfl

/-- § 3.03 against § 3.03(b): an 89-day tenant whose comparable rent is more
than 30 % of income is eligible under § 3.03's summary and not under
§ 3.03(b). -/
theorem rental_under_90_conflict :
    let o : Occupant := { tenure := .tenant, daysBeforeInitiation := 89 }
    s3_03_rentalEligible o 1_000_00 2_000_00 = true ∧ s3_03b_rentalEligible o = false := by
  decide

/-- The two rental tests agree from day 90 on. -/
theorem rental_tests_agree_from_90 (o : Occupant) (c i : Nat) (h : 90 ≤ o.daysBeforeInitiation) :
    s3_03_rentalEligible o c i = s3_03b_rentalEligible o := by
  simp [s3_03_rentalEligible, s3_03b_rentalEligible, h]

/-- § 3.03(c) gives down payments to two groups that § 3.03's summary does
not list a down payment for. -/
theorem down_payment_beyond_summary (o : Occupant) (b : Bool) :
    RHP.downPayment ∉ s3_03_summary o b := by
  unfold s3_03_summary; split <;> (try split) <;> simp

example : s3_03c_downPaymentEligible { tenure := .owner, daysBeforeInitiation := 30 } = true ∧
    s3_03c_downPaymentEligible { tenure := .tenant, daysBeforeInitiation := 120 } = true := by decide

/-- A 90-day owner and a 90-day tenant: the owner may get a purchase
supplement, the tenant may not; the tenant's way to buy is the down payment,
capped at the rental limit. -/
theorem owner_tenant_split :
    s3_03_purchaseEligible { tenure := .owner, daysBeforeInitiation := 90 } = true ∧
    s3_03_purchaseEligible { tenure := .tenant, daysBeforeInitiation := 90 } = false := by decide

/-- § 3.03(a): the supplement never passes $31,000 (outside Last Resort Housing). -/
theorem purchase_supplement_capped (p m i : Nat) :
    s3_03a_purchaseSupplement p m i ≤ 31_000_00 := Nat.min_le_right _ _

/-- § 3.03(a)(1): buying cheaper than the County's comparable lowers the
differential; buying dearer does not raise it. -/
theorem price_differential_bounded (a c p : Nat) :
    s3_03a1_priceDifferential a c p ≤ c - a ∧ s3_03a1_priceDifferential a c p ≤ p - a := by
  simp [s3_03a1_priceDifferential]; omega

/-- § 3.03(a): the purchase deadline runs from the later date: never earlier
than a year after a comparable was made available. -/
theorem purchase_deadline_after_comparable (c : Bool) (f d a : Nat) :
    a + 365 ≤ s3_03a_deadline c f d a := by
  simp [s3_03a_deadline]; omega

/-- § 3.03(b): a monthly shortfall above $171.42 hits the $7,200 cap
(42 × $171.43 = $7,200.06). -/
theorem rental_cap_binds :
    s3_03b_rentalAssistance 0 171_43 171_43 = 7_200_00 ∧
    s3_03b_rentalAssistance 0 171_42 171_42 = 7_199_64 := by decide

/-- § 3.03(b): no payment when the new rent is no higher. -/
theorem no_rental_assistance_without_increase (o c a : Nat) (h : a ≤ o) :
    s3_03b_rentalAssistance o c a = 0 := by
  simp [s3_03b_rentalAssistance, s3_03b_monthlyDifference]; omega

/-- § 3.03(c): down payment plus incidentals never pass $7,200. -/
theorem down_payment_capped (d i : Nat) : s3_03c_downPayment d i ≤ 7_200_00 :=
  Nat.min_le_right _ _

/-- §§ 3.03(a)(3) and 3.03(c) never reimburse prepaid taxes or insurance. -/
theorem no_prepaids (n p : Bool) :
    s3_03c_reimbursable .prepaidTaxes n p = false ∧ s3_03c_reimbursable .prepaidInsurance n p = false := by
  simp [s3_03c_reimbursable, s3_03a3_reimbursable]

/-- § 3.04(c): all or nothing. -/
theorem incentive_all_or_nothing (i : Incentive) (r : Nat) :
    s3_04c_payment i r = 0 ∨ s3_04c_payment i r = 4 * r := by
  unfold s3_04c_payment; split <;> simp

/-- § 3.04(c): moving before possession forfeits the incentive. -/
theorem early_move_forfeits (i : Incentive) (r : Nat) (h : i.movedBeforePossession = true) :
    s3_04c_payment i r = 0 := by
  simp [s3_04c_payment, s3_04a_qualifies, h]

/-- § 3.04(a): vacating on day 31 after formal notice loses it. -/
example : s3_04c_payment { daysToVacate := 31 } 1_000_00 = 0 ∧
    s3_04c_payment { daysToVacate := 30 } 1_000_00 = 4_000_00 := by decide

/-- § 3.04(b): the incentive never reduces other benefits. -/
theorem incentive_adds (i : Incentive) (r o : Nat) : o ≤ s3_04b_total i r o := by
  simp [s3_04b_total]

/-- § 3.04(d): with a computation that rises with rent, the revision never
lowers the supplement. -/
theorem revision_never_lowers (f : Nat → Nat) (hf : ∀ a b, a ≤ b → f a ≤ f b) (o n : Nat) :
    f o ≤ s3_04d_supplement f o n := by
  unfold s3_04d_supplement; split
  · exact hf _ _ (by omega)
  · exact Nat.le_refl _

/-- § 3.05: no move may be required under Last Resort Housing until housing
is provided. -/
theorem last_resort_before_move (w : Bool) :
    s3_05_mayRequireMove (s3_05_lastResort false w) false = false := by
  simp [s3_05_mayRequireMove, s3_05_lastResort]

/-- § 3.05: outside Last Resort Housing the cap is the statutory limit; in it
there is none. -/
theorem last_resort_lifts_cap (l : Nat) :
    s3_05_cap false l = some l ∧ s3_05_cap true l = none := by simp [s3_05_cap]

/-- § 3.05: a County-provided dwelling never without written consent. -/
theorem no_forced_placement (d : Bool) : s3_05_placementOk true false d = false := by
  simp [s3_05_placementOk]

/-- § 3.06: a FEMA buyout dwelling occupied at closing fails whatever the days. -/
theorem fema_vacant_first (n : Nat) : s3_06_ok true false n = false := by simp [s3_06_ok]

/-- § 3.08: no services are owed to one not displaced; a displaced person
asking for transportation gets it. -/
example : s3_08_services false true true = none ∧
    (s3_08_services true false true).map (·.transportation) = some true := by decide

/-- § 4.01 against § 4.03: the same fixed payment has two caps. -/
theorem fixed_payment_caps_conflict : s4_03_fixedCap < s4_01_fixedCap ∧
    s4_01_fixedCap = 40_000_00 ∧ s4_03_fixedCap = 25_000_00 := by decide

/-- § 4.03: every fixed payment is between $1,000 and $25,000. -/
theorem fixed_payment_bounds (b : Nat) :
    1_000_00 ≤ s4_03_fixedPayment b ∧ s4_03_fixedPayment b ≤ 25_000_00 := by
  simp [s4_03_fixedPayment, s4_03_fixedFloor, s4_03_fixedCap, reestablishmentLimit]; omega

/-- § 4.03: a business with no earnings still gets $1,000. -/
example : s4_03_fixedPayment 0 = 1_000_00 := by decide

/-- § 4.01: a nonprofit with $100,000 and $80,000 revenue and $30,000 and
$20,000 administrative costs: base $65,000, paid at the § 4.03 cap. -/
example : s4_01_nonprofitBase 100_000_00 30_000_00 80_000_00 20_000_00 = 65_000_00 ∧
    s4_03_fixedPayment 65_000_00 = 25_000_00 := by decide

/-- § 4.03(a): four other same-business entities disqualify; three do not. -/
example : s4_03a_businessEligible { otherEntities := 3 } = true ∧
    s4_03a_businessEligible { otherEntities := 4 } = false := by decide

/-- § 4.02: a 501-employee business gets no reestablishment payment; any farm
or nonprofit may. -/
theorem big_business_no_reestablishment (a : Nat) : s4_02_payment .business 501 a = 0 := by
  simp [s4_02_payment, s4_02_eligible, isSmallBusiness]

/-- § 4.02(a), § 4.04(c): a loss payment never exceeds the cost of moving. -/
theorem loss_at_most_move (v p m : Nat) :
    s4_02a_directLoss v p m ≤ m ∧ s4_04c_directLoss v p m ≤ m :=
  ⟨Nat.min_le_right _ _, Nat.min_le_right _ _⟩

/-- § 4.02(b): search expenses share the $25,000 reestablishment cap. -/
theorem search_capped (a : Nat) : s4_02b_search a ≤ 25_000_00 := Nat.min_le_right _ _

/-- § 4.04(d): which "Statutory Limit" caps sign search expenses changes the
answer: on a $30,000 claim the reestablishment limit pays $25,000 and the
in-lieu limit $30,000. -/
theorem sign_search_cap_unnamed :
    s4_04d_search reestablishmentLimit 30_000_00 ≠ s4_04d_search inLieuLimit 30_000_00 := by decide

/-- § 4.04: a buried sign qualifies only if tenant-owned. -/
example : s4_04_eligible { buried := true } = false ∧
    s4_04_eligible { buried := true, tenantOwned := true } = true := by decide

/-- § 4.01(b): with one acceptable bid the move is paid on actual cost. -/
example : s4_01b_actualBasis 1 false = true ∧ s4_01b_actualBasis 2 false = false := by decide

/-- § 4.01(b): a negotiated payment above the lowest bid, or approved after the
move began, fails. -/
example : s4_01b_negotiatedOk 5_000_00 [6_000_00, 4_500_00] 1 2 = false ∧
    s4_01b_negotiatedOk 4_500_00 [6_000_00, 4_500_00] 1 2 = true ∧
    s4_01b_negotiatedOk 4_500_00 [6_000_00, 4_500_00] 2 2 = false := by decide

/-- § 4.05(c): month 18 is the last month to claim. -/
example : s4_05c_claimTimely 0 18 = true ∧ s4_05c_claimTimely 0 19 = false := by decide

/-- § 4.05(c): relocation payments never change counted income. -/
theorem not_income (o p : Nat) : s4_05c_countedIncome o p = s4_05c_countedIncome o 0 := rfl

/-- § 4.05(d): a same-purpose payment elsewhere zeroes this one. -/
theorem no_duplicate (a : Nat) : s4_05d_payment true a = 0 := rfl

/-- § 5.01: an involved examiner may never hear the case. -/
theorem involved_examiner_barred (a : Bool) : s5_01_examinerOk a true = false := by
  simp [s5_01_examinerOk]

/-- § 5.02: the literal and the presumed reading of the 60-day rule agree
only on day 60 itself. -/
theorem hearing_request_readings (n r : Nat) :
    (s5_02_requestTimelyLiteral n r = true ∧ s5_02_requestTimely n r = true) ↔ r = n + 60 := by
  simp [s5_02_requestTimelyLiteral, s5_02_requestTimely]; omega

/-- § 5.02: a 21-day hearing with 10 days' notice: notice must go out within
11 days of receiving the request. -/
theorem hearing_notice_by_day_11 (r n h : Nat) (ok : s5_02_hearingOk r n h = true) :
    n ≤ r + 11 := by
  simp [s5_02_hearingOk] at ok; omega

/-- § 5.02: a second continuance is never granted. -/
theorem one_continuance (r o n : Nat) : s5_02_continuanceOk 1 r o n = false := by
  simp [s5_02_continuanceOk]

/-- § 5.04 with § 5.03: an order mailed the day it issues leaves 27 days
after deemed delivery to petition. -/
theorem appeal_window_after_delivery (issued filed : Nat)
    (h : s5_04_petitionTimely issued filed true = true) :
    filed ≤ s5_03_deemedDelivered issued + 27 := by
  simp [s5_04_petitionTimely, s5_03_deemedDelivered] at h ⊢; omega

/-- The longest path from notice of entitlements to the last day to petition
the court, reading § 5.02 as "no later than": 60 + 21 + 30 (one continuance)
+ 21 + 30 = 162 days. -/
theorem longest_path (notice req hearing newHearing order filed : Nat)
    (h1 : s5_02_requestTimely notice req = true)
    (h2 : hearing ≤ req + 21)
    (h3 : s5_02_continuanceOk 0 req hearing newHearing = true)
    (h4 : s5_03_orderTimely newHearing order = true)
    (h5 : s5_04_petitionTimely order filed true = true) :
    filed ≤ notice + 162 := by
  simp [s5_02_requestTimely, s5_02_continuanceOk, s5_03_orderTimely, s5_04_petitionTimely] at *
  omega

/-- § 5.04: "confined to the record" and "may apply ... to present additional
evidence" are both stated. -/
theorem review_record_conflict :
    s5_04_confinedToRecord = true ∧ s5_04_mayApplyForAdditionalEvidence = true := by decide

/-- § 5.04: any listed defect that prejudiced substantial rights forces
reversal or remand; without prejudice, the court may affirm. -/
theorem must_reverse (d : Defects) (h : d.any = true) : s5_04_outcome true d = .reverseOrRemand := by
  simp [s5_04_outcome, h]

example : s5_04_outcome false { arbitrary := true } = .affirmOrPartlyAffirm := by decide

/-- § 5.03: the County pays none of counsel, reporter or interpreter. -/
theorem own_expense (a b c : Nat) : s5_03_countyCost a b c = 0 := rfl

/-! ## Citations -/

/-- County provisions this block encodes. -/
def countyCites : List (Nat × String) :=
  [(50, "Subchapter_52B_-_Relocation_Assistance_Regulations_For_Harris_County,_Texas"),
   (50, "Sec_1.01_Authority,_Relocation_Assistance"),
   (50, "Sec_1.03_Construction"),
   (50, "Sec_1.04_Applicability,_Relocation_Assistance"),
   (50, "Sec_1.05_Eligibility_For_Assistance"),
   (50, "Sec_1.06_Notice"),
   (50, "Part_2_Definitions,_Relocation_Assistance"),
   (50, "Section_3.01_Relocation_Meeting"),
   (50, "Sec_3.02_Moving_Cost_Reimbursement"),
   (50, "Sec_3.02(a)_Actual_Reasonable_Moving_Costs"),
   (50, "Sec_3.02(b)_Fixed_Moving_Cost_Schedule"),
   (50, "Sec_3.03_Replacement_Housing_Payments"),
   (50, "Sec_3.03(a)_Purchase_Supplement"),
   (50, "Sec_3.03(a)_(1)_Price_Differential"),
   (50, "Sec_3.03(a)(2)_Mortgage_Interest_Differential"),
   (50, "Sec_3.03(a)(3)_Incidental_Expenses_For_Replacement_Housing"),
   (50, "Sec_3.03(b)_Rental_Assistance"),
   (50, "Sec_3.03(c)_Down_Payment"),
   (50, "Sec_3.04_Continued_Occupancy_Incentive"),
   (50, "Sec_3.04(a)_-_Eligibility"),
   (50, "Sec_3.04(b)_Purpose"),
   (50, "Sec_3.04(c)_Payment_Amount"),
   (50, "Sec_3.04(d)_-_Process"),
   (50, "Sec_3.05_Last_Resort_Housing"),
   (50, "Sec_3.06_Possession_Of_Dwellings"),
   (50, "Sec_3.07_Fair_Housing"),
   (50, "Sec_3.08_Relocation_Assistance_Services"),
   (50, "Sec_4.01_Moving_Cost_Reimbursement"),
   (50, "Sec_4.01(a)_Professional_Move"),
   (50, "Sec_4.01(b)_Self_-Move"),
   (50, "Sec_4.01(c)_Notification_And_Inspection"),
   (50, "Sec_4.02_Reestablishment_Expenses_For_Replacement_Site"),
   (50, "Sec_4.02(a)_Direct_Losses_Of_Tangible_Personal_Property"),
   (50, "Sec_4.02(b)_Searching_Expenses_For_Replacement_Property"),
   (50, "Sec_4.03_-_Fixed_Payment_In_Lieu_Of_Moving_And_Reestablishment_Costs"),
   (50, "Sec_4.03(a)_Business_Eligibility_For_Fixed_Payment"),
   (50, "Sec_4.03(b)_Farm_Owner_Eligibility_For_Fixed_Payment"),
   (50, "Sec_4.03(c)_Nonprofit_Organization_Eligibility_For_Fixed_Payment"),
   (50, "Sec_4.04_Advertising_Signs"),
   (50, "Sec_4.04(a)_Actual_Costs"),
   (50, "Sec_4.04(b)_Self_-Move"),
   (50, "Sec_4.04(c)_Direct_Loss_Of_Personal_Property"),
   (50, "Sec_4.04(d)_Searching_Expenses"),
   (50, "Sec_4.04(e)_Advance_Written_Notice"),
   (50, "Sec_4.05_Relocation_Assistance_Services"),
   (50, "Sec_4.05(a)_Relocation_Agent"),
   (50, "Sec_4.05(b)_Relocation_Advisory_Assistance"),
   (50, "Sec_4.05(c)_Claim_For_Payment"),
   (50, "Sec_4.05(d)_Duplicate_Payments"),
   (50, "Sec_5.01_Hearing_Examiner"),
   (50, "Sec_5.02_Hearing_Requests"),
   (50, "Sec_5.03_Hearing_Procedure"),
   (50, "Sec_5.04_Appeals_Process"),
   (50, "Appendix_A_Statutory_Limits")]

#guard countyCitesExist countyCites

/-- State law the regulations rest on: Property Code § 21.046 (§ 1.01 and
Appendix A). -/
def cites : List (Code × String) := [(.PR, "21.046")]

#guard citesExist cites

end TxLaw.Harris.Rules.PropertyRelocation
