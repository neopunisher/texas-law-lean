import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 28, Subchapter 28F (part 2): Class 2 SOB permits, venues, massage parlors

The second half of the county's Regulations for Sexually Oriented Businesses
(Order of 8-6-1996, revised 10-23-2018): the Class 2 (individual) SOB permit
(§§ 3.1–3.8), the rules for each kind of venue — Adult Motels (§ 4), Adult
Cabarets (§ 5), Adult Cabaret Entertainers (§ 6), Adult Bookstores, Theaters
and Arcades (§ 7) — and the outright ban on Massage Parlors (§ 8). The first
half (authority, definitions, Class 1 permits, §§ 1–2) is
`TxLaw.Harris.Rules.BusinessSOB`; the § 1.4 definitions used here are restated
locally and say so. Written from `data/derived/harris/text.jsonl` in the
three passes of `TxLaw.Rules.Theft`: types, the text clause by clause,
statements and proofs.

Units: money in cents, periods in days, times of day in minutes after
midnight, distances in inches.

Findings stated as theorems rather than settled silently:
* § 3.3(b) makes revocation mandatory for *every* ground in § 3.3(a), so the
  "or suspended" of § 3.3(a), the suspension powers of § 3.4(g), and the
  "may be grounds for ... suspension" of §§ 6.2–6.3 can never be reached by a
  finding under § 3.3 (`class2_suspension_unreachable`,
  `entertainer_suspension_conflict`).
* A § 3.3(c) revocation becomes final on the seventh day after mailing, while
  § 3.4(b) allows thirty days to ask for a hearing (`final_before_appeal_window`).
* § 3.4(e) says what happens to an absent appellant's denial or revocation, not
  to a suspension (`absence_silent_on_suspension`).
* § 3.4(h) calls the hearing examiner's decision "final", yet § 3.5(a) lets the
  losing party appeal to district court.
* § 3.5(c) lets a person who won before the hearing examiner work pending the
  district court appeal; §§ 3.5(d)–(e) say no one may work pending an appeal
  "for denial" or "for revocation" (`court_appeal_work_conflict`).
* § 3.2(a)(7) denies a Class 2 permit to anyone merely *sued* under Civil
  Practice and Remedies Code ch. 125 in five years; the Class 1 ground in
  § 2.2 needs a judgment against a business the applicant operated.
* § 3.1(e)(3) asks for a certification about "Subsection 2.2(a)(2)" (the
  Class 1 offense list) rather than § 3.2(a)(2); the two lists read the same,
  so nothing turns on it (noted, not modelled).
* § 7.3 requires a Class 2 permit to work at "an Adult Bookstore or an Adult
  Arcade" but names an Adult Theater's Class 1 permit in its sanction; § 3.1(a)
  still reaches theater workers (`theater_worker_gap_closed_by_3_1`).
* § 7.5 (viewing booths) covers bookstores and arcades only, not theaters
  (`booth_rules_skip_theaters`).
* §§ 6.3 and 6.4 sanction "an Adult Entertainer's" permit, a term defined
  nowhere; read here as Adult Cabaret Entertainer.
* Numbering: § 4 has no § 4.3; § 5 has two § 5.2s; the source anchor for § 4.6
  is doubled ("Sec_Sec_4.6").

Choices the text leaves open: "years" in § 3.2(a)(2) are counted as 365 days
(`yearDays`); "between the hours of 2:00 a.m. and 10:00 a.m." is read as
[2:00, 10:00); "within six feet" as strictly less than 72 inches; "one
calendar year" of § 4.5 as 365 days. Fee amounts are not in the text (§ 3.1(d)
says only that the Administrator provides a schedule based on cost) and are a
parameter.

Not modelled: §§ 8.1, 9.1, 9.2 (authority and purpose, severability,
cumulative effect; recorded as narrative). A reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BusinessSOBVenues

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The kinds of SOB with their own section (§§ 4–7). `otherSOB` is any other
Sexually Oriented Business in the § 1.4 sense. -/
inductive Venue where
  | adultMotel | adultCabaret | adultBookstore | adultTheater | adultArcade | otherSOB
  deriving DecidableEq, Repr

/-- Actions the SOB Permit Administrator takes on a Class 2 permit. -/
inductive Action where
  | deny | revoke | suspend
  deriving DecidableEq, Repr

/-- What a violation does to a permit, as each subsection states it. -/
inductive PermitEffect where
  /-- The subsection says nothing about the permit. -/
  | none
  /-- "may be grounds for denial, revocation, or suspension" -/
  | mayDenyRevokeSuspend
  /-- "shall result in mandatory denial or revocation" -/
  | mandatoryDenyRevoke
  deriving DecidableEq, Repr

/-- Whose permit a sanction reaches. -/
inductive PermitClass where
  | class1Venue | class2Person | noPermit
  deriving DecidableEq, Repr

/-- The sanction clause attached to a subsection: the Class A misdemeanor of
Loc. Gov't Code § 243.010(b) (or § 234.105 for § 8.4), the injunction suit of
§ 243.010(a) (§ 234.103), and the permit consequence. -/
structure Sanction where
  classAMisdemeanor : Bool
  injunction : Bool
  effect : PermitEffect
  whosePermit : PermitClass
  deriving DecidableEq, Repr

/-- The offense groups of § 3.2(a)(2) (A)–(L). -/
inductive OffenseGroup where
  /-- Penal Code ch. 43 prostitution, obscenity and child pornography offenses. -/
  | pc43
  | pc20
  | pc21
  /-- Sexual assault or aggravated sexual assault, Penal Code ch. 22. -/
  | pc22Sexual
  /-- Incest, solicitation of a child, harboring a runaway, Penal Code ch. 25. -/
  | pc25
  /-- Gambling offenses, Penal Code ch. 47. -/
  | pc47
  /-- Forgery, credit card abuse, commercial bribery, Penal Code ch. 32. -/
  | pc32
  /-- Health & Safety Code ch. 481 subch. D. -/
  | hs481D
  | pc34
  /-- Local Government Code ch. 352 subch. B. -/
  | lg352B
  /-- Occupations Code ch. 455. -/
  | oc455
  /-- Attempt, conspiracy or solicitation of the above, or an equivalent
  out-of-state or federal offense. -/
  | inchoateOrForeign
  /-- Any offense not on the list. -/
  | unlisted
  deriving DecidableEq, Repr

/-- One offense history entry for § 3.2(a)(2). Days are day numbers; `0`
where there is no conviction or confinement. -/
structure Prior where
  group : OffenseGroup
  felony : Bool
  /-- "currently charged with" -/
  currentlyCharged : Bool := false
  violationDay : Nat
  convictionDay : Nat := 0
  releaseDay : Nat := 0
  deriving DecidableEq, Repr

/-- The four documents of § 3.1(e)(1)–(4). -/
structure Documents where
  photoId : Bool
  socialSecurityCard : Bool
  /-- Certification of no § 2.2(a)(2) offense. -/
  certification : Bool
  mailingAndEmail : Bool
  deriving DecidableEq, Repr

/-- A Class 2 SOB permit application and what § 3.2(a) asks about it. -/
structure Application where
  /-- § 3.1(d)(1): on the Administrator's form. -/
  onForm : Bool := true
  /-- § 3.1(d)(2): in person. -/
  inPerson : Bool := true
  /-- § 3.1(d)(3): the Applicant is a SOB Owner and/or Employee. -/
  ownerOrEmployee : Bool := true
  docs : Documents
  applicantAge : Nat
  filedDay : Nat
  priors : List Prior := []
  /-- § 3.2(a)(1) -/
  regulationViolation : Bool := false
  /-- § 3.2(a)(3) -/
  misleading : Bool := false
  /-- § 3.2(a)(5): day of a Class 1 or Class 2 denial, if any. -/
  lastDenialDay : Option Nat := none
  /-- § 3.2(a)(6): day of a Class 1 or Class 2 revocation, if any. -/
  lastRevocationDay : Option Nat := none
  /-- § 3.2(a)(7): day the Applicant was sued under CPRC ch. 125, if ever. -/
  suedCh125Day : Option Nat := none
  /-- § 3.2(a)(8) -/
  feePaid : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 3.1: application and the duty to hold a Class 2 permit -/

/-- § 3.1(a): unlawful to engage in a § 1.4(n)(1)–(11) (SOB Employee) or
§ 1.4(o)(1)–(11) (SOB Owner) activity at a SOB in Harris County without a
Class 2 permit, "regardless of whether that SOB has been issued a Class 1 SOB
Permit". -/
def violates3_1a (doesOwnerOrEmployeeActivity hasClass2 : Bool) : Bool :=
  doesOwnerOrEmployeeActivity && !hasClass2

/-- § 3.1(d)(4): fees are the Administrator's schedule, "based on the cost of
processing the applications and investigating the applicants" (Loc. Gov't
Code § 243.009). The amounts are not in the text. -/
structure FeeSchedule where
  /-- Class 2 application (and, by § 3.7, renewal) fee, in cents. -/
  class2Fee : Nat
  deriving DecidableEq, Repr

/-- § 3.1(e)(1)–(4): all four documents. -/
def docsComplete (d : Documents) : Bool :=
  d.photoId && d.socialSecurityCard && d.certification && d.mailingAndEmail

/-- § 3.1(d)–(e): a complete application. -/
def complete (a : Application) : Bool :=
  a.onForm && a.inPerson && a.ownerOrEmployee && docsComplete a.docs

/-- § 3.1(d)(5), (f): an incomplete application, or a missing (e) document,
"will result in denial ... and forfeiture of the application fee". Returns
(denied, fee refunded in cents). -/
def incompleteOutcome (fs : FeeSchedule) (a : Application) : Bool × Nat :=
  if complete a then (false, fs.class2Fee) else (true, 0)

/-- § 3.1(g): no work "during the pendency of their application"; work only
once the application is approved and the permit issued. -/
def mayWork3_1g (approved issued : Bool) : Bool := approved && issued

/-- § 3.1(h): a Class 2 permit "is not transferable, assignable, or
divisible"; attempting to do so is a violation (and a Class A misdemeanor). -/
def violates3_1h (attemptedTransfer : Bool) : Bool := attemptedTransfer

/-! ### § 3.2: denial -/

/-- Days in a year, for the § 3.2(a)(2) look-back (choice: 365). -/
def yearDays : Nat := 365

/-- § 3.2(a)(2): the look-back runs from "the date of the violation, or of the
conviction, or of the date of release from confinement ..., whichever is the
later date". -/
def latestDay (p : Prior) : Nat := max p.violationDay (max p.convictionDay p.releaseDay)

/-- § 3.2(a)(2): two years for a misdemeanor, five for a felony. -/
def lookbackDays (p : Prior) : Nat := if p.felony then 5 * yearDays else 2 * yearDays

/-- § 3.2(a)(2): a listed offense disqualifies if the person is currently
charged, or if "less than" the look-back has elapsed by the filing day. The
"and" before the two timing clauses is read as governing convictions and
pleas; a pending charge disqualifies by itself. -/
def priorDisqualifies (filedDay : Nat) (p : Prior) : Bool :=
  p.group != .unlisted &&
    (p.currentlyCharged || decide (filedDay < latestDay p + lookbackDays p))

/-- § 3.2(a)(5)–(6): a denial (or revocation) "within the 365 day period
immediately preceding the date the application was filed". -/
def within365 (filedDay : Nat) : Option Nat → Bool
  | some d => decide (d ≤ filedDay ∧ filedDay < d + 365)
  | none => false

/-- § 3.2(a)(7): sued under CPRC ch. 125 "within five years immediately
preceding" the filing (five years of `yearDays`). -/
def suedWithinFive (filedDay : Nat) : Option Nat → Bool
  | some d => decide (d ≤ filedDay ∧ filedDay < d + 5 * yearDays)
  | none => false

/-- § 3.2(a)(1)–(8): the Class 2 permit "shall be denied" on any ground. -/
def mustDeny (a : Application) : Bool :=
  a.regulationViolation
  || a.priors.any (priorDisqualifies a.filedDay)
  || a.misleading
  || decide (a.applicantAge < 18)
  || within365 a.filedDay a.lastDenialDay
  || within365 a.filedDay a.lastRevocationDay
  || suedWithinFive a.filedDay a.suedCh125Day
  || !a.feePaid

/-- § 3.2(b), § 3.3(c): notice "by certified mail or e-mail within 30 days
from the date on which the ... letter was drafted". -/
def noticeTimely (draftedDay sentDay : Nat) : Bool :=
  decide (draftedDay ≤ sentDay ∧ sentDay ≤ draftedDay + 30)

/-! ### § 3.3: revocation or suspension -/

/-- The six grounds of § 3.3(a). -/
inductive RevocationGround where
  /-- (1) a violation of, or noncompliance with, the Regulations -/
  | regulationViolation
  /-- (2) not displaying a current valid Class 2 permit on the person at all
  times on SOB premises -/
  | notDisplayed
  /-- (3) any § 3.2(a)(2) offense -/
  | listedOffense
  /-- (4) on SOB premises providing services without a Class 2 permit for
  that location -/
  | noPermitForLocation
  /-- (5) misleading, false or withheld information -/
  | misleading
  /-- (6) the permit should not have been issued -/
  | wronglyIssued
  deriving DecidableEq, Repr

/-- § 3.3(a)–(b): every § 3.3(a) ground "shall" lead to revocation or
suspension, and (b): "If a SOB Owner or SOB Employee is found to be in
violation of Subsection 3.3(a), revocation of his/her Class 2 SOB Permit is
mandatory." -/
def class2Action (_g : RevocationGround) : Action := .revoke

/-- § 3.3(c): a revocation or suspension "shall become final on the seventh
day after the ... letter is mailed via certified mail". -/
def finalDay (mailedDay : Nat) : Nat := mailedDay + 7

/-! ### § 3.4: appeals to the hearing examiner -/

/-- § 3.4(b): the written hearing request must reach the Administrator within
30 days from transmission of the letter; otherwise the right is waived. -/
def requestTimely (transmittedDay receivedDay : Nat) : Bool :=
  decide (receivedDay ≤ transmittedDay + 30)

/-- § 3.4(a): the hearing examiner, appointed by Commissioners Court, "shall
not have participated in any investigation" of the grounds. -/
def examinerQualified (appointedByCourt participatedInInvestigation : Bool) : Bool :=
  appointedByCourt && !participatedInInvestigation

/-- § 3.4(c)–(d): rights and burdens at the hearing. -/
structure HearingRules where
  presentEvidence : Bool := true
  crossExamine : Bool := true
  counsel : Bool := true
  formalRulesOfEvidence : Bool := false
  /-- The court reporter and interpreter are the appellant's to provide. -/
  appellantProvidesReporterAndInterpreter : Bool := true
  deriving DecidableEq, Repr

/-- § 3.4(c)–(d). -/
def hearingRules : HearingRules := {}

/-- § 3.4(e): if the appellant is not present in person, "the denial or
revocation ... shall be automatically upheld". `none` where the text is
silent (a suspension). -/
def absenceUpholds : Action → Option Bool
  | .deny => some true
  | .revoke => some true
  | .suspend => none

/-- What the hearing examiner may order. -/
inductive Ruling where
  | uphold | reverse
  /-- A suspension of the given length in days (shorter, longer, or in place
  of a revocation). -/
  | suspendFor (days : Nat)
  deriving DecidableEq, Repr

/-- § 3.4(f)–(h): the hearing examiner's powers. A denial may be upheld or
reversed; a suspension upheld, reversed or modified; a revocation upheld,
reversed or replaced by a suspension — unless the violation "calls for
mandatory revocation", which the examiner "shall strictly abide by". -/
def rulingAllowed (a : Action) (mandatoryRevocation : Bool) : Ruling → Bool
  | .uphold => true
  | .reverse => a != .revoke || !mandatoryRevocation
  | .suspendFor _ =>
      match a with
      | .deny => false
      | .suspend => true
      | .revoke => !mandatoryRevocation

/-- § 3.4: the examiner's written order is due "within 30 days from the date of
the ... hearing", by certified mail or email. -/
def orderTimely (hearingDay orderDay : Nat) : Bool :=
  decide (hearingDay ≤ orderDay ∧ orderDay ≤ hearingDay + 30)

/-- § 3.4, last paragraph: no work at any SOB "during the pendency of an
appeal to the hearing examiner". -/
def mayWorkPendingExaminer : Bool := false

/-! ### § 3.5: district court appeals -/

/-- § 3.5(a): petition "within 30 days after the date of the decision". -/
def courtAppealTimely (decisionDay filedDay : Nat) : Bool :=
  decide (decisionDay ≤ filedDay ∧ filedDay ≤ decisionDay + 30)

/-- § 3.5(b): review under the substantial evidence rule of Gov't Code
§ 2001.174. -/
def courtStandard : String := "substantial evidence (Gov't Code § 2001.174)"

/-- § 3.5(c): one who won before the hearing examiner "may resume employment
and may work ... during the pendency of an appeal to the district court". -/
def mayWork3_5c (wonBeforeExaminer : Bool) : Option Bool :=
  if wonBeforeExaminer then some true else none

/-- § 3.5(d)–(f): pending a district court appeal, no work for a denial or a
revocation; for a suspension, only once the ordered suspension has expired. -/
def mayWork3_5def (a : Action) (suspensionExpired : Bool) : Bool :=
  match a with
  | .deny => false
  | .revoke => false
  | .suspend => suspensionExpired

/-! ### §§ 3.6–3.8: reapplication, renewal, contents -/

/-- § 3.6: after a final denial or revocation, reapplication only "after the
expiration of 365 days from the date of the hearing examiner's ruling"; the
reapplication is a new application (timelines and fee of § 3.1). -/
def mayReapply (rulingDay day : Nat) : Bool := decide (rulingDay + 365 < day)

/-- § 3.8(a): a Class 2 permit "is valid for 365 days". -/
def validityDays : Nat := 365

/-- § 3.7: renewal may be filed "starting 90 days before the expiration".
`expiryDay` is the day the permit expires. -/
def renewalWindowOpen (expiryDay day : Nat) : Bool :=
  decide (expiryDay ≤ day + 90 ∧ day < expiryDay)

/-- § 3.7: a complete renewal filed within the 90-day window keeps the old
permit in effect "until the SOB Permit Administrator makes a determination". -/
def permitInEffect (expiryDay day : Nat) (timelyRenewalFiledOn : Option Nat)
    (determined : Bool) : Bool :=
  decide (day < expiryDay) ||
    (match timelyRenewalFiledOn with
     | some f => renewalWindowOpen expiryDay f && !determined
     | none => false)

/-- § 3.8(c): what a Class 2 permit shows. -/
structure PermitContents where
  issuedDate : Bool
  expiryDate : Bool
  holderName : Bool
  colorPhoto : Bool
  /-- Name and physical address of the SOB(s) the holder may work at. -/
  sobNameAndAddress : Bool
  administratorSignature : Bool
  deriving DecidableEq, Repr

/-- § 3.8(c)(1)–(6). -/
def contentsComplete (c : PermitContents) : Bool :=
  c.issuedDate && c.expiryDate && c.holderName && c.colorPhoto &&
    c.sobNameAndAddress && c.administratorSignature

/-- § 3.8(b), (d): the Administrator issues the permit when the process is
complete and all requirements met, and keeps a signed copy. -/
def mustIssue (processComplete requirementsMet : Bool) : Bool :=
  processComplete && requirementsMet

/-! ### § 4: Adult Motels -/

/-- The facts of the § 4.1 definition. -/
structure Lodging where
  offersAccommodationForConsideration : Bool
  /-- Provides patrons sexually explicit images (CCTV, cable, disks, films,
  etc.) characterized by "specified sexual activities" or "specified
  anatomical areas" (§ 1.4 terms). -/
  providesExplicitMaterial : Bool
  /-- A sign visible from the public right-of-way advertising that material. -/
  advertisingSign : Bool
  /-- "regularly offers a sleeping room for rent for a period of time that is
  less than ten (10) hours". -/
  regularlyRentsUnder10Hours : Bool
  deriving DecidableEq, Repr

/-- § 4.1(a): an Adult Motel. -/
def isAdultMotel (l : Lodging) : Bool :=
  l.offersAccommodationForConsideration && l.providesExplicitMaterial &&
    l.advertisingSign && l.regularlyRentsUnder10Hours

/-- § 4.1(b): a room "rented and vacated two or more times in a period of time
that is less than 10 hours" is prima facie evidence (of the business being an
Adult Motel). `cycles` counts rent-and-vacate cycles of one room within a
window of `windowHours` hours. -/
def primaFacieAdultMotel (cycles windowHours : Nat) : Bool :=
  decide (2 ≤ cycles ∧ windowHours < 10)

/-- § 4.2: an Adult Motel needs a valid Class 1 permit. -/
def violates4_2 (hasClass1 : Bool) : Bool := !hasClass1

/-- § 4.5(a): no lodging without valid government photo identification, for
every guest including those sharing the room. -/
def mayLodge (guestsWithId guests : Nat) : Bool := decide (guestsWithId = guests)

/-- § 4.5(b): a photocopy of each guest's identification, kept "for one
calendar year" (read as 365 days), organized by the day of lodging, available
to law enforcement on request. -/
def idRecordRequired (lodgedDay today : Nat) : Bool := decide (today < lodgedDay + 365)

/-- §§ 4.6, 5.5, 7.6: the venue rules are "in addition to the requirements in
Section 2" (the Class 1 rules). Every venue is subject to Section 2. -/
def subjectToSection2 (_v : Venue) : Bool := true

/-! ### §§ 5–6: Adult Cabarets and their entertainers -/

/-- § 5.1: an Adult Cabaret has "live performances which are characterized by
the exposure of any portion of the areola of the breast and intended to
provide sexual stimulation or gratification". -/
def isAdultCabaret (liveAreolaExposure sexualIntent : Bool) : Bool :=
  liveAreolaExposure && sexualIntent

/-- §§ 5.3, 7.4: closed "between the hours of 2:00 a.m. and 10:00 a.m."
(minutes after midnight; read as [120, 600)). -/
def closedHour (minute : Nat) : Bool := decide (120 ≤ minute ∧ minute < 600)

/-- The venues the §§ 5.3 and 7.4 hours rule covers. -/
def hoursRuleApplies : Venue → Bool
  | .adultCabaret | .adultBookstore | .adultTheater | .adultArcade => true
  | _ => false

/-- §§ 5.3, 7.4: operating at `minute` violates the hours rule. -/
def violatesHours (v : Venue) (minute : Nat) : Bool :=
  hoursRuleApplies v && closedHour minute

/-- § 5.4: no one serving an Adult Cabaret may appear "in a state of nudity in
an area ... which can be viewed from the public right-of-way". -/
def violates5_4 (stateOfNudity viewableFromRow : Bool) : Bool :=
  stateOfNudity && viewableFromRow

/-- § 6.1: an Adult Cabaret Entertainer is an employee or independent
contractor of an Adult Cabaret offering sexual-stimulation services or items. -/
def isEntertainer (worksForCabaret offersSexualService : Bool) : Bool :=
  worksForCabaret && offersSexualService

/-- § 6.2: the entertainer displays the Class 2 permit on the person "at all
times" on Adult Cabaret premises. -/
def violates6_2 (onPremises displaying : Bool) : Bool := onPremises && !displaying

/-- § 6.3: no performing "within six feet of the nearest patron"; distance in
inches, "within" read as strictly closer than 72 inches. -/
def violates6_3 (distanceInches : Nat) : Bool := decide (distanceInches < 72)

/-- § 6.4(a)(1)–(6): conduct barred to Adult Cabaret Entertainers on the
premises. -/
inductive EntertainerConduct where
  | exposesPubicGenitalsAnus
  | publicSexAct
  | prostitutionOrPromotion
  | compellingProstitution
  /-- Penal Code § 20A.02 -/
  | trafficking
  /-- Penal Code § 43.25 -/
  | childSexualPerformance
  deriving DecidableEq, Repr

/-- § 6.4: each listed conduct is prohibited. -/
def prohibited6_4 (_c : EntertainerConduct) : Bool := true

/-! ### § 7: Adult Bookstores, Theaters and Arcades -/

/-- § 7.1, "Adult Arcade" (a): image devices showing sexual material "to five
or fewer persons per machine at any one time"; or (b) an object designed for
specified sexual activities with it. -/
def isAdultArcade (explicitImages : Bool) (viewersPerMachine : Nat) (sexDevice : Bool) : Bool :=
  (explicitImages && decide (viewersPerMachine ≤ 5)) || sexDevice

/-- § 7.1, "Adult Bookstore": offering sexually explicit printed or visual
matter for sale or rent "as its principal business purpose". -/
def isAdultBookstore (explicitStock principalPurpose : Bool) : Bool :=
  explicitStock && principalPurpose

/-- § 7.1, "Adult Theater": "regularly shows" sexually explicit films for
consideration. -/
def isAdultTheater (regularlyShows forConsideration : Bool) : Bool :=
  regularlyShows && forConsideration

/-- §§ 4.4, 5.2(2), 7.3: the venues whose workers must hold a Class 2 permit
under the venue's own section. § 7.3 names only "an Adult Bookstore or an
Adult Arcade" as the place of work. -/
def venueClass2Rule : Venue → Bool
  | .adultMotel | .adultCabaret | .adultBookstore | .adultArcade => true
  | _ => false

/-- The same rule as a violation. -/
def violatesVenueClass2 (v : Venue) (worksThere hasClass2 : Bool) : Bool :=
  venueClass2Rule v && worksThere && !hasClass2

/-- § 7.5: the facts about one viewing room or booth. -/
structure Booth where
  occupants : Nat
  locked : Bool
  holesToAdjacent : Bool
  liveEntertainment : Bool
  deriving DecidableEq, Repr

/-- § 7.5(a)–(d): at most one person, never locked, no holes between booths,
no Live Entertainment. -/
def boothOk (b : Booth) : Bool :=
  decide (b.occupants ≤ 1) && !b.locked && !b.holesToAdjacent && !b.liveEntertainment

/-- § 7.5 covers viewing booths "within an Adult Bookstore or an Adult Arcade". -/
def boothRuleApplies : Venue → Bool
  | .adultBookstore | .adultArcade => true
  | _ => false

/-- § 7.5 as a violation. -/
def violates7_5 (v : Venue) (b : Booth) : Bool := boothRuleApplies v && !boothOk b

/-! ### Class 1 requirements of §§ 4.2, 5.2(1), 7.2 -/

/-- §§ 4.2, 5.2(1), 7.2: venues that need a Class 1 permit by their own
section. -/
def venueClass1Rule : Venue → Bool
  | .otherSOB => false
  | _ => true

/-! ### The sanction clauses -/

/-- The subsections of this part that carry a sanction clause. -/
inductive Clause where
  | s3_1a | s3_1h | s4_2 | s4_4 | s4_5 | s5_2_1 | s5_2_2 | s5_3 | s5_4
  | s6_2 | s6_3 | s6_4 | s7_2 | s7_3 | s7_4 | s7_5 | s8_4
  deriving DecidableEq, Repr

/-- Each subsection's sanction, as written. § 3.1(a) and § 3.1(h) cite
§ 243.010(b) (and (a) for § 3.1(a)); the venue sections cite both; § 8.4
cites §§ 234.103–.105 (no permit exists for a Massage Parlor). -/
def sanction : Clause → Sanction
  | .s3_1a => ⟨true, true, .none, .class2Person⟩
  | .s3_1h => ⟨true, false, .none, .class2Person⟩
  | .s4_2 => ⟨true, true, .none, .class1Venue⟩
  | .s4_4 => ⟨true, true, .mandatoryDenyRevoke, .class1Venue⟩
  | .s4_5 => ⟨true, true, .mayDenyRevokeSuspend, .class1Venue⟩
  | .s5_2_1 => ⟨true, true, .none, .class1Venue⟩
  | .s5_2_2 => ⟨true, true, .mandatoryDenyRevoke, .class1Venue⟩
  | .s5_3 => ⟨true, true, .mayDenyRevokeSuspend, .class1Venue⟩
  | .s5_4 => ⟨true, true, .mayDenyRevokeSuspend, .class1Venue⟩
  | .s6_2 => ⟨true, true, .mayDenyRevokeSuspend, .class2Person⟩
  | .s6_3 => ⟨true, true, .mayDenyRevokeSuspend, .class2Person⟩
  | .s6_4 => ⟨true, true, .mandatoryDenyRevoke, .class2Person⟩
  | .s7_2 => ⟨true, true, .none, .class1Venue⟩
  | .s7_3 => ⟨true, true, .mandatoryDenyRevoke, .class1Venue⟩
  | .s7_4 => ⟨true, true, .mayDenyRevokeSuspend, .class1Venue⟩
  | .s7_5 => ⟨true, true, .mayDenyRevokeSuspend, .class1Venue⟩
  | .s8_4 => ⟨true, true, .none, .noPermit⟩

/-! ### § 8: Massage Parlors -/

/-- § 8.3, "Massage Parlor": a business purporting to provide services that
allows (1) a nude person to massage a customer, (2) sexual contact for
compensation, or (3) massage in clothing intended to arouse. -/
def isMassageParlor (nudeMassage sexualContactForPay arousingClothing : Bool) : Bool :=
  nudeMassage || sexualContactForPay || arousingClothing

/-- § 8.3, "Nude" (narrower than § 1.4's): entirely unclothed, or breasts below
the top of the areola, genitals or buttocks uncovered or visible through less
than fully opaque clothing. -/
def isNude (unclothed breastsBelowAreolaTopVisible genitalsVisible buttocksVisible : Bool) : Bool :=
  unclothed || breastsBelowAreolaTopVisible || genitalsVisible || buttocksVisible

/-- § 8.3, "Sexual Contact" (1)–(7). -/
inductive SexualContact where
  | touchingGenitaliaAnus
  | touchingFemaleBreastsWithoutWrittenConsent
  | offerOrAgreementToEither
  | kissingWithoutMutualConsent
  | penalCode21_22_43Conduct
  | seductiveBehavior
  | sexualComments
  deriving DecidableEq, Repr

/-- § 8.2, § 8.3: the Massage Parlor rules reach only the unincorporated
area ("Harris County" means the parts outside any municipality). -/
def massageRulesApply (unincorporated : Bool) : Bool := unincorporated

/-- § 8.4(a): operating a Massage Parlor in (unincorporated) Harris County is
unlawful — there is no permit. -/
def violates8_4 (unincorporated operatesMassageParlor : Bool) : Bool :=
  massageRulesApply unincorporated && operatesMassageParlor

/-- § 8.4(c): civil penalty "of not more than $1,000 for each violation", each
day a separate violation. Maximum in cents for `days` days. -/
def maxCivilPenalty (days : Nat) : Nat := days * 1000_00

/-- § 8.4(b): the offense needs intent or knowledge (Loc. Gov't Code
§ 234.105); Class A misdemeanor. -/
def offense8_4 (operates intentionalOrKnowing : Bool) : Bool :=
  operates && intentionalOrKnowing

/-- § 8.4(d): who may be enjoined: anyone who maintains, owns, uses, is a party
to the use, or owns the real property. -/
def enjoinable (maintains owns uses partyToUse ownsRealty : Bool) : Bool :=
  maintains || owns || uses || partyToUse || ownsRealty

/-! ## 3. Statements and proofs -/

/-- § 3.1(a): a Class 1 permit at the venue does not excuse the Class 2
requirement. -/
theorem class1_no_excuse : violates3_1a true false = true := rfl

/-- § 3.1(d)(5), (f): the fee is forfeited on any incomplete application,
whatever the schedule. -/
theorem incomplete_forfeits (fs : FeeSchedule) (a : Application) (h : complete a = false) :
    incompleteOutcome fs a = (true, 0) := by
  simp [incompleteOutcome, h]

/-- Missing any one § 3.1(e) document makes the application incomplete. -/
theorem missing_ssc_incomplete (a : Application) (h : a.docs.socialSecurityCard = false) :
    complete a = false := by
  simp [complete, docsComplete, h]

/-- § 3.1(g): no work before approval and issuance. -/
theorem no_work_pending (issued : Bool) : mayWork3_1g false issued = false := rfl

/-- § 3.2(a)(2): a misdemeanor two years and a day old no longer disqualifies;
a felony of the same age still does. -/
example : priorDisqualifies 1000 ⟨.pc47, false, false, 269, 0, 0⟩ = false := by decide
example : priorDisqualifies 1000 ⟨.pc47, true, false, 269, 0, 0⟩ = true := by decide

/-- § 3.2(a)(2): a pending charge disqualifies whatever its age. -/
theorem charged_disqualifies (filed v : Nat) (g : OffenseGroup) (fel : Bool)
    (hg : g ≠ .unlisted) :
    priorDisqualifies filed ⟨g, fel, true, v, 0, 0⟩ = true := by
  cases g <;> simp_all [priorDisqualifies]

/-- An unlisted offense never disqualifies under § 3.2(a)(2). -/
theorem unlisted_never (filed : Nat) (p : Prior) (h : p.group = .unlisted) :
    priorDisqualifies filed p = false := by
  simp [priorDisqualifies, h]

/-- § 3.2(a)(4): under 18 always denied. -/
theorem minor_denied (a : Application) (h : a.applicantAge < 18) : mustDeny a = true := by
  simp [mustDeny, h]

/-- § 3.2(a)(7): being sued, without any judgment, within five years denies
the Class 2 permit (the Class 1 ground in § 2.2 needs a judgment). -/
theorem sued_without_judgment_denies (a : Application) (d : Nat)
    (h : a.suedCh125Day = some d) (h1 : d ≤ a.filedDay) (h2 : a.filedDay < d + 5 * yearDays) :
    mustDeny a = true := by
  simp [mustDeny, suedWithinFive, h, h1, h2]

/-- § 3.3(b) makes revocation the only outcome of every § 3.3(a) ground, so a
suspension under § 3.3 never happens. -/
theorem class2_suspension_unreachable (g : RevocationGround) : class2Action g ≠ .suspend := by
  simp [class2Action]

/-- §§ 6.2 and 6.3 say a violation "may be grounds for denial, revocation, or
suspension"; but such a violation is a § 3.3(a)(1) regulation violation, for
which § 3.3(b) mandates revocation. -/
theorem entertainer_suspension_conflict :
    (sanction .s6_2).effect = .mayDenyRevokeSuspend ∧
    (sanction .s6_3).effect = .mayDenyRevokeSuspend ∧
    class2Action .regulationViolation = .revoke ∧
    class2Action .notDisplayed = .revoke := ⟨rfl, rfl, rfl, rfl⟩

/-- § 3.3(c) vs § 3.4(b): a revocation mailed on day `m` is final on day
`m + 7`, while a hearing request received as late as day `m + 30` is timely
(taking transmission as the mailing day). -/
theorem final_before_appeal_window (m : Nat) :
    finalDay m < m + 30 ∧ requestTimely m (m + 30) = true := by
  simp [finalDay, requestTimely]

/-- § 3.4(e) says nothing about an absent appellant's suspension. -/
theorem absence_silent_on_suspension :
    absenceUpholds .suspend = none ∧ absenceUpholds .revoke = some true := ⟨rfl, rfl⟩

/-- § 3.4: a mandatory revocation can only be upheld. -/
theorem mandatory_revocation_upheld_only (r : Ruling) (h : rulingAllowed .revoke true r = true) :
    r = .uphold := by
  cases r <;> simp_all [rulingAllowed]

/-- § 3.4(f): a denial cannot be turned into a suspension. -/
theorem denial_no_suspension (d : Nat) : rulingAllowed .deny false (.suspendFor d) = false := rfl

/-- § 3.5(c) vs (d)–(e): a person whose denial or revocation was reversed by
the hearing examiner, now appealed by the county, may work under (c) and may
not under (d) or (e). -/
theorem court_appeal_work_conflict :
    mayWork3_5c true = some true ∧ mayWork3_5def .deny false = false ∧
    mayWork3_5def .revoke false = false := ⟨rfl, rfl, rfl⟩

/-- § 3.5(f): a suspended holder works pending the court appeal once the
suspension has run. -/
example : mayWork3_5def .suspend true = true := rfl

/-- § 3.6 and § 3.2(a)(5): once reapplication is allowed, a denial on or
before the examiner's ruling no longer bars it under (a)(5). -/
theorem reapply_clears_365 (denialDay rulingDay day : Nat) (h : denialDay ≤ rulingDay)
    (hr : mayReapply rulingDay day = true) : within365 day (some denialDay) = false := by
  simp [mayReapply] at hr
  simp [within365]
  omega

/-- § 3.7: a renewal is possible on the 90th day before expiry, not the 91st. -/
example : renewalWindowOpen 365 275 = true ∧ renewalWindowOpen 365 274 = false := by decide

/-- § 3.7: a timely renewal keeps the permit in effect past expiry until the
determination. -/
theorem timely_renewal_extends (e f day : Nat) (h : renewalWindowOpen e f = true) :
    permitInEffect e day (some f) false = true := by
  simp [permitInEffect, h]

/-- § 3.8: a permit issued on day `i` expires 365 days later, so its renewal
window opens on day `i + 275`. -/
example : renewalWindowOpen (0 + validityDays) 275 = true := by decide

/-- § 4.1(b): two cycles in under ten hours is prima facie evidence. -/
example : primaFacieAdultMotel 2 9 = true ∧ primaFacieAdultMotel 1 9 = false := by decide

/-- § 4.1(a): without the advertising sign, a short-stay motel with explicit
programming is not an Adult Motel. -/
example : isAdultMotel ⟨true, true, false, true⟩ = false := rfl

/-- § 4.5(a): one guest in a shared room without ID bars lodging for the room. -/
example : mayLodge 1 2 = false := rfl

/-- §§ 5.3, 7.4: 1:59 a.m. is open, 2:00 a.m. closed, 10:00 a.m. open. -/
example : violatesHours .adultCabaret 119 = false ∧ violatesHours .adultCabaret 120 = true ∧
    violatesHours .adultCabaret 600 = false := by decide

/-- Adult Motels have no hours rule in § 4. -/
theorem motels_no_hours (m : Nat) : violatesHours .adultMotel m = false := rfl

/-- § 6.3: exactly six feet is allowed, one inch closer is not. -/
example : violates6_3 72 = false ∧ violates6_3 71 = true := by decide

/-- § 7.3 does not name Adult Theater workers, though its sanction names the
theater's Class 1 permit; § 3.1(a) still requires them to hold a Class 2
permit. -/
theorem theater_worker_gap_closed_by_3_1 :
    violatesVenueClass2 .adultTheater true false = false ∧ violates3_1a true false = true :=
  ⟨rfl, rfl⟩

/-- § 7.5 does not reach Adult Theaters. -/
theorem booth_rules_skip_theaters (b : Booth) : violates7_5 .adultTheater b = false := rfl

/-- § 7.5: two people in a booth is a violation in an arcade. -/
example : violates7_5 .adultArcade ⟨2, false, false, false⟩ = true := rfl

/-- Every sanction clause in this part is a Class A misdemeanor. -/
theorem all_class_a (c : Clause) : (sanction c).classAMisdemeanor = true := by
  cases c <;> rfl

/-- Every venue subject to a section of its own is also subject to Section 2. -/
theorem venue_rules_cumulative (v : Venue) : subjectToSection2 v = true := rfl

/-- § 8.4: no permit can make a Massage Parlor lawful. -/
theorem massage_no_permit_path (u : Bool) : violates8_4 u true = u := by cases u <;> rfl

/-- § 8.4(c): thirty days of operation risk at most $30,000. -/
example : maxCivilPenalty 30 = 30_000_00 := rfl

/-- § 8.4(c): the maximum grows by $1,000 per day. -/
theorem penalty_per_day (d : Nat) : maxCivilPenalty (d + 1) = maxCivilPenalty d + 1000_00 := by
  simp [maxCivilPenalty, Nat.succ_mul]

/-- § 8.3: a nude masseuse alone makes a Massage Parlor. -/
example : isMassageParlor true false false = true := rfl

/-! ## Citations -/

/-- County provisions encoded here. -/
def countyCites : List (Nat × String) :=
  [(28, "Sec_3.1_Application"),
   (28, "Sec_3.2_Denial_Of_A_Class_2_SOB_Permit"),
   (28, "Sec_3.3_Revocation_Or_Suspension_Of_A_Class_2_SOB_Permit"),
   (28, "Sec_3.4_Class_2_SOB_Permit_Appeals"),
   (28, "Sec_3.5_District_Court_Appeals_For_Class_2_SOB_Permits"),
   (28, "Sec_3.6_Reapplication_For_A_Class_2_SOB_Permit"),
   (28, "Sec_3.7_Renewal_Of_A_Class_2_SOB_Permit."),
   (28, "Sec_3.8_Contents_Of_A_Class_2_SOB_Permit"),
   (28, "Sec_4.1_Defined"),
   (28, "Sec_4.2_Class_1_SOB_Permit_Required"),
   (28, "Sec_4.4_Class_2_SOB_Permit_Required"),
   (28, "Sec_4.5_Check-In_Requirements"),
   (28, "Sec_Sec_4.6_Application_Of_General_SOB_Requirements"),
   (28, "Sec_5.1_Defined"),
   (28, "Sec_5.2_Class_1_SOB_Permit_Required"),
   (28, "Sec_5.2_Class_2_SOB_Permit_Required"),
   (28, "Sec_5.3_Hours_Of_Operation"),
   (28, "Sec_5.4_Public_Right-Of-Way"),
   (28, "Sec_5.5_Application_Of_General_SOB_Requirements"),
   (28, "Sec_6.1_Defined"),
   (28, "Sec_6.2_Class_2_SOB_Permit_Displayed"),
   (28, "Sec_6.3_Six_Feet_Rule"),
   (28, "Sec_6.4_Prohibited_Conduct"),
   (28, "Sec_7.1_Defined"),
   (28, "Sec_7.2_Class_1_SOB_Permit_Required"),
   (28, "Sec_7.3_Class_2_SOB_Permit"),
   (28, "Sec_7.4_Hours_Of_Operation"),
   (28, "Sec_7.5_Viewing_Rooms/Booths"),
   (28, "Sec_7.6_Application_Of_General_SOB_Requirements"),
   (28, "Sec_8.2_Areas_Covered_By_These_Regulations"),
   (28, "Sec_8.3_Definitions"),
   (28, "Sec_8.4_Massage_Parlors_Strictly_Prohibited")]

#guard countyCitesExist countyCites

/-- State sections these provisions rest on or cite. -/
def cites : List (Code × String) :=
  [(.LG, "243.009"), (.LG, "243.010"), (.LG, "234.103"), (.LG, "234.104"),
   (.LG, "234.105"), (.GV, "2001.174"), (.PE, "20A.02"), (.PE, "43.25")]

#guard TxLaw.Rules.citesExist cites

end TxLaw.Harris.Rules.BusinessSOBVenues
