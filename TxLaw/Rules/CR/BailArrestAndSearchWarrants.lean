import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 17.15, 44.04, 14.03 and 18.01

Rules for setting bail, bond pending appeal, warrantless arrest and search
warrants. The words are the current official text, current through the 89th
Legislature, 2nd Called Session (2025).

**Art. 17.15 (§ 1).** Who the article binds, what must be considered in setting
an amount and conditions, the two standards (enough assurance, no oppression),
the violent offenses of art. 17.03(b-3) that rule 3(A) borrows, the fine-only
exception to rule 6 (arts. 17.20(c), 17.028(m)), and who may fix or take bail
under arts. 17.20–17.22. Dated: the factors for a person arrested before
2 December 2021 (S.B. 6 §§ 10, 24); the fine-only exception and the violent-case
bar on an officer setting the amount, for a person arrested from 1 January 2022
(S.B. 6 §§ 5, 11, 12, 24, 25); the magistrate's steps of art. 17.21(b), for an
offense committed from 1 September 2025 (S.B. 9 §§ 11, 21, 22).

**Art. 44.04 (§ 2).** Every subsection, (a) through (i).

**Art. 14.03 (§ 3).** Every subsection. (a)(7) for arrests from 1 September 2025.

**Art. 18.01 (§ 4).** Every subsection: what a search warrant is, the affidavit,
warrants by telephone or electronic means, which magistrate may issue which
warrant, what the affidavit must show, and what may be seized.

**Not modelled.** Art. 17.15 has no Subsection (b): S.B. 6 (2021) § 25(b) made
one depend on a constitutional amendment of that session, and it is not in the
official text. The Constitution, art. I, §§ 11–11d and 13 (denial of bail,
including § 11d added in 2025, and excessive bail). No dollar figure for bail.
Release for delay (art. 17.151, see `CR.ReleaseBecauseOfDelay`); conditions of
bond (art. 17.40 and following); duties to obtain criminal history records
(arts. 17.20(b), 17.22(b)). Arrest under arts. 14.01 (see
`CR.AppealsArrestAndStrikes`), 14.02, 14.04 and 14.051; entry into a residence
(art. 14.05); what follows an arrest (art. 14.06). The grounds of art. 18.02
are given as findings; contents and execution of warrants (arts. 18.04, 18.06,
18.07), cellular telephone warrants (art. 18.0215), chapter 18B, and
suppression (art. 38.23). What a "final ruling" is for art. 44.04(h), which
refers to Tex. Cr. App. R. 209(c). Art. 18.01 is modelled without asking when the
evidence must be at the place (anticipatory warrants). Probable cause, a
suspicious place, good cause, family violence (Fam. Code § 71.004) and other
undefined terms are findings. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.BailArrestAndSearchWarrants

/-! ## 1. Article 17.15: rules for setting the amount of bail -/

/-! ### "An offense involving violence as defined by Article 17.03" -/

/-- The offenses art. 17.03(b-3)(2) lists, by Penal Code section. -/
inductive ChargedOffense where
  | s19_02 | s19_03 | s20_03 | s20_04 | s20A_02 | s20A_03 | s21_02 | s21_11
  /-- (I): "Section 22.01(a)(1) (assault)", with what (i) and (ii) ask. -/
  | s22_01a1 (secondDegreeUnderB2 : Bool) (grade : Grade) (familyViolence : Bool)
  | s22_011 | s22_02 | s22_021 | s22_04 | s25_072 | s25_11 | s29_03 | s38_14
  /-- (R), with whether conduct constituting an offense under § 43.02(a) is alleged. -/
  | s43_04 (allegedSection43_02a : Bool)
  | s43_05 | s43_25
  /-- Any offense art. 17.03(b-3)(2) does not name. -/
  | other
  deriving DecidableEq, Repr

/-- Art. 17.03(b-3)(2). Assault counts only if "(i) punishable as a felony of the
second degree under Subsection (b-2) of that section; or (ii) punishable as a
felony and involved family violence". -/
def offenseInvolvingViolence : ChargedOffense → Bool
  | .s22_01a1 b2 grade family => b2 || (grade.isFelony && family)
  | .s43_04 alleged => !alleged
  | .other => false
  | _ => true

#guard offenseInvolvingViolence .s19_02
#guard !offenseInvolvingViolence (.s22_01a1 false .classA true)
#guard offenseInvolvingViolence (.s22_01a1 false .third true)
#guard offenseInvolvingViolence (.s22_01a1 true .second false)
#guard !offenseInvolvingViolence (.s43_04 true)

/-! ### The seven rules -/

/-- What the rules tell the one taking bail to consider. -/
inductive Factor where
  /-- 3: "The nature of the offense and the circumstances under which the offense
  was committed". -/
  | natureAndCircumstances
  /-- 3(A): whether it "is an offense involving violence as defined by Article 17.03". -/
  | whetherViolent
  /-- 3(B): whether it "involves violence directed against a peace officer". -/
  | whetherViolenceAgainstOfficer
  /-- 4: "The ability to make bail". -/
  | abilityToMakeBail
  /-- 5: "The future safety of a victim of the alleged offense, law enforcement,
  and the community". -/
  | safetyOfVictim | safetyOfLawEnforcement | safetyOfCommunity
  /-- 6: "The criminal history record information for the defendant", "including
  any acts of family violence, other pending criminal charges, and any instances
  in which the defendant failed to appear". -/
  | criminalHistory
  /-- 7: "The citizenship status of the defendant". -/
  | citizenship
  deriving DecidableEq, Repr

/-- "the court, judge, magistrate, or officer taking the bail". -/
inductive Taker where
  | court | judge | magistrate | officer
  deriving DecidableEq, Repr

/-- The day S.B. 6's amendment of art. 17.15(a) took effect (§ 10(b)). § 24
applies the Act "only to a person who is arrested on or after the effective date
of this Act", and § 25(a) makes that 1 January 2022 unless another provision says
otherwise. **A choice:** for art. 17.15(a) it is the day § 10(b) gives
(`CaseLaw.factorsEffectiveDate`). -/
def bailRulesAmendedFrom : Day := date 2021 12 2

/-- The day arts. 17.20(c) and 17.028(m) took effect. -/
def fineOnlyExceptionFrom : Day := date 2022 1 1

/-- The day arts. 17.20(d) and 17.22(c) took effect. S.B. 6 applies "only to a
person who is arrested on or after" it. -/
def violentBarFrom : Day := date 2022 1 1

/-- The day art. 17.21(b) took effect. S.B. 9 applies "only to an offense
committed on or after" it. -/
def magistrateStepFrom : Day := date 2025 9 1

structure BailDecision where
  arrested : Day
  taker : Taker := .magistrate
  /-- "charged only with a misdemeanor punishable by fine only", or "receives a
  citation under Article 14.06(c)". -/
  fineOnlyOrCitation : Bool := false
  considered : List Factor := []
  /-- 1: a finding that bail and conditions are "sufficient to give reasonable
  assurance that the undertaking will be complied with". -/
  reasonableAssurance : Bool
  /-- 2: a finding that the power to require bail was used "to make bail an
  instrument of oppression". -/
  instrumentOfOppression : Bool := false
  amount : Cents := 0
  /-- The most the defendant can raise. -/
  ableToRaise : Cents := 0
  deriving DecidableEq, Repr

/-- (a): the article governs "any case in which the defendant has been arrested". -/
def s1715aApplies (arrested : Option Day) : Bool := arrested.isSome

#guard s1715aApplies (some (date 2026 1 1)) && !s1715aApplies none

def currentFactors : List Factor :=
  [.natureAndCircumstances, .whetherViolent, .whetherViolenceAgainstOfficer, .abilityToMakeBail,
   .safetyOfVictim, .safetyOfLawEnforcement, .safetyOfCommunity, .criminalHistory, .citizenship]

/-- The former rules 3–5: nature and circumstances; ability to make bail ("is to
be regarded"); "The future safety of a victim of the alleged offense and the
community". -/
def formerFactors : List Factor :=
  [.natureAndCircumstances, .abilityToMakeBail, .safetyOfVictim, .safetyOfCommunity]

/-- Arts. 17.20(c) (a "sheriff, peace officer, or jailer") and 17.028(m) (a
magistrate): the decision may be made "without considering the factor required
by Article 17.15(a)(6)". -/
def mayDisregardHistory (d : BailDecision) : Bool :=
  d.fineOnlyOrCitation && (d.taker == .officer || d.taker == .magistrate)
    && decide (fineOnlyExceptionFrom ≤ d.arrested)

/-- What rules 3–7 require to be considered for this arrest. -/
def requiredFactors (d : BailDecision) : List Factor :=
  if bailRulesAmendedFrom ≤ d.arrested then
    if mayDisregardHistory d then currentFactors.filter (· != .criminalHistory) else currentFactors
  else formerFactors

/-- 1: "Bail and any conditions of bail shall be sufficient to give reasonable
assurance that the undertaking will be complied with." -/
def s1715a1 (d : BailDecision) : Bool := d.reasonableAssurance

/-- 2: "The power to require bail is not to be used to make bail an instrument of
oppression." -/
def s1715a2 (d : BailDecision) : Bool := !d.instrumentOfOppression

/-- 3–7: each thing that "shall be considered" or is "to be considered" was. The
text gives none of them a weight. -/
def s1715a3to7 (d : BailDecision) : Bool := (requiredFactors d).all (d.considered.contains ·)

/-- Does the decision keep to all the rules of (a)? The amount and the ability to
raise it do not appear: rule 4 makes ability something to consider, not a limit
(`CaseLaw.abilityNotControlling_ruling`). Proof on that point "may be taken". -/
def keepsRules (d : BailDecision) : Bool := s1715a1 d && s1715a2 d && s1715a3to7 d

def arrest2026 : BailDecision :=
  { arrested := date 2026 3 1, considered := currentFactors, reasonableAssurance := true }

#guard keepsRules arrest2026
#guard !keepsRules { arrest2026 with considered := formerFactors }
#guard keepsRules { arrest2026 with arrested := date 2021 12 1, considered := formerFactors }
#guard !keepsRules { arrest2026 with arrested := date 2021 12 2, considered := formerFactors }
#guard !keepsRules { arrest2026 with instrumentOfOppression := true }
#guard !keepsRules { arrest2026 with reasonableAssurance := false }
#guard keepsRules { arrest2026 with amount := 1_000_000_00, ableToRaise := 500_00 }
#guard !(requiredFactors { arrest2026 with fineOnlyOrCitation := true }).contains .criminalHistory
#guard (requiredFactors { arrest2026 with fineOnlyOrCitation := true, taker := .court }).contains
  .criminalHistory

/-! ### "in accordance with Articles 17.20, 17.21, and 17.22" -/

inductive CustodyOfficer where
  | sheriff | cityPolice | otherPeaceOfficer | licensedJailer
  deriving DecidableEq, Repr

/-- A defendant held by an officer. -/
structure Custody where
  grade : Grade
  arrested : Day := date 2026 1 1
  /-- The day of the offense's first element: "an offense was committed before"
  the effective date of S.B. 9 "if any element of the offense occurred before that
  date". -/
  offenseCommitted : Day := date 2026 1 1
  officer : CustodyOfficer := .sheriff
  /-- "the court before which the prosecution is pending is in session in the
  county where the accused is in custody". -/
  courtInSession : Bool := false
  charged : ChargedOffense := .other
  previousConvictions : List ChargedOffense := []
  /-- Art. 17.21(b)(1) and (2). -/
  appearedBeforeMagistrate : Bool := false
  magistrateConsideredReport : Bool := false
  deriving DecidableEq, Repr

/-- Arts. 17.20(d), 17.22(c): "charged with or has previously been convicted of
an offense involving violence". -/
def violent (c : Custody) : Bool :=
  offenseInvolvingViolence c.charged || c.previousConvictions.any offenseInvolvingViolence

/-- Arts. 17.20(a), (d), 17.21(a), 17.22(a), (c): may the officer himself fix the
amount, when no court or magistrate has? Not for a violent case (for a person
arrested from `violentBarFrom`), and not for a felony while the court is in
session, when "the court shall fix the amount". -/
def officerMaySetAmount (c : Custody) : Bool :=
  !(violent c && decide (violentBarFrom ≤ c.arrested)) && !(c.grade.isFelony && c.courtInSession)

/-- May the officer take the bail? In an amount a court or magistrate has set
(`amountSet`), or in one he may set. Art. 17.21(a) excepts "the police of a city"
while the court is in session. -/
def officerMayTakeBail (c : Custody) (amountSet : Bool) : Bool :=
  (amountSet || officerMaySetAmount c)
    && !(c.grade.isFelony && c.courtInSession && c.officer == .cityPolice)

/-- Art. 17.21(b): "before releasing on bail a defendant charged with an offense
punishable as a felony, a magistrate shall ensure" appearance and consideration
of the public safety report. Only for an offense committed from
`magistrateStepFrom`. **A choice:** it reaches bail an officer takes under art.
17.22 too (`CaseLaw.magistrateBeforeOfficerBail`). `true`: nothing in (b) stands
in the way of release. -/
def s1721b (c : Custody) : Bool :=
  !(c.grade.isFelony && decide (magistrateStepFrom ≤ c.offenseCommitted)) ||
    (c.appearedBeforeMagistrate && c.magistrateConsideredReport)

#guard officerMaySetAmount { grade := .classB }
#guard !officerMaySetAmount { grade := .classB, previousConvictions := [.s22_02] }
#guard officerMaySetAmount { grade := .third }
#guard !officerMaySetAmount { grade := .third, courtInSession := true }
#guard officerMayTakeBail { grade := .third, courtInSession := true } true
#guard !officerMayTakeBail { grade := .third, courtInSession := true, officer := .cityPolice } true
#guard officerMayTakeBail { grade := .classA, courtInSession := true, officer := .cityPolice } true
#guard !s1721b { grade := .stateJail } && s1721b { grade := .classA }
#guard s1721b { grade := .third, offenseCommitted := date 2025 8 31 }
#guard !s1721b { grade := .third, offenseCommitted := date 2025 9 1 }
#guard officerMaySetAmount
  { grade := .classB, previousConvictions := [.s22_02], arrested := date 2021 12 31 }
#guard !officerMaySetAmount
  { grade := .classB, previousConvictions := [.s22_02], arrested := date 2022 1 1 }

/-! ## 2. Article 44.04: bond pending appeal -/

/-- The punishment assessed, as (b) asks about it. -/
inductive Sentence where
  | confinement (completedYears : Nat)
  | life
  | death
  deriving DecidableEq, Repr

inductive Stage where
  /-- A motion for new trial is pending and no appeal yet. -/
  | motionForNewTrial
  /-- The appeal is pending. -/
  | appeal
  /-- A Court of Appeals has reversed; discretionary review may follow. (h) -/
  | reversed
  deriving DecidableEq, Repr

structure Convicted where
  grade : Grade
  sentence : Sentence := .confinement 0
  /-- The sentence is suspended and the defendant placed on community supervision. -/
  suspended : Bool := false
  /-- Convicted of "an offense listed under Article 42A.054(a)", with the
  conditions that list states. A deadly weapon finding under art. 42A.054(b) is
  not in (a). -/
  listed42A054a : Bool := false
  stage : Stage := .appeal
  inCustody : Bool := true
  onBail : Bool := false
  /-- (c): "good cause to believe that the defendant would not appear when his
  conviction became final". -/
  causeNonappearance : Bool := false
  /-- (c): good cause to believe he "is likely to commit another offense while on bail". -/
  causeNewOffense : Bool := false
  /-- (i): "a sentence of confinement imposed for the conviction", and its completion. -/
  confinementImposed : Bool := false
  confinementCompleted : Bool := false
  deriving DecidableEq, Repr

/-- (b): "the punishment equals or exceeds 10 years confinement". **A choice:** a
suspended sentence is not confinement (`CaseLaw.suspendedTenYears`). -/
def tenYearsOrMore (c : Convicted) : Bool :=
  !c.suspended && match c.sentence with
    | .confinement y => decide (10 ≤ y)
    | .life | .death => true

#guard tenYearsOrMore { grade := .second, sentence := .confinement 10 }
#guard !tenYearsOrMore { grade := .second, sentence := .confinement 9 }
#guard !tenYearsOrMore { grade := .second, sentence := .confinement 10, suspended := true }

/-- (a): "Pending the determination of any motion for new trial or the appeal
from any misdemeanor conviction, the defendant is entitled to be released on
reasonable bail." -/
def s4404a (c : Convicted) : Bool := !c.grade.isFelony

/-- (b): "may not be released on bail pending the appeal from any felony
conviction" of ten years or more, or of a listed offense. He is placed in custody
"and the bail discharged". -/
def s4404b (c : Convicted) : Bool :=
  c.grade.isFelony && c.stage != .motionForNewTrial && (tenYearsOrMore c || c.listed42A054a)

/-- (c): "any felony conviction other than a conviction described in Subsection (b)". -/
def s4404c (c : Convicted) : Bool :=
  c.grade.isFelony && c.stage != .motionForNewTrial && !(tenYearsOrMore c || c.listed42A054a)

/-- (h): on reversal "the defendant, if in custody, is entitled to release on
reasonable bail, regardless of the length of term of imprisonment". -/
def s4404h (c : Convicted) : Bool := c.stage == .reversed && c.inCustody

/-- What (c) lets the trial court do. -/
inductive Choice where
  | denyAndCommit
  | remainOnExistingBail
  | admitToReasonableBail
  deriving DecidableEq, Repr

/-- (c): the court "may deny bail ... if there then exists good cause", "permit
the defendant to remain at large on the existing bail, or, if not then on bail,
admit him to reasonable bail". -/
def choices (c : Convicted) : List Choice :=
  (if c.causeNonappearance || c.causeNewOffense then [.denyAndCommit] else [])
    ++ (if c.onBail then [.remainOnExistingBail] else [.admitToReasonableBail])

#guard choices { grade := .third } == [.admitToReasonableBail]
#guard choices { grade := .third, onBail := true, causeNewOffense := true }
  == [.denyAndCommit, .remainOnExistingBail]

inductive Release where
  | entitled
  | barred
  | discretionary (may : List Choice)
  /-- Art. 44.04 states no rule on whether he is released. -/
  | notAddressed
  deriving DecidableEq, Repr

/-- The release rules of (a), (b), (c) and (h) together. **A choice:** (h) governs
after a reversal, even for an offense (b) lists, so (b) then bars nothing; (h)
speaks only of one "in custody", so for one already at large no rule is stated
(`CaseLaw.listedOffenseAfterReversal`). For a felony with only a motion for new
trial pending, neither (b) nor (c) speaks (`CaseLaw.felonyBeforeAppeal`). -/
def release (c : Convicted) : Release :=
  if s4404h c || s4404a c then .entitled
  else if s4404b c then if c.stage == .reversed then .notAddressed else .barred
  else if s4404c c then .discretionary (choices c)
  else .notAddressed

def tenYearFelony : Convicted := { grade := .first, sentence := .confinement 10 }

#guard release { grade := .classA } == .entitled
#guard release { grade := .classA, stage := .motionForNewTrial } == .entitled
#guard release tenYearFelony == .barred
#guard release { grade := .third, sentence := .confinement 2, listed42A054a := true } == .barred
#guard release { grade := .second, sentence := .confinement 9 }
  == .discretionary [.admitToReasonableBail]
#guard release { tenYearFelony with stage := .reversed } == .entitled
#guard release { tenYearFelony with stage := .reversed, inCustody := false, onBail := true }
  == .notAddressed
#guard release { tenYearFelony with stage := .motionForNewTrial } == .notAddressed

inductive BarDuty where
  | placeInCustody
  | dischargeBail
  deriving DecidableEq, Repr

/-- (b): one who may not be released "shall immediately be placed in custody and
the bail discharged". The duties follow `release`'s `barred`, so not where (h)
governs; there is bail to discharge only if he is on bail. -/
def s4404bDuties (c : Convicted) : List BarDuty :=
  if release c == .barred then
    .placeInCustody :: (if c.onBail then [.dischargeBail] else [])
  else []

#guard s4404bDuties { tenYearFelony with onBail := true, inCustody := false }
  == [.placeInCustody, .dischargeBail]
#guard s4404bDuties tenYearFelony == [.placeInCustody]
#guard s4404bDuties { grade := .third, onBail := true } == []
#guard s4404bDuties { tenYearFelony with stage := .reversed, inCustody := false, onBail := true }
  == []

/-- (c): "The court may impose reasonable conditions on bail pending the finality
of his conviction." **A choice:** "his" is the (c) defendant, so not a
misdemeanant (`CaseLaw.misdemeanorAppealConditions`). -/
def mayImposeConditions (c : Convicted) : Bool := s4404c c

/-- (c): "On a finding by the court on a preponderance of the evidence of a
violation of a condition, the court may revoke the bail." -/
def mayRevoke (c : Convicted) (violationByPreponderance : Bool) : Bool :=
  mayImposeConditions c && violationByPreponderance

#guard mayImposeConditions { grade := .third } && !mayImposeConditions tenYearFelony
#guard mayRevoke { grade := .third } true && !mayRevoke { grade := .third } false

inductive Movant where
  | court | state | defendant | other
  deriving DecidableEq, Repr

/-- (d): pending a motion for new trial or final determination of the appeal, "the
court in which trial was had may increase or decrease the amount of bail", on its
own motion or that of the State or the defendant. **A choice:** after a
reversal the amount is for the court (h) names
(`CaseLaw.trialCourtAmountAfterReversal`). -/
def s4404d (trialCourt : Bool) (c : Convicted) (movant : Movant) : Bool :=
  trialCourt && c.stage != .reversed && movant != .other

#guard s4404d true tenYearFelony .state && !s4404d false tenYearFelony .state
#guard !s4404d true { tenYearFelony with stage := .reversed } .defendant
#guard !s4404d true tenYearFelony .other

/-- (e): bail after conviction "and the sureties on the bail must be approved by
the court where trial was had"; it "is sufficient if it substantially meets the
requirements of this code" (and may be given at any term). -/
def s4404e (bailApproved suretiesApproved substantiallyMeets : Bool) : Bool :=
  bailApproved && suretiesApproved && substantiallyMeets

#guard s4404e true true true && !s4404e true false true

/-- (f): "In no event shall the defendant and the sureties on his bond be released
from their liability ... until the defendant is placed in the custody of the
sheriff." A necessary condition, not a sufficient one. -/
def s4404fBarsRelease (inSheriffCustody : Bool) : Bool := !inSheriffCustody

#guard s4404fBarsRelease false && !s4404fBarsRelease true

inductive Party where
  | defendant | state
  deriving DecidableEq, Repr

/-- (g): the appeal to the Court of Appeals from any order under the article "is
expressly accorded the defendant" (and is given preference). -/
def s4404g (p : Party) : Bool := p == .defendant

#guard s4404g .defendant && !s4404g .state

inductive AppellateCourt where
  | courtOfAppeals | courtOfCriminalAppeals
  deriving DecidableEq, Repr

/-- (h): who sets the amount, by whether "a petition for discretionary review has
been filed" when the defendant requests bail. -/
def s4404hAmountSetBy (petitionFiledWhenRequested : Bool) : AppellateCourt :=
  if petitionFiledWhenRequested then .courtOfCriminalAppeals else .courtOfAppeals

/-- (h): the right "attaches immediately on the issuance of the Court of Appeals'
final ruling". -/
def s4404hAttached (finalRuling asOf : Day) : Bool := decide (finalRuling ≤ asOf)

#guard s4404hAmountSetBy false == .courtOfAppeals
#guard s4404hAmountSetBy true == .courtOfCriminalAppeals
#guard s4404hAttached (date 2026 5 1) (date 2026 5 1)
  && !s4404hAttached (date 2026 5 1) (date 2026 4 30)

/-- (i): pending a motion for new trial or appeal from a misdemeanor conviction,
"entitled to be released after completion of a sentence of confinement imposed
for the conviction". -/
def s4404i (c : Convicted) : Bool :=
  !c.grade.isFelony && c.confinementImposed && c.confinementCompleted

inductive Requirement where
  | personalBond
  /-- (i)(1) -/
  | conditionOfPersonalBond
  /-- (i)(2) -/
  | otherBailBond
  /-- (i)(3) -/
  | suretyOrSecurity
  deriving DecidableEq, Repr

/-- (i): "The trial court may require the defendant to give a personal bond but
may not, either instead of or in addition to the personal bond, require" the
three things listed. -/
def s4404iMayRequire : Requirement → Bool
  | .personalBond => true
  | .conditionOfPersonalBond | .otherBailBond | .suretyOrSecurity => false

#guard s4404i { grade := .classA, confinementImposed := true, confinementCompleted := true }
#guard !s4404i { grade := .classA, confinementImposed := true }
#guard !s4404i { grade := .classC }
#guard s4404iMayRequire .personalBond && !s4404iMayRequire .conditionOfPersonalBond

/-! ## 3. Article 14.03: arrest without warrant -/

inductive OfficerKind where
  /-- Art. 2A.001(1): sheriff, deputy, reserve deputy. -/
  | sheriff
  /-- (2): constable or deputy. -/
  | constable
  /-- (3): marshal or municipal police officer. -/
  | municipal
  /-- (5): investigator of a prosecutor's office. -/
  | prosecutorInvestigator
  /-- Any other peace officer. -/
  | other
  deriving DecidableEq, Repr

structure Officer where
  kind : OfficerKind := .municipal
  /-- "licensed under Chapter 1701, Occupations Code". -/
  licensed1701 : Bool := true
  inJurisdiction : Bool := true
  deriving DecidableEq, Repr

/-- (a)(1): what the "circumstances ... reasonably show". -/
inductive Shown where
  /-- "guilty of some felony" -/
  | felony
  /-- "violation of Title 9, Chapter 42, Penal Code" -/
  | chapter42
  | breachOfPeace
  /-- "offense under Section 49.02, Penal Code" -/
  | publicIntoxication
  /-- "threaten ... some offense against the laws" -/
  | threatensOffense
  /-- "are about to commit some offense against the laws" -/
  | aboutToCommitOffense
  deriving DecidableEq, Repr

/-- What the officer has, for (a) and (b). Each "probable cause" field is a
finding that the officer has probable cause to believe it. -/
structure Grounds where
  arrested : Day := date 2026 1 1
  suspiciousPlace : Bool := false
  /-- (a)(1), to the standard of probable cause
  (`CaseLaw.reasonablyShowStandard_ruling`). -/
  shows : List Shown := []
  /-- (a)(2): probable cause of "an assault resulting in bodily injury to another". -/
  assaultWithInjury : Bool := false
  /-- (a)(2): probable cause of "danger of further bodily injury to that person". -/
  dangerOfFurtherInjury : Bool := false
  /-- (a)(3), (b): probable cause of an offense under Penal Code § 25.07. -/
  offense25_07 : Bool := false
  offense25_07InPresence : Bool := false
  /-- (a)(4): probable cause of "an offense involving family violence". -/
  familyViolenceOffense : Bool := false
  /-- (a)(5): probable cause he prevented or interfered with a telephone call "in
  an emergency, as defined by Section 42.062(d)". -/
  interferedWithEmergencyCall : Bool := false
  interferenceInPresence : Bool := false
  /-- (a)(6): his statement "would be admissible against the person under Article
  38.21" and "establishes probable cause to believe" he has committed a felony. -/
  admissibleStatement : Bool := false
  statementShowsFelony : Bool := false
  /-- (a)(7): probable cause of a felony committed "while civilly committed as a
  sexually violent predator". -/
  felonyWhileCivillyCommitted : Bool := false
  deriving DecidableEq, Repr

def s1403a1 (g : Grounds) : Bool := g.suspiciousPlace && !g.shows.isEmpty
def s1403a2 (g : Grounds) : Bool := g.assaultWithInjury && g.dangerOfFurtherInjury
def s1403a3 (g : Grounds) : Bool := g.offense25_07 && !g.offense25_07InPresence
def s1403a4 (g : Grounds) : Bool := g.familyViolenceOffense
def s1403a5 (g : Grounds) : Bool := g.interferedWithEmergencyCall && !g.interferenceInPresence
def s1403a6 (g : Grounds) : Bool := g.admissibleStatement && g.statementShowsFelony
/-- Added by S.B. 1610 (2025), for a person "arrested on or after" 1 September 2025. -/
def s1403a7 (g : Grounds) : Bool :=
  decide (date 2025 9 1 ≤ g.arrested) && g.felonyWhileCivillyCommitted

/-- (a): "Any peace officer may arrest, without warrant". **A choice:** for an
officer within his jurisdiction; outside it, (d) and (g) are the authority
(`CaseLaw.subsectionAOutsideJurisdiction`). -/
def s1403a (o : Officer) (g : Grounds) : Bool :=
  o.inJurisdiction
    && (s1403a1 g || s1403a2 g || s1403a3 g || s1403a4 g || s1403a5 g || s1403a6 g || s1403a7 g)

/-- (b): "A peace officer shall arrest, without a warrant," for a § 25.07 offense
"committed in the presence of the peace officer". Read with the same choice. -/
def s1403b (o : Officer) (g : Grounds) : Bool :=
  o.inJurisdiction && g.offense25_07 && g.offense25_07InPresence

#guard s1403a {} { suspiciousPlace := true, shows := [.breachOfPeace] }
#guard !s1403a {} { shows := [.felony] }
#guard !s1403a {} { suspiciousPlace := true }
#guard !s1403a {} { assaultWithInjury := true }
#guard s1403a {} { assaultWithInjury := true, dangerOfFurtherInjury := true }
#guard s1403a {} { offense25_07 := true }
#guard !s1403a {} { offense25_07 := true, offense25_07InPresence := true }
#guard s1403b {} { offense25_07 := true, offense25_07InPresence := true }
#guard s1403a {} { familyViolenceOffense := true }
#guard !s1403a {} { interferedWithEmergencyCall := true, interferenceInPresence := true }
#guard !s1403a {} { admissibleStatement := true }
#guard s1403a {} { felonyWhileCivillyCommitted := true }
#guard !s1403a {} { arrested := date 2025 8 31, felonyWhileCivillyCommitted := true }

/-- (c): the officer "shall remain at the scene" "if reasonably necessary to
verify an allegation of a violation of a protective order or of the commission of
an offense involving family violence". -/
def s1403c (reasonablyNecessary protectiveOrderAlleged familyViolenceAlleged : Bool) : Bool :=
  reasonablyNecessary && (protectiveOrderAlleged || familyViolenceAlleged)

#guard s1403c true false true && !s1403c false true true && !s1403c true false false

/-- An offense seen by an officer, for (d) and (g). -/
structure Witnessed where
  inPresenceOrView : Bool := true
  grade : Grade
  /-- A violation of Penal Code chapter 42, of chapter 49, or a breach of the peace. -/
  chapter42 : Bool := false
  chapter49 : Bool := false
  breachOfPeace : Bool := false
  /-- "a violation of Subtitle C, Title 7, Transportation Code" (rules of the road). -/
  trafficSubtitleC : Bool := false
  county : String := ""
  /-- "the county or counties in which the municipality employing the peace
  officer is located". -/
  employerCounties : List String := []
  deriving DecidableEq, Repr

/-- (d): outside his jurisdiction, for an offense in his presence or view that "is
a felony, a violation of Chapter 42 or 49, Penal Code, or a breach of the peace". -/
def s1403d (o : Officer) (w : Witnessed) : Bool :=
  !o.inJurisdiction && w.inPresenceOrView
    && (w.grade.isFelony || w.chapter42 || w.chapter49 || w.breachOfPeace)

/-- (g)(1): sheriffs, constables and prosecutors' investigators: "any offense
within the officer's presence or view, other than" a traffic violation. -/
def s1403g1 (o : Officer) (w : Witnessed) : Bool :=
  (o.kind == .sheriff || o.kind == .constable || o.kind == .prosecutorInvestigator)
    && o.licensed1701 && !o.inJurisdiction && w.inPresenceOrView && !w.trafficSubtitleC

/-- (g)(2): municipal officers: any offense, but a traffic violation "only if the
offense is committed in the county or counties in which the municipality
employing the peace officer is located". -/
def s1403g2 (o : Officer) (w : Witnessed) : Bool :=
  o.kind == .municipal && o.licensed1701 && !o.inJurisdiction && w.inPresenceOrView
    && (!w.trafficSubtitleC || w.employerCounties.contains w.county)

/-- (d) and (g) are separate grants: either suffices. -/
def outsideArrest (o : Officer) (w : Witnessed) : Bool :=
  s1403d o w || s1403g1 o w || s1403g2 o w

def away (k : OfficerKind) : Officer := { kind := k, inJurisdiction := false }
def speeding : Witnessed :=
  { grade := .classC, trafficSubtitleC := true, county := "Smith", employerCounties := ["Smith"] }

#guard s1403d (away .other) { grade := .third }
#guard !s1403d (away .other) { grade := .classA }
#guard s1403d (away .other) { grade := .classB, chapter49 := true }
#guard !s1403g1 (away .sheriff) speeding && s1403g1 (away .sheriff) { grade := .classB }
#guard s1403g2 (away .municipal) speeding
#guard !s1403g2 (away .municipal) { speeding with county := "Gregg" }
#guard !outsideArrest (away .other) { grade := .classB }

/-- What must follow an arrest outside the jurisdiction. (d), (g)(3) -/
inductive FollowUp where
  /-- "as soon as practicable" notify "a law enforcement agency having jurisdiction". -/
  | notifyAgency
  /-- The agency "shall then take custody" and take the person before a magistrate
  under art. 14.06. -/
  | agencyTakesPersonBeforeMagistrate
  /-- (g)(3)(B): and of "any property seized during or after the arrest". -/
  | agencyTakesSeizedProperty
  deriving DecidableEq, Repr

def followUp (o : Officer) (w : Witnessed) : List FollowUp :=
  if s1403g1 o w || s1403g2 o w then
    [.notifyAgency, .agencyTakesPersonBeforeMagistrate, .agencyTakesSeizedProperty]
  else if s1403d o w then [.notifyAgency, .agencyTakesPersonBeforeMagistrate]
  else []

#guard (followUp (away .other) { grade := .third }).length == 2
#guard (followUp (away .sheriff) { grade := .third }).length == 3

inductive Act where
  | arrestUnderA | arrestUnderB | remainUnderC | arrestUnderD | arrestUnderG
  | notifyAfterOutsideArrest
  /-- (d), (g)(3): by an officer of the agency that "shall then take custody". -/
  | takeCustodyAfterOutsideArrest
  /-- (h)(1) and (2): "may disarm" and "may temporarily disarm". -/
  | disarmUnderH
  /-- (h)(1), where its two conditions are met. -/
  | returnHandgunUnderH1
  /-- (h)(2): "shall secure the handgun in the locker or other secure area". -/
  | secureHandgunUnderH2
  /-- (h)(2): "shall return the handgun to the person immediately after". -/
  | returnHandgunUnderH2
  deriving DecidableEq, Repr

/-- The acts the article puts as "shall". **A choice:** the custody duty, laid on
"the law enforcement agency", is a duty of the officer who carries it out
(`CaseLaw.agencyDutyUnderE`). -/
def requiredDuty : Act → Bool
  | .arrestUnderB | .remainUnderC | .notifyAfterOutsideArrest | .takeCustodyAfterOutsideArrest
  | .returnHandgunUnderH1 | .secureHandgunUnderH2 | .returnHandgunUnderH2 => true
  | .arrestUnderA | .arrestUnderD | .arrestUnderG | .disarmUnderH => false

/-- (e): the justification of Penal Code § 9.21 applies "when the peace officer is
performing a duty required by this article". (§ 9.21 itself also reaches conduct
"authorized by law"; (e) takes nothing from it.) -/
def s1403e (a : Act) : Bool := requiredDuty a

#guard s1403e .arrestUnderB && !s1403e .arrestUnderA
#guard s1403e .returnHandgunUnderH1 && s1403e .returnHandgunUnderH2 && !s1403e .disarmUnderH

/-- (h)(1): "acting in the lawful discharge of the officer's official duties",
may disarm a person when he "reasonably believes it is necessary". -/
def s1403h1MayDisarm (lawfulDischarge reasonablyNecessary : Bool) : Bool :=
  lawfulDischarge && reasonablyNecessary

/-- (h)(1): must return the handgun before discharging the person from the scene
if the officer determines he is not a threat and he "has not committed a
violation that results in the arrest of the person". -/
def s1403h1MustReturn (determinedNotThreat violationResultingInArrest : Bool) : Bool :=
  determinedNotThreat && !violationResultingInArrest

/-- (h)(2): temporary disarming on entry to "a nonpublic, secure portion of a law
enforcement facility, if the law enforcement agency provides a gun locker or
other secure area". The handgun goes back "immediately after the person leaves". -/
def s1403h2MayDisarm (lawfulDischarge entersSecurePortion lockerProvided : Bool) : Bool :=
  lawfulDischarge && entersSecurePortion && lockerProvided

#guard s1403h1MayDisarm true true && !s1403h1MayDisarm false true
#guard s1403h1MustReturn true false && !s1403h1MustReturn true true
#guard s1403h2MayDisarm true true true && !s1403h2MayDisarm true true false

/-! ## 4. Article 18.01: search warrants -/

inductive Command where
  /-- "to search for any property or thing and to seize the same and bring it
  before such magistrate" -/
  | searchSeizeAndBring
  /-- "to search for and photograph a child and to deliver to the magistrate any
  of the film exposed" -/
  | searchAndPhotographChild
  | other
  deriving DecidableEq, Repr

/-- (a): a "written order, issued by a magistrate and directed to a peace
officer, commanding him" to do one of the two things. -/
def s1801a (written byMagistrate toPeaceOfficer : Bool) (c : Command) : Bool :=
  written && byMagistrate && toPeaceOfficer && c != .other

#guard s1801a true true true .searchSeizeAndBring && !s1801a false true true .searchSeizeAndBring

structure Application where
  /-- Facts "presented to satisfy the issuing magistrate that probable cause does
  in fact exist". -/
  magistrateSatisfied : Bool
  /-- "A sworn affidavit setting forth substantial facts establishing probable
  cause shall be filed". -/
  affidavitSworn : Bool
  affidavitFiled : Bool
  substantialFacts : Bool
  deriving DecidableEq, Repr

/-- (b): "No search warrant shall issue for any purpose" without these. -/
def s1801b (a : Application) : Bool :=
  a.magistrateSatisfied && a.affidavitSworn && a.affidavitFiled && a.substantialFacts

def goodApplication : Application := ⟨true, true, true, true⟩

#guard s1801b goodApplication && !s1801b { goodApplication with affidavitSworn := false }

/-- (b): "Except as otherwise provided by this code" (as by sealing under art.
18.011), the affidavit becomes public "when the search warrant ... is executed". -/
def affidavitPublic (executed otherwiseProvided : Bool) : Bool := executed && !otherwiseProvided

#guard affidavitPublic true false && !affidavitPublic false false && !affidavitPublic true true

/-! ### (b-1): telephone or other reliable electronic means -/

structure Remote where
  /-- The magistrate examines the applicant or a witness. (1) -/
  examines : Bool := false
  /-- The applicant attests to an affidavit submitted by reliable electronic means. (2) -/
  electronicAffidavit : Bool := false
  /-- "additional testimony or exhibits" are considered. (2) -/
  additionalTestimonyOrExhibits : Bool := false
  /-- The proposed duplicate's contents are read to the magistrate. If they are
  sent electronically instead, the transmission "may serve as the original". (3) -/
  readToMagistrate : Bool := true
  /-- The magistrate modifies the proposed warrant. (4) -/
  modified : Bool := false
  /-- A warrant issues. (5) -/
  issued : Bool := true
  deriving DecidableEq, Repr

inductive Duty where
  | oathBeforeExamination                -- (1)
  | acknowledgeAttestation               -- (2)
  | recordTestimonyVerbatim              -- (2)(A)
  | transcribeCertifyPreserve            -- (2)(B)
  | signCertifyPreserveOtherRecord       -- (2)(C)
  | preserveExhibits                     -- (2)(D)
  | prepareDuplicateAndTransmitVerbatim  -- (3)
  | enterIntoOriginal                    -- (3)
  /-- (4)(A) or (B): send the modified version, or file it and have the duplicate modified. -/
  | deliverModification
  | signOriginals                        -- (5)(A)
  | enterDateAndTime                     -- (5)(B)
  /-- (5)(C): transmit the warrant, or direct the applicant to sign the judge's name. -/
  | transmitOrDirectSigning
  deriving DecidableEq, Repr

/-- (b-1)(1)–(5): what has to be done. **A choice:** the duties about "additional
testimony or exhibits" arise whether or not the affidavit itself came
electronically (`CaseLaw.additionalTestimonyReach`). -/
def s1801b1Duties (r : Remote) : List Duty :=
  (if r.examines then [.oathBeforeExamination] else [])
    ++ (if r.electronicAffidavit then [.acknowledgeAttestation] else [])
    ++ (if r.additionalTestimonyOrExhibits then
          [.recordTestimonyVerbatim, .transcribeCertifyPreserve, .signCertifyPreserveOtherRecord,
           .preserveExhibits] else [])
    ++ [.prepareDuplicateAndTransmitVerbatim]
    ++ (if r.readToMagistrate then [.enterIntoOriginal] else [])
    ++ (if r.modified then [.deliverModification] else [])
    ++ (if r.issued then [.signOriginals, .enterDateAndTime, .transmitOrDirectSigning] else [])

#guard (s1801b1Duties {}).length == 5
#guard !(s1801b1Duties { readToMagistrate := false }).contains .enterIntoOriginal
#guard (s1801b1Duties { examines := true, modified := true }).contains .oathBeforeExamination

/-- (b-1)(6): evidence is not suppressible "on the ground that issuing the warrant
in compliance with this subsection was unreasonable under the circumstances,
absent a finding of bad faith". `true`: that ground is closed. -/
def s1801b1_6 (inAccordance badFaithFound : Bool) : Bool := inAccordance && !badFaithFound

#guard s1801b1_6 true false && !s1801b1_6 true true && !s1801b1_6 false false

/-! ### Which warrant -/

/-- The grounds of art. 18.02(a), by subdivision. -/
inductive Ground where
  | stolenProperty1 | designedForCrime2 | insurrectionArms3 | prohibitedWeapons4
  | gambling5 | obscene6 | drugs7 | prohibitedPossession8 | instrumentsOfCrime9
  | evidence10 | persons11 | contraband12 | electronicData13 | telephone14
  deriving DecidableEq, Repr

/-- Subdivisions (1) through (9). -/
def Ground.oneToNine : Ground → Bool
  | .stolenProperty1 | .designedForCrime2 | .insurrectionArms3 | .prohibitedWeapons4 | .gambling5
  | .obscene6 | .drugs7 | .prohibitedPossession8 | .instrumentsOfCrime9 => true
  | _ => false

/-- (c): the affidavit for an art. 18.02(a)(10) warrant. -/
structure Affidavit10 where
  /-- (1) "that a specific offense has been committed" -/
  specificOffense : Bool
  /-- (2) "the specifically described property or items that are to be searched
  for or seized" -/
  specificallyDescribed : Bool
  /-- (2) the described items "constitute evidence of that offense" -/
  evidenceOfOffense : Bool := false
  /-- (2) "or evidence that a particular person committed that offense" -/
  evidenceWhoCommitted : Bool := false
  /-- (3) "located at or on the particular person, place, or thing to be searched" -/
  located : Bool
  deriving DecidableEq, Repr

def s1801c (a : Affidavit10) : Bool :=
  a.specificOffense && a.specificallyDescribed && (a.evidenceOfOffense || a.evidenceWhoCommitted)
    && a.located

#guard s1801c { specificOffense := true, specificallyDescribed := true,
                evidenceWhoCommitted := true, located := true }
#guard !s1801c { specificOffense := true, specificallyDescribed := true, located := true }
#guard !s1801c { specificOffense := true, specificallyDescribed := false,
                 evidenceOfOffense := true, located := true }

/-- The offenses for which art. 18.021(a) allows a warrant to photograph a child. -/
inductive ChildOffense where
  | injuryToChild22_04 | sexualAssault22_011a | aggravatedSexualAssault22_021
  | continuousAbuse21_02 | other
  deriving DecidableEq, Repr

structure PhotoAffidavit where
  offense : ChildOffense
  /-- (f)(1)–(4). -/
  offenseCommitted : Bool
  describedPersonVictim : Bool
  detectableByPhotograph : Bool
  childAtPlace : Bool
  deriving DecidableEq, Repr

def s1801f (a : PhotoAffidavit) : Bool :=
  a.offense != .other && a.offenseCommitted && a.describedPersonVictim && a.detectableByPhotograph
    && a.childAtPlace

#guard s1801f ⟨.injuryToChild22_04, true, true, true, true⟩
#guard !s1801f ⟨.other, true, true, true, true⟩

/-- (g): the affidavit for an (a)(12) warrant: "a specific felony offense",
"the specifically described property or items" that "constitute contraband as
defined in Article 59.01", and their location. -/
def s1801g (specificFelony specificallyDescribed contraband located : Bool) : Bool :=
  specificFelony && specificallyDescribed && contraband && located

#guard s1801g true true true true && !s1801g false true true true
#guard !s1801g true false true true

/-! ### Which magistrate -/

inductive Office where
  | municipalCourtOfRecord | municipalCourtNotOfRecord | countyCourt | statutoryCountyCourt
  | districtCourt | courtOfAppeals | courtOfCriminalAppeals | supremeCourt
  /-- "a magistrate with jurisdiction over criminal cases serving a district court" -/
  | districtServingMagistrate
  | otherMagistrate
  deriving DecidableEq, Repr

structure Issuer where
  office : Office
  /-- "an attorney licensed by the state". -/
  attorney : Bool := true
  deriving DecidableEq, Repr

/-- (c): who "may issue warrants under Article 18.02(a)(10)". -/
def s1801cIssuer (i : Issuer) : Bool :=
  match i.office with
  | .municipalCourtOfRecord | .countyCourt => i.attorney
  | .statutoryCountyCourt | .districtCourt | .courtOfCriminalAppeals | .supremeCourt
  | .districtServingMagistrate => true
  | .municipalCourtNotOfRecord | .courtOfAppeals | .otherMagistrate => false

/-- (d): who may issue a "subsequent search warrant" under (a)(10). -/
def s1801dIssuer (i : Issuer) : Bool :=
  match i.office with
  | .statutoryCountyCourt | .districtCourt | .courtOfAppeals | .courtOfCriminalAppeals
  | .supremeCourt => true
  | _ => false

/-- (h): who may issue an (a)(12) warrant, outside (i). -/
def s1801hIssuer (i : Issuer) : Bool :=
  match i.office with
  | .municipalCourtOfRecord | .countyCourt => i.attorney
  | .statutoryCountyCourt | .districtCourt | .courtOfCriminalAppeals | .supremeCourt => true
  | _ => false

/-- What (i) asks about a county. -/
structure CountyBench where
  /-- "a municipal court of record with a courtroom located in that county and a
  judge who is an attorney" -/
  municipalCourtOfRecordWithAttorney : Bool := false
  countyJudgeAttorney : Bool := false
  statutoryCountyJudge : Bool := false
  deriving DecidableEq, Repr

/-- (i): in a county with none of the three, "any magistrate may issue a search
warrant under Article 18.02(a)(10) or (12)". -/
def s1801i (b : CountyBench) : Bool :=
  !(b.municipalCourtOfRecordWithAttorney || b.countyJudgeAttorney || b.statutoryCountyJudge)

#guard s1801i {} && !s1801i { countyJudgeAttorney := true }

/-- The Penal Code offenses of (j)(1). -/
inductive IntoxicationOffense where
  | s49_04 | s49_045 | s49_05 | s49_06 | s49_061 | s49_065 | s49_07 | s49_08
  deriving DecidableEq, Repr

structure BloodRequest where
  /-- The warrant is "to collect a blood specimen" from the person. -/
  bloodSpecimen : Bool
  /-- (j)(1): the offense for which he is arrested, if one of those listed. -/
  arrestedFor : Option IntoxicationOffense
  /-- (j)(2): he "refuses to submit to a breath or blood alcohol test". -/
  refused : Bool
  deriving DecidableEq, Repr

/-- (j): "Any magistrate who is an attorney licensed by this state". -/
def s1801j (i : Issuer) (r : BloodRequest) : Bool :=
  i.attorney && r.bloodSpecimen && r.arrestedFor.isSome && r.refused

def lawyerMagistrate : Issuer := { office := .otherMagistrate }
def refusedBlood : BloodRequest := ⟨true, some .s49_04, true⟩

#guard s1801j lawyerMagistrate refusedBlood
#guard !s1801j { lawyerMagistrate with attorney := false } refusedBlood
#guard !s1801j lawyerMagistrate { refusedBlood with refused := false }

/-- May this magistrate issue an (a)(10) warrant? `subsequent` is (d)'s sense: the
same person, place or thing was "subjected to a prior search under Article
18.02(a)(10)" (`CaseLaw.subsequentMeansPriorEvidentiary_ruling`). (i) does not
apply to a subsequent one. **Choices:** (d)'s list replaces (c)'s for a
subsequent warrant, so it admits a court of appeals justice
(`CaseLaw.courtOfAppealsSubsequent`); (j), which has no exception like (i)'s,
reaches a subsequent blood warrant (`CaseLaw.subsequentBloodWarrant`). -/
def mayIssueEvidentiary (i : Issuer) (bench : CountyBench) (subsequent : Bool)
    (blood : Option BloodRequest := none) : Bool :=
  (if subsequent then s1801dIssuer i else s1801cIssuer i || s1801i bench)
    || blood.any (s1801j i)

/-- May this magistrate issue an (a)(12) warrant? (h) and (i). -/
def mayIssueContraband (i : Issuer) (bench : CountyBench) : Bool := s1801hIssuer i || s1801i bench

/-- Art. 18.01 limits the issuer only for grounds (10) and (12). Other law limits
(13) and (14) (chapter 18B, art. 18.0215), which is not read here. -/
def issuerAllowedBy1801 (g : Ground) (i : Issuer) (bench : CountyBench) (subsequent : Bool)
    (blood : Option BloodRequest := none) : Bool :=
  match g with
  | .evidence10 => mayIssueEvidentiary i bench subsequent blood
  | .contraband12 => mayIssueContraband i bench
  | _ => true

def served : CountyBench := { statutoryCountyJudge := true }

#guard mayIssueEvidentiary { office := .districtCourt } served false
#guard !mayIssueEvidentiary lawyerMagistrate served false
#guard mayIssueEvidentiary lawyerMagistrate {} false
#guard !mayIssueEvidentiary lawyerMagistrate {} true
#guard mayIssueEvidentiary lawyerMagistrate served false (some refusedBlood)
#guard mayIssueEvidentiary { office := .districtServingMagistrate } served false
#guard !mayIssueContraband { office := .districtServingMagistrate } served
#guard issuerAllowedBy1801 .drugs7 { office := .municipalCourtNotOfRecord, attorney := false }
  served false

/-! ### What may be seized -/

structure Item where
  /-- The subdivisions of art. 18.02(a) that describe the item. -/
  grounds : List Ground
  /-- It is "specifically described" in a warrant issued under (a)(10). -/
  describedInEvidentiaryWarrant : Bool := false
  deriving DecidableEq, Repr

/-- (d), first sentence: "Only the specifically described property or items set
forth in" an (a)(10) warrant, "or property, items or contraband enumerated in"
(a)(1)–(9) or (12), "may be seized". **A choice:** read as written, so an item
described only by (11), (13) or (14) is on neither list
(`CaseLaw.unlistedCategories`). -/
def s1801d (x : Item) : Bool :=
  x.describedInEvidentiaryWarrant
    || x.grounds.any fun g => g.oneToNine || g == .contraband12

/-- (e), first clause: no (a)(10) warrant for things not in (a)(1)–(9) "located in
an office of a newspaper, news magazine, television station, or radio station". -/
def s1801eBarsIssue (newsOffice : Bool) (x : Item) : Bool :=
  newsOffice && !x.grounds.any Ground.oneToNine

/-- May the item be seized under a warrant? (d), and (e)'s second clause: "in no
event" anything else "in any search pursuant to a search warrant of" such an office. -/
def maySeize (newsOffice : Bool) (x : Item) : Bool :=
  s1801d x && !(newsOffice && !x.grounds.any Ground.oneToNine)

def notes : Item := { grounds := [.evidence10], describedInEvidentiaryWarrant := true }

#guard maySeize false notes && !maySeize true notes
#guard !maySeize false { grounds := [.evidence10] }
#guard maySeize false { grounds := [.contraband12] } && !maySeize true { grounds := [.contraband12] }
#guard maySeize true { grounds := [.drugs7] }
#guard s1801eBarsIssue true notes && !s1801eBarsIssue false notes

/-! ## 5. Statements and proofs -/

def cites : List (Code × String) :=
  [(.CR, "17.15"), (.CR, "17.03"), (.CR, "17.20"), (.CR, "17.21"), (.CR, "17.22"),
   (.CR, "17.028"), (.CR, "44.04"), (.CR, "42A.054"), (.CR, "14.03"), (.CR, "14.06"),
   (.CR, "38.21"), (.CR, "2A.001"), (.CR, "2A.151"), (.PE, "9.21"), (.PE, "22.01"),
   (.PE, "25.07"), (.PE, "42.062"), (.FA, "71.004"), (.CR, "18.01"), (.CR, "18.011"),
   (.CR, "18.02"), (.CR, "18.021")]

#guard citesExist cites

/-- **Inability to pay does not decide** whether the rules were kept: the amount
and what the defendant can raise change nothing. -/
theorem ability_not_controlling (d : BailDecision) (amount ableToRaise : Cents) :
    keepsRules { d with amount, ableToRaise } = keepsRules d := rfl

/-- **Nothing but criminal history drops out** of a current decision. -/
theorem only_history_excused (d : BailDecision) (h : bailRulesAmendedFrom ≤ d.arrested)
    (f : Factor) (hf : f ≠ .criminalHistory) (hm : f ∈ currentFactors) : f ∈ requiredFactors d := by
  simp only [requiredFactors, ite_eq_left h]
  split
  · simp [hm, hf]
  · exact hm

/-- **A violent case never lets the officer pick the number**, for a person
arrested since the bar took effect. -/
theorem violent_no_officer_amount (c : Custody) (h : violent c = true)
    (ha : violentBarFrom ≤ c.arrested) : officerMaySetAmount c = false := by
  simp [officerMaySetAmount, h, ha]

/-- **A misdemeanant is always entitled to bail** pending appeal or new trial. -/
theorem misdemeanor_entitled (c : Convicted) (h : c.grade.isFelony = false) :
    release c = .entitled := by simp [release, s4404a, h]

/-- **(b) and (c) divide the felony appeals between them**: never both, never neither. -/
theorem b_or_c (c : Convicted) (h : c.grade.isFelony = true) (hs : c.stage ≠ .motionForNewTrial) :
    s4404b c = !s4404c c := by
  cases hl : c.listed42A054a <;> cases ht : tenYearsOrMore c <;>
    simp [s4404b, s4404c, h, hs, hl, ht]

/-- **(c) denies bail only for good cause.** -/
theorem denial_needs_cause (c : Convicted) (h : Choice.denyAndCommit ∈ choices c) :
    (c.causeNonappearance || c.causeNewOffense) = true := by
  unfold choices at h
  split at h
  · assumption
  · split at h <;> simp at h

/-- **(b) and (h) both speak after a reversal** of a listed offense: (b) bars bail
pending the appeal, (h) entitles the defendant in custody to it. (h)'s "regardless
of the length of term" does not mention the offense list. -/
theorem reversal_two_answers :
    ∃ c : Convicted, s4404b c = true ∧ s4404h c = true ∧ tenYearsOrMore c = false :=
  ⟨{ grade := .third, listed42A054a := true, stage := .reversed }, by decide⟩

/-- **The article states no release rule** for a felon whose motion for new trial
is pending and who has not appealed, though (d) lets the trial court change the
amount of bail at that stage. -/
theorem felony_gap (c : Convicted) (h : c.grade.isFelony = true)
    (hs : c.stage = .motionForNewTrial) :
    release c = .notAddressed ∧ s4404d true c .state = true := by
  simp [release, s4404h, s4404a, s4404b, s4404c, s4404d, h, hs]

/-- **Whoever (b) bars is to be placed in custody**, and an existing bail is
discharged. -/
theorem barred_duties (c : Convicted) (h : release c = .barred) :
    .placeInCustody ∈ s4404bDuties c ∧ (c.onBail = true → .dischargeBail ∈ s4404bDuties c) := by
  refine ⟨?_, fun hb => ?_⟩ <;> simp [s4404bDuties, *]

/-- **Every § 25.07 case with probable cause is covered** for an officer in his
jurisdiction: "shall" if committed in his presence, otherwise "may". -/
theorem every_2507_case_covered (o : Officer) (g : Grounds) (ho : o.inJurisdiction = true)
    (h : g.offense25_07 = true) : s1403a3 g = true ∧ s1403b o g = false ∨
      s1403b o g = true ∧ s1403a3 g = false := by
  cases hp : g.offense25_07InPresence <;> simp [s1403a3, s1403b, ho, h, hp]

/-- **The (g) traffic exception does not cut down (d)**: a traffic violation that
is also a breach of the peace may still be the subject of an arrest. -/
theorem d_survives_g_exception (o : Officer) (w : Witnessed) (ho : o.inJurisdiction = false)
    (hv : w.inPresenceOrView = true) (hb : w.breachOfPeace = true) : outsideArrest o w = true := by
  simp [outsideArrest, s1403d, ho, hv, hb]

/-- **Who may issue an (a)(12) warrant under (h) may issue an (a)(10) warrant** under (c). -/
theorem h_within_c (i : Issuer) (h : s1801hIssuer i = true) : s1801cIssuer i = true := by
  obtain ⟨o, a⟩ := i
  cases o <;> simp_all [s1801hIssuer, s1801cIssuer]

/-- **(c) and (d) disagree about a court of appeals justice**: (c)'s list of who
"may issue" omits him, (d)'s list for a subsequent warrant names him. -/
theorem court_of_appeals_two_lists :
    s1801cIssuer { office := .courtOfAppeals } = false ∧
    s1801dIssuer { office := .courtOfAppeals } = true := by decide

/-- **(d) and (j) give two answers** for a second blood warrant from a lawyer
magistrate: (d) says "only" its judges, (j) says "Any magistrate". -/
theorem subsequent_blood_two_answers :
    s1801dIssuer lawyerMagistrate = false ∧ s1801j lawyerMagistrate refusedBlood = true := by decide

/-- **A news office adds a limit and removes none.** -/
theorem news_office_only_narrows (x : Item) (h : maySeize true x = true) :
    maySeize false x = true := by
  simp only [maySeize, Bool.and_eq_true] at h ⊢
  exact ⟨h.1, by simp⟩

namespace CaseLaw

/-- `keepsRules`, `ability_not_controlling`. -/
def abilityNotControlling : OpenQuestion where
  sections := [(.CR, "17.15")]
  question := "Rule 4 of art. 17.15(a) says the ability to make bail shall be considered and \
    gives it no weight. Is an amount improper because the defendant cannot make it?"
  assumed := "Not for that reason alone: ability is considered and does not control (`keepsRules`)."

def abilityNotControlling_ruling : Ruling abilityNotControlling where
  citation := "Ex parte Beard, 92 S.W.3d 566, 568 (Tex. App.—Austin 2002)"
  opinion := 1752939
  court := .appeals
  words := "The defendant’s ability to make bail also must be considered, but is not of itself \
    controlling."
  holding := "Ability to make bail must be considered but does not by itself control the amount."
  changed := false
  currency := "S.B. 6 (87th Leg., 2d C.S., 2021) changed rule 4 from \"is to be regarded\" to \
    \"shall be considered\" and added rules 6 and 7. Ability is still something to consider, with \
    no weight stated."

/-- `bailRulesAmendedFrom`. -/
def factorsEffectiveDate : OpenQuestion where
  sections := [(.CR, "17.15")]
  question := "S.B. 6 (87th Leg., 2d C.S.) § 24 applies the Act to a person arrested on or after \
    'the effective date of this Act'. § 10(b) put the amended art. 17.15(a) in effect on \
    2 December 2021 and § 25(a) the Act generally on 1 January 2022. Which rules govern bail for a \
    person arrested between those days?"
  assumed := "The amended rules (`bailRulesAmendedFrom`)."

theorem factorsEffectiveDate_settled : Settled factorsEffectiveDate := sorry

/-- `s1721b`. -/
def magistrateBeforeOfficerBail : OpenQuestion where
  sections := [(.CR, "17.21"), (.CR, "17.22")]
  question := "Art. 17.21(b) requires a magistrate's steps before a felony defendant is released \
    on bail, \"Notwithstanding Subsection (a)\". Does it also reach bail an officer takes under \
    art. 17.22 while the court is not in session?"
  assumed := "Yes: it speaks of releasing on bail any defendant charged with a felony (`s1721b`)."

theorem magistrateBeforeOfficerBail_settled : Settled magistrateBeforeOfficerBail := sorry

/-- `release`, `felony_gap`. -/
def felonyBeforeAppeal : OpenQuestion where
  sections := [(.CR, "44.04")]
  question := "Art. 44.04(b) and (c) speak of bail pending the appeal from a felony conviction. \
    What governs release while only a motion for new trial is pending?"
  assumed := "Art. 44.04 states no release rule for it (`release` answers `notAddressed`), \
    though (d) lets the trial court change the amount of bail."

theorem felonyBeforeAppeal_settled : Settled felonyBeforeAppeal := sorry

/-- `tenYearsOrMore`. -/
def suspendedTenYears : OpenQuestion where
  sections := [(.CR, "44.04")]
  question := "Is a sentence of ten years that is suspended for community supervision a \
    punishment that \"equals or exceeds 10 years confinement\" (art. 44.04(b))?"
  assumed := "No: a suspended sentence is not confinement (`tenYearsOrMore`)."

theorem suspendedTenYears_settled : Settled suspendedTenYears := sorry

/-- `release`, `reversal_two_answers`. -/
def listedOffenseAfterReversal : OpenQuestion where
  sections := [(.CR, "44.04"), (.CR, "42A.054")]
  question := "After a Court of Appeals reverses a conviction of an offense listed in art. \
    42A.054(a), does art. 44.04(h) entitle the defendant to bail despite art. 44.04(b)?"
  assumed := "Yes: (h) governs after a reversal, and (b) then orders no custody (`release`, \
    `s4404bDuties`)."

theorem listedOffenseAfterReversal_settled : Settled listedOffenseAfterReversal := sorry

/-- `s4404d`. -/
def trialCourtAmountAfterReversal : OpenQuestion where
  sections := [(.CR, "44.04")]
  question := "After a reversal, art. 44.04(h) has the Court of Appeals or Court of Criminal \
    Appeals determine the amount of bail. May the trial court still change it under (d)?"
  assumed := "No: (h) names the court that determines it (`s4404d`)."

theorem trialCourtAmountAfterReversal_settled : Settled trialCourtAmountAfterReversal := sorry

/-- `mayImposeConditions`. -/
def misdemeanorAppealConditions : OpenQuestion where
  sections := [(.CR, "44.04")]
  question := "Art. 44.04(c), on felonies, lets the court impose reasonable conditions on bail \
    pending finality of \"his conviction\". May conditions be put on a misdemeanor appeal bond \
    under it?"
  assumed := "No: the sentence is part of the felony subsection (`mayImposeConditions`)."

theorem misdemeanorAppealConditions_settled : Settled misdemeanorAppealConditions := sorry

/-- `Grounds.shows`, `s1403a1`. -/
def reasonablyShowStandard : OpenQuestion where
  sections := [(.CR, "14.03")]
  question := "How strongly must the circumstances \"reasonably show\" guilt or a threatened \
    offense for an arrest in a suspicious place under art. 14.03(a)(1)?"
  assumed := "To the standard of probable cause (`Grounds.shows`)."

def reasonablyShowStandard_ruling : Ruling reasonablyShowStandard where
  citation := "Muniz v. State, 851 S.W.2d 238, 250 (Tex. Crim. App. 1993)"
  opinion := 1471480
  court := .highest
  words := "We interpret this statute as \"the functional equivalent of probable cause.\""
  holding := "Art. 14.03(a)(1) asks for the functional equivalent of probable cause."
  changed := false
  currency := "(a)(1) has since added violations of Penal Code chapter 42 and § 49.02 to what may \
    be shown; the words \"under circumstances which reasonably show\" are unchanged."

/-- `s1403a`, `s1403b`. -/
def subsectionAOutsideJurisdiction : OpenQuestion where
  sections := [(.CR, "14.03")]
  question := "Art. 14.03(a) and (b) say \"any peace officer\" and \"a peace officer\". Do they \
    authorize or require an arrest by an officer outside his jurisdiction?"
  assumed := "No: outside it, (d) and (g) are the authority under the article (`s1403a`, `s1403b`)."

theorem subsectionAOutsideJurisdiction_settled : Settled subsectionAOutsideJurisdiction := sorry

/-- `requiredDuty`, `s1403e`. -/
def agencyDutyUnderE : OpenQuestion where
  sections := [(.CR, "14.03")]
  question := "Art. 14.03(d) and (g)(3) require 'the law enforcement agency' to take custody. Is an \
    officer of that agency who does so 'performing a duty required by this article' under (e)?"
  assumed := "Yes (`requiredDuty`)."

theorem agencyDutyUnderE_settled : Settled agencyDutyUnderE := sorry

/-- `s1801b1Duties`. -/
def additionalTestimonyReach : OpenQuestion where
  sections := [(.CR, "18.01")]
  question := "Do the recording duties of art. 18.01(b-1)(2)(A)-(D) apply only when the \
    affidavit was submitted electronically, or whenever additional testimony or exhibits are \
    considered under (b-1)?"
  assumed := "Whenever they are considered (`s1801b1Duties`)."

theorem additionalTestimonyReach_settled : Settled additionalTestimonyReach := sorry

/-- `mayIssueEvidentiary`. -/
def subsequentMeansPriorEvidentiary : OpenQuestion where
  sections := [(.CR, "18.01")]
  question := "Is a warrant under art. 18.02(a)(10) a \"subsequent search warrant\" when the \
    earlier search was under other subdivisions only?"
  assumed := "No: only a prior search under (a)(10) makes it one (`mayIssueEvidentiary`)."

def subsequentMeansPriorEvidentiary_ruling : Ruling subsequentMeansPriorEvidentiary where
  citation := "Graves v. State, No. 06-09-00063-CR (Tex. App.—Texarkana Feb. 24, 2010)"
  opinion := 3100578
  court := .appeals
  words := "even if we assume, without deciding, that the second warrant was evidentiary, it \
    would have been the first warrant under subsection (10), which the magistrate judge would be \
    authorized to issue pursuant to Article 18.01, subsection (i)."
  holding := "A first (a)(10) warrant is not a subsequent one although an earlier warrant under \
    other subdivisions searched first."
  changed := false
  currency := "Art. 18.01(i) has since been reworded (it now asks for a courtroom in the county); \
    the sentence excluding subsequent warrants, and (d)'s \"prior search under Article \
    18.02(a)(10)\", are to the same effect."

/-- `mayIssueEvidentiary`, `court_of_appeals_two_lists`. -/
def courtOfAppealsSubsequent : OpenQuestion where
  sections := [(.CR, "18.01")]
  question := "May a justice of a court of appeals, whom art. 18.01(c) omits, issue a subsequent \
    warrant under art. 18.02(a)(10), as (d) says?"
  assumed := "Yes: (c) excepts (d), and (d)'s list governs a subsequent warrant."

theorem courtOfAppealsSubsequent_settled : Settled courtOfAppealsSubsequent := sorry

/-- `mayIssueEvidentiary`, `subsequent_blood_two_answers`. -/
def subsequentBloodWarrant : OpenQuestion where
  sections := [(.CR, "18.01")]
  question := "May a magistrate who is a lawyer but not among art. 18.01(d)'s judges issue a \
    subsequent blood warrant under (j)?"
  assumed := "Yes: (i) excludes subsequent warrants in words, and (j) does not."

theorem subsequentBloodWarrant_settled : Settled subsequentBloodWarrant := sorry

/-- `s1801d`. -/
def unlistedCategories : OpenQuestion where
  sections := [(.CR, "18.01"), (.CR, "18.02")]
  question := "Art. 18.01(d)'s list of what may be seized omits art. 18.02(a)(11), (13) and (14). \
    May persons, electronic customer data or telephones be seized under warrants for them?"
  assumed := "Art. 18.01(d), read as written, names none of them (`s1801d`)."

theorem unlistedCategories_settled : Settled unlistedCategories := sorry

end CaseLaw

end TxLaw.Rules.CR.BailArrestAndSearchWarrants
