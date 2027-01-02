import TxLaw.Rules.Core

/-!
# Civil appeals: interlocutory orders, Supreme Court review, immunity waiver

Civil Practice and Remedies Code § 51.014 and Government Code §§ 22.001,
22.225 and 311.034, written from the official text as downloaded (current
through 2025) and, for older words, from enrolled bills in
`data/raw/session-laws/` and from opinions that quote them.

* § 311.034 – when a waiver of immunity is clear enough, and when a missed
  condition of suit is jurisdictional (§ 1 below);
* § 51.014 – which interlocutory orders may be appealed, what the appeal
  stays, and the permissive appeal (§§ 2–4);
* §§ 22.001, 22.225 – when the Supreme Court may hear the case (§§ 5–6).

The days of § 51.014(c)(2) and (f) are extended past a weekend or legal holiday
under Gov't Code § 311.014(b), which CP § 1.002 applies to this code.

## Which day a rule reads

| change | applies by |
| --- | --- |
| § 51.014(a)(5)–(8), the (b) stay | day the order was signed (June 14, 1989; Sept. 1, 1993; June 20, 1997) |
| (a)(9), (10), (b) "all other proceedings", (c), § 22.225(e), § 22.001(e) (2003) | day the action was filed, from Sept. 1, 2003 |
| § 22.225(d): petitions in (a)(6) appeals | day the order was signed, from Sept. 1, 1993 |
| § 22.225(d): petitions in (a)(3) appeals (2003) | day the petition for review was filed, from Sept. 1, 2003 |
| (a)(11)–(14), (16)–(18), statutory probate and business courts | day the order was signed |
| (a)(15) (2021) | day the action was filed |
| (d) as added in 2001 | day the action was filed, from Sept. 1, 2001 |
| (d), (e) as amended 2011; (f) | day the action was filed, from Sept. 1, 2011 |
| (g), (h) | day the application was filed, from Sept. 1, 2023 |
| §§ 22.001(a), 22.225(b)–(e) (H.B. 1761, 2017) | day the order was signed, from Sept. 1, 2017 |
| § 311.034, last sentence (2005) | day of the ruling, including suits already pending (*Arancibia*, 2010) |
| § 101.001(1)(B), local emergency organizations (S.B. 1560, 2011) | day the cause of action accrued, from June 17, 2011 |

The acts that added (a)(5)–(7) and first added the (b) stay are not in
`data/`; their days are those of the acts the section's source note lists.
Nor are the 2001 act that added (d) (ch. 1389) and H.B. 4 (2003, ch. 204):
their transition clauses are taken as the Supreme Court states them (*De
Ayala v. Mackie*, 2006; *Farmers v. Lubin*, 2007). H.B. 1761 (2017) states a
transition only for the repeal of § 22.225(d) (§ 5); using the same day for
the rest of the act is this block's reading.

## What courts add to the words (and these definitions follow)

* § 51.014 is read strictly: an order not listed is not appealable by right
  (*Stary v. DeBord*, 967 S.W.2d 352 (Tex. 1998)).
* (a)(5) and (a)(8) look to what the motion argued, not its title
  (*Thomas v. Long*, 207 S.W.3d 334 (Tex. 2006); *Austin State Hosp. v.
  Graham*, 347 S.W.3d 298 (Tex. 2011)). (a)(8) needs an order: refusing to
  rule is not one (*Paxton v. City of Austin*, 2026).
* (a)(9) does not reach a denial coupled with a 30-day extension to cure a
  report that was served (*Ogletree v. Matthews*, 262 S.W.3d 316 (Tex. 2007)).
* (a)(4) reaches an order that functions as a temporary injunction (*Qwest v.
  AT&T*, 24 S.W.3d 334 (Tex. 2000); *Harley Channelview*, 2024).
* Skipping an interlocutory appeal forfeits nothing (*Hernandez v. Ebrom*,
  289 S.W.3d 316 (Tex. 2009)).
* Meeting § 51.014(d) does not require either court to allow the appeal
  (*Industrial Specialists v. Blanchard*, 2022).

## Not modelled

Whether a second plea or summary-judgment motion is new and distinct or a mere
motion to reconsider, which courts say starts no new appeal (*City of Houston
v. Estate of Jones*, 388 S.W.3d 663 (Tex. 2012); *City of Magnolia v.
Smedley*, 533 S.W.3d 297 (Tex. 2017); *Scripps v. Carter*, 2019). The words of
(a) do not speak to it; a caller must not enter an order on a mere motion to
reconsider as a new order on the motion. Also not modelled: the merits of any
motion; other statutes granting interlocutory appeals
(arbitration, § 15.003 joinder); deadlines in the appellate rules; mootness by
final judgment; mandamus; § 22.001(d), a power to ascertain facts with no rule
to compute; the probate and state-revenue exceptions to former § 22.225(b)
(no full quotation of that list was found); § 51.014(f) as it stood before
2005. Whether a court of appeals "should" accept a permissive appeal is pure
discretion and no rule is given for it. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.AppellateJurisdiction

def cites : List (Code × String) :=
  [(.CP, "51.014"), (.GV, "22.001"), (.GV, "22.225"), (.GV, "311.034"),
    (.CP, "1.002"), (.GV, "311.014"), (.CP, "101.001")]

#guard citesExist cites

/-- Every amendment to these sections that changes what a definition here
computes is dated (see the table above). § 101.001 is left out: only its
definitions of "governmental unit" and "emergency service organization" are
read. The 2011 amendment of the latter is dated (`Movant.isGovernmentalUnit`);
for the earlier amendments the older texts were not checked. -/
def versioned : List (Code × String) := cites.filter (· != (.CP, "101.001"))

/-! ## 1. Government Code § 311.034: waiver of sovereign immunity -/

/-- What can be observed about a statute offered as a waiver. -/
structure Waiver where
  /-- The statute says in so many words that immunity is waived, or that the
  entity may be sued for this claim. -/
  saysWaived : Bool := false
  /-- The statute can reasonably be read, in context, to leave immunity in
  place (it still does some work that way). -/
  readableWithImmunityKept : Bool := true
  /-- The argument for waiver rests on the statute's use of "person", defined
  to include governmental entities (§ 311.005). -/
  reliesOnPerson : Bool := false
  deriving DecidableEq, Repr

/-- "a statute shall not be construed as a waiver of sovereign immunity unless
the waiver is effected by clear and unambiguous language." And "person" alone
shows no waiver "unless the context of the statute indicates no other
reasonable construction". -/
def waivesImmunity (w : Waiver) : Bool :=
  w.saysWaived || !w.readableWithImmunityKept

/-- A condition a party is said to have missed. The three observable marks of a
"statutory prerequisite" are those of *Prairie View A&M v. Chatha*, 381 S.W.3d
500 (Tex. 2012): found in a statute, required, and to be met before suit. -/
structure Requirement where
  /-- Imposed by a statute, not by a contract or a rule of procedure. -/
  inStatute : Bool
  /-- The statute requires it ("must", "shall"). -/
  required : Bool
  /-- It must be done before the suit is filed, or by the filing itself. A step
  that can only be taken afterwards is not one (*Roccaforte v. Jefferson
  County*, 341 S.W.3d 919 (Tex. 2011), post-suit notice). -/
  dueBeforeSuit : Bool
  /-- The statute itself says missing it deprives the court of jurisdiction. -/
  statuteSaysJurisdictional : Bool := false
  deriving DecidableEq, Repr

/-- "Statutory prerequisites to a suit". -/
def isStatutoryPrerequisite (r : Requirement) : Bool :=
  r.inStatute && r.required && r.dueBeforeSuit

/-- "Statutory prerequisites to a suit, including the provision of notice, are
jurisdictional requirements in all suits against a governmental entity."
Added September 1, 2005. Before that day only the condition's own statute could
make it jurisdictional (*Loutzenhiser*, 140 S.W.3d 351 (Tex. 2004), held Tort
Claims Act notice was not). `ruled` is the day of the ruling. -/
def jurisdictional (r : Requirement) (againstGovernment : Bool) (ruled : Day) : Bool :=
  r.statuteSaysJurisdictional ||
    (decide (date 2005 9 1 ≤ ruled) && againstGovernment && isStatutoryPrerequisite r)

/-! ## 2. § 51.014(a): appeal by right from an interlocutory order -/

/-- The court that signed the order. -/
inductive TrialCourt where
  | district | countyAtLaw | statutoryProbate | county | business | justice
  deriving DecidableEq, Repr

/-- The courts (a) lists. Statutory probate courts were added in 2013 and the
business court in 2025. -/
def a_listedCourt (signed : Day) : TrialCourt → Bool
  | .district | .countyAtLaw | .county => true
  | .statutoryProbate => decide (date 2013 9 1 ≤ signed)
  | .business => decide (date 2025 9 1 ≤ signed)
  | .justice => false

/-- Who filed the motion. -/
inductive Movant where
  /-- An officer or employee of the state or a political subdivision, moving as
  an individual. -/
  | publicServant
  /-- A commissioned peace officer of a private university (held an officer of
  the state, *University of the Incarnate Word v. Redus*, 2020). -/
  | privateUniversityOfficer
  /-- An official sued in an official capacity, which is a suit against the
  office's government (*Texas A&M v. Koseoglu*, 233 S.W.3d 835 (Tex. 2007)). -/
  | officialCapacity
  | stateOrAgency | county | municipality | schoolDistrict | specialDistrict
  | publicUniversity | municipalDevelopmentCorporation
  /-- *LTTS Charter School v. C2 Construction*, 342 S.W.3d 73 (Tex. 2011). -/
  | openEnrollmentCharterSchool
  /-- A private university, sued over its police department (*Redus*, 2020). -/
  | privateUniversityPolice
  /-- The Electric Reliability Council of Texas (*ERCOT v. Panda*, 2023). -/
  | ercot
  /-- "an emergency service organization" (§ 101.001(3)(C)) of the kind in
  § 101.001(1)(A): a volunteer fire department, rescue squad or emergency medical
  services provider that is operated by its members and exempt from state taxes
  by being listed as exempt under Tax Code § 151.310 or § 171.083. -/
  | emergencyServiceOrganization
  /-- An emergency service organization of the kind in § 101.001(1)(B): a local
  emergency management or homeland security organization formed and operated as a
  state resource under the statewide homeland security strategy and responsive to
  the Division of Emergency Management in an all-hazards program. One that is
  also a part of a city or county is entered as that. -/
  | localEmergencyOrganization
  /-- A member of the electronic or print media, acting as such. -/
  | media
  /-- A person whose communication appears in or is published by the media. -/
  | quotedByMedia
  | electricUtility | contractor
  | privateParty
  deriving DecidableEq, Repr

/-- "a governmental unit as that term is defined in Section 101.001", as far as
the kinds of party above settle it. `accrued` is the day the cause of action
accrued: S.B. 1560 (2011), which added § 101.001(1)(B), "applies only to a cause
of action that accrues on or after" June 17, 2011. -/
def Movant.isGovernmentalUnit (m : Movant) (accrued : Day) : Bool :=
  match m with
  | .officialCapacity | .stateOrAgency | .county | .municipality | .schoolDistrict
  | .specialDistrict | .publicUniversity | .municipalDevelopmentCorporation
  | .openEnrollmentCharterSchool | .privateUniversityPolice | .ercot
  | .emergencyServiceOrganization => true
  | .localEmergencyOrganization => decide (date 2011 6 17 ≤ accrued)
  | _ => false

/-- An individual officer or employee, for (a)(5). -/
def Movant.isIndividualPublicServant : Movant → Bool
  | .publicServant | .privateUniversityOfficer => true
  | _ => false

/-- What the trial court was asked to do. -/
inductive Motion where
  | appointReceiverOrTrustee
  /-- To vacate an order that appointed a receiver or trustee. -/
  | vacateReceivership
  /-- To remove an executor: not a receiver or trustee (*De Ayala v. Mackie*,
  193 S.W.3d 575 (Tex. 2006)). -/
  | removeExecutor
  /-- To certify a class under Rule 42. -/
  | classCertification
  | strikeDerivativeClaim
  | temporaryInjunction
  | dissolveTemporaryInjunction
  | summaryJudgment
  | specialAppearance
  | pleaToJurisdiction
  /-- A motion to dismiss not named by another constructor, such as one under
  § 101.106(e). -/
  | dismissal
  /-- § 74.351(b): dismiss a health care claim for want of an adequate report. -/
  | healthCareDismissal
  /-- § 74.351(l): challenge the adequacy of an expert report. -/
  | reportAdequacy
  | dismissal90_007
  /-- § 27.003, the anti-SLAPP motion. -/
  | tcpaDismissal
  /-- A municipality's motion in an action under Loc. Gov't Code § 54.012(6) or
  § 214.0012, the municipality having 500,000 people or more. -/
  | largeCityStructureMotion
  | preliminaryDetermination74_353
  | objection148_003d
  | motion148_003f
  | motion402_103d
  | compelArbitration
  | discovery
  | other
  deriving DecidableEq, Repr

/-- What the motion argued, whatever it was called. -/
structure Grounds where
  /-- The governmental unit's immunity from suit. -/
  governmentalImmunity : Bool := false
  /-- An individual's immunity (official, qualified, § 101.106). -/
  individualImmunity : Bool := false
  /-- Standing, ripeness or mootness. -/
  justiciability : Bool := false
  /-- An unexhausted administrative remedy or an agency's exclusive jurisdiction. -/
  agencyFirst : Bool := false
  /-- A missed condition of suit; § 311.034 decides whether it is jurisdictional. -/
  missed : Option Requirement := none
  /-- The motion is based in whole or in part on a claim against or defense by a
  member of the media acting as such, or a person quoted by it, arising under
  the free speech or press clauses or Chapter 73. -/
  mediaFreeSpeech : Bool := false
  section97002 : Bool := false
  /-- A claim against an electric utility subject to § 75.0022. -/
  section75_0022 : Bool := false
  /-- Any other objection to the trial court's subject-matter jurisdiction put
  by a plea to the jurisdiction, even one the other side says goes to the merits
  (*Paxton v. City of Austin*, 2026: the State's "issuer" point). A missed
  condition of suit goes in `missed`, not here. -/
  otherJurisdictional : Bool := false
  deriving DecidableEq, Repr

/-- What the trial court did. `denied` includes a denial in part. -/
inductive Outcome where
  | granted | denied
  /-- No order: the court did not rule. -/
  | notRuled
  deriving DecidableEq, Repr

/-- An interlocutory order of a trial court. -/
structure Order where
  signed : Day
  /-- The day the action was filed. -/
  actionFiled : Day
  /-- The day the cause of action accrued, read only for
  `.localEmergencyOrganization`. With none given, `actionFiled` is used: give it
  for a suit filed on or after June 17, 2011 on an earlier cause of action. -/
  accrued : Option Day := none
  court : TrialCourt := .district
  familyCode : Bool := false
  motion : Motion
  movant : Movant := .privateParty
  grounds : Grounds := {}
  outcome : Outcome
  /-- (a)(9): an expert report had been served within the statutory time. -/
  reportServed : Bool := false
  /-- (a)(9): the order also grants an extension under § 74.351(c). -/
  extensionGranted : Bool := false
  /-- The order requires a party to perform according to the relief the suit
  demands. -/
  ordersDemandedRelief : Bool := false
  /-- The order operates while the suit is pending. -/
  operatesPendingSuit : Bool := false
  deriving DecidableEq, Repr

def Order.accrualDay (o : Order) : Day := o.accrued.getD o.actionFiled
def Order.governmentalMovant (o : Order) : Bool := o.movant.isGovernmentalUnit o.accrualDay
def Order.ruled (o : Order) : Bool := o.outcome != .notRuled
def Order.denies (o : Order) : Bool := o.outcome == .denied
def Order.grants (o : Order) : Bool := o.outcome == .granted
def Order.since (o : Order) (y m d : Nat) : Bool := decide (date y m d ≤ o.signed)
def Order.filedSince (o : Order) (y m d : Nat) : Bool := decide (date y m d ≤ o.actionFiled)

/-- Does the motion challenge the court's jurisdiction over a governmental unit? -/
def challengesJurisdiction (o : Order) : Bool :=
  o.grounds.governmentalImmunity || o.grounds.justiciability || o.grounds.agencyFirst ||
    o.grounds.otherJurisdictional ||
    (match o.grounds.missed with
     | none => false
     | some r => jurisdictional r o.governmentalMovant o.signed)

/-- "(1) appoints a receiver or trustee" -/
def a1 (o : Order) : Bool := o.motion == .appointReceiverOrTrustee && o.grants

/-- "(2) overrules a motion to vacate an order that appoints a receiver or trustee" -/
def a2 (o : Order) : Bool := o.motion == .vacateReceivership && o.denies

/-- "(3) certifies or refuses to certify a class in a suit brought under Rule 42" -/
def a3 (o : Order) : Bool := o.motion == .classCertification && o.ruled

/-- "(4) grants or refuses a temporary injunction or grants or overrules a
motion to dissolve a temporary injunction", including an order that functions
as one. -/
def a4 (o : Order) : Bool :=
  o.ruled &&
    (o.motion == .temporaryInjunction || o.motion == .dissolveTemporaryInjunction ||
      (o.ordersDemandedRelief && o.operatesPendingSuit))

/-- "(5) denies a motion for summary judgment that is based on an assertion of
immunity by an individual who is an officer or employee of the state or a
political subdivision": any procedural vehicle (*Graham*). -/
def a5 (o : Order) : Bool :=
  o.since 1989 6 14 && o.denies && o.movant.isIndividualPublicServant &&
    o.grounds.individualImmunity

/-- "(6) denies a motion for summary judgment that is based in whole or in part
upon a claim against or defense by a member of the electronic or print media
... or a person whose communication appears in or is published by" it, on free
speech or press grounds. The whole order is then appealed, other grounds
included (*Dallas Symphony v. Reyes*, 571 S.W.3d 753 (Tex. 2019)).

A choice: the words turn on whose claim or defense the motion is based on, not on
who filed it ((13), (14) and (17) say "filed by"), so a plaintiff's denied motion
on its claim against the media is within (6) (`CaseLaw.whoMayAppealMedia`). -/
def a6 (o : Order) : Bool :=
  o.since 1993 9 1 && o.motion == .summaryJudgment && o.denies && o.grounds.mediaFreeSpeech

/-- "(7) grants or denies the special appearance of a defendant under Rule
120a ..., except in a suit brought under the Family Code" -/
def a7 (o : Order) : Bool :=
  o.since 1997 6 20 && o.motion == .specialAppearance && o.ruled && !o.familyCode

/-- "(8) grants or denies a plea to the jurisdiction by a governmental unit":
a plea in substance, whether styled plea, summary judgment or dismissal. -/
def a8 (o : Order) : Bool :=
  o.since 1997 6 20 && o.ruled && o.governmentalMovant && challengesJurisdiction o

/-- "(9) denies all or part of the relief sought by a motion under Section
74.351(b), except that an appeal may not be taken from an order granting an
extension". A denial coupled with an extension for a served report goes with
the extension (*Ogletree*). -/
def a9 (o : Order) : Bool :=
  o.filedSince 2003 9 1 && o.motion == .healthCareDismissal && o.denies &&
    !(o.extensionGranted && o.reportServed)

/-- "(10) grants relief sought by a motion under Section 74.351(l)" -/
def a10 (o : Order) : Bool :=
  o.filedSince 2003 9 1 && o.motion == .reportAdequacy && o.grants

/-- "(11) denies a motion to dismiss filed under Section 90.007" -/
def a11 (o : Order) : Bool := o.since 2005 9 1 && o.motion == .dismissal90_007 && o.denies

/-- "(12) denies a motion to dismiss filed under Section 27.003" -/
def a12 (o : Order) : Bool := o.since 2013 6 14 && o.motion == .tcpaDismissal && o.denies

/-- "(13) denies a motion for summary judgment filed by an electric utility
regarding liability in a suit subject to Section 75.0022" -/
def a13 (o : Order) : Bool :=
  o.since 2013 5 16 && o.motion == .summaryJudgment && o.denies &&
    o.movant == .electricUtility && o.grounds.section75_0022

/-- "(14) denies a motion filed by a municipality with a population of 500,000
or more in an action filed under Section 54.012(6) or 214.0012" -/
def a14 (o : Order) : Bool :=
  o.since 2019 6 14 && o.motion == .largeCityStructureMotion && o.denies &&
    o.movant == .municipality

/-- "(15) makes a preliminary determination on a claim under Section 74.353" -/
def a15 (o : Order) : Bool :=
  o.filedSince 2021 9 1 && o.motion == .preliminaryDetermination74_353 && o.ruled

/-- "(16) overrules an objection filed under Section 148.003(d) or denies all or
part of the relief sought by a motion under Section 148.003(f)" -/
def a16 (o : Order) : Bool :=
  o.since 2021 6 14 && o.denies &&
    (o.motion == .objection148_003d || o.motion == .motion148_003f)

/-- "(17) grants or denies a motion for summary judgment filed by a contractor
based on Section 97.002" -/
def a17 (o : Order) : Bool :=
  o.since 2021 6 16 && o.motion == .summaryJudgment && o.ruled &&
    o.movant == .contractor && o.grounds.section97002

/-- "(18) grants or denies a motion filed under Section 402.103(d), Government
Code" -/
def a18 (o : Order) : Bool := o.since 2025 9 1 && o.motion == .motion402_103d && o.ruled

/-- The subdivisions of (a) the order falls within, by their current numbers. -/
def subdivisions (o : Order) : List Nat :=
  if a_listedCourt o.signed o.court then
    ([(1, a1 o), (2, a2 o), (3, a3 o), (4, a4 o), (5, a5 o), (6, a6 o), (7, a7 o),
      (8, a8 o), (9, a9 o), (10, a10 o), (11, a11 o), (12, a12 o), (13, a13 o),
      (14, a14 o), (15, a15 o), (16, a16 o), (17, a17 o), (18, a18 o)].filter (·.2)).map (·.1)
  else []

/-- "A person may appeal from an interlocutory order": by right, under (a). -/
def appealableByRight (o : Order) : Bool := !(subdivisions o).isEmpty

/-- Is a complaint about the order lost by not taking the interlocutory appeal?
"may", not must (*Hernandez v. Ebrom*). -/
def a_forfeitedIfNotAppealed (_ : Order) : Bool := false

/-! ## 3. § 51.014(b)–(c): what the appeal stays -/

/-- (c): the dates that decide whether a motion under (a)(5), (7) or (8) was
filed early enough to stay the case. -/
structure Timing where
  /-- "a date set by the trial court in a scheduling order" -/
  schedulingDate : Option Day := none
  /-- "(A) the original answer" -/
  originalAnswer : Day
  /-- "(B) the first other responsive pleading", if any. -/
  otherResponsive : Option Day := none
  /-- "(C)": the responsive pleading raising the defense to a new cause of
  action in an amended petition. -/
  newClaimResponse : Option Day := none
  /-- The motion was both filed and set for submission or hearing by this day. -/
  filedAndRequested : Day
  /-- The legal holidays, for Gov't Code § 311.014(b). -/
  holidays : List Day := []
  deriving Repr

/-- Gov't Code § 311.014(b), applied to this code by CP § 1.002: "If the last day
of any period is a Saturday, Sunday, or legal holiday, the period is extended to
include the next day that is not a Saturday, Sunday, or legal holiday." -/
def periodEnds (holidays : List Day) (last : Day) : Day :=
  last.rollPast fun d => isWeekend d || holidays.contains d

/-- "(2) the 180th day after the date the defendant files" the pleading. Where
both an answer and another responsive pleading were filed, the first of them is
used (`CaseLaw.whichPleading`). A 180th day that is a Saturday, Sunday or legal
holiday is extended (`periodEnds`). -/
def c2_day (t : Timing) : Day :=
  let first := match t.otherResponsive with
    | some r => if r ≤ t.originalAnswer then r else t.originalAnswer
    | none => t.originalAnswer
  let base := match t.newClaimResponse with
    | some n => n
    | none => first
  periodEnds t.holidays (base.plus 180)

/-- "not later than the later of" (1) and (2). The scheduling-order date is a day
the court names, not a period counted, and is used as given. -/
def c_deadline (t : Timing) : Day :=
  match t.schedulingDate with
  | some s => s.later (c2_day t)
  | none => c2_day t

def c_timely (t : Timing) : Bool := decide (t.filedAndRequested ≤ c_deadline t)

/-- (b), first sentence: an appeal under (a), "other than an appeal under
Subsection (a)(4) or in a suit brought under the Family Code, stays the
commencement of a trial". There was no stay before June 20, 1997; the (a)(4)
exception dates from September 1, 2001 and the Family Code one from 2013.

The (a)(4) exception is for the appeal under (a)(4) only: an order also appealable
under another subdivision is answered for the appeal under that one. -/
def b_staysTrial (o : Order) (t : Option Timing := none) : Bool :=
  let subs := subdivisions o
  o.since 1997 6 20 && !subs.isEmpty &&
    !(o.since 2001 9 1 && subs.all (· == 4)) &&
    !(o.since 2013 9 1 && o.familyCode) &&
    -- (c): a late (a)(5), (7) or (8) motion, denied, brings no stay
    !(o.filedSince 2003 9 1 && o.denies &&
      (subs.contains 5 || subs.contains 7 || subs.contains 8) &&
      (match t with | some t => !c_timely t | none => false))

/-- (b), second sentence: "An interlocutory appeal under Subsection (a)(3),
(5), (8), or (12) also stays all other proceedings".

A choice: "also" and "other" build on the first sentence's stay of trial, so where
that sentence gives none (a Family Code suit) this one gives none either; its own
words state no Family Code exception (`CaseLaw.familyCodeOtherProceedings`). -/
def b_staysAll (o : Order) (t : Option Timing := none) : Bool :=
  let subs := subdivisions o
  o.filedSince 2003 9 1 && b_staysTrial o t &&
    (subs.contains 3 || subs.contains 5 || subs.contains 8 ||
      (o.since 2013 6 14 && subs.contains 12))

/-- May the court of appeals lift the statutory stay so the trial court can act?
No (*In re Geomet Recycling*, 578 S.W.3d 82 (Tex. 2019)). -/
def b_appealsCourtMayLiftStay (_ : Order) : Bool := false

/-! ## 4. § 51.014(d)–(h): the permissive appeal -/

/-- A request to appeal an order that is not otherwise appealable. -/
structure Permissive where
  /-- The day the trial court signed the order to be appealed. -/
  signed : Day
  actionFiled : Day
  court : TrialCourt := .district
  familyCode : Bool := false
  /-- The trial court's written order permits the appeal. -/
  writtenPermission : Bool
  /-- The legal holidays, for the 15 days of (f). -/
  holidays : List Day := []
  /-- Before 2011: every party agreed to the order and that the question
  controls with room for disagreement. -/
  allPartiesAgree : Bool := false
  /-- The question can be decided without resolving disputed facts. -/
  questionOfLaw : Bool
  /-- The answer decides a claim or defense, or otherwise steers the case. -/
  controlsTheCase : Bool
  /-- Courts have answered it differently. (*Shumway v. State*, 2026, took a
  showing that courts of other states had.) -/
  courtsDisagree : Bool := false
  /-- There is a substantial ground for concluding the trial court's ruling is
  at odds with binding precedent (*Helena Chemical v. Bales*, 2026). -/
  atOddsWithPrecedent : Bool := false
  /-- No Texas appellate authority answers it. -/
  firstImpression : Bool := false
  /-- A substantial ground for difference of opinion on some other basis, such
  as a finding that does not say what it rests on. The statute names no list. -/
  otherSubstantialGround : Bool := false
  /-- An immediate answer could end or substantially shorten the litigation. -/
  couldAdvanceEnd : Bool
  deriving Repr

/-- "(1) the order to be appealed involves a controlling question of law as to
which there is a substantial ground for difference of opinion" (a question of
first impression counts here; see `CaseLaw.firstImpression`). The statute does
not say what makes a ground substantial: the fields name common ones, and
`otherSubstantialGround` takes any other. -/
def d1 (p : Permissive) : Bool :=
  p.questionOfLaw && p.controlsTheCase &&
    (p.courtsDisagree || p.atOddsWithPrecedent || p.firstImpression ||
      p.otherSubstantialGround)

/-- "(2) an immediate appeal from the order may materially advance the ultimate
termination of the litigation" -/
def d2 (p : Permissive) : Bool := p.couldAdvanceEnd

/-- (d) as it stands, for actions filed from September 1, 2011, with (d-1):
"Subsection (d) does not apply to an action brought under the Family Code."
Older actions: the parties' agreement was needed; added for suits filed from
September 1, 2001 (*De Ayala v. Mackie*, stating the 2001 act's effective-date
clause), in district court only until June 18, 2005 (H.B. 1294, § 3(b), leaves
orders issued before that day under the old words). -/
def d_mayBePermitted (p : Permissive) : Bool :=
  p.writtenPermission &&
  if date 2011 9 1 ≤ p.actionFiled then
    !p.familyCode && d1 p && d2 p
  else
    decide (date 2001 9 1 ≤ p.actionFiled) && p.allPartiesAgree && d2 p &&
      (p.court == .district ||
        (decide (date 2005 6 18 ≤ p.signed) && (p.court == .countyAtLaw || p.court == .county)))

/-- (e): does the appeal stay the trial court? Now "(1) the parties agree to a
stay; or (2) the trial or appellate court orders a stay"; before the 2011
amendment both were needed. -/
def e_stayed (actionFiled : Day) (partiesAgree courtOrders : Bool) : Bool :=
  if date 2011 9 1 ≤ actionFiled then partiesAgree || courtOrders
  else partiesAgree && courtOrders

/-- (f): "not later than the 15th day after the date the trial court signs the
order to be appealed". A 15th day that is a Saturday, Sunday or legal holiday is
extended (`periodEnds`). -/
def f_timely (signed applied : Day) (holidays : List Day := []) : Bool :=
  decide (applied ≤ periodEnds holidays (signed.plus 15))

/-- (f): "An appellate court may accept". `some true` means it may, never that
it must (*Sabre Travel*, 567 S.W.3d 725 (Tex. 2019); *Industrial
Specialists*); `some false`, that it may not. `none`: the action predates the
2011 procedure, and no rule is given. -/
def f_mayAccept (p : Permissive) (applied : Day) : Option Bool :=
  if date 2011 9 1 ≤ p.actionFiled then
    some (d_mayBePermitted p && f_timely p.signed applied p.holidays)
  else none

/-- (g): a court of appeals that does not accept "shall state in its decision
the specific reason". -/
def g_mustStateReason (applied : Day) (accepted : Bool) : Bool :=
  decide (date 2023 9 1 ≤ applied) && !accepted

/-- (h): on de novo review, if "the requirements to permit an appeal under
Subsection (d) are satisfied, the court may direct the court of appeals to
accept the appeal." -/
def h_mayDirectAcceptance (p : Permissive) (applied : Day) : Bool :=
  decide (date 2023 9 1 ≤ applied) && d_mayBePermitted p

/-! ## 5. Government Code §§ 22.001 and 22.225: Supreme Court review -/

/-- How the court of appeals' decision stands against another. -/
structure Conflict where
  /-- A prior decision of another court of appeals or of the Supreme Court, on
  a question of law material to the decision. -/
  priorOnMaterialQuestion : Bool := true
  /-- The facts are so alike that one would operate to overrule the other if a
  single court had decided both. -/
  wouldOverrule : Bool := false
  /-- The decisions are inconsistent in a way that leaves the law uncertain or
  treats litigants unfairly until clarified. -/
  inconsistent : Bool := false
  deriving DecidableEq, Repr

/-- "holds differently". From September 1, 2003 (actions filed), § 22.001(e)
and § 22.225(e): "inconsistency ... that should be clarified"; before, the
decisions had to control one another (*Coastal v. Garza*, 979 S.W.2d 318). -/
def holdsDifferently (c : Conflict) (actionFiled : Day) : Bool :=
  c.priorOnMaterialQuestion &&
    if date 2003 9 1 ≤ actionFiled then c.inconsistent || c.wouldOverrule
    else c.wouldOverrule

/-- A case someone asks the Supreme Court to review. -/
structure Review where
  /-- The day the trial court signed the order or judgment appealed. -/
  orderSigned : Day
  actionFiled : Day
  criminalLawMatter : Bool := false
  interlocutory : Bool := false
  /-- The subdivisions of § 51.014(a) the appeal was taken under. -/
  under51_014a : List Nat := []
  /-- The appeal was permitted under § 51.014(d). -/
  permissive : Bool := false
  /-- "the justices of a court of appeals disagree on a question of law material
  to the decision" -/
  dissent : Bool := false
  conflict : Option Conflict := none
  /-- The case turns on the construction or validity of a statute (for former
  § 22.225(b)(1), also of a rule of procedure: *Awde v. Dabeit*, 1997). -/
  statuteConstruction : Bool := false
  stateRevenue : Bool := false
  railroadCommissionParty : Bool := false
  /-- The court considers the court of appeals erred in law and the error
  matters to the jurisprudence of the state (former (a)(6)). -/
  importantError : Bool := false
  /-- "the court determines that the appeal presents a question of law that is
  important to the jurisprudence of the state" -/
  importantQuestion : Bool := false
  /-- Appealed from a county court, or a district court where a county court
  would have had jurisdiction. -/
  countyCourtCase : Bool := false
  /-- A contested election for other than a state office. -/
  localElectionContest : Bool := false
  /-- A statute's validity is put in question by the decision. -/
  validityQuestioned : Bool := false
  /-- Another statute expressly gives the Supreme Court this appeal. -/
  anotherStatuteGrants : Bool := false
  /-- Another statute makes the court of appeals' judgment final. -/
  anotherStatuteMakesFinal : Bool := false
  /-- The order or judgment can be appealed at all: it is final, or a statute
  allows an appeal from it. -/
  appealableOrder : Bool := true
  /-- The day the petition for review was filed. It matters for an (a)(3) appeal
  in an action filed before September 1, 2003; if not given, the day the action
  was filed stands in, which allows no petition in such an action. -/
  petitionFiled : Option Day := none
  deriving Repr

/-- H.B. 1761 (2017) governs orders signed from September 1, 2017. -/
def Review.current (r : Review) : Bool := decide (date 2017 9 1 ≤ r.orderSigned)

/-- § 22.225(c): dissent or conflict keeps the Supreme Court's jurisdiction. -/
def c_exception (r : Review) : Bool :=
  r.dissent ||
    match r.conflict with
    | some c => holdsDifferently c r.actionFiled
    | none => false

/-- Former § 22.225(d): "A petition for review is allowed to the supreme court
for an appeal from an interlocutory order described by Section 51.014(a)(3),
(6), or (11)", "or (d)" being added in 2011.

* (6), media appeals, was allowed before 2003 (*Certain Underwriters v.
  Celebrity*, 1998, n.2; applied in *WFAA v. McLemore*, 1998). The day used,
  September 1, 1993, is that of ch. 855 in the section's source note; that
  act's text was not read.
* (3) was added by H.B. 4 (2003). Its § 1.05(a) applies the change to petitions
  for review filed from September 1, 2003 (*Farmers v. Lubin*, 222 S.W.3d 417,
  n.6), not to actions filed from that day.
* (11) from 2005, (d) from 2011. -/
def d_petitionAllowed (r : Review) : Bool :=
  (r.under51_014a.contains 6 && decide (date 1993 9 1 ≤ r.orderSigned)) ||
    (r.under51_014a.contains 3 &&
      decide (date 2003 9 1 ≤ r.petitionFiled.getD r.actionFiled)) ||
    (r.under51_014a.contains 11 && decide (date 2005 9 1 ≤ r.orderSigned)) ||
    (r.permissive && decide (date 2011 9 1 ≤ r.actionFiled))

/-- Former § 22.225(b)(3): "an appeal from an interlocutory order" is
"conclusive on the law and facts, and a petition for review is not allowed". -/
def b3_interlocutoryFinal (r : Review) : Bool :=
  r.interlocutory && !d_petitionAllowed r

/-- Former § 22.225(b)(1): county-court cases, unless a statute's construction
or validity is involved. -/
def b1_countyCourtFinal (r : Review) : Bool :=
  r.countyCourtCase && !r.statuteConstruction && !r.validityQuestioned

/-- Former § 22.225(b), contested elections (*Hill v. Miller*, 714 S.W.2d 313
(Tex. 1986)). -/
def b_electionFinal (r : Review) : Bool := r.localElectionContest && !r.validityQuestioned

/-- Is the court of appeals' judgment final, so no petition for review lies?
Former § 22.225(b) opened "Except as provided by Subsection (c) or (d)", so a
petition (d) allows is not barred by any of (b)(1)–(3). -/
def finalInCourtOfAppeals (r : Review) : Bool :=
  r.anotherStatuteMakesFinal ||
    (!r.current && !r.anotherStatuteGrants && !c_exception r && !d_petitionAllowed r &&
      (b3_interlocutoryFinal r || b1_countyCourtFinal r || b_electionFinal r))

/-- Former § 22.001(a)(1)–(6). -/
def a_formerGrounds (r : Review) : Bool :=
  r.dissent ||
  (match r.conflict with
   | some c => holdsDifferently c r.actionFiled
   | none => false) ||
  r.statuteConstruction || r.stateRevenue || r.railroadCommissionParty || r.importantError

/-- § 22.001(a): appellate jurisdiction by petition for review, "except in
criminal law matters", "of an appealable order or judgment of the trial courts"
(before 2017, cases brought to the courts of appeals "from appealable judgment
of the trial courts"). For orders signed from September 1, 2017, the one test
is then an important question of law; before, the six grounds, subject to
§ 22.225. -/
def supremeCourtHasJurisdiction (r : Review) : Bool :=
  !r.criminalLawMatter && !finalInCourtOfAppeals r &&
    (r.anotherStatuteGrants ||
      (r.appealableOrder &&
        if r.current then r.importantQuestion else a_formerGrounds r))

/-- Even when the appeal is final below, the Supreme Court "ha[s] jurisdiction
to determine whether the court of appeals has jurisdiction of the appeal"
(*Margulis*, 11 S.W.3d 186 (Tex. 2000)). -/
def mayDecideAppealsCourtsJurisdiction (criminalLawMatter : Bool) : Bool := !criminalLawMatter

/-- An order asked to be taken straight to the Supreme Court. -/
structure DirectAppeal where
  /-- The order grants or denies an interlocutory or permanent injunction. -/
  grantsOrDeniesInjunction : Bool
  /-- It does so on the ground of the constitutionality of a statute of this
  state (the court treats its disciplinary rules as statutes, *O'Quinn v. State
  Bar*, 763 S.W.2d 397 (Tex. 1988)). -/
  onConstitutionalGround : Bool
  deriving Repr

/-- § 22.001(c): "An appeal may be taken directly to the supreme court from an
order of a trial court granting or denying an interlocutory or permanent
injunction on the ground of the constitutionality of a statute of this state."
Otherwise "only if the appeal was first brought to the court of appeals". -/
def c_directAppeal (a : DirectAppeal) : Bool :=
  a.grantsOrDeniesInjunction && a.onConstitutionalGround

/-- What the Supreme Court is asked to decide about the evidence or the law. -/
inductive Issue where
  | questionOfLaw
  /-- Is there no evidence (or is the point established as a matter of law)? -/
  | legalSufficiency
  /-- Is the finding against the great weight of the evidence? -/
  | factualSufficiency
  /-- Did the court of appeals use the right standard for factual sufficiency? -/
  | standardUsedForFactualSufficiency
  deriving DecidableEq, Repr

/-- § 22.225(a): "A judgment of a court of appeals is conclusive on the facts of
the case in all civil cases." It leaves law, including the standard applied
(*Maritime Overseas v. Ellis*, 971 S.W.2d 402 (Tex. 1998)). -/
def a_supremeCourtMayDecide : Issue → Bool
  | .factualSufficiency => false
  | _ => true

/-! ## 6. Worked cases -/

/-- *Stary v. DeBord* (1998): striking a derivative claim is not a
class-certification ruling. -/
example : appealableByRight
    { signed := date 1996 5 1, actionFiled := date 1995 1 1,
      motion := .strikeDerivativeClaim, outcome := .granted } = false := by decide

/-- *Newman v. Obersteller* (1997): a coach's denied immunity motion. -/
example : subdivisions
    { signed := date 1995 8 1, actionFiled := date 1994 1 1, motion := .summaryJudgment,
      movant := .publicServant, grounds := { individualImmunity := true },
      outcome := .denied } = [5] := by decide

/-- *Thomas v. Long* (2006): a jurisdictional challenge inside a summary
judgment motion. -/
example : subdivisions
    { signed := date 2002 6 1, actionFiled := date 2002 1 1, motion := .summaryJudgment,
      movant := .officialCapacity, grounds := { agencyFirst := true },
      outcome := .denied } = [8] := by decide

/-- *Austin State Hospital v. Graham* (2011): doctors' § 101.106(e) motion. -/
example : subdivisions
    { signed := date 2009 6 1, actionFiled := date 2008 1 1, motion := .dismissal,
      movant := .publicServant, grounds := { individualImmunity := true },
      outcome := .denied } = [5] := by decide

/-- *De Ayala v. Mackie* (2006): refusing to remove an executor. -/
example : appealableByRight
    { signed := date 2003 6 1, actionFiled := date 2002 1 1, court := .county,
      motion := .removeExecutor, outcome := .denied } = false := by decide

/-- *Ogletree v. Matthews* (2007): denial coupled with an extension. -/
example : appealableByRight
    { signed := date 2005 6 1, actionFiled := date 2004 9 1, motion := .healthCareDismissal,
      outcome := .denied, reportServed := true, extensionGranted := true } = false := by decide

/-- *Paxton v. City of Austin* (2026): no ruling, no appeal. -/
example : appealableByRight
    { signed := date 2024 6 1, actionFiled := date 2024 1 1, motion := .pleaToJurisdiction,
      movant := .stateOrAgency, grounds := { governmentalImmunity := true },
      outcome := .notRuled } = false := by decide

/-- *Geomet* (2019): a denied anti-SLAPP motion stays everything. -/
example : b_staysAll
    { signed := date 2018 6 1, actionFiled := date 2017 9 1, motion := .tcpaDismissal,
      outcome := .denied } = true := by decide

/-- A temporary injunction appeal stays nothing (*Bienati*, 2024). -/
example : b_staysTrial
    { signed := date 2022 6 1, actionFiled := date 2022 1 1, motion := .temporaryInjunction,
      outcome := .granted } = false := by decide

/-- *Harley Channelview* (2024): an order to convey property before judgment. -/
example : subdivisions
    { signed := date 2021 9 1, actionFiled := date 2019 1 1, motion := .other,
      outcome := .granted, ordersDemandedRelief := true,
      operatesPendingSuit := true } = [4] := by decide

/-- *UT Southwestern v. Arancibia* (2010): missed notice in a suit filed before
the 2005 amendment, ruled on after it, supports a plea to the jurisdiction. -/
example : subdivisions
    { signed := date 2006 6 1, actionFiled := date 2002 1 1, motion := .pleaToJurisdiction,
      movant := .publicUniversity,
      grounds := { missed := some { inStatute := true, required := true,
                                    dueBeforeSuit := true } },
      outcome := .denied } = [8] := by decide

/-- *Loutzenhiser* (2004): the same plea before the amendment was not one. -/
example : appealableByRight
    { signed := date 2002 6 1, actionFiled := date 2001 1 1, motion := .pleaToJurisdiction,
      movant := .publicUniversity,
      grounds := { missed := some { inStatute := true, required := true,
                                    dueBeforeSuit := true } },
      outcome := .denied } = false := by decide

/-- *City of Madisonville v. Sims* (2020): a filing deadline. -/
example : jurisdictional
    { inStatute := true, required := true, dueBeforeSuit := true }
    true (date 2018 1 1) = true := by decide

/-- *Roccaforte* (2011): notice due after filing. -/
example : jurisdictional
    { inStatute := true, required := true, dueBeforeSuit := false }
    true (date 2008 1 1) = false := by decide

/-- *San Jacinto River Authority v. Conroe* (2024): a contract's mediation
clause is no statutory prerequisite. -/
example : jurisdictional
    { inStatute := false, required := true, dueBeforeSuit := true }
    true (date 2021 1 1) = false := by decide

/-- *Rolling Plains v. Aspermont* (2011): "person" in a statute that works
without reaching governments. -/
example : waivesImmunity { reliesOnPerson := true } = false := by decide

/-- *Gross v. Innes* (1998): immunity appeal, no dissent, no real conflict. -/
example : supremeCourtHasJurisdiction
    { orderSigned := date 1995 6 1, actionFiled := date 1994 1 1, interlocutory := true,
      under51_014a := [5], conflict := some {} } = false := by decide

/-- *Wadewitz v. Montgomery* (1997): the same appeal with a dissent. -/
example : supremeCourtHasJurisdiction
    { orderSigned := date 1995 6 1, actionFiled := date 1994 1 1, interlocutory := true,
      under51_014a := [5], dissent := true } = true := by decide

/-- *Deloitte & Touche* (1997): class certification was then final below. -/
example : finalInCourtOfAppeals
    { orderSigned := date 1996 1 1, actionFiled := date 1995 1 1, interlocutory := true,
      under51_014a := [3] } = true := by decide

/-- *Town of Shady Shores v. Swanson* (2019): order signed in 2015, conflict. -/
example : supremeCourtHasJurisdiction
    { orderSigned := date 2015 10 21, actionFiled := date 2014 1 1, interlocutory := true,
      under51_014a := [8], conflict := some { inconsistent := true } } = true := by decide

/-- *De Ayala v. Mackie* (2006): no permissive appeal in a suit filed in 2000,
whenever the order was signed. -/
example : d_mayBePermitted
    { signed := date 2002 6 1, actionFiled := date 2000 8 3, writtenPermission := true,
      allPartiesAgree := true, questionOfLaw := true, controlsTheCase := true,
      couldAdvanceEnd := true } = false := by decide

/-- *WFAA v. McLemore* (1998): a petition in a media appeal before 2003. -/
example : finalInCourtOfAppeals
    { orderSigned := date 1996 6 1, actionFiled := date 1994 6 1, interlocutory := true,
      under51_014a := [6] } = false := by decide

/-- *Farmers v. Lubin* (2007): certification appeal in an older suit, petition
filed in 2005. -/
example : d_petitionAllowed
    { orderSigned := date 2003 3 1, actionFiled := date 2002 12 1, interlocutory := true,
      under51_014a := [3], petitionFiled := some (date 2005 3 1) } = true := by decide

/-- *State Farm v. Lopez* (2004): the same route, petition filed before the
2003 amendment took effect. -/
example : d_petitionAllowed
    { orderSigned := date 1999 9 1, actionFiled := date 1998 6 1, interlocutory := true,
      under51_014a := [3], petitionFiled := some (date 2002 6 1) } = false := by decide

/-- *In re Jorden* (2008): a conflict over an order that cannot be appealed. -/
example : supremeCourtHasJurisdiction
    { orderSigned := date 2005 6 1, actionFiled := date 2005 5 1, interlocutory := true,
      appealableOrder := false, conflict := some { wouldOverrule := true } } = false := by decide

/-- *Paxton v. City of Austin* (2026): had the State's "issuer" plea been
denied. -/
example : subdivisions
    { signed := date 2024 6 1, actionFiled := date 2023 6 1, motion := .pleaToJurisdiction,
      movant := .stateOrAgency, grounds := { otherJurisdictional := true },
      outcome := .denied } = [8] := by decide

/-- (b)(1) county-court finality yields to (d): a media appeal from a county
court at law. -/
example :
    let r : Review :=
      { orderSigned := date 2010 6 1, actionFiled := date 2009 1 1, interlocutory := true,
        under51_014a := [6], countyCourtCase := true, importantError := true }
    finalInCourtOfAppeals r = false ∧ supremeCourtHasJurisdiction r = true := by decide

/-- (a)(6): the plaintiff's motion on its claim against a newspaper. -/
example : subdivisions
    { signed := date 2024 6 1, actionFiled := date 2024 1 1, motion := .summaryJudgment,
      grounds := { mediaFreeSpeech := true }, outcome := .denied } = [6] := by decide

/-- (a)(8): a volunteer fire department is an emergency service organization. -/
example : subdivisions
    { signed := date 2024 6 1, actionFiled := date 2024 1 1, motion := .pleaToJurisdiction,
      movant := .emergencyServiceOrganization, grounds := { governmentalImmunity := true },
      outcome := .denied } = [8] := by decide

/-- (a)(8) and § 101.001(1)(B): a local emergency management organization is a
governmental unit only for a cause of action accruing from June 17, 2011. -/
example :
    let o : Order :=
      { signed := date 2012 6 1, actionFiled := date 2012 1 1, motion := .pleaToJurisdiction,
        movant := .localEmergencyOrganization, grounds := { governmentalImmunity := true },
        outcome := .denied }
    subdivisions { o with accrued := some (date 2011 6 16) } = [] ∧
      subdivisions { o with accrued := some (date 2011 6 17) } = [8] := by decide

/-- One order denying an immunity plea and working as a temporary injunction: the
(a)(8) appeal stays everything. -/
example :
    let o : Order :=
      { signed := date 2024 6 1, actionFiled := date 2024 1 1, motion := .pleaToJurisdiction,
        movant := .municipality, grounds := { governmentalImmunity := true },
        outcome := .denied, ordersDemandedRelief := true, operatesPendingSuit := true }
    subdivisions o = [4, 8] ∧ b_staysTrial o = true ∧ b_staysAll o = true := by decide

/-- The reading of (b) for a Family Code suit (`CaseLaw.familyCodeOtherProceedings`). -/
example :
    let o : Order :=
      { signed := date 2024 6 1, actionFiled := date 2024 1 1, familyCode := true,
        motion := .pleaToJurisdiction, movant := .stateOrAgency,
        grounds := { governmentalImmunity := true }, outcome := .denied }
    subdivisions o = [8] ∧ b_staysAll o = false := by decide

/-- (c)(2): the 180th day after January 8, 2024 is Saturday, July 6, so Monday,
July 8 is in time, and the next day is not. -/
example :
    let t : Timing := { originalAnswer := date 2024 1 8, filedAndRequested := date 2024 7 8 }
    c_timely t = true ∧ c_timely { t with filedAndRequested := date 2024 7 9 } = false ∧
      c_timely { t with filedAndRequested := date 2024 7 9, holidays := [date 2024 7 8] } = true := by
  decide

/-- (f): signed Friday, June 7, 2024; day 15 is a Saturday, so Monday the 24th is
in time, the 25th only if the 24th is a holiday. -/
example : f_timely (date 2024 6 7) (date 2024 6 24) = true ∧
    f_timely (date 2024 6 7) (date 2024 6 25) = false ∧
    f_timely (date 2024 6 7) (date 2024 6 25) [date 2024 6 24] = true := by decide

/-! ## 7. What follows from the words -/

/-- With no appealable order or judgment, only another statute can give the
Supreme Court the case. -/
theorem no_review_without_appealable_order (r : Review) (h : r.appealableOrder = false)
    (g : r.anotherStatuteGrants = false) : supremeCourtHasJurisdiction r = false := by
  simp [supremeCourtHasJurisdiction, h, g]

/-- An order of a justice court is never appealable under (a). -/
theorem justice_court_not_listed (o : Order) (h : o.court = .justice) :
    appealableByRight o = false := by
  simp [appealableByRight, subdivisions, a_listedCourt, h]

/-- "person" adds nothing: the outcome does not depend on relying on it. -/
theorem person_adds_nothing (w : Waiver) (b : Bool) :
    waivesImmunity { w with reliesOnPerson := b } = waivesImmunity w := rfl

/-- A suit not against a governmental entity gets nothing from § 311.034. -/
theorem private_suit_unaffected (r : Requirement) (d : Day) :
    jurisdictional r false d = r.statuteSaysJurisdictional := by
  simp [jurisdictional]

/-- The direct-appeal route needs an injunction ruling: a declaratory judgment
on constitutionality is not enough. -/
theorem no_direct_appeal_without_injunction (c : Bool) :
    c_directAppeal { grantsOrDeniesInjunction := false, onConstitutionalGround := c }
      = false := rfl

/-- For orders signed from September 1, 2017, being interlocutory no longer
matters to finality. -/
theorem current_finality_is_only_by_other_statute (r : Review) (h : r.current = true) :
    finalInCourtOfAppeals r = r.anotherStatuteMakesFinal := by
  simp [finalInCourtOfAppeals, h]

/-! ## 8. Questions for case law -/

namespace CaseLaw

def whichPleading : OpenQuestion where
  sections := [(.CP, "51.014")]
  question := "When a defendant filed both an original answer and another responsive \
    pleading, from which do the 180 days of § 51.014(c)(2) run?"
  assumed := "From whichever was filed first (`c2_day`)."

theorem whichPleading_settled : Settled whichPleading := sorry

def firstImpression : OpenQuestion where
  sections := [(.CP, "51.014")]
  question := "Is a question of law with no appellate authority either way one on which \
    there is a substantial ground for difference of opinion under § 51.014(d)(1)?"
  assumed := "Yes (`d1`)."

theorem firstImpression_settled : Settled firstImpression := sorry

def venueAsPrerequisite : OpenQuestion where
  sections := [(.GV, "311.034")]
  question := "Is a mandatory venue provision in a statute a prerequisite to suit, so that \
    filing in the wrong county defeats jurisdiction over a governmental entity? Two \
    justices called this far from settled (Six Brothers v. TWC, 2025)."
  assumed := "Yes, if it is a statute's requirement to be met by the filing \
    (`isStatutoryPrerequisite`)."

def venueAsPrerequisite_ruling : Ruling venueAsPrerequisite where
  citation := "Six Brothers Concrete Pumping, LLC v. Tex. Workforce Comm'n, 679 S.W.3d 746 (Tex. \
    App.—Houston [1st Dist.] 2023, pet. denied)"
  opinion := 9394411
  court := .appeals
  words := "In this issue of first impression, we conclude the mandatory venue requirement in Chapter \
    61 of the Labor Code is a statutory prerequisite to suit, making failure to adhere to it a \
    jurisdictional bar to suit."
  holding := "The mandatory venue requirement of Lab. Code § 61.062(d) ('must be brought') is a \
    statutory prerequisite to suit, so filing in the wrong county is a jurisdictional bar in a \
    suit against the governmental entity. Scott v. Presidio ISD (Austin 2008), rev'd on other \
    grounds, held the same for an Education Code venue requirement. Dallas has said the \
    contrary of § 61.062(d): Kshatrya (2003, before the 2005 amendment) and a 2011 footnote in \
    Tex. Underground that does not address § 311.034. Justices Young and Busby, concurring in \
    the Supreme Court's 2025 denial of rehearing, called the issues far from settled."
  changed := false
  currency := "Gov't Code sec. 311.034 has not been amended since 2005, nor has Lab. Code sec. 61.062."

def whoMayAppealMedia : OpenQuestion where
  sections := [(.CP, "51.014")]
  question := "Does § 51.014(a)(6) reach a denied summary-judgment motion that someone \
    other than the media member or quoted person filed, such as a plaintiff's motion on \
    its claim against a newspaper? Dallas Symphony v. Reyes (2019) spoke in passing of \
    the subsection as allowing an appeal by those persons; the point was not in issue."
  assumed := "Yes: the words turn on what the motion is based on (`a6`)."

theorem whoMayAppealMedia_settled : Settled whoMayAppealMedia := sorry

def familyCodeOtherProceedings : OpenQuestion where
  sections := [(.CP, "51.014")]
  question := "In a suit brought under the Family Code, does an appeal under \
    § 51.014(a)(3), (5), (8) or (12) stay all other proceedings, although the first \
    sentence of (b) gives no stay of trial?"
  assumed := "No: \"also stays all other proceedings\" adds to the first sentence's \
    stay (`b_staysAll`)."

theorem familyCodeOtherProceedings_settled : Settled familyCodeOtherProceedings := sorry

end CaseLaw

end TxLaw.Rules.CP.AppellateJurisdiction
