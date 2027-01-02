import TxLaw.Rules.Core
import TxLaw.Rules.FA.SupportModificationAndSuitOrders

/-!
# Family Code §§ 3.402, 7.006, 9.008, 155.001, 263.404

Reimbursement between marital estates, agreements incident to divorce,
clarifying a property division, which court has continuing, exclusive
jurisdiction over a child, and a final order naming the department managing
conservator without terminating parental rights. From the official text as
downloaded (current through 2025).

**Modelled.**
- § 3.402(a)–(h), with the estates of § 3.401(4), the claims § 3.409 forbids and
  a waiver under § 3.410.
- § 7.006(a)–(c), with what makes a mediated settlement agreement binding under
  § 6.602(b), (c).
- § 9.008(a)–(d), with the limits of § 9.007(a) and (c), taken from
  `FA.SupportModificationAndSuitOrders`.
- § 155.001(a)–(d).
- § 263.404(a), (b).

**Dates and earlier texts.**
- § 3.402 was rewritten by H.B. 1547 (2023), whose § 6 applies it "to a claim
  for reimbursement that is pending in a trial court on the effective date of
  this Act or that is filed on or after that date" (1 September 2023:
  `text2023Governs`). The earlier text, for claims gone from the trial court
  before then, is not modelled.
- § 7.006(b) was amended by H.B. 559 (2019) to say that an agreement
  incorporated by reference need not be filed; the amendment reaches a decree
  whenever it was signed, so no date is asked.
- §§ 155.001(c) and 263.404(b) were amended by S.B. 206 (2015) (adding
  § 103.001(b) to the exceptions; dropping a factor about special needs and
  adding "has continuously expressed"). The texts before 1 September 2015 are
  not modelled.

**Not modelled.**
- § 3.402: what equity and good conscience require, what is nominal, what is
  reasonably necessary to manage separate property, and unjust enrichment: all
  findings. Nor §§ 3.404 (no ownership interest; when the claim matures), 3.406
  (equitable lien) and 7.007 (whether the decree recognizes the claim and how it
  is divided, on equitable principles).
- § 7.006: what is just and right; agreements for child support and
  conservatorship (§§ 154.124, 153.007); agreements at an informal settlement
  conference (§ 6.604, which has its own court review in (d) and (e));
  arbitration (§ 6.601); enforcing an approved agreement (§§ 9.001, 9.002).
- § 9.008: contempt itself, enforcing the original decree apart from the
  clarifying order, and what a reasonable time is.
- § 155.001: losing jurisdiction (§ 155.004, apart from what an adoption does
  under (b)(3)), keeping and exercising it (§§ 155.002, 155.003), transfer
  (§§ 155.005, 155.201; see `FA.ChildCustodyJurisdiction`), other states
  (Chapter 152), which order is "final", and where a suit under § 103.001(b) or
  Chapter 262 is properly filed beyond the county facts asked.
- § 263.404: the weight of the factors (the text gives none), the standard of
  proof, the bar of § 153.004, and the appeal (§ 263.405, see
  `FA.TerminationOrderAndBestInterest`).

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.ContinuingJurisdictionAndDivisionOrders

open TxLaw.Rules
open TxLaw.Rules.FA.SupportModificationAndSuitOrders (PostDecreeOrder Decree s9_007a s9_007c)

/-! ## 1. § 3.402: claim for reimbursement; offsets -/

/-- § 3.401(4): "Marital estate" means one of three estates. -/
inductive Estate where
  /-- (A): "the community property owned by the spouses together". -/
  | community
  /-- (B): "the separate property owned individually by the husband". -/
  | husbandSeparate
  /-- (C): "the separate property owned individually by the wife". -/
  | wifeSeparate
  deriving DecidableEq, Repr

def Estate.isSeparate : Estate → Bool
  | .community => false
  | _ => true

/-- How the conferring estate's property (or a spouse's work) was used:
the three cases of § 3.402(c). -/
inductive Use where
  /-- (c)(1): property used "to pay a debt, liability, or expense that in equity
  and good conscience should have been paid from the benefited estate's
  property". `shouldHaveBeenBenefiteds` is that finding; `paid` the amount. -/
  | payment (shouldHaveBeenBenefiteds : Bool) (paid : Cents)
  /-- (c)(2): property used "to make improvements on the benefited estate's
  real property". `enhancement` is the resulting rise in the value of that real
  property, as of the start of the trial; `cost` is what was spent. -/
  | improvement (cost enhancement : Cents)
  /-- (c)(3): "time, toil, talent, or effort to enhance the value of property of
  a spouse's separate estate". `value` is what that work was worth,
  `reasonablyNecessary` the part "reasonably necessary to manage and preserve
  the spouse's separate property", and `adequatelyCompensated` false where
  "the community marital estate did not receive adequate compensation". -/
  | effort (value reasonablyNecessary : Cents) (adequatelyCompensated : Bool)
  /-- Any other use. -/
  | other
  deriving DecidableEq, Repr

/-- One alleged benefit from one marital estate to another. -/
structure Transfer where
  conferring : Estate
  benefited : Estate
  use : Use
  deriving DecidableEq, Repr

/-- § 3.402(c): "the property of a marital estate confers a benefit on another
marital estate's property if" one of (1)–(3). For (3) the conferring estate is
the community, the estate that was not adequately compensated, and the
benefited one a spouse's separate estate. (c)(3) speaks of work used "to
enhance the value" and, unlike (c)(2), of no resulting rise in value.
Choices: no rise need be shown (`CaseLaw.effortNeedsActualEnhancement`), and a
use outside (1)–(3) confers no benefit (`CaseLaw.otherBenefits`). -/
def s3_402c (t : Transfer) : Bool :=
  t.conferring != t.benefited &&
    match t.use with
    | .payment should _ => should
    | .improvement _ enhancement => 0 < enhancement
    | .effort value necessary compensated =>
      t.conferring == .community && t.benefited.isSeparate && necessary < value && !compensated
    | .other => false

/-- § 3.402(d): the value of the benefit, "determined as of the date of the
trial's commencement": (1) "the amount of the debt, liability, or expense paid";
(2) "the enhancement in the value of the benefited estate's real property" (not
the cost); (3) "the value of the time, toil, talent, or effort beyond that which
was reasonably necessary". `none` when (c) finds no benefit. A choice for (3):
pay that was received but was not adequate is not subtracted
(`CaseLaw.compensationNotDeducted`). -/
def s3_402d (t : Transfer) : Option Cents :=
  if s3_402c t then
    match t.use with
    | .payment _ paid => some paid
    | .improvement _ enhancement => some enhancement
    | .effort value necessary _ => some (value - necessary)
    | .other => none
  else none

/-- § 3.409: "The court may not recognize a marital estate's claim for
reimbursement for" these. -/
inductive Nonreimbursable where
  /-- (1): "the payment of child support, alimony, or spousal maintenance". -/
  | supportOrMaintenance
  /-- (2): "the living expenses of a spouse or child of a spouse". -/
  | livingExpenses
  /-- (3): "contributions of property of a nominal value". -/
  | nominalContribution
  /-- (4): "the payment of a liability of a nominal amount". -/
  | nominalLiability
  /-- (5): "a student loan owed by a spouse". -/
  | studentLoan
  deriving DecidableEq, Repr

/-- What the spouse seeking reimbursement has shown. -/
structure Claim where
  transfer : Transfer
  /-- (b)(1): proved "that the spouse or both spouses used property of the
  marital estate to confer a benefit on the property of another marital
  estate". -/
  provedUse : Bool
  /-- (b)(2): proved "the value of the benefit". -/
  provedValue : Bool
  /-- (b)(3), (e): the court finds "unjust enrichment of the benefited estate
  will occur if the benefited estate is not required to reimburse". "a question
  for the court to decide". -/
  courtFindsUnjustEnrichment : Bool
  /-- § 3.409: which of its kinds the claim is for, if any. -/
  nonreimbursable : Option Nonreimbursable := none
  /-- § 3.410: waived, released, assigned or partitioned by a premarital or
  marital property agreement effective to do so. -/
  waivedByAgreement : Bool := false
  deriving DecidableEq, Repr

/-- § 3.402(a): "A claim for reimbursement exists when" property of one estate
is used to confer on another's "a benefit which, if not repaid, would result in
unjust enrichment to the benefited estate". -/
def s3_402a (c : Claim) : Bool := s3_402c c.transfer && c.courtFindsUnjustEnrichment

/-- § 3.402(b): the three things the spouse "must prove". -/
def s3_402b (c : Claim) : Bool :=
  c.provedUse && c.provedValue && c.courtFindsUnjustEnrichment

/-- May the court recognize the claim at all: it exists (a), is proved (b), is
not one § 3.409 forbids and has not been given up (§ 3.410). Whether the decree
then recognizes it is left to equitable principles (§§ 3.402(f), 7.007). -/
def mayRecognize (c : Claim) : Bool :=
  s3_402a c && s3_402b c && c.nonreimbursable.isNone && !c.waivedByAgreement

/-- § 3.402(f): "claims for reimbursement may be offset against each other if
the court determines it to be appropriate". What is left of a claim worth
`claim` against one worth `counter` running the other way. -/
def s3_402f (claim counter : Cents) (courtFindsAppropriate : Bool) : Cents :=
  if courtFindsAppropriate then claim - counter else claim

/-- § 3.402(g): the kinds of related benefit the conferring estate may have
received from the benefited one. "including": the list is not closed. -/
inductive RelatedBenefit where
  /-- (1): "the value of the use and enjoyment of the property by the conferring
  estate". `residence` is "a primary or secondary residence";
  `ownedByBenefited` that it is "owned wholly or partly" by the benefited
  estate. -/
  | useAndEnjoyment (residence ownedByBenefited : Bool)
  /-- (2): "income received by the conferring estate from the property of the
  benefited estate". -/
  | income
  /-- (3): "any reduction in the amount of any income tax obligation of the
  conferring estate" from deductions relating to the benefited property. -/
  | taxReduction
  | other
  deriving DecidableEq, Repr

structure Offset where
  kind : RelatedBenefit
  value : Cents
  /-- "any related benefit". -/
  related : Bool
  /-- (g), (h): "the other spouse proves" it; that party "has the burden of
  proof". -/
  proved : Bool
  deriving DecidableEq, Repr

/-- The exception in § 3.402(g)(1): "the separate marital estate of a spouse may
not claim an offset for use and enjoyment of a primary or secondary residence
owned wholly or partly by the separate marital estate against contributions made
by the community marital estate to the separate marital estate". -/
def residenceException (t : Transfer) (o : Offset) : Bool :=
  match o.kind with
  | .useAndEnjoyment residence owned =>
    residence && owned && t.benefited.isSeparate && t.conferring == .community
  | _ => false

/-- § 3.402(g), (h): may this benefit be set against the claim? -/
def s3_402g (t : Transfer) (o : Offset) : Bool :=
  o.related && o.proved && !residenceException t o

/-- The most the claim's value can be reduced by related benefits. The offset
"may" be made: equity decides, (f). -/
def availableOffset (t : Transfer) (os : List Offset) : Cents :=
  ((os.filter (s3_402g t)).map (·.value)).sum

/-- H.B. 1547 (2023), § 6: the present § 3.402 reaches a claim "pending in a
trial court on the effective date of this Act or that is filed on or after that
date". `leftTrialCourt` is the day it stopped being pending there, if it has.
**A choice:** a claim disposed of on 1 September 2023 itself is treated as
pending on that day (`CaseLaw.disposedOnEffectiveDay`). -/
def text2023Governs (filed : Day) (leftTrialCourt : Option Day) : Bool :=
  date 2023 9 1 ≤ filed || leftTrialCourt.all (fun d => date 2023 9 1 ≤ d)

/-! ## 2. § 7.006: agreement incident to divorce or annulment -/

/-- (a): what the agreement is about. -/
inductive Subject where
  /-- "the division of the property ... of the spouses". -/
  | propertyDivision
  /-- "and the liabilities of the spouses". -/
  | liabilities
  /-- "and maintenance of either spouse". -/
  | maintenance
  | other
  deriving DecidableEq, Repr

def Subject.covered : Subject → Bool
  | .other => false
  | _ => true

/-- § 6.602(b): what a mediated settlement agreement must have to be binding. -/
structure Mediated where
  /-- (1): says "in a prominently displayed statement ... that the agreement is
  not subject to revocation". -/
  irrevocabilityStatement : Bool
  /-- (2): "signed by each party". -/
  signedByEachParty : Bool
  /-- (3): an attorney "who is present at the time the agreement is signed". -/
  attorneyPresent : Bool
  signedByThatAttorney : Bool
  deriving DecidableEq, Repr

/-- § 6.602(b)(1)–(3). -/
def Mediated.meets (m : Mediated) : Bool :=
  m.irrevocabilityStatement && m.signedByEachParty &&
    (!m.attorneyPresent || m.signedByThatAttorney)

/-- (a): "binding under another rule of law". -/
inductive OtherRule where
  | none
  /-- A mediated settlement agreement under § 6.602. -/
  | mediated (m : Mediated)
  /-- Any other rule, found to bind the spouses. -/
  | otherwiseBinding
  deriving DecidableEq, Repr

def OtherRule.binds : OtherRule → Bool
  | .none => false
  | .mediated m => m.meets
  | .otherwiseBinding => true

/-- § 6.602(c): "a party is entitled to judgment on the mediated settlement
agreement notwithstanding ... another rule of law". -/
def OtherRule.entitledToJudgment : OtherRule → Bool
  | .mediated m => m.meets
  | _ => false

structure Agreement where
  /-- "in a suit for divorce or annulment". -/
  inDivorceOrAnnulmentSuit : Bool
  written : Bool
  subjects : List Subject
  otherRule : OtherRule := .none
  /-- A spouse has repudiated it, the court not yet having rendered. A revised
  agreement is a new `Agreement`. -/
  repudiated : Bool := false
  deriving DecidableEq, Repr

/-- (a), first sentence: is this an agreement the subsection authorizes? It
covers the terms on property, liabilities or maintenance. -/
def s7_006a (a : Agreement) : Bool :=
  a.inDivorceOrAnnulmentSuit && a.written && a.subjects.any Subject.covered

/-- (a), "before rendition of the divorce or annulment". `rendered` is the day of
rendition, if there has been one. A day does not order the events within it, so
for an act on the day of rendition `earlierThatDay` is the fact that it came
before the court rendered. -/
def beforeRendition (rendered : Option Day) (on_ : Day) (earlierThatDay : Bool) : Bool :=
  rendered.all fun r => decide (on_ < r) || (on_ == r && earlierThatDay)

/-- (a), second sentence: "may be revised or repudiated before rendition of the
divorce or annulment unless the agreement is binding under another rule of
law". -/
def mayReviseOrRepudiate (a : Agreement) (rendered : Option Day) (on_ : Day)
    (earlierThatDay : Bool) : Bool :=
  beforeRendition rendered on_ earlierThatDay && !a.otherRule.binds

/-- Is there still "the written agreement in a divorce or annulment" for (b) and
(c): one that (a) authorizes and that no spouse has repudiated with effect? A
repudiation of one "binding under another rule of law" has no effect. -/
def standingAgreement (a : Agreement) : Bool :=
  s7_006a a && !(a.repudiated && !a.otherRule.binds)

/-- What a court has found about the agreement's terms. -/
inductive Finding where
  | noneYet
  /-- (b): "just and right". -/
  | justAndRight
  /-- (c): "not just and right". -/
  | notJustAndRight
  deriving DecidableEq, Repr

/-- (b), first sentence: "If the court finds that the terms of the written
agreement in a divorce or an annulment are just and right, those terms are
binding on the court." -/
def s7_006bBindsCourt (a : Agreement) (f : Finding) : Bool :=
  standingAgreement a && f == .justAndRight

/-- (b), second sentence: "the court may set forth the agreement in full or
incorporate the agreement by reference in the final decree". -/
inductive DecreeForm where
  | setForthInFull
  | incorporatedByReference
  deriving DecidableEq, Repr

/-- (b), third sentence: an agreement incorporated by reference "is not required
to be filed with the court or the court clerk". For one set out in full the
sentence says nothing. -/
def s7_006bExcusesFiling (f : DecreeForm) : Bool := f == .incorporatedByReference

/-- (c): what the court "may" do. -/
inductive Step where
  | requestRevisedAgreement
  | setContestedHearing
  deriving DecidableEq, Repr

/-- (c): on a finding that "the terms of the written agreement in a divorce or
annulment are not just and right". Nothing opens against an agreement a party is
entitled to judgment on under § 6.602(c) (*Spiegel*,
`CaseLaw.mediatedNeedsApproval_ruling`). -/
def s7_006c (a : Agreement) (f : Finding) : List Step :=
  if standingAgreement a && f == .notJustAndRight && !a.otherRule.entitledToJudgment then
    [.requestRevisedAgreement, .setContestedHearing]
  else []

/-! ## 3. § 9.008: clarification order -/

/-- (a): who moved. -/
inductive Initiator where
  /-- "On the request of a party". -/
  | party
  /-- "or on the court's own motion". -/
  | court
  | nonparty
  deriving DecidableEq, Repr

/-- (a): where things stand with contempt when the order is rendered. -/
inductive Occasion where
  /-- "before a motion for contempt is made". -/
  | beforeMotionMade
  /-- "or heard". -/
  | beforeMotionHeard
  /-- "in conjunction with a motion for contempt". -/
  | withMotion
  /-- "or on denial of a motion for contempt". -/
  | onDenial
  /-- Later, after contempt has been granted: not in the list. -/
  | afterContemptGranted
  deriving DecidableEq, Repr

/-- § 9.008(a). -/
def s9_008a (who : Initiator) (when_ : Occasion) : Bool :=
  who != .nonparty && when_ != .afterContemptGranted

structure Clarification where
  who : Initiator
  when_ : Occasion
  /-- (b): the court finds "the original form of the division of property is not
  specific enough to be enforceable by contempt". -/
  findsNotSpecificEnough : Bool
  /-- What the order does, as § 9.007(a) asks. -/
  order : PostDecreeOrder
  /-- The decree, for the wait of § 9.007(c). -/
  decree : Decree
  rendered : Day
  /-- The day from which the order says it operates. -/
  effective : Day
  /-- (d): the last day the order allows for compliance, if it gives time. -/
  complyBy : Option Day
  /-- (d): that time is "reasonable". -/
  timeReasonable : Bool

/-- § 9.008(c): "The court may not give retroactive effect to a clarifying
order": it may not operate from before the day it is rendered. -/
def s9_008c (c : Clarification) : Bool := c.rendered ≤ c.effective

/-- May the clarifying order be rendered as it is: at a time (a) allows, on
(b)'s finding, without altering the division (§ 9.007(a)), after the wait of
§ 9.007(c), and with no retroactive effect (c). Choices: the finding of (b) is
needed for a clarifying order at each time (a) names
(`CaseLaw.clarificationNeedsFinding`). -/
def mayRenderClarification (c : Clarification) : Bool :=
  s9_008a c.who c.when_ && c.findsNotSpecificEnough && s9_007a c.order &&
    s9_007c c.decree c.rendered && s9_008c c

/-- § 9.008(d): "The court shall provide a reasonable time for compliance before
enforcing a clarifying order by contempt or in another manner". May it be
enforced on day `d`? Only once a reasonable time has been given and has run
out. -/
def s9_008d (c : Clarification) (d : Day) : Bool :=
  c.timeReasonable && c.complyBy.any (fun last => last < d)

/-! ## 4. § 155.001: acquiring continuing, exclusive jurisdiction -/

/-- A court of this state, by number. -/
abbrev CourtId := Nat

/-- The final orders § 155.001 distinguishes. -/
inductive FinalOrder where
  /-- (b)(1): "a voluntary or involuntary dismissal" of a suit affecting the
  parent-child relationship. -/
  | dismissal (voluntary : Bool)
  /-- (b)(2): in a parentage suit, "finding that an alleged or presumed father is
  not the father". `childWasSubject`: "the child was subject to the jurisdiction
  of the court or some other court in a suit affecting the parent-child
  relationship before" the parentage suit. -/
  | notTheFather (childWasSubject : Bool)
  /-- (b)(3): "a final order of adoption". -/
  | adoption
  /-- Any other final order. -/
  | other
  deriving DecidableEq, Repr

/-- (c): the ways another court has jurisdiction despite continuing, exclusive
jurisdiction. -/
inductive OtherRoute where
  /-- "as provided by this chapter": the finding that a provision of Chapter 155
  gives it. -/
  | chapter155
  /-- "Section 103.001(b)": "A suit in which adoption is requested", filed
  "in the county where the child resides or in the county where the petitioners
  reside". -/
  | adoptionSuit (inChildsOrPetitionersCounty : Bool)
  /-- "or Chapter 262": a suit by a governmental entity under that chapter. -/
  | chapter262
  deriving DecidableEq, Repr

def OtherRoute.applies : OtherRoute → Bool
  | .chapter155 => true
  | .adoptionSuit county => county
  | .chapter262 => true

/-- § 155.001(c): does `court` have jurisdiction of a suit about the child, when
`holder` is the court with continuing, exclusive jurisdiction, if any? With no
such court the subsection bars no one. -/
def s155_001c (holder : Option CourtId) (court : CourtId) (e : Option OtherRoute) : Bool :=
  holder.all (fun h => h == court || e.any OtherRoute.applies)

/-- Who has continuing, exclusive jurisdiction after `court` renders `order`
(`none`: a temporary or other non-final order), given who had it before.
(a): a court acquires it "on the rendition of a final order", except under (b):
a dismissal or non-paternity order creates none, and leaves what there was; after
an adoption a later suit is commenced "as though the child had not been the
subject of a suit for adoption or any other suit". A court without jurisdiction
under (c) acquires nothing. Choices: (b)(2)'s "except that the jurisdiction of
the court is not affected" saves what existed and gives the parentage court
nothing new (`CaseLaw.nonparentageException`); a court that renders a final
order under an exception in (c) acquires it, as (a) reads
(`CaseLaw.finalOrderUnderException`). -/
def s155_001 (holder : Option CourtId) (court : CourtId) (e : Option OtherRoute)
    (order : Option FinalOrder) : Option CourtId :=
  if s155_001c holder court e then
    match order with
    | none => holder
    | some (.dismissal _) => holder
    | some (.notTheFather _) => holder
    | some .adoption => none
    | some .other => some court
  else holder

/-- § 155.001(d): "Unless a final order has been rendered by a court of
continuing, exclusive jurisdiction, a subsequent suit shall be commenced as an
original proceeding." `holder` is that court after all the orders so far. -/
def s155_001d (holder : Option CourtId) : Bool := holder.isNone

/-! ## 5. § 263.404: the department as managing conservator without termination -/

structure Conservatorship where
  /-- (a)(1), for each parent: that parent's appointment "would not be in the
  best interest of the child because the appointment would significantly impair
  the child's physical health or emotional development". -/
  parentsWouldImpair : List Bool
  /-- (a)(2): it would be in the child's best interest "to appoint a relative of
  the child" managing conservator. -/
  relativeInBestInterest : Bool
  /-- (a)(2): "or another person". -/
  otherPersonInBestInterest : Bool
  deriving DecidableEq, Repr

/-- (a)(1). A choice: the finding must reach every parent, since § 153.131(a)
appoints "a parent" or "both parents" unless it is made
(`CaseLaw.everyParent`). -/
def s263_404a1 (c : Conservatorship) : Bool :=
  !c.parentsWouldImpair.isEmpty && c.parentsWouldImpair.all id

/-- (a)(2): "it would not be in the best interest of the child to appoint a
relative of the child or another person". -/
def s263_404a2 (c : Conservatorship) : Bool :=
  !(c.relativeInBestInterest || c.otherPersonInBestInterest)

/-- § 263.404(a): "The court may render" the order "if the court finds" (1) and
(2). -/
def s263_404a (c : Conservatorship) : Bool := s263_404a1 c && s263_404a2 c

structure Child where
  born : Day
  /-- "has expressed a strong desire against termination". -/
  expressedStrongDesireAgainstTermination : Bool
  /-- "has continuously expressed a strong desire against being adopted". -/
  continuouslyExpressedAgainstAdoption : Bool
  deriving DecidableEq, Repr

/-- (b)(1): "the child will reach 18 years of age in not less than three years".
A choice: counted from the day the court decides (`CaseLaw.whenAgeIsMeasured`).
-/
def s263_404b1 (c : Child) (asOf : Day) : Bool :=
  plusYears asOf 3 ≤ plusYears c.born 18

/-- (b)(2): "12 years of age or older and has expressed a strong desire against
termination or has continuously expressed a strong desire against being
adopted". Only the wish about adoption must be continuous. -/
def s263_404b2 (c : Child) (asOf : Day) : Bool :=
  plusYears c.born 12 ≤ asOf &&
    (c.expressedStrongDesireAgainstTermination || c.continuouslyExpressedAgainstAdoption)

/-- The factors of (b). -/
inductive Factor where
  | threeYearsToMajority
  | opposesTerminationOrAdoption
  /-- (3): "the needs and desires of the child". -/
  | needsAndDesires
  deriving DecidableEq, Repr

/-- (b): what "the court shall take ... into consideration" for this child: (1)
and (2) where their facts exist, (3) always. They are considerations, not
conditions. -/
def s263_404b (c : Child) (asOf : Day) : List Factor :=
  (if s263_404b1 c asOf then [.threeYearsToMajority] else []) ++
  (if s263_404b2 c asOf then [.opposesTerminationOrAdoption] else []) ++
  [.needsAndDesires]

/-! ## 6. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.FA, "3.401"), (.FA, "3.402"), (.FA, "3.404"), (.FA, "3.406"), (.FA, "3.409"),
   (.FA, "3.410"), (.FA, "7.006"), (.FA, "7.007"), (.FA, "6.601"), (.FA, "6.602"),
   (.FA, "6.604"), (.FA, "9.001"), (.FA, "9.002"), (.FA, "9.006"), (.FA, "9.007"),
   (.FA, "9.008"),
   (.FA, "101.026"), (.FA, "155.001"), (.FA, "155.002"), (.FA, "155.003"), (.FA, "155.004"),
   (.FA, "155.005"), (.FA, "155.201"), (.FA, "103.001"), (.FA, "262.002"), (.FA, "263.404"),
   (.FA, "263.405"), (.FA, "153.131"), (.FA, "153.004"), (.FA, "153.007"), (.FA, "154.124")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### § 3.402 -/

-- Community money pays a debt that should have come out of the wife's estate.
def debtPaid : Transfer := ⟨.community, .wifeSeparate, .payment true 20_000_00⟩
-- $80,000 spent on the husband's house raises its value by $50,000.
def newRoof : Transfer := ⟨.community, .husbandSeparate, .improvement 80_000_00 50_000_00⟩
-- Work worth $300,000 in the husband's separate business; $100,000 was needed to keep it up.
def business : Transfer := ⟨.community, .husbandSeparate, .effort 300_000_00 100_000_00 false⟩

#guard !Estate.community.isSeparate && Estate.wifeSeparate.isSeparate
#guard s3_402c debtPaid && s3_402d debtPaid == some 20_000_00
#guard s3_402c newRoof && s3_402d newRoof == some 50_000_00
#guard s3_402c business && s3_402d business == some 200_000_00
-- No rise in value, no benefit from an improvement.
#guard s3_402d ⟨.community, .husbandSeparate, .improvement 80_000_00 0⟩ == none
-- Adequately paid work, or no more work than upkeep needed, is no benefit.
#guard !s3_402c ⟨.community, .husbandSeparate, .effort 300_000_00 100_000_00 true⟩
#guard !s3_402c ⟨.community, .husbandSeparate, .effort 100_000_00 100_000_00 false⟩
-- A debt the conferring estate ought to have paid anyway confers nothing.
#guard !s3_402c ⟨.community, .wifeSeparate, .payment false 20_000_00⟩

def provedClaim : Claim :=
  { transfer := debtPaid, provedUse := true, provedValue := true,
    courtFindsUnjustEnrichment := true }

#guard s3_402a provedClaim && s3_402b provedClaim && mayRecognize provedClaim
#guard !s3_402a { provedClaim with courtFindsUnjustEnrichment := false }
#guard !s3_402b { provedClaim with provedValue := false }
#guard !mayRecognize { provedClaim with nonreimbursable := some .studentLoan }
#guard !mayRecognize { provedClaim with waivedByAgreement := true }

#guard s3_402f 50_000_00 20_000_00 true = 30_000_00
#guard s3_402f 50_000_00 20_000_00 false = 50_000_00
#guard s3_402f 20_000_00 50_000_00 true = 0

-- The husband cannot set the couple's use of his own house against the roof.
def livedThere : Offset := ⟨.useAndEnjoyment true true, 30_000_00, true, true⟩
def rent : Offset := ⟨.income, 10_000_00, true, true⟩

#guard residenceException newRoof livedThere && !s3_402g newRoof livedThere
#guard s3_402g newRoof rent
#guard availableOffset newRoof [livedThere, rent] = 10_000_00
-- Use of a separate-property house by the other separate estate is outside the exception.
#guard s3_402g ⟨.wifeSeparate, .husbandSeparate, .payment true 1_00⟩ livedThere
#guard !s3_402g newRoof { rent with proved := false }
#guard !s3_402g newRoof { rent with related := false }

#guard text2023Governs (date 2023 9 1) (some (date 2024 1 5))
#guard text2023Governs (date 2022 3 1) none
#guard text2023Governs (date 2022 3 1) (some (date 2023 9 1))
#guard !text2023Governs (date 2022 3 1) (some (date 2023 8 31))

/-- **No forbidden claim is ever recognized**, however well proved (§ 3.409). -/
theorem forbidden_never_recognized (c : Claim) (k : Nonreimbursable) :
    mayRecognize { c with nonreimbursable := some k } = false := by
  simp [mayRecognize]

/-- **For an improvement the cost does not matter**: only the rise in value
counts, (d)(2). -/
theorem improvement_cost_irrelevant (a b : Estate) (cost cost' e : Cents) :
    s3_402d ⟨a, b, .improvement cost e⟩ = s3_402d ⟨a, b, .improvement cost' e⟩ := rfl

/-- **An estate confers no benefit on itself.** -/
theorem no_self_benefit (a : Estate) (u : Use) : s3_402c ⟨a, a, u⟩ = false := by
  simp [s3_402c]

/-- **Only the community can be owed for work**, and only by a separate estate. -/
theorem effort_runs_to_community (a b : Estate) (v n : Cents) (k : Bool)
    (h : s3_402c ⟨a, b, .effort v n k⟩ = true) : a = .community ∧ b.isSeparate = true := by
  cases a <;> cases b <;> simp_all [s3_402c, Estate.isSeparate]

/-- **A separate estate's claim against the community is never within the
residence exception**: the exception runs one way only. -/
theorem residence_exception_one_way (t : Transfer) (o : Offset) (h : t.conferring ≠ .community) :
    residenceException t o = false := by
  unfold residenceException
  split <;> simp [h]

/-- A value is given exactly when (c) finds a benefit. -/
theorem value_iff_benefit (t : Transfer) : (s3_402d t).isSome = s3_402c t := by
  obtain ⟨a, b, u⟩ := t
  cases h : s3_402c ⟨a, b, u⟩
  · simp [s3_402d, h]
  · cases u with
    | other => simp [s3_402c] at h
    | _ => simp [s3_402d, h]

/-! ### § 7.006 -/

def signedMsa : Mediated := ⟨true, true, true, true⟩
def agreement : Agreement :=
  { inDivorceOrAnnulmentSuit := true, written := true, subjects := [.propertyDivision] }

#guard Subject.maintenance.covered && !Subject.other.covered
#guard signedMsa.meets && !({ signedMsa with signedByThatAttorney := false } : Mediated).meets
#guard ({ signedMsa with attorneyPresent := false, signedByThatAttorney := false } : Mediated).meets
#guard s7_006a agreement && !s7_006a { agreement with written := false }
#guard !s7_006a { agreement with subjects := [.other] }
#guard beforeRendition (some (date 2026 5 1)) (date 2026 5 1) true &&
  !beforeRendition (some (date 2026 5 1)) (date 2026 5 1) false &&
  !beforeRendition (some (date 2026 5 1)) (date 2026 5 2) true
#guard mayReviseOrRepudiate agreement none (date 2026 5 1) false
#guard mayReviseOrRepudiate agreement (some (date 2026 5 2)) (date 2026 5 1) false
-- on the day of rendition: before the court rendered, and after
#guard mayReviseOrRepudiate agreement (some (date 2026 5 1)) (date 2026 5 1) true
#guard !mayReviseOrRepudiate agreement (some (date 2026 5 1)) (date 2026 5 1) false
#guard !mayReviseOrRepudiate { agreement with otherRule := .mediated signedMsa } none (date 2026 5 1) false
#guard mayReviseOrRepudiate
  { agreement with otherRule := .mediated { signedMsa with irrevocabilityStatement := false } }
  none (date 2026 5 1) false
#guard standingAgreement agreement && !standingAgreement { agreement with repudiated := true } &&
  standingAgreement { agreement with repudiated := true, otherRule := .mediated signedMsa }
#guard s7_006bBindsCourt agreement .justAndRight && !s7_006bBindsCourt agreement .noneYet
#guard !s7_006bBindsCourt { agreement with repudiated := true } .justAndRight &&
  !s7_006bBindsCourt { agreement with written := false } .justAndRight
#guard s7_006c { agreement with written := false, inDivorceOrAnnulmentSuit := false }
  .notJustAndRight = []
#guard s7_006c { agreement with repudiated := true } .notJustAndRight = []
#guard s7_006bExcusesFiling .incorporatedByReference && !s7_006bExcusesFiling .setForthInFull
#guard s7_006c agreement .notJustAndRight = [.requestRevisedAgreement, .setContestedHearing]
#guard s7_006c agreement .justAndRight = []
#guard s7_006c { agreement with otherRule := .mediated signedMsa } .notJustAndRight = []

/-- **An agreement never both binds the court and opens (c).** -/
theorem binds_and_c_exclusive (a : Agreement) (f : Finding) (h : s7_006bBindsCourt a f = true) :
    s7_006c a f = [] := by
  cases f <;> simp_all [s7_006bBindsCourt, s7_006c]

/-- **An effective repudiation leaves (b) and (c) nothing to act on.** -/
theorem repudiated_neither (a : Agreement) (f : Finding) (h : a.repudiated = true)
    (hb : a.otherRule.binds = false) : s7_006bBindsCourt a f = false ∧ s7_006c a f = [] := by
  simp [s7_006bBindsCourt, s7_006c, standingAgreement, h, hb]

/-- **After the day of rendition no one may repudiate** under (a). -/
theorem no_repudiation_after_rendition (a : Agreement) (r d : Day) (e : Bool) (h : r < d) :
    mayReviseOrRepudiate a (some r) d e = false := by
  have h1 : ¬ d < r := Nat.not_lt.mpr (Nat.le_of_lt h)
  have h2 : d ≠ r := fun he => Nat.lt_irrefl r.n (he ▸ h)
  simp [mayReviseOrRepudiate, beforeRendition, h1, h2]

/-! ### § 9.008 -/

def decree : Decree := { judgmentSigned := date 2026 1 5 }

def clarification : Clarification :=
  { who := .party, when_ := .beforeMotionMade, findsNotSpecificEnough := true,
    order := ⟨true, false⟩, decree := decree, rendered := date 2026 3 2,
    effective := date 2026 3 2, complyBy := some (date 2026 4 1), timeReasonable := true }

#guard s9_008a .court .onDenial && !s9_008a .nonparty .withMotion
#guard !s9_008a .party .afterContemptGranted
#guard s9_008c clarification && !s9_008c { clarification with effective := date 2026 3 1 }
#guard mayRenderClarification clarification
#guard !mayRenderClarification { clarification with findsNotSpecificEnough := false }
#guard !mayRenderClarification { clarification with order := ⟨true, true⟩ }
-- Signed 5 January: 3 February is too soon under § 9.007(c), 4 February will do.
#guard !mayRenderClarification
  { clarification with rendered := date 2026 2 3, effective := date 2026 2 3 }
#guard mayRenderClarification
  { clarification with rendered := date 2026 2 4, effective := date 2026 2 4 }
#guard !s9_008d clarification (date 2026 4 1) && s9_008d clarification (date 2026 4 2)
#guard !s9_008d { clarification with complyBy := none } (date 2027 1 1)
#guard !s9_008d { clarification with timeReasonable := false } (date 2026 4 2)

/-- **A retroactive clarifying order may never be rendered** as such, (c). -/
theorem no_retroactive_order (c : Clarification) (h : c.effective < c.rendered) :
    mayRenderClarification c = false := by
  have : ¬ c.rendered ≤ c.effective := Nat.not_le.mpr h
  simp [mayRenderClarification, s9_008c, this]

/-- **An order that gives no time to comply is never enforceable as it stands**, (d). -/
theorem no_time_no_enforcement (c : Clarification) (d : Day) (h : c.complyBy = none) :
    s9_008d c d = false := by
  simp [s9_008d, h]

/-! ### § 155.001 -/

#guard OtherRoute.applies .chapter262 && !OtherRoute.applies (.adoptionSuit false)
#guard s155_001c none 1 none && s155_001c (some 1) 1 none && !s155_001c (some 1) 2 none
#guard s155_001c (some 1) 2 (some .chapter262) && s155_001c (some 1) 2 (some (.adoptionSuit true))
#guard s155_001 none 1 none (some .other) = some 1
#guard s155_001 none 1 none none = none
#guard s155_001 none 1 none (some (.dismissal true)) = none
#guard s155_001 none 1 none (some (.notTheFather false)) = none
#guard s155_001 (some 1) 1 none (some (.notTheFather true)) = some 1
#guard s155_001 (some 1) 2 (some (.adoptionSuit true)) (some .adoption) = none
#guard s155_001 (some 1) 2 none (some .other) = some 1
#guard s155_001 (some 1) 2 (some .chapter262) (some .other) = some 2
#guard s155_001d none && !s155_001d (some 1)

/-- **A dismissal, involuntary or not, never changes who has jurisdiction.** -/
theorem dismissal_changes_nothing (h : Option CourtId) (c : CourtId) (e : Option OtherRoute)
    (v : Bool) : s155_001 h c e (some (.dismissal v)) = h := by
  simp [s155_001]

/-- **A court shut out by (c) acquires nothing**, whatever it signs. -/
theorem no_jurisdiction_no_acquisition (h c : CourtId) (o : Option FinalOrder) (hne : h ≠ c) :
    s155_001 (some h) c none o = some h := by
  simp [s155_001, s155_001c, hne]

/-- **After an adoption the next suit is an original one.** -/
theorem after_adoption_original (h : Option CourtId) (c : CourtId) (e : Option OtherRoute)
    (hj : s155_001c h c e = true) : s155_001d (s155_001 h c e (some .adoption)) = true := by
  simp [s155_001, s155_001d, hj]

/-! ### § 263.404 -/

def bothImpair : Conservatorship := ⟨[true, true], false, false⟩

#guard s263_404a1 bothImpair && s263_404a2 bothImpair && s263_404a bothImpair
#guard !s263_404a1 ⟨[true, false], false, false⟩
#guard !s263_404a2 ⟨[true], true, false⟩ && !s263_404a2 ⟨[true], false, true⟩

def teen : Child := ⟨date 2012 6 15, true, false⟩

-- Fifteenth birthday: exactly three years to 18. The next day, less.
#guard s263_404b1 teen (date 2027 6 15) && !s263_404b1 teen (date 2027 6 16)
-- Twelfth birthday.
#guard s263_404b2 teen (date 2024 6 15) && !s263_404b2 teen (date 2024 6 14)
#guard !s263_404b2 { teen with expressedStrongDesireAgainstTermination := false } (date 2026 1 1)
#guard s263_404b teen (date 2026 1 1) =
  [.threeYearsToMajority, .opposesTerminationOrAdoption, .needsAndDesires]
#guard s263_404b teen (date 2029 1 1) = [.opposesTerminationOrAdoption, .needsAndDesires]

/-- **The needs and desires of the child are always considered**, (b)(3). -/
theorem needs_always (c : Child) (d : Day) : Factor.needsAndDesires ∈ s263_404b c d := by
  simp [s263_404b]

/-- **A finding about only one of two parents is not enough**, as read here. -/
theorem one_parent_not_enough (r o : Bool) : s263_404a ⟨[true, false], r, o⟩ = false := by
  cases r <;> cases o <;> rfl

namespace CaseLaw

/-- `s3_402c`. -/
def effortNeedsActualEnhancement : OpenQuestion where
  sections := [(.FA, "3.402")]
  question := "Under § 3.402(c)(3), must the separate property's value actually have risen, as \
    (c)(2) requires for improvements, or is it enough that the work was used to enhance it?"
  assumed := "No rise need be shown (`s3_402c`)."

/-- `s3_402c`. -/
def otherBenefits : OpenQuestion where
  sections := [(.FA, "3.402")]
  question := "§ 3.402(c) says a benefit is conferred 'if' one of three things happened. Can a \
    use of property outside the three support a claim under (a)?"
  assumed := "No (`s3_402c`)."

/-- `s3_402d`. -/
def compensationNotDeducted : OpenQuestion where
  sections := [(.FA, "3.402")]
  question := "Where the community was paid something, but not adequately, for a spouse's work, \
    is the pay subtracted from the value measured by § 3.402(d)(3)?"
  assumed := "No: the measure is the work beyond what was reasonably necessary (`s3_402d`); pay \
    received may still be weighed as an offset or on equitable principles."

/-- `text2023Governs`. -/
def disposedOnEffectiveDay : OpenQuestion where
  sections := [(.FA, "3.402")]
  question := "Was a claim for reimbursement that left the trial court on 1 September 2023 itself \
    'pending in a trial court on the effective date' of H.B. 1547, so that the present § 3.402 \
    reaches it?"
  assumed := "Yes (`text2023Governs`)."

/-- `s7_006c`. -/
def mediatedNeedsApproval : OpenQuestion where
  sections := [(.FA, "7.006"), (.FA, "6.602")]
  question := "Must a mediated settlement agreement that meets § 6.602 still be approved by the \
    court, as § 7.006 agreements are, before it binds the spouses?"
  assumed := "No: it binds without approval (`mayReviseOrRepudiate`, `s7_006c`)."

def mediatedNeedsApproval_ruling : Ruling mediatedNeedsApproval where
  citation := "Spiegel v. KLRU Endowment Fund, 228 S.W.3d 237, 241 (Tex. App.—Austin 2007)"
  opinion := 2357447
  court := .appeals
  words := "Section 6.602 of the family code, in contrast, allows spouses to enter into settlement \
    agreements that are immediately binding and do not require the approval of the court."
  holding := "A § 6.602 agreement binds when signed and needs no court approval, unlike a § 7.006 \
    agreement, which may be repudiated until rendition and must be approved; it was enforceable \
    although a spouse died before any decree."
  changed := false
  currency := "§ 6.602 has not been amended since 1999. § 7.006 was amended in 2019 only as to \
    filing an agreement incorporated by reference, in (b); (a), which the court quotes, is \
    unchanged."

/-- `mayRenderClarification`. -/
def clarificationNeedsFinding : OpenQuestion where
  sections := [(.FA, "9.008")]
  question := "Is § 9.008(b)'s finding, that the division is not specific enough to be enforced \
    by contempt, needed for every clarifying order, including one rendered under (a) before \
    any motion for contempt?"
  assumed := "Yes (`mayRenderClarification`). § 9.006(b) separately lets the court specify more \
    precisely how a division is carried out."

/-- `s155_001`. -/
def nonparentageException : OpenQuestion where
  sections := [(.FA, "155.001")]
  question := "Under § 155.001(b)(2), where the child was already subject to a court's \
    jurisdiction, does a non-paternity order itself give the parentage court continuing, \
    exclusive jurisdiction, or only leave the existing jurisdiction as it was?"
  assumed := "It leaves it as it was (`s155_001`)."

/-- `s155_001`. -/
def finalOrderUnderException : OpenQuestion where
  sections := [(.FA, "155.001")]
  question := "When a court renders a final order under an exception in § 155.001(c), while \
    another court has continuing, exclusive jurisdiction, does the rendering court acquire it?"
  assumed := "Yes: (a) gives it on rendition of a final order (`s155_001`)."

/-- `s263_404a1`. -/
def everyParent : OpenQuestion where
  sections := [(.FA, "263.404"), (.FA, "153.131")]
  question := "§ 263.404(a)(1) speaks of 'a parent'. Must the finding of significant impairment \
    be made against each living parent whose rights remain?"
  assumed := "Yes (`s263_404a1`)."

/-- `s263_404b1`. -/
def whenAgeIsMeasured : OpenQuestion where
  sections := [(.FA, "263.404")]
  question := "From what day is it asked whether the child will reach 18 'in not less than \
    three years'?"
  assumed := "From the day the court decides (`s263_404b1`)."

theorem effortNeedsActualEnhancement_settled : Settled effortNeedsActualEnhancement := sorry
theorem otherBenefits_settled : Settled otherBenefits := sorry
theorem compensationNotDeducted_settled : Settled compensationNotDeducted := sorry
theorem clarificationNeedsFinding_settled : Settled clarificationNeedsFinding := sorry
theorem nonparentageException_settled : Settled nonparentageException := sorry
theorem finalOrderUnderException_settled : Settled finalOrderUnderException := sorry
theorem disposedOnEffectiveDay_settled : Settled disposedOnEffectiveDay := sorry
theorem everyParent_settled : Settled everyParent := sorry
theorem whenAgeIsMeasured_settled : Settled whenAgeIsMeasured := sorry

end CaseLaw

end TxLaw.Rules.FA.ContinuingJurisdictionAndDivisionOrders
