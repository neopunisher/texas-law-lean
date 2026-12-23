import TxLaw.Rules.Core

/-!
# Texas Constitution art. I §§ 13, 15, 17; art. II § 1; art. III § 1; art. V § 6; art. XI §§ 5, 7; art. XVI § 50

Open courts and punishments, trial by jury, takings, separation of powers,
private delegations, the courts of appeals, home rule cities, local debt and the
homestead. Current text as
downloaded; what courts decide under it is taken from opinions in the sample
and candidate slices, named where used.

**Where older words change an answer**, the definition takes a `Day`:

| Section | From | Older text read from |
|---|---|---|
| I § 15 | 1935-08-24, commitment proviso | *Smith v. State* (Tex. Crim. App. 1908), quoting the section in full |
| I § 17 | 2009-11-03, "public use" limits, two-thirds vote | *Hanks v. City of Port Arthur* (1932) and others |
| V § 6 | 1981-09-01, criminal appeals | *Pearson v. State* (1958), *City of Houston v. City of Palestine* (1924) |
| XI § 5 | 1912 vote; 1991 shrunken cities; 2011 (b) | *City of Beaumont v. Fall* (1927), quoting 1909 and 1912 |
| XVI § 50 | 1973, 1995, 1998, 2001, 2003, 2018 | *1876 and 1973 text* quoted in an opinion; the 3% fee text quoted in a 2015 brief, and applied by *Doody* and *Wood* |
| XVI § 50's forerunner | 1869-11-30, the three exceptions | Const. of 1869 art. XII § 15, quoted in part in *Gaylord v. Loughridge* (1879) and in the Tarlton Law Library transcription |

The boundary for an amendment is the election date in the section's history
note, except 1981-09-01 and 1998-01-01 (the effective dates opinions and § 50(j)
give) and 2018-01-01 for the 2017 home-equity amendment.

**No computable rule.** "Excessive fines" (§ 13): the Legislature has "the widest
latitude"; a penalty falls only if so disproportioned "as to shock the sense of
mankind" (*State v. Laredo Ice Co.*, 96 Tex. 461), which is the conclusion
itself. Weighing is left as `none` for abrogating a common-law claim, a
reasonable time to sue after discovery, regulatory takings short of the clear
cases, and private delegations with factors on both sides.

**Not modelled.** § 13 "excessive bail", courts actually being open, and a
police-power justification for withdrawing a common-law remedy; § 15 jury waiver
procedure; § 17 the amount of compensation; charter notice excused for
incapacity or estoppel; § 5.6 districts and terms; homestead exceptions before
the 1869 Constitution; § 50 reverse mortgages (k)-(p), (v), lines of credit (t), refinances of
home-equity loans (e)-(g), liens older than the homestead, and abandonment.
Federal constitutional limits are not here. Not legal advice.
-/

namespace TxLaw.Rules.CN.BillOfRightsAndProperty

def cites : List (Code × String) :=
  [(.CN, "1.13"), (.CN, "1.15"), (.CN, "1.17"), (.CN, "2.1"), (.CN, "3.1"), (.CN, "5.6"),
   (.CN, "11.5"), (.CN, "11.7"), (.CN, "16.50")]

#guard citesExist cites

/-- The cited sections whose amendments the dated definitions account for. -/
def versioned : List (Code × String) := cites

/-! ## Art. I § 13: punishments, open courts, due course of law -/

/-- The term assessed and the range a valid statute allows, in years. -/
structure Sentence where
  years : Nat
  minYears : Nat
  maxYears : Nat

/-- "nor cruel or unusual punishment inflicted." Punishment within the limits of
a valid statute is not cruel or unusual (*Harris v. State*, 656 S.W.2d 481, 486
(Tex. Crim. App. 1983)). Outside them this block does not answer. -/
def sentenceCruelOrUnusual (s : Sentence) : Option Bool :=
  if s.minYears ≤ s.years && s.years ≤ s.maxYears then some false else none

/-- The death penalty is not cruel and unusual punishment per se (*Ex parte
Granviel*, 561 S.W.2d 503 (Tex. Crim. App. 1978)). -/
def deathPenaltyCruelPerSe : Bool := false

/-- Where the claim the law restricts comes from. -/
inductive ClaimSource where
  | commonLaw
  /-- Created by statute, such as wrongful death. -/
  | statute
  /-- Against the State, which sovereign immunity protects. -/
  | againstSovereign
  deriving DecidableEq, Repr

/-- "every person for an injury done him ... shall have remedy by due course of
law": the guarantee "applies only to statutory restrictions of a cognizable
common law cause of action" (*Federal Sign v. Texas Southern University*, 951
S.W.2d 401 (Tex. 1997)). Where no law abolishes or restricts the claim
(`restrictedByLaw` false, `abolishes` false), the remedy is still there and
nothing is violated. A law that abolishes a well-established common-law claim and
gives nothing in its place is invalid (*Lebohm v. City of Galveston*, 154 Tex.
192 (1955)). *Lebohm* would also sustain a reasonable exercise of the police
power; none was advanced there, and `some true` assumes none is. A restriction
short of that is weighed against the right (*Sax v. Votteler*, 648 S.W.2d 661
(Tex. 1983)): `none`. -/
def abrogationViolates (source : ClaimSource) (abolishes substituteRemedy : Bool)
    (restrictedByLaw : Bool := true) : Option Bool :=
  if source != .commonLaw || !(abolishes || restrictedByLaw) then some false
  else if abolishes && !substituteRemedy then some true
  else none

/-- A claim filed against a limitations or repose period. -/
structure Filing where
  source : ClaimSource
  /-- The last day the statute allows. -/
  deadline : Day
  filed : Day
  /-- The day the finder of fact says the claimant knew or with diligence should
  have known of the injury. -/
  discoverable : Day
  /-- The claimant was a minor, unable to sue, when the period ran out. -/
  minorAtDeadline : Bool := false
  /-- The period is a statute of repose, such as the ten years for health care claims. -/
  repose : Bool := false
  /-- The finding on whether suit after discovery was filed within a reasonable time. -/
  delayReasonable : Option Bool := none

/-- Is the claim barred, despite § 13? Open courts gives no help to a claim that
is not from the common law, and none against a repose period (as *Walters v.
Cleveland Regional Medical Center*, 307 S.W.3d 292 (Tex. 2010), describes its
companion case). A period may not run out on a minor who cannot sue (*Sax*), nor
before the claimant could have discovered the injury, if suit then follows in a
reasonable time (*Neagle v. Nelson*, 685 S.W.2d 11 (Tex. 1985); *Walters*). A
discovery shortly before the deadline is treated as an opportunity to sue. -/
def limitationsBars (f : Filing) : Option Bool :=
  if f.filed ≤ f.deadline then some false
  else if f.source != .commonLaw || f.repose then some true
  else if f.minorAtDeadline then some false
  else if f.discoverable ≤ f.deadline then some true
  else f.delayReasonable.map (!·)

/-- A city charter's condition that notice of injury be given within so many days. -/
structure Notice where
  daysAllowed : Nat
  /-- Days from the injury to the notice. -/
  daysTaken : Nat
  /-- How many of those days the claimant was a minor. -/
  daysAsMinor : Nat := 0
  /-- The claimant thought the injury trivial. Changes nothing: see `noticeBars`. -/
  thoughtTrivial : Bool := false
  /-- The claim is for compensation for property taken, damaged or destroyed for
  public use under art. I § 17, not damages in tort. -/
  takingClaim : Bool := false

/-- A charter cannot add a notice condition to a claim under art. I § 17, which
forbids the taking "without adequate compensation being made, unless by the
consent of such person" (*City of Waco v. Roberts* and *Hanks v. City of Port
Arthur*, both Tex. 1932); art. XI § 5 forbids a charter provision inconsistent
with that. For other claims, a minor is excused from a charter notice period
while a minor (*McCrary v. City of Odessa*, 482 S.W.2d 151 (Tex. 1972));
believing the injury trivial is no excuse (*City of Houston v. Torres*, 621
S.W.2d 588 (Tex. 1981)). *Torres* also excuses incapacity and a claimant the city
misled; neither is modelled. -/
def noticeBars (n : Notice) : Bool :=
  !n.takingClaim && n.daysAllowed < n.daysTaken - n.daysAsMinor

/-- A court filing fee: any part sent to general revenue is an unreasonable
barrier to access, "Regardless of its size" (*LeCroy v. Hanlon*, 713 S.W.2d
335, 342 (Tex. 1986)). -/
def filingFeeViolates (toGeneralRevenue : Cents) : Bool := 0 < toGeneralRevenue

/-- A law requiring payment of a tax before a court will hear the challenge
violates open courts (*R Communications v. Sharp*, 875 S.W.2d 314 (Tex. 1994));
with an exception for a taxpayer unable to pay, it does not (*EBS Solutions v.
Hegar*, 601 S.W.3d 744 (Tex. 2020)). -/
def prepaymentViolates (requiresPrepayment inabilityException : Bool) : Bool :=
  requiresPrepayment && !inabilityException

/-- What a plaintiff shows to be in court at all: § 13's "for an injury done
him" and art. II § 1's bar on advisory opinions. -/
structure Suit where
  injuryToPlaintiff : Bool
  traceableToDefendant : Bool
  judgmentWouldRemedy : Bool
  disputeStillLive : Bool

def justiciable (s : Suit) : Bool :=
  s.injuryToPlaintiff && s.traceableToDefendant && s.judgmentWouldRemedy && s.disputeStillLive

/-! ## Art. I § 15: trial by jury -/

/-- What is being tried. -/
inductive Proceeding where
  /-- A suit for civil penalties: an action of debt at common law. -/
  | civilPenaltySuit
  /-- Assessing an accused's punishment. -/
  | punishmentOfAccused
  /-- Anything else: ask whether it, or its analogue, went to a jury in 1876. -/
  | other (triedToJuryIn1876 : Bool)
  deriving DecidableEq, Repr

/-- "The right of trial by jury shall remain inviolate." It "continues the right
to a jury in all actions where that right existed at the time the Constitution
was adopted", including civil penalty suits (*State v. Credit Bureau of Laredo*,
530 S.W.2d 288, 291-92 (Tex. 1975)). No constitution gives an accused a jury on
punishment (*Bullard v. State*, 548 S.W.2d 13 (Tex. Crim. App. 1977)). This is
§ 15 alone: art. V § 10 reaches further in district court and is not here. -/
def juryPreserved : Proceeding → Bool
  | .civilPenaltySuit => true
  | .punishmentOfAccused => false
  | .other t => t

/-- May the judge decide a fact without the jury? Only if § 15 gives no jury,
the jury was waived or not demanded, or the evidence raises no fact question
(*Castleberry v. Branscum*, 721 S.W.2d 270 (Tex. 1986)). -/
def judgeMayDecideFact (p : Proceeding) (juryDemandedAndNotWaived evidenceConflicts : Bool) : Bool :=
  !juryPreserved p || !juryDemandedAndNotWaived || !evidenceConflicts

/-- A temporary commitment ordered without a jury. -/
structure Commitment where
  mentallyIll : Bool
  chargedWithCrime : Bool
  days : Nat
  countyCourtOrder : Bool

/-- "temporary commitment, for observation and/or treatment, of mentally ill
persons not charged with a criminal offense, for a period of time not to exceed
ninety (90) days, by order of the County Court without the necessity of a trial
by jury." Added 1935; before that the section had no exception. -/
def commitmentWithoutJuryAllowed (on : Day) (c : Commitment) : Bool :=
  date 1935 8 24 ≤ on && c.mentallyIll && !c.chargedWithCrime && c.days ≤ 90 &&
    c.countyCourtOrder

/-! ## Art. I § 17: taking property -/

/-- Who takes or damages the property. -/
inductive Taker where
  | state | politicalSubdivision | entityWithEminentDomain | privateParty
  deriving DecidableEq, Repr

/-- A claim of inverse condemnation: property harmed without condemnation. -/
structure Harm where
  taker : Taker
  /-- It knew that a specific act was causing identifiable harm. -/
  knewActWasCausingHarm : Bool := false
  /-- It knew the specific damage was substantially certain to result. -/
  knewDamageSubstantiallyCertain : Bool := false
  /-- The act conferred a public benefit: the harm was for public use. -/
  forPublicUse : Bool
  ownerConsented : Bool := false
  /-- The government acted under colour of a contract right. -/
  actedUnderContract : Bool := false
  /-- The harm is one the community in general suffers, such as road noise. -/
  sharedByCommunity : Bool := false
  /-- What was taken, damaged or destroyed was the claimant's property: a right
  the claimant held. A permissive use of a public way, held subject to moving at
  one's own cost, carries no right to be paid for moving (*Southwestern Bell v.
  Harris County Toll Road Authority*, 282 S.W.3d 59 (Tex. 2009)). -/
  claimantsPropertyHarmed : Bool := true

/-- "No person's property shall be taken, damaged, or destroyed for or applied
to public use without adequate compensation being made, unless by the consent of
such person". It must be the claimant's property. Negligence is not enough: the government must know of the harm
(*City of Dallas v. Jennings*, 142 S.W.3d 310, 314 (Tex. 2004); *City of San
Antonio v. Pollock*, 284 S.W.3d 809 (Tex. 2009)). A contract dispute is not a
taking (*State v. Holland*, 221 S.W.3d 639 (Tex. 2007)); community damage is not
compensable (*Felts v. Harris County*, 915 S.W.2d 482 (Tex. 1996)). The same
words governed before 2009. The knowledge test is today's and is not dated:
*State v. Hale* (Tex. 1941) asked only whether intentional public work
proximately caused the harm. -/
def compensableHarm (h : Harm) : Bool :=
  h.claimantsPropertyHarmed && h.taker != .privateParty &&
    (h.knewActWasCausingHarm || h.knewDamageSubstantiallyCertain) &&
    h.forPublicUse && !h.ownerConsented && !h.actedUnderContract && !h.sharedByCommunity

/-- A land-use regulation challenged as a taking. -/
structure Regulation where
  physicalOccupation : Bool
  /-- It leaves the property no economically viable use. -/
  deniesAllViableUse : Bool
  /-- The court's finding on whether it advances a legitimate state interest. -/
  substantiallyAdvances : Bool

/-- A physical occupation, a denial of all economically viable use, or (as
*Sheffield Development Co. v. City of Glenn Heights*, 140 S.W.3d 660 (Tex. 2004),
states the test) a failure to advance a legitimate interest is a taking.
Otherwise the court weighs economic impact, investment-backed expectations and
the character of the action: `none`. -/
def regulatoryTaking (r : Regulation) : Option Bool :=
  if r.physicalOccupation || r.deniesAllViableUse || !r.substantiallyAdvances then some true
  else none

/-- A condemnation, as to what it is for. -/
structure Condemnation where
  taker : Taker
  /-- "the ownership, use, and enjoyment of the property, notwithstanding an incidental use" -/
  forOwnershipUseEnjoyment : Bool
  /-- "the elimination of urban blight on a particular parcel of property" -/
  blightOnParticularParcel : Bool := false
  transferToPrivateEntity : Bool := false
  /-- The primary purpose is economic development or more tax revenue. -/
  primarilyDevelopmentOrRevenue : Bool := false

/-- § 17(a)(1)-(2), (b). Before 3 November 2009 the text named no uses and the
courts judged public use case by case: `none`. They did read the section to
forbid a taking for one owner's private use (*Maher v. Lasater*, Tex. 1962); no
field states that case, so it too is `none`. -/
def publicUseAllowed (on : Day) (c : Condemnation) : Option Bool :=
  if on < date 2009 11 3 then none
  else some (!(c.transferToPrivateEntity && c.primarilyDevelopmentOrRevenue) &&
    ((c.forOwnershipUseEnjoyment && c.taker != .privateParty) || c.blightOnParticularParcel))

/-- § 17(c): from 2010, a law granting eminent domain needs "a two-thirds vote of
all the members elected to each house". -/
def domainGrantVoteSuffices (enacted : Day)
    (houseYes houseMembers senateYes senateMembers : Nat) : Bool :=
  if enacted < date 2010 1 1 then true
  else 2 * houseMembers ≤ 3 * houseYes && 2 * senateMembers ≤ 3 * senateYes

/-- § 17(d), before 2009 the second clause of the section: "except for the use of
the State, compensation ... shall be first made, or secured by a deposit of
money". May the taker have the property now? -/
def mayTakePossession (forUseOfState consent paid deposited : Bool) : Bool :=
  consent || forUseOfState || paid || deposited

/-- § 17(d): "no irrevocable or uncontrollable grant of special privileges or
immunities shall be made". A franchise stays subject to the Legislature's control. -/
def privilegeGrantValid (irrevocableOrUncontrollable : Bool) : Bool := !irrevocableOrUncontrollable

/-! ## Art. II § 1: separation of powers -/

inductive Branch where
  | legislative | executive | judicial
  deriving DecidableEq, Repr

inductive Power where
  | makeLaw | executeLaw | grantClemency | decideCases | construeEnactedLaw
  deriving DecidableEq, Repr

/-- The department a power is "properly attached" to. -/
def Power.home : Power → Branch
  | .makeLaw => .legislative
  | .executeLaw | .grantClemency => .executive
  | .decideCases | .construeEnactedLaw => .judicial

/-- "no person ... of one of these departments, shall exercise any power properly
attached to either of the others, except in the instances herein expressly
permitted." The first of the two ways the section is violated (*Armadillo Bail
Bonds v. State*, 802 S.W.2d 237 (Tex. Crim. App. 1990)). -/
def usurps (actor : Branch) (p : Power) (expresslyPermitted : Bool) : Bool :=
  actor != p.home && !expresslyPermitted

/-- Measures courts have ruled on; the second way (undue interference) is decided
measure by measure. -/
inductive Measure where
  /-- A statute letting the convicting court reduce a final sentence. -/
  | resentencingAfterFinalJudgment
  /-- The Speedy Trial Act: dismissal unless the State is ready by a set day. -/
  | statutoryDeadlineForStateReadiness
  /-- No final judgment on a forfeited bail bond until months have passed. -/
  | waitingPeriodBeforeBondJudgment
  /-- Mandatory exoneration or remittitur for a surety (arts. 22.13(a)(5), 22.16(a)). -/
  | mandatorySuretyRemittitur
  /-- A mandatory continuance for a lawyer serving in the Legislature. -/
  | legislativeContinuance
  /-- Adding juvenile-board duties to district judges. -/
  | boardDutiesOnJudges
  /-- A court, with or without a jury, deciding an agency's matter anew.
  `policyMaking`: what the agency did "involves public policy or is policy-making
  in effect", and does not concern only "the parties who are immediately
  affected" (*Scott v. Board of Medical Examiners*, 384 S.W.2d 686 (Tex. 1964)). -/
  | deNovoReviewOfAgencyDecision (policyMaking : Bool)
  /-- One legislature declaring what an earlier session meant. -/
  | legislatureConstruesPastAct
  /-- A court adding words the Legislature did not enact. -/
  | courtSuppliesStatutoryWords
  deriving DecidableEq, Repr

/-- Does the measure violate the separation of powers? In order: *State ex rel.
Smith v. Blackwell* (1973; it invades the clemency power of art. IV § 11);
*Meshell v. State* (1987); *Armadillo* (1990); *Safety National v. State*, 273
S.W.3d 157 (2008); *Government Services Insurance Underwriters v. Jones* (1963);
*Jones v. Alexander* (1933); *Gerst v. Nixon* (1966) and *Scott* (1964): a
court may retry only what is not policy-making, since that power alone is not
"properly attached" to another department; *Rowan Oil Co. v. Texas
Employment Commission* (1953); *City of Rockwall v. Hughes* (2008). -/
def measureViolates : Measure → Bool
  | .resentencingAfterFinalJudgment => true
  | .statutoryDeadlineForStateReadiness => true
  | .waitingPeriodBeforeBondJudgment => true
  | .mandatorySuretyRemittitur => false
  | .legislativeContinuance => false
  | .boardDutiesOnJudges => false
  | .deNovoReviewOfAgencyDecision policyMaking => policyMaking
  | .legislatureConstruesPastAct => true
  | .courtSuppliesStatutoryWords => true

/-! ## Art. III § 1: delegating legislative power to a private entity -/

/-- "The Legislative power of this State shall be vested in a Senate and House of
Representatives". A private entity is not "of one of these departments", so the
source is this section and not art. II § 1 (*Proctor v. Andrews*, 972 S.W.2d 729
(Tex. 1998)). These are the eight questions of *Texas Boll Weevil Eradication
Foundation v. Lewellen*, 952 S.W.2d 454, 472 (Tex. 1997). Each field is `true` when it favours the delegation. -/
structure PrivateDelegation where
  meaningfulReview : Bool
  affectedRepresented : Bool
  rulesOnlyNotAppliedToIndividuals : Bool
  noConflictingPersonalInterest : Bool
  noCriminalSanctions : Bool
  narrow : Bool
  delegateQualified : Bool
  sufficientStandards : Bool

def PrivateDelegation.favoring (d : PrivateDelegation) : Nat :=
  [d.meaningfulReview, d.affectedRepresented, d.rulesOnlyNotAppliedToIndividuals,
   d.noConflictingPersonalInterest, d.noCriminalSanctions, d.narrow, d.delegateQualified,
   d.sufficientStandards].count true

/-- "All eight factors must be considered, and no one factor is necessarily
determinative": only unanimous answers are computed. -/
def privateDelegationUpheld (d : PrivateDelegation) : Option Bool :=
  if d.favoring = 8 then some true else if d.favoring = 0 then some false else none

/-! ## Art. V § 6: the courts of appeals -/

inductive CaseKind where
  | civil | criminal
  deriving DecidableEq, Repr

/-- An appeal offered to a court of appeals. -/
structure Appeal where
  kind : CaseKind
  /-- A district or county court has original or appellate jurisdiction of the case. -/
  trialCourtsHaveJurisdiction : Bool
  /-- A statute or the constitution closes this route ("under such restrictions
  and regulations as may be prescribed by law"), as for death sentences. -/
  restrictedByLaw : Bool := false

/-- § 6(a). The Courts of Civil Appeals heard "all civil cases"; criminal
jurisdiction came on 1 September 1981. `none` before the 1891 amendment, when
the courts had a different shape. -/
def coaHasJurisdiction (on : Day) (a : Appeal) : Option Bool :=
  if on < date 1891 8 11 then none
  else some (a.trialCourtsHaveJurisdiction && !a.restrictedByLaw &&
    (a.kind == .civil || date 1981 9 1 ≤ on))

/-- What a higher court is asked to look at. -/
inductive ReviewQuestion where
  /-- Whether a finding is against the great weight of the evidence. -/
  | factualSufficiency
  /-- Whether there is any, or legally enough, evidence: a question of law. -/
  | legalSufficiency
  /-- Whether the court of appeals applied the correct standard. -/
  | standardApplied
  deriving DecidableEq, Repr

/-- "the decision of said courts shall be conclusive on all questions of fact".
May the Supreme Court or Court of Criminal Appeals review it? (*Barker v.
Coastal Builders*, 153 Tex. 540 (1954); *Hill v. State* (Tex. Crim. App. 1986);
*Grotti v. State*, 273 S.W.3d 273 (Tex. Crim. App. 2008).) -/
def higherCourtMayReview : ReviewQuestion → Bool
  | .factualSufficiency => false
  | .legalSufficiency => true
  | .standardApplied => true

/-- "The concurrence of a majority of the judges sitting in a section is
necessary to decide a case." -/
def sectionDecides (sitting concurring : Nat) : Bool := sitting < 2 * concurring

/-! ## Art. XI § 5: home rule cities -/

structure City where
  inhabitants : Nat
  /-- It adopted or amended a charter under this section when larger. -/
  charteredUnderSection : Bool := false

/-- "Cities having more than five thousand (5000) inhabitants may, by a majority
vote ... at an election held for that purpose, adopt" charters. The population
is taken when the city asserts the right (*Town of Freeport v. Sellers* (1945)).
Before November 1912 charters were granted by special act. -/
def mayAdoptCharter (on : Day) (c : City) (votesFor votesAgainst : Nat) : Bool :=
  date 1912 11 5 ≤ on && 5000 < c.inhabitants && votesAgainst < votesFor

/-- Has two years passed since the last change? "no city charter shall be
altered, amended or repealed oftener than every two years". **A choice**, here
and for the home equity year (`withinAYearOfLast`): years are Core's `plusYears`,
so a year from 29 February ends on 28 February. The Code Construction Act does
not reach the Constitution; `CN.TaxSaleRedemption` makes the same choice for
art. VIII § 13. -/
def twoYearsSince (last now : Day) : Bool := plusYears last 2 ≤ now

/-- From November 1991 a city that fell to 5,000 or fewer may still amend. -/
def mayAmendCharter (on : Day) (c : City) (votesFor votesAgainst : Nat)
    (lastChange : Option Day) : Bool :=
  date 1912 11 5 ≤ on &&
    (5000 < c.inhabitants || (date 1991 11 5 ≤ on && c.charteredUnderSection)) &&
    votesAgainst < votesFor &&
    (match lastChange with | none => true | some l => twoYearsSince l on)

/-- A charter provision or ordinance against a state law. -/
structure Ordinance where
  conflictsWithConstitution : Bool := false
  /-- The statute says in terms that cities may not regulate this. -/
  expresslyPreempted : Bool := false
  /-- No one can obey both the ordinance and the statute. -/
  cannotObeyBoth : Bool := false
  /-- A statute covers the same subject. Changes nothing by itself. -/
  statuteOnSameSubject : Bool := false
  /-- It allows what a general law forbids, in terms or by unmistakably clear
  implication, so that the two cannot be harmonized, though one could obey both
  by not using the permission: licensing a district for what the Penal Code bans
  (*Brown Cracker v. City of Dallas*, Tex. 1911), or adding judges where the
  statute provides for one (*French v. State*, Tex. Crim. App. 1977). -/
  authorizesWhatLawForbids : Bool := false

/-- "no charter or any ordinance ... shall contain any provision inconsistent
with the Constitution of the State, or of the general laws". The Legislature
preempts only "with unmistakable clarity", which may be in express words or by
implication (*LCRA v. City of San Marcos*, 523 S.W.2d 641 (Tex. 1975)); laws
that can be harmonized both stand (*Dallas Merchant's & Concessionaire's Ass'n
v. City of Dallas*, 852 S.W.2d 489, 490-91 (Tex. 1993)). A home rule city needs
no statute granting the power. -/
def ordinanceValid (o : Ordinance) : Bool :=
  !o.conflictsWithConstitution && !o.expresslyPreempted && !o.cannotObeyBoth &&
    !o.authorizesWhatLawForbids

/-- "no tax for any purpose shall ever be lawful for any one year, which shall
exceed two and one-half per cent. of the taxable property". -/
def taxWithinCap (yearsTax taxableProperty : Cents) : Bool := yearsTax * 1000 ≤ taxableProperty * 25

/-- An obligation a city or county takes on. -/
structure Obligation where
  principal : Cents
  /-- To be paid out of current revenues of the year or a fund then in hand. -/
  payableFromCurrentRevenue : Bool := false
  /-- Provision made, at the same time, to collect the interest yearly. -/
  interestProvided : Bool := false
  /-- The yearly sinking fund provided at that time. -/
  yearlySinkingFund : Cents := 0
  /-- An interlocal contract a general law excuses from these requirements. -/
  interlocalUnderGeneralLaw : Bool := false
  /-- Owed only out of a fund to be collected, such as delinquent taxes: nothing
  is owed if nothing is collected. -/
  payableOnlyFromCollections : Bool := false

/-- "no debt shall ever be created by any city, unless at the same time provision
be made to assess and collect annually a sufficient sum to pay the interest
thereon and creating a sinking fund of at least two per cent. thereon" (art. XI
§ 5); § 7 says the same of "any city or county". An obligation payable from
current revenue is not a "debt" (*T. & N.O. R.R. v. Galveston County*, 141 Tex.
34 (1943), the county rule), nor is one payable only if and when the money is
collected (*Commissioners' Court of Madison County v. Wallace*, Tex. 1929).
Subsection (b) of each section, 2011. -/
def obligationValid (on : Day) (o : Obligation) : Bool :=
  o.payableFromCurrentRevenue || o.payableOnlyFromCollections ||
    (o.interestProvided && o.principal ≤ 50 * o.yearlySinkingFund) ||
    (date 2011 11 8 ≤ on && o.interlocalUnderGeneralLaw)

/-! ## Art. XVI § 50: the homestead -/

/-- The kind of debt for which a sale or lien is claimed. -/
inductive DebtKind where
  | purchaseMoney | taxes | owelty | refinanceOfLien | improvements
  | homeEquity | reverseMortgage | manufacturedHomeConversion
  /-- A paving or street assessment: not "taxes" (*City of Wichita Falls v.
  Williams*, 119 Tex. 163 (1930)). -/
  | specialAssessment
  | judgment
  /-- Anything else, such as a divorce lien to even out the estate (*Heggen v.
  Pemelton*, 836 S.W.2d 145 (Tex. 1992)). -/
  | other
  deriving DecidableEq, Repr

/-- The day the constitution began to except the debt, if it does. The first
three were in the Constitution of 1869, art. XII § 15, before § 50 (1876): the
homestead "shall not be subject to forced sale for debts, except they be for the
purchase thereof, for the taxes assessed thereon, or for labor and materials
expended thereon". The day is that of the ratification election. Earlier
constitutions are not modelled. -/
def exceptedSince : DebtKind → Option Day
  | .purchaseMoney | .taxes | .improvements => some (date 1869 11 30)
  | .owelty | .refinanceOfLien => some (date 1995 11 7)
  | .homeEquity | .reverseMortgage => some (date 1998 1 1)
  | .manufacturedHomeConversion => some (date 2001 11 6)
  | .specialAssessment | .judgment | .other => none

def excepted (on : Day) (k : DebtKind) : Bool :=
  match exceptedSince k with
  | none => false
  | some s => s ≤ on

/-- "The homestead of a family, or of a single adult person": the single adult
was added in 1973. -/
def claimantProtected (on : Day) (family singleAdult : Bool) : Bool :=
  family || (singleAdult && date 1973 11 6 ≤ on)

/-- § 50(a), (c): may the homestead be sold, or a lien on it stand, for this
debt? The lien must also meet the conditions for its kind (below). `on` is the
day the lien was made. -/
def debtMaySecureHomestead (on : Day) (family singleAdult : Bool) (k : DebtKind) : Bool :=
  !claimantProtected on family singleAdult || excepted on k

/-- Work and material on the homestead, § 50(a)(5). -/
structure Improvement where
  newConstruction : Bool
  writtenContract : Bool
  familyHomestead : Bool
  bothSpousesConsented : Bool := false
  /-- Days from the written application for credit to signing the contract. -/
  daysAfterApplication : Nat := 0
  /-- Immediate repairs for health or safety, acknowledged in writing. -/
  emergencyAcknowledged : Bool := false
  threeDayRescissionClause : Bool := false
  /-- Signed at a lender's, attorney's or title company's office. -/
  signedAtPermittedOffice : Bool := false

/-- Under the 1869 words ("labor and materials expended thereon") no writing was
asked, and the husband alone still could not charge the family homestead
(*Gaylord v. Loughridge*, Tex. 1879). From 18 April 1876 the words asked for a
written contract and the spouse's consent. From 1998, new construction needs the
writing; repair and renovation also need (a)(5)(A)-(D). Days before the 1869
Constitution are not modelled. -/
def improvementLienValid (on : Day) (i : Improvement) : Bool :=
  let consent := !i.familyHomestead || i.bothSpousesConsented
  if on < date 1876 4 18 then consent
  else i.writtenContract &&
    if on < date 1998 1 1 then consent
    else i.newConstruction ||
      (consent &&
        (i.emergencyAcknowledged || (5 ≤ i.daysAfterApplication && i.threeDayRescissionClause)) &&
        i.signedAtPermittedOffice)

/-- A home-equity extension of credit, § 50(a)(6). The defaults are a loan that
complies, so a case states only what differed. -/
structure HomeEquityLoan where
  closed : Day
  principal : Cents
  /-- Other debt already validly secured by the homestead. -/
  otherDebt : Cents := 0
  fairMarketValue : Cents
  /-- Fees to originate, record, insure or service, other than those below. -/
  fees : Cents := 0
  /-- Appraisal, survey, title premium and title examination. -/
  thirdPartyFees : Cents := 0
  writtenConsentOfOwnersAndSpouses : Bool := true
  personalRecourse : Bool := false
  obtainedByActualFraud : Bool := false
  foreclosureOnlyByCourtOrder : Bool := true
  prepaymentPenalty : Bool := false
  otherCollateral : Bool := false
  agriculturalDesignation : Bool := false
  usedForMilk : Bool := false
  anotherHomeEquityLoanOutstanding : Bool := false
  /-- Days from the later of the application and the notice to closing. -/
  daysAfterApplicationAndNotice : Nat := 12
  previousHomeEquityClosing : Option Day := none
  closedAtPermittedOffice : Bool := true
  authorizedLender : Bool := true
  blanksLeftInInstrument : Bool := false
  valueAcknowledgedInWriting : Bool := true

/-- The paragraph of § 50(a)(6) a loan fails. -/
inductive Defect where
  | consent | loanToValue | recourse | noCourtOrder | feeCap | prepaymentPenalty
  | otherCollateral | agricultural | secondLoan | tooSoonAfterApplication
  | withinAYear | wrongOffice | lender | blanks | noValueAcknowledgment
  deriving DecidableEq, Repr

/-- (a)(6)(E): 3 percent of principal for loans from 1998 through 2017, 2 percent
from 2018. No home-equity loan could be made before 1998. -/
def feeCapPercent (on : Day) : Option Nat :=
  if on < date 1998 1 1 then none
  else if on < date 2018 1 1 then some 3
  else some 2

/-- The fees counted against the cap: the four third-party fees are left out only
under the text in force from 2018. -/
def countedFees (l : HomeEquityLoan) : Cents :=
  if l.closed < date 2018 1 1 then l.fees + l.thirdPartyFees else l.fees

def overFeeCap (l : HomeEquityLoan) : Bool :=
  match feeCapPercent l.closed with
  | none => false
  | some p => p * l.principal < 100 * countedFees l

def withinAYearOfLast (l : HomeEquityLoan) : Bool :=
  match l.previousHomeEquityClosing with
  | none => false
  | some p => l.closed < plusYears p 1

/-- Every condition the loan fails, as the text stood when it closed. The ban on
agricultural homesteads, (a)(6)(I), was repealed for loans from 2018. -/
def defects (l : HomeEquityLoan) : List Defect :=
  [(!l.writtenConsentOfOwnersAndSpouses, Defect.consent),
   (80 * l.fairMarketValue < 100 * (l.principal + l.otherDebt), .loanToValue),
   (l.personalRecourse && !l.obtainedByActualFraud, .recourse),
   (!l.foreclosureOnlyByCourtOrder, .noCourtOrder),
   (overFeeCap l, .feeCap),
   (l.prepaymentPenalty, .prepaymentPenalty),
   (l.otherCollateral, .otherCollateral),
   (decide (l.closed < date 2018 1 1) && l.agriculturalDesignation && !l.usedForMilk, .agricultural),
   (l.anotherHomeEquityLoanOutstanding, .secondLoan),
   (decide (l.daysAfterApplicationAndNotice < 12), .tooSoonAfterApplication),
   (withinAYearOfLast l, .withinAYear),
   (!l.closedAtPermittedOffice, .wrongOffice),
   (!l.authorizedLender, .lender),
   (l.blanksLeftInInstrument, .blanks),
   (!l.valueAcknowledgedInWriting, .noValueAcknowledgment)]
  |>.filterMap fun (failed, d) => if failed then some d else none

/-- § 50(c): a noncompliant home-equity lien is invalid until cured, however long
ago it was made (*Wood v. HSBC Bank*, 505 S.W.3d 542 (Tex. 2016)); a timely cure
validates it (*Doody v. Ameriquest*, 49 S.W.3d 342 (Tex. 2001)). -/
def homeEquityLienValid (l : HomeEquityLoan) (cured : Bool) : Bool :=
  date 1998 1 1 ≤ l.closed && ((defects l).isEmpty || cured)

/-- No limitations period cuts off an owner's suit to quiet title against an
invalid lien (*Wood*). -/
def quietTitleTimeBarred (l : HomeEquityLoan) (cured periodRun : Bool) : Bool :=
  periodRun && homeEquityLienValid l cured

/-- A home-equity lender whose lien fails is still subrogated to the valid liens
its money paid off (*LaSalle Bank v. White*, 246 S.W.3d 616 (Tex. 2007)). -/
def recoverableBySubrogation (paidToValidPriorLiens : Cents) : Cents := paidToValidPriorLiens

/-- A lender's failure and what it did after the borrower's notice. -/
structure Failure where
  noticeGiven : Day
  /-- The term broken is one § 50(a)(6) requires, not merely one the parties agreed. -/
  breaksConstitutionalTerm : Bool
  daysSinceNotice : Nat
  /-- Days from the notice to the correction, if corrected. -/
  correctedAfterDays : Option Nat := none

/-- (a)(6)(Q)(x): principal and interest are forfeit if the lender fails to
correct by the 60th day after notice. Only for a constitutionally required term
(*Staub v. BBVA USA* (Tex. 2026)), and only as a term of the loan, not a claim of
its own (*Garofolo v. Ocwen*, 497 S.W.3d 474 (Tex. 2016)). The 60-day text is
from 2003; earlier words are not modelled. -/
def forfeits (f : Failure) : Option Bool :=
  if f.noticeGiven < date 2003 9 13 then none
  else some (f.breaksConstitutionalTerm &&
    match f.correctedAfterDays with
    | none => 60 < f.daysSinceNotice
    | some n => 60 < n)

/-- Does an owner's statement that the property is not the homestead defeat the
protection? From 1998, § 50(d): a lender without actual knowledge may rely on an
affidavit designating other property. Before, not against property in actual use
as the home (*Lincoln v. Bennett*, 138 Tex. 56 (1941)). -/
def disclaimerBinds (on : Day) (inActualUse designatesOtherProperty lenderKnew : Bool) : Bool :=
  if date 1998 1 1 ≤ on then designatesOtherProperty && !lenderKnew
  else !inActualUse && !lenderKnew

/-! ## Examples -/

/-- A sponge found after the two years ran, suit filed in a time found reasonable. -/
example : limitationsBars
    { source := .commonLaw, deadline := date 1997 12 1, filed := date 2005 8 1,
      discoverable := date 2005 5 1, delayReasonable := some true } = some false := by decide

/-- The same suit against a ten-year repose period. -/
example : limitationsBars
    { source := .commonLaw, deadline := date 2005 12 1, filed := date 2006 8 1,
      discoverable := date 2006 5 1, repose := true } = some true := by decide

/-- *LeCroy*: $40 of the fee to general revenue. -/
example : filingFeeViolates 40_00 = true := by decide

/-- *Torres*: notice after more than five months, 90 days allowed. -/
example : noticeBars { daysAllowed := 90, daysTaken := 171, thoughtTrivial := true } = true := by
  decide

/-- *Waco*: the same lateness does not bar a claim under § 17. -/
example : noticeBars { daysAllowed := 30, daysTaken := 31, takingClaim := true } = false := by
  decide

/-- *Gaylord*'s day: the 1869 words excepted purchase money. -/
example : debtMaySecureHomestead (date 1872 8 30) true false .purchaseMoney = true := by decide

/-- A negligent fire is not a taking. -/
example : compensableHarm { taker := .politicalSubdivision, forPublicUse := false } = false := by
  decide

/-- Before 1981 a court of appeals heard no criminal case. -/
example :
    coaHasJurisdiction (date 1981 8 31) { kind := .criminal, trialCourtsHaveJurisdiction := true }
      = some false ∧
    coaHasJurisdiction (date 1981 9 1) { kind := .criminal, trialCourtsHaveJurisdiction := true }
      = some true := by decide

/-- A town that fell to 3,000 may amend after 1991, not before. -/
example :
    mayAmendCharter (date 1990 5 1) { inhabitants := 3000, charteredUnderSection := true }
      10 5 none = false ∧
    mayAmendCharter (date 1992 5 1) { inhabitants := 3000, charteredUnderSection := true }
      10 5 none = true := by decide

/-- A street assessment cannot reach the homestead; an ad valorem tax can. -/
example : debtMaySecureHomestead (date 1930 1 1) true false .specialAssessment = false ∧
    debtMaySecureHomestead (date 1930 1 1) true false .taxes = true := by decide

/-- *LaSalle*: $260,000 on agricultural homestead land. -/
example : defects
    { closed := date 2001 6 1, principal := 260_000_00, fairMarketValue := 400_000_00,
      agriculturalDesignation := true } = [.agricultural] := by decide

/-- Fees of 2.5 percent: within the cap in 2017, over it in 2018. -/
example :
    defects
      { closed := date 2017 12 31, principal := 100_000_00, fairMarketValue := 200_000_00,
        fees := 2_500_00 } = [] ∧
    defects
      { closed := date 2018 1 1, principal := 100_000_00, fairMarketValue := 200_000_00,
        fees := 2_500_00 } = [.feeCap] := by decide

/-! ## Theorems -/

/-- The list of debts that reach the homestead has only grown. -/
theorem excepted_mono (a b : Day) (k : DebtKind) (h : a ≤ b) (ha : excepted a k = true) :
    excepted b k = true := by
  unfold excepted at *
  cases hk : exceptedSince k with
  | none => rw [hk] at ha; exact absurd ha (by simp)
  | some s =>
    rw [hk] at ha
    have h1 : s.n ≤ a.n := of_decide_eq_true ha
    have h2 : a.n ≤ b.n := h
    exact decide_eq_true (Nat.le_trans h1 h2)

/-- Open courts gives nothing to a claim that is not from the common law. -/
theorem no_open_courts_for_statutory_claims (abolishes substitute : Bool) :
    abrogationViolates .statute abolishes substitute = some false := rfl

/-- Consent ends a takings claim, whatever else is true. -/
theorem consent_defeats_taking (h : Harm) (c : h.ownerConsented = true) :
    compensableHarm h = false := by
  simp [compensableHarm, c]

/-- A judge may always decide where the evidence raises no fact question. -/
theorem no_conflict_no_jury (p : Proceeding) (d : Bool) : judgeMayDecideFact p d false = true := by
  simp [judgeMayDecideFact]

/-- Keeping to one's own department is never usurpation. -/
theorem own_power_is_not_usurped (p : Power) (e : Bool) : usurps p.home p e = false := by
  cases p <;> cases e <;> rfl

/-! ## Questions for case law -/

namespace CaseLaw

/-- `regulatoryTaking` keeps the "substantially advance" test. -/
def substantiallyAdvanceSurvives : OpenQuestion where
  sections := [(.CN, "1.17")]
  question := "After Lingle v. Chevron (2005) dropped the 'substantially advances' test from \
    the Fifth Amendment, is a regulation that fails it still a taking under art. I § 17?"
  assumed := "Yes, as Sheffield (2004) stated the Texas test (`regulatoryTaking`)."

theorem substantiallyAdvanceSurvives_settled : Settled substantiallyAdvanceSurvives := sorry

end CaseLaw

end TxLaw.Rules.CN.BillOfRightsAndProperty
