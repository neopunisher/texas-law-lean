import TxLaw.Rules.Core
import TxLaw.Rules.CP.CommonClaims
import TxLaw.Rules.CP.ProportionateResponsibility

/-!
# Civil Practice and Remedies Code: judicial notice of fees, medical expenses paid or incurred, ADR definitions and third-party standards

§§ 38.004, 41.0105, 154.001 and 154.053, from the official text as downloaded
(current through 2025). A reading aid, not legal advice.

**Modelled.**
* § 38.004 (§ 1): what a court may notice without further evidence, and in which
  proceedings; with the § 38.003 presumption (claims of a type described in
  § 38.001 only) and the insurer exception of § 38.006.
* § 41.0105 (§ 2): the limit on recovery of medical or health care expenses
  incurred; the actions outside chapter 41 (§ 41.002(d), Bus. & Com. Code
  § 17.50(g)); its order against the comparative-responsibility reduction of
  §§ 33.001 and 33.012(a); whether the billed figure may be put in evidence.
* § 154.001 (§ 3): "court" and "dispute resolution organization".
* § 154.053 (§ 4): (a) encouraging and assisting without coercion; (b) and (c)
  confidentiality; (d) the abuse-reporting chapters every participant is under.

**Dates.**
* § 41.0105 was added by Acts 2003, ch. 204, § 13.08, effective September 1,
  2003. The act is not on disk. Its § 23.02(d), quoted in footnote 4 of
  *Gonzalez v. Reliant Energy* (Tex. 2005) (see `HealthCareExpertsAndDeadlines`),
  applies the act "only to an action filed on or after the effective date",
  except as a section or article provides otherwise. That default is applied.
* The business court was added to § 154.001(1) by H.B. 40 (2025), effective
  September 1, 2025, for civil actions commenced on or after September 1, 2024
  (§ 72).

**Not modelled.**
* The rest of chapter 38: who may be made to pay, presentment and tender, and
  what proof supports the amount of a fee (`CommonClaims`, §§ 38.001–38.002).
  Whether a noticed usual fee is by itself legally sufficient evidence of an
  amount, after the proof that `CommonClaims.feeProofSufficient` asks for, is not
  computed.
* How reasonableness and necessity of a charge are proved (§ 18.001, see
  `ExpenseAffidavitDeadlines`); who bears the burden of showing what was paid or
  owed; the collateral source rule beyond the billed figure; liens and
  reimbursement rights of insurers; lower caps in other law (§ 41.002(b)); the
  health care liability damages caps of chapter 74.
* The settlement reductions of § 33.012(b)–(c). They come off the damages on a
  cause of action as a whole, and no share of a settlement is assigned here to a
  medical item, so `medicalRecovery` is not the final figure for a claimant who
  has settled with anyone.
* Referral and objection (§§ 154.021–154.022, see
  `ArbitrationAppealsAndMediation`); the procedures of §§ 154.023–154.028;
  appointment, qualifications, fees and immunity (§§ 154.051, 154.052, 154.054,
  154.055); settlement agreements (§ 154.071); the separate confidentiality rule
  of § 154.073, with its exceptions for independently discoverable material and
  in camera review.
* What conduct is coercion, what information was given in confidence, and when
  Family Code ch. 261 or Human Resources Code ch. 48 requires a report. These are
  findings.
-/

namespace TxLaw.Rules.CP.MedicalExpensesAttorneyFeesAndADR

open TxLaw.Rules
open TxLaw.Rules.CP.CommonClaims (ClaimKind)

/-! ## 1. § 38.004: judicial notice -/

/-- The proceeding in which the fee question comes up. -/
inductive Setting where
  /-- (1): "a proceeding before the court", with no jury. -/
  | beforeCourt
  /-- (2): "a jury case", with the two things it asks about the amount of fees:
  is it submitted to the court, and is that by agreement? -/
  | juryCase (amountSubmittedToCourt byAgreement : Bool)
  deriving DecidableEq, Repr

/-- § 38.004(1): "a proceeding before the court". A choice: a jury case is not
one, so that (2)'s call for agreement is not idle
(`CaseLaw.courtHearingInJuryCase`). -/
def s38004_1 : Setting → Bool
  | .beforeCourt => true
  | .juryCase _ _ => false

/-- § 38.004(2): "a jury case in which the amount of attorney's fees is submitted
to the court by agreement". -/
def s38004_2 : Setting → Bool
  | .juryCase toCourt agreed => toCourt && agreed
  | .beforeCourt => false

/-- What a court is asked to notice. -/
inductive Matter where
  /-- "the usual and customary attorney's fees". -/
  | usualAndCustomaryFees
  /-- "the contents of the case file". -/
  | contentsOfCaseFile
  /-- Anything else, such as that the fee claimed is reasonable, or that fees
  were segregated. -/
  | other
  deriving DecidableEq, Repr

def matterListed : Matter → Bool
  | .usualAndCustomaryFees | .contentsOfCaseFile => true
  | .other => false

structure NoticeRequest where
  setting : Setting
  matter : Matter
  /-- § 38.006: "a contract issued by an insurer that is subject to" the listed
  Insurance Code provisions. -/
  insurerContract : Bool := false
  /-- The insurer is liable to this claimant for fees under another statutory
  scheme. -/
  insuranceStatuteGivesFees : Bool := false
  deriving DecidableEq, Repr

/-- § 38.006: "This chapter does not apply to a contract issued by an insurer
that is subject to" the listed provisions. The words alone have no further
condition; as `CommonClaims.insurerException` does, following *Grapevine
Excavation v. Maryland Lloyds* (Tex. 2000), the exception is applied only when
another statute gives fees. -/
def s38006Excludes (r : NoticeRequest) : Bool :=
  r.insurerContract && r.insuranceStatuteGivesFees

/-- § 38.004: "The court may take judicial notice of the usual and customary
attorney's fees and of the contents of the case file without receiving further
evidence in: (1) a proceeding before the court; or (2) a jury case in which the
amount of attorney's fees is submitted to the court by agreement." A permission,
not a duty. -/
def mayNotice (r : NoticeRequest) : Bool :=
  !s38006Excludes r && matterListed r.matter && (s38004_1 r.setting || s38004_2 r.setting)

/-- § 38.003: "It is presumed that the usual and customary attorney's fees for a
claim of the type described in Section 38.001 are reasonable. The presumption may
be rebutted." `ClaimKind.other` is a claim not listed in § 38.001. -/
def usualFeePresumedReasonable (claim : ClaimKind) (rebutted : Bool) : Bool :=
  claim != .other && !rebutted

/-- A noticed usual and customary fee that also carries the presumption of
reasonableness: §§ 38.004 and 38.003 together. -/
def noticedFeePresumedReasonable (r : NoticeRequest) (claim : ClaimKind) (rebutted : Bool) : Bool :=
  mayNotice r && r.matter == .usualAndCustomaryFees && usualFeePresumedReasonable claim rebutted

def benchFees : NoticeRequest := { setting := .beforeCourt, matter := .usualAndCustomaryFees }

#guard mayNotice benchFees
#guard mayNotice { benchFees with matter := .contentsOfCaseFile }
#guard mayNotice { benchFees with setting := .juryCase true true }
#guard !mayNotice { benchFees with setting := .juryCase true false }
#guard !mayNotice { benchFees with setting := .juryCase false true }
#guard !mayNotice { benchFees with matter := .other }
#guard !mayNotice { benchFees with insurerContract := true, insuranceStatuteGivesFees := true }
#guard s38004_1 .beforeCourt && !s38004_2 .beforeCourt
#guard s38004_2 (.juryCase true true) && !s38004_1 (.juryCase true true)
#guard noticedFeePresumedReasonable benchFees .contract false
#guard !noticedFeePresumedReasonable benchFees .contract true
#guard !noticedFeePresumedReasonable benchFees .other false

/-! ## 2. § 41.0105: medical or health care expenses -/

/-- The actions § 41.002 sorts. (a): the chapter "applies to any action in which
a claimant seeks damages relating to a cause of action"; (d) takes four kinds
out. -/
inductive ActionKind where
  /-- (d)(1): "Section 15.21, Business & Commerce Code". -/
  | antitrust1521
  /-- (d)(2): "an action brought under the Deceptive Trade Practices-Consumer
  Protection Act". -/
  | dtpa
  /-- (d)(3): "an action brought under Chapter 36, Human Resources Code". -/
  | humanResourcesCh36
  /-- (d)(4): "an action brought under Chapter 21, Insurance Code", which by
  Gov't Code § 311.027 takes in its revisions, such as Chapter 541. -/
  | insuranceCh21
  /-- Any other action for damages, such as one for negligence. -/
  | other
  deriving DecidableEq, Repr

/-- § 41.002(a) and (d). The DTPA is out "except as specifically provided in
Section 17.50 of that Act", and § 17.50(g) provides that chapter 41 "does not
apply to a cause of action brought under this subchapter". -/
def chapter41Applies : ActionKind → Bool
  | .other => true
  | .antitrust1521 | .dtpa | .humanResourcesCh36 | .insuranceCh21 => false

/-- One medical or health care expense, as amounts. § 41.001(1) makes the injured
person a "claimant" too, so a payment by or for the injured person counts. -/
structure MedicalExpense where
  /-- What the provider billed. -/
  billed : Cents
  /-- "actually paid ... by" the claimant. -/
  paidByClaimant : Cents := 0
  /-- "actually paid ... on behalf of the claimant", as by an insurer. -/
  paidOnBehalf : Cents := 0
  /-- Not yet paid, and the provider has a legal right to be paid it by or for
  the claimant. -/
  stillOwed : Cents := 0
  deriving DecidableEq, Repr

/-- "the amount actually paid or incurred by or on behalf of the claimant": what
has been paid, and what the provider has a right to be paid. An adjusted or
written-off part of a bill is neither (*Haygood*,
`CaseLaw.writtenOffCharges_ruling`). -/
def paidOrIncurred (e : MedicalExpense) : Cents :=
  e.paidByClaimant + e.paidOnBehalf + e.stillOwed

/-- The part of the bill that was neither paid nor is owed. -/
def writtenOff (e : MedicalExpense) : Cents := e.billed - paidOrIncurred e

/-- Is the expense one already incurred, or one to come? -/
inductive ExpenseTime where
  | past | future
  deriving DecidableEq, Repr

structure MedicalClaim where
  action : ActionKind := .other
  /-- The day the action was filed. -/
  filed : Day
  time : ExpenseTime := .past
  expense : MedicalExpense
  deriving DecidableEq, Repr

/-- Does § 41.0105 limit this item? The action is within chapter 41, was filed on
or after September 1, 2003, and the expense is one "incurred". A choice: a future
expense is not yet "incurred", so the section does not limit it
(`CaseLaw.futureExpenses`). -/
def limitApplies (c : MedicalClaim) : Bool :=
  chapter41Applies c.action && decide (date 2003 9 1 ≤ c.filed) && c.time == .past

/-- § 41.0105: "In addition to any other limitation under law, recovery of
medical or health care expenses incurred is limited to the amount actually paid
or incurred by or on behalf of the claimant." `otherwise` is what would be
recovered after every other limitation. -/
def s41_0105 (c : MedicalClaim) (otherwise : Cents) : Cents :=
  if limitApplies c then min otherwise (paidOrIncurred c.expense) else otherwise

/-- §§ 33.001 and 33.012(a): nothing if the claimant's percentage of
responsibility "is greater than 50 percent", otherwise the damages found less
that percentage. -/
def afterResponsibility (found : Cents) (claimantPct : Nat) : Cents :=
  if 50 < claimantPct then 0 else found - ProportionateResponsibility.pctOf claimantPct found

/-- Recovery for the item: the responsibility reduction first, then the limit of
§ 41.0105 (*Irving Holdings*, `CaseLaw.orderWithResponsibility_ruling`). `found`
is the reasonable expense the factfinder found. No settlement credit is taken
(§ 33.012(b)–(c)).

*Haygood* (2011) disapproved *Irving Holdings* in part: only evidence of
recoverable expenses is admissible, so the factfinder should not receive a figure
above what was paid or is owed. It did not address the order with § 33.012(a). On
a finding within that amount both orders give the same figure, so the order bears
only where a larger finding stands. -/
def medicalRecovery (c : MedicalClaim) (found : Cents) (claimantPct : Nat) : Cents :=
  s41_0105 c (afterResponsibility found claimantPct)

/-- The order *Irving Holdings* rejected: limit first, then reduce. Kept to show
the order matters. -/
def limitThenResponsibility (c : MedicalClaim) (found : Cents) (claimantPct : Nat) : Cents :=
  afterResponsibility (s41_0105 c found) claimantPct

/-- May the billed total be put before the jury as the expense? Where the section
limits recovery, only if no part of it is beyond what was paid or is owed
(*Haygood*, `CaseLaw.billedEvidence_ruling`). The section states no rule of
evidence in its words, and this says nothing about other rules. -/
def billedAmountAdmissible (c : MedicalClaim) : Bool :=
  !limitApplies c || decide (c.expense.billed ≤ paidOrIncurred c.expense)

/-- The figures in *Haygood*: billed $110,069.12, paid $13,257.41, due
$14,482.02, the rest adjusted away. (The filing date is assumed.) -/
def haygood : MedicalClaim :=
  { filed := date 2006 1 1,
    expense := { billed := 110_069_12, paidOnBehalf := 13_257_41, stillOwed := 14_482_02 } }

#guard paidOrIncurred haygood.expense == 27_739_43
#guard writtenOff haygood.expense == 82_329_69
#guard limitApplies haygood
#guard s41_0105 haygood 110_069_12 == 27_739_43
#guard s41_0105 haygood 20_000_00 == 20_000_00
#guard !billedAmountAdmissible haygood
#guard billedAmountAdmissible { haygood with action := .dtpa }
#guard s41_0105 { haygood with action := .dtpa } 110_069_12 == 110_069_12
#guard s41_0105 { haygood with filed := date 2003 8 31 } 110_069_12 == 110_069_12
#guard limitApplies { haygood with filed := date 2003 9 1 }
#guard !limitApplies { haygood with time := .future }
#guard chapter41Applies .other && !chapter41Applies .insuranceCh21

/-- The figures in *Irving Holdings*: $89,000 found, $45,429.95 paid by a
workers' compensation carrier, the claimant 50 percent responsible. (The filing
date is assumed.) After *Haygood* (2011) the jury should not receive the unpaid
part of the $89,000 (`billedAmountAdmissible irving` is false); the example shows
the order where such a finding stands. -/
def irving : MedicalClaim :=
  { filed := date 2006 1 1,
    expense := { billed := 89_000_00, paidOnBehalf := 45_429_95 } }

#guard afterResponsibility 89_000_00 50 == 44_500_00
#guard afterResponsibility 89_000_00 51 == 0
#guard medicalRecovery irving 89_000_00 50 == 44_500_00
-- The opinion gives $22,714.97 for this order; the cent is rounding.
#guard limitThenResponsibility irving 89_000_00 50 == 22_714_98
-- On a finding of no more than what was paid, the order makes no difference.
#guard medicalRecovery irving 45_429_95 50 == limitThenResponsibility irving 45_429_95 50

/-! ## 3. § 154.001: definitions -/

/-- The courts § 154.001(1) names, and any other body. -/
inductive CourtKind where
  | appellate | district | business | constitutionalCounty | statutoryCounty | familyLaw
  | probate | municipal | justiceOfThePeace
  /-- A body the list does not name. -/
  | notListed
  deriving DecidableEq, Repr

/-- § 154.001(1): does the list name this court, for an action commenced on
`commenced`, read on `asOf`? "an appellate court, a district court, the business
court, a constitutional county court, a statutory county court, a family law
court, a probate court, a municipal court, or a justice of the peace court". -/
def namedCourt (commenced asOf : Day) : CourtKind → Bool
  | .business => decide (date 2024 9 1 ≤ commenced) && decide (date 2025 9 1 ≤ asOf)
  | .notListed => false
  | _ => true

/-- "'Court' includes": a named court is one. For any other the definition gives
no answer, since "includes" is a term "of enlargement and not of limitation"
(Gov't Code § 311.005(13)). -/
def isCourt (commenced asOf : Day) (k : CourtKind) : Option Bool :=
  if namedCourt commenced asOf k then some true else none

/-- The kinds of entity § 154.001(2) asks about. -/
inductive EntityKind where
  /-- "private profit ... corporation". -/
  | privateForProfitCorporation
  /-- "private ... nonprofit corporation". -/
  | privateNonprofitCorporation
  | politicalSubdivision
  | publicCorporation
  /-- Anything else, such as an individual or a partnership. -/
  | otherEntity
  deriving DecidableEq, Repr

def listedEntity : EntityKind → Bool
  | .otherEntity => false
  | _ => true

structure Organization where
  /-- One entity, or those that make up "a combination". -/
  members : List EntityKind
  /-- "offers alternative dispute resolution services to the public". -/
  offersServicesToPublic : Bool
  deriving DecidableEq, Repr

/-- § 154.001(2): "a private profit or nonprofit corporation, political
subdivision, or public corporation, or a combination of these, that offers
alternative dispute resolution services to the public."

A choice: "a combination of these" is one made up only of the listed kinds. See
`CaseLaw.mixedCombination`. -/
def isDisputeResolutionOrganization (o : Organization) : Bool :=
  !o.members.isEmpty && o.members.all listedEntity && o.offersServicesToPublic

#guard isCourt (date 2020 1 1) (date 2026 1 1) .justiceOfThePeace == some true
#guard isCourt (date 2024 9 1) (date 2025 9 1) .business == some true
#guard isCourt (date 2024 8 31) (date 2026 1 1) .business == none
#guard isCourt (date 2025 1 1) (date 2025 8 31) .business == none
#guard isCourt (date 2026 1 1) (date 2026 1 1) .notListed == none
#guard isDisputeResolutionOrganization
  { members := [.privateNonprofitCorporation, .politicalSubdivision], offersServicesToPublic := true }
#guard !isDisputeResolutionOrganization
  { members := [.otherEntity], offersServicesToPublic := true }
#guard !isDisputeResolutionOrganization
  { members := [.publicCorporation], offersServicesToPublic := false }
#guard !isDisputeResolutionOrganization { members := [], offersServicesToPublic := true }

/-! ## 4. § 154.053: standards and duties of impartial third parties -/

/-- How the third party came to the dispute. -/
inductive Appointment where
  /-- "appointed to facilitate an alternative dispute resolution procedure under
  this subchapter". -/
  | underThisSubchapter
  /-- Chosen by the parties with no such appointment. -/
  | otherwise
  deriving DecidableEq, Repr

structure Facilitation where
  appointment : Appointment := .underThisSubchapter
  /-- Encouraged the parties in reaching a settlement. -/
  encouraged : Bool
  /-- Assisted them in reaching it. -/
  assisted : Bool
  /-- Compelled or coerced the parties to enter into a settlement agreement. -/
  compelledOrCoerced : Bool
  deriving DecidableEq, Repr

inductive Breach where
  | failedToEncourage | failedToAssist | compelledOrCoerced
  deriving DecidableEq, Repr

/-- (a): "A person appointed to facilitate ... shall encourage and assist the
parties in reaching a settlement of their dispute but may not compel or coerce
the parties to enter into a settlement agreement." The text states no consequence
of a breach. -/
def breachesA (f : Facilitation) : List Breach :=
  match f.appointment with
  | .otherwise => []
  | .underThisSubchapter =>
    (if f.encouraged then [] else [.failedToEncourage]) ++
    (if f.assisted then [] else [.failedToAssist]) ++
    (if f.compelledOrCoerced then [.compelledOrCoerced] else [])

#guard breachesA { encouraged := true, assisted := true, compelledOrCoerced := false } == []
#guard breachesA { encouraged := true, assisted := true, compelledOrCoerced := true }
  == [.compelledOrCoerced]
#guard breachesA { encouraged := false, assisted := false, compelledOrCoerced := false }
  == [.failedToEncourage, .failedToAssist]
#guard breachesA { appointment := .otherwise, encouraged := false, assisted := false,
                   compelledOrCoerced := true } == []

/-- (d): the reporting laws. -/
inductive ReportingLaw where
  /-- "Subchapter B, Chapter 261, Family Code": abuse or neglect of a child. -/
  | familyCode261B
  /-- "Subchapter C, Chapter 48, Human Resources Code": abuse, neglect or
  exploitation of an elderly person or a person with a disability. -/
  | humanResourcesCode48C
  deriving DecidableEq, Repr

inductive Participant where
  | impartialThirdParty | party | counsel | otherParticipant
  deriving DecidableEq, Repr

/-- (d): "Each participant, including the impartial third party, to an
alternative dispute resolution procedure is subject to the requirements of" both.
Each chapter says when a report is due. -/
def s154053_d (_ : Participant) : List ReportingLaw :=
  [.familyCode261B, .humanResourcesCode48C]

/-- To whom. Talk with the third party, or with one's own counsel, is not
modelled. -/
inductive Recipient where
  /-- The other party to the dispute. -/
  | otherParty
  /-- "the appointing court". -/
  | appointingCourt
  /-- Whoever a reporting law says the report goes to. -/
  | reportReceiver
  /-- Anyone else outside the exchange between the parties. -/
  | anyoneElse
  deriving DecidableEq, Repr

/-- A proposed disclosure in a procedure with a third party appointed under the
subchapter. -/
structure Disclosure where
  discloser : Participant
  recipient : Recipient
  /-- "information given in confidence by the other": the recipient is a party
  and the other party gave it in confidence. -/
  givenInConfidenceByOtherParty : Bool := false
  /-- "communications relating to the subject matter of the dispute". -/
  aboutSubjectMatter : Bool := true
  /-- One of the "matters ... during the settlement process". -/
  duringSettlementProcess : Bool := true
  /-- "expressly authorized by the disclosing party". -/
  authorizedByDisclosingParty : Bool := false
  /-- "the parties agree otherwise". -/
  partiesAgreeOtherwise : Bool := false
  /-- A reporting law of (d) requires this report. -/
  reportRequired : Option ReportingLaw := none
  deriving DecidableEq, Repr

/-- (b), first duty: "Unless expressly authorized by the disclosing party, the
impartial third party may not disclose to either party information given in
confidence by the other". -/
def b1Bars (d : Disclosure) : Bool :=
  d.discloser == .impartialThirdParty && d.recipient == .otherParty &&
    d.givenInConfidenceByOtherParty && !d.authorizedByDisclosingParty

/-- (b), second duty: "and shall at all times maintain confidentiality with
respect to communications relating to the subject matter of the dispute." A
choice: the opening "Unless expressly authorized by the disclosing party" governs
this duty too (`CaseLaw.authorizationScope`). -/
def b2Bars (d : Disclosure) : Bool :=
  d.discloser == .impartialThirdParty && d.aboutSubjectMatter && !d.authorizedByDisclosingParty

/-- What a party, counsel or another participant says to the other party. The
third party's passing of information is left to (b).

A choice: this exchange within the procedure is not a "disclosure" under (c),
whose words "to anyone" would otherwise stop the parties from negotiating. See
`CaseLaw.exchangeBetweenParties`. -/
def betweenParticipants (d : Disclosure) : Bool :=
  d.discloser != .impartialThirdParty && d.recipient == .otherParty

/-- (c): "Unless the parties agree otherwise, all matters, including the conduct
and demeanor of the parties and their counsel during the settlement process, are
confidential and may never be disclosed to anyone, including the appointing
court." It binds whoever would disclose, save as `betweenParticipants` says. -/
def cBars (d : Disclosure) : Bool :=
  d.duringSettlementProcess && !d.partiesAgreeOtherwise && !betweenParticipants d

/-- The third party passing to the other party what the disclosing party let it
pass. A choice: (b), which speaks of exactly this, governs over (c), so the one
party's express authority is enough (`CaseLaw.relayWithoutAgreement`). -/
def authorizedRelay (d : Disclosure) : Bool :=
  d.discloser == .impartialThirdParty && d.recipient == .otherParty && d.authorizedByDisclosingParty

/-- A report that (d) keeps the participant subject to, made to its receiver. -/
def requiredReport (d : Disclosure) : Bool :=
  d.reportRequired.isSome && d.recipient == .reportReceiver

/-- May it be disclosed? A choice: a report a law in (d) requires may be made,
whatever (b) and (c) say (`CaseLaw.reportingOverConfidentiality`). -/
def mayDisclose (d : Disclosure) : Bool :=
  requiredReport d || (!b1Bars d && !b2Bars d && (!cBars d || authorizedRelay d))

def confidence : Disclosure :=
  { discloser := .impartialThirdParty, recipient := .otherParty,
    givenInConfidenceByOtherParty := true }

#guard !mayDisclose confidence
#guard mayDisclose { confidence with authorizedByDisclosingParty := true }
#guard !mayDisclose { confidence with recipient := .appointingCourt,
                                      authorizedByDisclosingParty := true }
#guard mayDisclose { confidence with recipient := .appointingCourt,
                                     authorizedByDisclosingParty := true,
                                     partiesAgreeOtherwise := true }
#guard !mayDisclose { confidence with recipient := .appointingCourt, partiesAgreeOtherwise := true }
#guard !mayDisclose { discloser := .counsel, recipient := .appointingCourt }
#guard mayDisclose { discloser := .counsel, recipient := .appointingCourt,
                     partiesAgreeOtherwise := true }
#guard mayDisclose { discloser := .impartialThirdParty, recipient := .reportReceiver,
                     reportRequired := some .familyCode261B }
#guard !mayDisclose { discloser := .impartialThirdParty, recipient := .anyoneElse,
                      reportRequired := some .familyCode261B }
-- the parties and their counsel may speak to the other side, but not outside
#guard mayDisclose { discloser := .party, recipient := .otherParty }
#guard mayDisclose { discloser := .counsel, recipient := .otherParty }
#guard !mayDisclose { discloser := .party, recipient := .anyoneElse }
#guard (s154053_d .counsel).length == 2

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.CP, "38.001"), (.CP, "38.003"), (.CP, "38.004"), (.CP, "38.006"), (.CP, "41.001"),
    (.CP, "41.002"), (.CP, "41.0105"), (.CP, "33.001"), (.CP, "33.012"), (.BC, "17.50"),
    (.CP, "154.001"), (.CP, "154.053"), (.CP, "154.073"), (.GV, "311.005"), (.GV, "311.027")]

#guard citesExist cites

/-- **In a jury case both submission to the court and agreement are needed.** -/
theorem jury_needs_agreement (r : NoticeRequest) (a b : Bool) (h : r.setting = .juryCase a b)
    (g : (a && b) = false) : mayNotice r = false := by
  simp [mayNotice, h, s38004_1, s38004_2, g]

/-- **§ 38.004 never lets a court notice more than its two matters.** -/
theorem only_two_matters (r : NoticeRequest) (h : r.matter = .other) : mayNotice r = false := by
  simp [mayNotice, h, matterListed]

/-- **Notice can reach further than the presumption.** For a claim outside
§ 38.001 the usual fee may be noticed by § 38.004's words, but nothing presumes
it reasonable. -/
theorem notice_without_presumption (rebutted : Bool) :
    mayNotice benchFees = true ∧
      noticedFeePresumedReasonable benchFees .other rebutted = false := by
  cases rebutted <;> decide

/-- **§ 41.0105 never raises a recovery.** -/
theorem limit_never_raises (c : MedicalClaim) (x : Cents) : s41_0105 c x ≤ x := by
  unfold s41_0105; split
  · exact Nat.min_le_left _ _
  · exact Nat.le_refl _

/-- **Where it applies, recovery never exceeds what was paid or is owed.** -/
theorem limited_to_paid_or_incurred (c : MedicalClaim) (x : Cents) (h : limitApplies c = true) :
    s41_0105 c x ≤ paidOrIncurred c.expense := by
  unfold s41_0105; split
  · exact Nat.min_le_right _ _
  · contradiction

/-- **It does not matter who paid**, the claimant or someone on the claimant's
behalf. -/
theorem payer_irrelevant (e : MedicalExpense) :
    paidOrIncurred { e with paidByClaimant := e.paidOnBehalf, paidOnBehalf := e.paidByClaimant }
      = paidOrIncurred e := by
  simp only [paidOrIncurred]; exact congrArg (· + e.stillOwed) (Nat.add_comm _ _)

/-- **A DTPA action is not limited by § 41.0105.** -/
theorem dtpa_not_limited (c : MedicalClaim) (x : Cents) (h : c.action = .dtpa) :
    s41_0105 c x = x := by
  simp [s41_0105, limitApplies, h, chapter41Applies]

private theorem afterResponsibility_le (x : Cents) (p : Nat) : afterResponsibility x p ≤ x := by
  unfold afterResponsibility; split
  · exact Nat.zero_le _
  · exact Nat.sub_le _ _

-- Stated over `Nat`, which `omega` reads; `Cents` is an alias for it.
private theorem afterResponsibility_mono (a b : Nat) (p : Nat) (hab : a ≤ b) :
    afterResponsibility a p ≤ afterResponsibility b p := by
  show (if 50 < p then (0 : Nat) else a - a * p / 100) ≤ (if 50 < p then (0 : Nat) else b - b * p / 100)
  split
  · exact Nat.le_refl _
  · rename_i hp
    have h1 : a * p ≤ b * p := Nat.mul_le_mul_right p hab
    have h2 : b * p ≤ a * p + (b - a) * 100 := by
      calc b * p = (a + (b - a)) * p := by rw [Nat.add_sub_cancel' hab]
        _ = a * p + (b - a) * p := Nat.add_mul _ _ _
        _ ≤ a * p + (b - a) * 100 := Nat.add_le_add_left (Nat.mul_le_mul_left _ (by omega)) _
    omega

/-- **The order adopted never leaves the claimant worse off** than limiting
first. -/
theorem order_favors_claimant (c : MedicalClaim) (found : Cents) (p : Nat) :
    limitThenResponsibility c found p ≤ medicalRecovery c found p := by
  unfold limitThenResponsibility medicalRecovery s41_0105
  split
  · exact Nat.le_min.mpr
      ⟨afterResponsibility_mono _ _ _ (Nat.min_le_left _ _),
       Nat.le_trans (afterResponsibility_le _ _) (Nat.min_le_right _ _)⟩
  · exact Nat.le_refl _

/-- **The order matters**: on the *Irving Holdings* figures the two differ by
more than $21,000. -/
theorem order_matters :
    limitThenResponsibility irving 89_000_00 50 + 21_000_00 < medicalRecovery irving 89_000_00 50 := by
  decide

/-- **No third party appointed under the subchapter may coerce.** -/
theorem coercion_is_breach (f : Facilitation) (h : f.appointment = .underThisSubchapter)
    (g : f.compelledOrCoerced = true) : Breach.compelledOrCoerced ∈ breachesA f := by
  simp [breachesA, h, g]

/-- **The appointing court hears nothing of the process** unless the parties
agree. -/
theorem court_hears_nothing (d : Disclosure) (hr : d.recipient = .appointingCourt)
    (hp : d.duringSettlementProcess = true) (ha : d.partiesAgreeOtherwise = false) :
    mayDisclose d = false := by
  simp [mayDisclose, requiredReport, cBars, betweenParticipants, authorizedRelay, hr, hp, ha]

/-- **The parties' agreement under (c) does not by itself free the third party**
from (b): the disclosing party's express authority is still needed. -/
theorem agreement_alone_insufficient (d : Disclosure) (hd : d.discloser = .impartialThirdParty)
    (hs : d.aboutSubjectMatter = true) (ha : d.authorizedByDisclosingParty = false)
    (hr : requiredReport d = false) : mayDisclose d = false := by
  simp [mayDisclose, b2Bars, hd, hs, ha, hr]

/-- **Two answers for one report**: (c) says it "may never be disclosed to
anyone" and (d) makes the participant subject to a law that requires it. -/
theorem report_against_confidence :
    ∃ d : Disclosure, cBars d = true ∧ requiredReport d = true :=
  ⟨{ discloser := .impartialThirdParty, recipient := .reportReceiver,
     reportRequired := some .familyCode261B }, by decide⟩

namespace CaseLaw

/-- `s38004_1`, and `jury_needs_agreement`. -/
def courtHearingInJuryCase : OpenQuestion where
  sections := [(.CP, "38.004")]
  question := "In a jury case, is a fee matter that the court decides without the jury, such as \
    on a sanctions motion, a \"proceeding before the court\" under § 38.004(1), so that notice \
    may be taken with no agreement?"
  assumed := "No. In a jury case only (2) applies, and it needs the amount of fees submitted to \
    the court by agreement."

theorem courtHearingInJuryCase_settled : Settled courtHearingInJuryCase := sorry

/-- `noticedFeePresumedReasonable`, and `notice_without_presumption`. The courts
of appeals are split: *Charette v. Fitzgerald*, 213 S.W.3d 505 (Tex.
App.—Houston [14th Dist.] 2006, no pet.), lists courts on each side. -/
def noticeOutside38001 : OpenQuestion where
  sections := [(.CP, "38.004"), (.CP, "38.003"), (.CP, "38.001")]
  question := "For fees recovered under a statute other than § 38.001, may a court use § 38.004 \
    to find a fee reasonable without evidence?"
  assumed := "No. § 38.004 reaches the usual and customary fees and the case file, and the \
    presumption of reasonableness in § 38.003 covers only claims of a type described in § 38.001."

theorem noticeOutside38001_settled : Settled noticeOutside38001 := sorry

/-- `paidOrIncurred`. -/
def writtenOffCharges : OpenQuestion where
  sections := [(.CP, "41.0105")]
  question := "Is a billed charge that the provider has no right to be paid, because it was \
    adjusted or written off, an expense \"actually paid or incurred\" under § 41.0105?"
  assumed := "No. Only amounts that have been paid or must be paid by or for the claimant are \
    recoverable (`paidOrIncurred`)."

def writtenOffCharges_ruling : Ruling writtenOffCharges where
  citation := "Haygood v. De Escabedo, 356 S.W.3d 390, 396-98 (Tex. 2011)"
  opinion := 9810727
  court := .highest
  words := "Accordingly, we hold that section 41.0105 limits a claimant’s recovery of medical \
    expenses to those which have been or must be paid by or for the claimant."
  holding := "\"Actually\" modifies \"incurred\" as well as \"paid\": the difference between what \
    has been or will be paid and what a provider bills but has no right to be paid is not \
    recoverable, and the collateral source rule does not restore it."
  changed := false
  currency := "§ 41.0105 was added by Acts 2003, 78th Leg., ch. 204, § 13.08, and has not been \
    amended; the 2011 opinion read the current text."

/-- `billedAmountAdmissible`. -/
def billedEvidence : OpenQuestion where
  sections := [(.CP, "41.0105")]
  question := "Where § 41.0105 limits recovery, may the jury hear evidence of billed charges that \
    the provider has no right to be paid?"
  assumed := "No. Only evidence of recoverable medical expenses is admissible \
    (`billedAmountAdmissible`)."

def billedEvidence_ruling : Ruling billedEvidence where
  citation := "Haygood v. De Escabedo, 356 S.W.3d 390, 398-400 (Tex. 2011)"
  opinion := 9810727
  court := .highest
  words := "Accordingly, we hold that only evidence of recoverable medical expenses is admissible \
    at trial."
  holding := "Since charges a provider is not entitled to be paid are not compensable, evidence of \
    them is not admissible; the jury also is not to be told that insurance will cover the expenses \
    or that a provider adjusted its charges because of insurance."
  changed := false
  currency := "§ 41.0105 has not been amended since its enactment by Acts 2003, 78th Leg., ch. 204, \
    § 13.08."

/-- `medicalRecovery`, and `order_matters`. -/
def orderWithResponsibility : OpenQuestion where
  sections := [(.CP, "41.0105"), (.CP, "33.012")]
  question := "Is the damages finding for medical expenses limited by § 41.0105 before or after \
    it is reduced by the claimant's percentage of responsibility under § 33.012(a)?"
  assumed := "After. § 41.0105 limits the recovery that is left once the other reductions are made \
    (`medicalRecovery`)."

def orderWithResponsibility_ruling : Ruling orderWithResponsibility where
  citation := "Irving Holdings, Inc. v. Brown, 274 S.W.3d 926, 931-32 (Tex. App.—Dallas 2009, \
    pet. denied), disapproved in part by Haygood v. De Escabedo, 356 S.W.3d 390, 399-400 & n.63 \
    (Tex. 2011)"
  opinion := 1578041
  court := .appeals
  words := "section 41.0105 must be applied after all other calculations limiting or reducing the \
    amount of recoverable damages"
  holding := "§ 41.0105 limits recovery, not damages, so the trial court properly reduced the \
    medical expense finding by the claimant's 50 percent responsibility before comparing the \
    result with the amount paid."
  changed := false
  currency := "§ 41.0105 has not been amended since its enactment, and § 33.012 was last \
    amended in 2005, before the opinion. Haygood (2011) listed Irving Holdings among the cases it \
    disapproved in holding that only evidence of recoverable expenses is admissible. Irving had \
    expressed no opinion on evidence or on post-verdict procedure (n.3), and Haygood did not \
    address the order with § 33.012(a). After Haygood the factfinder should not receive a figure \
    above what was paid or is owed, so this order bears only where a larger finding stands."

/-- `limitApplies`, for a future expense. -/
def futureExpenses : OpenQuestion where
  sections := [(.CP, "41.0105")]
  question := "Does § 41.0105 limit an award of future medical expenses, by what is likely to be \
    paid or owed for them?"
  assumed := "No. The section speaks of expenses \"incurred\", and a future expense has not been."

theorem futureExpenses_settled : Settled futureExpenses := sorry

/-- `isDisputeResolutionOrganization`. -/
def mixedCombination : OpenQuestion where
  sections := [(.CP, "154.001")]
  question := "Is a combination of a listed entity and an unlisted one, such as a corporation and \
    a partnership, 'a combination of these' under § 154.001(2)?"
  assumed := "No: every member must be of a listed kind."

theorem mixedCombination_settled : Settled mixedCombination := sorry

/-- `betweenParticipants`. -/
def exchangeBetweenParties : OpenQuestion where
  sections := [(.CP, "154.053")]
  question := "§ 154.053(c) says matters 'may never be disclosed to anyone' unless the parties \
    agree otherwise. Does that reach what a party or counsel says to the other party in the \
    procedure itself?"
  assumed := "No. An exchange between the parties in the procedure is not a disclosure; what the \
    third party passes on is governed by (b)."

theorem exchangeBetweenParties_settled : Settled exchangeBetweenParties := sorry

/-- `b2Bars`. -/
def authorizationScope : OpenQuestion where
  sections := [(.CP, "154.053")]
  question := "Does \"Unless expressly authorized by the disclosing party\" in § 154.053(b) also \
    qualify the third party's duty to \"at all times maintain confidentiality\"?"
  assumed := "Yes. With the disclosing party's express authority the third party may disclose, \
    subject to (c)."

theorem authorizationScope_settled : Settled authorizationScope := sorry

/-- `authorizedRelay`. -/
def relayWithoutAgreement : OpenQuestion where
  sections := [(.CP, "154.053")]
  question := "May the third party pass one party's information to the other with the disclosing \
    party's express authority but no agreement of the parties, when § 154.053(c) says matters may \
    never be disclosed to anyone unless the parties agree otherwise?"
  assumed := "Yes. Subsection (b), which speaks of that very disclosure, governs."

theorem relayWithoutAgreement_settled : Settled relayWithoutAgreement := sorry

/-- `requiredReport`, and `report_against_confidence`. -/
def reportingOverConfidentiality : OpenQuestion where
  sections := [(.CP, "154.053"), (.CP, "154.073")]
  question := "May a participant make a report that Family Code ch. 261 or Human Resources Code \
    ch. 48 requires about a matter that § 154.053(b) and (c) make confidential?"
  assumed := "Yes. Subsection (d) keeps every participant subject to those chapters, and that \
    specific duty governs."

def reportingOverConfidentiality_statute : StatuteAnswer reportingOverConfidentiality where
  citation := "Tex. Civ. Prac. & Rem. Code §§ 154.053(d), 154.073(f)"
  code := .CP
  sect := "154.053"
  words := "Each participant, including the impartial third party, to an alternative dispute \
    resolution procedure is subject to the requirements of Subchapter B, Chapter 261, Family \
    Code, and Subchapter C, Chapter 48, Human Resources Code."
  holding := "Yes. § 154.053(d) keeps every participant, including the impartial third party, subject to \
    those reporting chapters despite the confidentiality in (b) and (c), and § 154.073(f) says \
    that section's confidentiality does not affect the duty to report."
  changed := false

end CaseLaw

end TxLaw.Rules.CP.MedicalExpensesAttorneyFeesAndADR
