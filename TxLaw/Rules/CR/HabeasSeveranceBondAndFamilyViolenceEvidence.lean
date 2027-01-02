import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 11.01, 22.13, 36.09, 38.371 and 42.07

From the official text (current through 2025). Five articles that share no
subject, each in its own namespace:

* `Writ` – art. 11.01: when habeas corpus is the remedy and what the writ is,
  with arts. 11.21 and 11.22 (what "custody" and "restraint" mean).
* `Exoneration` – art. 22.13: the five causes that exonerate a defendant and
  his sureties from a bond forfeiture, what a surety still owes under (b), and
  what art. 23.05(a) adds for the third cause.
* `Severance` – art. 36.09: joint or separate trial of codefendants, and when a
  severance must be ordered.
* `FamilyEvidence` – art. 38.371: which prosecutions it reaches (Family Code
  §§ 71.0021(b), 71.003, 71.005, with Gov't Code §§ 573.022 and 573.024) and
  what either side may offer.
* `Sentence` – art. 42.07: the question before sentence and the only reasons
  that stop it.

**Effective dates.** Art. 38.371 is modelled in all three of its texts, chosen
by the day the criminal proceeding commences, as each act says: H.B. 2645
(2015, from 1 September 2015), S.B. 1250 (2017) and S.B. 2136 (2019). Art.
22.13 was last amended by Acts 2003, ch. 942 (effective 20 June 2003), which
*Safety National v. State* (2008) reports moved the principal's incarceration
there from art. 22.16; that act is not on disk, so its transition clause was
not read and no earlier text is modelled. Art. 36.09 was last amended in 1967, and art. 42.07 reads in
this form from 1 January 2004; earlier texts are not modelled. Arts. 11.01,
11.21 and 11.22 are as enacted in 1965. The Family Code and Government Code
sections are today's text only.

**Not modelled.** Who may issue the writ, its form and the procedure on it
(arts. 11.02–11.20, 11.07–11.073), art. 11.23's scope of relief and whether a
restraint is illegal; the forfeiture itself, citation and answer (arts.
22.01–22.12), remittitur (art. 22.16) and the special bill of review (art.
22.17), none of which is exoneration; the rate of interest under art. 22.13(b),
which the article does not give; the order of trials after a severance (art.
36.10), preservation and review of a severance ruling, and the constitutional
limits on joint trials; the Rules of Evidence under art. 38.371 (findings);
art. 42.03 (pronouncing sentence), art. 42.14, and everything chapter 46B does
once reached (`TxLaw.Rules.CR.CompetencyToStandTrial`). What is timely,
prejudicial, relevant or sufficient is a finding.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.HabeasSeveranceBondAndFamilyViolenceEvidence

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "11.01"), (.CR, "11.21"), (.CR, "11.22"), (.CR, "22.125"), (.CR, "22.13"),
   (.CR, "23.05"), (.CR, "36.09"), (.CR, "38.371"), (.CR, "42.07"),
   (.FA, "71.0021"), (.FA, "71.003"), (.FA, "71.005"), (.FA, "71.006"),
   (.GV, "311.005"), (.GV, "573.022"), (.GV, "573.024")]

#guard citesExist cites

/-- A day and the time on it (minutes after midnight), for "before the
forfeiture was taken", "before final judgment" and "at the time of", where two
things may happen on one day. -/
structure Moment where
  day : Day
  minute : Nat := 0
  deriving DecidableEq, Repr

/-- `a` comes strictly before `b`. -/
def Moment.before (a b : Moment) : Bool :=
  decide (a.day < b.day) || (a.day == b.day && decide (a.minute < b.minute))

#guard (Moment.mk (date 2026 3 2) 540).before ⟨date 2026 3 2, 541⟩
#guard !(Moment.mk (date 2026 3 2) 540).before ⟨date 2026 3 2, 540⟩
#guard !(Moment.mk (date 2026 3 3) 0).before ⟨date 2026 3 2, 900⟩

/-! ## 1. Art. 11.01: what the writ is -/

namespace Writ

/-- What is done to the person, as arts. 11.21 and 11.22 ask. -/
structure Control where
  /-- "the actual, corporeal and forcible detention of a person" (art. 11.21). -/
  actualDetention : Bool := false
  /-- "coercive measures by threats, menaces or the fear of injury" (art. 11.21). -/
  coercion : Bool := false
  /-- "... whereby one person exercises a control over the person of another,
  and detains him within certain limits" (art. 11.21). -/
  detainsWithinLimits : Bool := false
  /-- Art. 11.22: control exercised "not to confine him within certain limits,
  but to subject him to the general authority and power of the person claiming
  such right". -/
  subjectedToAuthority : Bool := false
  /-- The person is subject to the conditions of a bond
  (`CaseLaw.bondIsRestraint`). -/
  onBond : Bool := false
  deriving DecidableEq, Repr

/-- Art. 11.21, "in custody": detention in fact, or coercion that holds him
within limits. -/
def inCustody (c : Control) : Bool :=
  c.actualDetention || (c.coercion && c.detainsWithinLimits)

/-- "restrained in his liberty": in custody, under restraint as art. 11.22
means it, or subject to the conditions of a bond (*Ex parte Robinson*). -/
def restrained (c : Control) : Bool :=
  inCustody c || c.subjectedToAuthority || c.onBond

/-- First sentence: "The writ of habeas corpus is the remedy to be used when
any person is restrained in his liberty." -/
def remedy (c : Control) : Bool := restrained c

/-- The paper, as the second sentence describes it. -/
structure Order where
  /-- "issued by a court or judge" -/
  fromCourtOrJudge : Bool := true
  /-- "of competent jurisdiction" -/
  competentJurisdiction : Bool := true
  /-- "directed to any one having a person in his custody, or under his
  restraint" -/
  directedToCustodian : Bool := true
  /-- "commanding him to produce such person" -/
  commandsProduction : Bool := true
  /-- "at a time and place named in the writ" -/
  namesTime : Bool := true
  namesPlace : Bool := true
  /-- "and show why he is held in custody or under restraint" -/
  commandsShowCause : Bool := true
  deriving DecidableEq, Repr

/-- "It is an order issued by a court or judge of competent jurisdiction,
directed to ...": every element of the sentence. -/
def isWrit (o : Order) : Bool :=
  o.fromCourtOrJudge && o.competentJurisdiction && o.directedToCustodian &&
    o.commandsProduction && o.namesTime && o.namesPlace && o.commandsShowCause

#guard remedy { actualDetention := true }
#guard remedy { coercion := true, detainsWithinLimits := true }
#guard !remedy { coercion := true }
#guard remedy { subjectedToAuthority := true }
#guard remedy { onBond := true }
#guard !remedy {}
#guard isWrit {}
#guard !isWrit { commandsShowCause := false }
#guard !isWrit { competentJurisdiction := false }

/-- **Everyone in custody may use the writ.** -/
theorem custody_suffices (c : Control) (h : inCustody c = true) : remedy c = true := by
  simp [remedy, restrained, h]

end Writ

/-! ## 2. Art. 22.13: causes which will exonerate -/

namespace Exoneration

/-- Whose liability on the forfeiture is asked about: the defendant (the
principal) or one of his sureties. -/
inductive Party where
  | principal | surety
  deriving DecidableEq, Repr

/-- Subdivision 3: "The sickness of the principal or some uncontrollable
circumstance". -/
inductive Excuse where
  | sickness | uncontrollableCircumstance
  deriving DecidableEq, Repr

/-- Where the principal was locked up. Subdivision 5 asks for "any jurisdiction
in the United States". -/
inductive Place where
  | thisState | anotherState | federal | outsideUnitedStates
  deriving DecidableEq, Repr

/-- One stretch of incarceration. -/
structure Incarceration where
  start : Moment
  /-- `none`: not yet released. -/
  release : Option Moment := none
  place : Place := .thisState
  deriving DecidableEq, Repr

/-- The facts on one bond, as the issue is tried. -/
structure Facts where
  /-- The bond is "a valid and binding undertaking in law" as to the principal. -/
  validAsToPrincipal : Bool := true
  /-- ... and as to the surety asked about. -/
  validAsToSurety : Bool := true
  /-- The principal's failure to appear in court. -/
  failed : Moment
  /-- The forfeiture "was taken" (judgment nisi). -/
  taken : Moment
  /-- The principal's death. -/
  died : Option Moment := none
  excuse : Option Excuse := none
  /-- The sickness or circumstance "prevented his appearance at court". -/
  prevented : Bool := false
  /-- "shown that his failure to appear arose from no fault on his part" -/
  noFault : Bool := false
  /-- The principal appeared "to answer the accusation against him". -/
  appeared : Option Moment := none
  /-- "final judgment on the bond", if entered. -/
  finalJudgment : Option Moment := none
  /-- He showed "sufficient cause for not so appearing". -/
  causeForNotAppearing : Bool := false
  /-- "the party was bound over before indictment or information" -/
  boundOverBeforeCharge : Bool := false
  /-- The last day of "the first term of the court which may be held after the
  principal has been admitted to bail". -/
  firstTermEnds : Day
  /-- The day an indictment or information was presented. -/
  chargePresented : Option Day := none
  /-- "the prosecution has ... been continued by order of the court" -/
  continuedByOrder : Bool := false
  /-- The day the issue is tried. -/
  heard : Day
  /-- The grade of the offense charged: misdemeanor or felony. -/
  grade : Grade := .classB
  incarcerations : List Incarceration := []
  deriving Repr

/-- Subdivision 1: "That the bond is, for any cause, not a valid and binding
undertaking in law." Invalid as to the principal, everyone goes; valid as to
him, the principal stays and only a surety it does not bind goes. Nothing about
another surety enters. -/
def a1 (p : Party) (f : Facts) : Bool :=
  match p with
  | .principal => !f.validAsToPrincipal
  | .surety => !f.validAsToPrincipal || !f.validAsToSurety

/-- Subdivision 2: "The death of the principal before the forfeiture was
taken." -/
def a2 (f : Facts) : Bool := f.died.any (·.before f.taken)

/-- "unless such principal appear before final judgment on the bond to answer
the accusation against him, or show sufficient cause for not so appearing."
With no final judgment yet, an appearance already made is before it. -/
def a3Proviso (f : Facts) : Bool :=
  f.appeared.any (fun m => f.finalJudgment.all (m.before ·)) || f.causeForNotAppearing

/-- Subdivision 3: sickness "or some uncontrollable circumstance which
prevented his appearance", no fault, and the proviso. **A choice:** "which
prevented his appearance" is read with the sickness too
(`CaseLaw.sicknessMustPrevent`). -/
def a3 (f : Facts) : Bool :=
  f.excuse.isSome && f.prevented && f.noFault && a3Proviso f

/-- Subdivision 4: "Failure to present an indictment or information at the
first term of the court which may be held after the principal has been admitted
to bail, in case where the party was bound over before indictment or
information, and the prosecution has not been continued by order of the
court." The failure is complete only once that term is over.

A choice: a charge presented by the term's last day is no failure, even if it
was presented before that term opened and so not "at" it
(`CaseLaw.chargeBeforeFirstTerm`). -/
def a4 (f : Facts) : Bool :=
  f.boundOverBeforeCharge && decide (f.firstTermEnds < f.heard) &&
    !f.chargePresented.any (· ≤ f.firstTermEnds) && !f.continuedByOrder

/-- (A) "the 180th day" for a misdemeanor, (B) "the 270th day" for a felony. -/
def window (g : Grade) : Nat := if g.isFelony then 270 else 180

/-- The last day on which an incarceration may begin: "not later than the
180th [270th] day after the date of the principal's failure to appear". The day
is not rolled over a weekend or holiday: it dates a fact, not something to be
done. -/
def lastDay (f : Facts) : Day := f.failed.day.plus (window f.grade)

/-- "incarceration of the principal in any jurisdiction in the United States
... at the time of or not later than the [nth] day after the date of the
principal's failure to appear": in the United States, begun by the last day,
and not over before the failure. -/
def withinWindow (f : Facts) (i : Incarceration) : Bool :=
  i.place != .outsideUnitedStates && decide (i.start.day ≤ lastDay f) &&
    i.release.all (f.failed.before ·)

/-- Subdivision 5. -/
def a5 (f : Facts) : Bool := f.incarcerations.any (withinWindow f)

/-- The five subdivisions. -/
inductive Cause where
  | invalidBond | death | sicknessOrCircumstance | noCharge | incarceration
  deriving DecidableEq, Repr

def met (p : Party) (f : Facts) : Cause → Bool
  | .invalidBond => a1 p f
  | .death => a2 f
  | .sicknessOrCircumstance => a3 f
  | .noCharge => a4 f
  | .incarceration => a5 f

def causes : List Cause :=
  [.invalidBond, .death, .sicknessOrCircumstance, .noCharge, .incarceration]

/-- (a): "The following causes, and no other, will exonerate the defendant and
his sureties, if any, from liability upon the forfeiture taken". Art. 22.125
says the same: the court may exonerate "only as expressly provided by this
chapter". -/
def exonerated (p : Party) (f : Facts) : Bool := causes.any (met p f)

/-- (b): "A surety exonerated under Subdivision 5 ... remains obligated".
**A choice:** a surety the bond never bound has nothing to remain obligated on
(`CaseLaw.costsOnUnboundSurety`).

**A choice:** a surety whom subdivision 2, 3 or 4 frees as well is still one
"exonerated under Subdivision 5" and pays, although (b) attaches no such duty to
those subdivisions (`CaseLaw.costsWithAnotherCause`). -/
def bApplies (f : Facts) : Bool := a5 f && !a1 .surety f

/-- (b): what the surety exonerated by subdivision 5 still pays: "costs of
court, any reasonable and necessary costs incurred by a county to secure the
return of the principal, and interest accrued on the bond amount". The amounts
are given; the article states no rate of interest. -/
def bOwed (f : Facts) (courtCosts returnCosts interest : Cents) : Cents :=
  if bApplies f then courtCosts + returnCosts + interest else 0

/-- (b): interest runs "from the date of the judgment nisi to the date of the
principal's incarceration": the days from the forfeiture to the start of the
incarceration given, none if it began first. Whether that incarceration counts
is `withinWindow`, and whether (b) applies at all is `bApplies`; neither is
asked here. -/
def bInterestDays (f : Facts) (i : Incarceration) : Nat := daysBetween f.taken.day i.start.day

/-- Art. 23.05(a): on arrest the court may ask a cash deposit in the new bond's
amount, "unless a forfeiture is taken and set aside under the third subdivision
of Article 22.13, in which case the defendant and the defendant's sureties
shall remain bound under the same bail." -/
def sameBailContinues (setAsideUnder : Cause) : Bool :=
  setAsideUnder == .sicknessOrCircumstance

/-- A misdemeanor bond: the defendant missed court on 1 January 2026 and the
forfeiture was taken that day. -/
def missed : Facts :=
  { failed := ⟨date 2026 1 1, 540⟩, taken := ⟨date 2026 1 1, 600⟩,
    firstTermEnds := date 2026 3 31, heard := date 2026 11 2 }

#guard !exonerated .principal missed && !exonerated .surety missed
-- (a)1
#guard exonerated .principal { missed with validAsToPrincipal := false }
#guard exonerated .surety { missed with validAsToPrincipal := false }
#guard exonerated .surety { missed with validAsToSurety := false }
#guard !exonerated .principal { missed with validAsToSurety := false }
-- (a)2: death an hour before the forfeiture, and an hour after.
#guard a2 { missed with died := some ⟨date 2026 1 1, 540⟩ }
#guard !a2 { missed with died := some ⟨date 2026 1 1, 660⟩ }
-- (a)3
def sick : Facts :=
  { missed with
    excuse := some .sickness, prevented := true, noFault := true,
    appeared := some ⟨date 2026 1 5, 0⟩, finalJudgment := some ⟨date 2026 4 1, 0⟩ }
#guard a3 sick
#guard !a3 { sick with noFault := false }
#guard !a3 { sick with prevented := false }
#guard !a3 { sick with appeared := some ⟨date 2026 4 2, 0⟩ }
#guard !a3 { sick with appeared := none }
#guard a3 { sick with appeared := none, causeForNotAppearing := true }
#guard a3 { sick with finalJudgment := none }
-- (a)4: presented on the last day of the term is in time; the day after is not.
def uncharged : Facts := { missed with boundOverBeforeCharge := true }
#guard a4 uncharged
#guard !a4 { uncharged with chargePresented := some (date 2026 3 31) }
#guard a4 { uncharged with chargePresented := some (date 2026 4 1) }
#guard !a4 { uncharged with continuedByOrder := true }
#guard !a4 { uncharged with heard := date 2026 3 31 }
#guard !a4 missed
-- (a)5: 30 June is the 180th day after 1 January 2026, 28 September the 270th.
def jailed (d : Day) : Incarceration := { start := ⟨d, 0⟩, place := .anotherState }
#guard a5 { missed with incarcerations := [jailed (date 2026 6 30)] }
#guard !a5 { missed with incarcerations := [jailed (date 2026 7 1)] }
#guard a5 { missed with grade := .third, incarcerations := [jailed (date 2026 9 28)] }
#guard !a5 { missed with grade := .third, incarcerations := [jailed (date 2026 9 29)] }
#guard a5 { missed with grade := .stateJail, incarcerations := [jailed (date 2026 7 1)] }
-- Already in jail when he missed court; out before then; jailed abroad.
#guard a5 { missed with incarcerations := [{ start := ⟨date 2025 12 20, 0⟩ }] }
#guard !a5 { missed with incarcerations :=
  [{ start := ⟨date 2025 12 20, 0⟩, release := some ⟨date 2025 12 31, 0⟩ }] }
#guard !a5 { missed with incarcerations :=
  [{ start := ⟨date 2026 1 2, 0⟩, place := .outsideUnitedStates }] }
-- (b)
#guard bOwed { missed with incarcerations := [jailed (date 2026 1 2)] } 300_00 150_00 25_00
  = 475_00
def unbound : Facts :=
  { missed with
    validAsToSurety := false, incarcerations := [jailed (date 2026 1 2)] }
#guard bOwed unbound 300_00 150_00 25_00 = 0
#guard bInterestDays missed (jailed (date 2026 1 31)) = 30
#guard bInterestDays missed (jailed (date 2025 12 20)) = 0
#guard sameBailContinues .sicknessOrCircumstance && !sameBailContinues .incarceration

/-- **"And no other"**: a party is exonerated exactly when one of the five
subdivisions is met. -/
theorem exonerated_iff (p : Party) (f : Facts) :
    exonerated p f = (a1 p f || a2 f || a3 f || a4 f || a5 f) := by
  simp [exonerated, causes, met, Bool.or_assoc]

/-- **A bond binding on the principal and this surety** exonerates neither,
whatever is wrong with it as to another surety. -/
theorem valid_bond (p : Party) (f : Facts) (h₁ : f.validAsToPrincipal = true)
    (h₂ : f.validAsToSurety = true) : a1 p f = false := by
  cases p <;> simp [a1, h₁, h₂]

/-- **Whatever frees the principal frees the surety.** -/
theorem principal_then_surety (f : Facts) (h : exonerated .principal f = true) :
    exonerated .surety f = true := by
  rw [exonerated_iff] at *
  simp only [a1, Bool.or_eq_true] at *
  rcases h with (((h | h) | h) | h) | h <;> simp [h]

/-- **Another cause does not lift (b)** on this reading: a surety subdivision 5
frees pays the three sums although subdivision 4 frees him too. -/
theorem other_cause_keeps_costs :
    a4 { uncharged with incarcerations := [jailed (date 2026 1 2)] } = true ∧
    bOwed { uncharged with incarcerations := [jailed (date 2026 1 2)] } 300_00 150_00 25_00
      = 475_00 := by decide

/-- **A charge presented by the end of the first term defeats subdivision 4**,
however early it was presented. -/
theorem early_charge_no_failure (f : Facts) (d : Day) (hc : f.chargePresented = some d)
    (h : d ≤ f.firstTermEnds) : a4 f = false := by
  simp [a4, hc, h]

/-- **A felon's window is never shorter than a misdemeanant's.** -/
theorem felony_window (g h : Grade) (hg : g.isMisdemeanor = true) (hh : h.isFelony = true) :
    window g < window h := by
  cases g <;> cases h <;> simp_all [Grade.isMisdemeanor, Grade.isFelony, Grade.rank, window]

end Exoneration

/-! ## 3. Art. 36.09: severance -/

namespace Severance

/-- The charges: "for the same offense or any offense growing out of the same
transaction". -/
inductive Link where
  | sameOffense | sameTransaction | neither
  deriving DecidableEq, Repr

/-- One defendant. -/
structure Defendant where
  /-- "there is a previous admissible conviction against" him. -/
  admissiblePrior : Bool := false
  /-- He is one "whose joint trial would prejudice the other defendant or
  defendants". -/
  prejudices : Bool := false
  deriving DecidableEq, Repr

structure Facts where
  defendants : List Defendant
  /-- "jointly or separately indicted or complained against" -/
  charged : Bool := true
  link : Link := .sameOffense
  /-- A "motion to sever" was made. -/
  moved : Bool := false
  /-- It was "timely". -/
  timely : Bool := false
  /-- "evidence introduced thereon" -/
  evidence : Bool := false
  deriving DecidableEq, Repr

/-- "Two or more defendants who are jointly or separately indicted or
complained against for the same offense or any offense growing out of the same
transaction". -/
def reaches (f : Facts) : Bool :=
  decide (2 ≤ f.defendants.length) && f.charged && f.link != .neither

/-- "upon timely motion to sever, and evidence introduced thereon": both. -/
def shown (f : Facts) : Bool := f.moved && f.timely && f.evidence

/-- The prior-conviction ground: one defendant has an admissible prior and
another has none. Where all have one, the ground must be prejudice
(*Sanne v. State*, `CaseLaw.priorsOnBothSides`). -/
def priorGround (f : Facts) : Bool :=
  f.defendants.any (·.admissiblePrior) && f.defendants.any (!·.admissiblePrior)

/-- "the court shall order a severance as to the defendant whose joint trial
would prejudice the other defendant or defendants": must defendant `d` (one of
`f.defendants`) be severed? On the conviction ground he is the one with the
conviction. -/
def mustSever (f : Facts) (d : Defendant) : Bool :=
  reaches f && shown f && ((d.admissiblePrior && priorGround f) || d.prejudices)

/-- "may be, in the discretion of the court, tried jointly or separately": may
all be tried together? Not when a severance must be ordered. -/
def mayTryJointly (f : Facts) : Bool := reaches f && !f.defendants.any (mustSever f)

/-- "may be ... tried ... separately": always open where the article reaches. -/
def mayTrySeparately (f : Facts) : Bool := reaches f

/-- For whom a codefendant is called. -/
inductive Side where
  | otherDefendant | state
  deriving DecidableEq, Repr

/-- "provided that in any event either defendant may testify for the other or
on behalf of the state": joint trial or separate. -/
def mayTestify (f : Facts) (_ : Side) : Bool := reaches f

def clean : Defendant := {}
def convicted : Defendant := { admissiblePrior := true }
def motion (ds : List Defendant) : Facts :=
  { defendants := ds, moved := true, timely := true, evidence := true }

#guard mustSever (motion [clean, convicted]) convicted
#guard !mustSever (motion [clean, convicted]) clean
#guard !mayTryJointly (motion [clean, convicted])
#guard !mustSever (motion [convicted, convicted]) convicted
#guard mayTryJointly (motion [convicted, convicted])
#guard mustSever (motion [convicted, { convicted with prejudices := true }])
  { convicted with prejudices := true }
#guard mustSever (motion [clean, { prejudices := true }]) { prejudices := true }
#guard mayTryJointly (motion [clean, clean])
-- A motion without evidence, an untimely one, and unrelated charges.
#guard !mustSever { motion [clean, convicted] with evidence := false } convicted
#guard !mustSever { motion [clean, convicted] with timely := false } convicted
#guard !mustSever { motion [clean, convicted] with moved := false } convicted
#guard !reaches { motion [clean, convicted] with link := .neither }
#guard reaches { motion [clean, convicted] with link := .sameTransaction }
#guard !reaches (motion [clean])
#guard mayTrySeparately (motion [clean, clean]) && mayTestify (motion [clean, clean]) .state

/-- **Without a timely motion and evidence nothing is mandatory**: a joint
trial is in the court's discretion. -/
theorem discretion (f : Facts) (h : shown f = false) (hr : reaches f = true) :
    mayTryJointly f = true ∧ mayTrySeparately f = true := by
  have : ∀ l : List Defendant, l.any (mustSever f) = false := by
    intro l; induction l with
    | nil => rfl
    | cons d l ih => simp [mustSever, h, ih]
  simp [mayTryJointly, mayTrySeparately, this, hr]

/-- **Testimony does not depend on the ruling**: nothing about the motion, the
evidence on it or either ground for severance enters, only that the article
reaches the defendants. -/
theorem testimony_in_any_event (f g : Facts) (s : Side)
    (hn : f.defendants.length = g.defendants.length) (hc : f.charged = g.charged)
    (hl : f.link = g.link) : mayTestify f s = mayTestify g s := by
  simp [mayTestify, reaches, hn, hc, hl]

/-- **A codefendant who must be severed may still testify.** -/
theorem testimony_after_severance (f : Facts) (d : Defendant) (s : Side)
    (h : mustSever f d = true) : mayTestify f s = true := by
  simp only [mustSever, Bool.and_eq_true] at h
  exact h.1.1

end Severance

/-! ## 4. Art. 38.371: evidence in family violence prosecutions -/

namespace FamilyEvidence

/-- A marriage through which two people are in-laws. -/
structure Marriage where
  /-- Ended "by divorce or the death of a spouse". -/
  ended : Bool := false
  /-- "a child of that marriage is living" -/
  childLiving : Bool := false
  deriving DecidableEq, Repr

/-- § 71.0021(b) and (c). -/
inductive Romance where
  | none
  /-- "A casual acquaintanceship or ordinary fraternization in a business or
  social context", which "does not constitute a 'dating relationship'". -/
  | casualOrFraternization
  /-- The two "have or have had a continuing relationship of a romantic or
  intimate nature", judged on its length, its nature and the frequency and type
  of interaction. -/
  | continuingRomanticOrIntimate
  deriving DecidableEq, Repr

/-- What ties the alleged victim to the defendant. -/
structure Ties where
  /-- One is a descendant of the other or they share an ancestor; an adopted
  child is a child (Gov't Code § 573.022). -/
  consanguinity : Bool := false
  /-- "they are married to each other" (§ 573.024(a)(1)). -/
  married : Bool := false
  /-- "the spouse of one of the individuals is related by consanguinity to the
  other" (§ 573.024(a)(2)): that marriage. -/
  inLawThrough : Option Marriage := none
  /-- "former spouses of each other" (Fam. Code § 71.003). -/
  formerSpouses : Bool := false
  /-- "parents of the same child, without regard to marriage" -/
  parentsOfSameChild : Bool := false
  /-- "a foster child and foster parent" -/
  foster : Bool := false
  /-- "living together in the same dwelling" (§ 71.005), whether or not
  related. -/
  livingTogether : Bool := false
  /-- They lived in one household before but do not now (§ 71.006, which art.
  38.371 does not name). -/
  livedTogetherBefore : Bool := false
  romance : Romance := .none
  deriving DecidableEq, Repr

/-- § 573.024(b): divorce or death ends the affinity "unless a child of that
marriage is living". -/
def affinityThrough (m : Marriage) : Bool := !m.ended || m.childLiving

/-- § 71.003, "Family". **A choice:** only the ties listed are computed, though
"includes" does not close a list (Gov't Code § 311.005(13);
`CaseLaw.familyListCloses`). -/
def isFamily (t : Ties) : Bool :=
  t.consanguinity || t.married || t.inLawThrough.any affinityThrough ||
    t.formerSpouses || t.parentsOfSameChild || t.foster

/-- § 71.005, "Household": a unit of persons living together. -/
def isHousehold (t : Ties) : Bool := t.livingTogether

/-- § 71.0021(b)–(c). Art. 38.371 names subsection (b) only, not the
(a)(1)(B) act done because of the victim's tie to someone else. -/
def isDating (t : Ties) : Bool := t.romance == .continuingRomanticOrIntimate

/-- "a person whose relationship to or association with the defendant is
described by Section 71.0021(b), 71.003, or 71.005, Family Code". -/
def covered (t : Ties) : Bool := isDating t || isFamily t || isHousehold t

/-- The Penal Code sections the 2015 and 2017 texts named. -/
inductive Offense where
  /-- § 22.01 -/ | assault
  /-- § 22.02 -/ | aggravatedAssault
  /-- § 22.04 -/ | injuryToChildElderlyOrDisabled
  /-- § 25.07 -/ | violationOfOrderOrBond
  /-- § 25.072 -/ | repeatedViolation
  | other
  deriving DecidableEq, Repr

/-- What is charged against the offense. -/
inductive Form where
  | completed | attempt | conspiracy
  /-- An offense of its own (Penal Code ch. 15), which the earlier texts did
  not add to the offenses they named. -/
  | solicitation
  deriving DecidableEq, Repr

structure Prosecution where
  /-- The day the criminal proceeding commences. -/
  commenced : Day
  offense : Offense := .other
  form : Form := .completed
  /-- The alleged victim's ties to the defendant. -/
  ties : Ties := {}
  /-- For §§ 25.07 and 25.072 before 2019: "based on a violation of an order or
  a condition of bond in a case involving family violence". -/
  familyViolenceOrder : Bool := false
  deriving DecidableEq, Repr

/-- The three texts of (a). -/
inductive Version where
  | acts2015 | acts2017 | acts2019
  deriving DecidableEq, Repr

def Version.since : Version → Day
  | .acts2015 => date 2015 9 1
  | .acts2017 => date 2017 9 1
  | .acts2019 => date 2019 9 1

/-- The text for a proceeding commenced on `d`; `none` before the article. -/
def version (d : Day) : Option Version :=
  inForceOn Version.since [.acts2015, .acts2017, .acts2019] d

/-- The 2015 and 2017 (a): (1) the named assault sections "against a person
whose relationship to or association with the defendant is described by" the
three sections, or (2) a family violence order or bond violation; "an offense,
or ... an attempt or conspiracy". -/
def namedOffense (injuryListed : Bool) (p : Prosecution) : Bool :=
  p.form != .solicitation &&
    match p.offense with
    | .assault | .aggravatedAssault => covered p.ties
    | .injuryToChildElderlyOrDisabled => injuryListed && covered p.ties
    | .violationOfOrderOrBond | .repeatedViolation => p.familyViolenceOrder
    | .other => false

/-- (a): does the article apply? Now: "an offense, or ... an attempt or
conspiracy to commit an offense, for which the alleged victim is a person" so
tied to the defendant. -/
def applies (p : Prosecution) : Bool :=
  match version p.commenced with
  | none => false
  | some .acts2015 => namedOffense false p
  | some .acts2017 => namedOffense true p
  | some .acts2019 => covered p.ties

/-- "each party may offer" -/
inductive Party where
  | state | defendant
  deriving DecidableEq, Repr

/-- Testimony or other evidence offered. Evidence "regarding the nature of the
relationship between the actor and the alleged victim" is an instance, tested
the same way. -/
structure Offer where
  /-- "relevant facts and circumstances" -/
  relevant : Bool := true
  /-- "would assist the trier of fact in determining whether the actor
  committed the offense" -/
  assists : Bool := true
  /-- Kept out by "the Texas Rules of Evidence or other applicable law". -/
  barred : Bool := false
  /-- (c): it is character evidence that the Rules or other law would not
  admit. -/
  inadmissibleCharacter : Bool := false
  deriving DecidableEq, Repr

/-- (b) with (c): may a party offer it under this article? "Subject to the
Texas Rules of Evidence or other applicable law", and (c) "does not permit the
presentation of character evidence that would otherwise be inadmissible".
`false` does not bar evidence that some other rule admits. -/
def permits (p : Prosecution) (_ : Party) (o : Offer) : Bool :=
  applies p && o.relevant && o.assists && !o.barred && !o.inadmissibleCharacter

def wife : Ties := { married := true }
def y2026 : Prosecution := { commenced := date 2026 1 5, ties := wife }

#guard covered wife && covered { consanguinity := true } && covered { foster := true }
#guard covered { formerSpouses := true } && covered { parentsOfSameChild := true }
#guard covered { livingTogether := true }
#guard covered { romance := .continuingRomanticOrIntimate }
#guard !covered { romance := .casualOrFraternization }
#guard !covered {}
-- In-laws: during the marriage; after divorce, with and without a child.
#guard covered { inLawThrough := some {} }
#guard !covered { inLawThrough := some { ended := true } }
#guard covered { inLawThrough := some { ended := true, childLiving := true } }
-- A former roommate.
#guard !covered { livedTogetherBefore := true }
-- Any offense now, an attempt or a solicitation included.
#guard applies y2026 && applies { y2026 with form := .attempt }
#guard applies { y2026 with form := .solicitation }
#guard !applies { y2026 with ties := {} }
-- The day before and the day of each change.
#guard !applies { y2026 with commenced := date 2015 8 31, offense := .assault }
#guard applies { y2026 with commenced := date 2015 9 1, offense := .assault }
def injury (d : Day) : Prosecution :=
  { y2026 with commenced := d, offense := .injuryToChildElderlyOrDisabled }
#guard !applies (injury (date 2017 8 31))
#guard applies (injury (date 2017 9 1))
#guard !applies { y2026 with commenced := date 2019 8 31, offense := .other }
#guard applies { y2026 with commenced := date 2019 9 1, offense := .other }
def solicited : Prosecution :=
  { y2026 with
    commenced := date 2018 1 2, offense := .assault, form := .solicitation }
#guard !applies solicited
#guard permits y2026 .state {} && permits y2026 .defendant {}
#guard !permits y2026 .state { inadmissibleCharacter := true }
#guard !permits y2026 .state { barred := true }
#guard !permits y2026 .state { assists := false }
#guard !permits y2026 .state { relevant := false }

/-- **Both sides alike.** -/
theorem each_party (p : Prosecution) (o : Offer) : permits p .state o = permits p .defendant o :=
  rfl

/-- **The article never lets in what other law keeps out**, character evidence
included. -/
theorem never_past_the_rules (p : Prosecution) (q : Party) (o : Offer)
    (h : o.barred = true ∨ o.inadmissibleCharacter = true) : permits p q o = false := by
  rcases h with h | h <;> simp [permits, h]

/-- **The 2019 text dropped a branch.** A family violence order violation whose
alleged victim has none of the ties was reached in 2018 and is not now. -/
theorem order_violation_dropped :
    let p : Prosecution :=
      { commenced := date 2018 1 2, offense := .violationOfOrderOrBond,
        familyViolenceOrder := true }
    applies p = true ∧ applies { p with commenced := date 2020 1 2 } = false := by
  decide

end FamilyEvidence

/-! ## 5. Art. 42.07: reasons to prevent sentence -/

namespace Sentence

/-- The reasons the defendant might give. -/
inductive Reason where
  | pardon | incompetency | notThePersonConvicted | other
  deriving DecidableEq, Repr

/-- "The only reasons which can be shown, on account of which sentence cannot
be pronounced, are": subdivisions 1, 2 and 3. -/
def canPrevent (r : Reason) : Bool := r != .other

/-- A pardon, as subdivision 1 asks. -/
structure Pardon where
  /-- "from the proper authority" -/
  properAuthority : Bool := true
  /-- "on the presentation of which" -/
  presented : Bool := true
  /-- "legally authenticated" -/
  authenticated : Bool := true
  deriving DecidableEq, Repr

/-- Who tries identity. -/
inductive Trier where
  | jury | court
  deriving DecidableEq, Repr

structure Facts where
  /-- "the defendant shall be asked whether he has anything to say why the
  sentence should not be pronounced against him" -/
  asked : Bool := true
  pardon : Option Pardon := none
  /-- "evidence be shown to support a finding of incompetency to stand trial" -/
  incompetencyEvidence : Bool := false
  /-- He "escapes after conviction and before sentence". -/
  escaped : Bool := false
  /-- "an individual supposed to be the same has been arrested" -/
  arrestedAsSame : Bool := false
  /-- He denies "that he is the person convicted". -/
  denies : Bool := false
  juryWaived : Bool := false
  /-- The finding on the identity issue, once tried: is he the person? -/
  isThePerson : Option Bool := none
  deriving DecidableEq, Repr

/-- Subdivision 1: "he shall be discharged". -/
def s1Discharge (f : Facts) : Bool :=
  f.pardon.any fun p => p.properAuthority && p.presented && p.authenticated

/-- Subdivision 2: "no sentence shall be pronounced, and the court shall
proceed under Chapter 46B". -/
def s2Proceed46B (f : Facts) : Bool := f.incompetencyEvidence

/-- Subdivision 3: the issue is "tried before a jury, or before the court if a
jury is waived"; `none` if it is not raised. -/
def s3Issue (f : Facts) : Option Trier :=
  if f.escaped && f.arrestedAsSame && f.denies then
    some (if f.juryWaived then .court else .jury)
  else none

/-- May sentence be pronounced now? The defendant has been asked and none of
the three stands in the way. A raised identity issue holds it until found
against him. -/
def mayPronounce (f : Facts) : Bool :=
  f.asked && !s1Discharge f && !s2Proceed46B f &&
    ((s3Issue f).isNone || f.isThePerson == some true)

def runaway : Facts := { escaped := true, arrestedAsSame := true, denies := true }

#guard mayPronounce {}
#guard !mayPronounce { asked := false }
#guard !mayPronounce { pardon := some {} } && s1Discharge { pardon := some {} }
#guard !s1Discharge { pardon := some { authenticated := false } }
#guard !s1Discharge { pardon := some { properAuthority := false } }
#guard !s1Discharge { pardon := some { presented := false } }
#guard !mayPronounce { incompetencyEvidence := true }
#guard s3Issue runaway == some .jury && s3Issue { runaway with juryWaived := true } == some .court
#guard s3Issue { runaway with escaped := false } == none
#guard !mayPronounce runaway
#guard mayPronounce { runaway with isThePerson := some true }
#guard !mayPronounce { runaway with isThePerson := some false }
#guard canPrevent .pardon && canPrevent .incompetency && canPrevent .notThePersonConvicted
#guard !canPrevent .other

/-- **Only the three**: once asked, a defendant with no pardon, no evidence of
incompetency and no identity issue may be sentenced, whatever else he says. -/
theorem only_three (f : Facts) (ha : f.asked = true) (h₁ : f.pardon = none)
    (h₂ : f.incompetencyEvidence = false) (h₃ : f.denies = false) : mayPronounce f = true := by
  simp [mayPronounce, s1Discharge, s2Proceed46B, s3Issue, ha, h₁, h₂, h₃]

end Sentence

/-! ## Questions only case law can settle -/

namespace CaseLaw

def bondIsRestraint : OpenQuestion where
  sections := [(.CR, "11.01"), (.CR, "11.22")]
  question := "Is a person at large on bond \"restrained in his liberty\", so that habeas corpus \
    is a remedy? Arts. 11.21 and 11.22 speak of detention and of control by one person over \
    another, not of bond."
  assumed := "Yes (`Writ.restrained`)."

def bondIsRestraint_ruling : Ruling bondIsRestraint where
  citation := "Ex parte Robinson, 641 S.W.2d 552, 553-54 (Tex. Crim. App. 1982)"
  opinion := 2440374
  court := .highest
  words := "A person who is subject to the conditions of a bond is restrained in his liberty \
    within the meaning of Article 11.01."
  holding := "Being subject to the conditions of a bond is restraint under art. 11.01."
  changed := false
  currency := "Art. 11.01 has not been amended since its enactment in 1965."

def sicknessMustPrevent : OpenQuestion where
  sections := [(.CR, "22.13")]
  question := "In art. 22.13(a)3, does \"which prevented his appearance at court\" modify the \
    sickness of the principal, or only the uncontrollable circumstance?"
  assumed := "Both (`Exoneration.a3`)."

theorem sicknessMustPrevent_settled : Settled sicknessMustPrevent := sorry

def chargeBeforeFirstTerm : OpenQuestion where
  sections := [(.CR, "22.13")]
  question := "Is an indictment or information presented after bail but before the first term \
    that may then be held one presented \"at the first term\" for art. 22.13(a)4?"
  assumed := "Yes, in effect: presentment by the last day of that term is no failure \
    (`Exoneration.a4`)."

theorem chargeBeforeFirstTerm_settled : Settled chargeBeforeFirstTerm := sorry

def finalJudgmentBeforeWindow : OpenQuestion where
  sections := [(.CR, "22.13")]
  question := "Must the court wait for the 180 or 270 days of art. 22.13(a)5 to run before \
    entering final judgment on the bond?"
  assumed := "No: the article only gives a defense on the facts (`Exoneration.a5` asks no date \
    of judgment)."

def finalJudgmentBeforeWindow_ruling : Ruling finalJudgmentBeforeWindow where
  citation := "Safety Nat'l Cas. Corp. v. State, 273 S.W.3d 157, 163 (Tex. Crim. App. 2008)"
  opinion := 2189890
  court := .highest
  words := "Article 22.13 does not say that the trial court must wait until the time in \
    subsection (a)(5) lapses to enter a final judgment. The statute does not prohibit the entry \
    of a judgment or dictate when the judgment must be entered."
  holding := "The court may enter final judgment before the time in (a)5 lapses."
  changed := false
  currency := "Art. 22.13 was last amended in 2003, before the decision."

def returnNeeded : OpenQuestion where
  sections := [(.CR, "22.13")]
  question := "Does art. 22.13(a)5 exonerate although the principal has not been returned to the \
    court? Safety National (2008) calls the State's fear of that incorrect, but answers with \
    the return costs of (b)."
  assumed := "Yes: (a)5 asks only for the incarceration (`Exoneration.a5`)."

def returnNeeded_statute : StatuteAnswer returnNeeded where
  citation := "Tex. Code Crim. Proc. art. 22.13(a)(5), (b)"
  code := .CR
  sect := "22.13"
  words := "A surety exonerated under Subdivision 5, Subsection (a), remains obligated to pay costs of \
    court, any reasonable and necessary costs incurred by a county to secure the return of the \
    principal"
  holding := "Yes. Subsection (a)(5) makes the incarceration, within the stated time, itself a cause \
    that will exonerate and asks for no return. Subsection (b) treats the surety as exonerated \
    while leaving it liable for the county's costs of securing the return."
  changed := false

def costsOnUnboundSurety : OpenQuestion where
  sections := [(.CR, "22.13")]
  question := "Does a surety whom the bond does not bind (art. 22.13(a)1), and whose principal \
    was also jailed in time, owe the costs and interest of (b)?"
  assumed := "No (`Exoneration.bApplies`)."

theorem costsOnUnboundSurety_settled : Settled costsOnUnboundSurety := sorry

def costsWithAnotherCause : OpenQuestion where
  sections := [(.CR, "22.13")]
  question := "Does a surety who is exonerated under art. 22.13(a)2, 3 or 4, and whose principal \
    was also jailed in time under (a)5, owe the costs and interest of (b)?"
  assumed := "Yes: he is exonerated under subdivision 5 too (`Exoneration.bApplies`)."

theorem costsWithAnotherCause_settled : Settled costsWithAnotherCause := sorry

def priorsOnBothSides : OpenQuestion where
  sections := [(.CR, "36.09")]
  question := "Must a severance be ordered for \"a previous admissible conviction against one \
    defendant\" when every defendant has one?"
  assumed := "No: then only prejudice will do (`Severance.priorGround`)."

def priorsOnBothSides_ruling : Ruling priorsOnBothSides where
  citation := "Sanne v. State, 609 S.W.2d 762, 775 (Tex. Crim. App. 1980)"
  opinion := 1622967
  court := .highest
  words := "the mandatory ground for severance that one defendant has 'a previous admissible \
    conviction' against him is applicable only where one defendant has no prior criminal record \
    or at least no prior admissible conviction and the co-defendant has a prior conviction or \
    convictions which are admissible ... if the defendants all have prior admissible \
    convictions, the ground for severance must be based on the fact that 'a joint trial would \
    be prejudicial' as a result thereof"
  holding := "The prior-conviction ground is mandatory only where one defendant has no \
    admissible prior and a codefendant has one."
  changed := false
  currency := "Art. 36.09 was last amended in 1967, before the decision."

def formerHouseholdMember : OpenQuestion where
  sections := [(.CR, "38.371"), (.FA, "71.005"), (.FA, "71.006")]
  question := "Does art. 38.371 reach an alleged victim who once lived with the defendant and no \
    longer does? It names § 71.005 (persons living together), not § 71.006 (which counts a \
    former member as a member of a household)."
  assumed := "No, absent another tie (`FamilyEvidence.isHousehold`)."

theorem formerHouseholdMember_settled : Settled formerHouseholdMember := sorry

def familyListCloses : OpenQuestion where
  sections := [(.FA, "71.003"), (.GV, "311.005")]
  question := "§ 71.003 says \"Family\" \"includes\" the relationships it lists. Is any other \
    relationship family for art. 38.371?"
  assumed := "No (`FamilyEvidence.isFamily`)."

theorem familyListCloses_settled : Settled familyListCloses := sorry

def notAsked : OpenQuestion where
  sections := [(.CR, "42.07")]
  question := "Art. 42.07 says the defendant \"shall be asked\". Is a sentence pronounced \
    without asking open to attack when the defendant did not object? The article states no \
    consequence."
  assumed := "Sentence may not be pronounced without asking (`Sentence.mayPronounce`); nothing \
    is said about what follows if it is."

theorem notAsked_settled : Settled notAsked := sorry

end CaseLaw

end TxLaw.Rules.CR.HabeasSeveranceBondAndFamilyViolenceEvidence
