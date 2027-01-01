import TxLaw.Rules.Core

/-!
# Family Code §§ 156.401, 105.001, 106.002, 201.015, 9.007

Changing child support, temporary orders, attorney's fees, the de novo hearing
after an associate judge, and the limits on enforcing a property division,
written from the official text as downloaded (current through 2025).

**Modelled.**

* § 156.401(a), (a-1), (a-2), (b), (c), (c-1), (d): the grounds for modifying a
  support order and which obligations a modification reaches. For (b)'s
  exception, the conditions in § 231.1015(a), (b), (f) and (g) for an
  administrative adjustment during incarceration.
* § 105.001(a), (a-1), (b), (c), (d), (e), (f), (g), (h).
* § 106.002(a), (b), (c).
* § 201.015(a)–(i), with the changes §§ 201.1042(b) (Title IV-D associate
  judges) and 201.2042(b) (child protection associate judges) make to it.
* § 9.007(a), (b), (c).

The amount "that would be awarded in accordance with the child support
guidelines" (§ 156.401(a)(2), (a-1)) is a fact here; `FA.ChildSupportGuidelines`
computes the percentage amount it usually starts from.

**Not modelled.**

* Whether a change is material and substantial, apart from the two cases the
  section itself names: it is a finding, asked for a given starting date.
* §§ 156.402 and 156.404–156.409 (the guidelines and other matters a court
  weighs once a ground exists), best interest, and registration of another
  state's order.
* Review and contest of an administrative adjustment (§ 231.1016) and the
  review after release (§ 231.1017).
* The custody and accelerated-hearing rules of § 201.1042(c)–(g).
* § 156.006, which further limits temporary orders while a modification suit
  is pending; temporary orders pending appeal (§ 109.001); mandamus.
* Fee rules outside § 106.002: § 157.167 (mandatory fees on enforcement, with
  its own separate-judgment rule in (a-1)), § 9.014 (property division) and § 106.001 (costs).
* What an associate judge's order does while a de novo request is pending or
  after none is filed (§§ 201.007(c), 201.013, 201.1041, 201.2041), appeal
  (§ 201.016), the separate de novo section § 201.317, and what follows if the
  referring court holds the hearing late.
* Qualified domestic relations orders (subchapter B of chapter 9), delivery
  and money judgments (§§ 9.009–9.010), property the decree did not divide
  (§ 9.201) and the filing deadlines of § 9.003.
* Earlier versions of these sections and the transition clauses of their
  amending acts, which were not read. A case governed by an older text needs a
  dated version.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.SupportModificationAndSuitOrders

/-! ## 1. § 156.401: grounds for modifying child support -/

/-- The support order sought to be modified. -/
structure SupportOrder where
  /-- "the date of the order's rendition": the order now sought to be changed.
  § 156.401(a)(1)(A), (a-1). -/
  rendered : Day
  /-- (a)(2): "or last modified", the day of the last modification if there
  has been one. -/
  lastModified : Option Day := none
  /-- (a)(1)(B): "the date of the signing of a mediated or collaborative law
  settlement agreement on which the order is based", if it is based on one. -/
  settlementSigned : Option Day := none
  /-- (a-1): "the parties agree to an order". -/
  agreed : Bool := false
  /-- "the monthly amount of the child support award under the order". -/
  monthlyAmount : Cents
  /-- (a-1): "the amount that would be awarded in accordance with the child
  support guidelines" when the agreed order was made. -/
  guidelineWhenRendered : Cents
  /-- (a-2) asks whether "the order does not provide health care coverage as
  required under Section 154.182"; this field records the opposite, that it does
  provide it. -/
  providesHealthCoverage : Bool := true
  /-- (a-2): likewise for "dental care coverage as required under Section
  154.1825": the order does provide it. -/
  providesDentalCoverage : Bool := true

/-- (c-1), (d): "Incarceration of a child support obligor in a local, state,
or federal jail or prison". -/
structure Confinement where
  /-- The day the incarceration began. -/
  began : Day
  /-- (c-1): the length of the "period", in days. A choice: the whole period of
  the incarceration, time served together with any still to be served under the
  sentence, not only the days served when the court is asked
  (`CaseLaw.incarcerationPeriod`). -/
  periodDays : Nat
  /-- (d): the day of release, if released. -/
  released : Option Day := none
  /-- (d): "the obligor's child support obligation was abated, reduced, or
  suspended during the period of the obligor's incarceration". -/
  abatedReducedOrSuspended : Bool := false

/-- What the court has before it when asked to modify. -/
structure Suit where
  /-- (a-2): "in a Title IV-D case" (§ 101.034). -/
  titleIVD : Bool := false
  /-- The day as of which the three years of (a)(2) are counted. A choice: the
  day the suit to modify is filed (`CaseLaw.whenThreeYearsMeasured`). -/
  filed : Day
  /-- (a)(2): what "would be awarded in accordance with the child support
  guidelines" now. -/
  guidelineNow : Cents
  /-- A finding that "the circumstances of the child or a person affected by
  the order have materially and substantially changed since" a given day. -/
  changedSince : Day → Bool := fun _ => false
  /-- (c-1), (d). -/
  confinement : Option Confinement := none
  /-- (c): there is "An order of joint conservatorship". -/
  jointConservatorshipOrder : Bool := false

/-- § 156.401(c-1): "Incarceration of a child support obligor ... for a period
exceeding 180 days is a material and substantial change of circumstances".
More than 180 days, not 180. A choice: it is a change "since" a day only if the
incarceration began after that day (`CaseLaw.deemedChangeTiming`). -/
def s156_401c1 (since : Day) (c : Confinement) : Bool :=
  180 < c.periodDays && since < c.began

/-- § 156.401(d): "Release of a child support obligor from incarceration is a
material and substantial change in circumstances ... if the obligor's child
support obligation was abated, reduced, or suspended during the period of the
obligor's incarceration". No length of incarceration is required. A choice, as
in (c-1): the release must come after the day measured from. -/
def s156_401d (since : Day) (c : Confinement) : Bool :=
  c.abatedReducedOrSuspended && c.released.any (fun r => since < r)

/-- Materially and substantially changed since `since`: found on the facts, or
one of the two cases (c-1) and (d) declare to be a change "for the purposes of
this section". -/
def changed (s : Suit) (since : Day) : Bool :=
  s.changedSince since ||
    s.confinement.any (fun c => s156_401c1 since c || s156_401d since c)

/-- § 156.401(a)(1): "since the earlier of: (A) the date of the order's
rendition; or (B) the date of the signing of a mediated or collaborative law
settlement agreement on which the order is based". -/
def s156_401a1Date (o : SupportOrder) : Day :=
  match o.settlementSigned with
  | some signed => o.rendered.earlier signed
  | none => o.rendered

/-- § 156.401(a)(1): the change ground. -/
def s156_401a1 (o : SupportOrder) (s : Suit) : Bool := changed s (s156_401a1Date o)

/-- § 156.401(a)(2): "it has been three years since the order was rendered or
last modified". The third anniversary counts. -/
def s156_401a2Time (o : SupportOrder) (filed : Day) : Bool :=
  plusYears (o.lastModified.getD o.rendered) 3 ≤ filed

/-- The difference between two monthly amounts, in either direction. -/
def difference (a b : Cents) : Cents := max a b - min a b

/-- § 156.401(a)(2): the amount "differs by either 20 percent or $100 from the
amount that would be awarded". A choice: each figure is a minimum, the 20
percent is of the amount under the order, and equal amounts do not "differ"
(`CaseLaw.percentBase`). -/
def s156_401a2Amount (ordered guideline : Cents) : Bool :=
  let d : Cents := difference ordered guideline
  (0 : Nat) < d && ((100_00 : Nat) ≤ d || ordered * 20 ≤ d * 100)

/-- The other reading of (a)(2): the 20 percent is of the guideline amount. -/
def differsByGuidelineBase (ordered guideline : Cents) : Bool :=
  let d : Cents := difference ordered guideline
  (0 : Nat) < d && ((100_00 : Nat) ≤ d || guideline * 20 ≤ d * 100)

/-- § 156.401(a)(2): both halves. -/
def s156_401a2 (o : SupportOrder) (s : Suit) : Bool :=
  s156_401a2Time o s.filed && s156_401a2Amount o.monthlyAmount s.guidelineNow

/-- § 156.401(a-1), condition: "the parties agree to an order under which the
amount of child support differs from the amount that would be awarded in
accordance with the child support guidelines". Any difference counts. -/
def s156_401a1Agreed (o : SupportOrder) : Bool :=
  o.agreed && o.monthlyAmount != o.guidelineWhenRendered

/-- § 156.401(a) and (a-1): the general grounds. For an agreed order that
departed from the guidelines, "only if the circumstances ... have materially
and substantially changed since the date of the order's rendition": not the
earlier settlement date, and not (a)(2). Otherwise (a)(1) or (a)(2). -/
def generalGround (o : SupportOrder) (s : Suit) : Bool :=
  if s156_401a1Agreed o then changed s o.rendered
  else s156_401a1 o s || s156_401a2 o s

/-- What the movant asks the order to do. -/
inductive Modification where
  /-- Change the amount of support, or another support term. -/
  | supportTerms
  /-- "to provide for medical support ... of the child". -/
  | addMedicalSupport
  /-- "... or dental support of the child". -/
  | addDentalSupport
  deriving DecidableEq, Repr

/-- § 156.401(a-2): a Title IV-D order "may be modified at any time, and
without a showing of material and substantial change ... to provide for medical
support or dental support of the child if the order does not provide health
care coverage as required ... or dental care coverage as required". A choice:
the support added must match the coverage missing
(`CaseLaw.addedCoverageMatchesMissing`). -/
def s156_401a2IVD (o : SupportOrder) (s : Suit) : Modification → Bool
  | .supportTerms => false
  | .addMedicalSupport => s.titleIVD && !o.providesHealthCoverage
  | .addDentalSupport => s.titleIVD && !o.providesDentalCoverage

/-- § 156.401(a)–(a-2): may the court make this modification? It is a
permission ("the court may modify"), not a duty
(`CaseLaw.guidelinesDifferenceCompels_ruling`). A choice: (a-2) is a route of
its own, open even for an agreed order that (a-1) would otherwise hold to a
changed circumstance (`CaseLaw.agreedOrderLackingCoverage`). Which obligations
the change reaches is (b). -/
def mayModify (o : SupportOrder) (s : Suit) (m : Modification) : Bool :=
  generalGround o s || s156_401a2IVD o s m

/-- § 156.401(c): "An order of joint conservatorship, in and of itself, does
not constitute grounds for modifying a support order." So it contributes no
ground; see `joint_conservatorship_changes_nothing`. -/
def s156_401cIsGround : Bool := false

/-! ### § 156.401(b): which obligations -/

/-- The two events of (b). -/
structure Notice where
  /-- (b)(1): "the date of service of citation". -/
  citationServed : Option Day
  /-- (b)(2): "an appearance in the suit to modify". -/
  appeared : Option Day

/-- § 156.401(b): "the earlier of" the two, of those that have happened. -/
def s156_401bDate (n : Notice) : Option Day :=
  match n.citationServed, n.appeared with
  | some c, some a => some (c.earlier a)
  | some c, none => some c
  | none, some a => some a
  | none, none => none

/-- An administrative adjustment during incarceration, § 231.1015. -/
structure Adjustment where
  /-- (a): confinement "for a period of at least 180 consecutive days". -/
  confinedDays : Nat
  /-- (b)(1): confined "due to the obligor's failure to comply with a child
  support order". -/
  forNonSupport : Bool := false
  /-- (b)(2): confined for family violence "committed against the obligee or a
  child covered by the child support order". -/
  familyViolenceOffense : Bool := false
  /-- (c)(2), (f): the day "a copy of the notice is filed with the court". -/
  noticeFiled : Day
  /-- (d)(1)(B): "the effective date of the administrative adjustment". -/
  effective : Day

/-- § 231.1015(a), (b), (f): may this adjustment be made with that effective
date? "may not take effect before the 30th day after the date a copy of the
notice is filed". -/
def s231_1015 (a : Adjustment) : Bool :=
  180 ≤ a.confinedDays && !a.forNonSupport && !a.familyViolenceOffense &&
    a.noticeFiled.plus 30 ≤ a.effective

/-- How the amount of support is being changed. -/
inductive Route where
  | suitToModify (notice : Notice)
  /-- "Except as provided by Sections 231.1015, 231.1016, and 231.1017". -/
  | incarcerationAdjustment (adjustment : Adjustment)

/-- § 156.401(b): does a change in amount reach an obligation accruing on day
`accrues`? By suit, "only as to obligations accruing after the earlier of"
service and appearance: one accruing that day is not reached. By adjustment,
§ 231.1015(g) leaves alone what was "due before the effective date". -/
def s156_401b (r : Route) (accrues : Day) : Bool :=
  match r with
  | .suitToModify n => (s156_401bDate n).any (fun d => d < accrues)
  | .incarcerationAdjustment a => s231_1015 a && a.effective ≤ accrues

/-! ## 2. § 105.001: temporary orders before final order -/

/-- What a temporary order does. One order may do several of these. -/
inductive Relief where
  /-- (a)(1). -/
  | temporaryConservatorship
  /-- (a)(2). -/
  | temporarySupport
  /-- (a)(3). -/
  | restrainDisturbingPeace
  /-- (a)(4). -/
  | prohibitRemovalFromArea
  /-- (a)(5): "reasonable and necessary attorney's fees, court costs, and
  expenses". -/
  | feesCostsExpenses
  /-- (c)(1). -/
  | attachBodyOfChild
  /-- (c)(2). -/
  | takeChildIntoPossession
  /-- (c)(3). -/
  | excludeParent
  /-- (a): "including" does not close the list. -/
  | other
  deriving DecidableEq, Repr

/-- What kind of paper it is. -/
inductive Form where
  | temporaryOrder | temporaryRestrainingOrder | temporaryInjunction
  deriving DecidableEq, Repr

/-- The procedure that was followed. -/
structure Procedure where
  notice : Bool
  hearing : Bool
  /-- (c): "a verified pleading or an affidavit in accordance with the Texas
  Rules of Civil Procedure". -/
  verifiedPleadingOrAffidavit : Bool
  /-- (h): "an emergency order sought by a governmental entity under
  Chapter 262". -/
  governmentEmergency262 : Bool := false
  /-- (a): the order is "for the safety and welfare of the child". -/
  forSafetyAndWelfare : Bool := true

/-- § 105.001(h): an order under (a)(1) "may be rendered without notice and an
adversary hearing if" it is a governmental entity's emergency order under
chapter 262. -/
def s105_001h (p : Procedure) (r : Relief) : Bool :=
  r == .temporaryConservatorship && p.governmentEmergency262

/-- § 105.001(b), second sentence: "Except as provided by Subsection (h), an
order may not be rendered under Subsection (a)(1), (2), or (5) except after
notice and a hearing." -/
def s105_001bNeedsHearing (p : Procedure) (r : Relief) : Bool :=
  (r == .temporaryConservatorship || r == .temporarySupport || r == .feesCostsExpenses) &&
    !s105_001h p r

/-- § 105.001(c): an order attaching the child's body, taking the child into
possession or excluding a parent needs a verified pleading or affidavit. -/
def s105_001c (r : Relief) : Bool :=
  r == .attachBodyOfChild || r == .takeChildIntoPossession || r == .excludeParent

/-- § 105.001(b), first sentence: "Except as provided by Subsection (c),
temporary restraining orders and temporary injunctions under this section shall
be granted without the necessity of an affidavit or verified pleading stating
specific facts showing that immediate and irreparable injury ... will result".
Is the absence of that paper no bar? `some true`: a restraining order or
injunction, by this sentence. `some false`: a relief (c) lists, whatever the
form. `none`: any other temporary order, of which this sentence says nothing and
(c) asks for no sworn paper. -/
def s105_001bNoAffidavitNeeded (f : Form) (r : Relief) : Option Bool :=
  if s105_001c r then some false
  else if f == .temporaryOrder then none
  else some true

/-- What an ordinary restraining order or injunction would state, which one
under this section "need not". -/
inductive Recital where
  /-- (b)(1): "define the injury or state why it is irreparable". -/
  | injuryAndWhyIrreparable
  /-- (b)(2): "state why the order was granted without notice". -/
  | whyWithoutNotice
  /-- (b)(3): "include an order setting the cause for trial on the merits". -/
  | trialSetting
  deriving DecidableEq, Repr

/-- § 105.001(b)(1)–(3). The subsection speaks only of temporary restraining
orders and temporary injunctions. -/
def s105_001bNeedNot (f : Form) : List Recital :=
  if f == .temporaryOrder then []
  else [.injuryAndWhyIrreparable, .whyWithoutNotice, .trialSetting]

/-- § 105.001(a)–(c), (h): may one part of a temporary order be rendered? -/
def mayRender (p : Procedure) (r : Relief) : Bool :=
  p.forSafetyAndWelfare &&
    (!s105_001bNeedsHearing p r || (p.notice && p.hearing)) &&
    (!s105_001c r || p.verifiedPleadingOrAffidavit)

/-- An order doing several things must satisfy the rule for each. -/
def mayRenderOrder (p : Procedure) (reliefs : List Relief) : Bool :=
  reliefs.all (mayRender p)

/-- The facts (a-1) asks about. -/
structure MediationReferral where
  /-- "the court on its own motion refers to mediation a suit". -/
  onCourtsOwnMotion : Bool
  /-- "in which an initial hearing regarding the rendition of a temporary
  order ... has not yet occurred". -/
  initialHearingOccurred : Bool
  /-- "the date set for the hearing". -/
  hearingSetFor : Day

/-- The 30th day after the date set, moved past a weekend or holiday (Gov't
Code § 311.014(b)). -/
def s105_001a1LastDay (holiday : Holidays) (set : Day) : Day :=
  (set.plus 30).rollPast (fun d => isWeekend d || holiday d)

/-- § 105.001(a-1): may the hearing be postponed to `to_`? "the court may not
postpone the hearing to a date that is later than the 30th day after the date
set for the hearing". Outside the condition, (a-1) sets no limit. -/
def s105_001a1 (holiday : Holidays) (m : MediationReferral) (to_ : Day) : Bool :=
  !(m.onCourtsOwnMotion && !m.initialHearingOccurred) ||
    to_ ≤ s105_001a1LastDay holiday m.hearingSetFor

/-- § 105.001(d): "the court may dispense with the necessity of a bond".
`required` is whether other law would ask for one. -/
def s105_001d (required courtDispenses : Bool) : Bool := required && !courtDispenses

/-- § 105.001(e): "Temporary orders rendered under this section are not subject
to interlocutory appeal." -/
def s105_001eInterlocutoryAppeal : Bool := false

/-- The remedies (f) names. -/
inductive ViolationRemedy where
  /-- "punishable by contempt". -/
  | contempt
  /-- "subject to and enforceable under Chapter 157". -/
  | chapter157
  deriving DecidableEq, Repr

/-- § 105.001(f): the remedies for violating a temporary restraining order,
temporary injunction or other temporary order under this section. -/
def s105_001f (violated : Bool) : List ViolationRemedy :=
  if violated then [.contempt, .chapter157] else []

/-- What a temporary order is about, for (g). -/
inductive Subject where
  | childSupport | possessionOrder | somethingElse
  deriving DecidableEq, Repr

/-- § 105.001(g): the rebuttable presumptions for the guidelines "for a child
support order and for the standard possession order ... apply to temporary
orders". -/
def s105_001g (subject : Subject) : Bool :=
  subject == .childSupport || subject == .possessionOrder

/-! ## 3. § 106.002: attorney's fees, court costs and expenses -/

/-- The kind of proceeding. -/
inductive FeeProceeding where
  /-- "a suit ... under this title" (Title 5). -/
  | suitUnderTitle
  /-- "or motion under this title". -/
  | motionUnderTitle
  /-- "and in a habeas corpus proceeding". -/
  | habeasCorpus
  | outsideTitle
  deriving DecidableEq, Repr

/-- § 106.002(a): may the court render judgment for `award`, having found
`reasonableAndNecessary` to be the reasonable and necessary amount? "may":
discretion, not duty. **A choice:** no prevailing party or good cause is asked
for; the courts of appeals disagree (`CaseLaw.prevailingParty`). -/
def s106_002a (p : FeeProceeding) (award reasonableAndNecessary : Cents) : Bool :=
  p != .outsideTitle && award ≤ reasonableAndNecessary

/-- § 106.002(a), last words: the court may "order the judgment and
postjudgment interest to be paid directly to an attorney". Open for any
judgment it renders under (a). -/
def s106_002aDirectPayment (p : FeeProceeding) (award reasonableAndNecessary : Cents) : Bool :=
  s106_002a p award reasonableAndNecessary

/-- Ways a judgment may be collected. -/
inductive Collection where
  /-- "any means available for the enforcement of a judgment for debt". -/
  | debtRemedy
  | contempt
  /-- Withholding from earnings, as for child support. -/
  | incomeWithholding
  deriving DecidableEq, Repr

/-- § 106.002(b): the means this subsection gives, "in the attorney's name".
It gives those for a debt only; that a non-enforcement suit cannot turn the
fees into child support to reach the others is
`CaseLaw.feesAsChildSupport_ruling`. -/
def s106_002b : Collection → Bool
  | .debtRemedy => true
  | .contempt => false
  | .incomeWithholding => false

/-- What one judgment contains. -/
structure Judgment where
  /-- Confirms "the amount of arrearages under Section 157.263". -/
  confirmsArrearages : Bool
  /-- Awards attorney's fees "under this section", § 106.002. -/
  feesUnder106002 : Bool
  /-- Awards expenses "under this section". -/
  expensesUnder106002 : Bool
  /-- Awards court costs. -/
  courtCosts : Bool

/-- § 106.002(c): a judgment "for attorney's fees or expenses under this
section" is rendered "separate from any judgment confirming the amount of
arrearages". The subsection does not name court costs, and does not reach fees
awarded under another section. `true` is no more than that (c) is not offended:
§ 157.167(a-1), not modelled, has its own rule for fees and court costs awarded
under § 157.167(a). -/
def s106_002c (j : Judgment) : Bool :=
  !(j.confirmsArrearages && (j.feesUnder106002 || j.expensesUnder106002))

/-! ## 4. § 201.015: de novo hearing before the referring court -/

/-- Which associate judge heard the matter: the general subchapter, Title IV-D
(§ 201.1042) or child protection (§ 201.2042). -/
inductive Appointment where
  | general | titleIVD | childProtection
  deriving DecidableEq, Repr

/-- A written request for a de novo hearing. `Issue` is whatever names an
issue. -/
structure Request (Issue : Type) where
  appointment : Appointment := .general
  /-- (a)(1), (a)(2): the day the party receives notice of the substance of
  the report, or of the rendering of a temporary order under
  § 201.007(a)(14)(C). -/
  noticeReceived : Day
  /-- § 201.1042(b): the day "the associate judge signs the proposed order or
  judgment". -/
  orderSigned : Day
  filed : Day
  /-- (a): "a written request". -/
  inWriting : Bool := true
  /-- (a): filed "with the clerk of the referring court". -/
  withClerk : Bool := true
  /-- § 201.2042(b): also "with the referring court". -/
  withCourt : Bool := false
  /-- (b): "the issues that will be presented to the referring court". -/
  issues : List Issue

/-- "the third working day after". The section does not define "working day".
A choice: a Monday to Friday that is not a legal holiday
(`CaseLaw.deNovoWorkingDay`). -/
def thirdWorkingDay (holiday : Holidays) (d : Day) : Day := plusBusinessDays holiday d 3

/-- § 201.015(a), as § 201.1042(b) changes it: the day the count starts from.
For a Title IV-D associate judge it is the day the judge signs, not the day the
party receives notice. -/
def s201_015aFrom {Issue : Type} (r : Request Issue) : Day :=
  match r.appointment with
  | .titleIVD => r.orderSigned
  | .general | .childProtection => r.noticeReceived

/-- § 201.015(a): "not later than the third working day after". -/
def s201_015a {Issue : Type} (holiday : Holidays) (r : Request Issue) : Bool :=
  r.filed ≤ thirdWorkingDay holiday (s201_015aFrom r)

/-- § 201.015(e): after another party's request, "not later than the third
working day after the date the initial request was filed". -/
def s201_015e {Issue : Type} (holiday : Holidays) (initialFiled : Day) (r : Request Issue) : Bool :=
  r.filed ≤ thirdWorkingDay holiday initialFiled

/-- In time. `initialFiled` is the day another party's initial request was
filed, if one was. A choice: (e) adds a second period and does not cut short
the party's own period under (a), including for a Title IV-D associate judge
(`CaseLaw.crossRequest`). -/
def requestTimely {Issue : Type} (holiday : Holidays) (initialFiled : Option Day)
    (r : Request Issue) : Bool :=
  s201_015a holiday r || initialFiled.any (fun d => s201_015e holiday d r)

/-- § 201.015(a) and § 201.2042(b): written, and filed where it must be. -/
def properlyFiled {Issue : Type} (r : Request Issue) : Bool :=
  r.inWriting && r.withClerk && (r.appointment != .childProtection || r.withCourt)

/-- § 201.015(b): the request "must specify the issues". -/
def s201_015b {Issue : Type} (r : Request Issue) : Bool := !r.issues.isEmpty

/-- A request that meets (a), (b) and (e). A waiver under (g) is a separate
bar, asked by `s201_015g`. -/
def goodRequest {Issue : Type} (holiday : Holidays) (initialFiled : Option Day)
    (r : Request Issue) : Bool :=
  properlyFiled r && s201_015b r && requestTimely holiday initialFiled r

/-- § 201.015(c), first sentence: "the parties may present witnesses on the
issues specified in the request for hearing". A choice: on the issues any
request specified, and no others (`CaseLaw.unspecifiedIssues`). -/
def s201_015cWitnesses {Issue : Type} [BEq Issue] (requests : List (Request Issue))
    (issue : Issue) : Bool :=
  requests.any (fun r => r.issues.contains issue)

/-- What the referring court is asked to look at besides witnesses. -/
inductive RecordPart where
  /-- "the record from the hearing before the associate judge". -/
  | associateJudgeRecord
  /-- "including the charge to and verdict returned by a jury". -/
  | juryChargeAndVerdict
  deriving DecidableEq, Repr

/-- § 201.015(c), second sentence: "The referring court may also consider"
both. -/
def s201_015cMayConsider : RecordPart → Bool
  | .associateJudgeRecord => true
  | .juryChargeAndVerdict => true

/-- § 201.015(d): notice of the request "shall be given to the opposing
attorney under Rule 21a". A choice: a duty, not a condition of the request's
effect, since the subsection states none; `goodRequest` does not ask for it
(`CaseLaw.noticeNotACondition`). -/
def s201_015d (givenToOpposingAttorneyUnder21a : Bool) : Bool := givenToOpposingAttorneyUnder21a

/-- The 30th day after the initial request, moved past a weekend or holiday
(Gov't Code § 311.014(b)). -/
def s201_015fLastDay (holiday : Holidays) (initialFiled : Day) : Day :=
  (initialFiled.plus 30).rollPast (fun d => isWeekend d || holiday d)

/-- § 201.015(f): "after notice to the parties, shall hold a de novo hearing
not later than the 30th day after the date on which the initial request" was
filed. -/
def s201_015f (holiday : Holidays) (initialFiled held : Day) (noticeToParties : Bool) : Bool :=
  noticeToParties && held ≤ s201_015fLastDay holiday initialFiled

/-- A waiver. The two times are instants on one clock. -/
structure Waiver where
  signedOrStated : Nat
  /-- "the start of a hearing by an associate judge". -/
  hearingStart : Nat
  inWriting : Bool
  onRecord : Bool

/-- § 201.015(g): "Before the start of a hearing by an associate judge, the
parties may waive the right of a de novo hearing ... in writing or on the
record." -/
def s201_015g (w : Waiver) : Bool :=
  w.signedOrStated < w.hearingStart && (w.inWriting || w.onRecord)

/-- The waiver that § 201.007(a)(16) needs before the associate judge may sign
the final order: "in writing before the start of" the hearing. -/
def s201_007a16Waiver (w : Waiver) : Bool :=
  w.signedOrStated < w.hearingStart && w.inWriting

/-- § 201.015(h): a denial of relief after the de novo hearing, or a waiver,
"does not affect the right of a party to file" a post-trial motion.
`otherwiseAvailable` is whether other law allows the motion. -/
def s201_015h (_deniedAfterDeNovo _waived otherwiseAvailable : Bool) : Bool :=
  otherwiseAvailable

/-- § 201.015(i): may a party demand a jury in the de novo hearing? Not "a
second jury" if the proposed order or judgment "resulted from a jury trial".
Otherwise (i) says nothing and other law decides (`otherwiseAvailable`). -/
def s201_015i (resultedFromJuryTrial otherwiseAvailable : Bool) : Bool :=
  !resultedFromJuryTrial && otherwiseAvailable

/-! ## 5. § 9.007: limits on enforcing a property division -/

/-- A later order about the division "made or approved in the decree of divorce
or annulment". -/
structure PostDecreeOrder where
  /-- (a): "to assist in the implementation of or to clarify the prior
  order". -/
  assistsOrClarifies : Bool
  /-- (a), (b): it "amends, modifies, alters, or changes the actual,
  substantive division of property". The text does not define "substantive". -/
  altersSubstantiveDivision : Bool

/-- § 9.007(a): an enforcement order is "limited to an order to assist in the
implementation of or to clarify the prior order and may not alter or change the
substantive division of property". -/
def s9_007a (o : PostDecreeOrder) : Bool :=
  o.assistsOrClarifies && !o.altersSubstantiveDivision

/-- What (b) and the courts say of an order that alters the division. -/
structure Effect where
  /-- "beyond the power of the divorce court". -/
  beyondPower : Bool
  /-- "and is unenforceable". -/
  unenforceable : Bool
  /-- Void, not just wrong: `CaseLaw.alteringOrderVoid_ruling`. -/
  void_ : Bool
  deriving DecidableEq, Repr

/-- § 9.007(b). -/
def s9_007b (o : PostDecreeOrder) : Effect :=
  ⟨o.altersSubstantiveDivision, o.altersSubstantiveDivision, o.altersSubstantiveDivision⟩

/-- How a motion for new trial, or to vacate, modify, correct or reform the
decree, stands. -/
inductive Disposition where
  | pending
  /-- "the order overruling the motion is signed". -/
  | overruledByOrder (signed : Day)
  /-- "the motion is overruled by operation of law". -/
  | overruledByLaw (on_ : Day)
  deriving DecidableEq, Repr

/-- One such motion. -/
structure Motion where
  /-- (c): "a timely motion". -/
  timely : Bool
  disposition : Disposition
  deriving DecidableEq, Repr

/-- The decree and what was filed against it. -/
structure Decree where
  /-- "the date the final judgment is signed". -/
  judgmentSigned : Day
  motions : List Motion := []

/-- The day a motion was overruled, either way. -/
def Disposition.overruledOn : Disposition → Option Day
  | .pending => none
  | .overruledByOrder d => some d
  | .overruledByLaw d => some d

/-- One timely motion pushes the first day back to the 30th day after it is
overruled; while it is pending there is no such day. -/
def afterMotion (first : Option Day) (m : Motion) : Option Day :=
  match first, m.disposition.overruledOn with
  | some e, some x => some (e.later (x.plus 30))
  | _, _ => none

/-- § 9.007(c): the first day an order to assist or clarify may be rendered:
not "before the 30th day after the date the final judgment is signed", and with
a timely motion not "before the 30th day after the date the order overruling
the motion is signed or the motion is overruled by operation of law". A choice:
with several timely motions, the last one overruled controls
(`CaseLaw.severalMotions`). No weekend rule is applied: this is a wait, not a
deadline. -/
def s9_007cFirstDay (d : Decree) : Option Day :=
  (d.motions.filter Motion.timely).foldl afterMotion (some (d.judgmentSigned.plus 30))

/-- § 9.007(c): may the order be rendered on day `on_`? -/
def s9_007c (d : Decree) (on_ : Day) : Bool :=
  (s9_007cFirstDay d).any (fun first => first ≤ on_)

/-! ## 6. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.FA, "156.401"), (.FA, "105.001"), (.FA, "106.002"), (.FA, "201.015"), (.FA, "9.007"),
   (.FA, "156.006"), (.FA, "156.402"), (.FA, "154.182"), (.FA, "154.1825"), (.FA, "101.034"),
   (.FA, "231.1015"), (.FA, "231.1016"), (.FA, "231.1017"), (.FA, "157.167"), (.FA, "157.263"),
   (.FA, "201.007"), (.FA, "201.011"), (.FA, "201.013"), (.FA, "201.016"), (.FA, "201.1041"),
   (.FA, "201.1042"), (.FA, "201.2041"), (.FA, "201.2042"), (.FA, "201.317"), (.FA, "9.006"),
   (.FA, "9.009"), (.FA, "9.010"), (.FA, "9.014"), (.FA, "9.201"), (.FA, "9.003"),
   (.FA, "106.001"), (.FA, "109.001"), (.GV, "311.014"), (.GV, "311.026")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### § 156.401 -/

/-- **An agreed order that departed from the guidelines** can be reached only
by a change since rendition: neither the three-year ground nor the earlier
settlement date is available. -/
theorem agreed_departure_needs_change_since_rendition (o : SupportOrder) (s : Suit)
    (h : s156_401a1Agreed o = true) : generalGround o s = changed s o.rendered := by
  simp [generalGround, h]

/-- **Joint conservatorship alone changes nothing**, (c): no answer under
(a)–(a-2) turns on it. -/
theorem joint_conservatorship_changes_nothing (o : SupportOrder) (s : Suit) (b : Bool)
    (m : Modification) :
    mayModify o { s with jointConservatorshipOrder := b } m = mayModify o s m := rfl

/-- The (a-2) route never touches the amount of support. -/
theorem ivd_route_only_adds_coverage (o : SupportOrder) (s : Suit) :
    s156_401a2IVD o s .supportTerms = false := rfl

/-- At $500 a month or more, $100 is the smaller figure and decides alone. -/
theorem hundred_dollars_decides_large_orders (ordered guideline : Cents)
    (h : (500_00 : Nat) ≤ ordered) :
    s156_401a2Amount ordered guideline
      = decide ((100_00 : Nat) ≤ difference ordered guideline) := by
  rw [Bool.eq_iff_iff]
  unfold s156_401a2Amount
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]
  unfold Cents at *
  omega

/-- At $500 a month or less, 20 percent is the smaller figure and decides
alone (for amounts that differ at all). -/
theorem twenty_percent_decides_small_orders (ordered guideline : Cents)
    (h : ordered ≤ (500_00 : Nat)) :
    s156_401a2Amount ordered guideline
      = (decide ((0 : Nat) < difference ordered guideline) &&
          decide (ordered * 20 ≤ difference ordered guideline * 100)) := by
  rw [Bool.eq_iff_iff]
  unfold s156_401a2Amount
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]
  unfold Cents at *
  omega

/-- The guideline amount itself never "differs". -/
theorem same_amount_never_differs (a : Cents) : s156_401a2Amount a a = false := by
  have h : difference a a = (0 : Nat) := by unfold difference Cents at *; omega
  simp only [s156_401a2Amount, h]
  rfl

/-- **The base of the 20 percent can decide the case**: an order of $400
against a guideline amount of $480 differs by 20 percent of the order but not
of the guideline amount, and by less than $100. -/
theorem percent_base_matters :
    s156_401a2Amount 400_00 480_00 = true ∧ differsByGuidelineBase 400_00 480_00 = false := by
  decide

/-- **180 days exactly: enough for the agency, not enough for (c-1).**
§ 231.1015(a) reaches confinement "at least 180 consecutive days";
§ 156.401(c-1) makes a change only of a period "exceeding 180 days". -/
theorem one_hundred_eighty_days_two_rules :
    s231_1015 { confinedDays := 180, noticeFiled := date 2026 1 5, effective := date 2026 2 4 }
        = true ∧
    s156_401c1 (date 2025 1 1) { began := date 2025 6 1, periodDays := 180 } = false := by
  decide

/-- **Release counts whatever the length of the incarceration**, if support
was abated, reduced or suspended. -/
theorem short_confinement_release_counts :
    s156_401d (date 2025 1 1)
      { began := date 2025 3 1, periodDays := 60, released := some (date 2025 4 30),
        abatedReducedOrSuspended := true } = true := by decide

/-- **(a-1) and (a-2) give two answers** for one set of facts: an agreed order
below the guidelines in a Title IV-D case, with no dental coverage and no
change of circumstances. (a-1) says "only if" there is a change; (a-2) says "at
any time, and without a showing" of one. The file follows (a-2). -/
theorem agreed_order_lacking_dental_two_answers :
    ∃ o s, s156_401a1Agreed o = true ∧ generalGround o s = false ∧
      s156_401a2IVD o s .addDentalSupport = true ∧
      mayModify o s .addDentalSupport = true ∧ mayModify o s .supportTerms = false :=
  ⟨{ rendered := date 2024 1 10, agreed := true, monthlyAmount := 300_00,
     guidelineWhenRendered := 400_00, providesDentalCoverage := false },
   { titleIVD := true, filed := date 2024 6 1, guidelineNow := 400_00 },
   by decide, by decide, by decide, by decide, by decide⟩

/-- With neither service nor an appearance, a suit reaches no obligation. -/
theorem no_service_no_reach (d : Day) :
    s156_401b (.suitToModify ⟨none, none⟩) d = false := rfl

/-- **An obligation accruing on the day of service is not reached**: "after". -/
theorem service_day_not_reached (d : Day) :
    s156_401b (.suitToModify ⟨some d, none⟩) d = false := by
  simp [s156_401b, s156_401bDate, Day.lt_def]

/-- Anything accruing later than a reached obligation is reached too. -/
theorem later_obligation_reached (r : Route) (a b : Day) (hab : a ≤ b)
    (h : s156_401b r a = true) : s156_401b r b = true := by
  cases r with
  | suitToModify n =>
    unfold s156_401b at *
    cases hd : s156_401bDate n with
    | none => simp [hd] at h
    | some d =>
      simp only [hd, Option.any_some, decide_eq_true_eq] at h ⊢
      exact Nat.lt_of_lt_of_le h hab
  | incarcerationAdjustment x =>
    simp only [s156_401b, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
    exact ⟨h.1, Nat.le_trans h.2 hab⟩

/-! ### § 105.001 -/

/-- **No temporary support or fees without notice and a hearing**, not even on
an emergency application by the government: (h) reaches only (a)(1). -/
theorem support_and_fees_need_a_hearing (p : Procedure) (r : Relief)
    (hr : r = .temporarySupport ∨ r = .feesCostsExpenses) (h : mayRender p r = true) :
    p.notice = true ∧ p.hearing = true := by
  rcases hr with rfl | rfl <;>
    (simp only [mayRender, s105_001bNeedsHearing, s105_001h, s105_001c, Bool.and_eq_true] at h
     simpa using h.1.2)

/-- **Excluding a parent needs a sworn paper but, by itself, no hearing**;
joined with temporary conservatorship it needs both. -/
theorem exclusion_alone_needs_no_hearing :
    mayRenderOrder ⟨false, false, true, false, true⟩ [.excludeParent] = true ∧
    mayRenderOrder ⟨false, false, true, false, true⟩
      [.temporaryConservatorship, .excludeParent] = false := by decide

/-- **The emergency exception** opens temporary conservatorship without notice,
and nothing else that needs a hearing. -/
theorem emergency_reaches_only_conservatorship :
    mayRender ⟨false, false, true, true, true⟩ .temporaryConservatorship = true ∧
    mayRender ⟨false, false, true, true, true⟩ .temporarySupport = false := by decide

/-! ### § 106.002 -/

/-- **Costs alone may share a judgment with the arrearages** under (c), which
names only "attorney's fees or expenses". -/
theorem costs_alone_may_be_combined :
    s106_002c ⟨true, false, false, true⟩ = true ∧ s106_002c ⟨true, true, false, false⟩ = false := by
  decide

-- Arrearages confirmed and no fee or expense award under § 106.002 (fees under
-- another section are not recorded here): (c) is not offended.
example : s106_002c ⟨true, false, false, false⟩ = true := by decide

/-! ### § 201.015 -/

/-- **A cross-request period never takes time away** from the party's own. -/
theorem cross_request_never_shortens {Issue : Type} (holiday : Holidays) (d : Option Day)
    (r : Request Issue) (h : requestTimely holiday none r = true) :
    requestTimely holiday d r = true := by
  simp only [requestTimely, Option.any_none, Bool.or_false] at h
  simp [requestTimely, h]

/-- **Two starting days.** Signed Thursday 5 March 2026, notice received Monday
the 9th, request filed Wednesday the 11th: in time under § 201.015(a), late
under § 201.1042(b) for a Title IV-D associate judge. -/
theorem title_ivd_counts_from_signing :
    let r : Request Nat := { noticeReceived := date 2026 3 9, orderSigned := date 2026 3 5,
                             filed := date 2026 3 11, issues := [1] }
    s201_015a noHolidays r = true ∧
    s201_015a noHolidays { r with appointment := .titleIVD } = false := by decide

/-- **An on-record waiver gives up the de novo hearing but does not let the
associate judge sign the final order** under § 201.007(a)(16), which asks for
writing. -/
theorem on_record_waiver_two_standards :
    s201_015g ⟨1, 2, false, true⟩ = true ∧ s201_007a16Waiver ⟨1, 2, false, true⟩ = false := by
  decide

/-- A waiver made once the hearing has started is no waiver. -/
theorem waiver_at_the_start_is_too_late (w : Waiver) (h : w.hearingStart ≤ w.signedOrStated) :
    s201_015g w = false := by
  have : ¬ w.signedOrStated < w.hearingStart := Nat.not_lt.mpr h
  simp [s201_015g, this]

/-! ### § 9.007 -/

/-- **An order that alters the division is never a permitted enforcement
order.** -/
theorem alteration_is_never_enforcement (o : PostDecreeOrder)
    (h : o.altersSubstantiveDivision = true) :
    s9_007a o = false ∧ (s9_007b o).unenforceable = true := by
  simp [s9_007a, s9_007b, h]

private theorem foldl_none (ms : List Motion) : ms.foldl afterMotion none = none := by
  induction ms with
  | nil => rfl
  | cons m ms ih => simpa [afterMotion] using ih

private theorem foldl_afterMotion_ge (ms : List Motion) (base start e : Day) (h : base ≤ start)
    (he : ms.foldl afterMotion (some start) = some e) : base ≤ e := by
  induction ms generalizing start with
  | nil => simp at he; exact he ▸ h
  | cons m ms ih =>
    simp only [List.foldl_cons, afterMotion] at he
    split at he
    · rename_i e₀ x heq _
      cases heq
      exact ih _ (Nat.le_trans h (Day.le_later _ _)) he
    · rw [foldl_none] at he
      cases he

/-- **Never before the 30th day after the judgment is signed**, whatever
motions are or are not filed. -/
theorem never_before_thirtieth_day (d : Decree) (on_ : Day) (h : s9_007c d on_ = true) :
    d.judgmentSigned.plus 30 ≤ on_ := by
  unfold s9_007c at h
  cases he : s9_007cFirstDay d with
  | none => simp [he] at h
  | some e =>
    simp only [he, Option.any_some, decide_eq_true_eq] at h
    exact Nat.le_trans
      (foldl_afterMotion_ge _ (d.judgmentSigned.plus 30) _ e (Nat.le_refl _) he) h

/-- While a timely motion is pending no day will do. -/
theorem pending_timely_motion_blocks (signed on_ : Day) :
    s9_007c ⟨signed, [⟨true, .pending⟩]⟩ on_ = false := rfl

/-- An untimely motion is ignored. -/
theorem untimely_motion_ignored (signed : Day) (x : Disposition) :
    s9_007cFirstDay ⟨signed, [⟨false, x⟩]⟩ = some (signed.plus 30) := rfl

/-! ### Worked cases -/

section Examples

/-- An order of $600 rendered 15 January 2023. -/
private def oldOrder : SupportOrder :=
  { rendered := date 2023 1 15, monthlyAmount := 600_00, guidelineWhenRendered := 600_00 }

/-- Guidelines now give $720; no other change. -/
private def suit (filed : Day) : Suit := { filed := filed, guidelineNow := 720_00 }

-- (a)(2): the third anniversary is the first day that will do.
example : s156_401a2 oldOrder (suit (date 2026 1 14)) = false ∧
    s156_401a2 oldOrder (suit (date 2026 1 15)) = true := by decide
-- A modification in 2024 restarts the three years.
example : s156_401a2Time { oldOrder with lastModified := some (date 2024 5 1) }
    (date 2026 1 15) = false := by decide
-- $100 exactly is enough; $99.99 on a $600 order is not.
example : s156_401a2Amount 600_00 700_00 = true ∧ s156_401a2Amount 600_00 699_99 = false := by
  decide
-- 20 percent exactly of a $300 order is enough.
example : s156_401a2Amount 300_00 240_00 = true ∧ s156_401a2Amount 300_00 240_01 = false := by
  decide
-- (a)(1)(B): measured from the settlement agreement signed before rendition.
example : s156_401a1Date { oldOrder with settlementSigned := some (date 2022 11 1) }
    = date 2022 11 1 := by decide
/-- A change that happened between the settlement (November 2022) and
rendition: it is since the settlement date only. -/
private def changedBeforeRendition : Suit :=
  { suit (date 2024 1 1) with changedSince := fun d => d < date 2022 12 1 }
-- It counts for an order based on the settlement, but not once (a-1) applies.
example : mayModify { oldOrder with settlementSigned := some (date 2022 11 1) }
    changedBeforeRendition .supportTerms = true := by decide
example : mayModify
    { oldOrder with settlementSigned := some (date 2022 11 1), agreed := true,
                    guidelineWhenRendered := 700_00 }
    changedBeforeRendition .supportTerms = false := by decide
-- (a-1): an agreed order that matched the guidelines keeps the (a)(2) ground.
example : generalGround { oldOrder with agreed := true } (suit (date 2026 2 1)) = true := by decide
-- (c-1): 181 days is a change; (a-2) needs a Title IV-D case.
example : s156_401c1 (date 2023 1 15) { began := date 2025 1 1, periodDays := 181 } = true := by
  decide
example : s156_401a2IVD { oldOrder with providesHealthCoverage := false } (suit (date 2024 1 1))
    .addMedicalSupport = false := by decide
-- (b): served 1 March, appeared 20 February: reached from 21 February on.
example :
    let r := Route.suitToModify ⟨some (date 2026 3 1), some (date 2026 2 20)⟩
    s156_401b r (date 2026 2 20) = false ∧ s156_401b r (date 2026 2 21) = true := by decide
-- § 231.1015(f): an effective date on the 29th day is too soon.
example : s231_1015 { confinedDays := 400, noticeFiled := date 2026 1 5,
                      effective := date 2026 2 3 } = false := by decide

-- § 105.001: a restraining order on disturbing the peace, with no notice or affidavit.
example : mayRender ⟨false, false, false, false, true⟩ .restrainDisturbingPeace = true ∧
    s105_001bNoAffidavitNeeded .temporaryRestrainingOrder .restrainDisturbingPeace = some true ∧
    s105_001bNoAffidavitNeeded .temporaryRestrainingOrder .excludeParent = some false := by decide
-- Temporary support by temporary order: (b)'s first sentence is silent, and no
-- sworn paper is asked for.
example : s105_001bNoAffidavitNeeded .temporaryOrder .temporarySupport = none ∧
    mayRender ⟨true, true, false, false, true⟩ .temporarySupport = true := by decide
example : (s105_001bNeedNot .temporaryInjunction).length = 3 := by decide
-- (a-1): set for Friday 2 January 2026; the 30th day is Sunday 1 February, so
-- Monday the 2nd will do and Tuesday the 3rd will not.
example :
    let m : MediationReferral := ⟨true, false, date 2026 1 2⟩
    s105_001a1 noHolidays m (date 2026 2 2) = true ∧
      s105_001a1 noHolidays m (date 2026 2 3) = false := by decide
example : s105_001d true true = false ∧ s105_001eInterlocutoryAppeal = false ∧
    s105_001f true = [.contempt, .chapter157] ∧ s105_001g .childSupport = true ∧
    s105_001g .somethingElse = false := by decide

-- § 106.002: no more than the reasonable and necessary amount, and no contempt.
example : s106_002aDirectPayment .suitUnderTitle 4_000_00 5_000_00 = true := by decide
example : s106_002a .habeasCorpus 5_000_00 5_000_00 = true ∧
    s106_002a .motionUnderTitle 5_000_01 5_000_00 = false ∧
    s106_002a .outsideTitle 1_00 5_000_00 = false := by decide
example : s106_002b .debtRemedy = true ∧ s106_002b .contempt = false := by decide

-- § 201.015: notice on Thursday 11 July 1996 gives until Tuesday the 16th.
example : thirdWorkingDay noHolidays (date 1996 7 11) = date 1996 7 16 := by decide
/-- A request filed on the last day. -/
private def request : Request Nat :=
  { noticeReceived := date 2026 3 6, orderSigned := date 2026 3 6,
    filed := date 2026 3 11, issues := [1, 2] }
example : goodRequest noHolidays none request = true ∧
    goodRequest noHolidays none { request with filed := date 2026 3 12 } = false ∧
    goodRequest noHolidays none { request with issues := ([] : List Nat) } = false ∧
    goodRequest noHolidays none { request with appointment := .childProtection } = false := by
  decide
-- (e): another party filed on the 11th, so the 16th is still in time.
example : requestTimely noHolidays (some (date 2026 3 11))
    { request with filed := date 2026 3 16 } = true := by decide
example : s201_015cWitnesses [request] 2 = true ∧ s201_015cWitnesses [request] 3 = false := by
  decide
example : s201_015cMayConsider .juryChargeAndVerdict = true ∧ s201_015d false = false ∧
    s201_015h true false true = true ∧ s201_015i true true = false := by decide
-- (f): filed 11 March 2026; the 30th day is Friday 10 April.
example : s201_015f noHolidays (date 2026 3 11) (date 2026 4 10) true = true ∧
    s201_015f noHolidays (date 2026 3 11) (date 2026 4 13) true = false := by decide

-- § 9.007(c): signed 2 March 2026: 31 March is too soon, 1 April will do.
example : s9_007c ⟨date 2026 3 2, []⟩ (date 2026 3 31) = false ∧
    s9_007c ⟨date 2026 3 2, []⟩ (date 2026 4 1) = true := by decide
-- With a timely motion overruled on 1 May, the first day is 31 May.
example : s9_007cFirstDay ⟨date 2026 3 2, [⟨true, .overruledByOrder (date 2026 5 1)⟩]⟩
    = some (date 2026 5 31) := by decide
example : s9_007a ⟨true, false⟩ = true ∧ s9_007a ⟨false, false⟩ = false ∧
    s9_007b ⟨true, true⟩ = ⟨true, true, true⟩ := by decide

end Examples

namespace CaseLaw

/-- `s156_401a2Amount`, `differsByGuidelineBase`, `percent_base_matters`. -/
def percentBase : OpenQuestion where
  sections := [(.FA, "156.401")]
  question := "In § 156.401(a)(2), \"differs by either 20 percent or $100\": is the 20 percent \
    taken of the amount under the order or of the amount under the guidelines?"
  assumed := "Of the amount under the order (`s156_401a2Amount`)."

/-- `Suit.filed`, `s156_401a2Time`. -/
def whenThreeYearsMeasured : OpenQuestion where
  sections := [(.FA, "156.401")]
  question := "Must the three years of § 156.401(a)(2) have run when the suit to modify is \
    filed, or is it enough that they have run by the hearing or the new order?"
  assumed := "They are counted to the day of filing."

/-- `s156_401c1`, `s156_401d`. -/
def deemedChangeTiming : OpenQuestion where
  sections := [(.FA, "156.401")]
  question := "Is an obligor's incarceration of more than 180 days, or release from \
    incarceration, a change \"since\" the order when the incarceration began before the order \
    was rendered?"
  assumed := "For (c-1), only an incarceration begun after the date measured from; for (d), a \
    release after it."

/-- `mayModify`, `agreed_order_lacking_dental_two_answers`. -/
def agreedOrderLackingCoverage : OpenQuestion where
  sections := [(.FA, "156.401"), (.GV, "311.026")]
  question := "In a Title IV-D case, may an agreed order that departs from the guidelines be \
    modified under § 156.401(a-2) to add medical or dental support without the change of \
    circumstances that (a-1) says is the only way to modify it?"
  assumed := "Yes: (a-2) applies (`mayModify`)."

/-- `requestTimely`. -/
def crossRequest : OpenQuestion where
  sections := [(.FA, "201.015"), (.FA, "201.1042")]
  question := "Does § 201.015(e) give another party a second period besides the one under \
    § 201.015(a) (or § 201.1042(b) for a Title IV-D associate judge), so that the later of the \
    two controls?"
  assumed := "Yes (`requestTimely`)."

/-- `s201_015cWitnesses`. -/
def unspecifiedIssues : OpenQuestion where
  sections := [(.FA, "201.015")]
  question := "In a de novo hearing under § 201.015, may a party present witnesses on an issue \
    that no request specified?"
  assumed := "No (`s201_015cWitnesses`)."

/-- `s9_007cFirstDay`. -/
def severalMotions : OpenQuestion where
  sections := [(.FA, "9.007")]
  question := "With several timely post-judgment motions overruled on different days, from \
    which does the 30-day wait of § 9.007(c) run?"
  assumed := "From the last one overruled (`s9_007cFirstDay`)."

/-- `s156_401a2IVD`. -/
def addedCoverageMatchesMissing : OpenQuestion where
  sections := [(.FA, "156.401")]
  question := "Under § 156.401(a-2), where a Title IV-D order lacks only one of health care \
    coverage and dental care coverage, may it be modified without a showing of change to add \
    support of the other kind?"
  assumed := "No (`s156_401a2IVD`): the support added must match the coverage missing."

/-- `thirdWorkingDay`. -/
def deNovoWorkingDay : OpenQuestion where
  sections := [(.FA, "201.015")]
  question := "What is a \"working day\" in § 201.015(a) and (e)?"
  assumed := "A Monday to Friday that is not a legal holiday (`thirdWorkingDay`)."

/-- `s201_015d`, `goodRequest`. -/
def noticeNotACondition : OpenQuestion where
  sections := [(.FA, "201.015")]
  question := "Does a request for a de novo hearing lose its effect if notice of it is not given \
    to the opposing attorney under Rule 21a, as § 201.015(d) requires?"
  assumed := "No: the notice is a duty, not a condition of the request (`goodRequest`)."

/-- `Confinement.periodDays`, `s156_401c1`. -/
def incarcerationPeriod : OpenQuestion where
  sections := [(.FA, "156.401")]
  question := "Is the \"period exceeding 180 days\" of § 156.401(c-1) the whole period of the \
    incarceration, including time still to be served under a sentence, or only the time served \
    when the court is asked to modify?"
  assumed := "The whole period (`Confinement.periodDays`)."

/-- `mayModify`. -/
def guidelinesDifferenceCompels : OpenQuestion where
  sections := [(.FA, "156.401")]
  question := "When it has been three years and the award differs by 20 percent or $100 from \
    the guideline amount, must the court modify the order?"
  assumed := "No: § 156.401(a) says the court may (`mayModify` is a permission)."

-- The "..." skips only the reporter's page mark "*522".
def guidelinesDifferenceCompels_ruling : Ruling guidelinesDifferenceCompels where
  citation := "In re D.S., 76 S.W.3d 512, 521-22 (Tex. App.—Houston [14th Dist.] 2002, no pet.)"
  opinion := 5102377
  court := .appeals
  words := "Although Leslie meets these requirements, it is within the trial court’s discretion \
    whether to follow ... the child-support guidelines in deciding whether to modify a prior \
    order."
  holding := "Meeting the three-year, 20-percent-or-$100 test does not require a modification; \
    the trial court keeps its discretion."
  changed := false
  currency := "§ 156.401 has since been amended; (a) still says the court \"may modify\" and \
    (a)(2) keeps the three years, 20 percent and $100. The order in D.S. was an agreed one: \
    today (a-1), added in 2005 (H.B. 260), would not let (a)(2) reach it if it departed from the \
    guidelines."

/-- `s106_002a`. -/
def prevailingParty : OpenQuestion where
  sections := [(.FA, "106.002")]
  question := "May fees be awarded under § 106.002 only to a prevailing party, or only on a \
    finding of good cause?"
  assumed := "Neither is required (`s106_002a`). Courts of appeals disagree: Coburn v. Moreland \
    (Austin 2014) requires neither; London v. London (Houston [14th Dist.] 2005, pet. denied) \
    requires good cause to award fees to a party who did not prevail."

theorem prevailingParty_settled : Settled prevailingParty := sorry

/-- `s106_002b`. -/
def feesAsChildSupport : OpenQuestion where
  sections := [(.FA, "106.002")]
  question := "In a modification suit that enforces nothing, may fees awarded under § 106.002 \
    be deemed additional child support and enforced as child support is?"
  assumed := "No: § 106.002(b) gives the means for a debt (`s106_002b`)."

def feesAsChildSupport_ruling : Ruling feesAsChildSupport where
  citation := "Guillory v. Boykins, 442 S.W.3d 682 (Tex. App.—Houston [1st Dist.] 2014), \
    following Tucker v. Thomas, 419 S.W.3d 292 (Tex. 2013)"
  opinion := 3099813
  court := .appeals
  words := "Section 106.002 does not allow for attorney’s fees to be deemed as additional child \
    support or for payment of such attorney’s fees to be enforced through garnishment of wages."
  holding := "Outside an enforcement proceeding under chapter 157, fees under § 106.002 cannot \
    be made child support or withheld from wages as such."
  changed := false
  currency := "§ 106.002 was amended in 2025; (b) still reads \"any means available for the \
    enforcement of a judgment for debt\", the words Guillory applied. Whether a suit that both \
    modifies and enforces is different is not decided by this holding."

/-- `s9_007b`. -/
def alteringOrderVoid : OpenQuestion where
  sections := [(.FA, "9.007")]
  question := "§ 9.007(b) calls an order that alters the division \"beyond the power of the \
    divorce court\" and \"unenforceable\". Is it void?"
  assumed := "Yes (`s9_007b`)."

def alteringOrderVoid_ruling : Ruling alteringOrderVoid where
  citation := "Dalton v. Dalton, 551 S.W.3d 126 (Tex. 2018)"
  opinion := 4290437
  court := .highest
  words := "The order, having been made without authority, is void. See Gainous, 219 S.W.3d at \
    108 (“Accordingly, we hold that section 9.007 is jurisdictional and that orders violating \
    its restrictions are void.”)"
  holding := "A post-decree order that gives a former spouse more of a retirement account than \
    the decree divided is without authority and void."
  changed := false
  currency := "Decided in 2018, after the 2017 amendment of § 9.007; the opinion quotes (a) \
    and (b) as they now read."

theorem percentBase_settled : Settled percentBase := sorry
theorem whenThreeYearsMeasured_settled : Settled whenThreeYearsMeasured := sorry
theorem deemedChangeTiming_settled : Settled deemedChangeTiming := sorry
theorem agreedOrderLackingCoverage_settled : Settled agreedOrderLackingCoverage := sorry
theorem crossRequest_settled : Settled crossRequest := sorry
theorem unspecifiedIssues_settled : Settled unspecifiedIssues := sorry
theorem severalMotions_settled : Settled severalMotions := sorry
theorem addedCoverageMatchesMissing_settled : Settled addedCoverageMatchesMissing := sorry
theorem deNovoWorkingDay_settled : Settled deNovoWorkingDay := sorry
theorem noticeNotACondition_settled : Settled noticeNotACondition := sorry
theorem incarcerationPeriod_settled : Settled incarcerationPeriod := sorry

end CaseLaw

end TxLaw.Rules.FA.SupportModificationAndSuitOrders
