import TxLaw.Rules.Core
import TxLaw.Rules.Houston.Common
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 17: fair housing

Written from the printed code (Supplement No. 92; Chapter 17 as enacted by
Ord. No. 06-412, effective September 1, 2006), in three passes:

1. **Types** – the protected grounds, calendar days, the facts of a sale or
   rental, prior adjudications.
2. **The text, section by section** – the § 17-11 definitions the rules use
   (covered multi-family dwelling, familial status); the § 17-12 offenses as a
   predicate; the exemptions of §§ 17-21 to 17-24; the deadlines of the
   complaint process (§§ 17-6(c), 17-31 to 17-34, 17-38, 17-39, 17-41, 17-44,
   17-45, 17-51, 17-77); conciliation (§§ 17-35, 17-36); dismissal (§ 17-40);
   civil penalties (§ 17-42) and the criminal fine (§ 17-61); the protection of
   bona fide purchasers (§§ 17-43, 17-71); land-use matters (§ 17-75).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **Civil penalties have a hole.** § 17-42(c)(2) caps the penalty at $10,000
  if the respondent has *no* prior adjudication, $25,000 for "one other ...
  during the five-year period", $50,000 for "two or more ... during the 7 year
  period". A respondent (not the same individual) with one prior adjudicated
  six years ago fits none of the three, and no cap is stated
  (`penalty_gap`). One prior at two years and one at six fits both b. and c.
  (`penalty_overlap`). The words follow 42 U.S.C. § 3612(g)(3); Property Code
  § 301.112(b)(1) drops the "not", which Houston keeps.
* **Two cross-references point to the wrong subsection.** § 17-33(b) excepts
  "as provided by subsection (c)", but (c) is about voluntary cooperation; the
  exception for delay is in (d) and (h) (`investigation_exception_misdirected`).
  § 17-34(b) adds to "the information required in the notice under subsection
  (c) of section 17-31", but § 17-31(c) is the complaint's form; the notice to
  a respondent is § 17-31(g) (`joined_respondent_notice_misdirected`).
* **Receipt or mailing?** § 17-32(a) counts the answer's ten days "after
  receipt of the notice", but § 17-77(c) says time "begin[s] to run at the
  time the required notice ... is ... deposited in a United States postal
  receptacle", adding three days (§ 17-77(b)). Mail that takes five days makes
  the answer due on day 15 or day 13 after mailing (`answer_due_readings`).
* **The bona fide purchaser's two tests.** § 17-43 protects a purchaser
  without "actual notice of the charge"; § 17-71 one without "actual notice of
  the filing of a complaint ... or a civil action". A buyer who knew of the
  complaint but not of the charge is protected by one and not the other
  (`bona_fide_tests_differ`).
* **The 24-month limit is placed differently from state law.** § 17-21(b)
  limits the single-house exemption to "one sale or rental in a 24-month
  period, if" (1) the owner was not the most recent resident, (2) no broker
  was used and (3) no unlawful advertisement. Read literally, using a broker
  lifts the 24-month limit instead of defeating the exemption; Property Code
  § 301.041(a)(1)(B) makes no-broker and no-advertisement conditions of the
  exemption itself (`broker_reading_differs`).
* **"Housing for older persons" is not defined** (§ 17-23), though Property Code
  § 301.043 sets 62 years, or 55 with one such occupant per unit, and the
  federal act does the same; the model takes the state test
  (`CaseLaw.olderPersonsTest`).
* **§ 17-75 forbids the wrong official.** It says that, on a land-use matter,
  "the regional director of Housing and Urban Development Department's Fair
  Housing Division may not issue a charge" — a federal official the city cannot
  bind — and says nothing to stop the city's own administrator, who issues
  charges under § 17-38(e) (`land_use_bar_misses_administrator`). Property Code
  § 301.090 puts the bar on the state commission.
* **The state act is cited by its repealed location.** § 17-11 defines the
  Texas Fair Housing Act as "Article 1f, Vernon's Texas Revised Civil
  Statutes", and § 17-2(b) cites its "Section 2.08(a)"; the act has been
  Property Code chapter 301 since 1993. Recorded in the module docstring only.

Choices, each marked "**A choice:**" where made.

Not modelled: whether a practice was "because of" a protected ground, whether
an accommodation or modification is "reasonable", and "impractical ... because
of the terrain" (Bool inputs); the purposes and offices (§§ 17-1 to 17-5,
17-76, 17-79); temporary relief, subpoenas, appointed counsel (§§ 17-37,
17-72 to 17-74, 17-78); effect on other law (§§ 17-25, 17-80). A reading aid,
not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch17FairHousing

open TxLaw TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The Texas Fair Housing Act sections the chapter mirrors: sale or rental,
exemptions, older persons, land use, relief, the effect of relief and
administrative penalties. -/
def cites : List (Code × String) :=
  [(.PR, "301.021"), (.PR, "301.041"), (.PR, "301.043"), (.PR, "301.090"),
   (.PR, "301.112"), (.PR, "301.153"), (.PR, "301.154")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["17-6", "17-11", "17-12", "17-21", "17-22", "17-23", "17-24", "17-31", "17-32",
   "17-33", "17-34", "17-35", "17-36", "17-38", "17-39", "17-40", "17-41", "17-42",
   "17-43", "17-44", "17-45", "17-51", "17-61", "17-71", "17-75", "17-77"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-- The protected grounds. -/
inductive Ground where
  | race | color | religion | sex | nationalOrigin | familialStatus | disability
  deriving DecidableEq, Repr

/-- § 17-12(a): "because of race, color, sex, religion, familial status,
disability or national origin". -/
def groundsOffense : List Ground :=
  [.race, .color, .sex, .religion, .familialStatus, .disability, .nationalOrigin]

/-- § 17-22(a)(2): a religion may prefer its own "unless membership in the
religion is restricted because of race, color, sex, national origin, familial
status or disability". -/
def groundsReligiousProviso : List Ground :=
  [.race, .color, .sex, .nationalOrigin, .familialStatus, .disability]

/-- § 17-24: appraisers may consider "factors other than race, color, religion,
sex, disability, familial status, or national origin". -/
def groundsAppraisal : List Ground :=
  [.race, .color, .religion, .sex, .disability, .familialStatus, .nationalOrigin]

/-- § 17-31(d)(6): the complaint states "the basis of the discrimination (sex,
religion, color, race, national origin, familial status, or disability)". -/
def groundsComplaint : List Ground :=
  [.sex, .religion, .color, .race, .nationalOrigin, .familialStatus, .disability]

/-- Same day next year: "one year after" (§§ 17-6(c), 17-31(a)). A 29 February
start maps to 1 March. Unlike `Common.plusYears`, which maps 29 February to
28 February. -/
def yearsAfter (n : Nat) (d : Day) : Day := anniversary d n

/-! ## 2. The text -/

/-! ### § 17-11 definitions the rules use -/

/-- § 17-11 "Covered multi-family dwelling means a building consisting of four
or more dwelling units if the building has one or more elevators; and a ground
floor dwelling unit in any other building consisting of four or more dwelling
units." Whether a given unit is covered. -/
def coveredUnit (unitsInBuilding : Nat) (elevator groundFloor : Bool) : Bool :=
  4 ≤ unitsInBuilding && (elevator || groundFloor)

/-- § 17-11 "Familial status": pregnant, or "domiciled with an individual
younger than 18 years of age" as parent, custodian, with written permission,
or in the process of obtaining custody. -/
def familialStatus (pregnant : Bool) (youngestChildAge : Option Nat) (relationOk : Bool) : Bool :=
  pregnant || (match youngestChildAge with | some a => a < 18 && relationOk | none => false)

/-! ### § 17-12: discriminatory housing practices -/

/-- § 17-12(e)(1)a.–c. and (2)a.–c.: whose disability the discrimination is
"because of". -/
inductive DisabilityOf where
  /-- a. "That buyer or renter"; in (e)(2), "That person" -/
  | thatPerson
  /-- b. "A person residing in or intending to reside in the housing
  accommodation" -/
  | resident
  /-- c. "Any person associated with" that buyer, renter or person -/
  | associate
  deriving DecidableEq, Repr

/-- § 17-12(f)(1): the facts of a refusal to permit a modification of existing
premises. -/
structure Modification where
  reasonable : Bool
  /-- "at the expense of a person with a disability" -/
  atDisabledExpense : Bool
  /-- premises "occupied or to be occupied by the person with a disability" -/
  occupiesOrWill : Bool
  /-- "may be necessary to afford the person ... full use of the premises" -/
  mayBeNecessary : Bool
  rental : Bool
  /-- the landlord conditioned permission on the renter's agreeing to restore
  the interior -/
  restorationAsked : Bool
  /-- it is "reasonable to do so" -/
  restorationReasonable : Bool
  renterAgreed : Bool
  deriving DecidableEq, Repr

/-- § 17-12(f)(1): a refusal to permit is forbidden, "except that, in the case
of a rental, the landlord may, where reasonable to do so, condition permission
for modification on the renter's agreeing to restore the interior". -/
def Modification.refusalForbidden (m : Modification) : Bool :=
  m.reasonable && m.atDisabledExpense && m.occupiesOrWill && m.mayBeNecessary &&
  !(m.rental && m.restorationAsked && m.restorationReasonable && !m.renterAgreed)

/-- The conduct § 17-12 describes, one constructor per paragraph group. -/
inductive Conduct where
  /-- (a)(1)–(3) refusal, denial, discriminatory terms in sale or rental -/
  | saleOrRental
  /-- (b)(1)–(3) misrepresenting availability, showing, MLS access -/
  | availabilityOrBrokerage
  /-- (c)(1) blockbusting "for profit" -/
  | blockbusting (forProfit : Bool)
  /-- (c)(2)–(3) discriminatory statements and advertisements -/
  | statementOrAd
  /-- (d) residential real estate-related transactions -/
  | lending (engagedInTransactions : Bool)
  /-- (e)(1)–(2) discrimination in a sale or rental, or in its terms, services
  or facilities, because of a disability of the person, a resident or an
  associate -/
  | disabilityDiscrimination (whose : DisabilityOf)
  /-- (f)(1) refusing to permit a modification -/
  | refuseModification (m : Modification)
  /-- (f)(2) refusing "reasonable accommodations in rules, policies, practices,
  or services when the accommodations may be necessary" for equal opportunity to
  use and enjoy a housing accommodation -/
  | refuseAccommodation (reasonable mayBeNecessary : Bool)
  /-- (f)(3) no building entrance on an accessible route, first occupancy after
  March 13, 1991, "unless it is impractical to do so because of the terrain or
  unusual characteristics of the site" -/
  | designEntrance (firstOccupancyAfter1991 coveredDwelling terrainImpractical : Bool)
  /-- (f)(4) the accessible-design features; the terrain excuse is not repeated -/
  | designFeatures (firstOccupancyAfter1991 coveredDwelling : Bool)
  /-- (g) coercion or interference; (h) retaliation -/
  | interferenceOrRetaliation
  deriving DecidableEq, Repr

/-- § 17-12: an offense, when the conduct is "because of" a listed ground
(a Bool input, `becauseOfGround`). (e)–(f) are disability rules; for (e) the
input is "because of a disability of" the person named. (c)(2)–(3), (f), (g),
(h) need no "because of" beyond what they say. -/
def offense (c : Conduct) (becauseOfGround : Bool) : Bool :=
  match c with
  | .saleOrRental | .availabilityOrBrokerage => becauseOfGround
  | .blockbusting fp => fp
  | .statementOrAd => true
  | .lending engaged => engaged && becauseOfGround
  | .disabilityDiscrimination _ => becauseOfGround
  | .refuseModification m => m.refusalForbidden
  | .refuseAccommodation r necessary => r && necessary
  | .designEntrance after covered terrain => after && covered && !terrain
  | .designFeatures after covered => after && covered
  | .interferenceOrRetaliation => true

/-- § 17-12(f)(3)–(4): "for first occupancy after March 13, 1991". -/
def designRuleApplies (firstOccupancy : Day) : Bool := date 1991 3 13 < firstOccupancy

/-! ### Exemptions: §§ 17-21 to 17-24 -/

/-- The facts of a sale or rental by an owner. -/
structure OwnerDeal where
  singleFamily : Bool
  housesOwned : Nat
  /-- an interest in the proceeds of more than three houses -/
  proceedsInterestOverThree : Bool
  ownerWasMostRecentResident : Bool
  usedBroker : Bool
  unlawfulAd : Bool
  /-- other sales or rentals by the owner in the 24 months -/
  othersIn24Months : Nat

/-- § 17-21(a)(1): the owner does not own more than three houses, nor an
interest in more than three. -/
def ownerSmall (d : OwnerDeal) : Bool := d.singleFamily && d.housesOwned ≤ 3 && !d.proceedsInterestOverThree

/-- § 17-21(b), read literally: the 24-month limit ("one sale or rental in a
24-month period") applies "if" (1) the owner was not the most recent resident,
(2) no broker and (3) no unlawful advertising. -/
def exemptLiteral (d : OwnerDeal) : Bool :=
  ownerSmall d &&
    (if !d.ownerWasMostRecentResident && !d.usedBroker && !d.unlawfulAd
      then d.othersIn24Months = 0 else true)

/-- § 17-21(b), read as Property Code § 301.041: no broker and no unlawful
advertising are conditions of the exemption, and the 24-month limit applies
when the owner was not the most recent resident. -/
def exemptStateReading (d : OwnerDeal) : Bool :=
  ownerSmall d && !d.usedBroker && !d.unlawfulAd &&
    (if !d.ownerWasMostRecentResident then d.othersIn24Months = 0 else true)

/-- § 17-21(a)(2): rooms or units in a dwelling for "no more than four families
living independently", if the owner "maintains and occupies one of the living
quarters". -/
def smallOwnerOccupied (families : Nat) (ownerOccupies : Bool) : Bool :=
  families ≤ 4 && ownerOccupies

/-- § 17-22(a): a religious organization may limit noncommercial dwellings to,
or prefer, persons of the same religion, unless membership is restricted on a
§ 17-22(a)(2) ground; (b) a private club may prefer its members for
noncommercial lodging. **A choice:** the "unless" proviso is printed in (a)(2)
(preference) but is applied to (a)(1) (limiting) as well, as in 42 U.S.C.
§ 3607(a). -/
def religiousExempt (commercial membershipRestrictedOnGround : Bool) : Bool :=
  !commercial && !membershipRestrictedOnGround

/-- § 17-22(b): "a private club not open to the public that, as an incident to
its primary purpose, provides lodging that it owns or operates for other than a
commercial purpose". -/
def clubExempt (openToPublic commercial incidentalToPrimaryPurpose : Bool) : Bool :=
  !openToPublic && incidentalToPrimaryPurpose && !commercial

/-- § 17-23: "The provisions of this chapter relating to familial status do not
apply to housing for older persons." Not defined in the chapter. **A choice:**
the test of Property Code § 301.043: a state or federal elderly program, all
occupants 62 or older, or at least one occupant 55 or older in each unit. -/
def olderPersonsHousing (program : Bool) (youngestOccupant : Nat) (every55Unit : Bool) : Bool :=
  program || 62 ≤ youngestOccupant || every55Unit

/-- §§ 17-12, 17-23: the exemption removes only familial-status claims. -/
def familialClaimSurvives (g : Ground) (olderHousing : Bool) : Bool :=
  !(g == .familialStatus && olderHousing)

/-! ### Deadlines -/

/-- §§ 17-6(c), 17-31(a): a complaint "not later than one year after an
alleged discriminatory housing practice has occurred or terminated". -/
def complaintTimely (occurredOrEnded filed : Day) : Bool := filed ≤ yearsAfter 1 occurredOrEnded

/-- § 17-31(f)–(g): within ten days of filing, notice to the complainant and
service on each respondent. -/
def noticeDays : Nat := 10

/-- § 17-32(a): the answer "Not later than the tenth day after receipt of the
notice". From the day the notice arrives. -/
def answerDueFromReceipt (received : Day) : Day := received.plus 10

/-- § 17-77(b)–(c): by mail, time begins "at the time ... deposited in a United
States postal receptacle", and "three days will be added". -/
def answerDueFromMailing (deposited : Day) : Day := deposited.plus (10 + 3)

/-- § 17-33(b): start "within 30 days", complete "within 100 days", dispose of
all proceedings "not later than one year after the date the complaint is
filed". -/
def investigationStartBy (filed : Day) : Day := filed.plus 30
def investigationCompleteBy (filed : Day) : Day := filed.plus 100
def proceedingsDisposedBy (filed : Day) : Day := yearsAfter 1 filed

/-- § 17-34: an added respondent is served "Within ten days after the ...
determination", and may answer "within 10 days after receipt". -/
def addedRespondentServedBy (determined : Day) : Day := determined.plus 10

/-- § 17-38(b): the panel decides "not later than the one hundredth day after
the date a complaint is filed" unless impracticable or a conciliation
agreement is approved. -/
def causeDeterminationBy (filed : Day) : Option Day → Bool → Bool → Bool
  | some decided, impracticable, conciliated => decided ≤ filed.plus 100 || impracticable || conciliated
  | none, impracticable, conciliated => impracticable || conciliated

/-- § 17-38(d): a city attorney's statement of no reasonable cause makes the
panel "automatically determine that no reasonable cause exists". -/
def panelFindsCause (panelVote cityAttorneyNoCause : Bool) : Bool :=
  panelVote && !cityAttorneyNoCause

/-- § 17-39(b): the charge goes out "Not later than the 20th day after" it
issues. § 17-41(b): the election "not later than the twentieth day after the
date of receipt of the charge" (or, for the administrator, of issuance). -/
def chargeSentBy (issued : Day) : Day := issued.plus 20
def electionBy (receivedOrIssued : Day) : Day := receivedOrIssued.plus 20

/-- The longest a respondent can wait to elect a judicial determination after
the charge issues, by the deadlines alone: 20 days to send, 20 to elect. -/
def latestElection (issued : Day) : Day := electionBy (chargeSentBy issued)

/-- § 17-44: copies to a licensing agency "not later than the thirtieth day
after the date of the issuance of the order". -/
def licensingNoticeBy (order : Day) : Day := order.plus 30

/-- § 17-45: an order "within the preceding five years" goes to the Texas
Workforce Commission and the Attorney General. The days of the earlier order and
of the new one; calendar years (§ 1-2), counted as `yearsAfter` does. **A
choice:** an order exactly five years earlier is within them
(`CaseLaw.anniversaryInPeriod`). -/
def priorOrderReported (earlier now : Day) : Bool := decide (now ≤ yearsAfter 5 earlier)

/- Five years from 1 March 2027 take in 29 February 2028. -/
example : priorOrderReported (date 2027 3 1) (date 2032 3 1) = true ∧
    priorOrderReported (date 2027 3 1) (date 2032 3 2) = false := by decide

/-- § 17-51(a): a private suit "not later than two years after the occurrence
or termination ... or after the breach of a conciliation agreement ...
whichever occurs last". -/
def privateSuitTimely (practiceEnded : Day) (breach : Option Day) (filed : Day) : Bool :=
  let start := match breach with
    | some b => if practiceEnded.n ≤ b.n then b else practiceEnded
    | none => practiceEnded
  filed ≤ yearsAfter 2 start

/-- § 17-51(c): no private suit on a charged practice once there is a
conciliation agreement with the aggrieved person's consent, or the city
attorney has sued. -/
def privateSuitBarred (charged conciliatedWithConsent cityAttorneySued : Bool) : Bool :=
  charged && (conciliatedWithConsent || cityAttorneySued)

/-! ### Conciliation: §§ 17-35, 17-36 -/

/-- § 17-35(c): after a conciliation agreement, no prosecution or charge for
the practice it names "unless the fair housing administrator determines that
the agreement has been violated and notifies the city attorney in writing". -/
def mayProsecuteAfterConciliation (agreement violationFoundAndNoticed : Bool) : Bool :=
  !agreement || violationFoundAndNoticed

/-- § 17-35(j): conciliation ends when a trial in the aggrieved person's own
suit begins, unless the court asks for help. -/
def mustStopConciliating (trialBegun courtAsks : Bool) : Bool := trialBegun && !courtAsks

/-- § 17-36(a)–(b): violating an executed agreement is an offense; that the
respondent did not commit the original practice is "no defense". -/
def conciliationOffense (executed violated _didNotCommitOriginal : Bool) : Bool :=
  executed && violated

/-! ### Dismissal: § 17-40 -/

/-- § 17-40(a): grounds for dismissal before referral. -/
def mayDismiss (untimely outsideCity notAViolation refusesToCooperate cannotBeFound : Bool) : Bool :=
  untimely || outsideCity || notAViolation || refusesToCooperate || cannotBeFound

/-! ### Civil penalties: § 17-42(c)(2) -/

/-- A prior adjudicated practice: the day of the adjudication, and whether
committed by the same individual (§ 17-42(c)(2)d.). -/
structure Prior where
  adjudged : Day
  sameIndividual : Bool
  deriving DecidableEq, Repr

/-- § 17-42(c)(2): every cap whose terms the respondent meets.
a. "$10,000.00 if the respondent has not been adjudged ... to have committed a
prior discriminatory housing practice"; b. "$25,000.00 if ... one other ...
during the five-year period"; c. "$50,000.00 if ... two or more ... during
the 7 year period"; d. for the same individual, b. and c. apply "without
regard to the period of time". **A choice:** "one other" in b. means at
least one. The periods are calendar years (§ 1-2) "ending on the date of the
filing of the charge", `filed`, counted as `yearsAfter` does. **A choice:** an
adjudication exactly five or seven years before the filing is inside the period
(`CaseLaw.anniversaryInPeriod`). -/
def penaltyCaps (priors : List Prior) (filed : Day) : List Cents :=
  let in5 := (priors.filter fun p =>
    decide (filed ≤ yearsAfter 5 p.adjudged) || p.sameIndividual).length
  let in7 := (priors.filter fun p =>
    decide (filed ≤ yearsAfter 7 p.adjudged) || p.sameIndividual).length
  (if priors.isEmpty then [dollars 10_000] else []) ++
  (if 1 ≤ in5 then [dollars 25_000] else []) ++
  (if 2 ≤ in7 then [dollars 50_000] else [])

/-- § 17-61: "a fine of not less than $250.00 nor more than $500.00", for "each
day or part of a day". -/
def criminalFineRange : Cents × Cents := (dollars 250, dollars 500)

def criminalMaxTotal (daysOrParts : Nat) : Cents := perDay criminalFineRange.2 daysOrParts

/-! ### Bona fide purchasers: §§ 17-43, 17-71 -/

/-- § 17-43: an order does not affect a deal consummated before it that
"Involved a bona fide purchaser, encumbrancer, or tenant who did not have actual
notice of the charge". -/
def protected43 (consummatedBefore bonaFide knewOfCharge _knewOfComplaint : Bool) : Bool :=
  consummatedBefore && bonaFide && !knewOfCharge

/-- § 17-71: relief does not affect such a deal with a purchaser "who did not
have actual notice of the filing of a complaint ... or a civil action". -/
def protected71 (consummatedBefore bonaFide _knewOfCharge knewOfComplaintOrSuit : Bool) : Bool :=
  consummatedBefore && bonaFide && !knewOfComplaintOrSuit

/-! ### Land use: § 17-75 -/

/-- Who may issue a charge. -/
inductive Official where
  | cityAdministrator | hudRegionalDirector
  deriving DecidableEq, Repr

/-- § 17-75, as written: on a land-use matter "the regional director of Housing
and Urban Development Department's Fair Housing Division may not issue a
charge". -/
def mayChargeLandUse : Official → Bool
  | .hudRegionalDirector => false
  | .cityAdministrator => true

/-! ### Cross-references -/

/-- The subjects of § 17-31's subsections. -/
inductive Topic where
  | filing | referrals | formAndOath | contents | amendment | noticeToComplainant
  | noticeToRespondent | cooperation | delayNotice | other
  deriving DecidableEq, Repr

def topic17_31 : Char → Topic
  | 'a' => .filing | 'b' => .referrals | 'c' => .formAndOath | 'd' => .contents
  | 'e' => .amendment | 'f' => .noticeToComplainant | 'g' => .noticeToRespondent
  | _ => .other

def topic17_33 : Char → Topic
  | 'c' => .cooperation | 'd' => .delayNotice | 'h' => .delayNotice
  | _ => .other

/-! ## 3. Statements and proofs -/

/-! ### Grounds -/

/-- The offense, appraisal and complaint lists name the same seven grounds;
the religious proviso leaves out only religion. -/
theorem grounds_agree :
    (groundsOffense.all fun g => groundsAppraisal.contains g && groundsComplaint.contains g) = true ∧
    groundsOffense.length = 7 ∧ groundsAppraisal.length = 7 ∧ groundsComplaint.length = 7 ∧
    groundsOffense.filter (fun g => !groundsReligiousProviso.contains g) = [.religion] := by
  decide

/-! ### Definitions -/

/-- A ground-floor unit in a walk-up fourplex is covered; a second-floor one is
not; every unit of an elevator fourplex is; nothing in a triplex is. -/
example : coveredUnit 4 false true = true ∧ coveredUnit 4 false false = false ∧
    coveredUnit 4 true false = true ∧ coveredUnit 3 true true = false := by decide

/-- A parent living with a 17-year-old has familial status; with an
18-year-old only, not. -/
example : familialStatus false (some 17) true = true ∧ familialStatus false (some 18) true = false := by
  decide

/-! ### Offenses -/

/-- Building first occupied on March 13, 1991 is outside the design rules; the
next day it is inside. -/
example : designRuleApplies (date 1991 3 13) = false ∧ designRuleApplies (date 1991 3 14) = true := by
  decide

/-- The terrain excuse of (f)(3) does not reach the (f)(4) design features. -/
theorem terrain_excuses_entrance_only :
    offense (.designEntrance true true true) false = false ∧
    offense (.designFeatures true true) false = true := by decide

/-- Blockbusting not for profit is not this offense. -/
example : offense (.blockbusting false) true = false := by decide

/-- Surcharging a renter because the intended roommate has a disability is the
(e) offense. -/
example : offense (.disabilityDiscrimination .resident) true = true := by decide

/-- Refusing to permit a tenant-paid widening is the (f)(1) offense; refusing
one the landlord is asked to pay for is not, nor is refusing a renter who will
not agree to a reasonable restoration condition. -/
example :
    let m : Modification := ⟨true, true, true, true, true, false, false, false⟩
    offense (.refuseModification m) false = true ∧
    offense (.refuseModification { m with atDisabledExpense := false }) false = false ∧
    offense (.refuseModification
      { m with restorationAsked := true, restorationReasonable := true }) false = false := by
  decide

/-! ### Exemptions -/

/-- A members-only, noncommercial club whose lodging is its primary purpose is
not exempt; one that lodges members incidentally is. -/
example : clubExempt false false false = false ∧ clubExempt false false true = true := by decide

/-- An owner of three houses who was not the last resident, sells through a
broker, and sold another house last year: exempt on the literal reading (the
broker lifts the 24-month limit), not on the state-law reading. -/
theorem broker_reading_differs :
    let d : OwnerDeal := ⟨true, 3, false, false, true, false, 1⟩
    exemptLiteral d = true ∧ exemptStateReading d = false := by decide

/-- The two readings agree whenever no broker or unlawful ad is used. -/
theorem readings_agree_without_broker (d : OwnerDeal) (hb : d.usedBroker = false)
    (ha : d.unlawfulAd = false) : exemptLiteral d = exemptStateReading d := by
  simp [exemptLiteral, exemptStateReading, hb, ha]

/-- The state reading never exempts more than the literal one. -/
theorem state_reading_narrower (d : OwnerDeal) (h : exemptStateReading d = true) :
    exemptLiteral d = true := by
  revert h
  unfold exemptStateReading exemptLiteral
  cases d.usedBroker <;> cases d.unlawfulAd <;> cases d.ownerWasMostRecentResident <;> simp

/-- A four-house owner is never exempt under § 17-21(a)(1). -/
example : exemptLiteral ⟨true, 4, false, true, false, false, 0⟩ = false := by decide

/-- A five-family house is outside § 17-21(a)(2) even if the owner lives there. -/
example : smallOwnerOccupied 5 true = false ∧ smallOwnerOccupied 4 true = true := by decide

/-- § 17-23 takes away familial-status claims only; a race claim survives in
housing for older persons. -/
theorem older_housing_only_familial :
    familialClaimSurvives .familialStatus true = false ∧
    (∀ g, g ≠ .familialStatus → familialClaimSurvives g true = true) := by
  refine ⟨by decide, ?_⟩
  intro g h; cases g <;> simp_all [familialClaimSurvives]

/-- A building whose youngest occupant is 61 and with no 55-or-older occupant
in some unit is not housing for older persons on the state test. -/
example : olderPersonsHousing false 61 false = false ∧ olderPersonsHousing false 62 false = true := by
  decide

/-! ### Deadlines -/

/-- A practice ending June 1, 2025 may be complained of through June 1, 2026. -/
example : complaintTimely (date 2025 6 1) (date 2026 6 1) = true ∧
    complaintTimely (date 2025 6 1) (date 2026 6 2) = false := by decide

/-- Notice mailed March 2 and received March 7: the answer is due March 17
counting from receipt (§ 17-32(a)), March 15 counting from mailing with three
days added (§ 17-77(b)–(c)). -/
theorem answer_due_readings :
    answerDueFromReceipt (date 2026 3 7) = date 2026 3 17 ∧
    answerDueFromMailing (date 2026 3 2) = date 2026 3 15 := by decide

/-- The two readings agree only when the mail takes exactly three days. -/
theorem answer_readings_agree_iff (mailed : Day) (transit : Nat) :
    answerDueFromReceipt (mailed.plus transit) = answerDueFromMailing mailed ↔ transit = 3 := by
  simp only [answerDueFromReceipt, answerDueFromMailing, Day.plus, LawCore.Day.mk.injEq]; omega

/-- "One year after" a day is at least 365 days later. -/
theorem yearAfter_at_least_365 (d : Day) : d.n + 365 ≤ (yearsAfter 1 d).n := by
  obtain ⟨-, hn, e⟩ := Date.ofDay_spec d
  have h : yearsAfter 1 d =
      Date.toDay ⟨(Date.ofDay d).year + 1, (Date.ofDay d).month, (Date.ofDay d).day⟩ := rfl
  have e' := congrArg LawCore.Day.n e
  rw [Date.toDay_n] at e'
  rw [h, Date.toDay_n]
  simp only [Date.numbered] at hn
  dsimp only
  split at e'
  · have := Date.marchFirst_mono
      (show (Date.ofDay d).year - 1 < (Date.ofDay d).year + 1 - 1 by omega)
    simp only [*, ite_true]; omega
  · have := Date.marchFirst_mono (show (Date.ofDay d).year < (Date.ofDay d).year + 1 by omega)
    simp only [*, ite_false]; omega

/-- The investigation's milestones are in order: start, complete, dispose. -/
theorem investigation_order (filed : Day) :
    (investigationStartBy filed).n < (investigationCompleteBy filed).n ∧
    (investigationCompleteBy filed).n = (filed.plus 100).n ∧
    (investigationCompleteBy filed).n < (proceedingsDisposedBy filed).n := by
  have := yearAfter_at_least_365 filed
  simp only [investigationStartBy, investigationCompleteBy, proceedingsDisposedBy, Day.plus,
    true_and]
  omega

/-- For a complaint filed January 15, 2026: start by February 14, complete by
April 25, dispose of everything by January 15, 2027. -/
example : investigationStartBy (date 2026 1 15) = date 2026 2 14 ∧
    investigationCompleteBy (date 2026 1 15) = date 2026 4 25 ∧
    proceedingsDisposedBy (date 2026 1 15) = date 2027 1 15 := by decide

/-- The reasonable-cause deadline (§ 17-38(b)) and the investigation's
completion deadline (§ 17-33(b)) fall on the same day. -/
theorem cause_and_completion_same_day (filed : Day) (decided : Day) :
    causeDeterminationBy filed (some decided) false false =
      decide (decided ≤ investigationCompleteBy filed) := by
  simp only [causeDeterminationBy, investigationCompleteBy, Bool.or_false]
  exact decide_eq_decide.mpr Iff.rfl

/-- A city attorney's no-cause statement always defeats the panel. -/
theorem no_cause_statement_controls (v : Bool) : panelFindsCause v true = false := by
  simp [panelFindsCause]

/-- A respondent served in person on the 20th day may have up to 40 days after
the charge issues to elect; served by mail, § 17-77(b) adds three days, so 43. -/
example : latestElection (date 2026 5 1) = date 2026 6 10 ∧
    (latestElection (date 2026 5 1)).plus 3 = date 2026 6 13 := by decide

/-- § 17-51: the later of the practice and the breach starts the two years. -/
example : privateSuitTimely (date 2024 1 1) (some (date 2025 1 1)) (date 2026 12 31) = true ∧
    privateSuitTimely (date 2024 1 1) none (date 2026 12 31) = false := by decide

/-- A conciliated, charged practice cannot be sued on privately. -/
example : privateSuitBarred true true false = true := by decide

/-! ### Conciliation -/

/-- After an agreement, prosecution is possible only on a noticed violation. -/
example : mayProsecuteAfterConciliation true false = false ∧
    mayProsecuteAfterConciliation true true = true := by decide

/-- § 17-36(b): innocence of the original practice changes nothing. -/
theorem innocence_no_defense (e v : Bool) :
    conciliationOffense e v true = conciliationOffense e v false := rfl

/-! ### Penalties -/

/-- No priors: $10,000. One prior four years back: $25,000. Two in seven years:
both $25,000 and $50,000 terms are met. -/
example : penaltyCaps [] (date 2030 1 1) = [dollars 10_000] := by decide
example : penaltyCaps [⟨date 2026 1 1, false⟩] (date 2030 1 1) = [dollars 25_000] := by decide
/- Five years from 1 March 2027 take in 29 February 2028. -/
example : penaltyCaps [⟨date 2027 3 1, false⟩] (date 2032 3 1) = [dollars 25_000] ∧
    penaltyCaps [⟨date 2027 3 1, false⟩] (date 2032 3 2) = [] := by decide

/-- A prior six years back by a different individual fits none of a., b., c.:
no cap is stated. -/
theorem penalty_gap : penaltyCaps [⟨date 2024 1 1, false⟩] (date 2030 1 1) = [] := by decide

/-- A prior two years back and one six years back meet both b. and c. -/
theorem penalty_overlap :
    penaltyCaps [⟨date 2028 1 1, false⟩, ⟨date 2024 1 1, false⟩] (date 2030 1 1)
      = [dollars 25_000, dollars 50_000] := by decide

/-- The same individual: d. lifts the time limits, so a twenty-year-old prior
counts. -/
example : penaltyCaps [⟨date 2010 1 1, true⟩] (date 2030 1 1) = [dollars 25_000] := by decide

/-- With no priors, exactly one cap applies. -/
theorem first_offense_one_cap (filed : Day) : (penaltyCaps [] filed).length = 1 := rfl

/-- § 17-61's highest fine is the Class C maximum, so the general § 6.02(f)
rule on mental states is not engaged; three days, up to $1,500. -/
theorem criminal_fine_class_c :
    criminalFineRange.2 = dollars (maxFine .classC) ∧ criminalMaxTotal 3 = dollars 1_500 := by decide

/-! ### Bona fide purchasers -/

/-- A buyer who knew of the complaint but not of the charge. -/
theorem bona_fide_tests_differ :
    protected43 true true false true = true ∧ protected71 true true false true = false := by decide

/-! ### Land use and cross-references -/

/-- § 17-75 bars the federal official and leaves the city administrator free. -/
theorem land_use_bar_misses_administrator :
    mayChargeLandUse .hudRegionalDirector = false ∧ mayChargeLandUse .cityAdministrator = true := by
  decide

/-- § 17-33(b)'s "subsection (c)" is about cooperation, not delay. -/
theorem investigation_exception_misdirected :
    topic17_33 'c' = .cooperation ∧ topic17_33 'c' ≠ .delayNotice ∧ topic17_33 'd' = .delayNotice := by
  decide

/-- § 17-34(b)'s "subsection (c) of section 17-31" is the complaint's form; the
notice to a respondent is (g). -/
theorem joined_respondent_notice_misdirected :
    topic17_31 'c' = .formAndOath ∧ topic17_31 'g' = .noticeToRespondent := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def penaltyGap : OpenQuestion where
  sections := [(.PR, "301.112")]
  question := "Houston Code § 17-42(c)(2): what civil penalty caps apply to a respondent \
    whose only prior adjudication is more than five years before the charge (and who is \
    not the same individual)?"
  assumed := "None of a.–c. is met (`penalty_gap`); the file states no cap."

def olderPersonsTest : OpenQuestion where
  sections := [(.PR, "301.043")]
  question := "Houston Code § 17-23: what is 'housing for older persons', which the \
    chapter does not define?"
  assumed := "The Property Code § 301.043 test (`olderPersonsHousing`)."

def twentyFourMonthReading : OpenQuestion where
  sections := [(.PR, "301.041")]
  question := "Houston Code § 17-21(b): are 'no broker' and 'no unlawful advertisement' \
    conditions of the single-house exemption, as in Property Code § 301.041, or only \
    conditions of the 24-month limit?"
  assumed := "Both readings are modelled (`exemptLiteral`, `exemptStateReading`)."

def mailedNoticeClock : OpenQuestion where
  sections := [(.PR, "301.082")]
  question := "Houston Code §§ 17-32(a), 17-77(c): does a respondent's ten days to answer \
    a mailed notice run from receipt or from deposit in the mail plus three days?"
  assumed := "Both are modelled (`answerDueFromReceipt`, `answerDueFromMailing`)."

theorem penaltyGap_settled : Settled penaltyGap := sorry
theorem olderPersonsTest_settled : Settled olderPersonsTest := sorry
theorem twentyFourMonthReading_settled : Settled twentyFourMonthReading := sorry
theorem mailedNoticeClock_settled : Settled mailedNoticeClock := sorry

def anniversaryInPeriod : OpenQuestion where
  sections := [(.PR, "301.112")]
  question := "Houston Code §§ 17-42(c)(2), 17-45: is a day exactly five (or seven) years \
    earlier inside 'the five-year period ending on the date of the filing', 'the 7 year \
    period' and 'the preceding five years'?"
  assumed := "Yes (`penaltyCaps`, `priorOrderReported`)."

theorem anniversaryInPeriod_settled : Settled anniversaryInPeriod := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch17FairHousing
