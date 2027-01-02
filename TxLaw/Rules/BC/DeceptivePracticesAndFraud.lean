import TxLaw.Rules.Core
import TxLaw.Rules.BC.DtpaConsumerStatus
import TxLaw.Rules.BC.PyramidPromotionalScheme

/-!
# Business & Commerce Code §§ 17.46 and 27.01: deceptive acts, and fraud in real estate and stock

From the official text as downloaded (current through 2025).

* **§ 17.46** – the declaration in (a); the 34 listed acts of (b)(1)–(34), each
  its own definition; the construction rules of (c); and (d), which limits a
  consumer's suit under § 17.50(a)(1) to the listed acts.
* **§ 17.45** – the definitions § 17.46 turns on: (1) goods, (2) services, (6)
  trade and commerce, (9) knowingly, (13) intentionally, (14)–(15) vehicle
  protection product and warrantor, (17) building materials.
* **§ 17.4625** – the "designated disaster period" to which (b)(27) is confined.
* **§ 27.01** – fraud in a transaction involving real estate or corporate
  stock: (a) what it is, (b)–(d) who owes actual and exemplary damages, (e) fees
  and costs. **§ 27.015** – when such fraud is also a deceptive act for public
  remedies, and who shares in a penalty.

§ 17.41 only gives subchapter E its short title and states no rule.
§ 17.461 is `TxLaw.Rules.BC.PyramidPromotionalScheme`, used here for (b)(21);
"consumer" and "business consumer" (§ 17.45(4), (10)) are
`TxLaw.Rules.BC.DtpaConsumerStatus`.

The text read is today's. (b)(27) and § 17.4625 are as amended and added by
Acts 2019, 86th Leg., ch. 759 (H.B. 1152), effective September 1, 2019; that
text is not applied here to any date, and earlier versions of § 17.46 are not
modelled, so check the act's date before using any subdivision for old conduct.
§ 27.01 was last amended effective September 1, 1983.

Not modelled: § 17.45(3) (person), (5) (unconscionable action, taken as a
finding in `DtpaConsumerStatus`), (7), (8), (11), (12) (not used by § 17.46),
and (16) (what "loss of or damage to the vehicle" may also include); the
warranty, unconscionability and Insurance Code actions of § 17.50(a)(2)–(4);
producing cause and damages (`DtpaConsumerStatus`, `DtpaDamagesAndNotice`); the
§ 17.49 exemptions; § 17.462 (flower shop listings) and § 17.463 (district and
county attorneys for (b)(31)); Property Code ch. 27 beyond the fact that an
action is subject to it; the amount of exemplary damages under § 27.01, which
Civil Practice and Remedies Code ch. 41 governs and caps; limitations; and the
courts' gloss on the listed acts (puffery, mere breach of contract, and so on).
Words the text leaves undefined ("exorbitant", "material", "confusion",
"deceptive") are findings. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.BC.DeceptivePracticesAndFraud

open TxLaw.Rules.BC

/-! ## 1. Definitions, § 17.45 -/

/-- What is acquired. (1): "tangible chattels or real property". -/
inductive PropertyKind where
  | tangibleChattel | realProperty | intangible
  deriving DecidableEq, Repr

/-- How it was acquired. (1)–(2): "purchased or leased". -/
inductive Acquired where
  | purchased | leased | neither
  deriving DecidableEq, Repr

/-- § 17.45(1): "'Goods' means tangible chattels or real property purchased or
leased for use." -/
def goods (k : PropertyKind) (how : Acquired) (forUse : Bool) : Bool :=
  (k == .tangibleChattel || k == .realProperty) && how != .neither && forUse

#guard goods .tangibleChattel .purchased true && goods .realProperty .leased true
#guard !goods .intangible .purchased true && !goods .tangibleChattel .neither true
#guard !goods .tangibleChattel .purchased false

/-- § 17.45(2): "'Services' means work, labor, or service purchased or leased
for use, including services furnished in connection with the sale or repair of
goods." **A choice:** services furnished with a sale or repair count though not
separately purchased or leased (`CaseLaw.includedServices`). -/
def services (workLaborOrService : Bool) (how : Acquired) (forUse withSaleOrRepairOfGoods : Bool) :
    Bool :=
  workLaborOrService && ((how != .neither && forUse) || withSaleOrRepairOfGoods)

#guard services true .purchased true false && services true .neither false true
#guard !services true .neither true false && !services false .purchased true true

/-- What is done. (6): "the advertising, offering for sale, sale, lease, or
distribution". -/
inductive Dealing where
  | advertising | offeringForSale | sale | lease | distribution | other
  deriving DecidableEq, Repr

/-- § 17.45(6): "Trade" and "commerce" are those dealings "of any good or
service, of any property ... and any other article, commodity, or thing of value,
wherever situated", and "shall include any trade or commerce directly or
indirectly affecting the people of this state". The object is anything of value
and the place is anywhere, so only the kind of dealing is asked. -/
def tradeOrCommerce (d : Dealing) : Bool := d != .other

#guard tradeOrCommerce .advertising && tradeOrCommerce .distribution && !tradeOrCommerce .other

/-- What the person was aware of. (9), (13) -/
inductive AwareOf where
  /-- "the falsity, deception, or unfairness of the act or practice" -/
  | falsityDeceptionOrUnfairness
  /-- the "condition, defect, or failure constituting" a breach of warranty ((9)
  adds "act, practice") -/
  | breachOfWarrantyMatter
  | nothingRelevant
  deriving DecidableEq, Repr

/-- The defendant's state of mind, as (9) and (13) ask about it. -/
structure Mind where
  /-- (9): "the time of the act or practice complained of" -/
  actDay : Day
  /-- The first day of actual awareness, found directly or by the inference (9)
  allows from "objective manifestations"; `none` if never. -/
  awareSince : Option Day := none
  awareOf : AwareOf := .falsityDeceptionOrUnfairness
  /-- (9): "an action brought under Subdivision (2) of Subsection (a) of Section
  17.50", breach of warranty -/
  warrantyAction : Bool := false
  /-- (13): "the specific intent that the consumer act in detrimental reliance on
  the falsity or deception or in detrimental ignorance of the unfairness" -/
  specificIntent : Bool := false
  /-- (13): "objective manifestations that indicate that the person acted
  intentionally" -/
  objectiveManifestations : Bool := false
  /-- (13): "flagrant disregard of prudent and fair business practices to the
  extent that the defendant should be treated as having acted intentionally" -/
  flagrantDisregard : Bool := false
  /-- (13): "Intention may be inferred": whether the trier of fact draws it. -/
  inferenceDrawn : Bool := false
  deriving DecidableEq, Repr

/-- § 17.45(9): "'Knowingly' means actual awareness, at the time of the act or
practice complained of, of the falsity, deception, or unfairness ... or, in an
action brought under Subdivision (2) of Subsection (a) of Section 17.50, actual
awareness of the act, practice, condition, defect, or failure constituting the
breach of warranty". -/
def knowingly (m : Mind) : Bool :=
  m.awareSince.any (· ≤ m.actDay) &&
    (m.awareOf == .falsityDeceptionOrUnfairness ||
      (m.warrantyAction && m.awareOf == .breachOfWarrantyMatter))

/-- § 17.45(13): actual awareness "coupled with the specific intent"; and
"Intention may be inferred from objective manifestations ... or from facts showing
that a defendant acted with flagrant disregard ... to the extent that the
defendant should be treated as having acted intentionally". **A choice:** what may
be inferred is the whole of "intentionally", awareness included, as the closing
words suggest, so a drawn inference needs no separate finding of awareness; on the
other reading only the specific intent is inferred (`intentionallyIntentOnly`,
`CaseLaw.intentionInferenceAwareness`). Unlike (9), (13) does not say when the
awareness must exist. **A choice:** no time is required
(`CaseLaw.intentionallyTiming`). -/
def intentionally (m : Mind) : Bool :=
  (m.awareSince.isSome && m.awareOf != .nothingRelevant && m.specificIntent) ||
    (m.inferenceDrawn && (m.objectiveManifestations || m.flagrantDisregard))

/-- The other reading of "Intention may be inferred": the inference can supply the
specific intent, and actual awareness must still be found. -/
def intentionallyIntentOnly (m : Mind) : Bool :=
  m.awareSince.isSome && m.awareOf != .nothingRelevant &&
    (m.specificIntent ||
      (m.inferenceDrawn && (m.objectiveManifestations || m.flagrantDisregard)))

#guard knowingly { actDay := date 2025 5 1, awareSince := some (date 2025 5 1) }
#guard !knowingly { actDay := date 2025 5 1, awareSince := some (date 2025 5 2) }
/-- Awareness of a warranty defect, on a claim that is or is not for breach of warranty. -/
def defectKnown (warrantyAction : Bool) : Mind :=
  { actDay := date 2025 5 1, awareSince := some (date 2025 4 1), awareOf := .breachOfWarrantyMatter,
    warrantyAction := warrantyAction }

#guard knowingly (defectKnown true) && !knowingly (defectKnown false)
#guard intentionally { actDay := date 2025 5 1, awareSince := some (date 2025 4 1), specificIntent := true }
#guard !intentionally { actDay := date 2025 5 1, awareSince := some (date 2025 4 1) }
#guard intentionally { actDay := date 2025 5 1, flagrantDisregard := true, inferenceDrawn := true }
#guard !intentionally { actDay := date 2025 5 1, flagrantDisregard := true }
#guard !intentionallyIntentOnly { actDay := date 2025 5 1, flagrantDisregard := true, inferenceDrawn := true }
#guard intentionallyIntentOnly
  { actDay := date 2025 5 1, awareSince := some (date 2025 4 1), flagrantDisregard := true,
    inferenceDrawn := true }

/-- A product or system, as (14) asks about it. -/
structure VehicleProduct where
  /-- (14)(A): "including a written warranty" -/
  writtenWarranty : Bool := true
  /-- (A)(i)(a): "installed on or applied to a vehicle" -/
  installedOrApplied : Bool := true
  /-- (A)(i)(b): "designed to prevent loss of or damage to a vehicle from a
  specific cause" -/
  preventsSpecificLoss : Bool := true
  /-- (A)(ii): the warrantor "is required to pay expenses to the person in this
  state who purchases or otherwise possesses the product" if loss results from
  its failure to perform as represented -/
  warrantorPaysOnFailure : Bool := true
  /-- (B): "financed under Chapter 348 or 353, Finance Code" -/
  financedUnder348or353 : Bool := false
  deriving DecidableEq, Repr

/-- § 17.45(14)(A): "vehicle protection product". **A choice:** "a product or
system, including a written warranty" requires the written warranty
(`CaseLaw.writtenWarrantyRequired`). -/
def vehicleProtectionProduct (p : VehicleProduct) : Bool :=
  p.writtenWarranty && p.installedOrApplied && p.preventsSpecificLoss && p.warrantorPaysOnFailure

/-- § 17.45(14)(B): such a product "may also include identity recovery ... if the
product or system described by Paragraph (A) is financed under Chapter 348 or
353". -/
def mayIncludeIdentityRecovery (p : VehicleProduct) : Bool :=
  vehicleProtectionProduct p && p.financedUnder348or353

/-- § 17.45(15): "'Warrantor' means a person named under the terms of a vehicle
protection product warranty as the contractual obligor to a person in this state
who purchases or otherwise possesses a vehicle protection product." -/
def warrantor (namedAsContractualObligor obligeeInThisState obligeePurchasesOrPossesses : Bool) :
    Bool :=
  namedAsContractualObligor && obligeeInThisState && obligeePurchasesOrPossesses

#guard vehicleProtectionProduct {} && !vehicleProtectionProduct { writtenWarranty := false }
#guard !mayIncludeIdentityRecovery {} && mayIncludeIdentityRecovery { financedUnder348or353 := true }
#guard warrantor true true true && !warrantor true false true

/-- What is sold in a disaster. (b)(27)(A)–(B) -/
inductive Commodity where
  | fuel | food | medicine | lodging | buildingMaterials | constructionTools
  | otherNecessity | notNecessity
  deriving DecidableEq, Repr

/-- (b)(27)(A) "or" (B): what was done with the item. -/
inductive PriceConduct where
  /-- (A): "selling or leasing" it -/
  | sellsOrLeases
  /-- (B): "demanding" a price "in connection with the sale or lease" of it -/
  | demandsInConnectionWithSaleOrLease
  | neither
  deriving DecidableEq, Repr

/-- (b)(26): "selling, offering to sell, or illegally promoting". Only the
promoting is qualified by "illegally". -/
inductive AnnuityConduct where
  | selling
  | offeringToSell
  | promoting (illegally : Bool)
  | neither
  deriving DecidableEq, Repr

/-- § 17.45(17): "'Building materials' includes lumber, windows, and other
materials used in the construction or repair of improvements to real property." -/
def buildingMaterial (lumber window usedInImprovementWork : Bool) : Bool :=
  lumber || window || usedInImprovementWork

#guard buildingMaterial true false false && buildingMaterial false false true
#guard !buildingMaterial false false false

/-! ## 2. The designated disaster period, § 17.4625 -/

/-- A disaster and its declarations. -/
structure Disaster where
  /-- (a)(1)(A): "the date the disaster occurs" -/
  occurs : Day
  /-- (a)(1)(B)(i): the governor's "proclamation or executive order" declaring
  it (Gov't Code ch. 418) -/
  governorDeclared : Option Day := none
  /-- (a)(1)(B)(ii): "the declaration of the disaster by the president" -/
  presidentDeclared : Option Day := none
  /-- (a)(1)(B)(ii): "if any part of this state is named in the federally
  declared disaster area" -/
  texasNamed : Bool := false
  /-- (a)(2): the day "the disaster declaration expires or is terminated". With
  two declarations the caller says which is "the disaster declaration". -/
  declarationEnds : Day
  deriving DecidableEq, Repr

/-- Is there a declaration that gives a period "in this state"? **A choice:** a
presidential declaration naming no part of Texas gives none, even though
(a)(1)(A) would start a period on the day the disaster occurs
(`CaseLaw.federalDeclarationElsewhere`). -/
def Disaster.declared (x : Disaster) : Bool :=
  x.governorDeclared.isSome || (x.presidentDeclared.isSome && x.texasNamed)

/-- § 17.4625(a)(1): "beginning on the earliest of" the day the disaster occurs,
the governor's declaration, or a presidential declaration naming part of this
state. -/
def periodStart (x : Disaster) : Day :=
  let s := match x.governorDeclared with
    | some g => x.occurs.earlier g
    | none => x.occurs
  match x.presidentDeclared with
  | some p => if x.texasNamed then s.earlier p else s
  | none => s

/-- § 17.4625(a)(2): "the 30th day after the date the disaster declaration
expires or is terminated". -/
def thirtiethDay (x : Disaster) : Day := x.declarationEnds.plus 30

/-- The last day of the period. **A choice:** Gov't Code § 311.014(b) ("If the
last day of any period is a Saturday, Sunday, or legal holiday, the period is
extended") reaches this period too (`CaseLaw.disasterPeriodWeekend`). -/
def periodEnd (holiday : Holidays) (x : Disaster) : Day :=
  (thirtiethDay x).rollPast (fun d => isWeekend d || holiday d)

/-- § 17.4625(a)–(b): the day falls in a designated disaster period. Both ends
are inside it. -/
def inDisasterPeriod (holiday : Holidays) (x : Disaster) (day : Day) : Bool :=
  x.declared && decide (periodStart x ≤ day) && decide (day ≤ periodEnd holiday x)

/-- A storm on Monday 1 September 2025, declared by the governor the next day,
the declaration ending Wednesday 1 October 2025. The 30th day after is Friday 31
October. -/
def storm : Disaster :=
  { occurs := date 2025 9 1, governorDeclared := some (date 2025 9 2),
    declarationEnds := date 2025 10 1 }

#guard periodStart storm == date 2025 9 1 && thirtiethDay storm == date 2025 10 31
#guard inDisasterPeriod noHolidays storm (date 2025 10 31)
#guard !inDisasterPeriod noHolidays storm (date 2025 11 1)
#guard !inDisasterPeriod noHolidays storm (date 2025 8 31)
-- A declaration ending 2 October: the 30th day is Saturday 1 November, extended to Monday 3.
#guard periodEnd noHolidays { storm with declarationEnds := date 2025 10 2 } == date 2025 11 3
#guard periodStart { storm with governorDeclared := some (date 2025 8 30) } == date 2025 8 30
/-- The same storm declared only by the president, the next day. -/
def federalStorm (texasNamed : Bool) : Disaster :=
  { occurs := date 2025 9 1, presidentDeclared := some (date 2025 9 2), texasNamed := texasNamed,
    declarationEnds := date 2025 10 1 }

#guard !inDisasterPeriod noHolidays (federalStorm false) (date 2025 9 3)
#guard inDisasterPeriod noHolidays (federalStorm true) (date 2025 9 3)

/-! ## 3. The listed acts, § 17.46(b) -/

/-- (2): "the source, sponsorship, approval, or certification of goods or services" -/
inductive OriginMatter where
  | source | sponsorship | approval | certification
  deriving DecidableEq, Repr

/-- (3): "affiliation, connection, or association with, or certification by, another" -/
inductive RelationMatter where
  | affiliation | connection | association | certificationBy
  deriving DecidableEq, Repr

/-- (5): what goods or services are represented to have. -/
inductive GoodsAttribute where
  | sponsorship | approval | characteristics | ingredients | uses | benefits | quantities
  deriving DecidableEq, Repr

/-- (5): what a person is represented to have. -/
inductive PersonAttribute where
  | sponsorship | approval | status | affiliation | connection
  deriving DecidableEq, Repr

/-- (5): the subject of the representation, with what it is said to have. -/
inductive Claim where
  | ofGoodsOrServices (a : GoodsAttribute)
  | ofPerson (a : PersonAttribute)
  deriving DecidableEq, Repr

/-- (6): "deteriorated, reconditioned, reclaimed, used, or secondhand" -/
inductive Condition where
  | deteriorated | reconditioned | reclaimed | used | secondhand | originalAndNew
  deriving DecidableEq, Repr

/-- (7): what is misstated. "standard, quality, or grade" for goods or services;
"style or model" for goods only. -/
inductive Classification where
  | standard | quality | grade | style | model
  deriving DecidableEq, Repr

/-- Goods or services, where a subdivision treats them differently. -/
inductive Offering where
  | goods | services
  deriving DecidableEq, Repr

/-- (11): "the reasons for, existence of, or amount of price reductions" -/
inductive ReductionMatter where
  | reasons | existence | amount
  deriving DecidableEq, Repr

/-- (13): "the need for parts, replacement, or repair service" -/
inductive RepairNeed where
  | parts | replacement | repairService | other
  deriving DecidableEq, Repr

/-- (16): "disconnecting, turning back, or resetting" -/
inductive OdometerAct where
  | disconnect | turnBack | reset
  deriving DecidableEq, Repr

/-- (b)(18): the card. -/
structure Card where
  /-- "advertising, selling, or distributing" it -/
  advertisedSoldOrDistributed : Bool := true
  /-- "purports to be a prescription drug identification card issued under
  Section 4151.152, Insurance Code" -/
  purportsDrugIdCard : Bool := true
  /-- "offers a discount on the purchase of health care goods or services from a
  third party provider" -/
  offersThirdPartyDiscount : Bool := true
  /-- "is not evidence of insurance coverage" -/
  notEvidenceOfInsurance : Bool := true
  /-- (A): "authorized under an agreement between the seller of the card and the
  provider" -/
  agreementWithProvider : Bool := false
  /-- (A): "the discount or card is offered to members of the seller" -/
  offeredToMembers : Bool := false
  /-- (B): the seller represents "that the card provides insurance coverage of
  any kind" -/
  representsInsurance : Bool := false
  /-- (C): the discount is "false, misleading, or deceptive" -/
  discountDeceptive : Bool := false
  deriving DecidableEq, Repr

/-- (b)(19): the sales plan. -/
structure Referral where
  /-- "a chain referral sales plan in connection with the sale or offer to sell
  of goods, merchandise, or anything of value" -/
  planInSaleOrOffer : Bool := true
  /-- "the buyer or prospective buyer is offered the opportunity to purchase" -/
  offeredToPurchase : Bool := true
  /-- the "promise or representation" of "compensation or consideration in any
  form for furnishing to the seller the names of other prospective buyers" -/
  promisedPayForNames : Bool := true
  /-- receipt "is contingent upon the occurrence of an event subsequent to the
  time the buyer purchases" -/
  contingentOnLaterEvent : Bool := true
  deriving DecidableEq, Repr

/-- (b)(23): what the money was for. "primarily for personal, family, household,
or agricultural use" -/
inductive Use where
  | personal | family | household | agricultural | business
  deriving DecidableEq, Repr

/-- (b)(23): a suit filed on a consumer's written promise to pay. Counties are
numbers. -/
structure Suit where
  /-- "founded upon a written contractual obligation of and signed by the
  defendant to pay money" -/
  signedWrittenObligation : Bool := true
  /-- "arising out of or based on a consumer transaction for goods, services,
  loans, or extensions of credit" -/
  consumerTransaction : Bool := true
  use : Use := .personal
  filedIn : Nat
  /-- "the county in which the defendant resides at the time of the commencement
  of the action" -/
  residence : Nat
  /-- "the county in which the defendant in fact signed the contract"; `none` if
  signed in no county of this kind -/
  signedIn : Option Nat := none
  /-- "it is shown by the person filing such suit that the person neither knew or
  had reason to know" that the county was neither of the two -/
  filerShowsNeitherKnewNorHadReason : Bool := false
  deriving DecidableEq, Repr

/-- (b)(28): the translated title or word and its use. -/
structure Translation where
  /-- "the translation into a foreign language of a title or other word" -/
  translatedTitleOrWord : Bool := true
  /-- "in any written or electronic material" -/
  inWrittenOrElectronicMaterial : Bool := true
  /-- "in reference to a person who is not an attorney" -/
  refersToNonAttorney : Bool := true
  /-- "in order to imply that the person is authorized to practice law in the
  United States" -/
  toImplyAuthorizedToPractice : Bool := true
  deriving DecidableEq, Repr

/-- (b)(30): the solicitation's look and notice. -/
structure Mailer where
  /-- "delivering or distributing a solicitation in connection with a good or
  service" -/
  aboutGoodOrService : Bool := true
  /-- "resembles a check or other negotiable instrument or invoice" -/
  resemblesInstrumentOrInvoice : Bool := true
  /-- the resembling portion includes "SPECIMEN-NON-NEGOTIABLE" -/
  specimenNoticeInThatPortion : Bool := false
  /-- "clearly and conspicuously printed" -/
  clearAndConspicuous : Bool := true
  /-- "in at least 18-point type" -/
  pointSize : Nat := 0
  deriving DecidableEq, Repr

/-- (b)(31): the substance and what was done. -/
structure Synthetic where
  /-- "in the production, sale, distribution, or promotion of" it -/
  inProductionSaleDistributionOrPromotion : Bool := true
  /-- "produces ... an effect" similar to or in excess of that of a controlled
  substance or analogue (Health & Safety Code § 481.002) -/
  producesSuchEffect : Bool := true
  /-- "and is intended to produce" it -/
  intendedToProduce : Bool := true
  /-- (A): "making a deceptive representation or designation about" it -/
  deceptiveRepresentation : Bool := false
  /-- (B): "causing confusion or misunderstanding as to the effects" -/
  confusionAboutEffects : Bool := false
  deriving DecidableEq, Repr

/-- (b)(32): what a public insurance adjuster did. -/
structure Adjuster where
  /-- "a licensed public insurance adjuster" -/
  licensedPublicAdjuster : Bool := true
  /-- "directly or indirectly soliciting employment, as defined by Section 38.01,
  Penal Code, for an attorney" -/
  solicitsForAttorney : Bool := false
  /-- What was done was only "recommending a particular attorney to an insured". -/
  onlyRecommends : Bool := false
  /-- "entering into a contract with an insured for the primary purpose of
  referring the insured to an attorney" -/
  contractPrimarilyToRefer : Bool := false
  /-- "the intent to actually perform the services customarily provided by a
  licensed public insurance adjuster" -/
  intendsCustomaryServices : Bool := true
  deriving DecidableEq, Repr

/-- (b)(33): a massage establishment. -/
structure Massage where
  /-- "owning, operating, maintaining, or advertising" -/
  ownsOperatesMaintainsOrAdvertises : Bool := true
  /-- "a massage establishment, as defined by Section 455.001, Occupations Code" -/
  isMassageEstablishment : Bool := true
  /-- (A): "appropriately licensed under Chapter 455" -/
  licensed : Bool := true
  /-- (A): "in compliance with the applicable licensing and other requirements of
  that chapter" -/
  meetsChapter455 : Bool := true
  /-- (B): an "applicable local ordinance" is not complied with -/
  breaksLocalOrdinance : Bool := false
  deriving DecidableEq, Repr

/-- The conduct asked about. Constructor `bN` carries the facts (b)(N) asks; each
is tested by the definition of the same name below. -/
inductive Act where
  | b1 (passesOffAsAnothers : Bool)
  | b2 (matter : OriginMatter) (causesConfusion : Bool)
  | b3 (matter : RelationMatter) (causesConfusion : Bool)
  | b4 (deceptiveGeographicDesignation : Bool)
  | b5 (claim : Claim) (represented has : Bool)
  | b6 (what : Offering) (representedOriginalOrNew : Bool) (condition : Condition)
  | b7 (what : Offering) (classification : Classification) (represented ofAnother : Bool)
  | b8 (disparages byFalseOrMisleadingFact : Bool)
  | b9 (advertises intendsNotToSellAsAdvertised : Bool)
  | b10 (advertises intendsNotToSupplyDemand disclosesQuantityLimit : Bool)
  | b11 (matter : ReductionMatter) (falseOrMisleadingStatementOfFact : Bool)
  | b12 (representsRightsRemediesObligations agreementHasThem prohibitedByLaw : Bool)
  | b13 (mind : Mind) (need : RepairNeed) (falseOrMisleadingStatementOfFact : Bool)
  | b14 (misrepresentsAuthority toNegotiateFinalTerms consumerTransaction : Bool)
  | b15 (chargeBasedOnWarranty statesChargesSeparately : Bool)
  | b16 (how : OdometerAct) (motorVehicle : Bool) (milesIndicated milesOtherwise : Nat)
  | b17 (advertisingOfSale fraudulentlyRepresentsGoingOutOfBusiness : Bool)
  | b18 (card : Card)
  | b19 (plan : Referral)
  | b20 (representsWarrantyRights warrantyHasThem : Bool)
  | b21 (conduct : PyramidPromotionalScheme.Conduct) (plan : PyramidPromotionalScheme.Plan)
  | b22 (representsPerformedOrReplaced actuallyDone : Bool)
  | b23 (suit : Suit)
  | b24 (concernsGoodsOrServices knownAtTransaction intendedToInduce wouldHaveEnteredIfTold
      disclosed : Bool)
  | b25 (usesCorporateTermInName incorporatedSomewhere : Bool)
  | b26 (conduct : AnnuityConduct) (intendsSalaryReduction eligibleInvestment : Bool)
  | b27 (holiday : Holidays) (disaster : Disaster) (day : Day) (inThisState takesAdvantage : Bool)
      (conduct : PriceConduct) (item : Commodity) (priceExorbitantOrExcessive : Bool)
  | b28 (use : Translation)
  | b29 (aboutGoodOrService claimsGovernment sentForGovernment resemblesGovernmentNotice
      impliesCriminalPenalty : Bool)
  | b30 (mailer : Mailer)
  | b31 (substance : Synthetic)
  | b32 (adjuster : Adjuster)
  | b33 (massage : Massage)
  | b34 (isWarrantor usedWithProduct nameDescribesInsuranceOrSurety : Bool)
  /-- An act outside the list, with whether it is found "false, misleading, or
  deceptive". (b): "includes, but is not limited to". -/
  | unlisted (foundDeceptive : Bool)

/-- (b)(1): "passing off goods or services as those of another". -/
def b1 (passesOffAsAnothers : Bool) : Bool := passesOffAsAnothers

/-- (b)(2): "causing confusion or misunderstanding as to the source, sponsorship,
approval, or certification of goods or services". -/
def b2 (_ : OriginMatter) (causesConfusion : Bool) : Bool := causesConfusion

/-- (b)(3): "causing confusion or misunderstanding as to affiliation, connection,
or association with, or certification by, another". -/
def b3 (_ : RelationMatter) (causesConfusion : Bool) : Bool := causesConfusion

/-- (b)(4): "using deceptive representations or designations of geographic origin
in connection with goods or services". -/
def b4 (deceptiveGeographicDesignation : Bool) : Bool := deceptiveGeographicDesignation

/-- (b)(5): "representing that goods or services have sponsorship, ... or
quantities which they do not have or that a person has a sponsorship, approval,
status, affiliation, or connection which the person does not". -/
def b5 (_ : Claim) (represented has : Bool) : Bool := represented && !has

/-- (b)(6): "representing that goods are original or new if they are
deteriorated, reconditioned, reclaimed, used, or secondhand". Goods only. -/
def b6 (what : Offering) (representedOriginalOrNew : Bool) (c : Condition) : Bool :=
  what == .goods && representedOriginalOrNew && c != .originalAndNew

/-- (b)(7): "representing that goods or services are of a particular standard,
quality, or grade, or that goods are of a particular style or model, if they are
of another". -/
def b7 (what : Offering) (k : Classification) (represented ofAnother : Bool) : Bool :=
  represented && ofAnother && (what == .goods || (k != .style && k != .model))

/-- (b)(8): "disparaging the goods, services, or business of another by false or
misleading representation of facts". -/
def b8 (disparages byFalseOrMisleadingFact : Bool) : Bool := disparages && byFalseOrMisleadingFact

/-- (b)(9): "advertising goods or services with intent not to sell them as
advertised". -/
def b9 (advertises intendsNotToSellAsAdvertised : Bool) : Bool :=
  advertises && intendsNotToSellAsAdvertised

/-- (b)(10): "advertising goods or services with intent not to supply a
reasonable expectable public demand, unless the advertisements disclosed a
limitation of quantity". -/
def b10 (advertises intendsNotToSupplyDemand disclosesQuantityLimit : Bool) : Bool :=
  advertises && intendsNotToSupplyDemand && !disclosesQuantityLimit

/-- (b)(11): "making false or misleading statements of fact concerning the
reasons for, existence of, or amount of price reductions". -/
def b11 (_ : ReductionMatter) (falseOrMisleadingStatementOfFact : Bool) : Bool :=
  falseOrMisleadingStatementOfFact

/-- (b)(12): "representing that an agreement confers or involves rights,
remedies, or obligations which it does not have or involve, or which are
prohibited by law". -/
def b12 (represents agreementHasThem prohibitedByLaw : Bool) : Bool :=
  represents && (!agreementHasThem || prohibitedByLaw)

/-- (b)(13): "knowingly making false or misleading statements of fact concerning
the need for parts, replacement, or repair service". "Knowingly" is § 17.45(9). -/
def b13 (m : Mind) (need : RepairNeed) (falseOrMisleadingStatementOfFact : Bool) : Bool :=
  knowingly m && need != .other && falseOrMisleadingStatementOfFact

/-- (b)(14): "misrepresenting the authority of a salesman, representative or
agent to negotiate the final terms of a consumer transaction". -/
def b14 (misrepresentsAuthority toNegotiateFinalTerms consumerTransaction : Bool) : Bool :=
  misrepresentsAuthority && toNegotiateFinalTerms && consumerTransaction

/-- (b)(15): "basing a charge for the repair of any item in whole or in part on a
guaranty or warranty instead of on the value of the actual repairs ... without
stating separately the charges for the work and the charge for the warranty or
guaranty". -/
def b15 (chargeBasedOnWarranty statesChargesSeparately : Bool) : Bool :=
  chargeBasedOnWarranty && !statesChargesSeparately

/-- (b)(16): "disconnecting, turning back, or resetting the odometer of any motor
vehicle so as to reduce the number of miles indicated". **A choice:** the miles
indicated are reduced when the gauge shows fewer than it otherwise would, so a
disconnection that stops the count is reached
(`CaseLaw.odometerDisconnection`). -/
def b16 (_ : OdometerAct) (motorVehicle : Bool) (milesIndicated milesOtherwise : Nat) : Bool :=
  motorVehicle && decide (milesIndicated < milesOtherwise)

/-- (b)(17): "advertising of any sale by fraudulently representing that a person
is going out of business". -/
def b17 (advertisingOfSale fraudulentlyRepresents : Bool) : Bool :=
  advertisingOfSale && fraudulentlyRepresents

/-- (b)(18)(A)–(C): the exception needs all three, and (A) is met by either limb. -/
def b18Excepted (c : Card) : Bool :=
  (c.agreementWithProvider || c.offeredToMembers) && !c.representsInsurance && !c.discountDeceptive

/-- (b)(18): the prescription drug discount card, "unless" (A), (B) and (C). -/
def b18 (c : Card) : Bool :=
  c.advertisedSoldOrDistributed && c.purportsDrugIdCard && c.offersThirdPartyDiscount &&
    c.notEvidenceOfInsurance && !b18Excepted c

/-- (b)(19): "using or employing a chain referral sales plan ... if receipt of
the compensation or consideration is contingent upon the occurrence of an event
subsequent to the time the buyer purchases". -/
def b19 (r : Referral) : Bool :=
  r.planInSaleOrOffer && r.offeredToPurchase && r.promisedPayForNames && r.contingentOnLaterEvent

/-- (b)(20): "representing that a guaranty or warranty confers or involves rights
or remedies which it does not have or involve". The proviso only keeps the
implied warranty of merchantability from being expanded. -/
def b20 (represents warrantyHasThem : Bool) : Bool := represents && !warrantyHasThem

/-- (b)(21): "promoting a pyramid promotional scheme, as defined by Section
17.461": "promoting" is § 17.461(a)(5) and the scheme is (a)(6). -/
def b21 (k : PyramidPromotionalScheme.Conduct) (pl : PyramidPromotionalScheme.Plan) : Bool :=
  PyramidPromotionalScheme.a5 k && PyramidPromotionalScheme.a6 pl

/-- (b)(22): "representing that work or services have been performed on, or parts
replaced in, goods when the work or services were not performed or the parts
replaced". -/
def b22 (represents actuallyDone : Bool) : Bool := represents && !actuallyDone

/-- (b)(23): suit on a consumer's signed promise to pay, filed "in any county
other than in the county in which the defendant resides ... or in the county in
which the defendant in fact signed the contract", unless the filer shows no
knowledge or reason to know. -/
def b23 (s : Suit) : Bool :=
  s.signedWrittenObligation && s.consumerTransaction && s.use != .business &&
    s.filedIn != s.residence && s.signedIn != some s.filedIn &&
    !s.filerShowsNeitherKnewNorHadReason

/-- (b)(24): "failing to disclose information concerning goods or services which
was known at the time of the transaction if such failure ... was intended to
induce the consumer into a transaction into which the consumer would not have
entered had the information been disclosed". -/
def b24 (concernsGoodsOrServices knownAtTransaction intendedToInduce wouldHaveEnteredIfTold
    disclosed : Bool) : Bool :=
  concernsGoodsOrServices && !disclosed && knownAtTransaction && intendedToInduce &&
    !wouldHaveEnteredIfTold

/-- (b)(25): "using the term 'corporation,' 'incorporated,' or an abbreviation of
either of those terms in the name of a business entity that is not incorporated
under the laws of this state or another jurisdiction". -/
def b25 (usesCorporateTermInName incorporatedSomewhere : Bool) : Bool :=
  usesCorporateTermInName && !incorporatedSomewhere

/-- (b)(26): "selling, offering to sell, or illegally promoting an annuity
contract ... with the intent that the annuity contract will be the subject of a
salary reduction agreement ... if the annuity contract is not an eligible
qualified investment". -/
def b26 (conduct : AnnuityConduct) (intendsSalaryReduction eligibleInvestment : Bool) : Bool :=
  (match conduct with
    | .selling | .offeringToSell => true
    | .promoting illegally => illegally
    | .neither => false) && intendsSalaryReduction && !eligibleInvestment

/-- (b)(27), "subject to Section 17.4625": "taking advantage of a disaster
declared ... by" (A) selling or leasing, or (B) demanding a price for, "fuel,
food, medicine, lodging, building materials, construction tools, or another
necessity at an exorbitant or excessive price". § 17.4625(b) applies it only to
an act "that occurs during a designated disaster period in this state".
**A choice:** "in this state" says where the act occurs, so `inThisState` is asked
of the act; it could instead only describe the period
(`CaseLaw.disasterActInThisState`). -/
def b27 (holiday : Holidays) (x : Disaster) (day : Day) (inThisState takesAdvantage : Bool)
    (conduct : PriceConduct) (item : Commodity) (exorbitantOrExcessive : Bool) : Bool :=
  inDisasterPeriod holiday x day && inThisState && takesAdvantage && conduct != .neither &&
    item != .notNecessity && exorbitantOrExcessive

/-- (b)(28): a translated title "in reference to a person who is not an attorney
in order to imply that the person is authorized to practice law". -/
def b28 (t : Translation) : Bool :=
  t.translatedTitleOrWord && t.inWrittenOrElectronicMaterial && t.refersToNonAttorney &&
    t.toImplyAuthorizedToPractice

/-- (b)(29): "delivering or distributing a solicitation in connection with a good
or service" (`aboutGoodOrService`) that (A) "represents that the solicitation is sent on
behalf of a governmental entity when it is not; or" (B) "resembles a
governmental notice or form that represents or implies that a criminal penalty
may be imposed" for not paying. -/
def b29 (aboutGoodOrService claimsGovernment sentForGovernment resemblesGovernmentNotice
    impliesCriminalPenalty : Bool) : Bool :=
  aboutGoodOrService && ((claimsGovernment && !sentForGovernment) ||
    (resemblesGovernmentNotice && impliesCriminalPenalty))

/-- (b)(30): a solicitation resembling a check or invoice, "unless" the
resembling portion carries the notice, "clearly and conspicuously printed in at
least 18-point type". -/
def b30 (m : Mailer) : Bool :=
  m.aboutGoodOrService && m.resemblesInstrumentOrInvoice &&
    !(m.specimenNoticeInThatPortion && m.clearAndConspicuous && decide (18 ≤ m.pointSize))

/-- (b)(31): synthetic substances, (A) deceptive representation "or" (B) confusion
about effects. -/
def b31 (s : Synthetic) : Bool :=
  s.inProductionSaleDistributionOrPromotion && s.producesSuchEffect && s.intendedToProduce &&
    (s.deceptiveRepresentation || s.confusionAboutEffects)

/-- (b)(32): soliciting employment for an attorney, or a referral contract
"without the intent to actually perform" the adjuster's services; "may not be
construed to prohibit" recommending a particular attorney. -/
def b32 (a : Adjuster) : Bool :=
  a.licensedPublicAdjuster && ((a.solicitsForAttorney && !a.onlyRecommends) ||
    (a.contractPrimarilyToRefer && !a.intendsCustomaryServices))

/-- (b)(33): a massage establishment that (A) is not licensed or not in
compliance with chapter 455, "or" (B) breaks an applicable local ordinance. -/
def b33 (m : Massage) : Bool :=
  m.ownsOperatesMaintainsOrAdvertises && m.isMassageEstablishment &&
    (!m.licensed || !m.meetsChapter455 || m.breaksLocalOrdinance)

/-- (b)(34): "a warrantor of a vehicle protection product warranty using, in
connection with the product, a name that includes 'casualty,' 'surety,'
'insurance,' 'mutual,' or any other word descriptive of an insurance business
... or a surety business". -/
def b34 (isWarrantor usedWithProduct nameDescribesInsuranceOrSurety : Bool) : Bool :=
  isWarrantor && usedWithProduct && nameDescribesInsuranceOrSurety

/-- The subdivision of (b) that describes the kind of conduct; `none` outside the
list. -/
def Act.subdivision : Act → Option Nat
  | .b1 .. => some 1 | .b2 .. => some 2 | .b3 .. => some 3 | .b4 .. => some 4
  | .b5 .. => some 5 | .b6 .. => some 6 | .b7 .. => some 7 | .b8 .. => some 8
  | .b9 .. => some 9 | .b10 .. => some 10 | .b11 .. => some 11 | .b12 .. => some 12
  | .b13 .. => some 13 | .b14 .. => some 14 | .b15 .. => some 15 | .b16 .. => some 16
  | .b17 .. => some 17 | .b18 .. => some 18 | .b19 .. => some 19 | .b20 .. => some 20
  | .b21 .. => some 21 | .b22 .. => some 22 | .b23 .. => some 23 | .b24 .. => some 24
  | .b25 .. => some 25 | .b26 .. => some 26 | .b27 .. => some 27 | .b28 .. => some 28
  | .b29 .. => some 29 | .b30 .. => some 30 | .b31 .. => some 31 | .b32 .. => some 32
  | .b33 .. => some 33 | .b34 .. => some 34
  | .unlisted _ => none

/-- Does the conduct meet its subdivision (or, if unlisted, is it found
deceptive)? -/
def met : Act → Bool
  | .b1 p => b1 p
  | .b2 m c => b2 m c
  | .b3 m c => b3 m c
  | .b4 d => b4 d
  | .b5 c r h => b5 c r h
  | .b6 w r c => b6 w r c
  | .b7 w k r o => b7 w k r o
  | .b8 d f => b8 d f
  | .b9 a i => b9 a i
  | .b10 a i l => b10 a i l
  | .b11 m f => b11 m f
  | .b12 r h p => b12 r h p
  | .b13 m n f => b13 m n f
  | .b14 a n c => b14 a n c
  | .b15 w s => b15 w s
  | .b16 h v i o => b16 h v i o
  | .b17 a f => b17 a f
  | .b18 c => b18 c
  | .b19 r => b19 r
  | .b20 r h => b20 r h
  | .b21 k pl => b21 k pl
  | .b22 r d => b22 r d
  | .b23 s => b23 s
  | .b24 c k i w d => b24 c k i w d
  | .b25 u i => b25 u i
  | .b26 s i e => b26 s i e
  | .b27 h x d s t k c p => b27 h x d s t k c p
  | .b28 t => b28 t
  | .b29 a c s r p => b29 a c s r p
  | .b30 m => b30 m
  | .b31 s => b31 s
  | .b32 a => b32 a
  | .b33 m => b33 m
  | .b34 w u n => b34 w u n
  | .unlisted f => f

/-! ## 4. § 17.46(a), (c), (d) -/

/-- § 17.46(a): "False, misleading, or deceptive acts or practices in the conduct
of any trade or commerce are hereby declared unlawful and are subject to action
by the consumer protection division". -/
def a (act : Act) (dealing : Dealing) : Bool := met act && tradeOrCommerce dealing

/-- What guides a court's construction. (c)(1)–(2) -/
inductive Guide where
  /-- (c)(1): "Subsection (b) of this section" -/
  | subsectionB
  /-- (c)(1): FTC and federal-court readings of § 5(a)(1) of the FTC Act -/
  | ftcAct5a1
  /-- (c)(2): "decisions of courts in other jurisdictions" -/
  | otherJurisdictions
  deriving DecidableEq, Repr

/-- § 17.46(c)(1): "in construing Subsection (a) of this section in suits brought
under Section 17.47 ... the courts to the extent possible will be guided by"
these. -/
def c1 (construingA suitUnder17_47 : Bool) : List Guide :=
  if construingA && suitUnder17_47 then [.subsectionB, .ftcAct5a1] else []

/-- § 17.46(c)(2): "the court shall not be prohibited from considering relevant
and pertinent decisions of courts in other jurisdictions". -/
def c2MayConsider (relevantAndPertinent : Bool) (g : Guide) : Bool :=
  g == .otherJurisdictions && relevantAndPertinent

/-- § 17.46(d): for relief under § 17.50(a)(1) the term "is limited to the acts
enumerated in specific subdivisions of Subsection (b)". -/
def d (act : Act) : Bool := act.subdivision.isSome && met act

/-- The act as `DtpaConsumerStatus` asks about it under § 17.50(a)(1): enumerated
by (d), and relied on by the consumer. -/
def toWrong (act : Act) (relied : Bool) : DtpaConsumerStatus.Wrong := .deceptiveAct (d act) relied

/-! ## 5. Fraud in real estate and stock, § 27.01 -/

/-- What the transaction concerns. (a): "real estate or stock in a corporation or
joint stock company". A partnership or limited liability company interest is
`other` unless it is such stock. -/
inductive Subject where
  | realEstate | corporationStock | jointStockCompanyStock | other
  deriving DecidableEq, Repr

structure Transaction where
  subject : Subject
  /-- The contract passes the real estate or stock, or an interest in it, as
  opposed to a loan, service or other contract that only concerns it. -/
  passes : Bool := true
  deriving DecidableEq, Repr

/-- (a): "a transaction involving real estate or stock". **A choice:** the
contract must pass real estate or stock
(`CaseLaw.conveyanceRequired`). It need not be the principal thing sold: the
land in a sale of a business counts (`CaseLaw.incidentalRealEstate`). -/
def covered (t : Transaction) : Bool := t.subject != .other && t.passes

/-- The other reading of "involving": any transaction that concerns real estate
or stock. -/
def coveredBroad (t : Transaction) : Bool := t.subject != .other

/-- What a representation is about. (a)(1): "a past or existing material fact" -/
inductive Tense where
  | pastFact | existingFact | futureOrOpinion
  deriving DecidableEq, Repr

/-- What was said. -/
inductive Statement where
  | representation (untrue : Bool) (about : Tense) (material : Bool)
  /-- (a)(2): a "promise to do an act"; it is the "false promise" of (a)(2) when
  (B) the intention not to fulfill it is found. -/
  | promise (material intendedNotToFulfill : Bool)
  deriving DecidableEq, Repr

/-- The plaintiff's side of the statement. -/
structure Inducement where
  /-- "made to a person" -/
  madeToPlaintiff : Bool := true
  /-- "for the purpose of inducing that person to enter into a contract" -/
  toInduce : Bool := true
  /-- "relied on by that person in entering into that contract" -/
  reliedInEntering : Bool := true
  deriving DecidableEq, Repr

/-- (a)(1)(A)–(B), (a)(2)(C)–(D): both kinds need the same three things. -/
def inducedContract (i : Inducement) : Bool := i.madeToPlaintiff && i.toInduce && i.reliedInEntering

/-- § 27.01(a)(1): "false representation of a past or existing material fact",
made to induce and relied on. -/
def a1 (s : Statement) (i : Inducement) : Bool :=
  match s with
  | .representation untrue about material =>
    untrue && about != .futureOrOpinion && material && inducedContract i
  | .promise .. => false

/-- § 27.01(a)(2): "false promise to do an act", (A) material, (B) made with the
intention of not fulfilling it, (C) made to induce, and (D) relied on. -/
def a2 (s : Statement) (i : Inducement) : Bool :=
  match s with
  | .promise material intendedNotToFulfill => material && intendedNotToFulfill && inducedContract i
  | .representation .. => false

/-- § 27.01(a): the fraud "consists of" (1) "or" (2), in a transaction involving
real estate or stock. -/
def fraud (t : Transaction) (s : Statement) (i : Inducement) : Bool :=
  covered t && (a1 s i || a2 s i)

/-- (c)–(d): "Actual awareness may be inferred where objective manifestations
indicate that a person acted with actual awareness." -/
def actualAwareness (foundDirectly objectiveManifestations inferenceDrawn : Bool) : Bool :=
  foundDirectly || (objectiveManifestations && inferenceDrawn)

/-- The person sued. -/
structure Defendant where
  /-- (b)–(c): "makes a false representation or false promise" (himself) -/
  maker : Bool
  /-- (c)–(d): "actual awareness of the falsity" -/
  aware : Bool := false
  /-- (d)(2): "fails to disclose the falsity ... to the person defrauded" -/
  failsToDisclose : Bool := false
  /-- (d)(3): "benefits from the false representation or promise" -/
  benefits : Bool := false
  deriving DecidableEq, Repr

/-- § 27.01(b): the maker "commits the fraud ... and is liable to the person
defrauded for actual damages". No awareness is asked. -/
def b (f : Bool) (p : Defendant) : Bool := f && p.maker

/-- § 27.01(c): the maker "with actual awareness of the falsity" is "liable ...
for exemplary damages". -/
def c (f : Bool) (p : Defendant) : Bool := f && p.maker && p.aware

/-- § 27.01(d): (1) actual awareness of the falsity of a statement "made by
another person", "and (2)" failure to disclose it, "and (3)" benefit: "liable
... for exemplary damages". `f` is the fraud by that other person. -/
def dSilent (f : Bool) (p : Defendant) : Bool :=
  f && !p.maker && p.aware && p.failsToDisclose && p.benefits

/-- "violates the provisions of this section" (e): commits the fraud under (b) or
(d) ((c) is within (b)). -/
def violates (f : Bool) (p : Defendant) : Bool := b f p || dSilent f p

/-- What § 27.01 makes a defendant owe. -/
inductive Head where
  | actualDamages | exemplaryDamages
  | attorneysFees | expertWitnessFees | depositionCopyCosts | courtCosts
  deriving DecidableEq, Repr

/-- § 27.01(e): "reasonable and necessary attorney's fees, expert witness fees,
costs for copies of depositions, and costs of court". -/
def eHeads : List Head := [.attorneysFees, .expertWitnessFees, .depositionCopyCosts, .courtCosts]

/-- § 27.01(e): "Any person who violates the provisions of this section shall be
liable to the person defrauded for" them. **A choice:** whether or not damages
are awarded (`CaseLaw.feesWithoutDamages`). -/
def e (f : Bool) (p : Defendant) : List Head := if violates f p then eHeads else []

/-- Everything § 27.01(b)–(e) makes the defendant liable for. **A choice:** a
silent beneficiary under (d) owes no actual damages under this section, since (d)
names only exemplary ones (`CaseLaw.silentBeneficiaryActualDamages`). -/
def liableFor (f : Bool) (p : Defendant) : List Head :=
  (if b f p then [.actualDamages] else []) ++
  (if c f p || dSilent f p then [.exemplaryDamages] else []) ++ e f p

/-! ## 6. The public remedy, § 27.015 -/

/-- § 27.015(b): "A violation of Section 27.01 that relates to the transfer of
title to real estate is a false, misleading, or deceptive act or practice as
defined by Section 17.46(b), and any public remedy under Subchapter E, Chapter
17, is available". (f): not for "an action to recover damages that is subject to
Chapter 27, Property Code". -/
def publicRemedy (violation relatesToTitleTransfer damagesActionUnderPropertyCode27 : Bool) :
    Bool :=
  violation && relatesToTitleTransfer && !damagesActionUnderPropertyCode27

/-- § 27.015(b)'s violation as an act of its own under § 17.46: deceptive "as
defined by Section 17.46(b)" when `publicRemedy` holds. **A choice:** that phrase
does not make it one of "the acts enumerated in specific subdivisions" of (b)
that § 17.46(d) asks for, and (b) gives only "any public remedy", so the act is
`.unlisted` (`CaseLaw.fraudDeclaredActEnumerated`). -/
def fraudAsAct (violation relatesToTitleTransfer damagesActionUnderPropertyCode27 : Bool) : Act :=
  .unlisted (publicRemedy violation relatesToTitleTransfer damagesActionUnderPropertyCode27)

/-- § 27.015(c): "It is the duty of city attorneys to lend the consumer
protection division any reasonable assistance requested". -/
def cityDutyToAssist (requested reasonable : Bool) : Bool := requested && reasonable

/-- § 27.015(d): a city attorney may institute or prosecute "To the same extent
and in the same manner a district or county attorney may". -/
def cityMayProsecute (districtOrCountyAttorneyMay : Bool) : Bool := districtOrCountyAttorneyMay

/-- Who brings the action. -/
inductive Plaintiff where
  | consumerProtectionDivision | districtAttorney | countyAttorney | cityAttorney
  deriving DecidableEq, Repr

inductive Fund where
  | countyGeneralFund | municipalGeneralFund
  deriving DecidableEq, Repr

/-- § 27.015(e): if "a district, county, or city attorney brings an action", "75
percent of any penalty recovered shall be deposited" locally. A fraction of a
cent is dropped. -/
def localShare (who : Plaintiff) (penalty : Cents) : Cents :=
  if who = .consumerProtectionDivision then 0 else penalty * 75 / 100

/-- § 27.015(e): "the general fund of the county or municipality in which the
violation occurred". **A choice:** the text does not say which; here it follows
the attorney who sued (`CaseLaw.whichLocalFund`). -/
def localFund : Plaintiff → Option Fund
  | .consumerProtectionDivision => none
  | .cityAttorney => some .municipalGeneralFund
  | .districtAttorney | .countyAttorney => some .countyGeneralFund

/-! ## 7. Worked examples -/

#guard b1 true && !b1 false
#guard b2 .source true && !b2 .approval false
#guard b3 .affiliation true && !b3 .certificationBy false
#guard b4 true && !b4 false
#guard b5 (.ofGoodsOrServices .uses) true false && b5 (.ofPerson .status) true false
#guard !b5 (.ofPerson .status) true true
#guard b6 .goods true .used && !b6 .services true .used && !b6 .goods true .originalAndNew
#guard b7 .services .grade true true && b7 .goods .model true true && !b7 .services .model true true
#guard b8 true true && !b8 true false
#guard b9 true true && !b9 true false
#guard b10 true true false && !b10 true true true
#guard b11 .amount true && !b11 .reasons false
#guard b12 true false false && b12 true true true && !b12 true true false
#guard b13 { actDay := date 2025 3 1, awareSince := some (date 2025 3 1) } .repairService true
#guard !b13 { actDay := date 2025 3 1 } .repairService true
#guard b14 true true true && !b14 true true false
#guard b15 true false && !b15 true true
#guard b16 .turnBack true 40000 90000 && b16 .disconnect true 40000 41000
#guard !b16 .reset true 40000 40000
#guard b17 true true && !b17 true false
#guard b18 {} && !b18 { agreementWithProvider := true } && !b18 { offeredToMembers := true }
#guard b18 { offeredToMembers := true, representsInsurance := true }
#guard b18 { agreementWithProvider := true, discountDeceptive := true }
#guard b19 {} && !b19 { contingentOnLaterEvent := false }
#guard b20 true false && !b20 true true
#guard b21 { induces := true } { given := [.cash], fromRecruiting := 60_00 }
#guard !b21 { operates := true } { given := [.cash], fromRecruiting := 60_00 }
#guard b22 true false && !b22 true true
#guard b23 { filedIn := 3, residence := 1, signedIn := some 2 }
#guard !b23 { filedIn := 1, residence := 1, signedIn := some 2 }
#guard !b23 { filedIn := 2, residence := 1, signedIn := some 2 }
#guard !b23 { filedIn := 3, residence := 1, filerShowsNeitherKnewNorHadReason := true }
#guard !b23 { filedIn := 3, residence := 1, use := .business }
#guard b24 true true true false false && !b24 true false true false false
#guard !b24 true true true true false
#guard b25 true false && !b25 true true
#guard b26 .selling true false && b26 .offeringToSell true false && !b26 .selling true true
#guard b26 (.promoting true) true false && !b26 (.promoting false) true false
#guard !b26 .neither true false && !b26 .selling false false
#guard b27 noHolidays storm (date 2025 9 1) true true .sellsOrLeases .fuel true
#guard b27 noHolidays storm (date 2025 9 1) true true .demandsInConnectionWithSaleOrLease .food true
#guard !b27 noHolidays storm (date 2025 9 1) true true .neither .food true
#guard !b27 noHolidays storm (date 2025 9 1) true true .sellsOrLeases .notNecessity true
#guard !b27 noHolidays storm (date 2025 12 1) true true .sellsOrLeases .fuel true
#guard !b27 noHolidays storm (date 2025 9 1) false true .sellsOrLeases .fuel true
#guard b28 {} && !b28 { toImplyAuthorizedToPractice := false }
#guard b29 true true false false false && b29 true false false true true
#guard !b29 true true true false false && !b29 true false false true false
#guard b30 {} && b30 { specimenNoticeInThatPortion := true, pointSize := 17 }
#guard !b30 { specimenNoticeInThatPortion := true, pointSize := 18 }
#guard b31 { confusionAboutEffects := true } && !b31 {}
#guard !b31 { deceptiveRepresentation := true, intendedToProduce := false }
#guard b32 { solicitsForAttorney := true }
#guard !b32 { solicitsForAttorney := true, onlyRecommends := true }
#guard b32 { contractPrimarilyToRefer := true, intendsCustomaryServices := false }
#guard !b32 { contractPrimarilyToRefer := true }
#guard b33 { licensed := false } && b33 { breaksLocalOrdinance := true } && !b33 {}
#guard b34 true true true && !b34 false true true

#guard a (.b1 true) .sale && !a (.b1 true) .other
#guard c1 true true == [.subsectionB, .ftcAct5a1] && c1 true false == []
#guard c2MayConsider true .otherJurisdictions && !c2MayConsider false .otherJurisdictions
#guard d (.b5 (.ofPerson .status) true false) && !d (.unlisted true)
#guard met (.unlisted true) && (Act.b1 true).subdivision == some 1

#guard covered { subject := .realEstate } && covered { subject := .jointStockCompanyStock }
#guard !covered { subject := .other } && !covered { subject := .realEstate, passes := false }
#guard a1 (.representation true .existingFact true) {}
#guard !a1 (.representation true .futureOrOpinion true) {}
#guard !a1 (.representation true .pastFact false) {}
#guard !a1 (.representation true .pastFact true) { reliedInEntering := false }
#guard a2 (.promise true true) {} && !a2 (.promise true false) {} && !a2 (.promise false true) {}
#guard fraud { subject := .corporationStock } (.promise true true) {}
#guard actualAwareness false true true && !actualAwareness false true false
#guard b true { maker := true } && !c true { maker := true } && c true { maker := true, aware := true }
#guard dSilent true { maker := false, aware := true, failsToDisclose := true, benefits := true }
#guard !dSilent true { maker := false, aware := true, failsToDisclose := true }
#guard liableFor true { maker := true } == .actualDamages :: eHeads
#guard liableFor false { maker := true, aware := true } == []
#guard publicRemedy true true false && !publicRemedy true true true && !publicRemedy true false false
#guard a (fraudAsAct true true false) .sale && !d (fraudAsAct true true false)
#guard !a (fraudAsAct true false false) .sale
#guard cityDutyToAssist true true && !cityDutyToAssist true false && cityMayProsecute true
#guard localShare .cityAttorney 10_000_00 == 7_500_00
#guard localShare .consumerProtectionDivision 10_000_00 == 0
#guard localFund .countyAttorney == some .countyGeneralFund

/-! ## 8. Statements and proofs -/

/-- (b) has 34 subdivisions: every listed act is numbered from 1 to 34. -/
theorem subdivision_range (act : Act) (n : Nat) (h : act.subdivision = some n) :
    1 ≤ n ∧ n ≤ 34 := by
  cases act <;> simp [Act.subdivision] at h <;> omega

/-- **(d): an unlisted act never supports a suit under § 17.50(a)(1)**, however
deceptive it is found. -/
theorem unlisted_not_for_consumer (f relied cause damages : Bool)
    (cl : DtpaConsumerStatus.Claimant) :
    DtpaConsumerStatus.mayMaintain cl (toWrong (.unlisted f) relied) cause damages = false := by
  simp [DtpaConsumerStatus.mayMaintain, toWrong, d, Act.subdivision,
    DtpaConsumerStatus.wrongCounts]

/-- The same act is still unlawful under (a) when found deceptive in trade or
commerce: (d) narrows only the consumer's relief. -/
theorem unlisted_still_unlawful (dealing : Dealing) (h : tradeOrCommerce dealing = true) :
    a (.unlisted true) dealing = true ∧ d (.unlisted true) = false := by
  simp [a, d, met, Act.subdivision, h]

/-- A listed act that is met serves both the State and the consumer. -/
theorem listed_serves_both (act : Act) (n : Nat) (h : act.subdivision = some n)
    (hm : met act = true) (dealing : Dealing) (ht : tradeOrCommerce dealing = true) :
    a act dealing = true ∧ d act = true := by
  simp [a, d, h, hm, ht]

/-- (13) asks for intent that (9) does not, but no time: awareness that came
only after the act is "intentionally" on the text and not "knowingly"
(`CaseLaw.intentionallyTiming`). -/
theorem intentionally_without_knowingly :
    ∃ m : Mind, intentionally m = true ∧ knowingly m = false :=
  ⟨{ actDay := date 2025 1 1, awareSince := some (date 2025 2 1), specificIntent := true }, by decide⟩

/-- The narrower reading of the inference under (13) finds nothing that
`intentionally` does not, -/
theorem intentionallyIntentOnly_narrower (m : Mind) (h : intentionallyIntentOnly m = true) :
    intentionally m = true := by
  simp only [intentionallyIntentOnly, intentionally, Bool.and_eq_true, Bool.or_eq_true] at *
  rcases h with ⟨ha, hs | hi⟩
  · exact Or.inl ⟨ha, hs⟩
  · exact Or.inr hi

/-- and the two part where intention is inferred with no finding of awareness. -/
theorem intention_readings_differ :
    ∃ m : Mind, intentionally m = true ∧ intentionallyIntentOnly m = false :=
  ⟨{ actDay := date 2025 5 1, awareOf := .nothingRelevant, objectiveManifestations := true,
     inferenceDrawn := true }, by decide⟩

/-- (b)(13) is the listed act that needs § 17.45(9) knowledge: no awareness before
or at the act, no violation, even if awareness came later. -/
theorem b13_needs_knowledge (m : Mind) (h : ∀ x, m.awareSince = some x → ¬ x ≤ m.actDay)
    (n : RepairNeed) (f : Bool) : b13 m n f = false := by
  have k : m.awareSince.any (· ≤ m.actDay) = false := by
    cases hs : m.awareSince with
    | none => rfl
    | some x => simpa using h x hs
  simp [b13, knowingly, k]

/-- The period is never empty before it ends: it starts on or before the day the
disaster occurs and runs at least through the 30th day after the declaration
ends, and at most 31 days beyond that. -/
theorem period_bounds (holiday : Holidays) (x : Disaster) :
    periodStart x ≤ x.occurs ∧ thirtiethDay x ≤ periodEnd holiday x ∧
      periodEnd holiday x ≤ (thirtiethDay x).plus 31 := by
  refine ⟨?_, Day.le_rollPast _ _ _, Day.rollPast_le _ _ _⟩
  have h : ∀ a b : Day, a.earlier b ≤ a := fun a b => by
    simp only [Day.le_def, Day.earlier_n]; omega
  unfold periodStart
  cases x.governorDeclared <;> cases x.presidentDeclared <;> dsimp only <;> (try split)
  all_goals first
    | exact Nat.le_refl _
    | exact h _ _
    | exact Nat.le_trans (h _ _) (h _ _)

/-- (b)(21) reaches less than the crime of § 17.461(c): whatever violates (21) is
an offense, -/
theorem b21_is_an_offense (k : PyramidPromotionalScheme.Conduct)
    (pl : PyramidPromotionalScheme.Plan) (h : b21 k pl = true) :
    PyramidPromotionalScheme.c k pl = true := by
  simp only [b21, Bool.and_eq_true] at h
  simp [PyramidPromotionalScheme.c, h.1, h.2]

/-- but operating a scheme without inducing anyone is an offense and not "promoting". -/
theorem operating_is_not_promoting :
    ∃ k pl, PyramidPromotionalScheme.c k pl = true ∧ b21 k pl = false :=
  ⟨{ operates := true }, { given := [.cash], fromRecruiting := 60_00 }, by
    simp [PyramidPromotionalScheme.c, PyramidPromotionalScheme.a6, PyramidPromotionalScheme.a2,
      PyramidPromotionalScheme.a5, PyramidPromotionalScheme.primarily,
      PyramidPromotionalScheme.a1, PyramidPromotionalScheme.a6Recruiting, b21]⟩

/-- A statement is never both kinds of § 27.01(a) fraud. -/
theorem a1_a2_disjoint (s : Statement) (i : Inducement) : ¬ (a1 s i = true ∧ a2 s i = true) := by
  cases s <;> simp [a1, a2]

/-- **No reliance, no fraud**, for either kind. -/
theorem no_reliance_no_fraud (t : Transaction) (s : Statement) (i : Inducement)
    (h : i.reliedInEntering = false) : fraud t s i = false := by
  cases s <;> simp [fraud, a1, a2, inducedContract, h]

/-- A broken promise kept in earnest when made is no fraud under § 27.01. -/
theorem honest_promise_no_fraud (t : Transaction) (material : Bool) (i : Inducement) :
    fraud t (.promise material false) i = false := by
  simp [fraud, a1, a2]

/-- The conveyance reading is the narrower; a loan secured by land tells the two
apart. -/
theorem covered_narrower (t : Transaction) (h : covered t = true) : coveredBroad t = true := by
  simp only [covered, coveredBroad, Bool.and_eq_true] at *
  exact h.1

theorem coverage_readings_differ :
    ∃ t, coveredBroad t = true ∧ covered t = false :=
  ⟨{ subject := .realEstate, passes := false }, by decide⟩

/-- **Actual damages do not depend on awareness** (b). -/
theorem actual_damages_ignore_awareness (f : Bool) (p : Defendant) (x : Bool) :
    b f { p with aware := x } = b f p := rfl

/-- **Exemplary damages always need actual awareness**, under (c) and (d) alike. -/
theorem exemplary_needs_awareness (f : Bool) (p : Defendant) (h : p.aware = false) :
    Head.exemplaryDamages ∉ liableFor f p := by
  have h1 : c f p = false := by simp [c, h]
  have h2 : dSilent f p = false := by simp [dSilent, h]
  simp only [liableFor, h1, h2, e, eHeads]
  cases b f p <;> cases violates f p <;> simp

/-- **Benefit matters only to one who did not make the statement** (d): the maker
is liable the same whether or not he benefits. -/
theorem maker_need_not_benefit (f : Bool) (p : Defendant) (h : p.maker = true) (x : Bool) :
    liableFor f { p with benefits := x } = liableFor f p := by
  simp [liableFor, b, c, dSilent, e, violates, h]

/-- A silent beneficiary owes exemplary damages and fees, and (as read) no actual
damages. -/
theorem silent_beneficiary :
    liableFor true { maker := false, aware := true, failsToDisclose := true, benefits := true } =
      .exemplaryDamages :: eHeads := by decide

/-- Every violator owes the fees and costs of (e). -/
theorem every_violator_owes_fees (f : Bool) (p : Defendant) (h : violates f p = true)
    (x : Head) (hx : x ∈ eHeads) : x ∈ liableFor f p := by
  simp only [liableFor, e, h, ite_true, List.mem_append]
  exact Or.inr hx

/-- As `fraudAsAct` reads § 27.015(b), the violation as an act of its own never
supports the consumer's suit under § 17.50(a)(1). This follows from that choice,
not from the words alone (`CaseLaw.fraudDeclaredActEnumerated`). The same facts
may still meet a listed subdivision. -/
theorem fraud_as_its_own_act (v rel pc : Bool) : d (fraudAsAct v rel pc) = false := by
  simp [fraudAsAct, d, Act.subdivision]

/-- § 27.015(e) sends at most the penalty, and nothing when the division sues. -/
theorem local_share_le (who : Plaintiff) (penalty : Cents) : localShare who penalty ≤ penalty := by
  have h : ∀ n : Nat, n * 75 / 100 ≤ n := fun n => by omega
  unfold localShare; split
  · exact Nat.zero_le _
  · exact h penalty

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.BC, "17.41"), (.BC, "17.45"), (.BC, "17.46"), (.BC, "17.461"), (.BC, "17.4625"),
   (.BC, "17.47"), (.BC, "17.50"), (.BC, "27.01"), (.BC, "27.015"), (.GV, "311.002"),
   (.GV, "311.014")]

#guard citesExist cites

/-! ### Questions for case law

Proved by `sorry` on purpose (all but the one a court has answered): see
`OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `covered`; `coverage_readings_differ`. -/
def conveyanceRequired : OpenQuestion where
  sections := [(.BC, "27.01")]
  question := "Is a loan, service, listing or other contract that only concerns real estate or \
    stock a 'transaction involving real estate or stock' under § 27.01(a), or must real estate \
    or stock pass under the contract?"
  assumed := "It must pass under the contract (`covered`), not merely be concerned \
    (`coveredBroad`)."

/-- `covered` takes no account of how central the land is. -/
def incidentalRealEstate : OpenQuestion where
  sections := [(.BC, "27.01")]
  question := "Does § 27.01 reach the sale of a business that only incidentally involves real \
    estate, where land passes with it?"
  assumed := "Yes: `covered` asks whether real estate passes, not whether it is the principal \
    thing sold."

/-- `liableFor`; `silent_beneficiary`. -/
def silentBeneficiaryActualDamages : OpenQuestion where
  sections := [(.BC, "27.01")]
  question := "Is a person who, under § 27.01(d), keeps silent about another's false statement \
    and benefits from it also liable for actual damages under this section?"
  assumed := "No: (d) names only exemplary damages, and (b) reaches one who 'makes' the \
    statement (`liableFor`)."

/-- `e`. -/
def feesWithoutDamages : OpenQuestion where
  sections := [(.BC, "27.01")]
  question := "Are the fees and costs of § 27.01(e) owed to a person defrauded who recovers no \
    actual or exemplary damages?"
  assumed := "Yes: (e) ties them to a violation, not to an award (`e`)."

/-- `periodEnd`, `inDisasterPeriod`, `b27`. -/
def disasterPeriodWeekend : OpenQuestion where
  sections := [(.BC, "17.4625"), (.GV, "311.014")]
  question := "When the 30th day after a disaster declaration ends is a Saturday, Sunday or \
    legal holiday, does Gov't Code § 311.014(b) extend the designated disaster period of \
    § 17.4625(a) to the next working day?"
  assumed := "Yes (`periodEnd`), not ending on the 30th day itself (`thirtiethDay`)."

/-- `Disaster.declared`. -/
def federalDeclarationElsewhere : OpenQuestion where
  sections := [(.BC, "17.46"), (.BC, "17.4625")]
  question := "Does a presidential disaster declaration that names no part of Texas give a \
    designated disaster period in this state, starting on the day the disaster occurs under \
    § 17.4625(a)(1)(A)?"
  assumed := "No: a governor's declaration, or a presidential one naming part of this state, is \
    needed (`Disaster.declared`)."

/-- `intentionally`; `intentionally_without_knowingly`. -/
def intentionallyTiming : OpenQuestion where
  sections := [(.BC, "17.45")]
  question := "Must the actual awareness in § 17.45(13) ('intentionally') exist at the time of \
    the act, as § 17.45(9) requires for 'knowingly'?"
  assumed := "(13) states no time, so none is required (`intentionally`)."

/-- `b16`. -/
def odometerDisconnection : OpenQuestion where
  sections := [(.BC, "17.46")]
  question := "Under § 17.46(b)(16), does disconnecting an odometer so that it stops counting \
    'reduce the number of miles indicated', though the reading never goes down?"
  assumed := "Yes: the gauge shows fewer miles than it otherwise would (`b16`)."

/-- `services`. -/
def includedServices : OpenQuestion where
  sections := [(.BC, "17.45")]
  question := "Under § 17.45(2), are services furnished in connection with the sale or repair \
    of goods 'services' when they were not themselves purchased or leased for use?"
  assumed := "Yes: the 'including' clause reaches them (`services`)."

/-- `vehicleProtectionProduct`. -/
def writtenWarrantyRequired : OpenQuestion where
  sections := [(.BC, "17.45")]
  question := "Must a 'vehicle protection product' under § 17.45(14)(A), 'a product or system, \
    including a written warranty', come with a written warranty?"
  assumed := "Yes (`vehicleProtectionProduct`)."

/-- `localFund`. -/
def whichLocalFund : OpenQuestion where
  sections := [(.BC, "27.015")]
  question := "Under § 27.015(e), does a penalty's local share go to the county or to the \
    municipality where the violation occurred?"
  assumed := "To the county when a district or county attorney sues, to the municipality when a \
    city attorney does (`localFund`)."

/-- `intentionally`, `intentionallyIntentOnly`; `intention_readings_differ`. -/
def intentionInferenceAwareness : OpenQuestion where
  sections := [(.BC, "17.45")]
  question := "Does § 17.45(13)'s 'Intention may be inferred' let objective manifestations or \
    flagrant disregard establish the actual awareness too, or only the specific intent, leaving \
    awareness to be found?"
  assumed := "The whole of 'intentionally', awareness included (`intentionally`, not \
    `intentionallyIntentOnly`)."

/-- `b27`. -/
def disasterActInThisState : OpenQuestion where
  sections := [(.BC, "17.4625")]
  question := "In § 17.4625(b), 'occurs during a designated disaster period in this state', must \
    the act itself occur in Texas, or do the words 'in this state' only describe the period, so \
    that an out-of-state seller's price to a Texas buyer is reached?"
  assumed := "The act must occur in this state (`b27`)."

/-- `fraudAsAct`; `fraud_as_its_own_act`. -/
def fraudDeclaredActEnumerated : OpenQuestion where
  sections := [(.BC, "27.015"), (.BC, "17.46"), (.BC, "17.50")]
  question := "Is a violation of § 27.01 relating to the transfer of title to real estate, which \
    § 27.015(b) calls a deceptive act 'as defined by Section 17.46(b)', one of the acts \
    'enumerated in specific subdivisions' under § 17.46(d), so that a consumer may sue on it \
    under § 17.50(a)(1)?"
  assumed := "No: only public remedies reach it (`fraudAsAct`)."

theorem intentionInferenceAwareness_settled : Settled intentionInferenceAwareness := sorry
theorem disasterActInThisState_settled : Settled disasterActInThisState := sorry

def fraudDeclaredActEnumerated_statute : StatuteAnswer fraudDeclaredActEnumerated where
  citation := "Tex. Bus. & Com. Code §§ 17.46(d), 17.50(a)(1)(A), 27.015(b)"
  code := .BC
  sect := "17.46"
  words := "is limited to the acts enumerated in specific subdivisions of Subsection (b) of this \
    section."
  holding := "No. A violation of § 27.01 appears in no subdivision of § 17.46(b), and a private suit \
    under § 17.50(a)(1) needs an act 'specifically enumerated in a subdivision' (see also § \
    17.46(d)). § 27.015(b) calls the violation deceptive 'as defined by Section 17.46(b)' and \
    makes 'any public remedy' available for it, giving no private one. The same conduct may \
    still fit a listed subdivision on its own terms."
  changed := false

def conveyanceRequired_ruling : Ruling conveyanceRequired where
  citation := "Ginn v. NCI Building Systems, Inc., 472 S.W.3d 802 (Tex. App.—Houston [1st Dist.] 2015)"
  opinion := 5284467
  court := .appeals
  words := "the contract must “actually effect the conveyance” of real estate or stock between the \
    parties, and it “cannot merely be tangentially related or a means for facilitating a \
    conveyance” of real estate or stock ... In other words, when an agreement only grants \
    unvested stock, it does not constitute a transfer or conveyance of stock that implicates \
    section 27.01"
  holding := "Section 27.01 reaches a contract that actually effects a conveyance of real estate or \
    stock between the parties (a sale or a contract to sell). A contract only tangentially \
    related to a conveyance, or a means of facilitating one, is outside it. Applying the test, \
    grants of unvested stock conveyed none, while a separation agreement that vested \
    restricted stock at once was within the section. The fee claim nonetheless failed as \
    preempted by the Covenants Not to Compete Act."
  changed := false
  currency := "BC 27.01 was last amended in 1983. The 2015 opinion reads the current text."

theorem silentBeneficiaryActualDamages_settled : Settled silentBeneficiaryActualDamages := sorry
theorem feesWithoutDamages_settled : Settled feesWithoutDamages := sorry
theorem disasterPeriodWeekend_settled : Settled disasterPeriodWeekend := sorry
theorem federalDeclarationElsewhere_settled : Settled federalDeclarationElsewhere := sorry
theorem intentionallyTiming_settled : Settled intentionallyTiming := sorry
theorem odometerDisconnection_settled : Settled odometerDisconnection := sorry
theorem whichLocalFund_settled : Settled whichLocalFund := sorry
theorem includedServices_settled : Settled includedServices := sorry
theorem writtenWarrantyRequired_settled : Settled writtenWarrantyRequired := sorry

def incidentalRealEstate_ruling : Ruling incidentalRealEstate where
  citation := "Isaacs v. Bishop, 249 S.W.3d 100 (Tex. App.—Texarkana 2008)"
  opinion := 1449090
  court := .appeals
  words := "The property transferred in this case was the land, with the buildings and track \
    built thereon. This fits the explicit language of the statute, and we have been directed to \
    no authority showing that the language means otherwise."
  holding := "Yes. A sale of a business that passed the land, buildings and racetrack was within \
    § 27.01, over the objection that the statute does not reach a sale of a business that only \
    incidentally involves real estate; the fee award under (e) stood."
  changed := false
  currency := "§ 27.01 has not been amended since Acts 1983, ch. 949, effective September 1, \
    1983."

end CaseLaw

end TxLaw.Rules.BC.DeceptivePracticesAndFraud
