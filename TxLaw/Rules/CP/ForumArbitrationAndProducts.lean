import TxLaw.Rules.Core
import TxLaw.Rules.CP.Venue

/-!
# Civil Practice and Remedies Code §§ 15.011, 71.051, 82.002, 171.001, 13.001, 37.003

Six sections Texas courts cite often, from the official text, current through
2025. The suit's general venue rules are in `TxLaw.Rules.CP.Venue`; appeals and
vacatur under chapter 171 are in `TxLaw.Rules.CP.ArbitrationAppealsAndMediation`.

**Modelled.**
* § 1, venue for land: § 15.011, with what displaces or enforces it: joined
  claims (§ 15.004), counterclaims, cross claims and third-party claims
  (§ 15.062(a); § 15.062(b), on a plaintiff's claim against a third-party
  defendant, is not), major-transaction agreements (§ 15.020(a), (c), (d)), transfer
  on motion (§ 15.063(1)) and mandamus (§ 15.0642). The county an agreement
  requires under § 15.020(c)(2) is one where the suit may be brought, so it is
  not transferred out of it.
* § 2, forum non conveniens: § 71.051(b)–(i).
* § 3, a manufacturer's duty to indemnify a seller: § 82.002(a)–(g), with the
  definition of "products liability action" (§ 82.001(2)).
* § 4, arbitration agreements: § 171.001, the exclusions of § 171.002(a)–(c),
  § 171.021(a)–(b), § 171.022 and § 171.026.
* § 5, § 13.001: dismissal when an affidavit of inability to pay was filed.
* § 6, § 37.003, with refusal (§ 37.008) and non-parties (§ 37.006(a)).

**Which day a rule reads.** § 71.051(e) and (h) as set out here apply only to an
action commenced on or after June 16, 2015 (H.B. 1692, § 2). The earlier text is
not modelled: `forumOutcome` answers `earlierText` for an earlier action.
§ 71.051(b) has read "shall consider" for actions filed on or after Sept. 1,
2005 (H.B. 755, § 2). § 15.020(d)(2) says "void" for a contract entered into or
renewed on or after Sept. 1, 2025, and "voidable" for an earlier one
(H.B. 2960, §§ 3–4); it is one finding here.

The 180th day of § 71.051(d) and the last day under § 15.0642 are extended past
a Saturday, Sunday or legal holiday under Gov't Code § 311.014(b), which CP
§ 1.002 applies to this code. The holidays are an argument.

**Not modelled.**
* § 15.011: whether a suit's substance is one of the five kinds of action (the
  kind is an input), and the other mandatory venue provisions (§ 15.015 on
  counties, § 15.016 on other statutes), except to show that two can name
  different counties. § 15.020(b) and (e). Which county is proper when
  § 15.020(c)(1) bars every county holding the land: `s15_063_1` gives no answer.
  Reversal on appeal for improper venue is § 15.064(b), in `CP.Venue`.
  Waiver of a venue objection is Tex. R. Civ. P. 86; its deadline is an input.
* § 71.051(a) is repealed. Forum non conveniens for claims other than personal
  injury and wrongful death (common law). What makes a forum adequate, and how
  private and public interests balance, are findings.
* § 82.002: which manufacturer in a chain of distribution owes the indemnity,
  and whether a loss is tied to its product (findings). §§ 82.003–82.008
  (liability of sellers and defenses).
* § 171.002(d) (business court jurisdiction, no rule on the agreement); the
  Federal Arbitration Act and its preemption; common-law arbitration of an
  agreement outside the chapter; waiver; who decides arbitrability;
  §§ 171.023–171.025 (stays and where to apply). What is a ground for revoking
  a contract, and unconscionability, are findings.
* §§ 13.002 and 13.003 (costs and the free record; § 13.003 is read in
  `TxLaw.Rules.GV.AppellateFilingFees`). An inmate's suit also falls under
  chapter 14 (`TxLaw.Rules.CP.InmateLitigation`).
* § 37.003: whether a court is a court of record, its jurisdiction, which
  includes a justiciable controversy
  (`TxLaw.Precedent.DeclaratoryJusticiability`), and governmental immunity.
  Subject matter under § 37.004 and § 37.005 (an input), fees under § 37.009
  (`CP.DeclaratoryAndAbortionSuitFees`).

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.ForumArbitrationAndProducts

open TxLaw.Rules.CP.Venue (County)

/-- A Saturday, Sunday or legal holiday: Gov't Code § 311.014(b). -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-! ## 1. § 15.011: venue for land -/

/-- The kinds of action § 15.011 names, and any other. -/
inductive LandAction where
  /-- "for recovery of real property or an estate or interest in real property" -/
  | recovery
  /-- "for partition of real property" -/
  | partition
  /-- "to remove encumbrances from the title to real property" -/
  | removeEncumbrances
  /-- "for recovery of damages to real property" -/
  | damagesToProperty
  /-- "to quiet title to real property" -/
  | quietTitle
  | other
  deriving DecidableEq, Repr

/-- The five actions § 15.011 reaches. -/
def s15_011_applies (a : LandAction) : Bool := a != .other

/-- How the claim is pleaded: § 15.062(a) names the last three. -/
inductive Pleading where
  | original | counterclaim | crossClaim | thirdParty
  deriving DecidableEq, Repr

/-- The venue clause of § 15.020(c) that the party bringing the action agreed to. -/
inductive VenueClause where
  /-- (c)(1): "may not be brought in that county" -/
  | notIn (c : County)
  /-- (c)(2): "must be brought in another county of this state or in another
  jurisdiction". `none`: another jurisdiction. -/
  | mustBeIn (c : Option County)
  deriving DecidableEq, Repr

structure MajorDeal where
  /-- The "aggregate stated value" of the consideration under the written
  agreement. (a) -/
  statedValue : Cents
  /-- "entered into primarily for personal, family, or household purposes, or to
  settle a personal injury or wrongful death claim". (a) -/
  excludedPurpose : Bool := false
  clause : VenueClause
  /-- (c)(1), (2): "the action may be brought" in another county or
  jurisdiction, or in the one the agreement names. -/
  otherForumAvailable : Bool := true
  /-- (d)(1): "unconscionable at the time that it was made". -/
  unconscionableWhenMade : Bool := false
  /-- (d)(2): "void under Chapter 272, Business & Commerce Code". -/
  voidUnderChapter272 : Bool := false
  /-- (d)(3): "venue is established under a statute of this state other than
  this title". § 15.011 is in this title. -/
  venueUnderStatuteOutsideTitle : Bool := false
  deriving DecidableEq, Repr

/-- § 15.020(a): "equal to or greater than $1 million", and not one of the
excluded purposes. -/
def s15_020a (d : MajorDeal) : Bool := decide (1_000_000_00 ≤ d.statedValue) && !d.excludedPurpose

/-- § 15.020(d): "This section does not apply to an action if" any of three. -/
def s15_020d (d : MajorDeal) : Bool :=
  d.unconscionableWhenMade || d.voidUnderChapter272 || d.venueUnderStatuteOutsideTitle

/-- § 15.020(c): "Notwithstanding any other provision of this title, an action
arising from a major transaction may not be brought in a county if" the party
bringing it agreed as (1) or (2) says. -/
def s15_020c (d : MajorDeal) (c : County) : Bool :=
  s15_020a d && !s15_020d d && d.otherForumAvailable &&
    match d.clause with
    | .notIn x => c == x
    | .mustBeIn x => x != some c

/-- § 15.020(c)(2): the county the agreement requires. The subdivision bars the
others only when "the action may be brought in that other county, under this
section or otherwise", so where it applies the suit may be brought there, wherever
the land is. `none`: (c)(2) names no county here. -/
def s15_020c2_county (d : MajorDeal) : Option County :=
  match d.clause with
  | .mustBeIn x => if s15_020a d && !s15_020d d && d.otherForumAvailable then x else none
  | .notIn _ => none

structure LandSuit where
  action : LandAction
  /-- The counties "in which all or a part of the property is located". -/
  propertyCounties : List County
  pleading : Pleading := .original
  /-- § 15.062(a): "properly joined under the Texas Rules of Civil Procedure or
  any applicable statute". -/
  properlyJoined : Bool := false
  /-- Venue of the main action, when this claim is not the original one. -/
  mainActionCounty : Option County := none
  /-- The major transaction the claim arises from, if any. -/
  deal : Option MajorDeal := none
  deriving Repr

/-- § 15.062(a): "Venue of the main action shall establish venue of a
counterclaim, cross claim, or third-party claim properly joined". It controls
over § 15.011 (`CaseLaw.thirdPartyLandClaim_ruling`). -/
def s15_062a (s : LandSuit) : Option County :=
  if s.pleading != .original && s.properlyJoined then s.mainActionCounty else none

def barredByDeal (s : LandSuit) (c : County) : Bool := s.deal.any (s15_020c · c)

/-- § 15.011: the action "shall be brought in the county in which all or a part
of the property is located", subject to § 15.062(a) and § 15.020(c). Where
(c)(2) requires a county, the list is that county. `some []`: none of the counties
§ 15.011 or § 15.062(a) gives is left, and the agreement names no county. `none`:
the action is not one § 15.011 names, and it says nothing. -/
def landVenue (s : LandSuit) : Option (List County) :=
  if s15_011_applies s.action then
    match s.deal.bind s15_020c2_county with
    | some agreed => some [agreed]
    | none =>
      some ((match s15_062a s with
        | some main => [main]
        | none => s.propertyCounties).filter fun c => !barredByDeal s c)
  else none

/-- § 15.004: when properly joined claims "arising from the same transaction,
occurrence, or series of transactions or occurrences" include one under a
mandatory provision of Subchapter B, "the suit shall be brought in the county
required". So a land claim takes the claims joined with it to its county. -/
def s15_004 (properlyJoined sameTransaction : Bool) (land : LandSuit) : Option (List County) :=
  if properlyJoined && sameTransaction then landVenue land else none

/-- § 15.063(1): "The court, on motion filed and served concurrently with or
before the filing of the answer, shall transfer an action to another county of
proper venue" if the county is not proper. `none`: the motion is in time, but
`landVenue` names no county to compare with or transfer to. -/
def s15_063_1 (s : LandSuit) (pendingIn : County) (motion answer : Day) : Option Bool :=
  if decide (motion ≤ answer) then
    match landVenue s with
    | some (c :: cs) => some (!(c :: cs).contains pendingIn)
    | _ => none
  else some false

/-- § 15.0642: mandamus to enforce a mandatory venue provision "must be filed
before the later of: (1) the 90th day before the date the trial starts; or (2)
the 10th day after the date the party receives notice of the trial setting".
The last day is the day before the later of the two.

A choice: when that day is a Saturday, Sunday or legal holiday it is extended
(Gov't Code § 311.014(b)), though this can reach the named day itself
(`CaseLaw.mandamusRollover`). -/
def s15_0642_lastDay (holiday : Holidays) (trialStarts noticeReceived : Day) : Day :=
  (((trialStarts.minus 90).later (noticeReceived.plus 10)).minus 1).rollPast (closed holiday)

def s15_0642_timely (holiday : Holidays) (trialStarts noticeReceived filed : Day) : Bool :=
  decide (filed ≤ s15_0642_lastDay holiday trialStarts noticeReceived)

/-- The party sued, as § 15.015 asks. -/
inductive Defendant where
  | county (c : County)
  | other
  deriving DecidableEq, Repr

/-- § 15.015: "An action against a county shall be brought in that county." -/
def s15_015 : Defendant → Option County
  | .county c => some c
  | .other => none

def ranch : LandSuit := { action := .quietTitle, propertyCounties := ["Travis", "Hays"] }
def thirdPartyTitle : LandSuit :=
  { ranch with pleading := .thirdParty, properlyJoined := true, mainActionCounty := some "Harris" }
def agreedAway : MajorDeal := { statedValue := 1_000_000_00, clause := .mustBeIn (some "Dallas") }

#guard s15_011_applies .partition
#guard !s15_011_applies .other
#guard s15_020a agreedAway
#guard !s15_020a { agreedAway with statedValue := 999_999_99 }
#guard s15_020c agreedAway "Travis"
#guard !s15_020c agreedAway "Dallas"
#guard !s15_020c { agreedAway with voidUnderChapter272 := true } "Travis"
#guard s15_020d { agreedAway with unconscionableWhenMade := true }
#guard landVenue ranch = some ["Travis", "Hays"]
#guard s15_020c2_county agreedAway = some "Dallas"
#guard s15_020c2_county { agreedAway with voidUnderChapter272 := true } = none
#guard landVenue { ranch with deal := some agreedAway } = some ["Dallas"]
#guard landVenue { ranch with deal := some { agreedAway with clause := .mustBeIn none } } = some []
#guard landVenue { ranch with deal := some { agreedAway with clause := .notIn "Travis" } }
    = some ["Hays"]
#guard s15_015 (.county "Travis") = some "Travis"
#guard s15_015 .other = none
#guard landVenue thirdPartyTitle = some ["Harris"]
#guard s15_062a { thirdPartyTitle with properlyJoined := false } = none
#guard s15_004 true true ranch = some ["Travis", "Hays"]
#guard s15_004 true false ranch = none
-- The motion may come with the answer, not after it.
#guard s15_063_1 ranch "Harris" (date 2026 3 2) (date 2026 3 2) = some true
#guard s15_063_1 ranch "Harris" (date 2026 3 3) (date 2026 3 2) = some false
-- No transfer out of the county the agreement requires.
#guard s15_063_1 { ranch with deal := some agreedAway } "Dallas" (date 2026 3 2) (date 2026 3 2)
    = some false
#guard s15_063_1 { ranch with deal := some agreedAway } "Travis" (date 2026 3 2) (date 2026 3 2)
    = some true
-- The only land county is agreed away: the model names no county to transfer to.
#guard s15_063_1
    { ranch with propertyCounties := ["Travis"],
                 deal := some { agreedAway with clause := .notIn "Travis" } }
    "Harris" (date 2026 3 2) (date 2026 3 2) = none
-- Trial 1 December 2026: the 90th day before is 2 September; the last day is the 1st.
#guard s15_0642_lastDay noHolidays (date 2026 12 1) (date 2026 6 1) = date 2026 9 1
#guard !s15_0642_timely noHolidays (date 2026 12 1) (date 2026 6 1) (date 2026 9 2)
-- Late setting: notice 1 October, the 10th day is Sunday the 11th.
#guard s15_0642_lastDay noHolidays (date 2026 12 1) (date 2026 10 1) = date 2026 10 12

/-! ## 2. § 71.051: forum non conveniens -/

inductive ClaimKind where
  | personalInjury | wrongfulDeath | other
  deriving DecidableEq, Repr

/-- (i): "This section applies to actions for personal injury or wrongful death",
"notwithstanding Section 71.031(a) or any other law". -/
def s71_051i : ClaimKind → Bool
  | .personalInjury | .wrongfulDeath => true
  | .other => false

/-- The capacity in which a party seeks recovery. (h)(2) -/
inductive Capacity where
  | ownRight
  | counterclaimant | crossClaimant | thirdPartyPlaintiff
  /-- "a person who is assigned a cause of action for personal injury" -/
  | assignee
  | representative | administrator | guardian | nextFriend
  deriving DecidableEq, Repr

structure Claimant where
  capacity : Capacity := .ownRight
  /-- "a legal resident of this state". The text no longer defines it. -/
  legalResident : Bool
  /-- Whether the party's own damages "were caused by personal injury to or the
  wrongful death of another"; if so, whether that other is a legal resident. -/
  injuredOtherResident : Option Bool := none
  deriving DecidableEq, Repr

/-- (h)(1): "'Derivative claimant' means a person whose damages were caused by
personal injury to or the wrongful death of another." -/
def s71_051h1 (c : Claimant) : Bool := c.injuredOtherResident.isSome

/-- "a derivative claimant of a legal resident of this state" -/
def derivativeOfResident (c : Claimant) : Bool := c.injuredOtherResident == some true

/-- (h)(2): "Plaintiff" is a party seeking damages for personal injury or death,
but not (A) a counterclaimant, cross-claimant, third-party plaintiff or assignee,
or (B) "a representative, administrator, guardian, or next friend who is not
otherwise a derivative claimant of a legal resident of this state". These
definitions are "for purposes of Subsection (e)" only. -/
def s71_051h2 (c : Claimant) : Bool :=
  match c.capacity with
  | .ownRight => true
  | .counterclaimant | .crossClaimant | .thirdPartyPlaintiff | .assignee => false
  | .representative | .administrator | .guardian | .nextFriend => derivativeOfResident c

/-- (e), first sentence: "The court may not stay or dismiss a plaintiff's claim
under Subsection (b) if the plaintiff is a legal resident of this state or a
derivative claimant of a legal resident of this state." Each plaintiff is judged
alone, "without regard to a plaintiff's country of citizenship or national
origin". -/
def s71_051e (c : Claimant) : Bool := s71_051h2 c && (c.legalResident || derivativeOfResident c)

/-- (b)(1)–(6), each stated so that `true` favors a stay or dismissal. The court
"shall consider whether". -/
structure Factors where
  /-- (1): "an alternate forum exists in which the claim or action may be tried". -/
  alternateForumExists : Bool
  /-- (2): "the alternate forum provides an adequate remedy". -/
  adequateRemedy : Bool
  /-- (3): keeping it here "would work a substantial injustice to the moving party". -/
  substantialInjustice : Bool
  /-- (4): the alternate forum "can exercise jurisdiction over all the defendants
  properly joined". -/
  jurisdictionOverAll : Bool
  /-- (5): private and public interests "predominate in favor of" the alternate
  forum, considering "the extent to which an injury or death resulted from acts
  or omissions that occurred in this state". -/
  interestsPredominate : Bool
  /-- (6): the stay or dismissal "would not result in unreasonable duplication or
  proliferation of litigation". -/
  noDuplication : Bool
  deriving DecidableEq, Repr

def Factors.allFavor (f : Factors) : Bool :=
  f.alternateForumExists && f.adequateRemedy && f.substantialInjustice &&
    f.jurisdictionOverAll && f.interestsPredominate && f.noDuplication

/-- (b): is the claim one that "would be more properly heard in a forum outside
this state"? The court's finding; no single factor must favor it
(`CaseLaw.forumFactors_ruling`), and when all six do the court must grant the
motion (`CaseLaw.allFactorsFavor_ruling`). -/
def s71_051b_moreProper (f : Factors) (courtFinds : Bool) : Bool := courtFinds || f.allFavor

/-- (g): "Any time limit established by this section may be extended by the court
at the request of any party for good cause shown." -/
structure Extension where
  requestedByParty : Bool
  goodCause : Bool
  /-- The last day the court's order allows. -/
  until_ : Day
  deriving DecidableEq, Repr

/-- (d), (g): timely "if it is filed not later than 180 days after the time
required for filing a motion to transfer venue", or within an extension.

A choice: (g) is applied to this 180-day period only, not to the 21-day notice
or the 30 days before trial (`CaseLaw.hearingMinimumsExtended`). -/
def s71_051d_lastDay (holiday : Holidays) (venueMotionDue : Day) (e : Option Extension) : Day :=
  let base := (venueMotionDue.plus 180).rollPast (closed holiday)
  match e with
  | some x => if x.requestedByParty && x.goodCause then base.later x.until_ else base
  | none => base

structure ForumMotion where
  /-- When the action was commenced (H.B. 1692, § 2). -/
  commenced : Day
  claim : ClaimKind
  /-- (b): "on written motion of a party". -/
  writtenMotion : Bool := true
  /-- The last day for a motion to transfer venue of the claim. -/
  venueMotionDue : Day
  filed : Day
  extension : Option Extension := none
  factors : Factors
  /-- The court's finding under (b). -/
  courtFinds : Bool
  deriving DecidableEq, Repr

inductive ForumOutcome where
  /-- (i): not a personal injury or wrongful death action. -/
  | notThisSection
  /-- Commenced before June 16, 2015: the former (e) and (h) apply. -/
  | earlierText
  | noWrittenMotion
  | untimely
  /-- (e): the court may not stay or dismiss this claim. -/
  | barredByResidence
  /-- (b): "shall decline to exercise jurisdiction ... and shall stay or dismiss". -/
  | mustStayOrDismiss
  /-- The claim was not found to be more properly heard elsewhere. -/
  | notShown
  deriving DecidableEq, Repr

/-- H.B. 1692, § 2: the change "applies only to an action commenced on or after
the effective date", June 16, 2015. -/
def currentTextGoverns (commenced : Day) : Bool := decide (date 2015 6 16 ≤ commenced)

/-- What (b), (e) and (i) direct for one claimant's claim on the motion, once the
court may rule. The hearing (d) requires first is in `forumRuling`. -/
def forumOutcome (holiday : Holidays) (m : ForumMotion) (c : Claimant) : ForumOutcome :=
  if !s71_051i m.claim then .notThisSection
  else if !currentTextGoverns m.commenced then .earlierText
  else if !m.writtenMotion then .noWrittenMotion
  else if !decide (m.filed ≤ s71_051d_lastDay holiday m.venueMotionDue m.extension) then .untimely
  else if s71_051e c then .barredByResidence
  else if s71_051b_moreProper m.factors m.courtFinds then .mustStayOrDismiss
  else .notShown

structure Hearing where
  noticeGiven : Day
  heard : Day
  trial : Day
  ruled : Day
  /-- "ample opportunity to obtain discovery of information relevant to the motion". -/
  ampleDiscovery : Bool := true
  /-- The moving party did "request and obtain a hearing". -/
  movantRequestedAndObtained : Bool := true
  /-- It did so "at a reasonable time prior to commencement of the trial". -/
  atReasonableTime : Bool := true
  deriving DecidableEq, Repr

/-- (d): the court may rule "only after a hearing with notice to all parties not
less than 21 days before the date specified for the hearing". -/
def s71_051d_mayRule (h : Hearing) : Bool :=
  decide (h.noticeGiven.plus 21 ≤ h.heard) && decide (h.heard ≤ h.ruled)

/-- (d): "in no case shall the hearing be held less than 30 days prior to trial". -/
def s71_051d_farEnoughBeforeTrial (h : Hearing) : Bool := decide (h.heard.plus 30 ≤ h.trial)

/-- (d): notice, the 30 days and the discovery the court "shall afford". -/
def s71_051d_hearingProper (h : Hearing) : Bool :=
  s71_051d_mayRule h && s71_051d_farEnoughBeforeTrial h && h.ampleDiscovery

/-- (d): "The moving party shall have the responsibility to request and obtain a
hearing on such motion at a reasonable time prior to commencement of the trial".
What is a reasonable time is a finding. The section names no consequence of
failing (`CaseLaw.hearingNotObtained`). -/
def s71_051d_movantResponsibility (h : Hearing) : Bool :=
  h.movantRequestedAndObtained && h.atReasonableTime && decide (h.heard < h.trial)

/-- (d): the court "may rule" on a motion under this section "only after a
hearing". `none`: no proper hearing, so no ruling yet.

A choice: the movant's own responsibility is not a condition of the ruling
(`CaseLaw.hearingNotObtained`). -/
def forumRuling (holiday : Holidays) (m : ForumMotion) (c : Claimant) (h : Hearing) :
    Option ForumOutcome :=
  if s71_051i m.claim && !s71_051d_hearingProper h then none
  else some (forumOutcome holiday m c)

/-- Who broke a term or condition of the stay or dismissal. -/
inductive Violator where
  | nobody | movingParty | otherParty
  deriving DecidableEq, Repr

/-- (c): "If a moving party violates a term or condition of a stay or dismissal,
the court shall withdraw the order" and proceed as if it had never been issued.
The court has continuing jurisdiction for this. -/
def s71_051c_mustWithdraw (v : Violator) : Bool := v == .movingParty

/-- (f): a court that grants the motion "shall set forth specific findings of
fact and conclusions of law". -/
def s71_051f_findingsRequired (granted : Bool) : Bool := granted

def allFactors : Factors := ⟨true, true, true, true, true, true⟩
def noFactors : Factors := ⟨false, false, false, false, false, false⟩

/-- Venue motion due Monday 5 January 2026: the 180th day is Saturday 4 July. -/
def mexicoCase : ForumMotion :=
  { commenced := date 2025 12 1, claim := .personalInjury, venueMotionDue := date 2026 1 5,
    filed := date 2026 7 6, factors := allFactors, courtFinds := true }
def foreignPlaintiff : Claimant := { legalResident := false }
def texasPlaintiff : Claimant := { legalResident := true }

#guard s71_051i .wrongfulDeath
#guard !s71_051i .other
#guard s71_051h1 { legalResident := false, injuredOtherResident := some false }
#guard !s71_051h2 { capacity := .assignee, legalResident := true }
#guard !s71_051h2 { capacity := .nextFriend, legalResident := true }
#guard s71_051h2 { capacity := .nextFriend, legalResident := false, injuredOtherResident := some true }
#guard s71_051e texasPlaintiff
#guard s71_051b_moreProper allFactors false
#guard !s71_051b_moreProper { allFactors with adequateRemedy := false } false
#guard s71_051b_moreProper noFactors true
#guard !s71_051e foreignPlaintiff
#guard s71_051d_lastDay noHolidays (date 2026 1 5) none = date 2026 7 6
#guard s71_051d_lastDay noHolidays (date 2026 1 5) (some ⟨true, true, date 2026 8 31⟩) = date 2026 8 31
#guard s71_051d_lastDay noHolidays (date 2026 1 5) (some ⟨true, false, date 2026 8 31⟩) = date 2026 7 6
#guard forumOutcome noHolidays mexicoCase foreignPlaintiff = .mustStayOrDismiss
#guard forumOutcome noHolidays mexicoCase texasPlaintiff = .barredByResidence
#guard forumOutcome noHolidays { mexicoCase with filed := date 2026 7 7 } foreignPlaintiff = .untimely
#guard forumOutcome noHolidays { mexicoCase with factors := noFactors, courtFinds := false }
    foreignPlaintiff = .notShown
#guard forumOutcome noHolidays { mexicoCase with writtenMotion := false } foreignPlaintiff
    = .noWrittenMotion
#guard forumOutcome noHolidays { mexicoCase with claim := .other } foreignPlaintiff = .notThisSection
#guard forumOutcome noHolidays { mexicoCase with commenced := date 2015 6 15 } foreignPlaintiff
    = .earlierText
#guard currentTextGoverns (date 2015 6 16)
-- Notice 21 days before the hearing, hearing 30 days before trial.
#guard s71_051d_hearingProper
    { noticeGiven := date 2026 8 3, heard := date 2026 8 24, trial := date 2026 9 23,
      ruled := date 2026 8 24 }
#guard !s71_051d_mayRule
    { noticeGiven := date 2026 8 4, heard := date 2026 8 24, trial := date 2026 9 23,
      ruled := date 2026 8 24 }
#guard !s71_051d_farEnoughBeforeTrial
    { noticeGiven := date 2026 8 3, heard := date 2026 8 25, trial := date 2026 9 23,
      ruled := date 2026 8 25 }
def heardInTime : Hearing :=
  { noticeGiven := date 2026 8 3, heard := date 2026 8 24, trial := date 2026 9 23,
    ruled := date 2026 8 24 }

#guard s71_051d_movantResponsibility heardInTime
#guard !s71_051d_movantResponsibility { heardInTime with movantRequestedAndObtained := false }
#guard !s71_051d_movantResponsibility { heardInTime with atReasonableTime := false }
#guard forumRuling noHolidays mexicoCase foreignPlaintiff heardInTime = some .mustStayOrDismiss
#guard forumRuling noHolidays mexicoCase foreignPlaintiff
    { heardInTime with noticeGiven := date 2026 8 4 } = none
#guard s71_051c_mustWithdraw .movingParty
#guard !s71_051c_mustWithdraw .otherParty
#guard s71_051f_findingsRequired true

/-! ## 3. § 82.002: the manufacturer's duty to indemnify -/

inductive Harm where
  | personalInjury | death | propertyDamage | noneOfThese
  deriving DecidableEq, Repr

structure ProductSuit where
  againstManufacturerOrSeller : Bool := true
  /-- The harm damages are sought for. -/
  harm : Harm
  /-- "allegedly caused by a defective product": the allegation. -/
  allegesDefectiveProduct : Bool := true
  deriving DecidableEq, Repr

/-- § 82.001(2): a "products liability action", "whether the action is based in"
strict liability, negligence, misrepresentation, warranty "or any other theory". -/
def s82_001_2 (s : ProductSuit) : Bool :=
  s.againstManufacturerOrSeller && s.harm != .noneOfThese && s.allegesDefectiveProduct

inductive Trade where
  | wholesaleDistributor | retailSeller | other
  deriving DecidableEq, Repr

structure Business where
  trade : Trade
  /-- § 82.001(3): "engaged in the business of distributing or otherwise
  placing, for any commercial purpose, in the stream of commerce" the product. -/
  distributes : Bool
  /-- (d): "completely or partially assembles a product in accordance with the
  manufacturer's instructions". -/
  assemblesPerInstructions : Bool := false
  deriving DecidableEq, Repr

/-- (d): such a wholesale distributor or retail seller "shall be considered a
seller". -/
def s82_002d (b : Business) : Bool :=
  (b.trade == .wholesaleDistributor || b.trade == .retailSeller) && b.assemblesPerInstructions

def isSeller (b : Business) : Bool := b.distributes || s82_002d b

/-- The conduct (a) names. -/
inductive FaultKind where
  | negligence | intentionalMisconduct
  /-- "other act or omission, such as negligently modifying or altering the product" -/
  | otherActOrOmission
  deriving DecidableEq, Repr

structure SellerFault where
  kind : FaultKind
  /-- A finding that the seller's conduct caused the loss; an allegation is not
  one (`CaseLaw.sellerFaultAllegedOnly_ruling`). -/
  established : Bool
  /-- Conduct "for which the seller is independently liable". A choice: the
  clause qualifies all three kinds, not only "other act or omission". -/
  independentlyLiable : Bool
  deriving DecidableEq, Repr

/-- The components (b) names, and any other ("includes" is not a limit, Gov't
Code § 311.005(13)). -/
inductive LossKind where
  | courtCosts | otherExpense | attorneyFees | damages | unlisted
  deriving DecidableEq, Repr

structure LossItem where
  kind : LossKind
  amount : Cents
  reasonable : Bool := true
  /-- (c): "awarded by the trier of fact". -/
  awardedByTrierOfFact : Bool := false
  finalJudgment : Bool := false
  /-- For an unlisted kind: a finding that it is a "loss". -/
  countsAsLoss : Bool := false
  /-- Spent defending an independent claim against the seller, such as
  negligence, joined in the suit. -/
  defendingClaimAgainstSeller : Bool := false
  /-- Seller conduct said to have caused this item. -/
  fault : Option SellerFault := none
  deriving DecidableEq, Repr

/-- (c): damages awarded by the trier of fact are, "on final judgment", deemed
reasonable. -/
def s82_002c (i : LossItem) : Bool :=
  i.kind == .damages && i.awardedByTrierOfFact && i.finalJudgment

/-- (b): "'loss' includes court costs and other reasonable expenses, reasonable
attorney fees, and any reasonable damages." Court costs need no finding that
they are reasonable. -/
def s82_002b (i : LossItem) : Bool :=
  match i.kind with
  | .courtCosts => true
  | .otherExpense | .attorneyFees => i.reasonable
  | .damages => i.reasonable || s82_002c i
  | .unlisted => i.countsAsLoss

/-- (a): "except for any loss caused by the seller's negligence, intentional
misconduct, or other act or omission ... for which the seller is independently
liable". A choice: an item caused in part by such conduct is excepted whole
(`CaseLaw.partlyCausedLoss`). -/
def s82_002a_excepted (i : LossItem) : Bool :=
  i.fault.any fun f => f.established && f.independentlyLiable

structure Indemnity where
  suit : ProductSuit
  seller : Business
  /-- The party asked to pay is a "manufacturer" (§ 82.001(4)) who owes this
  indemnity. -/
  fromManufacturer : Bool := true
  loss : List LossItem
  deriving Repr

def total (items : List LossItem) : Cents := (items.map (·.amount)).sum

/-- (a): "A manufacturer shall indemnify and hold harmless a seller against loss
arising out of a products liability action". (e)(1): "without regard to the
manner in which the action is concluded", which is therefore not asked.
Defense of a claim against the seller joined in the action is part of the loss
(`CaseLaw.defenseOfSellerClaim_ruling`). -/
def s82_002a (x : Indemnity) : Cents :=
  if s82_001_2 x.suit && isSeller x.seller && x.fromManufacturer then
    total (x.loss.filter fun i => s82_002b i && !s82_002a_excepted i)
  else 0

/-- (e)(2): the statutory duty is "in addition to any duty to indemnify
established by law, contract, or otherwise": either is enough. -/
def s82_002e2 (statutory other : Bool) : Bool := statutory || other

/-- (f): a seller eligible for indemnification "shall give reasonable notice to
the manufacturer of a product claimed in a petition or complaint to be
defective, unless the manufacturer has been served as a party or otherwise has
actual notice". The section states no consequence of failing
(`CaseLaw.noticeConsequence`). -/
def s82_002f_mustNotify (eligible claimedDefective served actualNotice : Bool) : Bool :=
  eligible && claimedDefective && !served && !actualNotice

/-- (g): the seller may also recover the costs, fees and damages "incurred by the
seller to enforce the seller's right to indemnification". The list here is (g)'s
own; it does not say "includes".

A choice: only when the seller has a right to some indemnity under (a)
(`CaseLaw.enforcementWithoutIndemnity`). -/
def s82_002g (x : Indemnity) (enforcement : List LossItem) : Cents :=
  if 0 < s82_002a x then
    total (enforcement.filter fun i => i.kind != .unlisted && s82_002b i)
  else 0

def dealer : Business := { trade := .retailSeller, distributes := true }
def injurySuit : ProductSuit := { harm := .personalInjury }
def fees : LossItem := { kind := .attorneyFees, amount := 40_000_00 }
def allegedNegligence : SellerFault := ⟨.negligence, false, true⟩
def foundNegligence : SellerFault := ⟨.negligence, true, true⟩
def defense : Indemnity :=
  { suit := injurySuit, seller := dealer,
    loss := [{ fees with defendingClaimAgainstSeller := true, fault := some allegedNegligence }] }

#guard s82_001_2 injurySuit
#guard !s82_001_2 { harm := .noneOfThese }
#guard s82_002d { trade := .retailSeller, distributes := false, assemblesPerInstructions := true }
#guard !isSeller { trade := .other, distributes := false, assemblesPerInstructions := true }
#guard s82_002b { kind := .courtCosts, amount := 1, reasonable := false }
#guard !s82_002b { kind := .damages, amount := 1, reasonable := false, awardedByTrierOfFact := true }
#guard s82_002c
    { kind := .damages, amount := 1, reasonable := false, awardedByTrierOfFact := true,
      finalJudgment := true }
#guard s82_002a_excepted { fees with fault := some foundNegligence }
#guard !s82_002a_excepted { fees with fault := some allegedNegligence }
#guard s82_002a defense = 40_000_00
#guard s82_002a { defense with loss := [{ fees with fault := some foundNegligence }] } = 0
#guard s82_002g defense [{ fees with amount := 5_000_00 }] = 5_000_00
#guard s82_002g { defense with fromManufacturer := false } [fees] = 0
#guard s82_002e2 false true
#guard s82_002f_mustNotify true true false false
#guard !s82_002f_mustNotify true true false true

/-! ## 4. § 171.001: arbitration agreements -/

structure Agreement where
  written : Bool := true
  /-- The day the agreement was made. -/
  made : Day
  /-- (a)(1): the controversy "exists at the time of the agreement". -/
  existedAtAgreement : Bool := false
  /-- The day the controversy arose. -/
  arose : Day
  /-- § 171.002(a)(1): "a collective bargaining agreement between an employer and
  a labor union". -/
  collectiveBargaining : Bool := false
  /-- (a)(2): for "an agreement for the acquisition by one or more individuals of
  property, services, money, or credit", the total consideration the individual
  is to furnish. `none`: not such an agreement. -/
  individualAcquisition : Option Cents := none
  /-- (a)(3): the claim is "for personal injury". -/
  personalInjury : Bool := false
  /-- (a)(4): "a claim for workers' compensation benefits". -/
  workersComp : Bool := false
  /-- (b)(1), (c)(1): every party "agrees in writing to arbitrate". -/
  allAgreeInWriting : Bool := false
  /-- (c)(1): "on the advice of counsel". -/
  onAdviceOfCounsel : Bool := false
  /-- (b)(2), (c)(2): "signed by each party". -/
  signedByEachParty : Bool := false
  /-- (b)(2), (c)(2): "and each party's attorney". -/
  signedByEachAttorney : Bool := false
  deriving DecidableEq, Repr

/-- § 171.002(a)(2): "not more than $50,000". -/
def s171_002a2 (a : Agreement) : Bool := a.individualAcquisition.any (· ≤ 50_000_00)

/-- § 171.002(a)(5): "an agreement made before January 1, 1966". -/
def s171_002a5 (a : Agreement) : Bool := decide (a.made < date 1966 1 1)

/-- § 171.002(b): a small acquisition is within the chapter if the parties agree
in writing to arbitrate and each party and each party's attorney sign. -/
def s171_002b (a : Agreement) : Bool :=
  a.allAgreeInWriting && a.signedByEachParty && a.signedByEachAttorney

/-- § 171.002(c): a personal injury claim is within it if each party, "on the
advice of counsel", agrees in writing, and each party and attorney sign. -/
def s171_002c (a : Agreement) : Bool :=
  a.allAgreeInWriting && a.onAdviceOfCounsel && a.signedByEachParty && a.signedByEachAttorney

/-- § 171.002(a)–(c): does the chapter apply? (b) and (c) each lift only their
own exclusion. -/
def s171_002 (a : Agreement) : Bool :=
  !a.collectiveBargaining && (!s171_002a2 a || s171_002b a) &&
    (!a.personalInjury || s171_002c a) && !a.workersComp && !s171_002a5 a

/-- § 171.001(a): a written agreement to arbitrate a controversy that (1) "exists
at the time of the agreement; or (2) arises between the parties after the date of
the agreement".

A choice: "after the date" is a later day, so a controversy that arises on the
day of the agreement but after it is made is in neither
(`CaseLaw.sameDayControversy`). -/
def s171_001a (a : Agreement) : Bool :=
  a.written && (a.existedAtAgreement || decide (a.made < a.arose))

inductive Validity where
  /-- § 171.001(a): "valid and enforceable". -/
  | enforceable
  /-- Revoked on a contract ground (§ 171.001(b)) or unconscionable (§ 171.022). -/
  | notEnforceable
  /-- The chapter does not speak: this is not a holding that the agreement is void. -/
  | outsideChapter
  deriving DecidableEq, Repr

/-- § 171.001(b): "A party may revoke the agreement only on a ground that exists
at law or in equity for the revocation of a contract."
§ 171.022: "A court may not enforce an agreement to arbitrate if the court finds
the agreement was unconscionable at the time the agreement was made." -/
def validity (a : Agreement) (revocationGround unconscionableWhenMade : Bool) : Validity :=
  if !(s171_002 a && s171_001a a) then .outsideChapter
  else if revocationGround || unconscionableWhenMade then .notEnforceable
  else .enforceable

/-- § 171.021(a): the court "shall order" arbitration on a showing of "(1) an
agreement to arbitrate; and (2) the opposing party's refusal". (b): if the
agreement is denied the court decides that summarily; `v` is what it decides. -/
def s171_021 (v : Validity) (refused : Bool) : Bool := v == .enforceable && refused

/-- § 171.026: "A court may not refuse to order arbitration because: (1) the
claim lacks merit or bona fides; or (2) the fault or ground for the claim is not
shown." Neither is ever a ground to refuse. -/
def s171_026_groundToRefuse (_lacksMerit _faultNotShown : Bool) : Bool := false

def laterDispute : Agreement := { made := date 2024 3 1, arose := date 2025 6 1 }
def carPurchase : Agreement := { laterDispute with individualAcquisition := some 50_000_00 }
def countersigned : Agreement :=
  { carPurchase with allAgreeInWriting := true, signedByEachParty := true,
                     signedByEachAttorney := true }

#guard s171_001a laterDispute
#guard !s171_001a { laterDispute with written := false }
#guard s171_001a { laterDispute with arose := date 2024 1 1, existedAtAgreement := true }
#guard s171_002a2 carPurchase
#guard !s171_002a2 { laterDispute with individualAcquisition := some 50_000_01 }
#guard !s171_002 carPurchase
#guard s171_002 countersigned
#guard !s171_002 { countersigned with personalInjury := true }
#guard s171_002c { countersigned with onAdviceOfCounsel := true }
#guard s171_002a5 { laterDispute with made := date 1965 12 31 }
#guard !s171_002a5 { laterDispute with made := date 1966 1 1 }
#guard s171_002b countersigned
#guard validity laterDispute false false = .enforceable
#guard validity laterDispute false true = .notEnforceable
#guard validity carPurchase false false = .outsideChapter
#guard s171_021 .enforceable true
#guard !s171_021 .enforceable false
#guard !s171_026_groundToRefuse true true

/-! ## 5. § 13.001: the indigent litigant's action -/

/-- What was filed to claim inability to pay. Tex. R. Civ. P. 145 now asks for a
sworn "Statement of Inability to Afford Payment of Court Costs", "signed before
a notary or made under penalty of perjury". -/
inductive PovertyFiling where
  | affidavit
  | statementBeforeNotary
  /-- An unsworn declaration may be used in lieu of an affidavit (§ 132.001(a)). -/
  | statementUnderPenaltyOfPerjury
  | unsworn
  | nothing
  deriving DecidableEq, Repr

/-- (a): "A court in which an affidavit of inability to pay under Rule 145 ...
has been filed". A choice: a sworn Rule 145 Statement is that affidavit
(`CaseLaw.rule145Statement`). -/
def s13_001a_filed : PovertyFiling → Bool
  | .affidavit | .statementBeforeNotary | .statementUnderPenaltyOfPerjury => true
  | .unsworn | .nothing => false

structure Indigent where
  filing : PovertyFiling
  /-- (a)(1): "the allegation of poverty in the affidavit is false". -/
  allegationFalse : Bool := false
  /-- (a)(2): "the action is frivolous or malicious". -/
  frivolous : Bool := false
  malicious : Bool := false
  deriving DecidableEq, Repr

/-- (a): the court "may dismiss the action on a finding" of (1) or (2). -/
def s13_001a (p : Indigent) : Bool :=
  s13_001a_filed p.filing && (p.allegationFalse || p.frivolous || p.malicious)

/-- (b): what the court "may consider". The list permits; it does not require,
and it decides nothing by itself. -/
inductive Consideration where
  /-- "the action's realistic chance of ultimate success is slight" -/
  | slightChance
  /-- "the claim has no arguable basis in law or in fact" -/
  | noArguableBasis
  /-- "it is clear that the party cannot prove a set of facts in support of the claim" -/
  | noProvableFacts
  deriving DecidableEq, Repr

def s13_001b : List Consideration := [.slightChance, .noArguableBasis, .noProvableFacts]

/-- (c): an action may be dismissed as frivolous or malicious "either before or
after service of process": service makes no difference. -/
def s13_001c_allowsAt (_served : Bool) : Bool := true

#guard s13_001a { filing := .affidavit, frivolous := true }
#guard s13_001a { filing := .statementBeforeNotary, allegationFalse := true }
#guard !s13_001a { filing := .nothing, frivolous := true }
#guard !s13_001a { filing := .affidavit }
#guard !s13_001a_filed .unsworn
#guard s13_001b.length = 3
#guard s13_001c_allowsAt false && s13_001c_allowsAt true

/-! ## 6. § 37.003: power to declare -/

structure Declaration where
  courtOfRecord : Bool := true
  withinJurisdiction : Bool := true
  /-- "further relief is or could be claimed": (a) makes no difference of it. -/
  furtherRelief : Bool := false
  /-- The subject is one § 37.004 or § 37.005 lists. -/
  enumerated : Bool
  /-- (c): a judgment "will terminate the controversy". -/
  terminatesControversy : Bool
  /-- (c): a judgment will "remove an uncertainty", any one. -/
  removesUncertainty : Bool
  /-- § 37.008: the judgment would terminate the controversy "giving rise to the
  proceeding". -/
  terminatesControversyAtIssue : Bool
  /-- § 37.008: it would terminate the uncertainty "giving rise to the
  proceeding". -/
  terminatesUncertaintyAtIssue : Bool
  deriving DecidableEq, Repr

/-- (a): "A court of record within its jurisdiction has power to declare rights,
status, and other legal relations whether or not further relief is or could be
claimed." -/
def s37_003a (d : Declaration) : Bool := d.courtOfRecord && d.withinJurisdiction

inductive Objection where
  | declaratoryJudgmentPrayed | other
  deriving DecidableEq, Repr

/-- (a): "An action or proceeding is not open to objection on the ground that a
declaratory judgment or decree is prayed for." -/
def s37_003a_mayObjectOn (o : Objection) : Bool := o != .declaratoryJudgmentPrayed

inductive Form where
  | affirmative | negative
  deriving DecidableEq, Repr

inductive Effect where
  | finalJudgment
  deriving DecidableEq, Repr

/-- (b): "either affirmative or negative in form and effect", with "the force and
effect of a final judgment or decree". -/
def s37_003b (_ : Form) : Effect := .finalJudgment

/-- § 37.006(a): "A declaration does not prejudice the rights of a person not a
party to the proceeding." -/
def s37_006a_mayPrejudice (isParty : Bool) : Bool := isParty

/-- (c): the lists in §§ 37.004 and 37.005 "do not limit or restrict" the general
powers where "a judgment or decree will terminate the controversy or remove an
uncertainty". -/
def s37_003c (d : Declaration) : Bool := d.terminatesControversy || d.removesUncertainty

/-- § 37.008: the court "may refuse" if the judgment "would not terminate the
uncertainty or controversy giving rise to the proceeding".

A choice: refusal is allowed only when it would terminate neither
(`CaseLaw.refusalConnective`). -/
def s37_008_mayRefuse (d : Declaration) : Bool :=
  !(d.terminatesUncertaintyAtIssue || d.terminatesControversyAtIssue)

def outsideLists : Declaration :=
  { enumerated := false, terminatesControversy := false, removesUncertainty := true,
    terminatesControversyAtIssue := false, terminatesUncertaintyAtIssue := true }

#guard s37_003a outsideLists
#guard !s37_003a { outsideLists with courtOfRecord := false }
#guard s37_003a_mayObjectOn .other
#guard !s37_003a_mayObjectOn .declaratoryJudgmentPrayed
#guard s37_003b .negative = .finalJudgment
#guard !s37_006a_mayPrejudice false
#guard s37_003c outsideLists
#guard !s37_008_mayRefuse outsideLists
#guard s37_008_mayRefuse { outsideLists with terminatesUncertaintyAtIssue := false }

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.CP, "15.001"), (.CP, "15.004"), (.CP, "15.011"), (.CP, "15.015"), (.CP, "15.016"),
   (.CP, "15.020"),
   (.CP, "15.062"), (.CP, "15.063"), (.CP, "15.064"), (.CP, "15.0642"), (.CP, "71.031"),
   (.CP, "71.051"), (.CP, "82.001"), (.CP, "82.002"), (.CP, "171.001"), (.CP, "171.002"),
   (.CP, "171.021"), (.CP, "171.022"), (.CP, "171.026"), (.CP, "13.001"), (.CP, "132.001"),
   (.CP, "37.003"), (.CP, "37.004"), (.CP, "37.005"), (.CP, "37.006"), (.CP, "37.008"),
   (.CP, "1.002"), (.GV, "311.005"), (.GV, "311.014")]

#guard citesExist cites

/-- **Any county holding part of the land will do**, for an original claim with
no venue agreement. -/
theorem land_counties (s : LandSuit) (h : s15_011_applies s.action = true)
    (ho : s.pleading = .original) (hd : s.deal = none) :
    landVenue s = some s.propertyCounties := by
  simp [landVenue, h, s15_062a, ho, barredByDeal, hd]

/-- **A third-party claim to land follows the main action**, wherever the land is. -/
theorem third_party_follows_main (s : LandSuit) (main : County)
    (h : s15_011_applies s.action = true) (hp : s.pleading = .thirdParty)
    (hj : s.properlyJoined = true) (hm : s.mainActionCounty = some main) (hd : s.deal = none) :
    landVenue s = some [main] := by
  simp [landVenue, h, s15_062a, hp, hj, hm, barredByDeal, hd]

/-- **Two mandatory provisions can name different counties.** A suit against a
county "shall be brought in that county" (§ 15.015); if the land is elsewhere, no
county satisfies that and § 15.011. Neither section says which yields
(`CaseLaw.twoMandatoryVenues`). -/
theorem two_mandatory_counties :
    landVenue { action := .damagesToProperty, propertyCounties := ["Hays"] } = some ["Hays"] ∧
      s15_015 (.county "Travis") = some "Travis" ∧ "Travis" ∉ ["Hays"] := by decide

/-- **No transfer out of the county (c)(2) requires**, wherever the land is. -/
theorem agreed_county_not_transferred (s : LandSuit) (d : MajorDeal) (x : County)
    (h : s15_011_applies s.action = true) (hd : s.deal = some d)
    (hx : s15_020c2_county d = some x) (motion answer : Day) :
    s15_063_1 s x motion answer = some false := by
  have hv : landVenue s = some [x] := by simp [landVenue, h, hd, hx]
  simp [s15_063_1, hv]

/-- **An agreement can put every county out of reach**, land or not: (c)(2) with
another jurisdiction named. -/
theorem elsewhere_bars_all (d : MajorDeal) (c : County) (h₁ : s15_020a d = true)
    (h₂ : s15_020d d = false) (h₃ : d.otherForumAvailable = true)
    (h₄ : d.clause = .mustBeIn none) : s15_020c d c = true := by
  simp [s15_020c, h₁, h₂, h₃, h₄]

/-- **A plaintiff protected by (e) is never stayed or dismissed**, whatever the
factors and whoever else is in the suit. Residence alone is not enough: see
`resident_administrator_not_protected`. -/
theorem protected_plaintiff_never_dismissed (holiday : Holidays) (m : ForumMotion) (c : Claimant)
    (h : s71_051e c = true) : forumOutcome holiday m c ≠ .mustStayOrDismiss := by
  unfold forumOutcome
  rw [h]
  repeat' split
  all_goals simp_all

/-- **One adverse factor does not defeat the motion**: the finding controls. -/
theorem finding_controls (f : Factors) : s71_051b_moreProper f true = true := rfl

/-- **(e) gives two answers** for a nonresident derivative claimant of a resident
in a mixed action: the first sentence forbids dismissal, and the third says the
court determines whether to dismiss "the claim of any plaintiff who is not a legal
resident". The first is applied. -/
theorem e_two_answers :
    let c : Claimant := { legalResident := false, injuredOtherResident := some true }
    c.legalResident = false ∧ s71_051e c = true ∧
      forumOutcome noHolidays mexicoCase c = .barredByResidence := by decide

/-- **A resident administrator's claim is not protected** unless he is himself a
derivative claimant of a resident, even if the person who died was one: (h)(2)(B)
takes him out of "plaintiff". -/
theorem resident_administrator_not_protected :
    s71_051e { capacity := .administrator, legalResident := true } = false := by decide

/-- **An allegation of seller fault takes nothing out of the indemnity.** -/
theorem allegation_not_enough (i : LossItem) (f : SellerFault) (h : f.established = false)
    (hf : i.fault = some f) : s82_002a_excepted i = false := by
  simp [s82_002a_excepted, hf, h]

/-- **Defending a joined claim against the seller counts like any other item**:
neither (a)'s exception nor (b) asks which claim the money defended. -/
theorem defense_of_seller_claim_counts (i : LossItem) (b : Bool) :
    (s82_002b { i with defendingClaimAgainstSeller := b },
      s82_002a_excepted { i with defendingClaimAgainstSeller := b }) =
    (s82_002b i, s82_002a_excepted i) := rfl

/-- **Nothing outside a products liability action**: economic loss alone is not one. -/
theorem no_harm_no_indemnity (x : Indemnity) (h : x.suit.harm = .noneOfThese) :
    s82_002a x = 0 := by
  simp [s82_002a, s82_001_2, h]

/-- **The chapter never reaches a collective bargaining or workers' compensation
matter**, whatever is signed. -/
theorem never_in_chapter (a : Agreement)
    (h : a.collectiveBargaining = true ∨ a.workersComp = true) (r u : Bool) :
    validity a r u = .outsideChapter := by
  rcases h with h | h <;> simp [validity, s171_002, h]

/-- **A small purchase needs the lawyers' signatures.** -/
theorem small_needs_attorneys (a : Agreement) (h₁ : s171_002a2 a = true)
    (h₂ : a.signedByEachAttorney = false) : s171_002 a = false := by
  simp [s171_002, s171_002b, h₁, h₂]

/-- **A same-day controversy is in neither (a)(1) nor (a)(2)** as computed. -/
theorem same_day_controversy :
    s171_001a { made := date 2026 2 2, arose := date 2026 2 2 } = false := by decide

/-- **Without a finding under (a) there is no dismissal**: the considerations of
(b) are not findings. -/
theorem no_finding_no_dismissal (p : Indigent) (h₁ : p.allegationFalse = false)
    (h₂ : p.frivolous = false) (h₃ : p.malicious = false) : s13_001a p = false := by
  simp [s13_001a, h₁, h₂, h₃]

/-- **Further relief is beside the point** of the power to declare. -/
theorem further_relief_irrelevant (d : Declaration) (b : Bool) :
    s37_003a { d with furtherRelief := b } = s37_003a d := rfl

/-- **(c) and § 37.008 ask different things**: a judgment can remove "an
uncertainty", so that the lists are no limit, and still leave standing what gave
rise to the proceeding, so that the court may refuse it. -/
theorem meets_c_yet_refusable :
    ∃ d : Declaration, s37_003c d = true ∧ s37_008_mayRefuse d = true :=
  ⟨{ outsideLists with terminatesUncertaintyAtIssue := false }, by decide, by decide⟩

/-- **The § 15.0642 roll-over can reach the named day**: the last day is after the
10th day it was to come before. -/
theorem mandamus_roll_reaches_past :
    (date 2026 10 1).plus 10 < s15_0642_lastDay noHolidays (date 2026 12 1) (date 2026 10 1) := by
  decide

namespace CaseLaw

/- The stubs' own warnings are dropped one by one, so the file compiles silently. -/

/-- `third_party_follows_main`. -/
def thirdPartyLandClaim : OpenQuestion where
  sections := [(.CP, "15.011"), (.CP, "15.062")]
  question := "§ 15.011 says an action to recover an interest in land 'shall be brought' where \
    the land is; § 15.062(a) says venue of the main action 'shall establish' venue of a \
    properly joined third-party claim. Which governs a third-party claim to land?"
  assumed := "§ 15.062(a): venue of the main action (`s15_062a`)."

def thirdPartyLandClaim_ruling : Ruling thirdPartyLandClaim where
  citation := "Perryman v. Spartan Tex. Six Capital Partners, Ltd., 546 S.W.3d 110, 131–33 \
    (Tex. 2018)"
  opinion := 6108566
  court := .highest
  words := "holding here that the third-party-venue provision controls over other mandatory \
    venue provisions gives effect to both provisions while honoring the general rule that the \
    plaintiff makes the first choice of appropriate venue"
  holding := "§ 15.062(a) is a mandatory venue provision and controls over § 15.011 for a \
    properly joined third-party claim. The court decided a third-party claim; the file applies \
    the same words of (a) to counterclaims and cross claims. § 15.020(c), which applies \
    'notwithstanding any other provision of this title', is applied over it."
  changed := false
  currency := "§§ 15.011 and 15.062 were last amended in 1995, before the opinion."

/-- `two_mandatory_counties`. -/
def twoMandatoryVenues : OpenQuestion where
  sections := [(.CP, "15.011"), (.CP, "15.015"), (.CP, "15.016")]
  question := "When § 15.011 and another mandatory venue provision without a 'notwithstanding' \
    clause require different counties, which county is proper?"
  assumed := "The file does not choose: no county satisfies both (`two_mandatory_counties`). \
    Perryman (Tex. 2018) recounts that an earlier case let the primary relief sought govern."

#guard_msgs (drop warning) in
theorem twoMandatoryVenues_settled : Settled twoMandatoryVenues := sorry

/-- `mandamus_roll_reaches_past`. -/
def mandamusRollover : OpenQuestion where
  sections := [(.CP, "15.0642"), (.GV, "311.014")]
  question := "§ 15.0642 requires filing 'before the later of' two days. If the day before it \
    is a Saturday, Sunday or legal holiday, does § 311.014(b) extend the time to the next \
    business day, even if that is the named day itself or later?"
  assumed := "Yes (`s15_0642_lastDay`)."

#guard_msgs (drop warning) in
theorem mandamusRollover_settled : Settled mandamusRollover := sorry

/-- `s71_051b_moreProper`. -/
def forumFactors : OpenQuestion where
  sections := [(.CP, "71.051")]
  question := "Under § 71.051(b), must the movant prove each of the six factors, or must each \
    favor dismissal, before the court may grant the motion?"
  assumed := "No. The court considers them, and its finding decides (`s71_051b_moreProper`)."

def forumFactors_ruling : Ruling forumFactors where
  citation := "In re Gen. Elec. Co., 271 S.W.3d 681, 687 (Tex. 2008)"
  opinion := 895069
  court := .highest
  words := "The statute does not mandate that a movant prove each factor or that each factor \
    must weigh in favor of dismissal to require a motion to be granted"
  holding := "No party need prove each factor, and not every factor need favor dismissal; \
    the court must consider them to the extent they apply."
  changed := false
  currency := "§ 71.051(b) has not been amended since 2005. The 2015 amendment changed only \
    (e) and (h)."

/-- `s71_051b_moreProper`, its second half. -/
def allFactorsFavor : OpenQuestion where
  sections := [(.CP, "71.051")]
  question := "When all six factors of § 71.051(b) favor another forum, may the court still \
    find that the claim would not be more properly heard there and deny the motion?"
  assumed := "No: it must grant the motion (`Factors.allFavor`)."

def allFactorsFavor_ruling : Ruling allFactorsFavor where
  citation := "In re Gen. Elec. Co., 271 S.W.3d 681, 693–94 (Tex. 2008)"
  opinion := 895069
  court := .highest
  words := "When all section 71.051(b) factors in a case favor the conclusion that an action \
    or claim would be more properly held in a forum outside Texas, as they do here, the ... \
    statute requires the trial court to grant motions requesting that it decline to exercise \
    its jurisdiction"
  holding := "A motion must be granted when every factor favors the other forum. The words \
    left out are a page number. (e) still protects the claim of a plaintiff it covers."
  changed := false
  currency := "§ 71.051(b) has not been amended since 2005. The 2015 amendment changed only \
    (e) and (h)."

/-- `e_two_answers`. -/
def nonresidentDerivativeInMixedAction : OpenQuestion where
  sections := [(.CP, "71.051")]
  question := "In an action with resident and nonresident plaintiffs, may the court stay or \
    dismiss the claim of a nonresident who is a derivative claimant of a legal resident? \
    § 71.051(e)'s first sentence forbids it; its last sentence speaks of 'any plaintiff who \
    is not a legal resident'."
  assumed := "No: the first sentence controls (`s71_051e`)."

#guard_msgs (drop warning) in
theorem nonresidentDerivativeInMixedAction_settled :
    Settled nonresidentDerivativeInMixedAction := sorry

/-- `s71_051d_lastDay`. -/
def hearingMinimumsExtended : OpenQuestion where
  sections := [(.CP, "71.051")]
  question := "§ 71.051(g) lets the court extend 'any time limit established by this \
    section'. Does that let it shorten the 21-day notice of hearing, or hear the motion less \
    than 30 days before trial, which (d) says happens 'in no case'?"
  assumed := "No: only the 180-day filing period is extended."

#guard_msgs (drop warning) in
theorem hearingMinimumsExtended_settled : Settled hearingMinimumsExtended := sorry

/-- `forumRuling`, `s71_051d_movantResponsibility`. -/
def hearingNotObtained : OpenQuestion where
  sections := [(.CP, "71.051")]
  question := "§ 71.051(d) makes the moving party responsible to request and obtain a hearing at \
    a reasonable time before trial. If it does not, may the court still rule after a proper \
    hearing, or must the motion be denied?"
  assumed := "The court may rule: `forumRuling` asks only for a proper hearing."

#guard_msgs (drop warning) in
theorem hearingNotObtained_settled : Settled hearingNotObtained := sorry

/-- `allegation_not_enough`. -/
def sellerFaultAllegedOnly : OpenQuestion where
  sections := [(.CP, "82.002")]
  question := "Does a claimant's allegation of the seller's independent fault bring \
    § 82.002(a)'s exception into play, or must the fault be established?"
  assumed := "It must be established (`SellerFault.established`)."

def sellerFaultAllegedOnly_ruling : Ruling sellerFaultAllegedOnly where
  citation := "Meritor Auto., Inc. v. Ruan Leasing Co., 44 S.W.3d 86, 90–91 (Tex. 2001)"
  opinion := 1772826
  court := .highest
  words := "while the manufacturer's duty to indemnify the seller is invoked by the \
    plaintiffs pleadings and joinder of the seller as defendant, the exception to that duty \
    is established by a finding that the seller's independent conduct was a cause of the \
    plaintiffs injury"
  holding := "The pleadings invoke the duty; only a finding of the seller's independent \
    fault establishes the exception."
  changed := false
  currency := "§ 82.002 has not been amended since it was added in 1993."

/-- `defense_of_seller_claim_counts`. -/
def defenseOfSellerClaim : OpenQuestion where
  sections := [(.CP, "82.001"), (.CP, "82.002")]
  question := "Is the seller's cost of defending an unsuccessful independent claim, such as \
    negligence, joined in a products suit a loss 'arising out of a products liability action'?"
  assumed := "Yes: it is treated as any other item of loss (`s82_002a`)."

def defenseOfSellerClaim_ruling : Ruling defenseOfSellerClaim where
  citation := "Meritor Auto., Inc. v. Ruan Leasing Co., 44 S.W.3d 86, 91 (Tex. 2001)"
  opinion := 1772826
  court := .highest
  words := "a \"products liability action\" includes not only products liability claims but \
    also other theories of liability properly joined thereto, such as the allegation of \
    negligence in this case"
  holding := "A negligence claim against the seller joined in the suit is part of the \
    products liability action, so its defense is within the indemnity unless the seller's \
    independent fault is found."
  changed := false
  currency := "§§ 82.001 and 82.002 have not been amended since they were added in 1993."

/-- `s82_002a_excepted`. -/
def partlyCausedLoss : OpenQuestion where
  sections := [(.CP, "82.002")]
  question := "When a loss, such as one damages award, was caused partly by the seller's \
    independent fault and partly by the product, is all of it excepted from indemnity, or \
    only the seller's share?"
  assumed := "All of the item (`s82_002a_excepted`)."

#guard_msgs (drop warning) in
theorem partlyCausedLoss_settled : Settled partlyCausedLoss := sorry

/-- `s82_002f_mustNotify`. -/
def noticeConsequence : OpenQuestion where
  sections := [(.CP, "82.002")]
  question := "What follows when a seller fails to give the notice § 82.002(f) requires? \
    Does it lose indemnity, wholly or to the extent of prejudice?"
  assumed := "The amount owed under (a) does not depend on the notice (`s82_002a`)."

#guard_msgs (drop warning) in
theorem noticeConsequence_settled : Settled noticeConsequence := sorry

/-- `s82_002g`. -/
def enforcementWithoutIndemnity : OpenQuestion where
  sections := [(.CP, "82.002")]
  question := "May a seller recover its costs of enforcement under § 82.002(g) when it ends \
    up with no right to any indemnity under (a)?"
  assumed := "No (`s82_002g`)."

#guard_msgs (drop warning) in

def enforcementWithoutIndemnity_statute : StatuteAnswer enforcementWithoutIndemnity where
  citation := "Tex. Civ. Prac. & Rem. Code § 82.002(g)"
  code := .CP
  sect := "82.002"
  words := "incurred by the seller to enforce the seller's right to indemnification under this section"
  holding := "No. (g) pays only the cost of enforcing a right to indemnification under this section. A \
    seller with no right to any indemnity under (a) has no such right to enforce."
  changed := false

/-- `same_day_controversy`. -/
def sameDayControversy : OpenQuestion where
  sections := [(.CP, "171.001")]
  question := "Is a controversy that arises on the day of the agreement, after it is made, \
    one that 'arises between the parties after the date of the agreement' under \
    § 171.001(a)(2)?"
  assumed := "No: only a later day counts (`s171_001a`)."

#guard_msgs (drop warning) in
theorem sameDayControversy_settled : Settled sameDayControversy := sorry

/-- `s13_001a_filed`. -/
def rule145Statement : OpenQuestion where
  sections := [(.CP, "13.001"), (.CP, "132.001")]
  question := "Is a sworn Statement of Inability to Afford Payment of Court Costs under the \
    current Rule 145 an 'affidavit of inability to pay' under § 13.001(a)?"
  assumed := "Yes (`s13_001a_filed`)."

#guard_msgs (drop warning) in
theorem rule145Statement_settled : Settled rule145Statement := sorry

/-- `s37_008_mayRefuse`. -/
def refusalConnective : OpenQuestion where
  sections := [(.CP, "37.003"), (.CP, "37.008")]
  question := "May a court refuse a declaration under § 37.008 that would terminate the \
    uncertainty giving rise to the proceeding but not the controversy (or the reverse)?"
  assumed := "No: only when it would do neither (`s37_008_mayRefuse`). Bonham State Bank v. \
    Beadle, 907 S.W.2d 465 (Tex. 1995), speaks both of a declaration that will resolve the \
    controversy and of discretion where it serves a useful purpose."

#guard_msgs (drop warning) in
theorem refusalConnective_settled : Settled refusalConnective := sorry

end CaseLaw

end TxLaw.Rules.CP.ForumArbitrationAndProducts
