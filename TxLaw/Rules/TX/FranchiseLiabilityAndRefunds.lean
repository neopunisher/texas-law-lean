import TxLaw.Rules.Core

/-!
# Tax Code §§ 171.255, 171.1012 and 111.104–111.105: officer and director liability after forfeiture, cost of goods sold, and tax refunds

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text clause by clause, what follows.

**§ 171.255.** Modelled: (a) both sentences, (b), the two defenses of (c) and (d);
the grounds of forfeiture in § 171.251; the extension to other taxable entities
in § 171.2515(b) (reports originally due on or after 1 January 2008, the act that
added it); the banks and savings and loan associations that §§ 171.259(a) and
171.260(a) take out of the subchapter; the weekend and holiday rule of § 111.053
for the due date.

**§ 171.1012.** Modelled: the definitions of (a); the direct costs of (c), the
further costs of (d) and the exclusions of (e); the four percent of (f); the
capitalize-or-expense bars of (g); ownership under (i), with the combined-group
rule of § 171.1014(d-1); (j); the lenders of (k), the rental companies of (k-1),
the pipelines of (k-2)–(k-3); arm's length and related parties of (l)–(n); the
media companies of (o) and the movie theaters of (t). The section, as a whole,
is for reports originally due on or after 1 January 2008.

Dated text: (a)(2) listed "installation" until 1 September 2017 (H.B. 4002,
which calls itself a clarification); (k-2) and (k-3) apply to reports originally
due on or after 1 January 2014 (H.B. 500, §§ 9 and 19); (t) took effect
1 September 2013 (H.B. 500, § 10). The 2025 amendment to (o) (S.B. 263: radio,
and the definition of broadcasting) calls itself a clarification and is applied
to all dates.

**§§ 111.104, 111.105.** Modelled: all of § 111.104; § 111.105(a) and (d); and what
§ 111.104(c)(3) means by "the applicable limitation period": §§ 111.107, 111.201,
111.203–111.207 (with the bankruptcy suspension of § 111.207(c) and the motor fuel
exception of § 111.107(a)(3)), with § 311.014 of the Government Code for a last day
that falls on a weekend or holiday.

Not modelled: who is a taxable entity or an officer; revival of privileges and of
a charter (§§ 171.258, 171.312–171.314) except as a date; the corporation's loss
of the right to sue or defend (§§ 171.252(1), 171.253, 171.254); collecting from
a director's property (Business Organizations Code § 152.306, see `CaseLaw`);
the conditions on an agreement extending limitation (§ 111.203(b)–(d));
the election of cost of goods sold over compensation (§ 171.101) and the
combined group's sum and intercompany subtraction (§ 171.1014(e)); that
§ 171.1012(h) follows the methods of the federal return, which it says does not
change what may be subtracted; that a cost must be substantiated (§ 111.0041);
§ 111.105(b)–(c), which take their times from the Administrative Procedure Act,
and (e), repealed in 2025; bypassing the hearing (§ 111.106) and the refund suit
(Chapter 112); the limitation periods Chapter 162 itself sets for motor fuel tax
refunds and credits (a finding, `FuelRequest`); and whether a person who collected
the tax from others may be given a credit under § 111.104(a) without handing it
back, since § 111.104(f) speaks only of refunds.

Terms left undefined stay `Bool` findings: "ordinary course of business",
"reasonable diligence", "directly used", "allocable", "lending institution",
"arm's length", "controlling interest".

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TX.FranchiseLiabilityAndRefunds

/-! ## 1. § 171.255: liability of directors and officers -/

/-- § 171.251: the comptroller forfeits if the corporation "(1) does not file ... a
report"; "(2) does not pay ... a tax ... or ... a penalty"; or "(3) does not permit
the comptroller to examine ... the corporation's records". -/
inductive Ground where
  | noReport
  | noPayment
  | refusedExamination
  deriving DecidableEq, Repr

/-- § 171.255(a): "forfeited for the failure to file a report or pay a tax or
penalty". Refusing an examination is a ground of forfeiture but is not named
here, and § 171.252(2) gives liability only "as provided by Section 171.255". -/
def s255_a_ground : Ground → Bool
  | .noReport | .noPayment => true
  | .refusedExamination => false

/-- What §§ 171.259–171.260 ask about a bank or savings and loan association. -/
inductive Institution where
  | bankingCorporation (texasOrFederalCharter mainOfficeInTexas : Bool)
  | savingsAndLoan (texasOrFederalCharter mainOfficeInTexas : Bool)
  | neither
  deriving DecidableEq, Repr

/-- §§ 171.259(a), 171.260(a): "this subchapter does not apply to" a banking
corporation, or a savings and loan association, "organized under the laws of this
state or under federal law and has its main office in this state". -/
def s259_260_excluded : Institution → Bool
  | .bankingCorporation charter office => charter && office
  | .savingsAndLoan charter office => charter && office
  | .neither => false

/-- A corporation (before 2008 chapter 171 counted a limited liability company as
one), or another taxable entity. -/
inductive EntityForm where
  | corporation
  | otherTaxableEntity
  deriving DecidableEq, Repr

/-- A forfeiture and the dates § 171.255(a) turns on. -/
structure Forfeiture where
  form : EntityForm := .corporation
  institution : Institution := .neither
  ground : Ground
  /-- The day the report, tax or penalty is due, before any weekend rule. -/
  printedDue : Day
  /-- The day of the forfeiture. -/
  forfeited : Day
  /-- The day the privileges are revived, if they have been. -/
  revived : Option Day := none
  /-- § 111.053(a): the comptroller's published list of legal holidays. -/
  holiday : Holidays := noHolidays

/-- "the date on which the report, tax, or penalty is due", moved by § 111.053(a):
"the next day that is not a Saturday, Sunday, or legal holiday ... becomes the
due date". -/
def dueDate (f : Forfeiture) : Day := f.printedDue.rollPast fun d => isWeekend d || f.holiday d

/-- § 171.2515(b): the provisions "including Section 171.255, that apply to the
forfeiture of corporate privileges apply to the forfeiture of a taxable entity's
right to transact business". Added for reports originally due on or after
1 January 2008. -/
def s2515_b (f : Forfeiture) : Bool :=
  match f.form with
  | .corporation => true
  | .otherTaxableEntity => date 2008 1 1 ≤ dueDate f

/-- The forfeiture is one that § 171.255 attaches liability to. -/
def attaches (f : Forfeiture) : Bool :=
  s255_a_ground f.ground && !s259_260_excluded f.institution && s2515_b f

/-- A debt, by what fixes the day it is "created or incurred". -/
inductive DebtKind where
  /-- Under a contract made on `made`; payment or breach comes on `fallsDue`. -/
  | contract (made fallsDue : Day)
  /-- A penalty an agency may assess: the violation began on `began`, the order is `assessed`. -/
  | assessedPenalty (began assessed : Day)
  /-- A "tax or penalty imposed by this chapter on the corporation". -/
  | chapter171 (dueAndPayable : Day)
  | other (created : Day)
  deriving DecidableEq, Repr

structure Debt where
  kind : DebtKind
  amount : Cents
  /-- (a): "created or incurred in this state". -/
  inThisState : Bool := true
  /-- Bus. Orgs. Code § 152.304(a)(1), reached by (b): the claimant has agreed the
  partner is not liable. -/
  claimantAgreedOtherwise : Bool := false
  deriving DecidableEq, Repr

/-- The day a debt is "created or incurred". A contract debt is created when the
contract is made (**A choice:** see `CaseLaw.contractDebtDate`); an assessed
penalty when it is assessed (`CaseLaw.assessedPenaltyDebtDate_ruling`). -/
def createdOn : DebtKind → Day
  | .contract made _ => made
  | .assessedPenalty _ assessed => assessed
  | .chapter171 due => due
  | .other created => created

/-- (a): "before the corporate privileges are revived". With no revival the window
has no end. -/
def beforeRevival (f : Forfeiture) (d : Day) : Bool :=
  match f.revived with
  | none => true
  | some r => d < r

/-- § 171.255(a), first sentence: a debt "created or incurred in this state after
the date on which the report, tax, or penalty is due and before the corporate
privileges are revived". Both ends are strict. -/
def s255_a_first (f : Forfeiture) (x : Debt) : Bool :=
  x.inThisState && dueDate f < createdOn x.kind && beforeRevival f (createdOn x.kind)

/-- § 171.255(a), second sentence: "liability for any tax or penalty imposed by
this chapter on the corporation that becomes due and payable after the date of
the forfeiture". **A choice:** it is part of "the liability" of the first
sentence, so it too ends at revival (`CaseLaw.chapterTaxAfterRevival`). -/
def s255_a_second (f : Forfeiture) (x : Debt) : Bool :=
  match x.kind with
  | .chapter171 due => f.forfeited < due && beforeRevival f due
  | _ => false

/-- § 171.255(a): the debt is one a director or officer answers for. -/
def s255_a (f : Forfeiture) (x : Debt) : Bool :=
  attaches f && (s255_a_first f x || s255_a_second f x)

/-- A person's time as director or officer. -/
structure Office where
  director : Bool := false
  officer : Bool := false
  took : Day
  /-- The last day in office, if it has ended. -/
  lastDay : Option Day := none
  deriving DecidableEq, Repr

/-- "each director or officer of the corporation". **A choice:** a director or
officer on the day the debt is created or incurred (`CaseLaw.officeWhenCreated`). -/
def inOffice (o : Office) (d : Day) : Bool :=
  (o.director || o.officer) && o.took ≤ d &&
    match o.lastDay with
    | none => true
    | some l => d ≤ l

/-- What the director or officer shows under (c). -/
structure Shows where
  /-- (c)(1): "over the director's objection". -/
  overObjection : Bool := false
  /-- (c)(2): "without the director's knowledge". -/
  withoutKnowledge : Bool := false
  /-- (c)(2): "the exercise of reasonable diligence to become acquainted with the
  affairs of the corporation would not have revealed the intention to create the debt". -/
  diligenceWouldNotReveal : Bool := false
  deriving DecidableEq, Repr

/-- § 171.255(c): "not liable for a debt ... if the director or officer shows that
the debt was created or incurred: (1) over the director's objection; or (2)
without the director's knowledge and that ... reasonable diligence ... would not
have revealed the intention". **A choice:** "director's" in (1) and (2) means the
person asserting the defense, officer or director, as the opening words do
(`CaseLaw.officerObjection`). -/
def s255_c (s : Shows) : Bool :=
  s.overObjection || (s.withoutKnowledge && s.diligenceWouldNotReveal)

/-- The other reading of (c): the defenses that name "the director" are a
director's only. -/
def c_directorOnly (o : Office) (s : Shows) : Bool := o.director && s255_c s

/-- Bus. Orgs. Code § 152.304(b)(2): one admitted as a partner into an existing
partnership is not personally liable for an obligation that "relates to an action
taken or omission occurring before the partner's admission". Whether
§ 171.255(b) carries this to a director or officer is open: **A choice:** `liable`
does not apply it, and asks only for office when the debt is created
(`CaseLaw.actBeforeOffice`). This is what the other reading would free; the penalty
is the one kind of debt here that carries the day of the act.
(§ 152.304(b)(1) and (3), on obligations arising before admission or under earlier
contracts, match `inOffice` with `createdOn`.) -/
def b_actBeforeOffice (o : Office) : DebtKind → Bool
  | .assessedPenalty began _ => began < o.took
  | _ => false

/-- Whether this person is liable for this debt. -/
def liable (f : Forfeiture) (o : Office) (x : Debt) (s : Shows) : Bool :=
  s255_a f x && inOffice o (createdOn x.kind) && !s255_c s && !x.claimantAgreedOtherwise

/-- § 171.255(b): liable "in the same manner and to the same extent as if the
director or officer were a partner and the corporation were a partnership", and
partners "are jointly and severally liable for all obligations" (Bus. Orgs. Code
§ 152.304(a)): each liable person answers for the whole debt. -/
def s255_b (f : Forfeiture) (o : Office) (x : Debt) (s : Shows) : Cents :=
  if liable f o x s then x.amount else 0

/-- § 171.255(d): where charter and privileges are forfeited and revived, "the
liability under this section ... is not affected by the revival". What was owed
before the revival is owed after it. -/
def s255_d (liabilityIncurred : Cents) (_charterAndPrivilegesRevived : Bool) : Cents :=
  liabilityIncurred

/-- A report due Sunday 15 May 2022 is due Monday the 16th. -/
def example2022 : Forfeiture :=
  { ground := .noReport, printedDue := date 2022 5 15, forfeited := date 2022 9 30 }

def president : Office := { officer := true, took := date 2020 1 1 }

#guard dueDate example2022 == date 2022 5 16
#guard s255_a_ground .noPayment && !s255_a_ground .refusedExamination
#guard s259_260_excluded (.bankingCorporation true true) && !s259_260_excluded (.savingsAndLoan true false)
#guard s2515_b example2022
#guard !s2515_b { example2022 with form := .otherTaxableEntity, printedDue := date 2007 5 15 }
#guard attaches example2022 && !attaches { example2022 with institution := .bankingCorporation true true }
-- the due date itself is not "after" it; the next day is
#guard !s255_a example2022 ⟨.other (date 2022 5 16), 100_00, true, false⟩
#guard s255_a example2022 ⟨.other (date 2022 5 17), 100_00, true, false⟩
-- a debt on the day of revival is not "before" it
#guard !s255_a { example2022 with revived := some (date 2023 1 10) } ⟨.other (date 2023 1 10), 1, true, false⟩
#guard s255_a { example2022 with revived := some (date 2023 1 10) } ⟨.other (date 2023 1 9), 1, true, false⟩
-- a contract made before the due date, breached after it
#guard createdOn (.contract (date 2021 3 1) (date 2023 3 1)) == date 2021 3 1
#guard !s255_a example2022 ⟨.contract (date 2021 3 1) (date 2023 3 1), 5_000_00, true, false⟩
-- violations that began before, assessed after
#guard s255_a example2022 ⟨.assessedPenalty (date 2021 3 1) (date 2023 3 1), 5_000_00, true, false⟩
-- the second sentence reaches a later chapter 171 tax even if not incurred "in this state"
#guard s255_a_second example2022 ⟨.chapter171 (date 2023 5 15), 1_000_00, false, false⟩
#guard s255_c { overObjection := true } && s255_c { withoutKnowledge := true, diligenceWouldNotReveal := true }
#guard !s255_c { withoutKnowledge := true } && !s255_c { diligenceWouldNotReveal := true }
#guard s255_b example2022 president ⟨.other (date 2022 6 1), 900_00, true, false⟩ {} == 900_00
#guard s255_b example2022 president ⟨.other (date 2022 6 1), 900_00, true, true⟩ {} == 0
#guard s255_b example2022 { president with took := date 2022 7 1 } ⟨.other (date 2022 6 1), 900_00, true, false⟩ {} == 0
#guard s255_d 900_00 true == 900_00
-- an officer who takes office between the violation and the assessment
#guard liable example2022 { president with took := date 2023 1 1 }
  ⟨.assessedPenalty (date 2022 6 1) (date 2023 3 1), 5_000_00, true, false⟩ {}
#guard b_actBeforeOffice { president with took := date 2023 1 1 }
  (.assessedPenalty (date 2022 6 1) (date 2023 3 1))
#guard !b_actBeforeOffice president (.assessedPenalty (date 2022 6 1) (date 2023 3 1))

/-! ## 2. § 171.1012: cost of goods sold -/

/-- The introduction of the section: H.B. 3 (2006) and H.B. 3928 (2007) apply
"to a report originally due on or after" 1 January 2008. -/
def s1012_applies (reportDue : Day) : Bool := date 2008 1 1 ≤ reportDue

/-! ### (a): goods, production, tangible personal property -/

/-- Activities (a)(2) names, and two it does not. -/
inductive Activity where
  | construction | manufacture | development | mining | extraction | improvement
  | creation | raising | growth | installation | delivery | other
  deriving DecidableEq, Repr

/-- § 171.1012(a)(2): "'Production' means construction, manufacture, development,
mining, extraction, improvement, creation, raising, or growth." Before
1 September 2017 the list also had "installation". **A choice:** the older list is
applied to reports originally due before that date, though the amendment calls
itself a clarification (`CaseLaw.installationBeforeAmendment`). "Delivery" was never listed; the older "includes" left the
list open, but *Sunstate* (Tex. 2020) would not read delivery into it for 2008. -/
def s1012_a_2 (reportDue : Day) : Activity → Bool
  | .installation => reportDue < date 2017 9 1
  | .delivery | .other => false
  | _ => true

/-- What (a)(3) asks about a thing. -/
structure Property where
  real : Bool := false
  /-- "personal property": something subject to ownership. -/
  personalProperty : Bool := false
  /-- (a)(3)(A)(i): "can be seen, weighed, measured, felt, or touched or that is
  perceptible to the senses in any other manner". -/
  perceptible : Bool := false
  /-- (a)(3)(A)(ii): "films, sound recordings, ... books, and other similar property
  embodying words, ideas, concepts, images, or sound". -/
  work : Bool := false
  /-- (ii): "as costs are incurred ... it is intended" that a medium embodying it
  "will be mass-distributed ... in a form that is not substantially altered". -/
  massDistributionIntended : Bool := false
  /-- (ii): "or is reasonably likely". -/
  massDistributionLikely : Bool := false
  /-- (a)(3)(A)(iii): "a computer program, as defined by Section 151.0031". -/
  computerProgram : Bool := false
  intangible : Bool := false
  service : Bool := false
  deriving DecidableEq, Repr

/-- § 171.1012(a)(3)(A) and (B): (i), (ii) or (iii), and not "intangible property"
or "services". A program or mass-distributed work is taken in by (A) whatever its
medium, so (B)(i) does not take it out again. **A choice:** a physical copy of a
work that fails (ii) can still be (i) property (`CaseLaw.workUnderPerceptibility`). -/
def s1012_a_3 (p : Property) : Bool :=
  !p.service &&
    (p.computerProgram || (p.work && (p.massDistributionIntended || p.massDistributionLikely))
      || (p.personalProperty && p.perceptible && !p.intangible))

/-- § 171.1012(a)(1): "'Goods' means real or tangible personal property sold in
the ordinary course of business". "Sold" requires a transfer
(`CaseLaw.soldRequiresTransfer_ruling`). -/
def s1012_a_1 (p : Property) (transferred ordinaryCourse : Bool) : Bool :=
  (p.real || s1012_a_3 p) && transferred && ordinaryCourse

/-! ### (c): direct costs of acquiring or producing the goods -/

/-- The costs (c) lists, each with the condition its words put on it. Every
constructor means a **direct** cost "of acquiring or producing the goods": "labor",
"handling", "storage" and the rest are direct labor, handling and storage. Indirect
or administrative overhead, staff labor included, is not entered here but comes in
only under (f), with its four percent limit (`s1012_f`). -/
inductive Direct where
  /-- (1) -/
  | labor
  /-- (2) "materials that are an integral part of specific property produced" -/
  | integralMaterials
  /-- (3) "materials that are consumed in the ordinary course of performing production activities" -/
  | consumedMaterials
  /-- (4) "handling costs, including ... processing, assembling, repackaging, and inbound transportation" -/
  | handling
  /-- (5) "storage costs, ... subject to Subsection (e)" -/
  | storage
  /-- (6) depreciation, depletion and amortization "reported on the federal income
  tax return on which the report ... is based, to the extent associated with and
  necessary for the production of goods" -/
  | depreciation (onThatReturn neededForProduction : Bool)
  /-- (7) renting or leasing equipment, facilities or real property "directly used for the production" -/
  | rent (directlyUsed : Bool)
  /-- (8) repairing and maintaining them, "directly used for the production" -/
  | repair (directlyUsed : Bool)
  /-- (9) "research, experimental, engineering, and design activities directly related to the production" -/
  | research (directlyRelated : Bool)
  /-- (10) geological and geophysical costs "to identify and locate property that has
  the potential to produce minerals" -/
  | geological (toLocateMinerals : Bool)
  /-- (11) taxes on acquiring or producing material, or on "services that are a direct cost of production" -/
  | taxes (onMaterialOrDirectService : Bool)
  /-- (12) "producing or acquiring electricity sold" -/
  | electricity
  /-- (13) a contribution "to a partnership in which the taxable entity owns an
  interest" funding what would be its cost of goods sold, "only to the extent"
  related to goods distributed as goods-in-kind. -/
  | partnershipContribution (ownsInterest fundsPartnershipCogs : Bool)
      (relatedToGoodsInKind : Cents)
  /-- "all direct costs ..., including": a direct cost not in the list. -/
  | unlisted (directCostOfAcquiringOrProducing : Bool)
  deriving DecidableEq, Repr

/-- § 171.1012(c): "includes all direct costs of acquiring or producing the goods". -/
def s1012_c : Direct → Bool
  | .labor | .integralMaterials | .consumedMaterials | .handling | .storage | .electricity => true
  | .depreciation onReturn needed => onReturn && needed
  | .rent used | .repair used => used
  | .research related => related
  | .geological locate => locate
  | .taxes paid => paid
  | .partnershipContribution owns funds _ => owns && funds
  | .unlisted direct => direct

/-! ### (d): further costs "in relation to the taxable entity's goods" -/

inductive Related where
  /-- (1) -/
  | deterioration
  /-- (2) -/
  | obsolescence
  /-- (3) "spoilage and abandonment, including ... rework labor, reclamation, and scrap" -/
  | spoilage
  /-- (4) preproduction direct costs, "if the property is held for future production" -/
  | preproduction (heldForFutureProduction : Bool)
  /-- (5) "postproduction direct costs allocable to the property, including storage and handling" -/
  | postproduction
  /-- (6) insurance on plant, facility, machinery, equipment or materials "directly used in the production" -/
  | insuranceOnMeans (directlyUsed : Bool)
  /-- (7) "insurance on the produced goods" -/
  | insuranceOnGoods
  /-- (8) utilities "directly used in the production" -/
  | utilities (directlyUsed : Bool)
  /-- (9) quality control: warranty replacements, production inspection, repair of goods -/
  | qualityControl
  /-- (10) licensing or franchise costs for a right "directly associated with the goods produced" -/
  | licensing (directlyAssociated : Bool)
  deriving DecidableEq, Repr

/-- § 171.1012(d): "the cost of goods sold includes the following costs". -/
def s1012_d : Related → Bool
  | .deterioration | .obsolescence | .spoilage | .postproduction | .insuranceOnGoods
  | .qualityControl => true
  | .preproduction held => held
  | .insuranceOnMeans used | .utilities used => used
  | .licensing associated => associated

/-! ### (e): what cost of goods sold does not include -/

/-- The parts of a strike's cost that (e)(11) speaks of. -/
inductive StrikePart where
  | hiringReplacements
  | replacementWages
  | security
  | settlementLegalFees
  | otherStrikeExpense
  deriving DecidableEq, Repr

/-- A description in (e) that a cost answers to. -/
inductive Excluded where
  /-- (1) rent on property "not used for the production of the goods" -/
  | rentOf (usedForProduction : Bool)
  /-- (2) "selling costs, including employee expenses related to sales" -/
  | selling
  /-- (3) "distribution costs, including outbound transportation" -/
  | distribution
  /-- (4) -/
  | advertising
  /-- (5) -/
  | idleFacility
  /-- (6) -/
  | rehandling
  /-- (7), (8) bidding costs, for contracts awarded and not awarded -/
  | bidding (contractAwarded : Bool)
  /-- (9) "interest, including interest on debt ... to finance the production" -/
  | interest
  /-- (10) "income taxes, ... and franchise taxes that are assessed ... based on income" -/
  | taxOnIncome (assessedOnIncome : Bool)
  /-- (11) strike expenses -/
  | strike (part : StrikePart)
  /-- (12) "officers' compensation" -/
  | officersCompensation
  /-- (13) a facility "(A) located on property owned or leased by the federal
  government; and (B) managed or operated primarily to house members of the armed
  forces" -/
  | facility (onFederalProperty primarilyHousesMilitary : Bool)
  /-- (14) compensation to an "undocumented worker used for the production of goods",
  where (B) counts animal husbandry, crops and timber severance as goods. -/
  | workerPay (entitledToBePresent entitledToBeEmployed usedForProduction : Bool)
  deriving DecidableEq, Repr

/-- § 171.1012(e)(14)(A): "a person who is not lawfully entitled to be present and
employed in the United States". **A choice:** the worker must be entitled to both,
so one lawfully present but not allowed to work is undocumented
(`CaseLaw.presentButNotAuthorized`). -/
def s1012_e_14_A (entitledToBePresent entitledToBeEmployed : Bool) : Bool :=
  !(entitledToBePresent && entitledToBeEmployed)

/-- § 171.1012(e)(11): strike expenses, "including costs associated with hiring
employees to replace striking personnel, but not including the wages of the
replacement personnel, costs of security, and legal fees associated with settling
strikes". **A choice:** all three things after "but not including" are outside the
exclusion; the other reading carves out only the wages (`CaseLaw.strikeCarveOut`). -/
def s1012_e_11 : StrikePart → Bool
  | .hiringReplacements | .otherStrikeExpense => true
  | .replacementWages | .security | .settlementLegalFees => false

/-- § 171.1012(e): does this description keep the cost out? -/
def s1012_e : Excluded → Bool
  | .rentOf used => !used
  | .selling | .distribution | .advertising | .idleFacility | .rehandling | .bidding _
  | .interest | .officersCompensation => true
  | .taxOnIncome onIncome => onIncome
  | .strike part => s1012_e_11 part
  | .facility federal military => federal && military
  | .workerPay present employed used => s1012_e_14_A present employed && used

/-- Which list brings a cost in. -/
inductive Basis where
  | direct (cost : Direct)
  | related (cost : Related)
  deriving DecidableEq, Repr

structure Cost where
  basis : Basis
  /-- The descriptions of (e) that also fit this cost. -/
  alsoIs : List Excluded := []
  amount : Cents
  /-- (j): the part "funded by partner contributions and deducted under Subsection (c)(13)". -/
  fundedByPartners : Cents := 0
  deriving DecidableEq, Repr

def listed : Basis → Bool
  | .direct c => s1012_c c
  | .related r => s1012_d r

def excluded (c : Cost) : Bool := c.alsoIs.any s1012_e

/-- § 171.1012(c)(13), "only to the extent", and (j), "may not make a subtraction
... to the extent the cost of goods sold was funded by partner contributions". -/
def s1012_j (c : Cost) : Cents :=
  let within := match c.basis with
    | .direct (.partnershipContribution _ _ inKind) => min c.amount inKind
    | _ => c.amount
  within - c.fundedByPartners

/-- A cost that (c) or (d) brings in and (e) does not keep out, in the amount that counts. -/
def allowedCost (c : Cost) : Cents := if listed c.basis && !excluded c then s1012_j c else 0

/-! ### (f): indirect and administrative overhead -/

/-- § 171.1012(f): overhead the entity "can demonstrate" is allocable to acquiring
or producing goods, never costs (e) excludes, "except that the amount subtracted
may not exceed four percent of the taxable entity's total indirect or
administrative overhead costs, including all mixed service costs". **A choice:** the total on which the four percent is
figured includes overhead that (e) excludes (`CaseLaw.fourPercentBase`). -/
def s1012_f (allocableDemonstrated excludedAmongThem totalOverhead : Cents) : Cents :=
  min (allocableDemonstrated - excludedAmongThem) (totalOverhead * 4 / 100)

/-! ### (g): capitalize or expense -/

inductive Method where
  | capitalize
  | expense
  deriving DecidableEq, Repr

/-- What (g) asks about one cost on one report. -/
structure Timing where
  /-- "subject to Section 263A, 460, or 471, Internal Revenue Code". -/
  subjectToUniformRules : Bool := true
  method : Method
  capitalizedOnFederalReturn : Bool := false
  incurred : Day
  /-- "the first day of the period on which the report is based". -/
  periodStart : Day
  /-- The cost sits in ending inventory from a previous report. -/
  inPriorEndingInventory : Bool := false
  expensedOnPreviousReport : Bool := false
  deriving DecidableEq, Repr

/-- § 171.1012(g): whether the cost may be subtracted by the method chosen. An
entity that expenses may not subtract "a cost incurred before the first day of
the period", nor "any cost in ending inventory from a previous report". One that
capitalizes "may capitalize that cost in the same manner and to the same extent
that the taxable entity capitalized that cost on its federal income tax return",
so not one it did not capitalize there, and may not capitalize "a cost expensed
on a previous report". **A choice:** the closing words "or in accordance with
Subsections (c), (d), and (f)" do not let it capitalize a cost beyond the federal
return (`CaseLaw.capitalizeBeyondFederal`). -/
def s1012_g (t : Timing) : Bool :=
  !t.subjectToUniformRules ||
    match t.method with
    | .expense => t.periodStart ≤ t.incurred && !t.inPriorEndingInventory
    | .capitalize => t.capitalizedOnFederalReturn && !t.expensedOnPreviousReport

/-- § 171.1012(g): an entity that capitalizes "must capitalize each cost allowed
under this section that it capitalized on its federal income tax return". -/
def s1012_g_mustCapitalize (t : Timing) (allowed : Bool) : Bool :=
  t.subjectToUniformRules && t.method == .capitalize && allowed && t.capitalizedOnFederalReturn

/-! ### (i), (k-1): whose goods, and which goods -/

/-- What (i) and § 171.1014(d-1) ask about ownership. -/
structure Ownership where
  /-- (i): an owner on "all of the facts and circumstances, including the various
  benefits and burdens of ownership". -/
  onTheFacts : Bool := false
  /-- (i): goods "being manufactured or produced by the entity under a contract with
  the federal government, including any subcontracts". -/
  federalContract : Bool := false
  /-- § 171.1014(d-1): the goods "are owned by another member of the combined group". -/
  combinedMemberOwns : Bool := false
  deriving DecidableEq, Repr

/-- § 171.1012(i): "only if that entity owns the goods". -/
def s1012_i (o : Ownership) : Bool := o.onTheFacts || o.federalContract || o.combinedMemberOwns

inductive Furnished where
  | labor
  | materials
  /-- Equipment is not "materials" (*Sunstate*, n.10). -/
  | equipment
  deriving DecidableEq, Repr

/-- The projects (i) names: "construction, improvement, remodeling, repair, or
industrial maintenance (as the term "maintenance" is defined in 34 T.A.C. Section
3.357)". Maintenance that is not industrial is `other`. -/
inductive Project where
  | construction | improvement | remodeling | repair | industrialMaintenance | other
  deriving DecidableEq, Repr

structure Furnishing where
  what : Furnished
  project : Project
  /-- Furnished to a real property project, not merely to meet the entity's own
  obligation under a contract that the project depends on. -/
  toTheProject : Bool
  deriving DecidableEq, Repr

/-- § 171.1012(i): "furnishing labor or materials to a project for the
construction, improvement, remodeling, repair, or industrial maintenance ... of
real property is considered to be an owner of that labor or materials". See
`CaseLaw.furnishedToTheProject_ruling`. -/
def s1012_i_project (f : Furnishing) : Bool :=
  f.what != .equipment && f.project != .other && f.toTheProject

inductive Lessor where
  /-- (k-1)(1): "a motor vehicle rental or leasing company that remits a tax on
  gross receipts imposed under Section 152.026". -/
  | motorVehicle (remitsGrossRentalTax : Bool)
  /-- (k-1)(2) -/
  | heavyConstructionEquipment
  /-- (k-1)(3) -/
  | railcarRollingStock
  | other
  deriving DecidableEq, Repr

/-- § 171.1012(k-1): the "following taxable entities". -/
def s1012_k1 : Lessor → Bool
  | .motorVehicle remits => remits
  | .heavyConstructionEquipment | .railcarRollingStock => true
  | .other => false

/-- The ways a cost can be tied to goods. -/
inductive Route where
  | sale (p : Property) (transferred ordinaryCourse : Bool) (o : Ownership)
  /-- (i), second sentence: labor or materials furnished to a real property project. -/
  | project (f : Furnishing)
  /-- (k-1): "tangible personal property that the entity rents or leases in the ordinary course". -/
  | rental (who : Lessor) (p : Property) (ordinaryCourse : Bool) (o : Ownership)
  deriving DecidableEq, Repr

/-- Whether the entity may subtract costs tied to the goods this way. (k-1) does
away with the sale. **A choice:** it does not do away with the ownership that (i)
asks for, "Notwithstanding any other provision of this section" though it is, so a
lessor subletting property it does not own is not reached
(`CaseLaw.rentalWithoutOwnership`). -/
def reaches : Route → Bool
  | .sale p transferred ordinary o => s1012_a_1 p transferred ordinary && s1012_i o
  | .project f => s1012_i_project f
  | .rental who p ordinary o => s1012_k1 who && s1012_a_3 p && ordinary && s1012_i o

/-! ### (l)–(n): payments inside an affiliated group -/

/-- § 171.1012(l): a payment to a member of the affiliated group "not included in
the combined group" counts "only if it is a transaction made at arm's length". -/
def s1012_l (toAffiliateOutsideCombinedGroup atArmsLength : Bool) : Bool :=
  !toAffiliateOutsideCombinedGroup || atArmsLength

/-- § 171.1012(m): "the standard of conduct under which entities that are not
related parties and that have substantially equal bargaining power, each acting
in its own interest, would negotiate or carry out a particular transaction". It
is a standard of conduct, so related parties can meet it. -/
def s1012_m (asUnrelatedEqualsWouldDealIt : Bool) : Bool := asUnrelatedEqualsWouldDealIt

/-- § 171.1012(n): one "directly or indirectly owns or controls a controlling
interest in another entity", whether or not either is subject to this tax. -/
def s1012_n (ownsOrControlsDirectly ownsOrControlsIndirectly : Bool) : Bool :=
  ownsOrControlsDirectly || ownsOrControlsIndirectly

/-! ### The subtraction for one cost -/

/-- § 171.1012(b)–(e), (i), (j), (k-1), (l): what one cost listed by (c) or (d)
adds to cost of goods sold, for an entity that elects to subtract it. Two further
limits are separate tests and are **not** applied here: the overhead of (f)
(`s1012_f`), and the capitalize-or-expense bars of (g) (`s1012_g`), which turn on
the method and the report; a cost they bar is still counted by this function. -/
def s1012_b (elects : Bool) (reportDue : Day) (route : Route) (c : Cost)
    (toAffiliate atArmsLength : Bool) : Cents :=
  if elects && s1012_applies reportDue && reaches route && s1012_l toAffiliate (s1012_m atArmsLength)
  then allowedCost c else 0

/-! ### (k), (k-2), (k-3), (o), (t): the special rules -/

structure Lender where
  electsCogs : Bool
  lendingInstitution : Bool
  offersLoansToPublic : Bool
  /-- "engaged in lending to unrelated parties solely for agricultural production". -/
  onlyAgriculturalToUnrelated : Bool := false
  /-- "primarily engaged in an activity described by category 5932" of the 1987 SIC Manual. -/
  primarilyCategory5932 : Bool := false
  interestExpense : Cents
  deriving DecidableEq, Repr

/-- § 171.1012(k): "Notwithstanding any other provision", and so despite (e)(9),
a lending institution that lends to the public may subtract "an amount equal to
interest expense"; not one primarily in category 5932. Interest paid to an
affiliate outside the combined group is asked about under (l), so ask about it
apart from the rest. **A choice:** (l), which also opens "Notwithstanding any
other provision", limits (k) too (`CaseLaw.armsLengthAndLenderInterest`). -/
def s1012_k (l : Lender) (toAffiliate atArmsLength : Bool) : Cents :=
  if l.electsCogs && l.lendingInstitution
      && (l.offersLoansToPublic || l.onlyAgriculturalToUnrelated) && !l.primarilyCategory5932
      && s1012_l toAffiliate (s1012_m atArmsLength)
  then l.interestExpense else 0

inductive Process where
  /-- "physical or mechanical removal, separation, or treatment" -/
  | physicalOrMechanical
  /-- "chemical or biological transformation" -/
  | chemicalOrBiological
  deriving DecidableEq, Repr

/-- § 171.1012(k-3): "processing" is physical or mechanical work on the material
"after those materials are produced from the earth", not a chemical or biological
transformation. -/
def s1012_k3 (p : Process) (afterProducedFromEarth : Bool) : Bool :=
  p == .physicalOrMechanical && afterProducedFromEarth

structure Pipeline where
  /-- (k-2)(1): "owns or leases and operates the pipeline by which the product is
  transported for others". -/
  ownsOrLeases : Bool
  operates : Bool
  /-- The portion in question is product "to which the entity does not own title". -/
  portionNotOwned : Bool
  /-- (k-2)(2): "primarily engaged in gathering, storing, transporting, or
  processing" crude oil, natural gas, condensate and natural gas liquids. -/
  primarilyEngaged : Bool
  /-- "except for a refinery installation that manufactures finished petroleum products from crude oil". -/
  refinery : Bool := false
  deriving DecidableEq, Repr

inductive PipelineCost where
  | depreciation | operations | maintenance | otherCost
  deriving DecidableEq, Repr

/-- § 171.1012(k-2): such an entity may subtract "its depreciation, operations, and
maintenance costs allowed by this section related to the services provided",
"Notwithstanding Subsection (e)(3) or (i)". The other exclusions of (e) still
apply, and so does (l) to a payment to an affiliate outside the combined group.
For reports originally due on or after 1 January 2014. -/
def s1012_k2 (reportDue : Day) (p : Pipeline) (cost : PipelineCost)
    (alsoIs : List Excluded) (toAffiliate atArmsLength : Bool) : Bool :=
  date 2014 1 1 ≤ reportDue && p.ownsOrLeases && p.operates && p.portionNotOwned
    && p.primarilyEngaged && !p.refinery && cost != .otherCost
    && !(alsoIs.filter (· != .distribution)).any s1012_e
    && s1012_l toAffiliate (s1012_m atArmsLength)

inductive PrincipalActivity where
  | filmOrTvProduction
  /-- Broadcasting "under a television or radio broadcast license issued by the
  Federal Communications Commission and regulated under 47 C.F.R. Part 73 or 74". -/
  | licensedBroadcasting
  /-- "the distribution of tangible personal property described by Subsection (a)(3)(A)(ii)" -/
  | distributionOfWorks
  /-- "any combination of these activities" -/
  | combination
  /-- Showing films to an audience is neither production nor distribution
  (*Hegar v. American Multi-Cinema*, Tex. 2020). -/
  | exhibition
  | other
  deriving DecidableEq, Repr

/-- § 171.1012(o): the entities whose cost of goods sold includes "depreciation,
amortization, and other expenses directly related to the acquisition, production,
or use of the property, including expenses for the right to broadcast or use". -/
def s1012_o : PrincipalActivity → Bool
  | .filmOrTvProduction | .licensedBroadcasting | .distributionOfWorks | .combination => true
  | .exhibition | .other => false

/-- § 171.1012(t): a movie theater's costs of the "acquisition, production,
exhibition, or use of a film or motion picture". **A choice:** for reports
originally due on or after 1 September 2013, when it took effect; it is not
retroactive (`CaseLaw.movieTheaterNotRetroactive_ruling`), and the day that
divides reports is the file's reading (`CaseLaw.movieTheaterStart`). -/
def s1012_t (reportDue : Day) (movieTheater : Bool) : Bool :=
  date 2013 9 1 ≤ reportDue && movieTheater

/-- § 171.1012(o), (t): what a film cost adds. A payment to an affiliate outside
the combined group, such as a licence fee, must also pass (l), which applies
"Notwithstanding any other provision". **A choice:** it needs no sale or
ownership of the film, since both subsections count what is paid for the right
to use it (`CaseLaw.filmCostsWithoutOwnership`). **A choice:** the exclusions of
(e) still apply
(`CaseLaw.exclusionsReachFilmCosts`), and the subsections add film costs without
taking away the costs of other goods the entity sells
(`CaseLaw.filmRuleAndOtherGoods`). -/
def s1012_filmCost (elects : Bool) (reportDue : Day) (activity : PrincipalActivity)
    (movieTheater : Bool) (alsoIs : List Excluded) (amount : Cents)
    (toAffiliate atArmsLength : Bool) : Cents :=
  if elects && s1012_applies reportDue && (s1012_o activity || s1012_t reportDue movieTheater)
      && !alsoIs.any s1012_e && s1012_l toAffiliate (s1012_m atArmsLength)
  then amount else 0

/-! ### Examples -/

def widget : Property := { personalProperty := true, perceptible := true }
def owned : Ownership := { onTheFacts := true }
def widgetSale : Route := .sale widget true true owned
def reportDue2026 : Day := date 2026 5 15

#guard s1012_applies reportDue2026 && !s1012_applies (date 2007 5 15)
#guard s1012_a_2 reportDue2026 .manufacture && !s1012_a_2 reportDue2026 .installation
#guard s1012_a_2 (date 2016 5 16) .installation && !s1012_a_2 reportDue2026 .delivery
#guard s1012_a_3 widget && s1012_a_3 { computerProgram := true, intangible := true }
#guard s1012_a_3 { work := true, massDistributionLikely := true }
#guard !s1012_a_3 { work := true } && !s1012_a_3 { widget with service := true }
#guard s1012_a_1 widget true true && !s1012_a_1 widget false true
#guard s1012_a_1 { real := true } true true
#guard s1012_c .labor && !s1012_c (.depreciation true false) && !s1012_c (.unlisted false)
#guard s1012_d .spoilage && !s1012_d (.preproduction false)
#guard s1012_e_14_A true false && !s1012_e_14_A true true
#guard s1012_e_11 .hiringReplacements && !s1012_e_11 .replacementWages
#guard s1012_e (.rentOf false) && !s1012_e (.rentOf true) && !s1012_e (.facility true false)
#guard s1012_e (.bidding true) && s1012_e (.bidding false)
#guard allowedCost { basis := .direct .labor, amount := 500_00 } == 500_00
#guard allowedCost { basis := .direct .labor, alsoIs := [.officersCompensation], amount := 500_00 } == 0
#guard allowedCost { basis := .direct (.partnershipContribution true true 300_00), amount := 500_00 }
  == 300_00
#guard allowedCost { basis := .direct (.partnershipContribution false true 500_00), amount := 500_00 }
  == 0
#guard s1012_j { basis := .direct .labor, amount := 500_00, fundedByPartners := 200_00 } == 300_00
-- $1,000,000 of overhead: at most $40,000
#guard s1012_f 90_000_00 0 1_000_000_00 == 40_000_00
#guard s1012_f 30_000_00 5_000_00 1_000_000_00 == 25_000_00
#guard s1012_g { method := .expense, incurred := date 2025 1 1, periodStart := date 2025 1 1 }
#guard !s1012_g { method := .expense, incurred := date 2024 12 31, periodStart := date 2025 1 1 }
#guard s1012_g { method := .capitalize, capitalizedOnFederalReturn := true,
                 incurred := date 2025 1 1, periodStart := date 2025 1 1 }
-- not capitalized on the federal return, so not capitalized here
#guard !s1012_g { method := .capitalize, incurred := date 2025 1 1, periodStart := date 2025 1 1 }
#guard !s1012_g { method := .capitalize, capitalizedOnFederalReturn := true,
                  incurred := date 2025 1 1, periodStart := date 2025 1 1,
                  expensedOnPreviousReport := true }
#guard s1012_g_mustCapitalize { method := .capitalize, capitalizedOnFederalReturn := true,
                                incurred := date 2025 1 1, periodStart := date 2025 1 1 } true
#guard s1012_i { federalContract := true } && s1012_i { combinedMemberOwns := true } && !s1012_i {}
#guard s1012_i_project ⟨.labor, .repair, true⟩ && !s1012_i_project ⟨.equipment, .construction, true⟩
#guard !s1012_i_project ⟨.labor, .construction, false⟩
#guard s1012_k1 .railcarRollingStock && !s1012_k1 (.motorVehicle false)
#guard reaches widgetSale && reaches (.rental .heavyConstructionEquipment widget true owned)
#guard !reaches (.rental .other widget true owned)
#guard s1012_l false false && !s1012_l true false && s1012_l true true
#guard s1012_n false true && !s1012_n false false
#guard s1012_b true reportDue2026 widgetSale { basis := .direct .handling, amount := 70_00 } false false == 70_00
#guard s1012_b false reportDue2026 widgetSale { basis := .direct .handling, amount := 70_00 } false false == 0
#guard s1012_k ⟨true, true, true, false, false, 9_000_00⟩ false false == 9_000_00
#guard s1012_k ⟨true, true, true, false, true, 9_000_00⟩ false false == 0
#guard s1012_k ⟨true, true, false, true, false, 9_000_00⟩ false false == 9_000_00
#guard s1012_k ⟨true, true, true, false, false, 9_000_00⟩ true false == 0
#guard s1012_k ⟨true, true, true, false, false, 9_000_00⟩ true true == 9_000_00
#guard s1012_k3 .physicalOrMechanical true && !s1012_k3 .chemicalOrBiological true
#guard s1012_k2 reportDue2026 ⟨true, true, true, true, false⟩ .maintenance [.distribution]
  false false
#guard !s1012_k2 reportDue2026 ⟨true, true, true, true, true⟩ .maintenance [] false false
#guard !s1012_k2 (date 2013 5 15) ⟨true, true, true, true, false⟩ .maintenance [] false false
#guard !s1012_k2 reportDue2026 ⟨true, true, true, true, false⟩ .operations [] true false
#guard s1012_o .licensedBroadcasting && !s1012_o .exhibition
#guard s1012_t reportDue2026 true && !s1012_t (date 2009 5 15) true
#guard s1012_filmCost true reportDue2026 .exhibition true [] 80_00 false false == 80_00
#guard s1012_filmCost true reportDue2026 .exhibition false [] 80_00 false false == 0
#guard s1012_filmCost true reportDue2026 .filmOrTvProduction false [.interest] 80_00 false false == 0
-- a fee for the right to broadcast, paid to an affiliate outside the combined group
#guard s1012_filmCost true reportDue2026 .licensedBroadcasting false [] 80_00 true false == 0
#guard s1012_filmCost true reportDue2026 .licensedBroadcasting false [] 80_00 true true == 80_00

/-! ## 3. §§ 111.104–111.105: refunds -/

/-- § 111.104(a): the comptroller "shall credit the amount against any other amount
when due and payable by the taxpayer"; "The remainder of the amount, if any, may
be refunded". The first component is the credit that must be made, the second
what may be paid out of the appropriation. -/
def s104_a (erroneouslyCollected otherDue : Cents) : Cents × Cents :=
  (min erroneouslyCollected otherDue, erroneouslyCollected - otherDue)

inductive Claimant where
  /-- "the person who directly paid the tax to this state" -/
  | directPayer
  | attorneyOfPayer
  | assigneeOfPayer
  | successorOfPayer
  /-- One who bore the tax but paid it to a seller, not to the state. -/
  | paidItToAnother
  | other
  deriving DecidableEq, Repr

/-- § 111.104(b): a claim may be filed "only by the person who directly paid the
tax to this state or by the person's attorney, assignee, or other successor". -/
def s104_b : Claimant → Bool
  | .directPayer | .attorneyOfPayer | .assigneeOfPayer | .successorOfPayer => true
  | .paidItToAnother | .other => false

/-! ### The limitation period -/

/-- § 111.207(c): the taxpayer's "bankruptcy case commenced under Title 11". -/
structure Bankruptcy where
  commenced : Day
  /-- The day the case is dismissed or closed; `none` while it is pending. -/
  ended : Option Day := none
  deriving DecidableEq, Repr

/-- § 111.107(a)(3): whether the refund or credit is requested "under Chapter 162",
the motor fuel taxes, "except Section 162.126(f), 162.128(d), 162.228(f), or
162.230(d)". -/
inductive FuelRequest where
  | notUnderChapter162
  /-- Under one of the four excepted subsections, each of which keeps "the
  applicable limitation period as provided by Chapter 111". -/
  | exceptedSubsection
  /-- Any other request under Chapter 162. `inChapter162Time` is the finding that it
  is within the time Chapter 162 itself sets, which this file does not model. -/
  | otherUnderChapter162 (inChapter162Time : Bool)
  deriving DecidableEq, Repr

/-- What §§ 111.201–111.207 ask, for the tax and period claimed. -/
structure Period where
  /-- The last day the tax chapter requires payment, before any weekend rule. -/
  printedPaymentDay : Day
  holiday : Holidays := noHolidays
  /-- § 111.207(a): days that "are not considered" (protest suit, court or
  redetermination or refund hearing pending, felony indictment). Under (b) the
  first three count only for the issues contested. Days inside a bankruptcy are
  counted by `bankruptcy`, not here. -/
  tolledDays : Nat := 0
  /-- § 111.207(c). -/
  bankruptcy : Option Bankruptcy := none
  /-- § 111.107(a)(3). -/
  chapter162 : FuelRequest := .notUnderChapter162
  /-- § 111.203: the day a written extension agreement, made in time, runs to. -/
  agreedUntil : Option Day := none
  /-- § 111.205(a)(1): "with intent to evade the tax ... a false or fraudulent report". -/
  fraudulentReport : Bool := false
  /-- § 111.205(a)(2): "no report for the tax has been filed". -/
  noReportFiled : Bool := false
  /-- § 111.205(b): the tax as initially reported, and as corrected. -/
  reported : Cents := 0
  corrected : Cents := 0
  /-- § 111.206(d): the day a final determination of an agency or court, as in (a),
  became final, when the overpayment claimed results from it. -/
  outsideDeterminationFinal : Option Day := none
  /-- § 111.206(d): the day a deficiency determination issued under (c) became
  final, when the claim is for tax found due in it, for its items and period. -/
  resultingDeficiencyFinal : Option Day := none
  /-- § 111.104(c)(3): the day a jeopardy or deficiency determination covering the
  period became final. -/
  determinationFinal : Option Day := none

/-- GV § 311.014(b): a last day on a "Saturday, Sunday, or legal holiday" moves to
the next day that is none of these. -/
def extend (holiday : Holidays) (d : Day) : Day := d.rollPast fun x => isWeekend x || holiday x

/-- § 111.204: "the date that a tax is due and payable is the day after the last
day on which a payment is required"; that last day moves under § 111.053(a). -/
def s204 (p : Period) : Day := (extend p.holiday p.printedPaymentDay).plus 1

/-- § 111.205(b): "gross" error: the corrected tax exceeds the reported "by at
least 25 percent". -/
def s205_b (reported corrected : Cents) : Bool :=
  reported < corrected && 5 * reported ≤ 4 * corrected

/-- § 111.205(a): the comptroller "may assess a tax ... at any time". -/
def s205_a (p : Period) : Bool :=
  p.fraudulentReport || p.noReportFiled || s205_b p.reported p.corrected

/-- Four years "from the date that the tax becomes due and payable", without the
days of § 111.207(a): where the period would end with no bankruptcy. -/
def fourYearEnd (p : Period) : Day := (plusYears (s204 p) 4).plus p.tolledDays

/-- § 111.207(c): the case "suspends the running of the period ... until the
bankruptcy case is dismissed or closed", after which "the running of the period
resumes". A case commenced while the period is running (through `fourYearEnd`,
moved off a weekend or holiday by GV § 311.014) holds it from its commencement,
or from the start of the period if that is later, to the day it ends: that many
days. One commenced on the days so added counts from `fourYearEnd`. A case
commenced after the period ran out adds nothing. A pending case has no count yet
(`s207_c_pending`). -/
def s207_c_days (p : Period) : Nat :=
  match p.bankruptcy with
  | some ⟨commenced, some ended⟩ =>
    if commenced ≤ extend p.holiday (fourYearEnd p) then
      daysBetween ((commenced.later (s204 p)).earlier (fourYearEnd p)) ended
    else 0
  | _ => 0

/-- § 111.207(c): the period is suspended now, by a case still pending. -/
def s207_c_pending (p : Period) : Bool :=
  match p.bankruptcy with
  | some ⟨commenced, none⟩ => commenced ≤ extend p.holiday (fourYearEnd p)
  | _ => false

/-- §§ 111.201, 111.207, 111.203: the last day of the ordinary period, four years
"from the date that the tax becomes due and payable", without the tolled days and
the days of an ended bankruptcy, or the later day agreed in writing. While a
bankruptcy is pending there is no last day yet (`s207_c_pending`). **A choice:** a
claim on the last day is "before the expiration" (`CaseLaw.lastDayOfPeriod`).
**A choice:** the day agreed under § 111.203 is a fixed date, which a bankruptcy
does not move (`CaseLaw.bankruptcyAndAgreedDay`). -/
def s201 (p : Period) : Day :=
  let four := (fourYearEnd p).plus (s207_c_days p)
  extend p.holiday (match p.agreedUntil with
    | none => four
    | some a => four.later a)

/-- § 111.107(a): a refund may be requested "at any time before the expiration of
the period during which the comptroller may assess a deficiency ... and not
thereafter", unless (3) requested "under Chapter 162" outside four subsections of
it. Whether the request is within the period that governs it. **A choice:** a
bankruptcy's suspension of the time to assess (§ 111.207(c), which does not say
"refunded") lengthens the refund window with it
(`CaseLaw.bankruptcyAndRefundWindow`). **A choice:** where § 111.205 lets the
comptroller assess at any time, the words leave the refund window open too
(`CaseLaw.refundWindowWhenAssessmentUnlimited`). **A choice:** a Chapter 162
request outside the four subsections is timed by Chapter 162 alone
(`CaseLaw.chapter162Window`). -/
def s107_a (p : Period) (filed : Day) : Bool :=
  match p.chapter162 with
  | .otherUnderChapter162 inChapter162Time => inChapter162Time
  | _ => s205_a p || s207_c_pending p || filed ≤ s201 p

/-- § 111.206(d), first sentence: a claim for the overpayment "before the first
anniversary of the date the final determination becomes final". -/
def s206_d_first (p : Period) (filed : Day) : Bool :=
  match p.outsideDeterminationFinal with
  | none => false
  | some d => filed ≤ extend p.holiday ((plusYears d 1).minus 1)

/-- § 111.206(d), second sentence: "before the 180th day after the deficiency
determination becomes final". The 179th day is the last. -/
def s206_d_second (p : Period) (filed : Day) : Bool :=
  match p.resultingDeficiencyFinal with
  | none => false
  | some d => filed ≤ extend p.holiday (d.plus 179)

/-- § 111.104(c)(3), second period: "before the expiration of six months after a
jeopardy or deficiency determination becomes final". -/
def s104_c_3_sixMonths (p : Period) (filed : Day) : Bool :=
  match p.determinationFinal with
  | none => false
  | some d => filed ≤ extend p.holiday (plusMonths d 6)

/-- § 111.104(c)(3): within "the applicable limitation period as provided by this
code" or the six months, "whichever period expires later": in time if within
either. § 111.206(e): (d) shortens no other period. -/
def s104_c_3 (p : Period) (filed : Day) : Bool :=
  s107_a p filed || s206_d_first p filed || s206_d_second p filed || s104_c_3_sixMonths p filed

structure Claim where
  /-- (c)(1) -/
  written : Bool
  /-- (c)(2): "state fully and in detail each reason or ground". -/
  everyGroundInDetail : Bool
  filed : Day
  deriving DecidableEq, Repr

/-- § 111.104(c): "A claim for a refund must" be (1), (2) and (3). -/
def s104_c (p : Period) (c : Claim) : Bool :=
  c.written && c.everyGroundInDetail && s104_c_3 p c.filed

/-- § 111.107(b): no refiling "for the same transaction or item, tax type, period,
and ground or reason that was previously denied". -/
def s107_b (sameItem sameTaxType samePeriod sameGround previouslyDenied : Bool) : Bool :=
  !(previouslyDenied && sameItem && sameTaxType && samePeriod && sameGround)

/-- A jeopardy or deficiency determination under which tax claimed back was found due. -/
structure FoundDue where
  amount : Cents
  /-- The claim is for the tax payment period the determination was issued for. -/
  samePeriod : Bool
  deriving DecidableEq, Repr

/-- § 111.104(d), first sentence: a claim for tax found due "is limited to the
amount of tax, penalty, and interest and to the tax payment period for which the
determination was issued". -/
def s104_d (claimed : Cents) : Option FoundDue → Cents
  | none => claimed
  | some f => if f.samePeriod then min claimed f.amount else 0

/-- § 111.104(d), second sentence: failure to file a timely claim "is a waiver of
any demand against the state for an alleged overpayment". -/
def s104_d_waived (p : Period) (filed : Day) : Bool := !s104_c_3 p filed

/-- § 111.104(e): "all taxes and license fees collected or administered by the
comptroller, except the state property tax". -/
def s104_e (comptrollerCollectsOrAdministers stateProperty : Bool) : Bool :=
  comptrollerCollectsOrAdministers && !stateProperty

/-- What (f) asks of a person who collected the tax from others. -/
structure Collected where
  taxes : Cents
  interest : Cents := 0
  taxesReturned : Cents := 0
  interestReturned : Cents := 0
  deriving DecidableEq, Repr

/-- § 111.104(f): nothing "may be refunded to a person who has collected the taxes
from another person unless the person has refunded all the taxes and interest" to
that person. Penalties are not among what must be handed back. It speaks of
refunds, not of the credit of § 111.104(a). -/
def s104_f : Option Collected → Bool
  | none => true
  | some c => c.taxes ≤ c.taxesReturned && c.interest ≤ c.interestReturned

/-- § 111.105(a): a hearing if requested "on or before the 60th day after the date
the comptroller issues a letter denying the claim". -/
def s105_a (holiday : Holidays) (denialLetter requested : Day) : Bool :=
  requested ≤ extend holiday (denialLetter.plus 60)

/-- § 111.105(a): "entitled to 20 days' notice of the time and place". -/
def s105_a_notice (noticeGiven hearing : Day) : Bool := noticeGiven.plus 20 ≤ hearing

/-- § 111.105(d): the motion "must be written and assert each specific ground of
error. The amount of the refund sought must be set out". -/
def s105_d (written everySpecificGround amountSetOut : Bool) : Bool :=
  written && everySpecificGround && amountSetOut

/-- What may be refunded on a refund claim, §§ 111.104 and 111.107: nothing unless
the section, the claimant, the claim, (f) and § 111.107(b) allow it. A credit is
not computed: (f) does not speak of one. -/
def recoverable (covered : Bool) (who : Claimant) (p : Period) (c : Claim) (alreadyDenied : Bool)
    (collected : Option Collected) (claimed : Cents) (found : Option FoundDue) : Cents :=
  if covered && s104_b who && s104_c p c && !alreadyDenied && s104_f collected
  then s104_d claimed found else 0

/-- Payment was required by Friday 15 May 2020: due and payable the 16th. -/
def period2020 : Period := { printedPaymentDay := date 2020 5 15 }

def claimFiled (d : Day) : Claim := { written := true, everyGroundInDetail := true, filed := d }

#guard s104_a 500_00 200_00 == (200_00, 300_00) && s104_a 100_00 200_00 == (100_00, 0)
#guard s104_b .assigneeOfPayer && !s104_b .paidItToAnother
#guard s204 period2020 == date 2020 5 16
#guard s205_b 100_00 125_00 && !s205_b 100_00 124_99 && !s205_b 0 0
#guard s205_a { period2020 with noReportFiled := true }
-- 16 May 2024 is a Thursday
#guard s201 period2020 == date 2024 5 16
#guard s201 { period2020 with tolledDays := 30 } == date 2024 6 17
#guard s201 { period2020 with agreedUntil := some (date 2025 5 16) } == date 2025 5 16
#guard s107_a period2020 (date 2024 5 16) && !s107_a period2020 (date 2024 5 17)
-- a bankruptcy pending through all of 2021 adds its 365 days
#guard s201 { period2020 with bankruptcy := some ⟨date 2021 1 1, some (date 2022 1 1)⟩ }
  == date 2025 5 16
#guard s107_a { period2020 with bankruptcy := some ⟨date 2021 1 1, some (date 2022 1 1)⟩ }
  (date 2024 12 1)
-- one commenced before the tax was due counts only from the start of the period
#guard s207_c_days { period2020 with bankruptcy := some ⟨date 2020 1 1, some (date 2020 5 26)⟩ } == 10
-- one commenced after the period ran out adds nothing; one still pending holds it open
#guard s207_c_days { period2020 with bankruptcy := some ⟨date 2025 1 1, some (date 2026 1 1)⟩ } == 0
#guard !s107_a { period2020 with bankruptcy := some ⟨date 2025 1 1, none⟩ } (date 2025 2 1)
#guard s107_a { period2020 with bankruptcy := some ⟨date 2023 1 1, none⟩ } (date 2030 1 1)
-- four years end Sunday 19 May 2024: a case commenced Monday the 20th is still in time
#guard s201 { printedPaymentDay := date 2020 5 17,
              bankruptcy := some ⟨date 2024 5 20, some (date 2024 7 1)⟩ } == date 2024 7 1
-- motor fuel: Chapter 162's own time governs, except under the four subsections
#guard s107_a { period2020 with chapter162 := .otherUnderChapter162 true } (date 2026 1 1)
#guard !s107_a { period2020 with chapter162 := .exceptedSubsection } (date 2026 1 1)
#guard s206_d_first { period2020 with outsideDeterminationFinal := some (date 2026 3 2) } (date 2027 3 1)
#guard !s206_d_first { period2020 with outsideDeterminationFinal := some (date 2026 3 2) } (date 2027 3 2)
#guard s206_d_second { period2020 with resultingDeficiencyFinal := some (date 2026 1 1) } (date 2026 6 29)
#guard !s206_d_second { period2020 with resultingDeficiencyFinal := some (date 2026 1 1) } (date 2026 6 30)
-- after one determination the 180 days of § 111.206(d) end first; (c)(3) keeps the later period
#guard s104_c_3 { period2020 with resultingDeficiencyFinal := some (date 2026 1 1),
                                  determinationFinal := some (date 2026 1 1) } (date 2026 7 1)
#guard s104_c_3 { period2020 with determinationFinal := some (date 2025 1 15) } (date 2025 7 15)
#guard !s104_c_3 { period2020 with determinationFinal := some (date 2025 1 15) } (date 2025 7 16)
#guard s104_c period2020 (claimFiled (date 2023 1 5))
#guard !s104_c period2020 { claimFiled (date 2023 1 5) with everyGroundInDetail := false }
#guard s107_b true true true true false && !s107_b true true true true true && s107_b true true true false true
#guard s104_d 900_00 (some ⟨600_00, true⟩) == 600_00 && s104_d 900_00 (some ⟨600_00, false⟩) == 0
#guard s104_d_waived period2020 (date 2025 1 2)
#guard s104_e true false && !s104_e true true
#guard !s104_f (some { taxes := 100_00, taxesReturned := 99_99 }) && s104_f (some { taxes := 100_00, taxesReturned := 100_00 })
#guard s105_a noHolidays (date 2026 3 2) (date 2026 5 1) && !s105_a noHolidays (date 2026 3 2) (date 2026 5 2)
#guard s105_a_notice (date 2026 6 1) (date 2026 6 21) && !s105_a_notice (date 2026 6 2) (date 2026 6 21)
#guard s105_d true true true && !s105_d true true false
#guard recoverable true .directPayer period2020 (claimFiled (date 2023 1 5)) false none 250_00 none == 250_00
#guard recoverable true .paidItToAnother period2020 (claimFiled (date 2023 1 5)) false none 250_00 none == 0

/-! ## 4. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TX, "171.251"), (.TX, "171.252"), (.TX, "171.2515"), (.TX, "171.255"), (.TX, "171.259"),
   (.TX, "171.260"), (.TX, "171.1012"), (.TX, "171.1014"), (.TX, "151.0031"), (.TX, "152.026"),
   (.TX, "111.053"), (.TX, "111.104"), (.TX, "111.105"), (.TX, "111.107"), (.TX, "111.201"),
   (.TX, "111.203"), (.TX, "111.204"), (.TX, "111.205"), (.TX, "111.206"), (.TX, "111.207"),
   (.TX, "171.101"), (.TX, "171.253"), (.TX, "171.254"), (.TX, "171.258"), (.TX, "171.312"),
   (.TX, "171.313"), (.TX, "171.314"), (.TX, "111.0041"), (.TX, "111.106"),
   (.TX, "162.126"), (.TX, "162.128"), (.TX, "162.228"), (.TX, "162.230"),
   (.BO, "152.304"), (.BO, "152.306"), (.GV, "311.014")]

#guard citesExist cites

/-! ### § 171.255 -/

/-- A forfeiture only for refusing an examination makes nobody liable. -/
theorem no_liability_for_refusing_examination (f : Forfeiture) (o : Office) (x : Debt) (s : Shows)
    (h : f.ground = .refusedExamination) : s255_b f o x s = 0 := by
  simp [s255_b, liable, s255_a, attaches, s255_a_ground, h]

/-- **The tax whose non-payment caused the forfeiture is not itself reached.** It
is due on the due date, not "after" it, and not "after the date of the
forfeiture" either. -/
theorem original_tax_not_reached (f : Forfeiture) (x : Debt) (h : x.kind = .chapter171 (dueDate f))
    (hf : dueDate f ≤ f.forfeited) : s255_a f x = false := by
  have h1 : ¬ dueDate f < dueDate f := Nat.lt_irrefl _
  have h2 : ¬ f.forfeited < dueDate f := Nat.not_lt.mpr hf
  simp [s255_a, s255_a_first, s255_a_second, createdOn, h, h1, h2]

/-- Nothing created on or before the due date is reached by the first sentence. -/
theorem nothing_on_or_before_due (f : Forfeiture) (x : Debt) (h : createdOn x.kind ≤ dueDate f) :
    s255_a_first f x = false := by
  have h1 : ¬ dueDate f < createdOn x.kind := Nat.not_lt.mpr h
  simp [s255_a_first, h1]

/-- The window opens at the due date, not at the forfeiture: a debt created between
the two is reached. -/
theorem debts_before_forfeiture_reached (f : Forfeiture) (x : Debt) (ha : attaches f = true)
    (hs : x.inThisState = true) (hd : dueDate f < createdOn x.kind) (hr : f.revived = none) :
    s255_a f x = true := by
  simp [s255_a, s255_a_first, beforeRevival, ha, hs, hd, hr]

/-- (d): a later revival does not change liability for a debt created before it. -/
theorem revival_keeps_liability (f : Forfeiture) (o : Office) (x : Debt) (s : Shows) (r : Day)
    (hr : f.revived = none) (hx : createdOn x.kind < r)
    (hc : ∀ due, x.kind = .chapter171 due → due < r) :
    s255_b { f with revived := some r } o x s = s255_b f o x s := by
  have e : s255_a { f with revived := some r } x = s255_a f x := by
    have h2 : s255_a_second { f with revived := some r } x = s255_a_second f x := by
      unfold s255_a_second
      split
      · rename_i due hk
        simp [beforeRevival, hr, hc due hk]
      · rfl
    have h1 : s255_a_first { f with revived := some r } x = s255_a_first f x := by
      have hb : beforeRevival { f with revived := some r } (createdOn x.kind)
          = beforeRevival f (createdOn x.kind) := by simp [beforeRevival, hr, hx]
      unfold s255_a_first
      rw [hb]
      rfl
    have ha : attaches { f with revived := some r } = attaches f := rfl
    simp [s255_a, h1, h2, ha]
  simp [s255_b, liable, e]

/-- Either defense alone ends liability; neither half of (2) is a defense. -/
theorem defense_ends_liability (f : Forfeiture) (o : Office) (x : Debt) (s : Shows)
    (h : s255_c s = true) : s255_b f o x s = 0 := by
  simp [s255_b, liable, h]

/-- (c)(1) has two readings for an officer who is not a director. -/
theorem officer_objection_two_readings :
    s255_c { overObjection := true } ≠ c_directorOnly president { overObjection := true } := by
  decide

/-! ### § 171.1012 -/

/-- **(e) wins over (c) and (d)**: a cost that answers to an exclusion adds nothing,
whichever list would bring it in. -/
theorem excluded_adds_nothing (c : Cost) (e : Excluded) (he : e ∈ c.alsoIs) (hx : s1012_e e = true) :
    allowedCost c = 0 := by
  have : excluded c = true := List.any_eq_true.mpr ⟨e, he, hx⟩
  simp [allowedCost, this]

/-- A cost never adds more than its amount. -/
theorem allowedCost_le (c : Cost) : allowedCost c ≤ c.amount := by
  unfold allowedCost s1012_j
  split
  · split
    · exact Nat.le_trans (Nat.sub_le _ _) (Nat.min_le_left _ _)
    · exact Nat.sub_le _ _
  · exact Nat.zero_le _

/-- (f): never more than four percent of total overhead, nor more than is allocable. -/
theorem overhead_capped (a e total : Cents) :
    s1012_f a e total * 100 ≤ total * 4 ∧ s1012_f a e total ≤ a := by
  simp only [s1012_f, Cents]
  omega

/-- Services are never goods that can be sold. -/
theorem services_are_not_goods (p : Property) (h : p.service = true) (hr : p.real = false)
    (t o : Bool) : s1012_a_1 p t o = false := by
  simp [s1012_a_1, s1012_a_3, h, hr]

/-- (k) and (e)(9) meet: interest is excluded as a cost, and a lender to the public
may subtract it all the same. -/
theorem lender_interest_despite_e9 (l : Lender) (h1 : l.electsCogs = true)
    (h2 : l.lendingInstitution = true) (h3 : l.offersLoansToPublic = true)
    (h4 : l.primarilyCategory5932 = false) :
    s1012_e .interest = true ∧ s1012_k l false false = l.interestExpense := by
  simp [s1012_e, s1012_k, s1012_l, h1, h2, h3, h4]

/-- (l): a payment to an affiliate outside the combined group that is not at arm's
length adds nothing, as a cost, as a film cost or as a lender's interest. -/
theorem not_arms_length_adds_nothing (elects : Bool) (reportDue : Day) (route : Route)
    (c : Cost) (activity : PrincipalActivity) (movieTheater : Bool) (alsoIs : List Excluded)
    (amount : Cents) (l : Lender) :
    s1012_b elects reportDue route c true false = 0 ∧
      s1012_filmCost elects reportDue activity movieTheater alsoIs amount true false = 0 ∧
      s1012_k l true false = 0 := by
  simp [s1012_b, s1012_filmCost, s1012_k, s1012_l, s1012_m]

/-- (b)(2) of Bus. Orgs. Code § 152.304 would give a second answer for a penalty
assessed on an act done before the officer took office. -/
theorem act_before_office_two_answers :
    ∃ (o : Office) (x : Debt),
      liable example2022 o x {} = true ∧ b_actBeforeOffice o x.kind = true :=
  ⟨{ president with took := date 2023 1 1 },
   ⟨.assessedPenalty (date 2022 6 1) (date 2023 3 1), 5_000_00, true, false⟩, by decide⟩

/-! ### §§ 111.104–111.105 -/

/-- The credit and the possible refund together are the amount wrongly collected. -/
theorem credit_plus_remainder (a due : Cents) : (s104_a a due).1 + (s104_a a due).2 = a := by
  simp only [s104_a, Cents]
  omega

/-- "whichever period expires later": a determination never shortens the time. -/
theorem determination_never_shortens (p : Period) (filed : Day) (d : Option Day)
    (h : p.determinationFinal = none) (ht : s104_c_3 p filed = true) :
    s104_c_3 { p with determinationFinal := d } filed = true := by
  have hs : s104_c_3_sixMonths p filed = false := by simp [s104_c_3_sixMonths, h]
  simp only [s104_c_3, hs, Bool.or_false] at ht
  have e : s107_a { p with determinationFinal := d } filed = s107_a p filed ∧
      s206_d_first { p with determinationFinal := d } filed = s206_d_first p filed ∧
      s206_d_second { p with determinationFinal := d } filed = s206_d_second p filed :=
    ⟨rfl, rfl, rfl⟩
  simp only [s104_c_3, e.1, e.2.1, e.2.2, ht, Bool.true_or]

/-- An untimely claim recovers nothing. -/
theorem waived_recovers_nothing (covered : Bool) (who : Claimant) (p : Period) (c : Claim)
    (denied : Bool) (col : Option Collected) (amt : Cents) (found : Option FoundDue)
    (h : s104_d_waived p c.filed = true) :
    recoverable covered who p c denied col amt found = 0 := by
  have : s104_c_3 p c.filed = false := by simpa [s104_d_waived] using h
  simp [recoverable, s104_c, this]

namespace CaseLaw

/-- `createdOn`, `s255_a`. *Serna v. State*, 877 S.W.2d 516, 519 (Tex. App.—Austin
1994, writ denied), states that contract debts relate back to the contract, on the
way to deciding that a penalty debt does not; no ruling is recorded on that step. -/
def contractDebtDate : OpenQuestion where
  sections := [(.TX, "171.255")]
  question := "Under § 171.255(a), is a debt under a contract made on or before the due date, \
    for performance or breach after it, \"created or incurred\" when the contract is made?"
  assumed := "Yes: on the day the contract is made (`createdOn`)."

/-- `createdOn`, `s255_a`. -/
def assessedPenaltyDebtDate : OpenQuestion where
  sections := [(.TX, "171.255")]
  question := "Is a penalty an agency may assess \"created or incurred\" when the violation \
    begins or when the penalty is assessed?"
  assumed := "When it is assessed (`createdOn`)."

/-- `inOffice`, `liable`. -/
def officeWhenCreated : OpenQuestion where
  sections := [(.TX, "171.255")]
  question := "Under § 171.255(a), must a person have been a director or officer when the debt \
    was created or incurred?"
  assumed := "Yes (`inOffice`)."

/-- `s255_c`; the other reading is `c_directorOnly` (`officer_objection_two_readings`). -/
def officerObjection : OpenQuestion where
  sections := [(.TX, "171.255")]
  question := "§ 171.255(c) frees \"a director or officer\" who shows the debt was created over \
    \"the director's\" objection or without \"the director's\" knowledge. May an officer who is \
    not a director use these defenses?"
  assumed := "Yes (`s255_c`)."

/-- `s255_a_second`. -/
def chapterTaxAfterRevival : OpenQuestion where
  sections := [(.TX, "171.255")]
  question := "Does the second sentence of § 171.255(a), on chapter 171 taxes and penalties due \
    after the forfeiture, reach one that becomes due after the privileges are revived?"
  assumed := "No: it ends at revival, like the rest of the liability (`s255_a_second`)."

/-- `s255_b`. -/
def partnerStyleCollection : OpenQuestion where
  sections := [(.TX, "171.255"), (.BO, "152.306")]
  question := "Does \"in the same manner ... as if the director or officer were a partner\" \
    require a judgment against the corporation, unsatisfied for 90 days, before a creditor may \
    proceed against the director's property, as Bus. Orgs. Code § 152.306(b) does for partners?"
  assumed := "Not decided by this block: `s255_b` computes only the extent of liability, the \
    whole debt, and no condition on collecting it."

/-- `liable`; the other reading is `b_actBeforeOffice` (`act_before_office_two_answers`). -/
def actBeforeOffice : OpenQuestion where
  sections := [(.TX, "171.255"), (.BO, "152.304")]
  question := "Through § 171.255(b), is a director or officer free, as an admitted partner is \
    under Bus. Orgs. Code § 152.304(b)(2), of a debt that relates to an act or omission before \
    the person took office, though the debt is created during it?"
  assumed := "No: office when the debt is created or incurred is enough (`liable`)."

/-- `s1012_a_2`. -/
def installationBeforeAmendment : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "For a report originally due before 1 September 2017, is installation production, \
    as the earlier text of § 171.1012(a)(2) listed it, although H.B. 4002, which removed it, \
    calls itself a clarification of existing law?"
  assumed := "Yes: the earlier list applies to those reports (`s1012_a_2`)."

/-- `s1012_g`. -/
def capitalizeBeyondFederal : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "Under § 171.1012(g), may an entity subject to Internal Revenue Code § 263A, 460 or \
    471 capitalize a cost it did not capitalize on its federal return, as \"in accordance with \
    Subsections (c), (d), and (f)\"?"
  assumed := "No: it capitalizes only as it did on the federal return (`s1012_g`)."

/-- `reaches` on `Route.rental`. -/
def rentalWithoutOwnership : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "§ 171.1012(k-1) applies \"Notwithstanding any other provision\". May a rental \
    company subtract costs of property it rents out but does not own, despite § 171.1012(i)?"
  assumed := "No: ownership is still asked (`reaches`)."

/-- `s1012_k`. -/
def armsLengthAndLenderInterest : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "§ 171.1012(k) and (l) each apply \"Notwithstanding any other provision\". Is a \
    lender's interest paid to an affiliate outside its combined group, not at arm's length, \
    still subtracted under (k)?"
  assumed := "No: (l) limits it (`s1012_k`)."

/-- `s107_a`, `s207_c_days`. -/
def bankruptcyAndRefundWindow : OpenQuestion where
  sections := [(.TX, "111.207"), (.TX, "111.107")]
  question := "§ 111.207(c) has a bankruptcy case suspend the period for \"assessment or \
    collection\". Does it also lengthen the time to request a refund, which § 111.107(a) ends \
    with the period in which the comptroller may assess?"
  assumed := "Yes (`s107_a`)."

/-- `s201`. -/
def bankruptcyAndAgreedDay : OpenQuestion where
  sections := [(.TX, "111.207"), (.TX, "111.203")]
  question := "Does a bankruptcy case, which under § 111.207(c) suspends a period \"prescribed by \
    any section of this title\", also move the day to which the parties agreed in writing under \
    § 111.203?"
  assumed := "No: the agreed day stays as written (`s201`)."

/-- `s107_a` on `FuelRequest.otherUnderChapter162`. -/
def chapter162Window : OpenQuestion where
  sections := [(.TX, "111.107"), (.TX, "111.104")]
  question := "For a request under Chapter 162 outside the four subsections § 111.107(a)(3) \
    names, does Chapter 162's own time replace the general period altogether, so that a request \
    within the general period but late under Chapter 162 is out of time for § 111.104(c)(3)?"
  assumed := "Yes (`s107_a`)."

/-- `s1012_a_3`. -/
def workUnderPerceptibility : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "Is a physical copy of a work that fails the mass-distribution test of \
    § 171.1012(a)(3)(A)(ii) still tangible personal property under (A)(i)?"
  assumed := "Yes, if it is perceptible personal property (`s1012_a_3`)."

/-- `s1012_a_1`, `reaches`. -/
def soldRequiresTransfer : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "Does \"sold\" in § 171.1012(a)(1) require a transfer of property?"
  assumed := "Yes (`s1012_a_1`)."

/-- `s1012_i_project`. -/
def furnishedToTheProject : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "Under § 171.1012(i), is labor furnished \"to a project\" when the entity supplies \
    it to meet its own obligation and the real property project depends on it?"
  assumed := "No: it must be furnished to the real property project (`s1012_i_project`)."

/-- `s1012_k1`, `reaches`. -/
def k1OnlyOtherwiseAllowed : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "May a rental company under § 171.1012(k-1) subtract costs of its rental business \
    that (c), (d) and (f) would not allow a seller of goods?"
  assumed := "No: only costs the other provisions allow (`s1012_b` with `Route.rental`)."

/-- `s1012_e_11`. -/
def strikeCarveOut : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "In § 171.1012(e)(11), does \"but not including\" reach only the wages of \
    replacements, or also costs of security and legal fees for settling strikes?"
  assumed := "All three are outside the exclusion (`s1012_e_11`)."

/-- `s1012_e_14_A`. -/
def presentButNotAuthorized : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "Is a worker who is lawfully present but not authorized to work \"not lawfully \
    entitled to be present and employed\" under § 171.1012(e)(14)(A)?"
  assumed := "Yes (`s1012_e_14_A`)."

/-- `s1012_f`. -/
def fourPercentBase : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "Is the four percent of § 171.1012(f) figured on total overhead including costs \
    that (e) excludes?"
  assumed := "Yes: on \"total\" overhead (`s1012_f`)."

/-- `s1012_t`. -/
def movieTheaterNotRetroactive : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "§ 171.1012(t) was added in 2013 by an act that calls it a clarification. May a \
    movie theater rely on it for tax years before its enactment?"
  assumed := "No (`s1012_t`)."

/-- `s1012_t`. -/
def movieTheaterStart : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "§ 171.1012(t) took effect 1 September 2013 and is not retroactive. Which is the \
    first report it applies to?"
  assumed := "Reports originally due on or after 1 September 2013 (`s1012_t`)."

/-- `s1012_filmCost`. -/
def filmCostsWithoutOwnership : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "May an entity under § 171.1012(o) or (t) subtract costs of a film it neither \
    owns nor sells, despite subsections (a)(1) and (i)?"
  assumed := "Yes (`s1012_filmCost` asks for neither)."

/-- `s1012_filmCost`. -/
def exclusionsReachFilmCosts : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "Do the exclusions of § 171.1012(e) apply to the \"other expenses directly \
    related\" of (o) and the costs of (t)?"
  assumed := "Yes (`s1012_filmCost`)."

/-- `s1012_filmCost`. -/
def filmRuleAndOtherGoods : OpenQuestion where
  sections := [(.TX, "171.1012")]
  question := "§ 171.1012(o) and (t) say the cost of goods sold \"shall be\" the costs in \
    relation to the property or film. May such an entity also subtract the costs of other goods \
    it sells?"
  assumed := "Yes: other goods still come in under `s1012_b`; `s1012_filmCost` adds film costs."

/-- `s201`. -/
def lastDayOfPeriod : OpenQuestion where
  sections := [(.TX, "111.104"), (.TX, "111.201"), (.TX, "111.204")]
  question := "Is a refund claim filed on the fourth anniversary of the day the tax became due \
    and payable filed \"before the expiration\" of the limitation period?"
  assumed := "Yes (`s201`)."

/-- `s107_a`, `s104_c_3`. -/
def refundWindowWhenAssessmentUnlimited : OpenQuestion where
  sections := [(.TX, "111.107"), (.TX, "111.205")]
  question := "When § 111.205(a) lets the comptroller assess at any time, may a refund also be \
    requested at any time under § 111.107(a)?"
  assumed := "Yes (`s107_a`)."

/-- `s104_c_3_sixMonths`. -/
def sixMonthsForOtherItems : OpenQuestion where
  sections := [(.TX, "111.104")]
  question := "Does the six months of § 111.104(c)(3) after a determination serve a claim for \
    an overpayment that is not tax found due in the determination?"
  assumed := "Yes: (c)(3) is not limited to the amounts of (d) (`s104_c_3`)."

def contractDebtDate_ruling : Ruling contractDebtDate where
  citation := "Super Ventures, Inc. v. Chaudhry, 501 S.W.3d 121 (Tex. App.—Fort Worth 2016, no pet.)"
  opinion := 3218032
  court := .appeals
  words := "Cases interpreting section 171.255(a) as it relates to a breach of contract claim have \
    held that a debt is created or incurred when the contract in question was executed ... \
    Thus, the debt was created or incurred in August 2009."
  holding := "A contract debt is created or incurred when the contract is executed, so performance or \
    payment falling later does not move it. The case concerned a lease amendment signed after \
    the report was due, with payments running past revival; that a contract made on or before \
    the due date falls outside the liability is the converse of the rule and was not before \
    the court."
  changed := false
  currency := "§ 171.255 has not been amended since 1982. Taylor v. First Community Credit Union, 316 \
    S.W.3d 863 (Tex. App.—Houston [14th Dist.] 2010), dated breach-of-contract damages at the \
    breach, relying on a statutory definition of 'debt' repealed effective January 1, 2008. A \
    2016 Houston [14th Dist.] opinion noted that another court treats the repeal as reviving \
    relation back, and did not decide the point."

def assessedPenaltyDebtDate_ruling : Ruling assessedPenaltyDebtDate where
  citation := "Serna v. State, 877 S.W.2d 516, 519 (Tex. App.—Austin 1994, writ denied)"
  opinion := 2384823
  court := .appeals
  words := "Because this penalty is permissive, it does not exist until assessed. Therefore, \
    this corporate debt was “created” when the Railroad Commission assessed the fine on April \
    24, 1989, after Doer’s officers lost protection of the corporate shield in August 1987."
  holding := "A penalty an agency may assess is a debt created when it is assessed, not when \
    the violations began or when the operator took on the duty; the relation-back rule for \
    contracts does not apply to it."
  changed := false
  currency := "§ 171.255 has not been amended since its 1981 enactment. The penalty was one \
    under Natural Resources Code § 81.0531, which says a violator \"may\" be assessed."

def officeWhenCreated_ruling : Ruling officeWhenCreated where
  citation := "PACCAR Fin. Corp. v. Potter, 239 S.W.3d 879, 883 (Tex. App.—Dallas 2007, no pet.)"
  opinion := 2355899
  court := .appeals
  words := "We conclude the legislature intended that personal liability attaches only to those \
    directors and officers “of the corporation” at the time the debt is created or incurred."
  holding := "Only those who are directors or officers when the debt is created or incurred are liable. \
    Directors who resigned after the report was due but before the debt arose are not."
  changed := false
  currency := "171.255 is unchanged since 1982, so the opinion reads the current text."

theorem officerObjection_settled : Settled officerObjection := sorry
theorem chapterTaxAfterRevival_settled : Settled chapterTaxAfterRevival := sorry
theorem partnerStyleCollection_settled : Settled partnerStyleCollection := sorry
theorem workUnderPerceptibility_settled : Settled workUnderPerceptibility := sorry
theorem actBeforeOffice_settled : Settled actBeforeOffice := sorry
theorem installationBeforeAmendment_settled : Settled installationBeforeAmendment := sorry
theorem capitalizeBeyondFederal_settled : Settled capitalizeBeyondFederal := sorry
theorem rentalWithoutOwnership_settled : Settled rentalWithoutOwnership := sorry
theorem armsLengthAndLenderInterest_settled : Settled armsLengthAndLenderInterest := sorry
theorem bankruptcyAndRefundWindow_settled : Settled bankruptcyAndRefundWindow := sorry
theorem chapter162Window_settled : Settled chapter162Window := sorry
theorem bankruptcyAndAgreedDay_settled : Settled bankruptcyAndAgreedDay := sorry

def movieTheaterNotRetroactive_ruling : Ruling movieTheaterNotRetroactive where
  citation := "Hegar v. American Multi-Cinema, Inc., No. 17-0464 (Tex. Apr. 3, 2020)"
  opinion := 4522638
  court := .highest
  words := "Because this change was not retroactive, AMC cannot rely on subsection (t) to subtract \
    its costs of acquisition, exhibition, or use for the tax years in question."
  holding := "Subsection (t) widens which entities may subtract exhibition costs and is not \
    retroactive: a theater could not use it for tax years 2008 and 2009, before its 2013 \
    adoption. A footnote adds that nothing in the opinion precludes the theater from subtracting \
    them in tax years following the enactment; the opinion does not fix the first report it \
    reaches."
  changed := false
  currency := "Subsection (t) has not been amended since; the 2025 amendment to the section \
    changed only subsection (o)."

def soldRequiresTransfer_ruling : Ruling soldRequiresTransfer where
  citation := "Hegar v. American Multi-Cinema, Inc., No. 17-0464 (Tex. Apr. 3, 2020)"
  opinion := 4522638
  court := .highest
  words := "we hold that the term sold in subsection (a)(1) assumes its ordinary meaning and \
    thus requires a transfer."
  holding := "Goods must be transferred to be \"sold\". A theater's film exhibitions transfer \
    no tangible personal property and are not goods; for the years before subsection (t), \
    exhibition costs were not cost of goods sold."
  changed := false
  currency := "Subsection (a)(1) has not been amended since. Subsection (t), which the court \
    held not retroactive, and (k-1) and (i) reach some costs without a sale; the 2025 \
    amendment to (o) concerns broadcasting."

def furnishedToTheProject_ruling : Ruling furnishedToTheProject where
  citation := "Sunstate Equipment Co. v. Hegar, No. 17-0444 (Tex. Apr. 3, 2020)"
  opinion := 4522636
  court := .highest
  words := "Because Sunstate furnishes labor to fulfill its own obligations under its rental \
    agreements rather than furnishing the labor to another’s real property construction \
    project, it cannot be considered “an owner of that labor or materials” for purposes of \
    section 171.1012"
  holding := "Delivering and picking up rented construction equipment is not labor furnished \
    to a real property project; that the project depends on it is not enough."
  changed := false
  currency := "Subsection (i) is the text the court quoted; the later amendment to the section \
    (2025, subsection (o)) does not touch it."

def k1OnlyOtherwiseAllowed_ruling : Ruling k1OnlyOtherwiseAllowed where
  citation := "Sunstate Equipment Co. v. Hegar, No. 17-0444 (Tex. Apr. 3, 2020)"
  opinion := 4522636
  court := .highest
  words := "Therefore, we conclude that an entity subject to (k-1), such as Sunstate, may \
    subtract as COGS only those costs otherwise allowed by other provisions of section \
    171.1012."
  holding := "(k-1) lets rental companies subtract cost of goods sold without selling the \
    goods, but creates no new list of costs: delivery and pick-up costs stay out."
  changed := false
  currency := "Subsection (k-1) has not been amended since; the 2025 amendment to the section \
    changed only subsection (o)."

theorem strikeCarveOut_settled : Settled strikeCarveOut := sorry

def presentButNotAuthorized_statute : StatuteAnswer presentButNotAuthorized where
  citation := "Tex. Tax Code § 171.1012(e)(14)(A)"
  code := .TX
  sect := "171.1012"
  words := "\"undocumented worker\" means a person who is not lawfully entitled to be present and \
    employed in the United States"
  holding := "Yes. The worker must be lawfully entitled both to be present and to be employed. One who \
    may be present but may not work is not entitled to be present and employed."
  changed := false

theorem fourPercentBase_settled : Settled fourPercentBase := sorry
theorem movieTheaterStart_settled : Settled movieTheaterStart := sorry
theorem filmCostsWithoutOwnership_settled : Settled filmCostsWithoutOwnership := sorry
theorem exclusionsReachFilmCosts_settled : Settled exclusionsReachFilmCosts := sorry
theorem filmRuleAndOtherGoods_settled : Settled filmRuleAndOtherGoods := sorry
theorem lastDayOfPeriod_settled : Settled lastDayOfPeriod := sorry
theorem refundWindowWhenAssessmentUnlimited_settled :
    Settled refundWindowWhenAssessmentUnlimited := sorry
theorem sixMonthsForOtherItems_settled : Settled sixMonthsForOtherItems := sorry

end CaseLaw

end TxLaw.Rules.TX.FranchiseLiabilityAndRefunds
