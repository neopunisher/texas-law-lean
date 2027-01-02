import TxLaw.Rules.Core

/-!
# Water Code §§ 5.115, 13.043 and 26.179: affected persons, rate appeals, water quality protection zones

From the official text as downloaded (current through 2025).

**Read this first about § 26.179.** The Supreme Court of Texas held the section,
as enacted in 1995, an unconstitutional delegation of legislative power to
private landowners (*FM Properties Operating Co. v. City of Austin*, 22 S.W.3d
868 (Tex. 2000)). The Legislature amended it in 1999, for plans or amendments
submitted on or after June 19, 1999; the Court did not decide the amended text,
and this file does not either (`CaseLaw.delegationAsAmended`). The definitions
give the zone no effect for an earlier plan and the words of the current text
for a later one.

**Modelled.**
* § 5.115, all of it: who is an affected person in a contested case (a); what
  the commission may consider and may not find on a matter referred under
  § 5.556 (a-1); notice of applications, the bar on a state agency contesting,
  notice to the School Land Board, Internet posting, contents (b)–(f); when an
  action is voidable (g). From § 5.556, subsections (c) and (f).
* § 13.043, all of it: who may appeal to the utility commission, by when and
  with how many signatures; the municipally owned utility's disclosures; what
  the commission hears, may order and must ensure; how long its rates last;
  notice of rate changes. From § 13.0431, the public interest condition of (a);
  from § 13.002, "Class A utility".
* § 26.179, all of it, (a)–(q).

**Dates.** The text is the current one. Dated where an amendment changes a
result here: S.B. 709 (2015) § 5 for § 5.115(a-1); H.B. 2694 (2011) § 10.05(a)
for the state agency sentence of § 5.115(b); S.B. 387 (2021) for § 13.043(b)(3)
and (b-4), with the filing window of its § 2; H.B. 872 (2021) for (b-2);
S.B. 317 (2023) for (g-1); S.B. 1169 (2025) for the public utility agency:
(b)(5), the words "other than a public utility agency" in (i), (i-1) and (j-1);
S.B. 740 (2025) for (f-1); the 1999 amendment of § 26.179 (ch. 1543,
§ 2) and H.B. 4559 (2023) for the population in § 26.179(o). Periods end under
Gov't Code § 311.014, which Water Code § 1.002(a) makes applicable: a last day
on a weekend or legal holiday is extended, the 20 years of § 26.179(j) among them.

**Not modelled.**
* The commission's rules on who is affected, on hearing requests and comment
  periods, and on notice; § 5.556(a), (b), (d), (e) and § 5.557.
* Older texts of § 13.043 not listed above: when appeals went to the Texas
  Natural Resource Conservation Commission or its successor, the 30-day notice
  period of (i) before 2011, the 30-day appeal for a Class A utility before it
  was added, the words of (g) before 2023 and of (j) before 2021.
* § 13.043(e)'s and (a)'s ratemaking itself: what rate is "just and
  reasonable", what methodology preserves financial integrity (findings).
* § 13.0431(b)–(f), §§ 13.044 and 13.046, and appeals outside § 13.043.
* The 1995 text of § 26.179 (no definitions give its older words), the water
  quality science of (b), commission fee schedules, and the other
  constitutional grounds FM Properties did not reach.

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.WA.RatesAndWaterQualityProtection

/-! ## Periods -/

/-- Gov't Code § 311.014(b): "If the last day of any period is a Saturday,
Sunday, or legal holiday, the period is extended". -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-- The last day of a period of `n` days after `trigger`: the first day is
excluded and the last included (§ 311.014(a)), and a closed last day is
extended (§ 311.014(b)). -/
def lastDayAfter (holiday : Holidays) (trigger : Day) (n : Nat) : Day :=
  (trigger.plus n).rollPast (closed holiday)

-- Thirty days after Thursday 5 June 2025 is a Saturday: Monday 7 July.
#guard lastDayAfter noHolidays (date 2025 6 5) 30 == date 2025 7 7
#guard lastDayAfter noHolidays (date 2025 6 2) 90 == date 2025 9 1
#guard lastDayAfter (fun d => d == date 2025 9 1) (date 2025 6 2) 90 == date 2025 9 2

/-! ## § 5.115(a): the affected person -/

/-- What the interest is related to: "a legal right, duty, privilege, power, or
economic interest". -/
inductive InterestIn where
  | legalRight | duty | privilege | power | economicInterest
  /-- None of the five. -/
  | other
  deriving DecidableEq, Repr

def InterestIn.listed : InterestIn → Bool
  | .other => false
  | _ => true

structure Interest where
  relatesTo : InterestIn
  /-- The interest is "personal justiciable". A finding: not defined. -/
  personalJusticiable : Bool
  /-- It is "affected by the administrative hearing". -/
  affectedByHearing : Bool
  /-- It is "common to members of the general public". -/
  commonToPublic : Bool
  deriving DecidableEq, Repr

/-- § 5.115(a): "a person who has a personal justiciable interest related to a
legal right, duty, privilege, power, or economic interest affected by the
administrative hearing. An interest common to members of the general public does
not qualify as a personal justiciable interest." The definition is "For the
purpose of an administrative hearing held by or for the commission involving a
contested case" and covers "affected person", "person affected" and "person who
may be affected". -/
def isAffectedPerson (i : Interest) : Bool :=
  i.relatesTo.listed && i.personalJusticiable && i.affectedByHearing && !i.commonToPublic

/-- A well owner next to the proposed discharge. -/
def neighbourWell : Interest :=
  { relatesTo := .economicInterest, personalJusticiable := true, affectedByHearing := true,
    commonToPublic := false }

#guard isAffectedPerson neighbourWell
#guard !isAffectedPerson { neighbourWell with commonToPublic := true }
#guard !isAffectedPerson { neighbourWell with relatesTo := .other }
#guard !isAffectedPerson { neighbourWell with affectedByHearing := false }

/-! ### S.B. 709 (2015) § 5: which law governs -/

structure PermitHistory where
  /-- The day the permit application was filed with the commission. -/
  applicationFiled : Day
  /-- The day a judicial proceeding challenging an act or decision made during
  the permit proceeding was initiated, if one was. -/
  judicialInitiated : Option Day := none
  /-- (c)(1): the application "is substantially similar to a permit application
  for which a draft permit has been issued and that was" filed before the Act
  and withdrawn at the applicant's request. -/
  similarToWithdrawn : Bool := false
  deriving DecidableEq, Repr

/-- The 2015 changes, (a-1)(1)–(2) among them, reach the application: filed "on
or after the effective date of this Act", September 1, 2015, and not saved to the
former law by § 5(c)(1), which speaks of one "filed after the effective date".

A choice: § 5(c)(1) is applied to an application filed after September 1, not on
it, as it says (`CaseLaw.withdrawnRefiledOnDay`).

A choice: the application's filing date decides even when a judicial proceeding
is initiated later. § 5(a)(2) applies the Act to a proceeding initiated on or
after September 1, 2015, and § 5(b) keeps the former law for an application filed
before it (`CaseLaw.laterJudicialProceeding`). -/
def amendments2015Apply (h : PermitHistory) : Bool :=
  date 2015 9 1 ≤ h.applicationFiled && !(h.similarToWithdrawn && date 2015 9 1 < h.applicationFiled)

#guard amendments2015Apply { applicationFiled := date 2015 9 1 }
#guard !amendments2015Apply { applicationFiled := date 2015 8 31 }
#guard !amendments2015Apply { applicationFiled := date 2016 1 4, similarToWithdrawn := true }
#guard amendments2015Apply { applicationFiled := date 2015 9 1, similarToWithdrawn := true }

/-- § 5(a)(2) and § 5(b) both speak to a proceeding initiated on or after
September 1, 2015 about an application filed before it. -/
def bothClausesSpeak (h : PermitHistory) : Bool :=
  h.applicationFiled < date 2015 9 1 && h.judicialInitiated.any (date 2015 9 1 ≤ ·)

#guard bothClausesSpeak { applicationFiled := date 2015 3 2, judicialInitiated := some (date 2016 3 2) }
#guard !bothClausesSpeak { applicationFiled := date 2015 3 2 }

def application2025 : PermitHistory := { applicationFiled := date 2025 2 3 }

/-! ## § 5.115(a-1): factors, and what the commission may not find -/

/-- Who submitted a report, affidavit, opinion or data. -/
inductive Submitter where
  | executiveDirector | applicant | hearingRequestor
  | someoneElse
  deriving DecidableEq, Repr

/-- The matter the commission looks at, (a-1)(1)(A)–(E). -/
inductive Factor where
  /-- (A): the merits, including whether the application meets the requirements
  for permit issuance. -/
  | merits
  /-- (B): "the likely impact of regulated activity on the health, safety, and
  use of the property of the hearing requestor". -/
  | impactOnRequestor
  /-- (C): the administrative record, including the application and supporting
  documentation. -/
  | administrativeRecord
  /-- (D): "the analysis and opinions of the executive director". -/
  | directorsAnalysis
  /-- (E): "any other expert reports, affidavits, opinions, or data submitted on
  or before any applicable deadline". `deadline` is `none` where none applies. -/
  | otherSubmission (by_ : Submitter) (submitted : Day) (deadline : Option Day)
  deriving DecidableEq, Repr

/-- (a-1)(1): "For a matter referred under Section 5.556, the commission: (1) may
consider" the five. S.B. 709 added all of (a-1), so only on an application its
changes reach. `false` means this subdivision does not grant it, which is all it
says: the former law is not modelled. -/
def mayConsider (referredUnder5556 : Bool) (h : PermitHistory) (f : Factor) : Bool :=
  referredUnder5556 && amendments2015Apply h &&
    match f with
    | .merits | .impactOnRequestor | .administrativeRecord | .directorsAnalysis => true
    | .otherSubmission s submitted deadline =>
      s != .someoneElse && deadline.all (fun d => decide (submitted ≤ d))

#guard mayConsider true application2025 .merits && !mayConsider false application2025 .merits
#guard !mayConsider true { applicationFiled := date 2014 2 3 } .merits
#guard mayConsider true application2025
  (.otherSubmission .applicant (date 2025 3 3) (some (date 2025 3 3)))
#guard !mayConsider true application2025
  (.otherSubmission .applicant (date 2025 3 4) (some (date 2025 3 3)))
#guard !mayConsider true application2025 (.otherSubmission .someoneElse (date 2025 3 1) none)

/-- The one asking for a contested case hearing. -/
inductive Requestor where
  | individual
  /-- "a group or association". `memberNamed`: its request identifies "by name
  and physical address" a member who "would be an affected person in the person's
  own right"; `requestTimely`: the request is timely. -/
  | group (memberNamed requestTimely : Bool)
  deriving DecidableEq, Repr

structure HearingRequest where
  requestor : Requestor
  /-- (a-1)(2)(B): "the hearing requestor timely submitted comments on the permit
  application". -/
  timelyComments : Bool
  deriving DecidableEq, Repr

/-- (a-1)(2): the commission "may not find that" (A) a group is an affected person
without the named member, or (B) "a hearing requestor is an affected person unless
the hearing requestor timely submitted comments". For a matter referred under
§ 5.556 on an application the 2015 amendments reach. -/
def findingBarred (referredUnder5556 : Bool) (h : PermitHistory) (r : HearingRequest) : Bool :=
  referredUnder5556 && amendments2015Apply h &&
    (!r.timelyComments ||
      match r.requestor with
      | .individual => false
      | .group memberNamed timely => !(memberNamed && timely))

/-- May the commission find this requestor affected? (a) is still to be met
(`isAffectedPerson`, asked of the named member's or the requestor's interest). -/
def mayFindAffected (referredUnder5556 : Bool) (h : PermitHistory) (r : HearingRequest)
    (i : Interest) : Bool :=
  isAffectedPerson i && !findingBarred referredUnder5556 h r

#guard mayFindAffected true application2025 ⟨.individual, true⟩ neighbourWell
#guard !mayFindAffected true application2025 ⟨.individual, false⟩ neighbourWell
#guard !mayFindAffected true application2025 ⟨.group false true, true⟩ neighbourWell
#guard !mayFindAffected true application2025 ⟨.group true false, true⟩ neighbourWell
#guard mayFindAffected true application2025 ⟨.group true true, true⟩ neighbourWell
#guard mayFindAffected true { applicationFiled := date 2014 2 3 } ⟨.individual, false⟩ neighbourWell
#guard mayFindAffected false application2025 ⟨.individual, false⟩ neighbourWell

/-- § 5.556(c): "The commission may not grant a request for a contested case
hearing unless the commission determines that the request was filed by an
affected person as defined by Section 5.115." -/
def mayGrantRequest (determinedAffected : Bool) : Bool := determinedAffected

/-- § 5.556(f): "This section does not preclude the commission from holding a
hearing if it determines that the public interest warrants doing so." -/
def mayHoldHearing (determinedAffected publicInterestWarrants : Bool) : Bool :=
  mayGrantRequest determinedAffected || publicInterestWarrants

#guard mayHoldHearing false true && !mayGrantRequest false && !mayHoldHearing false false

/-! ## § 5.115(b): notice of an application, and state agencies -/

structure Application where
  /-- Filed with the executive director (under (c), "or the commission"). -/
  filed : Bool
  administrativelyComplete : Bool
  deriving DecidableEq, Repr

/-- (b): "At the time an application for a permit or license under this code is
filed with the executive director and is administratively complete, the commission
shall give notice of the application to any person who may be affected by the
granting of the permit or license." -/
def noticeDue (underThisCode : Bool) (a : Application) : Bool :=
  underThisCode && a.filed && a.administrativelyComplete

#guard noticeDue true ⟨true, true⟩ && !noticeDue true ⟨true, false⟩ && !noticeDue false ⟨true, true⟩

/-- (b): whom the notice goes to. A choice: "who may be affected" is read with
(a)'s definition, though (a) is "For the purpose of an administrative hearing"
(`CaseLaw.noticeRecipients`). -/
def owedNotice (underThisCode : Bool) (a : Application) (i : Interest) : Bool :=
  noticeDue underThisCode a && isAffectedPerson i

#guard owedNotice true ⟨true, true⟩ neighbourWell

/-- Who contests. -/
inductive Contestant where
  /-- A "state agency" other than a river authority. -/
  | stateAgency
  /-- "For the purposes of this subsection, 'state agency' does not include a
  river authority." -/
  | riverAuthority
  | otherPerson
  deriving DecidableEq, Repr

/-- H.B. 2694 § 10.05(a): the state agency sentences apply "only to an application
for the issuance, amendment, extension, or renewal of a permit or license that is
received" on or after September 1, 2011. -/
def agencyRuleApplies (received : Day) : Bool := date 2011 9 1 ≤ received

/-- (b): "A state agency that receives notice under this subsection may submit
comments to the commission in response to the notice but may not contest the
issuance of a permit or license by the commission." `false` for the others means
this sentence does not bar them. -/
def contestBarred (who : Contestant) (receivedNotice : Bool) (applicationReceived : Day) : Bool :=
  who == .stateAgency && receivedNotice && agencyRuleApplies applicationReceived

/-- (b): the same agency "may submit comments to the commission in response to the
notice". -/
def mayComment (who : Contestant) (receivedNotice : Bool) (applicationReceived : Day) : Bool :=
  who == .stateAgency && receivedNotice && agencyRuleApplies applicationReceived

#guard contestBarred .stateAgency true (date 2011 9 1)
#guard !contestBarred .stateAgency true (date 2011 8 31)
#guard !contestBarred .riverAuthority true (date 2025 1 2)
#guard mayComment .stateAgency true (date 2025 1 2)

/-! ## § 5.115(c)–(g): permanent school fund land -/

/-- (c): notice to the School Land Board of "an application for any formal action
by the commission that will affect lands dedicated to the permanent school fund",
once filed and administratively complete. -/
def boardNoticeDue (formalActionAffectsFundLand : Bool) (a : Application) : Bool :=
  formalActionAffectsFundLand && a.filed && a.administrativelyComplete

#guard boardNoticeDue true ⟨true, true⟩ && !boardNoticeDue false ⟨true, true⟩

/-- How and to whom the notice went. -/
structure Delivery where
  /-- "by certified mail, return receipt requested". -/
  certifiedReturnReceipt : Bool
  /-- "addressed to the deputy commissioner of the asset management division of
  the General Land Office". -/
  toDeputyCommissioner : Bool
  /-- The receipt is "signed by the deputy commissioner". -/
  signedByDeputy : Bool
  /-- The day the signed receipt was "returned to the commission"; `none` if it
  has not been. -/
  returned : Option Day
  deriving DecidableEq, Repr

/-- (c): "Delivery is not complete until the return receipt is signed by the deputy
commissioner ... and returned to the commission." -/
def deliveryComplete (d : Delivery) : Bool :=
  d.certifiedReturnReceipt && d.toDeputyCommissioner && d.signedByDeputy && d.returned.isSome

def goodDelivery : Delivery := ⟨true, true, true, some (date 2025 5 1)⟩

#guard deliveryComplete goodDelivery && !deliveryComplete { goodDelivery with returned := none }
#guard !deliveryComplete { goodDelivery with signedByDeputy := false }

/-- (d): "The rules must provide for the notice required by this section to be
posted on the Internet by the commission." -/
def noticeRulesSufficient (adopted providePosting : Bool) : Bool := adopted && providePosting

#guard noticeRulesSufficient true true && !noticeRulesSufficient true false

/-- (e)(1)–(5) and (f)(1)–(2): what a notice states. -/
inductive NoticeItem where
  | identifyingNumber | permitType | applicantNameAddress | dateSubmitted | summary
  /-- (f)(1): "the location of the permanent school fund land to be affected". -/
  | fundLandLocation
  /-- (f)(2): "any foreseeable impact or effect of the commission's action". -/
  | foreseeableImpact
  deriving DecidableEq, Repr

/-- (e): the five items every notice states; (f): the School Land Board's
"shall additionally" state two more. -/
def requiredItems (toSchoolLandBoard : Bool) : List NoticeItem :=
  [.identifyingNumber, .permitType, .applicantNameAddress, .dateSubmitted, .summary] ++
    if toSchoolLandBoard then [.fundLandLocation, .foreseeableImpact] else []

def contentsComplete (toSchoolLandBoard : Bool) (stated : List NoticeItem) : Bool :=
  (requiredItems toSchoolLandBoard).all stated.contains

#guard contentsComplete false (requiredItems false) && !contentsComplete true (requiredItems false)
#guard contentsComplete true (requiredItems true)

/-- (g): "A formal action or ruling by the commission on an application affecting
permanent school fund land that is made without the notice required by this
section is voidable by the School Land Board as to any permanent school fund lands
affected". `acted` is the day of the action or ruling, `stated` the contents of
the notice to the board and `d` its delivery. Notice completed afterwards does not
undo that the action was made without it.

A choice: a notice whose delivery is incomplete or which omits a required item is
not "the notice required by this section", and delivery completed on the day of
the action is in time for it (`CaseLaw.defectiveBoardNotice`). -/
def voidableByBoard (affectsFundLand : Bool) (acted : Day) (d : Option Delivery)
    (stated : List NoticeItem) : Bool :=
  affectsFundLand &&
    !(d.any (fun x => deliveryComplete x && x.returned.any (· ≤ acted)) &&
      contentsComplete true stated)

#guard voidableByBoard true (date 2025 6 1) none [] && !voidableByBoard false (date 2025 6 1) none []
#guard !voidableByBoard true (date 2025 6 1) (some goodDelivery) (requiredItems true)
#guard !voidableByBoard true (date 2025 5 1) (some goodDelivery) (requiredItems true)
#guard voidableByBoard true (date 2025 6 1) (some goodDelivery) (requiredItems false)
-- The commission acts June 1; the receipt comes back July 1.
#guard voidableByBoard true (date 2025 6 1)
  (some { goodDelivery with returned := some (date 2025 7 1) }) (requiredItems true)

/-! ## § 13.043(a): a party to a municipal rate proceeding -/

/-- § 13.002(4-a): "'Class A utility' means a public utility that provides retail
water or sewer utility service through 10,000 or more taps or connections." -/
def isClassA (publicUtility : Bool) (taps : Nat) : Bool := publicUtility && 10000 ≤ taps

#guard isClassA true 10000 && !isClassA true 9999 && !isClassA false 20000

structure PartyAppeal where
  /-- "Any party to a rate proceeding before the governing body of a
  municipality". -/
  party : Bool
  /-- The rates are a municipally owned utility's. -/
  municipallyOwnedUtility : Bool
  publicUtility : Bool
  taps : Nat
  /-- "the date of notice of the final decision by the governing body" -/
  noticeOfDecision : Day
  /-- The petition for review is filed with the utility commission. -/
  petitionFiled : Option Day := none
  /-- Copies are served "on all parties to the original rate proceeding". -/
  allPartiesServed : Option Day := none
  deriving DecidableEq, Repr

/-- (a): "Any party ... may appeal"; "This subsection does not apply to a
municipally owned utility." -/
def mayAppealA (a : PartyAppeal) : Bool := a.party && !a.municipallyOwnedUtility

/-- (a): "within 90 days after the date of notice of the final decision by the
governing body, or within 30 days if the appeal relates to the rates of a Class A
utility". -/
def periodA (a : PartyAppeal) : Nat := if isClassA a.publicUtility a.taps then 30 else 90

/-- (a): initiated "by filing a petition for review with the utility commission
and by serving copies on all parties".

A choice: both the filing and the service must be done within the period
(`CaseLaw.serviceWithinPeriod`). -/
def initiatedInTimeA (holiday : Holidays) (a : PartyAppeal) : Bool :=
  let last := lastDayAfter holiday a.noticeOfDecision (periodA a)
  a.petitionFiled.any (fun d => decide (d ≤ last)) &&
    a.allPartiesServed.any (fun d => decide (d ≤ last))

def classAParty : PartyAppeal :=
  { party := true, municipallyOwnedUtility := false, publicUtility := true, taps := 12000,
    noticeOfDecision := date 2025 6 2, petitionFiled := some (date 2025 7 2),
    allPartiesServed := some (date 2025 7 2) }

#guard mayAppealA classAParty && initiatedInTimeA noHolidays classAParty
#guard !initiatedInTimeA noHolidays { classAParty with petitionFiled := some (date 2025 7 3) }
#guard !initiatedInTimeA noHolidays { classAParty with allPartiesServed := none }
#guard initiatedInTimeA noHolidays { classAParty with taps := 9999, petitionFiled := some (date 2025 7 3) }
#guard !mayAppealA { classAParty with municipallyOwnedUtility := true }

/-! ## § 13.043(b): ratepayers -/

/-- How a municipally owned utility came to take over a ratepayer's service,
(b-4). -/
inductive Takeover where
  /-- (b-4)(1): "at the request of the ratepayer". -/
  | atRatepayersRequest
  /-- (b-4)(2): "in the manner provided by Subchapter H". -/
  | underSubchapterH
  /-- (b-4)(3): "required to take over the service by state law, an order of the
  commission, or an order of the utility commission". -/
  | required
  | otherwise
  deriving DecidableEq, Repr

/-- The entity whose governing body decided. -/
inductive Entity where
  /-- (b)(1): "a nonprofit water supply or sewer service corporation created and
  operating under Chapter 67". -/
  | waterSupplyCorporation
  /-- (b)(2): "a utility under the jurisdiction of a municipality inside the
  corporate limits of the municipality". -/
  | utilityUnderMunicipality (insideCorporateLimits : Bool)
  /-- (b)(3): "a municipally owned utility". `takeover` is how it came to serve
  this ratepayer, `none` if not by taking over from another retail public
  utility. -/
  | municipallyOwned (ratepayerOutsideLimits : Bool) (takeover : Option Takeover)
  /-- (b)(4): a district or authority under Article III, § 52, or Article XVI,
  § 59, "that provides water or sewer service to household users". -/
  | district (servesHouseholdUsers : Bool)
  /-- (b)(5): "a public utility agency". -/
  | publicUtilityAgency
  /-- (b)(6): "a utility owned by an affected county, if the ratepayer's rates are
  actually or may be adversely affected". -/
  | affectedCountyUtility (ratesAdverselyAffected : Bool)
  | otherEntity
  deriving DecidableEq, Repr

inductive Service where
  | water | drainage | sewer
  | otherService
  deriving DecidableEq, Repr

/-- (b-4): (b)(3) "does not apply to a municipally owned utility that takes over
the provision of service to ratepayers previously served by another retail public
utility if the municipally owned utility" did so in one of three ways. From
September 1, 2021 (S.B. 387), by the day of the decision
(`CaseLaw.rateAmendmentsReach`).

A choice: the exception is applied ratepayer by ratepayer, to those taken over in
such a way, not to every outside ratepayer of that utility
(`CaseLaw.takeoverExceptionReach`). -/
def excludedByB4 (decided : Day) : Option Takeover → Bool
  | some .atRatepayersRequest | some .underSubchapterH | some .required => date 2021 9 1 ≤ decided
  | some .otherwise | none => false

/-- (b)(1)–(6): is the entity one whose ratepayers may appeal this decision?
`decided` is the day of the decision; (b)(5) dates from May 20, 2025
(S.B. 1169).

A choice: with no transition clause, the day of the decision decides whether (b)(5)
reaches it (`CaseLaw.rateAmendmentsReach`).

A choice: "if the ratepayer's rates are actually or may be adversely affected"
qualifies only the affected county's utility, where it stands
(`CaseLaw.adverseEffectReach`). -/
def entityListed (decided : Day) : Entity → Bool
  | .waterSupplyCorporation => true
  | .utilityUnderMunicipality inside => inside
  | .municipallyOwned outside takeover => outside && !excludedByB4 decided takeover
  | .district household => household
  | .publicUtilityAgency => date 2025 5 20 ≤ decided
  | .affectedCountyUtility adversely => adversely
  | .otherEntity => false

/-- (b): "Ratepayers of the following entities may appeal the decision of the
governing body of the entity affecting their water, drainage, or sewer rates". -/
def mayAppealB (decided : Day) (e : Entity) (s : Service) (affectsTheirRates : Bool) : Bool :=
  entityListed decided e && s != .otherService && affectsTheirRates

#guard mayAppealB (date 2025 6 2) (.municipallyOwned true none) .water true
#guard !mayAppealB (date 2025 6 2) (.municipallyOwned false none) .water true
#guard !mayAppealB (date 2025 6 2) (.municipallyOwned true (some .required)) .water true
#guard mayAppealB (date 2025 6 2) (.municipallyOwned true (some .otherwise)) .water true
#guard mayAppealB (date 2021 8 31) (.municipallyOwned true (some .atRatepayersRequest)) .sewer true
#guard mayAppealB (date 2025 5 20) .publicUtilityAgency .water true
#guard !mayAppealB (date 2025 5 19) .publicUtilityAgency .water true
#guard !mayAppealB (date 2025 6 2) (.affectedCountyUtility false) .water true
#guard !mayAppealB (date 2025 6 2) .waterSupplyCorporation .otherService true

/-- (b), last sentence: "ratepayers who reside outside the boundaries of the
district or authority shall be considered a separate class from ratepayers who
reside inside those boundaries." -/
inductive RatepayerClass where
  | inside | outside
  deriving DecidableEq, Repr

def classOf (residesInsideBoundaries : Bool) : RatepayerClass :=
  if residesInsideBoundaries then .inside else .outside

#guard classOf true == .inside && classOf false != .inside

/-! ### § 13.043(b-1)–(b-3): the municipally owned utility's disclosures -/

/-- What a person asks for. -/
inductive Disclosure where
  /-- (b-1)(1): "the number of ratepayers who reside outside the corporate
  limits". -/
  | numberOutside
  /-- (b-1)(2): "a list of the names and addresses" of those ratepayers. -/
  | namesAndAddresses
  deriving DecidableEq, Repr

/-- (b-1): disclosed "to any person, on request". -/
def mustDisclose (municipallyOwned requested : Bool) (_ : Disclosure) : Bool :=
  municipallyOwned && requested

/-- (b-2): "Unless a ratepayer has requested that a municipally owned utility
disclose the ratepayer's personal information under Section 182.052, Utilities
Code, the municipally owned utility may not disclose the address". From June 18,
2021 (H.B. 872); before, the address was withheld if the ratepayer had asked the
utility to keep the information confidential. -/
def addressMayBeListed (asked : Day) (requestedDisclosure requestedConfidential : Bool) : Bool :=
  if date 2021 6 18 ≤ asked then requestedDisclosure else !requestedConfidential

#guard !addressMayBeListed (date 2025 1 2) false false && addressMayBeListed (date 2025 1 2) true false
#guard addressMayBeListed (date 2021 6 17) false false && !addressMayBeListed (date 2021 6 17) false true

/-- (b-3): no fee for the number; "a reasonable fee" may be charged for the
list. -/
def feeAllowed (d : Disclosure) (reasonable : Bool) (fee : Cents) : Bool :=
  match d with
  | .numberOutside => fee == 0
  | .namesAndAddresses => fee == 0 || reasonable

#guard feeAllowed .numberOutside true 0 && !feeAllowed .numberOutside true 100
#guard feeAllowed .namesAndAddresses true 25_00 && !feeAllowed .namesAndAddresses false 25_00

inductive Channel where
  | telephone | writing
  | otherChannel
  deriving DecidableEq, Repr

/-- (b-3): the number is provided "by telephone or in writing as preferred by the
person making the request". -/
def numberChannelProper (preferred used : Channel) : Bool :=
  used == preferred && preferred != .otherChannel

#guard numberChannelProper .telephone .telephone && !numberChannelProper .telephone .writing

/-! ## § 13.043(c)–(d): the ratepayers' petition -/

/-- (c): the day the 90 days run from: the "effective day of the rate change", or
under (b)(2) or (6) "the date on which the governing body of the municipality or
affected county makes a final decision". -/
def triggerC (e : Entity) (effectiveDay finalDecision : Day) : Day :=
  match e with
  | .utilityUnderMunicipality _ | .affectedCountyUtility _ => finalDecision
  | _ => effectiveDay

structure PetitionB where
  entity : Entity
  effectiveDay : Day
  finalDecision : Day
  /-- Filed with the utility commission. -/
  filedWithCommission : Option Day := none
  /-- Filed with "the entity providing service". -/
  filedWithEntity : Option Day := none
  deriving DecidableEq, Repr

/-- (c): initiated by filing with both within 90 days. -/
def filedInTimeC (holiday : Holidays) (p : PetitionB) : Bool :=
  let last := lastDayAfter holiday (triggerC p.entity p.effectiveDay p.finalDecision) 90
  p.filedWithCommission.any (fun d => decide (d ≤ last)) &&
    p.filedWithEntity.any (fun d => decide (d ≤ last))

def decidedMayEffectiveJuly : PetitionB :=
  { entity := .waterSupplyCorporation, effectiveDay := date 2025 7 1, finalDecision := date 2025 5 1,
    filedWithCommission := some (date 2025 9 29), filedWithEntity := some (date 2025 9 29) }

-- 90 days after 1 July is Monday 29 September; after 1 May it is 30 July.
#guard filedInTimeC noHolidays decidedMayEffectiveJuly
#guard !filedInTimeC noHolidays { decidedMayEffectiveJuly with entity := .affectedCountyUtility true }
#guard !filedInTimeC noHolidays { decidedMayEffectiveJuly with filedWithEntity := some (date 2025 9 30) }

/-- What S.B. 387 § 2 asks about. -/
structure WindowPetition where
  /-- The day the municipally owned utility "began providing service to the
  ratepayer". -/
  began : Day
  /-- The appeal is of "increased rates charged to the ratepayer". -/
  rateIncreased : Bool
  /-- The utility has changed the rates since it began. -/
  rateChangedSince : Bool
  /-- The ratepayer resides outside the municipality's corporate limits,
  (b)(3). -/
  outsideLimits : Bool
  /-- How the utility took the service over, if it did, (b-4). -/
  takeover : Option Takeover
  filedWithCommission : Option Day
  filedWithUtility : Option Day
  deriving DecidableEq, Repr

/-- S.B. 387 § 2, an uncodified window "Notwithstanding Section 13.043(c)": "a
ratepayer described by Section 13.043(b), Water Code, as amended by this Act" may
appeal "increased rates" of a municipally owned utility "by filing a petition for
review with the Public Utility Commission of Texas and the municipally owned
utility not later than December 1, 2021", if the utility began serving him "on or
after September 1, 2016" and "has not changed" the rates since. (b-4) is applied
as amended, whenever the rate was set.

A choice: the window opens on September 1, 2021, when the Act took effect
(`CaseLaw.windowOpening`). -/
def sb387Window (p : WindowPetition) : Bool :=
  let inWindow (d : Day) : Bool := date 2021 9 1 ≤ d && d ≤ date 2021 12 1
  date 2016 9 1 ≤ p.began && p.rateIncreased && !p.rateChangedSince &&
    entityListed (date 2021 9 1) (.municipallyOwned p.outsideLimits p.takeover) &&
    p.filedWithCommission.any inWindow && p.filedWithUtility.any inWindow

def windowPetition : WindowPetition :=
  { began := date 2016 9 1, rateIncreased := true, rateChangedSince := false, outsideLimits := true,
    takeover := none, filedWithCommission := some (date 2021 12 1),
    filedWithUtility := some (date 2021 12 1) }

#guard sb387Window windowPetition
#guard !sb387Window { windowPetition with began := date 2016 8 31 }
#guard !sb387Window { windowPetition with rateChangedSince := true }
#guard !sb387Window { windowPetition with rateIncreased := false }
#guard !sb387Window { windowPetition with outsideLimits := false }
#guard !sb387Window { windowPetition with takeover := some .atRatepayersRequest }
#guard !sb387Window { windowPetition with filedWithCommission := some (date 2021 12 2) }
#guard !sb387Window { windowPetition with filedWithUtility := none }
#guard !sb387Window { windowPetition with filedWithCommission := some (date 2021 1 4) }

/-- A person, by number. -/
abbrev PersonId := Nat

/-- (d): "each person receiving a separate bill is considered a ratepayer, but one
person may not be considered more than one ratepayer regardless of the number of
bills". `billedTo` has one entry per bill. -/
def ratepayerCount (billedTo : List PersonId) : Nat := billedTo.eraseDups.length

#guard ratepayerCount [1, 1, 1, 2] == 2

/-- A person "in whose name utility service is carried", and the spouse. -/
structure Account where
  holder : PersonId
  spouse : Option PersonId := none
  deriving DecidableEq, Repr

/-- (d): "properly signed if signed by a person, or the spouse of a person, in
whose name utility service is carried." -/
def signedFor (a : Account) (signers : List PersonId) : Bool :=
  signers.contains a.holder || a.spouse.any signers.contains

/-- The ratepayers whose signature the petition carries: each account holder once,
signed for by the holder or the spouse.

A choice: one person's signature counts for every ratepayer of whom the signer is
the holder or the spouse (`CaseLaw.spouseSignatureForTwo`). -/
def signedRatepayers (accounts : List Account) (signers : List PersonId) : Nat :=
  ratepayerCount ((accounts.filter (signedFor · signers)).map (·.holder))

#guard signedRatepayers [⟨1, some 2⟩] [2] == 1
#guard signedRatepayers [⟨1, some 2⟩] [1, 2] == 1
#guard signedRatepayers [⟨1, none⟩, ⟨1, none⟩] [1] == 1
#guard signedRatepayers [⟨1, some 2⟩, ⟨2, some 1⟩] [1] == 2
#guard signedRatepayers [⟨1, none⟩] [3] == 0

/-- (c): signed "by the lesser of 10,000 or 10 percent of those ratepayers whose
rates have been changed and who are eligible to appeal". `(n + 9) / 10` is the
fewest signatures that are at least 10 percent of `n`. -/
def signaturesNeeded (eligible : Nat) : Nat := min 10000 ((eligible + 9) / 10)

def enoughSignatures (eligible signed : Nat) : Bool := signaturesNeeded eligible ≤ signed

#guard signaturesNeeded 500 == 50 && signaturesNeeded 501 == 51 && signaturesNeeded 5 == 1
#guard signaturesNeeded 100_000 == 10000 && signaturesNeeded 250_000 == 10000
#guard enoughSignatures 501 51 && !enoughSignatures 501 50

/-- (b) and (c) together for a district: the percentage is taken within the class
that appeals.

A choice: "a separate class" makes an appeal by outside (or inside) ratepayers
count only their own class (`CaseLaw.separateClassCount`). -/
def enoughInClass (changed : List (RatepayerClass × Bool)) (c : RatepayerClass) : Bool :=
  let members := changed.filter (·.1 == c)
  enoughSignatures members.length (members.filter (·.2)).length

-- One of ten outside ratepayers signed; twenty inside ratepayers did not.
#guard enoughInClass ((.outside, true) :: List.replicate 9 (.outside, false) ++
  List.replicate 20 (.inside, false)) .outside

/-! ## § 13.043(f): a retail public utility against its provider -/

structure UtilityAppeal where
  /-- The appellant is "A retail public utility that receives water or sewer
  service from another retail public utility or political subdivision of the
  state, including an affected county". -/
  appellantRetailPublicUtility : Bool
  receivesService : Bool
  providerRetailOrSubdivision : Bool
  /-- The decision affects "the amount paid for water or sewer service". -/
  affectsAmountPaid : Bool
  /-- (f-1): the decision is a municipality's, "regarding wholesale water or sewer
  service provided to another municipality". -/
  municipalWholesaleToMunicipality : Bool := false
  /-- The day of the provider's decision. -/
  decided : Day
  /-- The day notice of the decision was received from the provider. -/
  noticeReceived : Day
  petitionFiled : Option Day := none
  deriving DecidableEq, Repr

/-- (f) and (f-1). S.B. 740 added (f-1) effective September 1, 2025, with no
transition clause for it.

A choice: (f-1) reaches decisions made on or after that day
(`CaseLaw.wholesaleExclusionReach`). -/
def mayAppealF (u : UtilityAppeal) : Bool :=
  u.appellantRetailPublicUtility && u.receivesService && u.providerRetailOrSubdivision &&
    u.affectsAmountPaid && !(u.municipalWholesaleToMunicipality && date 2025 9 1 ≤ u.decided)

/-- (f): "within 90 days after the date of notice of the decision is received".
The petition is filed by the retail public utility. -/
def filedInTimeF (holiday : Holidays) (u : UtilityAppeal) : Bool :=
  u.petitionFiled.any (fun d => decide (d ≤ lastDayAfter holiday u.noticeReceived 90))

def wholesaleCustomer : UtilityAppeal :=
  { appellantRetailPublicUtility := true, receivesService := true, providerRetailOrSubdivision := true,
    affectsAmountPaid := true, decided := date 2025 5 1, noticeReceived := date 2025 6 2,
    petitionFiled := some (date 2025 9 2) }

-- The 90th day is a Sunday and the next is Labor Day, which the case supplies as a holiday.
#guard mayAppealF wholesaleCustomer
#guard filedInTimeF (fun d => d == date 2025 9 1) wholesaleCustomer
#guard !filedInTimeF noHolidays wholesaleCustomer
#guard mayAppealF { wholesaleCustomer with municipalWholesaleToMunicipality := true }
#guard !mayAppealF { wholesaleCustomer with municipalWholesaleToMunicipality := true,
                                            decided := date 2025 9 1 }

/-- § 13.0431(a): on the amount paid "under a written contract, the utility
commission may not hold a hearing on or otherwise prescribe just and reasonable
amounts to be charged under the contract unless the utility commission determines
that the amount charged under the contract harms the public interest." -/
def mayPrescribeAmountF (writtenContract harmsPublicInterest : Bool) : Bool :=
  !writtenContract || harmsPublicInterest

#guard !mayPrescribeAmountF true false && mayPrescribeAmountF true true && mayPrescribeAmountF false false

/-! ## § 13.043(g) and (g-1): applicants for service -/

inductive ServiceProvider where
  | affectedCounty
  | waterSupplyCorporation
  | otherProvider
  deriving DecidableEq, Repr

/-- The fee or amount to be paid to obtain service. -/
inductive ConnectionFee where
  | regularMembership | tap
  /-- "a groundwater conservation district or other governmental fee". -/
  | governmental
  | otherAmount
  deriving DecidableEq, Repr

/-- (g): an applicant may appeal "a decision of the county or water supply or sewer
service corporation relating to any fee or amount to be paid to obtain service,
other than the regular membership or tap fees or a groundwater conservation
district or other governmental fee." -/
def mayAppealG (p : ServiceProvider) (f : ConnectionFee) : Bool :=
  p != .otherProvider && f == .otherAmount

/-- (g-1): from a water supply or sewer service corporation only, whether "the
regular membership fee or tap fee" is consistent with the tariff. From June 18,
2023 (S.B. 317). -/
def mayAppealG1 (p : ServiceProvider) (f : ConnectionFee) (noticeOfCost : Day) : Bool :=
  p == .waterSupplyCorporation && (f == .regularMembership || f == .tap) &&
    date 2023 6 18 ≤ noticeOfCost

#guard mayAppealG .affectedCounty .otherAmount && !mayAppealG .waterSupplyCorporation .tap
#guard mayAppealG1 .waterSupplyCorporation .tap (date 2025 1 2)
#guard !mayAppealG1 .affectedCounty .tap (date 2025 1 2)
#guard !mayAppealG1 .waterSupplyCorporation .tap (date 2023 6 17)

/-- (g): "within 90 days after the date written notice is provided to the
applicant or member of the decision ... relating to the applicant's initial
request". -/
def lastDayG (holiday : Holidays) (noticeProvided : Day) : Day := lastDayAfter holiday noticeProvided 90

/-- (g-1): "not later than the 30th day after the date the water supply or sewer
service corporation provides the applicant with the cost of obtaining
service." -/
def lastDayG1 (holiday : Holidays) (costProvided : Day) : Day := lastDayAfter holiday costProvided 30

#guard lastDayG noHolidays (date 2025 6 2) == date 2025 9 1
#guard lastDayG1 noHolidays (date 2025 6 2) == date 2025 7 2

/-- (g): "If the utility commission finds the amount charged to be clearly
unreasonable, it shall establish the fee to be paid for that applicant." -/
def mustSetFee (clearlyUnreasonable : Bool) : Bool := clearlyUnreasonable

/-- (g): the two things the commission "shall determine": consistent with the
tariff, and reasonably related to the cost of the facilities. -/
structure FeeDetermination where
  consistentWithTariff : Bool
  reasonablyRelatedToCost : Bool
  clearlyUnreasonable : Bool
  deriving DecidableEq, Repr

#guard mustSetFee (FeeDetermination.mk false false true).clearlyUnreasonable
#guard !mustSetFee (FeeDetermination.mk false true false).clearlyUnreasonable

/-- (g): a determination binds "all similarly situated applicants", and the
commission "may not consider other appeals on the same issue until the applicable
provisions of the tariff ... are amended." -/
def mayConsiderSameIssue (alreadyDetermined tariffAmendedSince : Bool) : Bool :=
  !alreadyDetermined || tariffAmendedSince

#guard !mayConsiderSameIssue true false && mayConsiderSameIssue true true && mayConsiderSameIssue false false

/-- (g-1): if the fee is inconsistent with the tariff, the commission "shall issue
an order requiring the ... corporation to charge the applicant an amount consistent
with the tariff." -/
def mustOrderTariffAmount (consistentWithTariff : Bool) : Bool := !consistentWithTariff

#guard mustOrderTariffAmount false && !mustOrderTariffAmount true

/-! ## § 13.043(a), (e), (h), (j): what the utility commission does -/

/-- The subsection an appeal is brought under. -/
inductive Under where
  | a | b | f | g | g1
  deriving DecidableEq, Repr

/-- (a) and (e): "shall hear the appeal de novo". -/
def heardDeNovo : Under → Bool
  | .a | .b => true
  | .f | .g | .g1 => false

#guard heardDeNovo .a && heardDeNovo .b && !heardDeNovo .f

/-- What a party offers. -/
structure Evidence where
  /-- "information that was available to the governing body at the time the
  governing body made its decision". -/
  availableAtDecision : Bool
  /-- "evidence of reasonable expenses incurred ... in the appeal
  proceedings". -/
  ofReasonableAppealExpenses : Bool
  /-- The expenses are the retail public utility's. -/
  expensesOfRetailPublicUtility : Bool
  deriving DecidableEq, Repr

/-- (a) and (e): the commission "may consider only" the two kinds. (e), for an
appeal under (b), names expenses "incurred by the retail public utility"; (a) does
not say by whom. `none` for the subsections that state no limit. -/
def admissible : Under → Evidence → Option Bool
  | .a, e => some (e.availableAtDecision || e.ofReasonableAppealExpenses)
  | .b, e => some (e.availableAtDecision ||
      (e.ofReasonableAppealExpenses && e.expensesOfRetailPublicUtility))
  | .f, _ | .g, _ | .g1, _ => none

def ratepayersExpenses : Evidence := ⟨false, true, false⟩

#guard admissible .a ratepayersExpenses == some true && admissible .b ratepayersExpenses == some false
#guard admissible .b ⟨true, false, false⟩ == some true && admissible .f ratepayersExpenses == none

/-- What the commission may or must put in its final order. -/
inductive Relief where
  /-- "shall fix ... the rates the governing body should have fixed". -/
  | fixRates
  /-- Effective on "the original effective date as proposed". -/
  | originalEffectiveDate
  | refunds
  | surcharge
  | appealExpenses
  deriving DecidableEq, Repr

inductive Force where
  | shall | may
  /-- The subsection does not speak of it. -/
  | silent
  deriving DecidableEq, Repr

/-- (a) and (e), in an appeal under (a) or (b). -/
def relief : Under → Relief → Force
  | .a, .fixRates | .b, .fixRates => .shall
  | .a, _ | .b, _ => .may
  | .f, _ | .g, _ | .g1, _ => .silent

#guard relief .a .fixRates == .shall && relief .b .surcharge == .may && relief .f .refunds == .silent

/-- (e): the commission's rates "remain in effect until the first anniversary of
the effective date proposed by the retail public utility for the rates being
appealed or until changed by the service provider, whichever date is later, unless
the utility commission determines that a financial hardship exists." The day they
end; `none` while no day is fixed.

A choice: a determination of financial hardship lifts the first-anniversary floor,
so the rates last until the provider changes them, whenever that is
(`CaseLaw.hardshipEffect`). -/
def ratesEnd (proposed : Day) (changedByProvider : Option Day) (hardship : Bool) : Option Day :=
  if hardship then changedByProvider
  else changedByProvider.map ((plusYears proposed 1).later ·)

#guard ratesEnd (date 2025 3 1) (some (date 2025 9 1)) false == some (date 2026 3 1)
#guard ratesEnd (date 2025 3 1) (some (date 2027 1 4)) false == some (date 2027 1 4)
#guard ratesEnd (date 2025 3 1) (some (date 2025 9 1)) true == some (date 2025 9 1)
#guard ratesEnd (date 2025 3 1) none false == none

/-- (h): interim rates "on a motion by the utility commission or by the appellant
under Subsection (a), (b), or (f)". -/
inductive Movant where
  | utilityCommission
  | appellant
  | otherParty
  deriving DecidableEq, Repr

def mayEstablishInterim (u : Under) : Movant → Bool
  | .utilityCommission => true
  | .appellant => u == .a || u == .b || u == .f
  | .otherParty => false

#guard mayEstablishInterim .f .appellant && !mayEstablishInterim .g .appellant
#guard !mayEstablishInterim .a .otherParty

/-- (j): the findings the commission must be able to make of "every appealed
rate" and of its methodology. -/
structure AppealedRate where
  justAndReasonable : Bool
  unreasonablyPreferentialPrejudicialOrDiscriminatory : Bool
  sufficient : Bool
  equitable : Bool
  consistentWithinClass : Bool
  methodologyPreservesIntegrity : Bool
  /-- The rate is a public utility agency's. -/
  ofPublicUtilityAgency : Bool := false
  /-- (j-1): it complies with Local Government Code § 572.061(e): revenue
  sufficient for the agency's expenses, debt, funds, agreements and other
  obligations. -/
  compliesWith572061e : Bool := true
  deriving DecidableEq, Repr

/-- (j): "Rates shall not be unreasonably preferential, prejudicial, or
discriminatory but shall be sufficient, equitable, and consistent in application
to each class of customers." -/
def meetsJ (r : AppealedRate) : Bool :=
  r.justAndReasonable && !r.unreasonablyPreferentialPrejudicialOrDiscriminatory && r.sufficient &&
    r.equitable && r.consistentWithinClass && r.methodologyPreservesIntegrity

/-- The day S.B. 1169 took effect. -/
def sb1169Effective : Day := date 2025 5 20

/-- (j-1): "Notwithstanding Subsection (j), in an appeal under this section of a
rate charged by a public utility agency, the utility commission shall ensure that
the rate complies with Section 572.061(e)".

A choice: (j) still applies to such a rate beside (j-1); "Notwithstanding" matters
only where the two conflict, which this definition does not find
(`CaseLaw.agencyRateStandard`).

A choice: S.B. 1169 added (j-1) with no transition clause; it is applied by
`decided`, the day of the decision appealed (`CaseLaw.rateAmendmentsReach`). -/
def commissionMayFix (decided : Day) (r : AppealedRate) : Bool :=
  meetsJ r &&
    (!(r.ofPublicUtilityAgency && sb1169Effective ≤ decided) || r.compliesWith572061e)

def goodRate : AppealedRate :=
  { justAndReasonable := true, unreasonablyPreferentialPrejudicialOrDiscriminatory := false,
    sufficient := true, equitable := true, consistentWithinClass := true,
    methodologyPreservesIntegrity := true }

#guard commissionMayFix (date 2025 6 2) goodRate
#guard !commissionMayFix (date 2025 6 2) { goodRate with sufficient := false }
#guard !commissionMayFix (date 2025 6 2)
  { goodRate with unreasonablyPreferentialPrejudicialOrDiscriminatory := true }
#guard !commissionMayFix (date 2025 5 20)
  { goodRate with ofPublicUtilityAgency := true, compliesWith572061e := false }
#guard commissionMayFix (date 2025 5 19)
  { goodRate with ofPublicUtilityAgency := true, compliesWith572061e := false }

/-! ## § 13.043(i), (i-1), (k): notice of a rate change -/

/-- Who decided the rate change. -/
inductive RateMaker where
  | municipallyOwnedUtility
  /-- "a political subdivision, other than a public utility agency" (not an
  affected county). -/
  | politicalSubdivision
  | publicUtilityAgency
  /-- (k): the commissioners court of an affected county, which is also a
  political subdivision. -/
  | affectedCounty
  | otherMaker
  deriving DecidableEq, Repr

/-- The last day for the notice: "within 60 days after the date of a final
decision" under (i) and (i-1), "Not later than the 30th day" under (k); `none`
where none of the three asks for one.

S.B. 1169 moved a public utility agency from (i) to (i-1) on May 20, 2025. It was
already a political subdivision (Local Government Code § 572.052(c)), so its 60
days are the same on either side of that day.

A choice: for an affected county, (k)'s 30 days, the more specific provision,
governs over (i)'s 60 for a political subdivision (`CaseLaw.countyNoticePeriod`). -/
def noticeLastDay (holiday : Holidays) (m : RateMaker) (decided : Day) : Option Day :=
  match m with
  | .municipallyOwnedUtility | .politicalSubdivision | .publicUtilityAgency =>
    some (lastDayAfter holiday decided 60)
  | .affectedCounty => some (lastDayAfter holiday decided 30)
  | .otherMaker => none

#guard noticeLastDay noHolidays .municipallyOwnedUtility (date 2025 6 2) == some (date 2025 8 1)
#guard noticeLastDay noHolidays .affectedCounty (date 2025 6 2) == some (date 2025 7 2)
#guard noticeLastDay noHolidays .otherMaker (date 2025 6 2) == none

/-- "to each ratepayer eligible to appeal", under (i) only one "who resides outside
the boundaries of the municipality or the political subdivision". Before S.B. 1169
a public utility agency was a political subdivision under (i); from May 20, 2025
(i-1) has it notify every ratepayer eligible to appeal.

A choice: the day of the final decision decides which applies
(`CaseLaw.rateAmendmentsReach`). -/
def owedRateNotice (decided : Day) (m : RateMaker) (eligibleToAppeal residesOutside : Bool) :
    Bool :=
  eligibleToAppeal &&
    match m with
    | .municipallyOwnedUtility | .politicalSubdivision => residesOutside
    | .publicUtilityAgency => sb1169Effective ≤ decided || residesOutside
    | .affectedCounty => true
    | .otherMaker => false

#guard !owedRateNotice (date 2025 6 2) .municipallyOwnedUtility true false
#guard owedRateNotice (date 2025 5 20) .publicUtilityAgency true false
#guard !owedRateNotice (date 2025 5 19) .publicUtilityAgency true false
#guard owedRateNotice (date 2025 6 2) .affectedCounty true false
#guard !owedRateNotice (date 2025 6 2) .affectedCounty false true

/-- "at a minimum, the effective date of the new rates, the new rates, and the
location where additional information on rates can be obtained." -/
def rateNoticeComplete (statesEffectiveDate statesRates statesLocation : Bool) : Bool :=
  statesEffectiveDate && statesRates && statesLocation

#guard rateNoticeComplete true true true && !rateNoticeComplete true true false

/-- (i) and (i-1): "may provide the notice electronically if" it has access to the
ratepayer's e-mail address. `false` for (k), which gives no such leave. A public
utility agency had the same leave before S.B. 1169, as a political subdivision
under (i). -/
def mayNotifyElectronically (m : RateMaker) (hasEmail : Bool) : Bool :=
  match m with
  | .municipallyOwnedUtility | .politicalSubdivision | .publicUtilityAgency => hasEmail
  | .affectedCounty | .otherMaker => false

#guard mayNotifyElectronically .publicUtilityAgency true && !mayNotifyElectronically .affectedCounty true

/-! ## § 26.179(a)–(b): the two kinds of protection -/

/-- (a): "water quality protection" may be achieved by (1) maintaining background
levels, or (2) capturing and retaining the first 1.5 inches of rainfall. -/
inductive Method where
  | backgroundLevels
  | capture
  deriving DecidableEq, Repr

/-- (a)(2): "capturing and retaining the first 1.5 inches of rainfall from
developed areas". Rain in hundredths of an inch. -/
def capturesFirstFlush (rain retained : Nat) : Bool := min rain 150 ≤ retained

#guard capturesFirstFlush 300 150 && !capturesFirstFlush 300 149 && capturesFirstFlush 80 80

/-- (b): the constituents by which background levels are measured. -/
inductive Constituent where
  | totalSuspendedSolids | totalPhosphorus | totalNitrogen | oxygenDemand
  deriving DecidableEq, Repr

def constituents : List Constituent :=
  [.totalSuspendedSolids, .totalPhosphorus, .totalNitrogen, .oxygenDemand]

/-- (b): levels "comparable to those levels which existed prior to new
development", in each of the constituents. `comparable` is the finding. -/
def maintainsBackground (comparable : Constituent → Bool) : Bool := constituents.all comparable

#guard maintainsBackground (fun _ => true) && !maintainsBackground (· != .totalNitrogen)

/-- The study a calculation uses. -/
inductive Study where
  /-- The National Urban Runoff Program (NURP) Study. -/
  | nurp
  /-- "other studies approved by the commission". -/
  | approvedByCommission
  | otherStudy
  deriving DecidableEq, Repr

/-- How the background levels were established. -/
inductive Basis where
  /-- "from sufficient data collected from water quality monitoring at one or more
  sites located within the area designated". -/
  | monitoring (sitesInZone : Nat) (sufficient : Bool)
  /-- "if such data are unavailable, from calculations performed and certified by
  a registered professional engineer". -/
  | calculation (certifiedByEngineer : Bool) (study : Study) (siteDataAvailable : Bool)
  deriving DecidableEq, Repr

/-- (b): the calculation serves only "until such data collected at the site are
available". -/
def basisProper : Basis → Bool
  | .monitoring sites sufficient => 1 ≤ sites && sufficient
  | .calculation certified study available => certified && study != .otherStudy && !available

#guard basisProper (.monitoring 1 true) && !basisProper (.monitoring 0 true)
#guard basisProper (.calculation true .nurp false) && !basisProper (.calculation true .nurp true)

/-- (b): "Background levels for undeveloped sites shall be verified based on
monitoring results from other areas of property within the zone prior to its
development." -/
def verificationProper (fromWithinZone : Bool) (monitored developed : Day) : Bool :=
  fromWithinZone && monitored < developed

#guard verificationProper true (date 2025 1 2) (date 2025 3 3) && !verificationProper false (date 2025 1 2) (date 2025 3 3)

/-- A storm sampled. Rain in hundredths of an inch. -/
structure Storm where
  day : Day
  rain : Nat
  /-- A "stage (flow) composite sample" was taken. -/
  composite : Bool := true
  deriving DecidableEq, Repr

/-- How many of the storms, taken in the order given (the order of their dates),
are "at least one month apart" from the one counted before. -/
def spacedCount : Option Day → List Storm → Nat
  | _, [] => 0
  | last, s :: rest =>
    if last.all (fun d => decide (plusMonths d 1 ≤ s.day)) then 1 + spacedCount (some s.day) rest
    else spacedCount last rest

/-- (b): "a minimum of one stage (flow) composite sample for at least four storm
events of one-half inch or more of rainfall that occur at least one month apart",
at "four or more locations where runoff occurs". `storms` in date order. -/
def baselineMonitoringMet (locations : Nat) (storms : List Storm) : Bool :=
  4 ≤ locations && 4 ≤ spacedCount none (storms.filter fun s => 50 ≤ s.rain && s.composite)

/-- Four half-inch storms a month apart. -/
def fourStorms : List Storm :=
  [⟨date 2025 1 15, 50, true⟩, ⟨date 2025 2 15, 50, true⟩, ⟨date 2025 3 15, 50, true⟩,
   ⟨date 2025 4 15, 50, true⟩]

#guard baselineMonitoringMet 4 fourStorms && !baselineMonitoringMet 3 fourStorms
#guard !baselineMonitoringMet 4 (fourStorms.take 3)
#guard !baselineMonitoringMet 4 [⟨date 2025 1 15, 80, true⟩, ⟨date 2025 2 14, 80, true⟩,
  ⟨date 2025 3 15, 80, true⟩, ⟨date 2025 4 15, 80, true⟩]

/-- (b): "A minimum of four sample events per year for each location for rainfall
events greater than one-half inch shall be taken." `yearByLocation` gives, for
each location, the rainfall of each event sampled that year. -/
def annualSamplingMet (yearByLocation : List (List Nat)) : Bool :=
  4 ≤ yearByLocation.length && yearByLocation.all fun events => 4 ≤ (events.filter (50 < ·)).length

#guard annualSamplingMet (List.replicate 4 [51, 60, 70, 80])
#guard !annualSamplingMet (List.replicate 4 [50, 60, 70, 80])

/-- (b): "Monitoring shall occur for three consecutive years after each phase of
development occurs". -/
def inMonitoringPeriod (phaseOccurred d : Day) : Bool := phaseOccurred < d && d ≤ plusYears phaseOccurred 3

#guard inMonitoringPeriod (date 2025 3 3) (date 2028 3 3) && !inMonitoringPeriod (date 2025 3 3) (date 2028 3 4)
#guard !inMonitoringPeriod (date 2025 3 3) (date 2025 3 3)

/-- (b): "Water quality monitoring shall not be required in areas using the
methodology described by Subsection (a)(2)." And "the commission may determine
that monitoring is no longer required." -/
def monitoringRequired (m : Method) (commissionEndedIt : Bool) : Bool :=
  m == .backgroundLevels && !commissionEndedIt

/-- (b): the technical report is due "no later than April 1 of each calendar year
during development of the property". The commission "shall review" it.

A choice: where no monitoring is required, no report is either, though the report
also describes the best management practices
(`CaseLaw.reportWithoutMonitoring`). -/
def reportLastDay (holiday : Holidays) (m : Method) (commissionEndedIt duringDevelopment : Bool)
    (year : Nat) : Option Day :=
  if monitoringRequired m commissionEndedIt && duringDevelopment then
    some ((date year 4 1).rollPast (closed holiday))
  else none

-- 1 April 2028 is a Saturday.
#guard reportLastDay noHolidays .backgroundLevels false true 2028 == some (date 2028 4 3)
#guard reportLastDay noHolidays .capture false true 2026 == none
#guard reportLastDay noHolidays .backgroundLevels true true 2026 == none

/-- (b)(1)–(2): the two changes owed after a year in which levels were not kept. -/
inductive Modification where
  /-- "water quality plans developed under this section for future phases". -/
  | plansForFuturePhases
  /-- "operational and maintenance practices in existing phases". -/
  | practicesInExistingPhases
  deriving DecidableEq, Repr

/-- (b): owed by "the owner or developer of land within" the zone, each "to the
extent reasonably feasible and practical". -/
def modificationsOwed (m : Method) (notMaintainedLastYear : Bool) : List Modification :=
  if m == .backgroundLevels && notMaintainedLastYear then
    [.plansForFuturePhases, .practicesInExistingPhases]
  else []

#guard modificationsOwed .backgroundLevels true == [.plansForFuturePhases, .practicesInExistingPhases]
#guard modificationsOwed .capture true == [] && modificationsOwed .backgroundLevels false == []

/-! ## § 26.179(c) and (o): where the section applies -/

/-- The day the 1995 Act took effect. -/
def actEffective : Day := date 1995 6 16

/-- At least three of `ordinances` fall within five years from some one of those
in the list: "three or more ordinances ... in any five-year period". -/
def threeInFiveYears (ordinances : List Day) : Bool :=
  ordinances.any fun start =>
    3 ≤ (ordinances.filter fun d => start ≤ d && d < plusYears start 5).length

/-- (c)(1): "three or more ordinances or amendments thereto ... within the five
years preceding the effective date of this Act". Each entry is the day an
ordinance or amendment regulating water quality or pollution in the area was
enacted or attempted to be enforced; legal effectiveness does not matter. -/
def meetsC1 (ordinances : List Day) : Bool :=
  3 ≤ (ordinances.filter fun d => minusYears actEffective 5 ≤ d && d < actEffective).length

/-- (c)(2): "enacts or attempts to enforce three or more ... in any five-year
period".

A choice: "enacts", beside (1)'s "has enacted", looks forward from the Act, so
only ordinances from its effective date on are counted
(`CaseLaw.ordinanceCountPeriod`). -/
def meetsC2 (ordinances : List Day) : Bool :=
  threeInFiveYears (ordinances.filter (actEffective ≤ ·))

/-- The other reading of (c)(2): any five-year period at all, which takes (1) in.
Not used. -/
def meetsC2AnyPeriod (ordinances : List Day) : Bool := threeInFiveYears ordinances

#guard meetsC1 [date 1990 6 16, date 1992 1 2, date 1995 6 15]
#guard !meetsC1 [date 1990 6 15, date 1992 1 2, date 1995 6 15]
#guard !meetsC1 [date 1991 1 2, date 1992 1 2, date 1995 6 16]
#guard meetsC2 [date 2000 1 3, date 2002 1 2, date 2004 12 31]
#guard !meetsC2 [date 2000 1 3, date 2002 1 2, date 2005 1 3]
-- Two before the Act and one after: neither (1) nor (2) as read, but (2) on the other reading.
#guard !meetsC1 [date 1993 1 4, date 1994 1 4, date 1996 1 4]
#guard !meetsC2 [date 1993 1 4, date 1994 1 4, date 1996 1 4]
#guard meetsC2AnyPeriod [date 1993 1 4, date 1994 1 4, date 1996 1 4]

structure Area where
  /-- Within a municipality's extraterritorial jurisdiction. -/
  inEtj : Bool
  /-- Inside its full-purpose corporate limits. -/
  insideFullPurposeLimits : Bool
  population : Nat
  ordinances : List Day
  /-- (o): the municipality "has extended to the extraterritorial jurisdiction ...
  an ordinance whose purpose is to prevent the pollution of an aquifer which is
  the sole or principal drinking water source". -/
  extendedAquiferOrdinance : Bool := false
  deriving Repr

/-- (o): the population, "greater than 900,000" until H.B. 4559 made it "1.3
million" on September 1, 2023. -/
def aquiferCityPopulation (asOf : Day) : Nat := if date 2023 9 1 ≤ asOf then 1_300_000 else 900_000

/-- (o): "This section does not apply to" such an area. -/
def excludedByO (asOf : Day) (a : Area) : Bool :=
  aquiferCityPopulation asOf < a.population && a.extendedAquiferOrdinance

/-- (c): "only to those areas within the extraterritorial jurisdiction, outside
the full-purpose corporate limits of a municipality with a population greater than
10,000, and in which the municipality either" (1) or (2). -/
def sectionApplies (asOf : Day) (a : Area) : Bool :=
  a.inEtj && !a.insideFullPurposeLimits && 10_000 < a.population &&
    (meetsC1 a.ordinances || meetsC2 a.ordinances) && !excludedByO asOf a

def austinEtj : Area :=
  { inEtj := true, insideFullPurposeLimits := false, population := 960_000,
    ordinances := [date 1991 1 2, date 1992 1 2, date 1993 1 4], extendedAquiferOrdinance := false }

#guard sectionApplies (date 2025 1 2) austinEtj
#guard !sectionApplies (date 2025 1 2) { austinEtj with population := 10_000 }
#guard sectionApplies (date 2025 1 2) { austinEtj with population := 10_001 }
#guard !sectionApplies (date 2023 8 31) { austinEtj with extendedAquiferOrdinance := true }
#guard sectionApplies (date 2023 9 1) { austinEtj with extendedAquiferOrdinance := true }
#guard !sectionApplies (date 2025 1 2) { austinEtj with insideFullPurposeLimits := true }

/-! ## § 26.179(d)–(f): the tract and its designation -/

structure Tract where
  /-- Area in hundredths of an acre, so that "in excess of 1,000 acres" by a
  fraction can be stated. -/
  acreHundredths : Nat
  /-- "all of its parts are physically adjacent, without regard to easements,
  rights-of-way, roads, streambeds, and public or quasi-public land". -/
  physicallyAdjacent : Bool
  /-- "part of an integrated development under common ownership or control". -/
  integratedDevelopment : Bool
  deriving DecidableEq, Repr

/-- (d): the two ways a tract is "deemed contiguous". -/
def contiguous (t : Tract) : Bool := t.physicallyAdjacent || t.integratedDevelopment

/-- What the size of a contiguous tract allows. -/
inductive Size where
  /-- "in excess of 1,000 acres": the owners "may designate". -/
  | designates
  /-- "less than 1,000 acres, but not less than 500 acres": only "Upon prior
  approval of the Commission". -/
  | needsApproval
  | neither
  deriving DecidableEq, Repr

/-- (d). A choice: a tract of exactly 1,000 acres is neither "in excess of 1,000
acres" nor "less than 1,000 acres", and neither sentence reaches it
(`CaseLaw.exactlyThousandAcres`). -/
def sizeClass (hundredths : Nat) : Size :=
  if 100_000 < hundredths then .designates
  else if 50_000 ≤ hundredths ∧ hundredths < 100_000 then .needsApproval
  else .neither

#guard sizeClass 100_050 == .designates && sizeClass 99_999 == .needsApproval
#guard sizeClass 50_000 == .needsApproval && sizeClass 49_999 == .neither
#guard sizeClass 100_000 == .neither

/-- (e): the description. -/
inductive LandDescription where
  | metesAndBounds | otherAdequate | inadequate
  deriving DecidableEq, Repr

structure Designation where
  tract : Tract
  description : LandDescription
  /-- "a general description of the proposed land uses". -/
  landUses : Bool
  /-- "a water quality plan for the zone". -/
  waterQualityPlan : Bool
  /-- "a general description of the water quality facilities and
  infrastructure". -/
  facilities : Bool
  /-- (f): "signed by the owner or owners of the land". -/
  signedByOwners : Bool
  /-- (f): recorded in the deed records "of the county in which the land is
  located". -/
  recorded : Option Day
  /-- (d): the day of the commission's approval, if any. -/
  approved : Option Day := none
  deriving Repr

/-- (e): what the designation must contain. -/
def contentsProper (d : Designation) : Bool :=
  d.description != .inadequate && d.landUses && d.waterQualityPlan && d.facilities

/-- (d)'s approval: not needed above 1,000 acres; between 500 and 1,000 it comes
first ("prior"). -/
def approvalSatisfied (d : Designation) (recorded : Day) : Bool :=
  match sizeClass d.tract.acreHundredths with
  | .designates => true
  | .needsApproval => d.approved.any (fun a => decide (a ≤ recorded))
  | .neither => false

/-- (f): the zone is "immediately effective upon recordation of the designation".
The day it is created, if the designation meets (d)–(f). -/
def createdOn (d : Designation) : Option Day :=
  d.recorded.filter fun r =>
    contiguous d.tract && contentsProper d && d.signedByOwners && approvalSatisfied d r

/-- (f): "notice of such filing shall be given to the city clerk ... and the clerk
of the county". A duty; the text does not make the zone's effect wait on it. -/
def filingNoticeGiven (toCityClerk toCountyClerk : Bool) : Bool := toCityClerk && toCountyClerk

def largeDesignation : Designation :=
  { tract := ⟨150_000, true, false⟩, description := .metesAndBounds, landUses := true,
    waterQualityPlan := true, facilities := true, signedByOwners := true,
    recorded := some (date 2000 3 6) }

#guard createdOn largeDesignation == some (date 2000 3 6)
#guard createdOn { largeDesignation with tract := ⟨80_000, true, false⟩ } == none
#guard createdOn { largeDesignation with tract := ⟨80_000, false, true⟩, approved := some (date 2000 3 1) }
  == some (date 2000 3 6)
#guard createdOn { largeDesignation with tract := ⟨80_000, true, false⟩, approved := some (date 2000 3 7) }
  == none
#guard createdOn { largeDesignation with facilities := false } == none
#guard filingNoticeGiven true true && !filingNoticeGiven true false

/-! ## § 26.179 in court -/

/-- What stands behind a plan. -/
inductive Standing where
  /-- The 1995 text, which *FM Properties* held unconstitutional. -/
  | heldUnconstitutional
  /-- The amended text, which no decision read here passes on. -/
  | asWritten
  deriving DecidableEq, Repr

/-- The 1999 amendment "only applies to water quality plans or amendments
submitted ... for review and approval on or after June 19, 1999" (ch. 1543, § 2,
as *FM Properties* reports it). For an earlier plan the 1995 text, held
unconstitutional (`CaseLaw.delegation1995_ruling`). -/
def standing (planSubmitted : Day) : Standing :=
  if date 1999 6 19 ≤ planSubmitted then .asWritten else .heldUnconstitutional

#guard standing (date 1999 6 19) == .asWritten && standing (date 1999 6 18) == .heldUnconstitutional

/-- The area as it stood on `day`: only the ordinances by then. -/
def Area.upTo (a : Area) (day : Day) : Area :=
  { a with ordinances := a.ordinances.filter (· ≤ day) }

/-- A zone has effect: the designation is recorded on or before `asOf`, not before
the Act that created the section, and meets
(d)–(f), the section applied to the area on the day of recording ((d): a tract
"located within an area subject to this section"), the plan is not under the text
held unconstitutional, and by `asOf` neither has the commission's termination
under (g) taken effect (`terminated`) nor an amendment excluding the land asked
about (`excluded`, as `amendmentEffectiveOn`). The facts of `a` other than its
dated ordinances are those of the day of recording.

A choice: a recorded zone does not end because the section later ceases to apply
to its area (`CaseLaw.laterIneligibility`). -/
def zoneInEffect (a : Area) (d : Designation) (planSubmitted asOf : Day)
    (terminated : Option Day := none) (excluded : Option Day := none) : Bool :=
  standing planSubmitted == .asWritten &&
    (createdOn d).any (fun c => decide (actEffective ≤ c) && decide (c ≤ asOf) &&
      sectionApplies c (a.upTo c)) &&
    !terminated.any (· ≤ asOf) && !excluded.any (· ≤ asOf)

#guard zoneInEffect austinEtj largeDesignation (date 2000 3 7) (date 2025 1 2)
#guard !zoneInEffect austinEtj largeDesignation (date 1998 3 7) (date 2025 1 2)
#guard !zoneInEffect austinEtj largeDesignation (date 2000 3 7) (date 2000 3 5)
-- Recorded before the 1995 Act took effect: no section to designate under.
#guard !zoneInEffect austinEtj { largeDesignation with recorded := some (date 1995 6 15) }
  (date 2000 3 7) (date 2025 1 2)
-- The third ordinance comes after the recording of March 6, 2000: never a zone.
#guard !zoneInEffect
  { austinEtj with ordinances := [date 1996 1 2, date 1997 1 2, date 2000 5 2] }
  largeDesignation (date 2000 3 7) (date 2025 1 2)
#guard zoneInEffect austinEtj largeDesignation (date 2000 3 7) (date 2009 6 1)
  (some (date 2010 6 1))
#guard !zoneInEffect austinEtj largeDesignation (date 2000 3 7) (date 2025 1 2)
  (some (date 2010 6 1))
#guard !zoneInEffect austinEtj largeDesignation (date 2000 3 7) (date 2025 1 2) none
  (some (date 2010 6 1))

/-! ## § 26.179(g): amendment and termination -/

/-- (g): an amendment "is effective on its filing in the deed records". One
"adding land to or excluding land from a zone must describe the boundaries of the
zone as enlarged or reduced by metes and bounds or other adequate legal
description." -/
def amendmentEffectiveOn (changesLand : Bool) (description : LandDescription) (filed : Option Day) :
    Option Day :=
  filed.filter fun _ => !changesLand || description != .inadequate

#guard amendmentEffectiveOn true .inadequate (some (date 2025 1 2)) == none
#guard amendmentEffectiveOn false .inadequate (some (date 2025 1 2)) == some (date 2025 1 2)

/-- (g): the commission "may terminate a zone" on application "by all owners of
land in a zone, or by each party authorized ... to amend". `authorized` lists,
for each party so authorized, whether it applied. -/
def mayTerminate (allOwnersApply : Bool) (authorized : List Bool) : Bool :=
  allOwnersApply || (!authorized.isEmpty && authorized.all id)

#guard mayTerminate true [] && mayTerminate false [true, true] && !mayTerminate false [true, false]
#guard !mayTerminate false []

/-! ## § 26.179(h)–(i): the water quality plan -/

/-- (h): the commission's review of a plan or amendment. -/
inductive Review where
  | pending
  | approved
  /-- Denied, and the denial is on appeal. -/
  | deniedOnAppeal
  /-- Denied, with the denial standing. -/
  | denied
  deriving DecidableEq, Repr

/-- (h): "signed and sealed by a registered professional engineer acknowledging
that the plan is designed to achieve the water quality protection standard". -/
def planSigned (signed sealed_ : Bool) : Bool := signed && sealed_

/-- (h): the commission "shall accept and approve the plan unless" it finds that
implementing it "will not reasonably attain" the protection. -/
def mustApprovePlan (findsWillNotAttain : Bool) : Bool := !findsWillNotAttain

/-- (h): amendments "shall be accepted ... unless there is a finding that the
amendment will impair the attainment". -/
def mustAcceptAmendment (findsWillImpair : Bool) : Bool := !findsWillImpair

#guard planSigned true true && !planSigned true false
#guard mustApprovePlan false && !mustApprovePlan true && mustAcceptAmendment false

/-- (h): review "shall be completed within 120 days of the date it is filed with
the commission". The section says nothing of a review that is not; no approval is
deemed (`CaseLaw.lateReview`). -/
def reviewLastDay (holiday : Holidays) (filed : Day) : Day := lastDayAfter holiday filed 120

#guard reviewLastDay noHolidays (date 2025 1 2) == date 2025 5 2

/-- (h): the plan is "effective upon recordation" and applies "during the period
of review and approval by the commission or appeal of the denial". -/
def planApplies (recorded : Option Day) (asOf : Day) (r : Review) : Bool :=
  recorded.any (fun d => decide (d ≤ asOf)) && r != .denied

/-- (h): "New development under a plan may not proceed until the plan or amendment
to the plan, as appropriate, has been approved by the commission." -/
def mayDevelop (r : Review) : Bool := r == .approved

#guard planApplies (some (date 2025 1 2)) (date 2025 2 3) .pending && !mayDevelop .pending
#guard !planApplies none (date 2025 2 3) .approved && !planApplies (some (date 2025 1 2)) (date 2025 2 3) .denied
#guard mayDevelop .approved && !mayDevelop .deniedOnAppeal

/-- (h): "A public hearing on the plan shall not be required", nor may review
"be delayed pending the adoption of rules". -/
def publicHearingRequired : Bool := false

def mayDelayForRules : Bool := false

#guard !publicHearingRequired && !mayDelayForRules

/-- (h): "The commission shall have the burden of proof for the denial". -/
inductive Bearer where
  | commission | applicant
  deriving DecidableEq, Repr

def burdenOnDenial : Bearer := .commission

/-- (h): "any such denial shall be appealable to a court of competent
jurisdiction." The appeal given is of a denial; following *FM Properties*
(`CaseLaw.appealOfApproval_ruling`), a person affected has none from the plan or
its approval. -/
inductive PlanAct where
  | denial | approval | plan | designation
  deriving DecidableEq, Repr

def appealGiven : PlanAct → Bool
  | .denial => true
  | .approval | .plan | .designation => false

#guard burdenOnDenial == .commission && appealGiven .denial && !appealGiven .approval

/-- (h) and (q): fees "reasonable and necessary" and "adequate to recover" the
costs of administering the section, and of monitoring. -/
def feesProper (reasonableAndNecessary : Bool) (fees costs : Cents) : Bool :=
  reasonableAndNecessary && costs ≤ fees

/-- (h): review is by "the commission staff that is responsible for reviewing
pollution abatement plans in the county where the zone is located". -/
def reviewStaffProper (reviewsAbatementPlansInZonesCounty : Bool) : Bool :=
  reviewsAbatementPlansInZonesCounty

#guard feesProper true 500_00 500_00 && !feesProper true 499_99 500_00 && reviewStaffProper true

/-- (i): "The water quality plan for a zone shall be a covenant running with the
land." It binds whoever holds the land, not only the one who recorded it. -/
def planBinds (ownsLandInZone _isOriginalOwner : Bool) : Bool := ownsLandInZone

#guard planBinds true false

/-! ## § 26.179(j): the municipality -/

/-- A municipal ordinance, rule or requirement sought to be enforced in a zone. -/
structure Measure where
  /-- "technical review and inspections for utilities connecting to a municipally
  owned water or wastewater system". -/
  utilityConnectionReview : Bool
  /-- "inconsistent with the land use plan and the water quality plan". -/
  inconsistent : Bool
  /-- It would "limit, modify, or impair the ability to implement and operate" the
  plans "as filed". -/
  impairs : Bool
  deriving DecidableEq, Repr

/-- (j): may the municipality enforce it in a zone in effect? `agreed`: an
agreement under (m) authorizes its enforcement ((m)(1)(C)) or waives (j) as to it
(`agreedBy`).

A choice: "which are inconsistent ... or which in any way limit, modify, or impair"
qualifies everything listed, not only "environmental regulations", as *FM
Properties* paraphrased the provision without having to choose
(`CaseLaw.measureQualifierReach`). -/
def mayEnforceInZone (m : Measure) (agreed : Bool := false) : Bool :=
  agreed || m.utilityConnectionReview || (!m.inconsistent && !m.impairs)

#guard mayEnforceInZone ⟨true, true, true⟩ && mayEnforceInZone ⟨false, false, false⟩
#guard !mayEnforceInZone ⟨false, true, false⟩ && !mayEnforceInZone ⟨false, false, true⟩
#guard mayEnforceInZone ⟨false, true, true⟩ true

/-- (j) bars nothing where no zone is in effect (`zoneInEffect`): `true` then
means only that this section does not stand in the way. -/
def municipalityMayEnforce (inEffect : Bool) (m : Measure) (agreed : Bool := false) : Bool :=
  !inEffect || mayEnforceInZone m agreed

#guard municipalityMayEnforce false ⟨false, true, true⟩ && !municipalityMayEnforce true ⟨false, true, true⟩

/-- What else the municipality may wish to do in a zone. -/
inductive Power where
  | feesOrAssessments
  | eminentDomain
  deriving DecidableEq, Repr

/-- (j): "nor shall a municipality collect fees or assessments or exercise powers
of eminent domain within a zone until the zone has been annexed". `waived`: an
agreement under (m) waives this (`agreedBy`). -/
def mayExercise (annexed : Bool) (_ : Power) (waived : Bool := false) : Bool := annexed || waived

#guard !mayExercise false .eminentDomain && mayExercise true .feesOrAssessments

/-- (j): annexation "only after the installation and completion of 90 percent of
all facilities and infrastructure described in the water quality plan for the
entire zone as being necessary ... or the expiration of 20 years from the date of
designation of the zone, whichever occurs first." `percentComplete` is in whole
percent, rounded down. The 20 years have expired the day after their last day.
`immune`: an agreed immunity from annexation runs that day (`annexationImmune`);
`waived`: an agreement under (m) waives the condition (`agreedBy`).

A choice: the 20 years are a period under Gov't Code § 311.014(b), so a 20th
anniversary on a weekend or holiday is extended (`CaseLaw.twentyYearsRoll`). -/
def mayAnnex (holiday : Holidays) (percentComplete : Nat) (designated day : Day)
    (immune : Bool := false) (waived : Bool := false) : Bool :=
  !immune &&
    (waived || 90 ≤ percentComplete ||
      (plusYears designated 20).rollPast (closed holiday) < day)

#guard mayAnnex noHolidays 90 (date 2000 3 6) (date 2001 1 2)
#guard !mayAnnex noHolidays 89 (date 2000 3 6) (date 2020 3 6)
#guard mayAnnex noHolidays 0 (date 2000 3 6) (date 2020 3 7)
-- Saturday March 7, 2020: the period runs through Monday the 9th.
#guard !mayAnnex noHolidays 0 (date 2000 3 7) (date 2020 3 9)
#guard mayAnnex noHolidays 0 (date 2000 3 7) (date 2020 3 10)
#guard !mayAnnex noHolidays 95 (date 2000 3 6) (date 2005 1 3) true
#guard mayAnnex noHolidays 0 (date 2000 3 6) (date 2005 1 3) false true

/-! ## § 26.179(k)–(l): plats, and other requirements -/

/-- (k): the municipality and the commissioners court "shall" approve a plat that
complies with "the subdivision design regulations of the county" and is
acknowledged by a registered professional engineer as in compliance with the water
quality plan. -/
def mustApprovePlat (compliesWithCountyDesign engineerAcknowledged : Bool) : Bool :=
  compliesWithCountyDesign && engineerAcknowledged

#guard mustApprovePlat true true && !mustApprovePlat true false && !mustApprovePlat false true

/-- A requirement for the protection of water quality. -/
inductive Requirement where
  /-- A state law or commission rule, by the day it took effect. -/
  | stateLawOrRule (since : Day)
  /-- Another state requirement, or a local one. -/
  | otherStateOrLocal
  /-- A measure of "a conservation and reclamation district comprising more than
  two counties" for the watershed of a lake or reservoir. -/
  | districtMeasure (counties : Nat) (acreFeet : Nat) (appliesToWatershed : Bool)
  deriving DecidableEq, Repr

/-- (l)(2): a district "comprising more than two counties", for a lake or
reservoir "that impounds at least 4,000 acre-feet of water". -/
def preservedDistrictMeasure (counties acreFeet : Nat) (appliesToWatershed : Bool) : Bool :=
  2 < counties && 4000 ≤ acreFeet && appliesToWatershed

/-- (l): is a conforming zone "presumed to satisfy" the requirement? Not a state
law or rule "in effect on the date the zoning is designated", which development
"shall comply with" (1), nor a district measure that (2) preserves. -/
def presumedSatisfied (designated : Day) : Requirement → Bool
  | .stateLawOrRule since => designated < since
  | .otherStateOrLocal => true
  | .districtMeasure c a w => !preservedDistrictMeasure c a w

#guard !presumedSatisfied (date 2000 3 6) (.stateLawOrRule (date 2000 3 6))
#guard presumedSatisfied (date 2000 3 6) (.stateLawOrRule (date 2000 3 7))
#guard !presumedSatisfied (date 2000 3 6) (.districtMeasure 3 4000 true)
#guard presumedSatisfied (date 2000 3 6) (.districtMeasure 2 4000 true)
#guard presumedSatisfied (date 2000 3 6) (.districtMeasure 3 3999 true)

/-! ## § 26.179(m)–(n): agreements and federal requirements -/

structure Agreement where
  /-- The day it was entered into. -/
  entered : Day
  /-- Between owners of land in the zone and the municipality. -/
  betweenOwnerAndMunicipality : Bool
  inWriting : Bool
  /-- It meets "the requirements of" an agreement under Local Government Code
  § 42.046: signed by both parties and by every other person with a recorded
  interest in the land, and recorded in the deed records. -/
  meets42046 : Bool
  /-- "the effective date of the agreement". -/
  effective : Day
  deriving DecidableEq, Repr

/-- (m)(1)–(2): may the owner waive provisions of the section under it? Entered
into "after the effective date of this Act".

A choice: "the requirements of" § 42.046 means its formalities, not the
conditions of a planned unit development district (disannexed land, 250 acres)
(`CaseLaw.agreementRequirements`). -/
def agreementValid (a : Agreement) : Bool :=
  actEffective < a.entered && a.betweenOwnerAndMunicipality && a.inWriting && a.meets42046

def sampleAgreement : Agreement := ⟨date 1996 1 2, true, true, true, date 1996 1 2⟩

#guard agreementValid sampleAgreement && !agreementValid { sampleAgreement with entered := actEffective }
#guard !agreementValid { sampleAgreement with inWriting := false }

/-- (m)(1)(A)–(F): what "the parties may agree". -/
inductive Term where
  /-- (A): continued extraterritorial status and immunity from annexation, until
  `until_`. -/
  | noAnnexation (until_ : Day)
  /-- (B): authorize certain land uses and development. -/
  | landUses
  /-- (C): municipal enforcement of certain land use and development
  regulations, as agreed. -/
  | municipalEnforcement
  /-- (D): vary watershed protection regulations. -/
  | varyWatershed
  /-- (E): authorize or restrict political subdivisions. -/
  | politicalSubdivisions
  /-- (F): other terms, including zoning after annexation, water and wastewater
  service, and waiver of provisions of the section. -/
  | other
  deriving DecidableEq, Repr

/-- (A): "for a period not to exceed 15 years after the effective date of the
agreement". -/
def termAllowed (agreementEffective : Day) : Term → Bool
  | .noAnnexation u => u ≤ plusYears agreementEffective 15
  | _ => true

#guard termAllowed (date 1996 1 2) (.noAnnexation (date 2011 1 2))
#guard !termAllowed (date 1996 1 2) (.noAnnexation (date 2011 1 3))

/-- (m)(1): does a valid agreement, effective by `day`, reach the matter asked
about? `covers`: its terms authorize the enforcement ((C)) or waive the provision
of this section ((F) and "may be waived"). -/
def agreedBy (a : Agreement) (day : Day) (covers : Bool) : Bool :=
  agreementValid a && a.effective ≤ day && covers

/-- (m)(1)(A): is the zone immune from annexation on `day` under the term?
"until_" is the last day of the immunity.

A choice: a term longer than 15 years is not one the parties may agree and gives
no immunity, rather than being cut down to 15 years
(`CaseLaw.overlongImmunity`). -/
def annexationImmune (a : Agreement) (t : Term) (day : Day) : Bool :=
  agreementValid a && termAllowed a.effective t &&
    match t with
    | .noAnnexation u => a.effective ≤ day && day ≤ u
    | _ => false

#guard agreedBy sampleAgreement (date 2000 1 3) true && !agreedBy sampleAgreement (date 2000 1 3) false
#guard annexationImmune sampleAgreement (.noAnnexation (date 2011 1 2)) (date 2005 1 3)
#guard !annexationImmune sampleAgreement (.noAnnexation (date 2011 1 2)) (date 2011 1 3)
#guard !annexationImmune sampleAgreement (.noAnnexation (date 2012 1 2)) (date 2005 1 3)

/-- (n): beyond (a)'s two methods, the commission "may require and enforce
additional water quality protection measures to comply with mandatory federal"
requirements. -/
def mayRequireAdditional (neededForFederalMandate : Bool) : Bool := neededForFederalMandate

#guard mayRequireAdditional true && !mayRequireAdditional false

/-! ## § 26.179(p): leaving the extraterritorial jurisdiction -/

/-- (p): "If a municipality's action results in part of a zone being located
outside the municipality's extraterritorial jurisdiction, the entire zone is
removed". -/
def entireZoneRemoved (cityActionPutsPartOutside : Bool) : Bool := cityActionPutsPartOutside

/-- (p): a removed zone "may not be brought into" that jurisdiction "before the
20th anniversary of the date on which the zone was designated." -/
def mayBeBroughtBack (designated day : Day) : Bool := plusYears designated 20 ≤ day

#guard entireZoneRemoved true
#guard mayBeBroughtBack (date 2000 3 6) (date 2020 3 6) && !mayBeBroughtBack (date 2000 3 6) (date 2020 3 5)

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.WA, "5.115"), (.WA, "5.556"), (.WA, "13.002"), (.WA, "13.043"), (.WA, "13.0431"),
   (.WA, "26.179"), (.WA, "1.002"), (.GV, "311.014"), (.UT, "182.052"), (.LG, "42.046"),
   (.LG, "572.052"), (.LG, "572.061")]

#guard citesExist cites

/-- **A public-wide interest never qualifies**, whatever else it is. -/
theorem general_public_never (i : Interest) (h : i.commonToPublic = true) :
    isAffectedPerson i = false := by simp [isAffectedPerson, h]

/-- **Without timely comments no requestor is found affected** on a referred
matter under the 2015 law. -/
theorem no_comments_no_finding (h : PermitHistory) (r : HearingRequest) (i : Interest)
    (ha : amendments2015Apply h = true) (hc : r.timelyComments = false) :
    mayFindAffected true h r i = false := by
  simp [mayFindAffected, findingBarred, ha, hc]

/-- **A river authority is never barred** by (b) from contesting. -/
theorem river_authority_not_barred (n : Bool) (d : Day) : contestBarred .riverAuthority n d = false := by
  simp [contestBarred]

/-- **A municipally owned utility's rates are never appealed under (a).** -/
theorem no_party_appeal_for_mou (a : PartyAppeal) (h : a.municipallyOwnedUtility = true) :
    mayAppealA a = false := by simp [mayAppealA, h]

/-- **A Class A utility's appeal period is a third of the others'.** -/
theorem periodA_values (a b : PartyAppeal) (ha : isClassA a.publicUtility a.taps = true)
    (hb : isClassA b.publicUtility b.taps = false) :
    periodA a = 30 ∧ periodA b = 90 ∧ 3 * periodA a = periodA b := by
  simp [periodA, ha, hb]

/-- **Ratepayers inside a city cannot appeal its own utility's rates** under (b). -/
theorem inside_city_no_appeal (d : Day) (t : Option Takeover) (s : Service) (x : Bool) :
    mayAppealB d (.municipallyOwned false t) s x = false := by
  simp [mayAppealB, entityListed]

/-- **Never more than 10,000 signatures.** -/
theorem signatures_capped (n : Nat) : signaturesNeeded n ≤ 10000 := Nat.min_le_left _ _

/-- **Below the cap, the signatures needed are at least 10 percent.** -/
theorem signatures_ten_percent (n : Nat) (h : signaturesNeeded n < 10000) :
    n ≤ 10 * signaturesNeeded n := by
  unfold signaturesNeeded at *; omega

/-- **One person is one ratepayer however many bills.** -/
theorem many_bills_one (p : PersonId) (n : Nat) :
    ratepayerCount (List.replicate (n + 1) p) = 1 := by
  simp [ratepayerCount, List.replicate_succ, List.eraseDups_cons]

/-- **The county's notice falls under two periods**: 60 days as a political
subdivision's and 30 under (k). The file takes 30. -/
theorem county_two_periods :
    noticeLastDay noHolidays .politicalSubdivision (date 2025 6 2)
      ≠ noticeLastDay noHolidays .affectedCounty (date 2025 6 2) := by decide

/-- **(a)(1) and (a)(2) alike are enough**, but only (1) carries monitoring. -/
theorem capture_no_monitoring (c : Bool) : monitoringRequired .capture c = false := rfl

/-- **A half-inch storm counts for the baseline and not for the yearly four**:
"one-half inch or more" against "greater than one-half inch". -/
theorem half_inch_two_thresholds (s : Storm) (h : s.rain = 50) (hc : s.composite = true) :
    [s].filter (fun s => 50 ≤ s.rain && s.composite) = [s] ∧ [s.rain].filter (50 < ·) = [] := by
  simp [h, hc]

/-- **Exactly 1,000 acres falls between (d)'s two sentences.** -/
theorem thousand_acres_gap : sizeClass 100_000 = .neither ∧ sizeClass 100_001 = .designates ∧
    sizeClass 99_999 = .needsApproval := by decide

/-- **A plan under the 1995 text gives no zone**, whatever was recorded. -/
theorem old_plan_no_zone (a : Area) (d : Designation) (s asOf : Day) (t x : Option Day)
    (h : s < date 1999 6 19) : zoneInEffect a d s asOf t x = false := by
  have : ¬ date 1999 6 19 ≤ s := Nat.not_le.mpr h
  simp [zoneInEffect, standing, this]

/-- **Nor does such a plan keep any municipal measure out.** -/
theorem old_plan_city_free (a : Area) (d : Designation) (s asOf : Day) (t x : Option Day)
    (m : Measure) (agreed : Bool) (h : s < date 1999 6 19) :
    municipalityMayEnforce (zoneInEffect a d s asOf t x) m agreed = true := by
  simp [municipalityMayEnforce, old_plan_no_zone a d s asOf t x h]

/-- **A plan can apply while no new development may proceed under it.** -/
theorem applies_but_no_development :
    planApplies (some (date 2025 1 2)) (date 2025 2 3) .pending = true ∧ mayDevelop .pending = false := by
  decide

/-- **On the 20th anniversary a removed zone may return, but the same count does
not yet open annexation**: "before the 20th anniversary" against "after ... the
expiration of 20 years". -/
theorem twentieth_anniversary :
    mayBeBroughtBack (date 2000 3 6) (date 2020 3 6) = true ∧
      mayAnnex noHolidays 0 (date 2000 3 6) (date 2020 3 6) = false := by decide

/-! ## Questions only case law can settle -/

namespace CaseLaw

def delegation1995 : OpenQuestion where
  sections := [(.WA, "26.179")]
  question := "Is § 26.179, which lets private landowners designate water quality protection \
    zones, an unconstitutional delegation of legislative power?"
  assumed := "Yes for the 1995 text, which still governs a plan submitted before June 19, 1999: \
    no zone has effect under it (`standing`, `zoneInEffect`)."

def delegation1995_ruling : Ruling delegation1995 where
  citation := "FM Props. Operating Co. v. City of Austin, 22 S.W.3d 868 (Tex. 2000) (No. 98-0685)"
  opinion := 1376983
  court := .highest
  words := "We hold that section 26.179 of the Texas Water Code is an unconstitutional delegation \
    of legislative power to private landowners."
  holding := "§ 26.179, in its 1995 form, unconstitutionally delegates legislative power to \
    private landowners."
  changed := true
  currency := "The court cites only the 1995 version: the 1999 amendment applies to plans or \
    amendments submitted on or after June 19, 1999, and the court said it did not apply to the \
    case. So the holding is applied only to earlier plans. The later amendments (2023 H.B. 4559, \
    population in (o); 2025 S.B. 766, the agency's name in (b)) leave the delegation to landowners \
    as it was, so they do not change the answer for an earlier plan. Whether the amended text is \
    valid is `delegationAsAmended`."

def appealOfApproval : OpenQuestion where
  sections := [(.WA, "26.179")]
  question := "§ 26.179(h) makes a denial of a water quality plan appealable. May a person affected \
    by a plan, or by the commission's approval of it, appeal?"
  assumed := "No: an appeal is given of a denial only (`appealGiven`)."

def appealOfApproval_ruling : Ruling appealOfApproval where
  citation := "FM Props. Operating Co. v. City of Austin, 22 S.W.3d 868, 885 (Tex. 2000) (No. 98-0685)"
  opinion := 1376983
  court := .highest
  words := "Section 26.177(d) shows that the Legislature knows how to provide a right of appeal to \
    persons affected by a water quality plan or government action relating to a plan. Yet, the \
    Legislature chose not to provide such a right to persons affected by section 26.179 plans or \
    TNRCC approval of plans."
  holding := "The section gives an appeal from the denial of a plan or amendment and none to \
    persons affected by a plan or by its approval."
  changed := false
  currency := "The court read the 1995 text, where the appeal of a denial was in subsection (g). \
    It is now in (h), still of a denial only, and no amendment since has added an appeal of a plan \
    or its approval."

def delegationAsAmended : OpenQuestion where
  sections := [(.WA, "26.179")]
  question := "Is § 26.179 as amended in 1999 and since, for a plan submitted on or after June 19, \
    1999, still an unconstitutional delegation of legislative power?"
  assumed := "Not decided here: the definitions give the amended text its words (`standing`)."

def exactlyThousandAcres : OpenQuestion where
  sections := [(.WA, "26.179")]
  question := "§ 26.179(d) speaks of a tract 'in excess of 1,000 acres' and of one 'less than 1,000 \
    acres, but not less than 500'. May the owner of exactly 1,000 acres designate a zone?"
  assumed := "Neither sentence reaches it (`sizeClass`)."

def ordinanceCountPeriod : OpenQuestion where
  sections := [(.WA, "26.179")]
  question := "Does § 26.179(c)(2)'s 'any five-year period' include periods, or ordinances, before \
    the Act took effect?"
  assumed := "No: only ordinances from June 16, 1995 on are counted under (2) (`meetsC2`)."

def measureQualifierReach : OpenQuestion where
  sections := [(.WA, "26.179")]
  question := "In § 26.179(j), does 'which are inconsistent with ... or ... impair' qualify every \
    listed ordinance and requirement, or only 'environmental regulations'?"
  assumed := "Every one (`mayEnforceInZone`)."

def lateReview : OpenQuestion where
  sections := [(.WA, "26.179")]
  question := "If the commission does not complete its review of a water quality plan within 120 \
    days, is the plan approved?"
  assumed := "No: nothing is deemed, and new development waits for approval."

def reportWithoutMonitoring : OpenQuestion where
  sections := [(.WA, "26.179")]
  question := "Once the commission determines that monitoring is no longer required, is the April \
    1 report, with its description of best management practices, still due?"
  assumed := "No (`reportLastDay`)."

def agreementRequirements : OpenQuestion where
  sections := [(.WA, "26.179"), (.LG, "42.046")]
  question := "Which 'requirements of' an agreement under Local Government Code § 42.046 must a \
    § 26.179(m) agreement meet: its formalities, or also the conditions of a planned unit \
    development district?"
  assumed := "Its formalities: signatures and recording (`Agreement.meets42046`)."

def noticeRecipients : OpenQuestion where
  sections := [(.WA, "5.115")]
  question := "Does § 5.115(a)'s definition, made 'For the purpose of an administrative hearing', \
    govern who is 'any person who may be affected' to whom (b) requires notice?"
  assumed := "Yes (`owedNotice`)."

def withdrawnRefiledOnDay : OpenQuestion where
  sections := [(.WA, "5.115")]
  question := "S.B. 709 § 5(c)(1) saves to the former law certain refiled applications 'filed after' \
    September 1, 2015, while § 5(a) reaches those filed 'on or after' it. Is one refiled on that \
    day under the new law?"
  assumed := "Yes (`amendments2015Apply`)."

def laterJudicialProceeding : OpenQuestion where
  sections := [(.WA, "5.115")]
  question := "For an application filed before September 1, 2015 and challenged in a judicial \
    proceeding initiated after it, do the S.B. 709 changes apply (§ 5(a)(2)) or not (§ 5(b))?"
  assumed := "Not: the application's filing date decides (`bothClausesSpeak`)."

def defectiveBoardNotice : OpenQuestion where
  sections := [(.WA, "5.115")]
  question := "Is a commission action voidable under § 5.115(g) when notice reached the School Land \
    Board but delivery was not complete, or the notice omitted a required item?"
  assumed := "Yes; and delivery completed on the day of the action is in time \
    (`voidableByBoard`)."

def serviceWithinPeriod : OpenQuestion where
  sections := [(.WA, "13.043")]
  question := "Must copies be served on all parties within the appeal period of § 13.043(a), or only \
    the petition filed within it?"
  assumed := "Both within the period (`initiatedInTimeA`)."

def adverseEffectReach : OpenQuestion where
  sections := [(.WA, "13.043")]
  question := "Does 'if the ratepayer's rates are actually or may be adversely affected' in \
    § 13.043(b)(6) qualify the other subdivisions too?"
  assumed := "No: only the affected county's utility (`entityListed`)."

def takeoverExceptionReach : OpenQuestion where
  sections := [(.WA, "13.043")]
  question := "Does § 13.043(b-4) take (b)(3) away from a municipally owned utility altogether, or \
    only for the ratepayers it took over in one of the three ways?"
  assumed := "Only for those ratepayers (`excludedByB4`)."

def separateClassCount : OpenQuestion where
  sections := [(.WA, "13.043")]
  question := "Where inside and outside ratepayers of a district are separate classes, is the 10 \
    percent of § 13.043(c) counted within the appealing class?"
  assumed := "Yes (`enoughInClass`)."

def spouseSignatureForTwo : OpenQuestion where
  sections := [(.WA, "13.043")]
  question := "Does one signature count for two ratepayers where the signer holds one account and \
    is the spouse of another account holder?"
  assumed := "Yes (`signedRatepayers`)."

def hardshipEffect : OpenQuestion where
  sections := [(.WA, "13.043")]
  question := "What does a determination of financial hardship under § 13.043(e) do to the period \
    the commission's rates remain in effect?"
  assumed := "It lifts the first-anniversary floor: they last until the provider changes them \
    (`ratesEnd`)."

def agencyRateStandard : OpenQuestion where
  sections := [(.WA, "13.043"), (.LG, "572.061")]
  question := "Does § 13.043(j) still apply to a public utility agency's rate, given (j-1)'s \
    'Notwithstanding Subsection (j)'?"
  assumed := "Yes, beside (j-1) (`commissionMayFix`)."

def wholesaleExclusionReach : OpenQuestion where
  sections := [(.WA, "13.043")]
  question := "S.B. 740 added § 13.043(f-1) with no transition clause. Does it reach decisions made, \
    or appeals pending, before September 1, 2025?"
  assumed := "It reaches decisions made on or after that day (`mayAppealF`)."

def countyNoticePeriod : OpenQuestion where
  sections := [(.WA, "13.043")]
  question := "Has an affected county, a political subdivision, 60 days under § 13.043(i) or 30 \
    under (k) to give notice of a rate change?"
  assumed := "30 days (`noticeLastDay`)."

def laterIneligibility : OpenQuestion where
  sections := [(.WA, "26.179")]
  question := "Does a recorded water quality protection zone end if § 26.179 later ceases to apply \
    to its area, as by a change in the municipality's population or limits or under (o)?"
  assumed := "No: the section must apply on the day the designation is recorded (`zoneInEffect`)."

def twentyYearsRoll : OpenQuestion where
  sections := [(.WA, "26.179"), (.GV, "311.014"), (.WA, "1.002")]
  question := "Does Gov't Code § 311.014(b) extend the 20 years of § 26.179(j) when the 20th \
    anniversary of the designation is a weekend or legal holiday?"
  assumed := "Yes (`mayAnnex`)."

def overlongImmunity : OpenQuestion where
  sections := [(.WA, "26.179")]
  question := "If an agreement under § 26.179(m) guarantees immunity from annexation for more than \
    15 years, is the term good for 15 years or not at all?"
  assumed := "Not at all (`annexationImmune`)."

def windowOpening : OpenQuestion where
  sections := [(.WA, "13.043")]
  question := "Is a petition filed before September 1, 2021 within the window of S.B. 387 § 2, \
    which names only its last day?"
  assumed := "No: the window opens when the Act took effect (`sb387Window`)."

def rateAmendmentsReach : OpenQuestion where
  sections := [(.WA, "13.043")]
  question := "S.B. 387 § 1 added (b-4), and S.B. 1169 § 13 added (b)(5), (i-1), (j-1) and the \
    words of (i) on public utility agencies, with no transition clause. Which day decides whether \
    they apply?"
  assumed := "The day of the decision appealed or noticed (`entityListed`, `excludedByB4`, \
    `owedRateNotice`, `commissionMayFix`)."

theorem laterIneligibility_settled : Settled laterIneligibility := sorry
theorem twentyYearsRoll_settled : Settled twentyYearsRoll := sorry
theorem overlongImmunity_settled : Settled overlongImmunity := sorry
theorem windowOpening_settled : Settled windowOpening := sorry
theorem rateAmendmentsReach_settled : Settled rateAmendmentsReach := sorry
theorem delegationAsAmended_settled : Settled delegationAsAmended := sorry
theorem exactlyThousandAcres_settled : Settled exactlyThousandAcres := sorry
theorem ordinanceCountPeriod_settled : Settled ordinanceCountPeriod := sorry
theorem measureQualifierReach_settled : Settled measureQualifierReach := sorry
theorem lateReview_settled : Settled lateReview := sorry
theorem reportWithoutMonitoring_settled : Settled reportWithoutMonitoring := sorry
theorem agreementRequirements_settled : Settled agreementRequirements := sorry
theorem noticeRecipients_settled : Settled noticeRecipients := sorry
theorem withdrawnRefiledOnDay_settled : Settled withdrawnRefiledOnDay := sorry
theorem laterJudicialProceeding_settled : Settled laterJudicialProceeding := sorry
theorem defectiveBoardNotice_settled : Settled defectiveBoardNotice := sorry
theorem serviceWithinPeriod_settled : Settled serviceWithinPeriod := sorry
theorem adverseEffectReach_settled : Settled adverseEffectReach := sorry
theorem takeoverExceptionReach_settled : Settled takeoverExceptionReach := sorry
theorem separateClassCount_settled : Settled separateClassCount := sorry
theorem spouseSignatureForTwo_settled : Settled spouseSignatureForTwo := sorry
theorem hardshipEffect_settled : Settled hardshipEffect := sorry
theorem agencyRateStandard_settled : Settled agencyRateStandard := sorry
theorem wholesaleExclusionReach_settled : Settled wholesaleExclusionReach := sorry
theorem countyNoticePeriod_settled : Settled countyNoticePeriod := sorry

end CaseLaw

end TxLaw.Rules.WA.RatesAndWaterQualityProtection
