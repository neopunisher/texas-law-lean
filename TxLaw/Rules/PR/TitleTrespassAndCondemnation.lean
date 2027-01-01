import TxLaw.Rules.Core
import TxLaw.Rules.FA.DfpsDismissalDeadline

/-!
# Property Code §§ 5.006, 21.012, 21.018, 22.001: covenant fees, condemnation, title

Four sections Texas courts cite often, from the official text, current through
the 2025 sessions.

**Modelled.**
- § 5.006(a)-(b): who is allowed attorney's fees in an action on a restrictive
  covenant, what they come on top of, and the factors the court considers.
- § 21.012(a)-(c): when an entity may begin a condemnation proceeding, what the
  petition must state, and who gets a copy and how. With it, what those words
  point to: the landowner's bill of rights (§ 21.0112), the bona fide offer
  (§ 21.0113(b)), what happens when there was none (§ 21.047(d)), and the proper
  court and venue (§§ 21.001, 21.013(a)).
- § 21.018(a)-(b): the objection to the special commissioners' findings, its
  deadline, and what follows (with § 21.061 when nobody objects, and the clerk's
  notice of § 21.049).
- § 22.001(a)-(b): trespass to try title and the abolished ejectment, with the
  boundary-line exception of Civil Practice and Remedies Code § 37.004(c).

**Dated text.** § 21.012(b)(2), (b)(6), (c) and § 21.047(d) follow S.B. 18
(82nd Leg.) § 24: petitions filed on or after 1 September 2011 (the same act
added § 21.0113, so `s210113_b` is for those proceedings). The
first-class-mail and attorney's copies of § 21.012(c) and the contents of the
initial offer in § 21.0113(b)(1) follow H.B. 2730 (87th Leg.) § 12: acquisitions
with an initial offer made on or after 1 January 2022, except an electric
transmission project whose certificate amendment was final before that day.
H.B. 2730 also added "concurrently" to § 21.012(c): the older text states no
time for the certified copy. § 21.012(b)(5) and § 21.0112 were added by H.B.
1495 (80th Leg.) §§ 3-4, for petitions filed on or after 1 February 2008 (§ 6).
Until H.B. 2685 (81st Leg.), effective 15 January 2010, the statement of
§ 21.0112(a) was due before negotiations began and there was no copy due on a
first representation of eminent domain authority. H.B. 2685 has no transition
clause (`CaseLaw.billOfRightsTransition`).

**Not modelled.** Whether a covenant was breached, whether a party prevailed and
what fee is reasonable (findings; the text does not define them). The notice and
hearing conditions a property owners' association meets under § 209.008 (see
`CaseLaw.poaNotice`). The clerk rules of § 21.013(b)-(d); the special
commissioners' appointment, hearing and notice (§§ 21.014-.016); the other cost
rules of § 21.047(a)-(b); dismissal (§§ 21.019-.0195); possession pending
litigation (§ 21.021). The conveyance terms of § 21.0114. Pleading, proof and
improvements in trespass to try title (Tex. R. Civ. P. 783-809; §§ 22.002-.045).

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.PR.TitleTrespassAndCondemnation

open TxLaw.Rules.FA.DfpsDismissalDeadline (firstMondayAfter firstMondayAfter_bounds
  firstMondayAfter_is_monday)

/-! ## § 5.006: attorney's fees for breach of a restrictive covenant -/

structure CovenantAction where
  /-- "an action based on breach of a restrictive covenant". -/
  basedOnBreach : Bool
  /-- "pertaining to real property". -/
  pertainsToRealProperty : Bool
  deriving DecidableEq, Repr

structure FeeParty where
  /-- "who asserted the action": pleaded the breach claim, as plaintiff or by
  counterclaim (a choice: `CaseLaw.counterclaimAsserted`). -/
  assertedTheAction : Bool
  /-- "a prevailing party". Undefined in the section; a finding. -/
  prevailed : Bool
  deriving DecidableEq, Repr

/-- § 5.006(a): "In an action based on breach of a restrictive covenant
pertaining to real property, the court shall allow to a prevailing party who
asserted the action reasonable attorney's fees". True means the court must
("shall") allow them. A party who only defends gets nothing under this section. -/
def s5006_a (a : CovenantAction) (p : FeeParty) : Bool :=
  a.basedOnBreach && a.pertainsToRealProperty && p.prevailed && p.assertedTheAction

/-- § 5.006(a): the court allows "a prevailing party who asserted the action"
its fees "in addition to the party's costs and claim". The total for such a
party. `none` for anyone else: the section says nothing about what that party
recovers. -/
def s5006_a_recovery (a : CovenantAction) (p : FeeParty) (claim costs reasonableFees : Cents) :
    Option Cents :=
  if s5006_a a p then some (claim + costs + reasonableFees) else none

/-- The factors of § 5.006(b). -/
inductive Factor where
  /-- (1) "the time and labor required". -/
  | timeAndLabor
  /-- (2) "the novelty and difficulty of the questions". -/
  | noveltyAndDifficulty
  /-- (3) "the expertise, reputation, and ability of the attorney". -/
  | expertiseReputationAbility
  /-- (4) "any other factor". -/
  | other (what : String)
  deriving DecidableEq, Repr

def namedFactors : List Factor :=
  [.timeAndLabor, .noveltyAndDifficulty, .expertiseReputationAbility]

/-- § 5.006(b): "To determine reasonable attorney's fees, the court shall
consider" the three named factors "and (4) any other factor". `raised` are the
other factors put before the court. A choice: each of those must be considered
too (`CaseLaw.everyOtherFactor`). -/
def s5006_b (raised : List String) (considered : List Factor) : Bool :=
  (namedFactors ++ raised.map Factor.other).all (considered.contains ·)

def covenantSuit : CovenantAction := { basedOnBreach := true, pertainsToRealProperty := true }

-- The owner who sued and won: fees are added to claim and costs.
#guard s5006_a_recovery covenantSuit ⟨true, true⟩ 5_000_00 500_00 12_000_00 == some 17_500_00
-- The plaintiff who lost: the section allows him nothing.
#guard s5006_a_recovery covenantSuit ⟨true, false⟩ 5_000_00 500_00 12_000_00 == none
-- The defendant who defeats the claim has not "asserted the action".
#guard !s5006_a covenantSuit ⟨false, true⟩
#guard !s5006_a covenantSuit ⟨true, false⟩
#guard !s5006_a { covenantSuit with basedOnBreach := false } ⟨true, true⟩
#guard !s5006_a { covenantSuit with pertainsToRealProperty := false } ⟨true, true⟩
#guard s5006_b [] namedFactors
#guard !s5006_b [] [.timeAndLabor, .noveltyAndDifficulty]
#guard !s5006_b ["amount involved"] namedFactors
#guard s5006_b ["amount involved"] (namedFactors ++ [.other "amount involved"])

/-! ## § 21.012(a): who may file, and where -/

structure Acquisition where
  /-- "an entity with eminent domain authority". -/
  entityHasEminentDomainAuthority : Bool
  /-- "wants to acquire real property for public use". -/
  wantsRealPropertyForPublicUse : Bool
  /-- "is unable to agree with the owner of the property on the amount of
  damages". Undefined; a finding. -/
  unableToAgreeOnDamages : Bool
  deriving DecidableEq, Repr

/-- § 21.012(a): "the entity may begin a condemnation proceeding by filing a
petition in the proper court". -/
def s21012_a (q : Acquisition) : Bool :=
  q.entityHasEminentDomainAuthority && q.wantsRealPropertyForPublicUse && q.unableToAgreeOnDamages

inductive CourtKind where
  | district | countyCourtAtLaw | countyCourt
  deriving DecidableEq, Repr

/-- § 21.001: "District courts and county courts at law have concurrent
jurisdiction in eminent domain cases. A county court has no jurisdiction". -/
def s21001 (k : CourtKind) : Bool := k != .countyCourt

/-- A Texas county, by name. -/
abbrev County := String

/-- § 21.013(a): "the county in which the owner of the property being condemned
resides if the owner resides in a county in which part of the property is
located. Otherwise ... any county in which at least part of the property is
located." -/
def s21013_a (ownerResides : Option County) (propertyIn : List County) (venue : County) : Bool :=
  match ownerResides with
  | some r => if propertyIn.contains r then venue == r else propertyIn.contains venue
  | none => propertyIn.contains venue

#guard s21012_a ⟨true, true, true⟩ && !s21012_a ⟨true, true, false⟩
#guard s21001 .district && s21001 .countyCourtAtLaw && !s21001 .countyCourt
#guard s21013_a (some "Bell") ["Bell", "Coryell"] "Bell"
#guard !s21013_a (some "Bell") ["Bell", "Coryell"] "Coryell"
#guard s21013_a (some "Travis") ["Bell", "Coryell"] "Coryell"
#guard !s21013_a (some "Travis") ["Bell", "Coryell"] "Travis"

/-! ## § 21.012(b): what the petition must state -/

/-- S.B. 18 § 24: petitions filed on or after this day. -/
def sb18Effective : Day := date 2011 9 1
/-- H.B. 2730 § 12(a): initial offers made on or after this day. -/
def hb2730Effective : Day := date 2022 1 1
/-- H.B. 1495 §§ 6-7: petitions filed on or after this day. -/
def hb1495Effective : Day := date 2008 2 1

structure Petition where
  filed : Day
  /-- The day the written initial offer for this acquisition was made. -/
  initialOffer : Day
  /-- H.B. 2730 § 12(b): an electric transmission project whose certificate
  amendment was final and appealable before 1 January 2022. -/
  oldTransmissionProject : Bool := false
  /-- (b)(1): "describe the property to be condemned". -/
  describesProperty : Bool
  /-- (b)(2): "state with specificity the public use for which the entity
  intends to acquire the property". -/
  statesPublicUseWithSpecificity : Bool
  /-- (b)(2) before S.B. 18: "state the purpose for which the entity intends to
  use the property". -/
  statesPurposeOfUse : Bool
  /-- (b)(3). -/
  statesOwnerName : Bool
  /-- (b)(4). -/
  statesUnableToAgree : Bool
  /-- (b)(5). -/
  statesBillOfRightsProvided : Bool
  /-- (b)(6). -/
  statesBonaFideOfferMade : Bool
  deriving DecidableEq, Repr

structure PetitionFacts where
  /-- (b)(3): "if the owner is known". -/
  ownerKnown : Bool
  /-- (b)(5): "if applicable". Undefined; a finding. -/
  billOfRightsApplicable : Bool
  deriving DecidableEq, Repr

def underSb18 (p : Petition) : Bool := decide (sb18Effective ≤ p.filed)

def underHb2730 (initialOffer : Day) (oldTransmissionProject : Bool) : Bool :=
  decide (hb2730Effective ≤ initialOffer) && !oldTransmissionProject

/-- § 21.012(b)(1)-(6). This tests what the petition says, not whether it is so
(`s21047_d` is the consequence when no bona fide offer was in fact made). -/
def s21012_b (f : PetitionFacts) (p : Petition) : Bool :=
  p.describesProperty &&
  (if underSb18 p then p.statesPublicUseWithSpecificity else p.statesPurposeOfUse) &&
  (!f.ownerKnown || p.statesOwnerName) &&
  p.statesUnableToAgree &&
  (!decide (hb1495Effective ≤ p.filed) ||
    !f.billOfRightsApplicable || p.statesBillOfRightsProvided) &&
  (!underSb18 p || p.statesBonaFideOfferMade)

def petition : Petition :=
  { filed := date 2026 3 2, initialOffer := date 2025 10 1, describesProperty := true,
    statesPublicUseWithSpecificity := true, statesPurposeOfUse := true, statesOwnerName := true,
    statesUnableToAgree := true, statesBillOfRightsProvided := true,
    statesBonaFideOfferMade := true }

#guard s21012_b ⟨true, true⟩ petition
#guard !s21012_b ⟨true, true⟩ { petition with statesOwnerName := false }
#guard s21012_b ⟨false, true⟩ { petition with statesOwnerName := false }
#guard !s21012_b ⟨true, true⟩ { petition with statesBillOfRightsProvided := false }
#guard s21012_b ⟨true, false⟩ { petition with statesBillOfRightsProvided := false }
#guard !s21012_b ⟨true, true⟩ { petition with statesPublicUseWithSpecificity := false }
#guard !s21012_b ⟨true, true⟩ { petition with statesBonaFideOfferMade := false }
-- Filed the day before S.B. 18: neither specificity nor the offer statement was asked.
#guard s21012_b ⟨true, true⟩
  { petition with
    filed := date 2011 8 31, statesBonaFideOfferMade := false,
    statesPublicUseWithSpecificity := false }
#guard !s21012_b ⟨true, true⟩
  { petition with filed := date 2011 9 1, statesBonaFideOfferMade := false }
-- (b)(5) was not asked of a petition filed before 1 February 2008.
#guard s21012_b ⟨true, true⟩
  { petition with filed := date 2008 1 31, statesBillOfRightsProvided := false }
#guard !s21012_b ⟨true, true⟩
  { petition with filed := date 2008 2 1, statesBillOfRightsProvided := false }

/-! ## § 21.012(c): copies of the petition -/

inductive Method where
  | certifiedMailReturnReceipt | firstClassMail | commercialDelivery | fax | email | handDelivery
  deriving DecidableEq, Repr

/-- The copies of the petition sent. Whether a sending is concurrent with the
filing ("concurrently", undefined) is a finding. -/
structure Copies where
  /-- Sent to the owner concurrently. -/
  toOwner : List Method
  /-- Sent to the owner's attorney concurrently. -/
  toOwnersAttorney : List Method := []
  /-- Sent to the owner, but not concurrently: a week after filing, say. -/
  toOwnerNotConcurrent : List Method := []
  /-- "the entity has received written notice that the property owner is
  represented by counsel". -/
  writtenNoticeOfCounsel : Bool := false
  deriving DecidableEq, Repr

/-- § 21.012(c): "by first class mail, commercial delivery service, fax, or
e-mail": any one of the four. -/
def attorneyMethod : Method → Bool
  | .firstClassMail | .commercialDelivery | .fax | .email => true
  | _ => false

/-- § 21.012(c): the entity "must concurrently provide a copy" to the owner "by
certified mail, return receipt requested, and first class mail" (both), and,
after written notice of counsel, "also concurrently" one to the attorney. Before
S.B. 18 the subsection did not exist. Before H.B. 2730 it read "must provide a
copy ... by certified mail, return receipt requested": no "concurrently", no
first class mail, no attorney. A choice: under that text a certified copy sent at
any time counts (`CaseLaw.formerCopyTiming`). -/
def s21012_c (p : Petition) (c : Copies) : Bool :=
  !underSb18 p ||
    (if underHb2730 p.initialOffer p.oldTransmissionProject then
      c.toOwner.contains .certifiedMailReturnReceipt && c.toOwner.contains .firstClassMail &&
        (!c.writtenNoticeOfCounsel || c.toOwnersAttorney.any attorneyMethod)
    else
      (c.toOwner ++ c.toOwnerNotConcurrent).contains .certifiedMailReturnReceipt)

def bothMails : Copies := { toOwner := [.certifiedMailReturnReceipt, .firstClassMail] }

#guard s21012_c petition bothMails
#guard !s21012_c petition { toOwner := [.certifiedMailReturnReceipt] }
#guard !s21012_c petition { toOwner := [.firstClassMail, .email] }
#guard !s21012_c petition { bothMails with writtenNoticeOfCounsel := true }
#guard s21012_c petition
  { bothMails with writtenNoticeOfCounsel := true, toOwnersAttorney := [.email] }
#guard !s21012_c petition
  { bothMails with writtenNoticeOfCounsel := true, toOwnersAttorney := [.handDelivery] }
-- An initial offer on 31 December 2021 keeps the older (c), whenever the petition is filed.
#guard s21012_c { petition with initialOffer := date 2021 12 31 }
  { toOwner := [.certifiedMailReturnReceipt] }
#guard !s21012_c { petition with initialOffer := date 2022 1 1 }
  { toOwner := [.certifiedMailReturnReceipt] }
-- Certified copy mailed a week after filing: enough under the former text only.
#guard s21012_c { petition with initialOffer := date 2021 6 1 }
  { toOwner := [], toOwnerNotConcurrent := [.certifiedMailReturnReceipt] }
#guard !s21012_c petition
  { toOwner := [], toOwnerNotConcurrent := [.certifiedMailReturnReceipt, .firstClassMail] }

/-! ## § 21.0112: the landowner's bill of rights -/

/-- H.B. 2685 § 3: the amended § 21.0112(a) takes effect. -/
def hb2685Effective : Day := date 2010 1 15

/-- § 21.0112(a), first sentence, as amended by H.B. 2685: "Not later than the
seventh day before the date" of the final offer the entity "must send by
first-class mail or otherwise provide" the statement to the last known address
on the tax roll. A choice: a seventh day that falls on a weekend or holiday is
not moved (`CaseLaw.seventhDayOnWeekend`). -/
def s210112_a_beforeFinalOffer (sentToTaxRollAddress : Option Day) (finalOffer : Day) : Bool :=
  match sentToTaxRollAddress with
  | some s => decide (s.plus 7 ≤ finalOffer)
  | none => false

/-- The first sentence as H.B. 1495 enacted it: "Before a governmental or private
entity ... begins negotiating with a property owner". `sentEarlierThatDay`: sent
on the day talks began, but before they did. -/
def s210112_a_beforeNegotiating (sent : Option Day) (negotiationsBegan : Day)
    (sentEarlierThatDay : Bool := false) : Bool :=
  match sent with
  | some s =>
    decide (s < negotiationsBegan) || (decide (s = negotiationsBegan) && sentEarlierThatDay)
  | none => false

/-- The first sentence in the version for the dates. Nothing is asked for a
petition filed before 1 February 2008 (H.B. 1495 § 6). A choice: the amended
text applies to a final offer made on or after 15 January 2010, the former text
to an earlier one (`CaseLaw.billOfRightsTransition`). -/
def s210112_a_firstSentence (petitionFiled : Day) (sent : Option Day)
    (negotiationsBegan finalOffer : Day) (sentEarlierThatDay : Bool := false) : Bool :=
  if petitionFiled < hb1495Effective then true
  else if finalOffer < hb2685Effective then
    s210112_a_beforeNegotiating sent negotiationsBegan sentEarlierThatDay
  else s210112_a_beforeFinalOffer sent finalOffer

/-- § 21.0112(a), second sentence: a copy "to a landowner before or at the same
time as the entity first represents in any manner to the landowner that the
entity possesses eminent domain authority". Added by H.B. 2685. A choice: it
reaches a first representation made on or after 15 January 2010
(`CaseLaw.billOfRightsTransition`). -/
def s210112_a_beforeRepresenting (provided : Option Day) (firstRepresented : Option Day) : Bool :=
  match firstRepresented, provided with
  | none, _ => true
  | some r, some p => decide (r < hb2685Effective) || decide (p ≤ r)
  | some r, none => decide (r < hb2685Effective)

/-- § 21.0112(b): "printed in an easily readable font and type size; and ... if
the entity is a governmental entity, made available on the Internet website of
the entity if technologically feasible". -/
def s210112_b (easilyReadable governmental feasible onWebsite : Bool) : Bool :=
  easilyReadable && (!(governmental && feasible) || onWebsite)

#guard s210112_a_beforeFinalOffer (some (date 2026 3 3)) (date 2026 3 10)
#guard !s210112_a_beforeFinalOffer (some (date 2026 3 4)) (date 2026 3 10)
#guard s210112_a_beforeRepresenting (some (date 2026 1 5)) (some (date 2026 1 5))
#guard !s210112_a_beforeRepresenting (some (date 2026 1 6)) (some (date 2026 1 5))
#guard s210112_a_beforeRepresenting none (some (date 2010 1 14))
#guard !s210112_a_beforeRepresenting none (some (date 2010 1 15))
-- 2009: sent after talks began, though well before the final offer.
#guard !s210112_a_firstSentence (date 2009 12 1) (some (date 2009 6 10)) (date 2009 6 1)
  (date 2009 9 1)
#guard s210112_a_firstSentence (date 2009 12 1) (some (date 2009 5 29)) (date 2009 6 1)
  (date 2009 9 1)
#guard s210112_a_firstSentence (date 2010 6 1) (some (date 2009 6 10)) (date 2009 6 1)
  (date 2010 3 1)
#guard s210112_a_firstSentence (date 2008 1 31) none (date 2007 6 1) (date 2007 9 1)
#guard !s210112_a_beforeNegotiating (some (date 2009 6 1)) (date 2009 6 1)
#guard s210112_a_beforeNegotiating (some (date 2009 6 1)) (date 2009 6 1) true
#guard s210112_b true false true false && !s210112_b true true true false

/-! ## § 21.0113(b): the bona fide offer -/

/-- (b)(1)(D): who the named representative is. -/
inductive Representative where
  /-- (i) "an employee of the entity". -/
  | employee
  /-- (ii) "an employee of an affiliate providing services on behalf of the entity". -/
  | affiliateEmployee
  /-- (iii) "a legal representative of the entity". -/
  | legalRepresentative
  /-- (iv) "if the entity does not have employees, an individual designated to
  represent the day-to-day operations". -/
  | designatedIndividual (entityHasEmployees : Bool)
  | someoneElse
  deriving DecidableEq, Repr

def qualifies : Representative → Bool
  | .employee | .affiliateEmployee | .legalRepresentative => true
  | .designatedIndividual hasEmployees => !hasEmployees
  | .someoneElse => false

structure InitialOfferContents where
  /-- (A): a copy of the bill of rights of Gov't Code § 402.031. -/
  billOfRights : Bool
  /-- (A): "including the addendum ... if applicable". -/
  addendumApplicable : Bool := false
  addendumIncluded : Bool := false
  /-- (B): a statement of whether the compensation offered includes damages to
  the remainder, or an appraisal including them. -/
  remainderStatement : Bool
  /-- (B): "in bold print". -/
  inBold : Bool
  /-- (B): "and a larger font than the other portions of the offer". -/
  inLargerFont : Bool
  /-- (C): "an instrument of conveyance". -/
  instrument : Bool
  /-- (C): "a private entity as defined by Section 21.0114(a)". -/
  privateEntity : Bool := false
  instrumentComplies21_0114 : Bool := false
  /-- (C)(i)-(iii). -/
  complyingInstrumentPreviouslyProvided : Bool := false
  ownerConsentedToDifferent : Bool := false
  ownerProvidedInstrument : Bool := false
  /-- (D): "the name and telephone number of a representative". -/
  representative : Representative
  nameAndPhone : Bool
  deriving DecidableEq, Repr

/-- (b)(1)(A)-(D). A choice: the "unless" of (C) excuses compliance with
§ 21.0114, not the inclusion of an instrument (`CaseLaw.instrumentExceptions`). -/
def s210113_b1 (c : InitialOfferContents) : Bool :=
  c.billOfRights && (!c.addendumApplicable || c.addendumIncluded) &&
  c.remainderStatement && c.inBold && c.inLargerFont &&
  c.instrument &&
  (!c.privateEntity || c.instrumentComplies21_0114 ||
    c.complyingInstrumentPreviouslyProvided || c.ownerConsentedToDifferent ||
    c.ownerProvidedInstrument) &&
  qualifies c.representative && c.nameAndPhone

structure Offers where
  initialDay : Day
  initialInWriting : Bool
  oldTransmissionProject : Bool := false
  contents : InitialOfferContents
  finalDay : Day
  finalInWriting : Bool
  /-- (b)(4): the day the written appraisal by a certified appraiser (value and
  any damages to the remainder) was obtained. -/
  appraisalObtained : Option Day
  /-- (b)(4): on the final offer's own day, whether the appraisal came first. -/
  appraisalEarlierThatDay : Bool := false
  appraisalAmount : Cents
  finalAmount : Cents
  /-- (b)(6): each "included with the final offer or ... previously provided". -/
  appraisalCopyProvided : Bool
  instrumentCopyProvided : Bool
  billOfRights210112Provided : Bool
  /-- (b)(7): the last day the entity gave the owner to respond. -/
  respondBy : Day
  /-- The day the owner agreed to the terms of the final offer, if ever. -/
  ownerAgreed : Option Day := none
  deriving DecidableEq, Repr

def closedDay (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-- (b)(3): "the final offer is made on or after the 30th day after the date on
which the entity makes a written initial offer". -/
def s210113_b3 (o : Offers) : Bool := decide (o.initialDay.plus 30 ≤ o.finalDay)

/-- (b)(4): "before making a final offer, the entity obtains a written appraisal". -/
def s210113_b4 (o : Offers) : Bool :=
  match o.appraisalObtained with
  | some d => decide (d < o.finalDay) || (decide (d = o.finalDay) && o.appraisalEarlierThatDay)
  | none => false

/-- (b)(5): "equal to or greater than the amount of the written appraisal". -/
def s210113_b5 (o : Offers) : Bool := decide (o.appraisalAmount ≤ o.finalAmount)

/-- (b)(7): "at least 14 days to respond to the final offer and the property
owner does not agree to the terms of the final offer within that period".
A choice: the last day of the response period the entity gives moves past a
weekend or holiday under Gov't Code § 311.014(b)
(`CaseLaw.responsePeriodOnWeekend`), so an agreement on the next open day is
within it. A choice: the period must have run by `asOf`, even if the owner refused at once
(`CaseLaw.refusalBeforeFourteenDays`). -/
def s210113_b7 (holiday : Holidays) (asOf : Day) (o : Offers) : Bool :=
  let last := o.respondBy.rollPast (closedDay holiday)
  decide (o.finalDay.plus 14 ≤ o.respondBy) && decide (last < asOf) &&
    (match o.ownerAgreed with
     | some d => decide (last < d)
     | none => true)

/-- § 21.0113(b)(1)-(7): "has made a bona fide offer if". True: the list is met,
so the entity has made one. False: the "if" is not met. A choice: the list is
also the only way to make one, so false means no bona fide offer was made
(`CaseLaw.onlyWayToMakeOne`). `asOf` is the day the question is asked, such as
the day the petition is filed. -/
def s210113_b (holiday : Holidays) (asOf : Day) (o : Offers) : Bool :=
  o.initialInWriting &&
  (!underHb2730 o.initialDay o.oldTransmissionProject || s210113_b1 o.contents) &&
  o.finalInWriting && s210113_b3 o && s210113_b4 o && s210113_b5 o &&
  (o.appraisalCopyProvided && o.instrumentCopyProvided && o.billOfRights210112Provided) &&
  s210113_b7 holiday asOf o

def fullContents : InitialOfferContents :=
  { billOfRights := true, remainderStatement := true, inBold := true, inLargerFont := true,
    instrument := true, representative := .employee, nameAndPhone := true }

/-- Initial offer 2 February 2026, final offer 4 March (the 30th day), answer
due Wednesday 18 March (the 14th day). -/
def offers : Offers :=
  { initialDay := date 2026 2 2, initialInWriting := true, contents := fullContents,
    finalDay := date 2026 3 4, finalInWriting := true, appraisalObtained := some (date 2026 2 20),
    appraisalAmount := 90_000_00, finalAmount := 90_000_00, appraisalCopyProvided := true,
    instrumentCopyProvided := true, billOfRights210112Provided := true,
    respondBy := date 2026 3 18 }

#guard s210113_b noHolidays (date 2026 3 19) offers
#guard !s210113_b noHolidays (date 2026 3 18) offers            -- the period has not run
#guard !s210113_b3 { offers with finalDay := date 2026 3 3 }    -- the 29th day
#guard !s210113_b4 { offers with appraisalObtained := some (date 2026 3 4) }
#guard s210113_b4
  { offers with appraisalObtained := some (date 2026 3 4), appraisalEarlierThatDay := true }
#guard !s210113_b4 { offers with appraisalObtained := none }
#guard !s210113_b5 { offers with finalAmount := 89_999_99 }
#guard !s210113_b7 noHolidays (date 2026 4 1) { offers with respondBy := date 2026 3 17 }
#guard !s210113_b7 noHolidays (date 2026 4 1) { offers with ownerAgreed := some (date 2026 3 18) }
#guard s210113_b7 noHolidays (date 2026 4 1) { offers with ownerAgreed := some (date 2026 3 19) }
-- Answer due Saturday 21 March, agreed Monday the 23rd: within the period as rolled over.
#guard isSaturday (date 2026 3 21)
#guard !s210113_b7 noHolidays (date 2026 4 1)
  { offers with respondBy := date 2026 3 21, ownerAgreed := some (date 2026 3 23) }
#guard !s210113_b1 { fullContents with inBold := false }
#guard !s210113_b1 { fullContents with privateEntity := true }
#guard s210113_b1 { fullContents with privateEntity := true, ownerConsentedToDifferent := true }
#guard !s210113_b1 { fullContents with representative := .designatedIndividual true }
#guard !s210113_b1 { fullContents with addendumApplicable := true }
-- A bare initial offer counted only before H.B. 2730.
#guard s210113_b noHolidays (date 2021 12 1) { offers with
  initialDay := date 2021 9 1, finalDay := date 2021 10 1,
  appraisalObtained := some (date 2021 9 15),
  respondBy := date 2021 10 15, contents := { fullContents with billOfRights := false } }

/-! ## § 21.047(d): no bona fide offer -/

inductive Order where
  /-- "the court shall abate the suit". -/
  | abate
  /-- "order the condemnor to make a bona fide offer". -/
  | makeBonaFideOffer
  /-- (d)(1): "all costs as provided by Subsection (a)". -/
  | payCosts
  /-- (d)(2): "reasonable attorney's fees and other professional fees ...
  directly related to the violation". -/
  | payOwnersFees
  deriving DecidableEq, Repr

/-- § 21.047(d), for petitions filed on or after 1 September 2011: what the court
"shall" order when it "determines that a condemnor did not make a bona fide
offer". -/
def s21047_d (p : Petition) (courtFindsNoBonaFideOffer : Bool) : List Order :=
  if underSb18 p && courtFindsNoBonaFideOffer then
    [.abate, .makeBonaFideOffer, .payCosts, .payOwnersFees]
  else []

structure FeeItem where
  /-- The reasonable amount of the fee. -/
  reasonable : Cents
  directlyRelatedToViolation : Bool
  deriving DecidableEq, Repr

/-- § 21.047(d)(2): the fees "that are directly related to the violation". -/
def s21047_d2 (items : List FeeItem) : Cents :=
  ((items.filter (·.directlyRelatedToViolation)).map (·.reasonable)).foldl (· + ·) 0

#guard s21047_d petition true == [.abate, .makeBonaFideOffer, .payCosts, .payOwnersFees]
#guard s21047_d petition false == []
#guard s21047_d2 [⟨3_000_00, true⟩, ⟨900_00, false⟩, ⟨1_200_00, true⟩] == 4_200_00

/-- **A petition can say all § 21.012(b) asks and still be abated**: (b)(6)
asks for the statement, § 21.047(d) looks at the offer. -/
example : s21012_b ⟨true, true⟩ petition = true ∧
  (s21047_d petition true).contains .abate = true := by
  decide

/-! ## § 21.018(a): the deadline to object -/

structure FindingsFiling where
  /-- The day the commissioners' findings reached the court clerk. -/
  withClerk : Option Day := none
  /-- The day the judge received them, if handed to the judge. -/
  withJudge : Option Day := none
  deriving DecidableEq, Repr

/-- "the day the commissioners file their findings with the court". Filing with
the clerk counts (`CaseLaw.filedWithCourt_ruling`). A choice: so does handing
them to the judge, and the earlier of the two days starts the period
(`CaseLaw.handedToJudge`). -/
def findingsFiled (f : FindingsFiling) : Option Day :=
  match f.withClerk, f.withJudge with
  | some c, some j => some (c.earlier j)
  | some c, none => some c
  | none, j => j

/-- § 21.049: the clerk sends notice of the decision "Not later than the next
working day after the day the decision is filed". -/
def s21049_due (holiday : Holidays) (filed : Day) : Day := plusBusinessDays holiday filed 1

/-- The day the twenty days are counted from, if the count has started.
`noticeSent` is the day the clerk sent the party concerned the § 21.049 notice by
the method it requires. A choice: without it the time is tolled
(`CaseLaw.tolledWithoutNotice`). A choice: notice sent late starts the
count on the day it is sent (`CaseLaw.lateNotice`). -/
def countedFrom (holiday : Holidays) (f : FindingsFiling) (noticeSent : Option Day) : Option Day :=
  match findingsFiled f, noticeSent with
  | some d, some s => some (if s ≤ s21049_due holiday d then d else s)
  | _, _ => none

/-- "the 20th day after" that day. A twentieth day on a weekend or holiday is
moved to the next open day first (Gov't Code § 311.014(b);
`CaseLaw.weekendTwentiethDay_ruling`). -/
def twentiethDay (holiday : Holidays) (start : Day) : Day :=
  (start.plus 20).rollPast (closedDay holiday)

/-- § 21.018(a): "on or before the first Monday following the 20th day after the
day the commissioners file their findings". A Monday that is a holiday moves to
the next open day (a choice: `CaseLaw.holidayMonday`). -/
def s21018_a_deadline (holiday : Holidays) (start : Day) : Day :=
  (firstMondayAfter (twentiethDay holiday start)).rollPast (closedDay holiday)

/-- The other reading, which leaves the twentieth day where it falls. Used only
to show what turns on the choice. -/
def deadlineTwentiethDayUnmoved (holiday : Holidays) (start : Day) : Day :=
  (firstMondayAfter (start.plus 20)).rollPast (closedDay holiday)

def deadline (holiday : Holidays) (f : FindingsFiling) (noticeSent : Option Day) : Option Day :=
  (countedFrom holiday f noticeSent).map (s21018_a_deadline holiday)

/-- Has the time to object run out before day `d`? Never while it is tolled. -/
def isLate (holiday : Holidays) (f : FindingsFiling) (noticeSent : Option Day) (d : Day) : Bool :=
  match deadline holiday f noticeSent with
  | some last => decide (last < d)
  | none => false

structure Objection where
  /-- "A party to a condemnation proceeding". -/
  byParty : Bool
  /-- "a written statement". -/
  written : Bool
  /-- "of the objections". -/
  statesObjections : Bool
  /-- "and their grounds". -/
  statesGrounds : Bool
  /-- "with the court that has jurisdiction of the proceeding". -/
  inCourtWithJurisdiction : Bool
  filed : Day
  deriving DecidableEq, Repr

/-- § 21.018(a): is this an effective objection? -/
def s21018_a (holiday : Holidays) (f : FindingsFiling) (noticeSent : Option Day) (o : Objection) :
    Bool :=
  o.byParty && o.written && o.statesObjections && o.statesGrounds && o.inCourtWithJurisdiction &&
    !isLate holiday f noticeSent o.filed

/-! ## § 21.018(b) and § 21.061: what follows -/

inductive Disposition where
  /-- § 21.018(b): "the court shall cite the adverse party and try the case in
  the same manner as other civil causes". -/
  | citeAndTry
  /-- § 21.061: no timely objections, so the judge "shall adopt the
  commissioners' findings as the judgment of the court". -/
  | adoptAsJudgment
  /-- A party may still object. -/
  | timeToObjectOpen
  deriving DecidableEq, Repr

/-- Where the proceeding stands on `today`, given the objections filed. One
party's effective objection is enough for (b). One notice day is taken for all
parties: notice that reached them on different days is not modelled. -/
def disposition (holiday : Holidays) (f : FindingsFiling) (noticeSent : Option Day)
    (objections : List Objection) (today : Day) : Disposition :=
  if objections.any (fun o => decide (o.filed ≤ today) && s21018_a holiday f noticeSent o) then
    .citeAndTry
  else if isLate holiday f noticeSent today then .adoptAsJudgment
  else .timeToObjectOpen

def objection (d : Day) : Objection :=
  { byParty := true, written := true, statesObjections := true, statesGrounds := true,
    inCourtWithJurisdiction := true, filed := d }

/-- *Reme v. State*: filed with the clerk Friday 16 April 2021, signed by the
judge Monday the 19th. -/
def reme : FindingsFiling :=
  { withClerk := some (date 2021 4 16), withJudge := some (date 2021 4 19) }

#guard (date 2021 4 16).weekday == 4
#guard findingsFiled reme == some (date 2021 4 16)
#guard deadline noHolidays reme (some (date 2021 4 19)) == some (date 2021 5 10)
#guard !s21018_a noHolidays reme (some (date 2021 4 19)) (objection (date 2021 5 14))
#guard s21018_a noHolidays reme (some (date 2021 4 19)) (objection (date 2021 5 10))
#guard !s21018_a noHolidays reme (some (date 2021 4 19))
  { objection (date 2021 5 10) with statesGrounds := false }
-- From the judge's day alone, the twentieth day is Sunday 9 May and the answer a week later.
#guard deadline noHolidays { withJudge := some (date 2021 4 19) } (some (date 2021 4 20)) ==
  some (date 2021 5 17)
-- *Cohen v. State*: filed 11 November 1991, twentieth day Sunday 1 December.
#guard s21018_a_deadline noHolidays (date 1991 11 11) == date 1991 12 9
#guard deadlineTwentiethDayUnmoved noHolidays (date 1991 11 11) == date 1991 12 2
-- A twentieth day that is itself a Monday: the Monday a week on.
#guard s21018_a_deadline noHolidays (date 2026 3 10) == date 2026 4 6
-- A holiday Monday moves the last day to Tuesday.
#guard s21018_a_deadline (fun d => d == date 2026 4 6) (date 2026 3 10) == date 2026 4 7
#guard disposition noHolidays reme (some (date 2021 4 19)) [objection (date 2021 5 14)]
  (date 2021 6 1) == .adoptAsJudgment
#guard disposition noHolidays reme (some (date 2021 4 19)) [] (date 2021 5 10) == .timeToObjectOpen
#guard disposition noHolidays reme (some (date 2021 4 19)) [objection (date 2021 5 3)]
  (date 2021 6 1) == .citeAndTry
#guard disposition noHolidays reme none [] (date 2022 1 3) == .timeToObjectOpen
-- Notice sent late, on 3 May: counted from 3 May (twentieth day Sunday 23 May, so 24 May).
#guard deadline noHolidays reme (some (date 2021 5 3)) == some (date 2021 5 31)

/-! ## § 22.001: trespass to try title -/

/-- What a suit seeks to have decided, whatever the pleading calls it. -/
inductive Subject where
  /-- Legal title to lands, tenements or other real property.
  `onlyBoundaryLine`: "the sole issue concerning title to real property is the
  determination of the proper boundary line between adjoining properties". -/
  | legalTitle (onlyBoundaryLine : Bool)
  /-- The right to possession only, as in forcible detainer. -/
  | possessionOnly
  /-- Removing a cloud on a title, without deciding who owns. -/
  | cloudOnTitle
  /-- A non-possessory interest, such as an easement. -/
  | nonpossessoryInterest
  /-- Title to personal property. -/
  | personalProperty
  deriving DecidableEq, Repr

/-- § 22.001(a): "A trespass to try title action is the method of determining
title to lands, tenements, or other real property." True when deciding `s` is
determining title, so that it goes by that action
(`CaseLaw.exclusiveMethod_ruling`). -/
def s22001_a : Subject → Bool
  | .legalTitle _ => true
  | _ => false

inductive TitleAction where
  | trespassToTryTitle | declaratoryJudgment | ejectment
  deriving DecidableEq, Repr

/-- § 22.001(b): "The action of ejectment is not available in this state." -/
def s22001_b (a : TitleAction) : Bool := a != .ejectment

/-- Civil Practice and Remedies Code § 37.004(c), added by H.B. 1787 (80th Leg.),
effective 15 June 2007. -/
def boundaryExceptionEffective : Day := date 2007 6 15

/-- May title be determined in `s` by `a`, in a suit filed on `filed`? With
§ 37.004(c), "Notwithstanding Section 22.001", a declaratory judgment may also
decide a boundary line, for "a person described by Subsection (a)" (one
interested under a deed, will, contract or other writing, or affected by a
statute, ordinance, contract or franchise). A choice: only in a suit filed on or after the day the
subsection took effect (`CaseLaw.pendingBoundarySuits`). False for a subject
that is not a determination of title: other law says what lies there. -/
def mayDetermineTitle (filed : Day) (describedIn37004a : Bool) (a : TitleAction) (s : Subject) :
    Bool :=
  s22001_b a &&
  match a, s with
  | .trespassToTryTitle, s => s22001_a s
  | .declaratoryJudgment, .legalTitle onlyBoundary =>
    onlyBoundary && describedIn37004a && decide (boundaryExceptionEffective ≤ filed)
  | _, _ => false

#guard mayDetermineTitle (date 2026 1 5) true .trespassToTryTitle (.legalTitle false)
#guard !mayDetermineTitle (date 2026 1 5) true .declaratoryJudgment (.legalTitle false)
#guard mayDetermineTitle (date 2007 6 15) true .declaratoryJudgment (.legalTitle true)
#guard !mayDetermineTitle (date 2007 6 14) true .declaratoryJudgment (.legalTitle true)
#guard !mayDetermineTitle (date 2026 1 5) false .declaratoryJudgment (.legalTitle true)
#guard mayDetermineTitle (date 2007 6 14) false .trespassToTryTitle (.legalTitle true)
#guard !mayDetermineTitle (date 2026 1 5) true .ejectment (.legalTitle false)
#guard !s22001_a .possessionOnly && !s22001_a .nonpossessoryInterest && !s22001_a .personalProperty

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.PR, "5.006"), (.PR, "21.001"), (.PR, "21.0112"), (.PR, "21.0113"), (.PR, "21.012"),
   (.PR, "21.013"), (.PR, "21.018"), (.PR, "21.047"), (.PR, "21.049"), (.PR, "21.061"),
   (.PR, "22.001"), (.PR, "209.008"), (.PR, "21.0114"), (.CP, "37.004"), (.GV, "311.014"),
   (.GV, "402.031")]

#guard citesExist cites

/-- **§ 5.006 runs one way**: a party who did not assert the action gets no fees
under it, even when he prevails. -/
theorem defendant_gets_none (a : CovenantAction) (p : FeeParty) (h : p.assertedTheAction = false) :
    s5006_a a p = false := by simp [s5006_a, h]

/-- **For a prevailing party who asserted the action the fees come on top**:
they never reduce the claim or the costs. -/
theorem recovery_includes_claim_and_costs (a : CovenantAction) (p : FeeParty)
    (claim costs fees : Cents) (h : s5006_a a p = true) :
    s5006_a_recovery a p claim costs fees = some (claim + costs + fees) := by
  simp [s5006_a_recovery, h]

/-- **The section gives no total for anyone else.** -/
theorem no_recovery_stated_otherwise (a : CovenantAction) (p : FeeParty)
    (claim costs fees : Cents) (h : s5006_a a p = false) :
    s5006_a_recovery a p claim costs fees = none := by
  simp [s5006_a_recovery, h]

/-- **Under the present (c) the certified letter alone is not enough.** -/
theorem first_class_needed (p : Petition) (c : Copies) (h₁ : underSb18 p = true)
    (h₂ : underHb2730 p.initialOffer p.oldTransmissionProject = true)
    (h₃ : c.toOwner.contains .firstClassMail = false) : s21012_c p c = false := by
  simp only [s21012_c, h₁, h₂, h₃]
  simp

/-- **A final offer below the appraisal never meets § 21.0113(b).** That it is
therefore no bona fide offer rests on `CaseLaw.onlyWayToMakeOne`. -/
theorem below_appraisal_does_not_meet_b (holiday : Holidays) (asOf : Day) (o : Offers)
    (h : o.finalAmount < o.appraisalAmount) : s210113_b holiday asOf o = false := by
  have : s210113_b5 o = false := decide_eq_false (Nat.not_le.mpr h)
  simp [s210113_b, this]

/-- **A party always has at least 21 days** from the day the count starts. -/
theorem at_least_21_days (holiday : Holidays) (start : Day) :
    start.n + 21 ≤ (s21018_a_deadline holiday start).n := by
  have h₁ : start.n + 20 ≤ (twentiethDay holiday start).n :=
    LawCore.Day.le_rollPast (closedDay holiday) (start.plus 20) 31
  have h₂ := (firstMondayAfter_bounds (twentiethDay holiday start)).1
  have h₃ : (firstMondayAfter (twentiethDay holiday start)).n ≤
      (s21018_a_deadline holiday start).n :=
    LawCore.Day.le_rollPast (closedDay holiday) _ 31
  omega

private theorem closedDay_noHolidays : closedDay noHolidays = isWeekend := by
  funext d; simp [closedDay, noHolidays]

private theorem monday_stays (d : Day) (h : d.weekday = 0) : d.rollPast isWeekend = d := by
  have : isWeekend d = false := by simp [isWeekend, h]
  show LawCore.Day.rollPast isWeekend d (30 + 1) = d
  simp [LawCore.Day.rollPast, this]

/-- **Without holidays the last day is always a Monday.** -/
theorem deadline_is_monday (start : Day) : (s21018_a_deadline noHolidays start).weekday = 0 := by
  rw [s21018_a_deadline, closedDay_noHolidays, monday_stays _ (firstMondayAfter_is_monday _)]
  exact firstMondayAfter_is_monday _

/-- **The two readings of a weekend twentieth day differ by exactly a week.** -/
theorem weekend_readings_differ_by_a_week (start : Day) (h : isWeekend (start.plus 20) = true) :
    (s21018_a_deadline noHolidays start).n =
      (deadlineTwentiethDayUnmoved noHolidays start).n + 7 := by
  rw [s21018_a_deadline, deadlineTwentiethDayUnmoved, twentiethDay, closedDay_noHolidays,
    monday_stays _ (firstMondayAfter_is_monday _), monday_stays _ (firstMondayAfter_is_monday _),
    show (start.plus 20).rollPast isWeekend =
      (if isSaturday (start.plus 20) then (start.plus 20).plus 2
       else if isSunday (start.plus 20) then (start.plus 20).plus 1 else start.plus 20)
      from rollPast_isWeekend (start.plus 20) 28]
  simp only [isWeekend, decide_eq_true_eq] at h
  simp only [isSaturday, isSunday, firstMondayAfter, Day.weekday, LawCore.Day.plus,
    beq_iff_eq] at h ⊢
  split
  · simp only; omega
  · split
    · simp only; omega
    · omega

/-- **While the clerk has sent no notice nothing becomes final.** -/
theorem tolled_never_adopts (holiday : Holidays) (f : FindingsFiling) (objections : List Objection)
    (today : Day) : disposition holiday f none objections today ≠ .adoptAsJudgment := by
  have : isLate holiday f none today = false := by
    unfold isLate deadline countedFrom
    cases findingsFiled f <;> rfl
  unfold disposition
  rw [this]
  split <;> simp

/-- **One effective objection sends the case to trial**, whatever else was filed. -/
theorem one_objection_is_enough (holiday : Holidays) (f : FindingsFiling) (n : Option Day)
    (objections : List Objection) (today : Day) (o : Objection) (hm : o ∈ objections)
    (ht : o.filed ≤ today) (he : s21018_a holiday f n o = true) :
    disposition holiday f n objections today = .citeAndTry := by
  have : objections.any (fun o => decide (o.filed ≤ today) && s21018_a holiday f n o) = true :=
    List.any_eq_true.mpr ⟨o, hm, by simp [ht, he]⟩
  simp [disposition, this]

/-- **Ejectment determines nothing**, whatever the subject or date. -/
theorem no_ejectment (filed : Day) (d : Bool) (s : Subject) :
    mayDetermineTitle filed d .ejectment s = false :=
  rfl

/-- **Title that is more than a boundary line goes only by trespass to try
title.** -/
theorem only_one_method (filed : Day) (d : Bool) (a : TitleAction)
    (h : mayDetermineTitle filed d a (.legalTitle false) = true) : a = .trespassToTryTitle := by
  cases a with
  | trespassToTryTitle => rfl
  | declaratoryJudgment => simp [mayDetermineTitle, s22001_b] at h
  | ejectment => simp [mayDetermineTitle, s22001_b] at h

/-- **A boundary line has two methods** for a suit filed now by a person
§ 37.004(a) describes. -/
theorem boundary_has_two :
    mayDetermineTitle (date 2026 1 5) true .trespassToTryTitle (.legalTitle true) = true ∧
    mayDetermineTitle (date 2026 1 5) true .declaratoryJudgment (.legalTitle true) = true := by
  decide

namespace CaseLaw

-- Each stub's expected warning is dropped where it stands, so the file compiles silently.

/-- `FeeParty.assertedTheAction`, `s5006_a`. -/
def counterclaimAsserted : OpenQuestion where
  sections := [(.PR, "5.006")]
  question := "Is a defendant who pleads breach of the covenant by counterclaim a party 'who \
    asserted the action'?"
  assumed := "Yes: whoever asserts the breach claim asserted the action on it \
    (`assertedTheAction`)."

#guard_msgs (drop warning) in
theorem counterclaimAsserted_settled : Settled counterclaimAsserted := sorry

/-- `s5006_a`. -/
def poaNotice : OpenQuestion where
  sections := [(.PR, "5.006"), (.PR, "209.008")]
  question := "When a property owners' association sues an owner for breach, do the written \
    notice and pre-hearing limits of § 209.008(a)-(b) also condition the fees § 5.006(a) says \
    the court 'shall allow'?"
  assumed := "The definitions give the § 5.006(a) answer alone and test nothing under § 209.008 \
    (`s5006_a`)."

#guard_msgs (drop warning) in
theorem poaNotice_settled : Settled poaNotice := sorry

/-- `s5006_b`. -/
def everyOtherFactor : OpenQuestion where
  sections := [(.PR, "5.006")]
  question := "Does § 5.006(b)(4), 'any other factor', require the court to consider every other \
    factor a party puts before it, or only permit it to?"
  assumed := "It requires it (`s5006_b`)."

#guard_msgs (drop warning) in
theorem everyOtherFactor_settled : Settled everyOtherFactor := sorry

/-- `s210112_a_beforeFinalOffer`. -/
def seventhDayOnWeekend : OpenQuestion where
  sections := [(.PR, "21.0112"), (.GV, "311.014")]
  question := "When the seventh day before the final offer is a Saturday, Sunday or holiday, may \
    the landowner's bill of rights still be sent on the next working day?"
  assumed := "No: it must be sent at least seven days before (`s210112_a_beforeFinalOffer`)."

#guard_msgs (drop warning) in
theorem seventhDayOnWeekend_settled : Settled seventhDayOnWeekend := sorry

/-- `s21012_c`. -/
def formerCopyTiming : OpenQuestion where
  sections := [(.PR, "21.012")]
  question := "Before H.B. 2730 added 'concurrently', did § 21.012(c) require the certified \
    copy of the petition within any time?"
  assumed := "No time is tested: a certified mailing to the owner counts whenever sent \
    (`s21012_c`)."

#guard_msgs (drop warning) in
theorem formerCopyTiming_settled : Settled formerCopyTiming := sorry

/-- `s210112_a_firstSentence`, `s210112_a_beforeRepresenting`. -/
def billOfRightsTransition : OpenQuestion where
  sections := [(.PR, "21.0112")]
  question := "Which dealings does each text of § 21.0112(a) reach? H.B. 2685 (2009) has no \
    transition clause; H.B. 1495 (2007) goes by the day the petition is filed, though \
    negotiations may have begun before the section took effect."
  assumed := "A petition filed from 1 February 2008 is under the section whenever talks began; \
    the amended first sentence reaches a final offer made from 15 January 2010, and the second \
    sentence a first representation made from that day (`s210112_a_firstSentence`, \
    `s210112_a_beforeRepresenting`)."

#guard_msgs (drop warning) in
theorem billOfRightsTransition_settled : Settled billOfRightsTransition := sorry

/-- `s210113_b`, `below_appraisal_does_not_meet_b`. -/
def onlyWayToMakeOne : OpenQuestion where
  sections := [(.PR, "21.0113")]
  question := "§ 21.0113(b) says an entity has made a bona fide offer 'if' its list is met. May \
    an entity that does not meet the list have made one anyway?"
  assumed := "No: the list is the only way (`s210113_b`)."

#guard_msgs (drop warning) in
theorem onlyWayToMakeOne_settled : Settled onlyWayToMakeOne := sorry

/-- `s210113_b7`. -/
def responsePeriodOnWeekend : OpenQuestion where
  sections := [(.PR, "21.0113"), (.GV, "311.014")]
  question := "When the last day an entity gives the owner to respond to the final offer is a \
    Saturday, Sunday or legal holiday, does the period of § 21.0113(b)(7) run on to the next \
    working day?"
  assumed := "Yes, under Gov't Code § 311.014(b) (`s210113_b7`)."

#guard_msgs (drop warning) in
theorem responsePeriodOnWeekend_settled : Settled responsePeriodOnWeekend := sorry

/-- `s210113_b1`. -/
def instrumentExceptions : OpenQuestion where
  sections := [(.PR, "21.0113"), (.PR, "21.0114")]
  question := "Do the exceptions of § 21.0113(b)(1)(C)(i)-(iii) excuse only the instrument's \
    compliance with § 21.0114, or also including any instrument with the initial offer?"
  assumed := "Only compliance: an instrument is always included (`s210113_b1`)."

#guard_msgs (drop warning) in
theorem instrumentExceptions_settled : Settled instrumentExceptions := sorry

/-- `s210113_b7`. -/
def refusalBeforeFourteenDays : OpenQuestion where
  sections := [(.PR, "21.0113")]
  question := "If the owner rejects the final offer before the response period ends, may the \
    entity treat § 21.0113(b)(7) as met and file at once?"
  assumed := "No: the period must have run (`s210113_b7`)."

#guard_msgs (drop warning) in
theorem refusalBeforeFourteenDays_settled : Settled refusalBeforeFourteenDays := sorry

/-- `countedFrom`. -/
def lateNotice : OpenQuestion where
  sections := [(.PR, "21.018"), (.PR, "21.049")]
  question := "When the clerk sends the § 21.049 notice later than the next working day, from \
    what day are the twenty days of § 21.018(a) counted?"
  assumed := "From the day the notice is sent, with the same count (`countedFrom`)."

#guard_msgs (drop warning) in
theorem lateNotice_settled : Settled lateNotice := sorry

/-- `s21018_a_deadline`. -/
def holidayMonday : OpenQuestion where
  sections := [(.PR, "21.018"), (.GV, "311.014")]
  question := "When the Monday named by § 21.018(a) is a legal holiday, may the objection be \
    filed on the next working day?"
  assumed := "Yes, under Gov't Code § 311.014(b) (`s21018_a_deadline`)."

#guard_msgs (drop warning) in

def holidayMonday_statute : StatuteAnswer holidayMonday where
  citation := "Tex. Gov't Code § 311.014(b)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. The Monday named by Prop. Code § 21.018(a) ('on or before the first Monday following \
    the 20th day') is the last day of the period for filing objections. Chapter 311 applies to \
    the Property Code through § 1.002, so a holiday Monday moves the last day to the next open \
    day."
  changed := false

/-- `mayDetermineTitle`, `boundaryExceptionEffective`. -/
def pendingBoundarySuits : OpenQuestion where
  sections := [(.CP, "37.004"), (.PR, "22.001")]
  question := "Does § 37.004(c) allow a declaratory judgment on a boundary line in a suit \
    already pending on 15 June 2007? H.B. 1787 has no transition clause."
  assumed := "No: only a suit filed on or after that day (`mayDetermineTitle`)."

#guard_msgs (drop warning) in
theorem pendingBoundarySuits_settled : Settled pendingBoundarySuits := sorry

/-- `s22001_a`, `only_one_method`. -/
def exclusiveMethod : OpenQuestion where
  sections := [(.PR, "22.001")]
  question := "Is trespass to try title 'the method' in the sense of the only one, and which \
    claims about land are outside it?"
  assumed := "It is the only method for claims to legal title; a claim to possession, to remove \
    a cloud, or to a non-possessory interest is not a determination of title (`s22001_a`)."

def exclusiveMethod_ruling : Ruling exclusiveMethod where
  citation := "Brumley v. McDuff, 616 S.W.3d 826 (Tex. 2021)"
  opinion := 4658243
  court := .highest
  words := "Although related claims exist to determine narrower questions of possession, ... a \
    cloud on a title, ... or a non-possessory interest, ... a trespass-to-try-title action is the \
    exclusive remedy for resolving ... overarching claims to legal title."
  holding := "Trespass to try title is the exclusive remedy for overarching claims to legal \
    title, and the substance of the pleading, not its label, decides whether a suit is one; \
    possession, cloud-on-title and non-possessory claims are narrower related claims."
  changed := false
  currency := "§ 22.001 has not been amended since 1983. The opinion notes the boundary-line \
    exception of Civ. Prac. & Rem. Code § 37.004(c), unchanged since 2007."

/-- `findingsFiled`. -/
def filedWithCourt : OpenQuestion where
  sections := [(.PR, "21.018")]
  question := "Is filing the findings with the trial court clerk filing them 'with the court' \
    under § 21.018(a), or does the period start only when the judge receives them?"
  assumed := "Filing with the clerk counts (`findingsFiled`)."

def filedWithCourt_ruling : Ruling filedWithCourt where
  citation := "Reme, L.L.C. v. State, No. 23-0707 (Tex. Feb. 21, 2025) (per curiam)"
  opinion := 11070342
  court := .highest
  words := "We hold that “the day the commissioners file their findings with the court” in \
    Section 21.018(a) includes filing with the trial court clerk."
  holding := "Filing with the trial court clerk is filing with the court, and the time to object \
    runs from that day."
  changed := false
  currency := "Decided on the current § 21.018(a). § 21.049 was amended effective December 4, \
    2025, only as to how the clerk's notice is delivered."

/-- `findingsFiled`. -/
def handedToJudge : OpenQuestion where
  sections := [(.PR, "21.018")]
  question := "When the commissioners hand their findings to the judge, before filing them \
    with the clerk or without doing so, does the period of § 21.018(a) start on the day the \
    judge receives them?"
  assumed := "Yes: the earlier of the two days (`findingsFiled`)."

#guard_msgs (drop warning) in
theorem handedToJudge_settled : Settled handedToJudge := sorry

/-- `twentiethDay`; `weekend_readings_differ_by_a_week`. -/
def weekendTwentiethDay : OpenQuestion where
  sections := [(.PR, "21.018"), (.GV, "311.014")]
  question := "When the 20th day after the findings are filed is a Saturday, Sunday or holiday, \
    is it moved to the next working day before the following Monday is found?"
  assumed := "Yes, under Gov't Code § 311.014(b) (`twentiethDay`)."

def weekendTwentiethDay_ruling : Ruling weekendTwentiethDay where
  citation := "Cohen v. State, 858 S.W.2d 51, 52 (Tex. App.—Houston [14th Dist.] 1993, writ \
    denied)"
  opinion := 5083826
  court := .appeals
  words := "This court determined that since the twentieth day fell on a Sunday, that Monday, \
    August 2 should have been counted as the twentieth day ... We believe that the logic \
    employed in State v. Touchy was based on sound principles of statutory construction, and our \
    decision in that case is controlling in the present case."
  holding := "A twentieth day that falls on a Sunday moves to Monday under Gov't Code \
    § 311.014(b), and objections are due the Monday after that. A Saturday or holiday is treated \
    alike by the definitions, which the case did not have to decide."
  changed := false
  currency := "§ 21.018(a) and Gov't Code § 311.014(b) are unchanged. In Reme v. State (2025) the \
    Supreme Court expressly gave no opinion on this point."

/-- `countedFrom`, `tolled_never_adopts`. -/
def tolledWithoutNotice : OpenQuestion where
  sections := [(.PR, "21.018"), (.PR, "21.049")]
  question := "Does the time to object run against parties who were not given proper notice of \
    the commissioners' award? § 21.018(a) counts only from the filing."
  assumed := "No: it is tolled until notice is sent (`countedFrom`). John v. State, 826 S.W.2d \
    138 (Tex. 1992) (per curiam), is the authority to check (CourtListener cluster 2451930; its \
    opinion is not among the checked opinion files). Tex. Dep't of Transp. v. A.P.I. Pipe & \
    Supply, LLC, 397 S.W.3d 162 (Tex. 2013), states the rule only in a footnote that found no \
    notice problem in that case."

#guard_msgs (drop warning) in

def tolledWithoutNotice_ruling : Ruling tolledWithoutNotice where
  citation := "John v. State, 826 S.W.2d 138 (Tex. 1992) (per curiam)"
  opinion := 2451930
  court := .highest
  words := "A majority of this court holds that, in a condemnation proceeding, the parties’ time to \
    object to the special commissioners’ award is tolled until the clerk sends the required \
    notice pursuant to section 21.049 of the Texas Property Code."
  holding := "The time to object is tolled until the clerk sends the § 21.049 notice."
  changed := false
  currency := "21.018 is unchanged since the 1984 codification. 21.049 was amended in 2025 (H.B. 16, eff. \
    Dec. 4, 2025) to change the delivery method to a Rule 21a method; the clerk's duty to send \
    notice by the next working day remains, so the tolling holding still applies."

end CaseLaw

end TxLaw.Rules.PR.TitleTrespassAndCondemnation
