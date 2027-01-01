import TxLaw.Rules.Core

/-!
# Penal Code §§ 1.02, 1.04, 32.32, 38.122

Objectives of the code, territorial jurisdiction, false statement to obtain
property or credit, and falsely holding oneself out as a lawyer. From the
official text as downloaded.

**Modelled.**
* § 1.02: the description of the conduct the code is meant to deal with, and the
  objectives of subdivisions (1)(A)-(C) and (2)-(6) as an enumeration.
* § 1.04: the grounds of (a)(1)-(4); (b)'s two "results" of criminal homicide,
  the presumption from a body found here (§ 2.05(a): it goes to the jury unless
  the evidence as a whole clearly precludes it, and the jury may decline it) and
  the defense when death alone is the basis; (c) omissions; (d) what "this state"
  includes. § 1.03(b) (Title 1 reaches offenses defined by other laws).
* § 32.32: (a) "credit"; the offenses of (b) and (b-1); the seven grades of (c),
  with the text in force before 1 September 2015 as a dated version (H.B. 1396,
  84th Leg., §§ 14, 16 and 30(a): the former law governs an offense any element
  of which occurred before that date); the value deemed by § 32.02(c) when value
  cannot be ascertained; the duty of (d) and the attorney general's consent
  jurisdiction of (e).
* § 38.122: the offense and its licence exception in (a), the grade of (b) and
  the "serious crime" clause of (c); "economic benefit" as § 38.01(3) defines it,
  with the instances it lists.

**Not modelled.**
* § 1.02 states purposes. It defines no offense and no defense (§ 1.03(a)), so
  nothing here computes a result from the objectives.
* Whether conduct amounts to an attempt, solicitation or conspiracy, or makes
  one criminally responsible for another's conduct (chs. 7 and 15): findings.
* Texts of §§ 1.02 and 1.04 before 1 September 1994.
* § 32.32: what is "material", "false or misleading", a "written" statement or
  an "appraisal" (findings); how value is found (§ 32.02(a), (b), (d));
  aggregation under § 32.03, which speaks of amounts "obtained", while this
  offense needs nothing obtained; increases from outside the section (see
  `TxLaw.Rules.PE.PunishmentIncreases`); § 1.09. Grades for an offense before
  1 September 2001 (the older text is not on disk). (b-1) was added effective
  1 September 2009 (`b1Since`). Item (a)(7), "a mortgage loan", the words
  "including a mortgage loan" in (b), replacing "for himself or another", and
  subsections (d) and (e) date from 1 September 2007 (H.B. 716, § 5); (d)(10)
  from 2009. `isCredit` takes no date.
* § 38.122: what it is to hold oneself out, and what else is "reasonably
  regarded as an economic gain or advantage" under § 38.01(3) (findings); who
  the State Bar of Texas admits (Gov't Code ch. 81); § 38.123. Added effective
  1 September 1993.

Two questions are answered by a court: § 1.04 is no bar to a civil protective
order (`CaseLaw.civilProtectiveOrder_ruling`), and § 32.32(b) does not require
that anything be obtained (`CaseLaw.acquisitionRequired_ruling`).

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.ObjectivesJurisdictionAndDocumentFraud

/-! ## § 1.02: objectives of code -/

/-- What § 1.02's first sentence asks of conduct the code is meant to deal with. -/
structure Harmful where
  /-- "unjustifiably" -/
  unjustifiable : Bool := true
  /-- "inexcusably" -/
  inexcusable : Bool := true
  /-- "causes ... harm" -/
  causesHarm : Bool := false
  /-- "threatens harm" -/
  threatensHarm : Bool := false
  /-- to "individual or public interests for which state protection is appropriate" -/
  interestForStateProtection : Bool := true
  deriving DecidableEq, Repr

/-- § 1.02: "conduct that unjustifiably and inexcusably causes or threatens harm
to those individual or public interests for which state protection is
appropriate". A statement of purpose, not an element of any offense. -/
def dealtWith (c : Harmful) : Bool :=
  c.unjustifiable && c.inexcusable && (c.causesHarm || c.threatensHarm)
    && c.interestForStateProtection

/-- The three means of § 1.02(1). -/
inductive SafetyMeans where
  /-- (1)(A): "the deterrent influence of the penalties hereinafter provided" -/
  | deterrence
  /-- (1)(B): "the rehabilitation of those convicted of violations of this code" -/
  | rehabilitation
  /-- (1)(C): "such punishment as may be necessary to prevent likely recurrence
  of criminal behavior" -/
  | preventRecurrence
  deriving DecidableEq, Repr

/-- The objectives the code's provisions "are intended, and shall be construed,
to achieve". -/
inductive Objective where
  /-- (1): "to insure the public safety through" -/
  | publicSafety (through : SafetyMeans)
  /-- (2): "by definition and grading of offenses to give fair warning of what is
  prohibited and of the consequences of violation" -/
  | fairWarning
  /-- (3): "to prescribe penalties that are proportionate to the seriousness of
  offenses and that permit recognition of differences in rehabilitation
  possibilities among individual offenders" -/
  | proportionatePenalties
  /-- (4): "to safeguard conduct that is without guilt from condemnation as criminal" -/
  | safeguardGuiltless
  /-- (5): "to guide and limit the exercise of official discretion in law
  enforcement to prevent arbitrary or oppressive treatment of persons suspected,
  accused, or convicted of offenses" -/
  | limitDiscretion
  /-- (6): "to define the scope of state interest in law enforcement against
  specific offenses and to systematize the exercise of state criminal jurisdiction" -/
  | defineScope
  deriving DecidableEq, Repr

/-- The subdivision of § 1.02 that states an objective. -/
def Objective.subdivision : Objective → Nat
  | .publicSafety _ => 1 | .fairWarning => 2 | .proportionatePenalties => 3
  | .safeguardGuiltless => 4 | .limitDiscretion => 5 | .defineScope => 6

def Objective.all : List Objective :=
  [.publicSafety .deterrence, .publicSafety .rehabilitation, .publicSafety .preventRecurrence,
   .fairWarning, .proportionatePenalties, .safeguardGuiltless, .limitDiscretion, .defineScope]

theorem objectives_listed (o : Objective) : o ∈ Objective.all ∧
    1 ≤ o.subdivision ∧ o.subdivision ≤ 6 := by
  cases o with
  | publicSafety m => cases m <;> decide
  | _ => decide

example : dealtWith { threatensHarm := true } = true := by decide
example : dealtWith { causesHarm := true, inexcusable := false } = false := by decide
example : dealtWith {} = false := by decide
example : Objective.safeguardGuiltless.subdivision = 4 := by decide

/-! ## § 1.04: territorial jurisdiction -/

/-- What lies at a place, for § 1.04(d). -/
inductive Medium where
  | land | water | airSpace
  deriving DecidableEq, Repr

/-- A place where conduct or a result occurred. -/
structure Spot where
  medium : Medium := .land
  /-- Land or water "over which this state has power to define offenses", or
  the air space above it. -/
  stateMayDefineOffenses : Bool
  deriving DecidableEq, Repr

/-- § 1.04(d): "This state includes the land and water and the air space above
the land and water over which this state has power to define offenses." -/
def inState (s : Spot) : Bool := s.stateMayDefineOffenses

def texas : Spot := { stateMayDefineOffenses := true }
def elsewhere : Spot := { stateMayDefineOffenses := false }

example : inState { medium := .airSpace, stateMayDefineOffenses := true } = true := by decide
example : inState elsewhere = false := by decide

/-- The facts of a criminal homicide (§ 19.01) that § 1.04(b) asks about. -/
structure Homicide where
  /-- Where the physical impact causing death occurred, if shown. -/
  impactAt : Option Spot := none
  /-- Where the evidence places the death, if any of it does. A place outside
  this state does not by itself defeat the presumption: it bears on the two
  findings about the presumption below. -/
  deathAt : Option Spot := none
  /-- Where the victim's body was found. -/
  bodyFoundAt : Option Spot := none
  /-- § 2.05(a)(1): "the court is satisfied that the evidence as a whole clearly
  precludes a finding beyond a reasonable doubt" that the death occurred here. -/
  presumptionPrecluded : Bool := false
  /-- The factfinder declines the presumption that the death occurred here
  (§ 2.05(a)(2)(B): it "may find" the fact "but it is not bound to so find"). -/
  presumptionDeclined : Bool := false
  /-- "the conduct that constitutes the offense is" made criminal "in the
  jurisdiction where the conduct occurred". -/
  criminalWhereConducted : Bool := true
  deriving DecidableEq, Repr

/-- Where a duty to act comes from, for § 1.04(c). -/
inductive DutySource where
  /-- "a duty imposed on an actor by a statute of this state" -/
  | texasStatute
  /-- A contract, an ordinance, another state's law, or anything else. -/
  | other
  deriving DecidableEq, Repr

/-- § 1.04(a)(4): conduct here aimed at "an offense in another jurisdiction". -/
structure Abroad where
  /-- The conduct inside this state "constitutes an attempt, solicitation, or
  conspiracy to commit, or establishes criminal responsibility for the commission
  of," that offense. -/
  inchoateOrResponsibilityHere : Bool := true
  /-- It is an offense "in another jurisdiction". -/
  offenseThere : Bool
  /-- It "is also an offense under the laws of this state". -/
  offenseUnderTexasLaw : Bool
  deriving DecidableEq, Repr

/-- What § 1.04 asks about one charge. -/
structure Connection where
  /-- (a): the person commits the offense "by his own conduct" ... -/
  ownConduct : Bool := true
  /-- ... "or the conduct of another for which he is criminally responsible". -/
  anotherForWhomResponsible : Bool := false
  /-- Where conduct "that is an element of the offense" occurred. -/
  elementConductAt : List Spot := []
  /-- Where a result "that is an element of the offense" occurred. Not used for
  criminal homicide, where (b) says what a result is. -/
  resultAt : List Spot := []
  /-- Set when "the offense is criminal homicide". -/
  homicide : Option Homicide := none
  /-- (a)(2): "the conduct outside this state constitutes an attempt to commit an
  offense inside this state". -/
  outsideAttempt : Bool := false
  /-- (a)(3): "the conduct outside this state constitutes a conspiracy to commit
  an offense inside this state". -/
  outsideConspiracy : Bool := false
  /-- (a)(3): where acts "in furtherance of the conspiracy" occurred. -/
  furtheranceActAt : List Spot := []
  /-- (a)(4) -/
  abroad : Option Abroad := none
  /-- (c): the offense is "based on an omission to perform a duty" from here. -/
  omission : Option DutySource := none
  deriving DecidableEq, Repr

/-- (a): "This state has jurisdiction over an offense that a person commits by
his own conduct or the conduct of another for which he is criminally
responsible". -/
def commits (c : Connection) : Bool := c.ownConduct || c.anotherForWhomResponsible

/-- (b): "a 'result' is either the physical impact causing death or the death
itself": the impact occurred here. -/
def impactInside (h : Homicide) : Bool := h.impactAt.any inState

/-- (b): "If the body of a criminal homicide victim is found in this state, it is
presumed that the death occurred in this state." -/
def deathPresumed (h : Homicide) : Bool := h.bodyFoundAt.any inState

/-- § 2.05(a)(1): "the issue of the existence of the presumed fact must be
submitted to the jury, unless the court is satisfied that the evidence as a
whole clearly precludes a finding beyond a reasonable doubt of the presumed
fact". -/
def presumptionSubmitted (h : Homicide) : Bool := deathPresumed h && !h.presumptionPrecluded

/-- Whether the death occurred here: the evidence places it here, or the
presumption is submitted and the jury takes it (§ 2.05(a)(2)(B)). -/
def deathInside (h : Homicide) : Bool :=
  h.deathAt.any inState || (presumptionSubmitted h && !h.presumptionDeclined)

/-- A "result that is an element of the offense occurs inside this state". -/
def resultInside (c : Connection) : Bool :=
  match c.homicide with
  | some h => impactInside h || deathInside h
  | none => c.resultAt.any inState

/-- (a)(1): "either the conduct or a result that is an element of the offense
occurs inside this state". -/
def a1 (c : Connection) : Bool := c.elementConductAt.any inState || resultInside c

/-- (a)(2). Attempt only: the subdivision does not name solicitation. -/
def a2 (c : Connection) : Bool := c.outsideAttempt

/-- (a)(3): the conspiracy formed outside, "and an act in furtherance of the
conspiracy occurs inside this state". -/
def a3 (c : Connection) : Bool := c.outsideConspiracy && c.furtheranceActAt.any inState

/-- (a)(4) -/
def a4 (c : Connection) : Bool :=
  c.abroad.any fun x => x.inchoateOrResponsibilityHere && x.offenseThere && x.offenseUnderTexasLaw

/-- (c): "An offense based on an omission to perform a duty imposed on an actor
by a statute of this state is committed inside this state regardless of the
location of the actor at the time of the offense." -/
def subsectionC (c : Connection) : Bool := c.omission == some .texasStatute

/-- (b): "death alone is the basis for jurisdiction": the death occurred here
and nothing else connects the offense to this state. The impact is a "result"
too, so an impact here means death is not alone. -/
def deathAlone (c : Connection) : Bool :=
  c.homicide.any fun h => deathInside h && !impactInside h && !c.elementConductAt.any inState
    && !a2 c && !a3 c && !a4 c && !subsectionC c

/-- (b): "it is a defense to the exercise of jurisdiction by this state that the
conduct that constitutes the offense is not made criminal in the jurisdiction
where the conduct occurred". Raised and decided as § 2.03(c)-(d) says. -/
def deathAloneDefense (c : Connection) : Bool :=
  deathAlone c && c.homicide.any fun h => !h.criminalWhereConducted

/-- § 1.04 as a whole. -/
def hasJurisdiction (c : Connection) : Bool :=
  commits c && (a1 c || a2 c || a3 c || a4 c || subsectionC c) && !deathAloneDefense c

/-- § 1.03(b): "The provisions of Titles 1, 2, and 3 apply to offenses defined
by other laws, unless the statute defining the offense provides otherwise".
Whether §§ 1.02 and 1.04, both in Title 1, reach an offense. -/
def titleOneApplies (definedInPenalCode otherwiseProvided : Bool) : Bool :=
  definedInPenalCode || !otherwiseProvided

/-- A proceeding in which territorial jurisdiction might be raised. -/
inductive Proceeding where
  | criminalProsecution
  /-- An application for a protective order under Code Crim. Proc. ch. 7B. -/
  | civilProtectiveOrder
  deriving DecidableEq, Repr

/-- Whether want of § 1.04 jurisdiction bars a proceeding. Following *Goldstein
v. Sabatino* (`CaseLaw.civilProtectiveOrder_ruling`): only a prosecution. -/
def territorialBar (p : Proceeding) (c : Connection) : Bool :=
  p == .criminalProsecution && !hasJurisdiction c

-- (a)(1): conduct here and death there, or the reverse
#guard hasJurisdiction { elementConductAt := [texas], resultAt := [elsewhere] }
#guard hasJurisdiction { elementConductAt := [elsewhere], resultAt := [texas] }
#guard !hasJurisdiction { elementConductAt := [elsewhere], resultAt := [elsewhere] }
-- neither own conduct nor a party's responsibility
#guard !hasJurisdiction { ownConduct := false, elementConductAt := [texas] }
#guard hasJurisdiction
  { ownConduct := false, anotherForWhomResponsible := true, elementConductAt := [texas] }
-- (a)(2), (a)(3)
#guard hasJurisdiction { elementConductAt := [elsewhere], outsideAttempt := true }
#guard hasJurisdiction { outsideConspiracy := true, furtheranceActAt := [elsewhere, texas] }
#guard !hasJurisdiction { outsideConspiracy := true, furtheranceActAt := [elsewhere] }
-- (a)(4): an offense there that is not one here does not count
#guard hasJurisdiction { abroad := some { offenseThere := true, offenseUnderTexasLaw := true } }
#guard !hasJurisdiction { abroad := some { offenseThere := true, offenseUnderTexasLaw := false } }
#guard !hasJurisdiction { abroad := some { offenseThere := false, offenseUnderTexasLaw := true } }
-- (b): body found here; conduct lawful where done
#guard hasJurisdiction { homicide := some { bodyFoundAt := some texas } }
#guard !hasJurisdiction { homicide := some { bodyFoundAt := some texas, presumptionDeclined := true } }
-- evidence of death elsewhere does not by itself keep the presumption from the jury
#guard hasJurisdiction { homicide := some { bodyFoundAt := some texas, deathAt := some elsewhere } }
#guard !hasJurisdiction
  { homicide := some
      { bodyFoundAt := some texas, deathAt := some elsewhere, presumptionDeclined := true } }
#guard !hasJurisdiction
  { homicide := some
      { bodyFoundAt := some texas, deathAt := some elsewhere, presumptionPrecluded := true } }
#guard !hasJurisdiction { homicide := some { deathAt := some elsewhere } }
#guard !hasJurisdiction
  { homicide := some { deathAt := some texas, criminalWhereConducted := false } }
#guard hasJurisdiction
  { homicide := some
      { impactAt := some texas, deathAt := some texas, criminalWhereConducted := false } }
#guard hasJurisdiction { homicide := some { impactAt := some texas, deathAt := some elsewhere } }
-- (c)
#guard hasJurisdiction { omission := some .texasStatute, elementConductAt := [elsewhere] }
#guard !hasJurisdiction { omission := some .other, elementConductAt := [elsewhere] }

/-- **Evidence of a death elsewhere does not settle the matter**: with the body
found here, it turns on what the court and the jury do with the presumption. -/
theorem body_here_evidence_elsewhere :
    let h : Homicide := { bodyFoundAt := some texas, deathAt := some elsewhere }
    deathInside h = true ∧ deathInside { h with presumptionDeclined := true } = false ∧
      deathInside { h with presumptionPrecluded := true } = false := by decide

/-- **Element conduct inside the state is always enough**, wherever any result
occurred and whatever the law of the other place. -/
theorem element_conduct_inside (c : Connection) (s : Spot) (hc : commits c = true)
    (hm : s ∈ c.elementConductAt) (hs : inState s = true) : hasJurisdiction c = true := by
  have h : c.elementConductAt.any inState = true := List.any_eq_true.mpr ⟨s, hm, hs⟩
  have hd : deathAloneDefense c = false := by
    cases hh : c.homicide <;> simp [deathAloneDefense, deathAlone, hh, h]
  simp [hasJurisdiction, hc, hd, a1, h]

/-- **An omitted statutory duty needs no presence here** (c). -/
theorem omission_anywhere (c : Connection) (hc : commits c = true)
    (ho : c.omission = some .texasStatute) : hasJurisdiction c = true := by
  have hC : subsectionC c = true := by simp [subsectionC, ho]
  have hd : deathAloneDefense c = false := by
    cases hh : c.homicide <;> simp [deathAloneDefense, deathAlone, hh, hC]
  simp [hasJurisdiction, hc, hd, hC]

/-- **The defense of (b) never reaches an impact inflicted here.** -/
theorem no_defense_for_impact_here (c : Connection) (h : Homicide) (hh : c.homicide = some h)
    (hi : impactInside h = true) : deathAloneDefense c = false := by
  simp [deathAloneDefense, deathAlone, hh, hi]

/-- **With nothing done or resulting here**, only an outside attempt, an outside
conspiracy, (a)(4) or a statutory omission can give jurisdiction. Outside
conduct that is only a solicitation of an offense here is none of these: (a)(2)
names attempt and (a)(3) conspiracy. -/
theorem nothing_here (c : Connection) (hc : c.elementConductAt.any inState = false)
    (hr : resultInside c = false) (h2 : c.outsideAttempt = false)
    (h3 : c.outsideConspiracy = false) (h4 : c.abroad = none) (ho : c.omission = none) :
    hasJurisdiction c = false := by
  simp [hasJurisdiction, a1, a2, a3, a4, subsectionC, hc, hr, h2, h3, h4, ho]

/-- **A protective order is never barred** for want of § 1.04 jurisdiction. -/
theorem no_bar_to_protective_order (c : Connection) :
    territorialBar .civilProtectiveOrder c = false := rfl

/-! ## § 32.32: false statement to obtain property or credit -/

/-- What § 32.32(a) lists, and anything else. -/
inductive CreditKind where
  /-- (a)(1): "a loan of money" -/
  | loanOfMoney
  /-- (a)(2): "furnishing property or service on credit" -/
  | propertyOrServiceOnCredit
  /-- (a)(3): "extending the due date of an obligation" -/
  | extendingDueDate
  /-- (a)(4): "comaking, endorsing, or guaranteeing a note or other instrument
  for obtaining credit" -/
  | comakingEndorsingOrGuaranteeing
  /-- (a)(5): "a line or letter of credit" -/
  | lineOrLetterOfCredit
  /-- (a)(6): "a credit card, as defined in Section 32.31", that is, meeting
  § 32.31(a)(2). -/
  | creditCard
  /-- (a)(7): "a mortgage loan" -/
  | mortgageLoan
  /-- Not listed; `creditAnyway` is the finding that it is credit. -/
  | unlisted (creditAnyway : Bool)
  deriving DecidableEq, Repr

/-- (a): "'credit' includes". **A choice:** "includes" does not close the list
(`CaseLaw.creditListOpen`). -/
def isCredit : CreditKind → Bool
  | .unlisted creditAnyway => creditAnyway
  | _ => true

/-- § 32.01(2): what "property" means in this chapter. -/
inductive PropertyKind where
  /-- (A): "real property" -/
  | real
  /-- (B): "tangible or intangible personal property including anything severed from land" -/
  | personal
  /-- (C): "a document, including money, that represents or embodies anything of value" -/
  | document
  deriving DecidableEq, Repr

/-- What the statement was made to get. -/
inductive Sought where
  | property (kind : PropertyKind)
  | credit (kind : CreditKind)
  /-- Neither: a service not on credit, a job, a permit. -/
  | neither
  deriving DecidableEq, Repr

/-- "to obtain property or credit" -/
def Sought.isPropertyOrCredit : Sought → Bool
  | .property _ => true
  | .credit k => isCredit k
  | .neither => false

/-- One statement, as (b) and (b-1) ask about it. Nothing here records whether
anything was obtained: see `CaseLaw.acquisitionRequired_ruling`. -/
structure Statement where
  /-- "intentionally or knowingly makes" -/
  mental : Culpability := .knowing
  made : Bool := true
  /-- "written statement" -/
  written : Bool := true
  /-- "false or misleading" -/
  falseOrMisleading : Bool := true
  /-- "materially" -/
  material : Bool := true
  /-- (b): what it was made "to obtain", if anything. -/
  toObtain : Sought := .neither
  /-- (b-1): made "in providing an appraisal of real property". -/
  inAppraisalOfRealProperty : Bool := false
  /-- (b-1): the appraisal is provided "for compensation". -/
  forCompensation : Bool := false
  deriving DecidableEq, Repr

/-- The words (b) and (b-1) share: "intentionally or knowingly makes a
materially false or misleading written statement". -/
def falseWriting (s : Statement) : Bool :=
  s.mental.proves .knowing && s.made && s.written && s.falseOrMisleading && s.material

/-- (b): "... to obtain property or credit, including a mortgage loan." -/
def offenseB (s : Statement) : Bool := falseWriting s && s.toObtain.isPropertyOrCredit

/-- (b-1): "... in providing an appraisal of real property for compensation." -/
def offenseB1 (s : Statement) : Bool :=
  falseWriting s && s.inAppraisalOfRealProperty && s.forCompensation

/-- (b-1) took effect 1 September 2009 (H.B. 2840, §§ 5-6). -/
def b1Since : Day := date 2009 9 1

/-- Whether a statement made on day `d` is an offense under § 32.32. -/
def offenseOn (d : Day) (s : Statement) : Bool := offenseB s || (b1Since ≤ d && offenseB1 s)

/-- The number of offenses under (b) in a set of statements. **A choice:** each
materially false statement is its own offense (`CaseLaw.unitOfProsecution`). -/
def offensesIn (statements : List Statement) : Nat := statements.countP offenseB

def loanApplication : Statement := { toObtain := .credit .loanOfMoney }

#guard offenseB loanApplication
#guard offenseB { toObtain := .property .real }
#guard offenseB { loanApplication with mental := .intentional }
#guard !offenseB { loanApplication with mental := .reckless }
#guard !offenseB { loanApplication with written := false }
#guard !offenseB { loanApplication with material := false }
#guard !offenseB { loanApplication with falseOrMisleading := false }
#guard !offenseB { toObtain := .neither }
#guard offenseB { toObtain := .credit (.unlisted true) } && !offenseB { toObtain := .credit (.unlisted false) }
#guard offenseB1 { inAppraisalOfRealProperty := true, forCompensation := true }
#guard !offenseB1 { inAppraisalOfRealProperty := true }
#guard offenseOn (date 2009 9 1) { inAppraisalOfRealProperty := true, forCompensation := true }
#guard !offenseOn (date 2009 8 31) { inAppraisalOfRealProperty := true, forCompensation := true }
#guard offensesIn [loanApplication, { loanApplication with material := false }, loanApplication] == 2

/-! ### (c): grades. `$100` is `100_00` cents. -/

/-- (c)(1): "less than $100" -/
def c1 (v : Cents) : Bool := v < 100_00
/-- (c)(2): "$100 or more but less than $750" -/
def c2 (v : Cents) : Bool := 100_00 ≤ v && v < 750_00
/-- (c)(3): "$750 or more but less than $2,500" -/
def c3 (v : Cents) : Bool := 750_00 ≤ v && v < 2_500_00
/-- (c)(4): "$2,500 or more but less than $30,000" -/
def c4 (v : Cents) : Bool := 2_500_00 ≤ v && v < 30_000_00
/-- (c)(5): "$30,000 or more but less than $150,000" -/
def c5 (v : Cents) : Bool := 30_000_00 ≤ v && v < 150_000_00
/-- (c)(6): "$150,000 or more but less than $300,000" -/
def c6 (v : Cents) : Bool := 150_000_00 ≤ v && v < 300_000_00
/-- (c)(7): "$300,000 or more" -/
def c7 (v : Cents) : Bool := 300_000_00 ≤ v

/-- (c), read subdivision by subdivision. -/
def cApplies (v : Cents) : Grade → Bool
  | .classC => c1 v | .classB => c2 v | .classA => c3 v | .stateJail => c4 v
  | .third => c5 v | .second => c6 v | .first => c7 v | .capital => false

/-- (c): the grade by "the value of the property or the amount of credit". -/
def gradeC (v : Cents) : Grade :=
  if c1 v then .classC else if c2 v then .classB else if c3 v then .classA
  else if c4 v then .stateJail else if c5 v then .third else if c6 v then .second else .first

/-- The seven tests as conditions on the number of cents. -/
theorem c_bounds (v : Nat) :
    (c1 v = true ↔ v < 100_00) ∧ (c2 v = true ↔ 100_00 ≤ v ∧ v < 750_00) ∧
    (c3 v = true ↔ 750_00 ≤ v ∧ v < 2_500_00) ∧ (c4 v = true ↔ 2_500_00 ≤ v ∧ v < 30_000_00) ∧
    (c5 v = true ↔ 30_000_00 ≤ v ∧ v < 150_000_00) ∧
    (c6 v = true ↔ 150_000_00 ≤ v ∧ v < 300_000_00) ∧ (c7 v = true ↔ 300_000_00 ≤ v) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [c1, c2, c3, c4, c5, c6, c7]

/-- (c) as one chain of thresholds: the "less than" of each subdivision is where
the next begins. -/
theorem gradeC_thresholds (v : Nat) : gradeC v =
    if v < 100_00 then .classC else if v < 750_00 then .classB else if v < 2_500_00 then .classA
    else if v < 30_000_00 then .stateJail else if v < 150_000_00 then .third
    else if v < 300_000_00 then .second else .first := by
  obtain ⟨h1, h2, h3, h4, h5, h6, _⟩ := c_bounds v
  simp only [gradeC, h1, h2, h3, h4, h5, h6]
  repeat' split
  all_goals first | rfl | omega

/-- **The seven bands neither overlap nor leave a gap.** -/
theorem c_exactly_one (v : Nat) (g : Grade) : cApplies v g = true ↔ gradeC v = g := by
  obtain ⟨h1, h2, h3, h4, h5, h6, h7⟩ := c_bounds v
  rw [gradeC_thresholds]
  cases g <;> simp only [cApplies, h1, h2, h3, h4, h5, h6, h7] <;>
    (repeat' split) <;> simp <;> omega

/-- (c) as it read before 1 September 2015: "less than $50"; "$50 or more but
less than $500"; "$500 or more but less than $1,500"; "$1,500 or more but less
than $20,000"; "$20,000 or more but less than $100,000"; "$100,000 or more but
less than $200,000"; "$200,000 or more" (the bracketed matter of H.B. 1396,
§ 16). -/
def gradeC2001 (v : Cents) : Grade :=
  if v < 50_00 then .classC else if v < 500_00 then .classB else if v < 1_500_00 then .classA
  else if v < 20_000_00 then .stateJail else if v < 100_000_00 then .third
  else if v < 200_000_00 then .second else .first

/-- The texts of § 32.32(c) modelled. -/
inductive Version where
  | v2001 | v2015
  deriving DecidableEq, Repr

def Version.since : Version → Day
  | .v2001 => date 2001 9 1 | .v2015 => date 2015 9 1

def Version.all : List Version := [.v2001, .v2015]

/-- The text that governs an offense whose first element occurred on day `d`.
H.B. 1396, § 30(a): "an offense was committed before the effective date of this
Act if any element of the offense occurred before that date." -/
def versionOn (d : Day) : Option Version := inForceOn Version.since Version.all d

/-- What (c) measures. -/
inductive Amount where
  | cents (v : Cents)
  /-- Property whose value "cannot be reasonably ascertained", § 32.02(c). -/
  | propertyUnascertainable
  deriving DecidableEq, Repr

/-- The grade under one text. § 32.02(c) deems an unascertainable value to be
"$750 or more but less than $2,500" (before 2015, "$500 or more but less than
$1,500"); either range is one band of (c). -/
def gradeAmount : Version → Amount → Grade
  | .v2015, .cents v => gradeC v
  | .v2001, .cents v => gradeC2001 v
  | .v2015, .propertyUnascertainable => gradeC 750_00
  | .v2001, .propertyUnascertainable => gradeC2001 500_00

/-- (c), choosing the text by the day of the offense's first element. `none`:
before 1 September 2001, not modelled. -/
def gradeOn (firstElement : Day) (a : Amount) : Option Grade :=
  (versionOn firstElement).map (gradeAmount · a)

/-- (c), as it now reads, for an offense under (b). **A choice:** when nothing, or something else,
was obtained, the property or credit sought is what is measured
(`CaseLaw.valueMeasured`). -/
def gradeB (sought _obtained : Cents) : Grade := gradeC sought

/-- (c), as it now reads, for an offense under (b-1), which obtains neither
property nor credit.
**A choice:** "the value of the property" is the value of the real property
appraised (`CaseLaw.appraisalValue`). -/
def gradeB1 (appraisedPropertyValue : Cents) : Grade := gradeC appraisedPropertyValue

#guard gradeC 99_99 == .classC && gradeC 100_00 == .classB
#guard gradeC 749_99 == .classB && gradeC 750_00 == .classA
#guard gradeC 2_499_99 == .classA && gradeC 2_500_00 == .stateJail
#guard gradeC 29_999_99 == .stateJail && gradeC 30_000_00 == .third
#guard gradeC 149_999_99 == .third && gradeC 150_000_00 == .second
#guard gradeC 299_999_99 == .second && gradeC 300_000_00 == .first
#guard gradeOn (date 2015 8 31) (.cents 60_00) == some .classB
#guard gradeOn (date 2015 9 1) (.cents 60_00) == some .classC
#guard gradeOn (date 2015 8 31) (.cents 200_000_00) == some .first
#guard gradeOn (date 2015 9 1) (.cents 200_000_00) == some .second
#guard gradeOn (date 2001 8 31) (.cents 60_00) == none
#guard gradeOn (date 2020 1 1) .propertyUnascertainable == some .classA
#guard gradeOn (date 2010 1 1) .propertyUnascertainable == some .classA
#guard gradeB 40_000_00 0 == .third
#guard gradeB1 400_000_00 == .first

/-- Every value in the range § 32.02(c) deems is a Class A misdemeanor. -/
theorem deemed_value_classA (v : Nat) (h₁ : 750_00 ≤ v) (h₂ : v < 2_500_00) :
    gradeC v = .classA := by
  exact (c_exactly_one v .classA).mp ((c_bounds v).2.2.1.mpr ⟨h₁, h₂⟩)

/-- **The 2015 amendment raised no grade** for the same value. -/
theorem amendment_never_raised (v : Nat) : gradeC v ≤ gradeC2001 v := by
  have former : gradeC2001 v =
      if v < 50_00 then .classC else if v < 500_00 then .classB else if v < 1_500_00 then .classA
      else if v < 20_000_00 then .stateJail else if v < 100_000_00 then .third
      else if v < 200_000_00 then .second else .first := rfl
  show (gradeC v).rank ≤ (gradeC2001 v).rank
  rw [gradeC_thresholds, former]
  repeat' split
  all_goals first | decide | (simp only [Grade.rank]; omega)

/-! ### (d) and (e): mortgage loans -/

/-- The agencies of (d)(1)-(10), and any other body. -/
inductive Agency where
  /-- (1): "the office of the attorney general" -/
  | attorneyGeneral
  /-- (2): "the Department of Public Safety" -/
  | publicSafety
  /-- (3): "the Texas Department of Insurance" -/
  | insurance
  /-- (4): "the Office of Consumer Credit Commissioner" -/
  | consumerCredit
  /-- (5): "the Texas Department of Banking" -/
  | banking
  /-- (6): "the credit union department" -/
  | creditUnion
  /-- (7): "the Department of Savings and Mortgage Lending" -/
  | savingsAndMortgageLending
  /-- (8): "the Texas Real Estate Commission" -/
  | realEstateCommission
  /-- (9): "the Texas Appraiser Licensing and Certification Board" -/
  | appraiserBoard
  /-- (10): "the Texas Department of Housing and Community Affairs" -/
  | housingAndCommunityAffairs
  | other
  deriving DecidableEq, Repr

/-- Who is investigating, as (d) names them. -/
inductive Investigator where
  /-- "a prosecuting attorney of the United States" -/
  | federalProsecutor
  /-- a prosecuting attorney "of a county or judicial district of this state" -/
  | texasCountyOrDistrictProsecutor
  /-- "a county or state law enforcement agency of this state" -/
  | texasCountyOrStateAgency
  /-- "a federal law enforcement agency" -/
  | federalAgency
  /-- Not named, such as a city police department. -/
  | other
  deriving DecidableEq, Repr

/-- (d): the listed agencies "shall assist" the named investigators "in the
investigation of an offense under this section involving a mortgage loan". -/
def mustAssist (a : Agency) (who : Investigator) (involvesMortgageLoan : Bool) : Bool :=
  a != .other && who != .other && involvesMortgageLoan

/-- (e): "With the consent of the appropriate local county or district attorney,
the attorney general has concurrent jurisdiction with that consenting local
prosecutor to prosecute an offense under this section that involves a mortgage
loan." This subsection only. -/
def agConcurrent (localProsecutorConsents involvesMortgageLoan : Bool) : Bool :=
  localProsecutorConsents && involvesMortgageLoan

#guard mustAssist .banking .federalAgency true
#guard !mustAssist .banking .federalAgency false
#guard !mustAssist .banking .other true
#guard !mustAssist .other .federalProsecutor true
#guard agConcurrent true true && !agConcurrent false true && !agConcurrent true false

/-- (d) imposes no duty to help an investigator it does not name. -/
theorem no_duty_to_unnamed (a : Agency) (m : Bool) : mustAssist a .other m = false := by
  simp [mustAssist]

/-! ## § 38.122: falsely holding oneself out as a lawyer -/

/-- Where a licence is from. -/
inductive LicensingPlace where
  | thisState | anotherState | foreignCountry
  deriving DecidableEq, Repr

/-- One place "where licensed". -/
structure Licence where
  place : LicensingPlace
  /-- "currently licensed to practice law" there. A suspended or inactive
  licence is listed with `false`. -/
  currentlyToPractice : Bool := true
  /-- "in good standing with" that bar or licensing authority (for this state,
  the State Bar of Texas). -/
  goodStanding : Bool := true
  deriving DecidableEq, Repr

/-- § 38.01(3): "'Economic benefit' means anything reasonably regarded as an
economic gain or advantage, including" the four instances below. This is the
chapter's own term, not the "benefit" of § 1.07(a)(7), which also takes in
benefit to another person. -/
structure EconomicGain where
  /-- "accepting or offering to accept employment for a fee" -/
  employmentForFee : Bool := false
  /-- "accepting or offering to accept a fee" -/
  fee : Bool := false
  /-- "entering into a fee contract" -/
  feeContract : Bool := false
  /-- "accepting or agreeing to accept money or anything of value" -/
  moneyOrValue : Bool := false
  /-- Anything else "reasonably regarded as an economic gain or advantage". -/
  otherGainOrAdvantage : Bool := false
  deriving DecidableEq, Repr

/-- § 38.01(3): any one of them is an economic benefit. -/
def economicBenefit (g : EconomicGain) : Bool :=
  g.employmentForFee || g.fee || g.feeContract || g.moneyOrValue || g.otherGainOrAdvantage

#guard economicBenefit { employmentForFee := true } && economicBenefit { fee := true }
#guard economicBenefit { feeContract := true } && economicBenefit { moneyOrValue := true }
#guard economicBenefit { otherGainOrAdvantage := true } && !economicBenefit {}

structure HoldingOut where
  /-- "with intent to obtain": what the person means to get. -/
  intended : EconomicGain := { fee := true }
  /-- "for himself or herself": the person means to get it for that person. -/
  forSelf : Bool := true
  /-- "holds himself or herself out as a lawyer" -/
  holdsOut : Bool := true
  /-- Every place where the person is licensed. -/
  licences : List Licence := []
  deriving DecidableEq, Repr

/-- "currently licensed to practice law in this state, another state, or a
foreign country" -/
def currentlyLicensed (h : HoldingOut) : Bool := h.licences.any (·.currentlyToPractice)

/-- "in good standing with the State Bar of Texas and the state bar or licensing
authority of any and all other states and foreign countries where licensed".
**A choice:** good standing with the State Bar of Texas is asked only of one
licensed in this state, so that "another state, or a foreign country" has effect
for a lawyer never admitted here (`CaseLaw.texasStandingForOutsiders`). -/
def inGoodStanding (h : HoldingOut) : Bool := h.licences.all (·.goodStanding)

/-- The "unless" clause: both halves. -/
def excepted (h : HoldingOut) : Bool := currentlyLicensed h && inGoodStanding h

/-- The other reading of the "unless" clause: standing with the State Bar of
Texas is asked of everyone. -/
def exceptedLiterally (h : HoldingOut) : Bool :=
  excepted h && h.licences.any fun l => l.place == .thisState && l.goodStanding

/-- (a): "with intent to obtain an economic benefit for himself or herself" -/
def intentEconomicBenefit (h : HoldingOut) : Bool := economicBenefit h.intended && h.forSelf

/-- (a): "A person commits an offense if, with intent to obtain an economic
benefit for himself or herself, the person holds himself or herself out as a
lawyer, unless ...". The only mental state in it is that intent
(`CaseLaw.mentalStateAsToLicence`). -/
def s38_122a (h : HoldingOut) : Bool := intentEconomicBenefit h && h.holdsOut && !excepted h

/-- (b): "An offense under Subsection (a) of this section is a felony of the
third degree." -/
def s38_122b (h : HoldingOut) : Option Grade := if s38_122a h then some .third else none

/-- (c): "Final conviction of falsely holding oneself out to be a lawyer is a
serious crime for all purposes and acts, specifically including the State Bar
Rules." -/
def seriousCrime (finalConviction : Bool) : Bool := finalConviction

def neverLicensed : HoldingOut := {}
def texasLawyer : HoldingOut := { licences := [{ place := .thisState }] }
def outOfStateLawyer : HoldingOut := { licences := [{ place := .anotherState }] }

#guard s38_122b neverLicensed == some .third
#guard !s38_122a texasLawyer
#guard !s38_122a outOfStateLawyer
#guard !s38_122a { licences := [{ place := .foreignCountry }] }
#guard s38_122a { neverLicensed with intended := { employmentForFee := true } }
#guard !s38_122a { neverLicensed with intended := {} }
#guard !s38_122a { neverLicensed with forSelf := false }
#guard !s38_122a { neverLicensed with holdsOut := false }
-- current in Texas, suspended elsewhere: "any and all other states"
#guard s38_122a { licences :=
  [{ place := .thisState }, { place := .anotherState, currentlyToPractice := false, goodStanding := false }] }
-- in good standing but nowhere currently licensed to practice
#guard s38_122a { licences := [{ place := .thisState, currentlyToPractice := false }] }
#guard seriousCrime true && !seriousCrime false

/-- **One bad standing anywhere removes the exception.** -/
theorem one_bad_standing (h : HoldingOut) (l : Licence) (hl : l ∈ h.licences)
    (hb : l.goodStanding = false) : excepted h = false := by
  have : inGoodStanding h = false := by
    simp only [inGoodStanding, List.all_eq_false]
    exact ⟨l, hl, by simp [hb]⟩
  simp [excepted, this]

/-- **Two answers:** for a lawyer licensed only in another state and in good
standing there, the two readings of the exception differ. -/
theorem out_of_state_readings_differ :
    excepted outOfStateLawyer = true ∧ exceptedLiterally outOfStateLawyer = false := by decide

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.PE, "1.02"), (.PE, "1.03"), (.PE, "1.04"), (.PE, "1.05"), (.PE, "1.07"), (.PE, "2.03"),
   (.PE, "2.05"), (.PE, "19.01"), (.PE, "31.03"), (.PE, "32.01"), (.PE, "32.02"), (.PE, "32.03"),
   (.PE, "32.31"), (.PE, "32.32"), (.PE, "38.01"), (.PE, "38.122"), (.CR, "7B.001")]

#guard citesExist cites

/-! ## Questions the text leaves open -/

namespace CaseLaw

def civilProtectiveOrder : OpenQuestion where
  sections := [(.PE, "1.04"), (.CR, "7B.001")]
  question := "Does want of territorial jurisdiction under § 1.04 bar a civil protective-order \
    proceeding that rests on conduct that would be a Penal Code offense?"
  assumed := "No: § 1.04 limits criminal prosecutions (`territorialBar`)."

def civilProtectiveOrder_ruling : Ruling civilProtectiveOrder where
  citation := "Goldstein v. Sabatino, No. 22-0678 (Tex. May 24, 2024)"
  opinion := 9974005
  court := .highest
  words := "we therefore hold only that a lack of territorial jurisdiction in the criminal sense \
    is not a jurisdictional bar to a Texas court's consideration of a civil protective-order \
    application"
  holding := "Territorial jurisdiction under § 1.04 is a requirement of criminal prosecutions; a \
    court needs only subject-matter and personal jurisdiction for a Chapter 7B protective order. \
    The Court left open whether conduct wholly elsewhere makes the applicant a victim of a Penal \
    Code offense."
  changed := false
  currency := "Decided in 2024 on § 1.04 as it still reads (last amended 1993)."

def acquisitionRequired : OpenQuestion where
  sections := [(.PE, "32.32"), (.PE, "31.03")]
  question := "Is an offense under § 32.32(b) complete if the actor obtains no property or credit?"
  assumed := "Yes: making the statement to obtain it is the offense; `offenseB` asks for no receipt."

def acquisitionRequired_ruling : Ruling acquisitionRequired where
  citation := "Cheney v. State, 755 S.W.2d 123, 129 (Tex. Crim. App. 1988)"
  opinion := 2406069
  court := .highest
  words := "It is the act of making such statements that is the gravamen of the offense, while \
    actual acquisition of property or credit is not a required element of the offense."
  holding := "§ 32.32 punishes the making of the false statement, not an acquisition, so it is not \
    a special statute that displaces a theft prosecution under § 31.03."
  changed := false
  currency := "Read the text before the value grades and the 2007 rewording of (b); (b) still \
    punishes one who makes the statement 'to obtain property or credit'."

def creditListOpen : OpenQuestion where
  sections := [(.PE, "32.32")]
  question := "Is the list of § 32.32(a), which says 'credit' includes seven things, closed?"
  assumed := "No: something unlisted may be found to be credit (`isCredit`)."

def creditListOpen_statute : StatuteAnswer creditListOpen where
  citation := "Tex. Penal Code §§ 32.32(a), 1.05(a)"
  code := .PE
  sect := "32.32"
  words := "For purposes of this section, \"credit\" includes:"
  holding := "'Includes', unlike 'means', names items within a term without closing it, and § 1.05(a) \
    reads the code by the fair import of its terms. Something not listed may still be \
    'credit'."
  changed := false

def valueMeasured : OpenQuestion where
  sections := [(.PE, "32.32")]
  question := "§ 32.32(c) grades by 'the value of the property or the amount of credit', though \
    nothing need be obtained. Is it what was sought or what was obtained?"
  assumed := "What the statement was made to obtain (`gradeB`)."

theorem valueMeasured_settled : Settled valueMeasured := sorry

def appraisalValue : OpenQuestion where
  sections := [(.PE, "32.32")]
  question := "An offense under (b-1) obtains no property or credit. What value does (c) grade it by?"
  assumed := "The value of the real property appraised (`gradeB1`)."

theorem appraisalValue_settled : Settled appraisalValue := sorry

def unitOfProsecution : OpenQuestion where
  sections := [(.PE, "32.32")]
  question := "Are several materially false statements, made to obtain one loan, one offense or several?"
  assumed := "Each materially false statement is an offense (`offensesIn`)."

theorem unitOfProsecution_settled : Settled unitOfProsecution := sorry

def texasStandingForOutsiders : OpenQuestion where
  sections := [(.PE, "38.122")]
  question := "Must a lawyer licensed only in another state or a foreign country also be in good \
    standing with the State Bar of Texas to come within the exception of § 38.122(a)?"
  assumed := "No: Texas standing is asked only of one licensed in Texas (`inGoodStanding`)."

theorem texasStandingForOutsiders_settled : Settled texasStandingForOutsiders := sorry

def mentalStateAsToLicence : OpenQuestion where
  sections := [(.PE, "38.122")]
  question := "Must the State prove a culpable mental state as to the lack of a licence or good \
    standing under § 38.122(a)?"
  assumed := "No: the only mental state is the intent to obtain an economic benefit (`s38_122a`)."

theorem mentalStateAsToLicence_settled : Settled mentalStateAsToLicence := sorry

end CaseLaw

end TxLaw.Rules.PE.ObjectivesJurisdictionAndDocumentFraud
