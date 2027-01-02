import TxLaw.Rules.Core
import TxLaw.Rules.CP.CivilLimitations
import TxLaw.Rules.CP.LongArmSanctionsAndTurnover
import TxLaw.Rules.CP.LimitationsLibelAndDiscretionaryImmunity

/-!
# Civil Practice and Remedies Code §§ 9.012, 16.009, 16.034, 17.044, 35.003,
37.010, 51.017, 71.021, 73.002

Sanctions for signed pleadings under chapter 9, the repose period for
construction, fees in an adverse possession suit, substituted service on the
secretary of state, filing a foreign judgment, review of a declaratory judgment,
service of a notice of appeal on the court reporter, survival of a personal
injury action, and privileged publications. Written from the official text,
current through 2025. The nine sections are independent of one another.

**Modelled.**
* § 9.012(a)–(h), with the standards of § 9.011, "groundless" (§ 9.001(3)),
  the scope of the chapter (§§ 9.002, 9.004) and § 9.014.
* § 16.009(a)–(f), and the texts the 2021 and 2023 amendments replaced, chosen
  by when the work commenced and when its contract was made.
* § 16.034(a)–(c), and (a) as it read for a suit filed before September 1, 2009.
* § 17.044(a)–(d), using "nonresident" (§ 17.041) and "does business"
  (§ 17.042) from `LongArmSanctionsAndTurnover`.
* § 35.003(a)–(c), with the definition of § 35.001.
* § 37.010; § 51.017(a), and (b) until its repeal on December 4, 2025.
* § 71.021(a)–(c).
* § 73.002(a)–(b), with what is libel from § 73.001 in
  `LimitationsLibelAndDiscretionaryImmunity`.

**Not modelled.**
* Chapter 9's report to a grievance committee (§ 9.013), the text of § 9.012
  before the 1999 amendment, and whether § 10.004 or Rule 13 applies to a
  proceeding (a finding). Chapter 10 is in `LongArmSanctionsAndTurnover`.
* § 16.008 (architects and engineers). Which other limitations period applies
  to a construction claim (§ 16.009(f); an input), when a cause accrues, who is
  a "contractor" (Prop. Code § 27.001) and what an "improvement" is.
* Suspension of a period on death (§ 16.062, in `CivilLimitations`), which is
  not applied here to § 16.009 or to a survival action.
* Service on the person in charge of a business (§ 17.043), the mailing of
  process (§ 17.045) and due process.
* The affidavit and notice of filing (§ 35.004), stays (§ 35.006), fees,
  the separate action of § 35.008 and limitations on a foreign judgment
  (§ 16.066).
* Rule 25.1 of the Rules of Appellate Procedure (a finding), and the general
  law of which orders may be appealed (§§ 51.012, 51.014), taken as inputs.
* The other defenses to libel (§§ 73.004–73.006), the constitutional ones, and
  the common law privilege.

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.PleadingsLimitationsAndForeignActions

open TxLaw.Rules
open TxLaw.Rules.CP.CivilLimitations (s072)
open TxLaw.Rules.CP.LongArmSanctionsAndTurnover (Defendant Conduct isNonresident doesBusiness)
open TxLaw.Rules.CP.LimitationsLibelAndDiscretionaryImmunity (Publication s73001)

/-! ## 1. § 9.012: sanctions for a pleading signed in violation of § 9.011 -/

/-- What the claimant seeks in the action. § 9.002(a). -/
inductive Relief where
  /-- (1): "damages for personal injury, property damage, or death". -/
  | injuryPropertyOrDeath
  /-- (2): other damages "resulting from any tortious conduct". -/
  | otherTortDamages
  | otherDamages
  | noDamages
  deriving DecidableEq, Repr

structure Action where
  relief : Relief
  /-- § 9.004: the Deceptive Trade Practices-Consumer Protection Act. -/
  underDtpa : Bool := false
  /-- § 9.004: "Chapter 21, Insurance Code". -/
  underInsuranceCh21 : Bool := false
  deriving DecidableEq, Repr

/-- §§ 9.002(a), 9.004: the actions chapter 9 reaches. -/
def chapter9Applies (a : Action) : Bool :=
  (a.relief == .injuryPropertyOrDeath || a.relief == .otherTortDamages) &&
    !a.underDtpa && !a.underInsuranceCh21

/-- (h): "This section does not apply to any proceeding to which Section 10.004
or Rule 13, Texas Rules of Civil Procedure, applies." -/
def s9012h (a : Action) (s10004Applies rule13Applies : Bool) : Bool :=
  chapter9Applies a && !s10004Applies && !rule13Applies

#guard s9012h { relief := .injuryPropertyOrDeath } false false
#guard !s9012h { relief := .injuryPropertyOrDeath } true false
#guard !s9012h { relief := .injuryPropertyOrDeath } false true
#guard !s9012h { relief := .otherDamages } false false
#guard !s9012h { relief := .otherTortDamages, underDtpa := true } false false

/-- A signed pleading. "'Pleading' includes a motion." § 9.001(4). -/
structure Pleading where
  /-- § 9.001(3)(A): "no basis in fact". -/
  noBasisInFact : Bool := false
  /-- § 9.001(3)(B): "not warranted by existing law or a good faith argument for
  the extension, modification, or reversal of existing law". -/
  notWarranted : Bool := false
  /-- § 9.011(1): "brought in bad faith". -/
  badFaith : Bool := false
  /-- § 9.011(2): "brought for the purpose of harassment". -/
  harassment : Bool := false
  /-- § 9.011(3): "interposed for any improper purpose, such as to cause
  unnecessary delay or needless increase in the cost of litigation". -/
  improperPurpose : Bool := false
  /-- The signatory believed, "to the signatory's best knowledge, information,
  and belief, formed after reasonable inquiry", that it was none of these. -/
  believedSoundAfterInquiry : Bool := false
  /-- § 9.014(a): a general denial. -/
  generalDenial : Bool := false
  /-- § 9.014(b): the complaint is only of "the amount requested for damages". -/
  onlyAmountRequested : Bool := false
  deriving DecidableEq, Repr

/-- § 9.001(3): "Groundless" means (A) or (B). -/
def groundless (p : Pleading) : Bool := p.noBasisInFact || p.notWarranted

/-- § 9.011(1)–(3), with § 9.014: each standard needs a groundless pleading and
one of the three purposes.
**A choice:** since the signature certifies only the signatory's knowledge and
belief after reasonable inquiry, a signatory who so believed has not violated
the standard (`CaseLaw.certificateKnowledge`). -/
def violates9011 (p : Pleading) : Bool :=
  !p.generalDenial && !p.onlyAmountRequested && !p.believedSoundAfterInquiry &&
    groundless p && (p.badFaith || p.harassment || p.improperPurpose)

#guard violates9011 { noBasisInFact := true, badFaith := true }
#guard violates9011 { notWarranted := true, improperPurpose := true }
#guard !violates9011 { noBasisInFact := true }
#guard !violates9011 { harassment := true }
#guard !violates9011 { noBasisInFact := true, badFaith := true, generalDenial := true }
#guard !violates9011 { noBasisInFact := true, badFaith := true, onlyAmountRequested := true }

/-- Whether the court determines the question. (a). -/
inductive Duty where
  | mayNot | may | must
  deriving DecidableEq, Repr

/-- (a): "At the trial of the action or at any hearing inquiring into the facts
and law of the action, after reasonable notice to the parties, the court may on
its own motion, or shall on the motion of any party". -/
def s9012a (atTrialOrHearing reasonableNotice partyMoved : Bool) : Duty :=
  if atTrialOrHearing && reasonableNotice then (if partyMoved then .must else .may) else .mayNot

#guard s9012a true true true == .must && s9012a true true false == .may
#guard s9012a true false true == .mayNot && s9012a false true true == .mayNot

/-- (b)(1)–(4): what the court "shall take into account". -/
inductive Factor where
  | multiplicityOfParties | complexity | timeToInvestigate | affidavitsAndOtherMatter
  deriving DecidableEq, Repr

/-- (b): all four are taken into account. -/
def s9012b (considered : List Factor) : Bool :=
  [Factor.multiplicityOfParties, .complexity, .timeToInvestigate,
    .affidavitsAndOtherMatter].all considered.contains

#guard s9012b [.complexity, .multiplicityOfParties, .affidavitsAndOtherMatter, .timeToInvestigate]
#guard !s9012b [.complexity, .multiplicityOfParties, .timeToInvestigate]

/-- (c): "not earlier than 90 days after the date of the determination, at the
trial or hearing or at a separate hearing following reasonable notice to the
offending party". The first day on which a sanction may be imposed. -/
def earliestSanctionDay (determined : Day) : Day := determined.plus 90

/-- Where the sanction is imposed. (c). -/
inductive Setting where
  | trialOrHearing
  /-- "a separate hearing", with whether the offending party had reasonable
  notice. -/
  | separateHearing (reasonableNotice : Bool)
  deriving DecidableEq, Repr

/-- **A choice:** "following reasonable notice to the offending party" goes with
the separate hearing it follows, not with the trial or hearing
(`CaseLaw.noticeAtTrial`). -/
def Setting.open : Setting → Bool
  | .trialOrHearing => true
  | .separateHearing n => n

/-- (c): may a sanction be imposed on `day`? -/
def s9012cTime (determined day : Day) (setting : Setting) : Bool :=
  decide (earliestSanctionDay determined ≤ day) && setting.open

#guard !s9012cTime (date 2026 1 5) (date 2026 4 4) .trialOrHearing   -- the 89th day
#guard s9012cTime (date 2026 1 5) (date 2026 4 5) .trialOrHearing    -- the 90th day
#guard s9012cTime (date 2026 1 5) (date 2026 4 5) (.separateHearing true)
#guard !s9012cTime (date 2026 1 5) (date 2026 4 5) (.separateHearing false)

/-- On whom the sanction may fall. -/
inductive Person where
  | signatory | representedParty | otherPerson
  deriving DecidableEq, Repr

/-- (c): "on the signatory, a represented party, or both." -/
def s9012cWho (x : Person) : Bool := x != .otherPerson

#guard s9012cWho .signatory && s9012cWho .representedParty && !s9012cWho .otherPerson

/-- What the offending party does about the pleading. (d). -/
inductive Step where
  | withdraws
  /-- "amends the pleading to the satisfaction of the court", or not. -/
  | amends (toSatisfaction : Bool)
  /-- "moves for dismissal of the pleading or the offending portion". -/
  | movesToDismiss
  deriving DecidableEq, Repr

def Step.cures : Step → Bool
  | .withdraws | .movesToDismiss => true
  | .amends s => s

/-- (d): "before the 90th day after the court makes a determination under
Subsection (a)". The 89th day, extended past a Saturday, Sunday or holiday.
**A choice:** Gov't Code § 311.014(b) ("the last day of any period") reaches
this window (`CaseLaw.cureWindowWeekend`). -/
def lastCureDay (holiday : Holidays) (determined : Day) : Day :=
  (determined.plus 89).rollPast (fun d => isWeekend d || holiday d)

/-- (d): did a qualifying step come in time? A step before the determination
also counts. -/
def s9012d (holiday : Holidays) (determined : Day) (steps : List (Step × Day)) : Bool :=
  steps.any fun s => s.1.cures && decide (s.2 ≤ lastCureDay holiday determined)

#guard s9012d noHolidays (date 2026 1 5) [(.withdraws, date 2026 4 3)]
#guard !s9012d noHolidays (date 2026 1 5) [(.amends false, date 2026 2 1)]
-- The 89th day after 5 January 2026 is Saturday 4 April: Monday the 6th still counts.
#guard s9012d noHolidays (date 2026 1 5) [(.movesToDismiss, date 2026 4 6)]
#guard !s9012d noHolidays (date 2026 1 5) [(.movesToDismiss, date 2026 4 7)]

/-- (e)(1)–(3). (3) is the reasonable expenses incurred because of the filing,
"including costs, reasonable attorney's fees, witness fees, fees of experts, and
deposition expenses". -/
inductive Sanction where
  | strikePleading | dismissParty | payExpenses
  deriving DecidableEq, Repr

/-- (d) and (f): which sanctions of (e) remain open. `cured` is `s9012d`;
`opposerSanctioned` is (f): "the court has, with respect to the same subject
matter, imposed sanctions on the party who stands in opposition to the offending
pleading under the Texas Rules of Civil Procedure." Both limit only an order to
pay expenses. -/
def s9012e (s : Sanction) (cured opposerSanctioned : Bool) : Bool :=
  match s with
  | .payExpenses => !cured && !opposerSanctioned
  | _ => true

/-- (c)–(f) and (h) together: may this sanction be imposed on `day`? `applies`
is `s9012h`. -/
def mayImpose (applies : Bool) (p : Pleading) (holiday : Holidays) (determined day : Day)
    (setting : Setting) (steps : List (Step × Day)) (opposerSanctioned : Bool) (s : Sanction) :
    Bool :=
  applies && violates9011 p && s9012cTime determined day setting &&
    s9012e s (s9012d holiday determined steps) opposerSanctioned

def badPleading : Pleading := { noBasisInFact := true, harassment := true }

#guard mayImpose true badPleading noHolidays (date 2026 1 5) (date 2026 5 1)
  .trialOrHearing [] false .payExpenses
#guard !mayImpose true badPleading noHolidays (date 2026 1 5) (date 2026 5 1) .trialOrHearing
  [(.withdraws, date 2026 3 1)] false .payExpenses
#guard mayImpose true badPleading noHolidays (date 2026 1 5) (date 2026 5 1) .trialOrHearing
  [(.withdraws, date 2026 3 1)] false .strikePleading
#guard !mayImpose true badPleading noHolidays (date 2026 1 5) (date 2026 5 1)
  .trialOrHearing [] true .payExpenses
#guard !mayImpose false badPleading noHolidays (date 2026 1 5) (date 2026 5 1)
  .trialOrHearing [] false .strikePleading

/-- The uses a determination might be put to. (g). -/
inductive Use where
  | underChapter9 | otherLiability | otherSanction | grievance
  deriving DecidableEq, Repr

/-- (g): "solely for purposes of this chapter and shall not be the basis of any
liability, sanction, or grievance other than as expressly provided in this
chapter." -/
def s9012g (u : Use) (expresslyProvided : Bool) : Bool := u == .underChapter9 || expresslyProvided

#guard s9012g .underChapter9 false && s9012g .grievance true && !s9012g .grievance false
#guard !s9012g .otherLiability false

/-- **A cure never takes away every sanction**: the pleading may still be struck
and the party dismissed, so the duty of (c) can always be met. -/
theorem some_sanction_open (cured opposer : Bool) :
    s9012e .strikePleading cured opposer = true ∧ s9012e .dismissParty cured opposer = true :=
  ⟨rfl, rfl⟩

/-- **The cure window closes before the first day for a sanction** whenever the
89th day is a business day. -/
theorem cure_before_sanction (holiday : Holidays) (det day : Day) (n : Setting)
    (hb : (isWeekend (det.plus 89) || holiday (det.plus 89)) = false)
    (h : s9012cTime det day n = true) : lastCureDay holiday det < day := by
  have e : lastCureDay holiday det = det.plus 89 := by
    simp only [lastCureDay, LawCore.Day.rollPast, hb, Bool.false_eq_true, ↓reduceIte]
  simp only [s9012cTime, Bool.and_eq_true, decide_eq_true_eq] at h
  have h1 : det.n + 90 ≤ day.n := h.1
  rw [e]
  show det.n + 89 < day.n
  omega

/-! ## 2. § 16.009: persons furnishing construction or repair of improvements -/

/-- (b)(1)–(5), and other suits. -/
inductive SuitFor where
  | propertyLoss | personalInjury | wrongfulDeath | contribution | indemnity | otherSuit
  deriving DecidableEq, Repr

/-- "arising out of a defective or unsafe condition of the real property or a
deficiency in the construction or repair of the improvement" -/
inductive ArisesFrom where
  | defectiveOrUnsafeCondition | deficiencyInWork | neither
  deriving DecidableEq, Repr

/-- (a-1)(1)–(3), and any other project. -/
inductive Project where
  | txdotContract | highwayOrTransitFunds | civilWorks | otherProject
  deriving DecidableEq, Repr

/-- (a-2): "a new residence, ... an alteration of or repair or addition to an
existing residence, or ... an appurtenance to a residence". -/
inductive ResidenceWork where
  | newResidence | existingResidence | appurtenance
  deriving DecidableEq, Repr

inductive DwellingKind where
  | detachedOneOrTwoFamily | townhouse | accessoryStructure | otherStructure
  deriving DecidableEq, Repr

structure Dwelling where
  kind : DwellingKind
  /-- "stories above grade plane in height" -/
  stories : Nat := 1
  separateEgress : Bool := true
  deriving DecidableEq, Repr

/-- (a-4)(2): "a detached one-family or two-family dwelling or a townhouse not
more than three stories above grade plane in height with a separate means of
egress or an accessory structure not more than three stories above grade plane
in height."
**A choice:** the height and egress words after "townhouse" do not reach the
detached dwelling, as Prop. Code § 27.001(6) punctuates the same words
(`CaseLaw.detachedDwellingHeight`). -/
def isResidence (d : Dwelling) : Bool :=
  match d.kind with
  | .detachedOneOrTwoFamily => true
  | .townhouse => d.stories ≤ 3 && d.separateEgress
  | .accessoryStructure => d.stories ≤ 3
  | .otherStructure => false

#guard isResidence { kind := .detachedOneOrTwoFamily, stories := 4 }
#guard isResidence { kind := .townhouse, stories := 3 }
#guard !isResidence { kind := .townhouse, stories := 4 }
#guard !isResidence { kind := .townhouse, separateEgress := false }
#guard !isResidence { kind := .accessoryStructure, stories := 4 }

/-- A warranty, with the period it gives for each part, in months. -/
structure Warranty where
  written : Bool := true
  workmanshipAndMaterials : Nat
  deliverySystems : Nat
  majorStructural : Nat
  deriving DecidableEq, Repr

/-- (a-3): "a written warranty must provide a minimum period of: (1) one year
... (2) two years ... and (3) six years". -/
def s16009a3 (w : Warranty) : Bool :=
  w.written && 12 ≤ w.workmanshipAndMaterials && 24 ≤ w.deliverySystems &&
    72 ≤ w.majorStructural

#guard s16009a3 { workmanshipAndMaterials := 12, deliverySystems := 24, majorStructural := 72 }
#guard !s16009a3 { workmanshipAndMaterials := 12, deliverySystems := 24, majorStructural := 71 }
#guard !s16009a3 { workmanshipAndMaterials := 11, deliverySystems := 24, majorStructural := 120 }
#guard !s16009a3 { written := false, workmanshipAndMaterials := 12, deliverySystems := 24,
                   majorStructural := 72 }

structure Construction where
  suit : SuitFor
  /-- The defendant is "a person who constructs or repairs an improvement to
  real property". -/
  againstConstructor : Bool := true
  arises : ArisesFrom := .deficiencyInWork
  governmentalEntity : Bool := false
  project : Project := .otherProject
  /-- The claim arises out of residential work, and on what structure. -/
  residential : Option (ResidenceWork × Dwelling) := none
  /-- "Contractor" as Prop. Code § 27.001 defines it, (a-4)(1). -/
  defendantIsContractor : Bool := false
  /-- The warranty the defendant "has provided ... for the residence". -/
  warranty : Option Warranty := none
  /-- When the work commenced: the "construction or repair" for the 2021 act,
  the "design, construction, or repair" for the 2023 act. -/
  commenced : Day
  /-- When the contract it was done under was made, if there was one. -/
  contracted : Option Day := none
  substantialCompletion : Day
  /-- (d), (e)(2): when "the damage, injury, or death occurs". -/
  harm : Option Day := none
  /-- (d): when the cause of action accrues. -/
  accrued : Option Day := none
  /-- (c): when a written claim was presented to the person who did the work. -/
  claimPresented : Option Day := none
  /-- (e)(1): the action is on a warranty, guaranty or other contract "that
  expressly provides for a longer effective period". -/
  onLongerContract : Bool := false
  /-- (e)(2): the defendant was "in actual possession or control of the real
  property at the time that the damage, injury, or death occurs". -/
  defendantInControl : Bool := false
  /-- (e)(3): "based on wilful misconduct or fraudulent concealment in connection
  with the performance of the construction or repair". -/
  wilfulOrConcealment : Bool := false
  deriving DecidableEq, Repr

/-- The text that governs. -/
inductive Edition where
  /-- One period of ten years. -/
  | before2021
  /-- H.B. 3069, effective June 14, 2021: adds (a-1). -/
  | from2021
  /-- H.B. 2024, effective June 9, 2023: adds (a-2)–(a-4). -/
  | from2023
  deriving DecidableEq, Repr

/-- Both amending acts, §§ 4 and 2: the amendment applies to work that
"commences on or after the effective date of this Act", but not to such work
"under a contract entered into before that date". -/
def reaches (effective : Day) (c : Construction) : Bool :=
  decide (effective ≤ c.commenced) && !c.contracted.any (fun k => decide (k < effective))

def editionFor (c : Construction) : Edition :=
  if reaches (date 2023 6 9) c then .from2023
  else if reaches (date 2021 6 14) c then .from2021
  else .before2021

def work (commenced : Day) (contracted : Option Day := none) : Construction :=
  { suit := .propertyLoss, commenced, contracted, substantialCompletion := date 2024 1 16 }

#guard editionFor (work (date 2021 6 13)) == .before2021
#guard editionFor (work (date 2021 6 14)) == .from2021
#guard editionFor (work (date 2023 6 8)) == .from2021
#guard editionFor (work (date 2023 6 9)) == .from2023
#guard editionFor (work (date 2023 7 1) (some (date 2022 1 1))) == .from2021
#guard editionFor (work (date 2023 7 1) (some (date 2020 1 1))) == .before2021

/-- (a-1): the eight-year rule reaches a governmental entity, except on a claim
arising out of (1)–(3). -/
def s16009a1 (c : Construction) : Bool := c.governmentalEntity && c.project == .otherProject

/-- (a-2): a claim arising out of work on a residence. -/
def s16009a2 (c : Construction) : Bool := c.residential.any (fun r => isResidence r.2)

/-- (a-2), second sentence: a contractor with a warranty complying with (a-3). -/
def sixYearWarranty (c : Construction) : Bool :=
  c.defendantIsContractor && c.warranty.any s16009a3

/-- (a), (a-1), (a-2): the years after substantial completion.
**A choice:** a governmental entity's claim about a residence is within both
(a-1) and (a-2), each a "must bring suit ... not later than", so both are met
and the shorter period governs (`CaseLaw.governmentResidence`). -/
def periodYears (e : Edition) (c : Construction) : Nat :=
  match e with
  | .before2021 => 10
  | .from2021 => if s16009a1 c then 8 else 10
  | .from2023 =>
    let residence := if s16009a2 c && sixYearWarranty c then 6 else 10
    if s16009a1 c then min 8 residence else residence

/-- (c)(1)–(2): the years a written claim adds: one "for a claim to which
Subsection (a-1) or (a-2) applies", otherwise two. -/
def extensionYears (e : Edition) (c : Construction) : Nat :=
  match e with
  | .before2021 => 2
  | .from2021 => if s16009a1 c then 1 else 2
  | .from2023 => if s16009a1 c || s16009a2 c then 1 else 2

/-- The last day under (a), (a-1) or (a-2) alone. -/
def baseLastDay (c : Construction) : Day :=
  plusYears c.substantialCompletion (periodYears (editionFor c) c)

/-- (c): "If the claimant presents a written claim for damages, contribution, or
indemnity to the person performing or furnishing the construction or repair work
during the applicable limitations period, the period is extended for: (1) two
years from the date the claim is presented" (one under (2)).
**A choice:** the extension runs from the presentation and never shortens the
period; it is not added to the end of the period
(`CaseLaw.extensionMeasure`). -/
def s16009c (c : Construction) : Day :=
  match c.claimPresented with
  | some p =>
    if p ≤ baseLastDay c then
      (baseLastDay c).later (plusYears p (extensionYears (editionFor c) c))
    else baseLastDay c
  | none => baseLastDay c

/-- (d): the harm "occurs during the last year of the applicable limitations
period": after the anniversary one year before its end, and not after its end.
Before 2021 this read "during the 10th year".
**A choice:** the period meant is the one of (a), (a-1) or (a-2), not as (c)
extends it (`CaseLaw.lastYearOfExtended`). -/
def inLastYear (c : Construction) (harm : Day) : Bool :=
  decide (plusYears c.substantialCompletion (periodYears (editionFor c) c - 1) < harm) &&
    decide (harm ≤ baseLastDay c)

/-- (d): "the claimant may bring suit not later than two years after the day the
cause of action accrues." It only adds time. -/
def s16009d (c : Construction) : Day :=
  match c.harm, c.accrued with
  | some h, some a => if inLastYear c h then (s16009c c).later (plusYears a 2) else s16009c c
  | _, _ => s16009c c

/-- The last day to bring suit under § 16.009: (c) and (d), extended past a
weekend or holiday.
**A choice:** this repose period is a "limitations period" for § 16.072
(`CaseLaw.reposeWeekend`). -/
def lastDayToSue (c : Construction) (holiday : Holidays := noHolidays)
    (closed : Holidays := holiday) : Day :=
  s072 holiday closed (s16009d c)

/-- (a) and (b): the suits the section reaches. -/
def s16009scope (c : Construction) : Bool :=
  c.suit != .otherSuit && c.againstConstructor && c.arises != .neither

/-- (e): "This section does not bar an action" (1), (2) or (3). -/
def s16009e (c : Construction) : Bool :=
  c.onLongerContract || c.defendantInControl || c.wilfulOrConcealment

/-- Does § 16.009 bar a suit filed on `filed`? -/
def bars (c : Construction) (filed : Day) (holiday : Holidays := noHolidays)
    (closed : Holidays := holiday) : Bool :=
  s16009scope c && !s16009e c && decide (lastDayToSue c holiday closed < filed)

/-- (f): "This section does not extend or affect a period prescribed for
bringing an action under any other law of this state." A suit must be in time
under the other law (`otherTimely`) and not barred here, with the same
holidays `bars` takes. -/
def s16009f (c : Construction) (filed : Day) (otherTimely : Bool)
    (holiday : Holidays := noHolidays) (closed : Holidays := holiday) : Bool :=
  otherTimely && !bars c filed holiday closed

/-- Work of 2023 on a house, completed 16 January 2024. -/
def house : Construction :=
  { work (date 2023 7 1) with
    residential := some (.newResidence, { kind := .detachedOneOrTwoFamily }) }

def warranted : Construction :=
  { house with
    defendantIsContractor := true,
    warranty := some { workmanshipAndMaterials := 12, deliverySystems := 24,
                       majorStructural := 72 } }

#guard periodYears (editionFor house) house == 10
#guard periodYears (editionFor warranted) warranted == 6
#guard extensionYears (editionFor house) house == 1
#guard extensionYears (editionFor (work (date 2023 7 1))) (work (date 2023 7 1)) == 2
#guard periodYears .from2023 { house with governmentalEntity := true } == 8
#guard periodYears .from2023 { warranted with governmentalEntity := true } == 6
#guard periodYears .from2021 { house with governmentalEntity := true, project := .civilWorks } == 10
#guard periodYears .from2021 warranted == 10
-- The 6th and 10th anniversaries are 16 January 2030 (Wednesday) and 2034 (Monday).
#guard !bars warranted (date 2030 1 16) && bars warranted (date 2030 1 17)
#guard !bars house (date 2034 1 16) && bars house (date 2034 1 17)
-- A claim presented in year 2 does not shorten the period; one in year 6 runs one year.
#guard lastDayToSue { warranted with claimPresented := some (date 2026 3 2) }
  == date 2030 1 16
#guard lastDayToSue { warranted with claimPresented := some (date 2029 6 4) }
  == date 2030 6 4
#guard lastDayToSue { warranted with claimPresented := some (date 2030 2 1) }
  == date 2030 1 16
-- Harm in the last year: two years from accrual. Harm on the 5th anniversary: not.
#guard lastDayToSue
    { warranted with harm := some (date 2029 12 3), accrued := some (date 2029 12 3) }
  == date 2031 12 3
#guard lastDayToSue
    { warranted with harm := some (date 2029 1 16), accrued := some (date 2029 1 16) }
  == date 2030 1 16
#guard !bars { house with wilfulOrConcealment := true } (date 2050 1 1)
#guard !bars { house with defendantInControl := true } (date 2050 1 1)
#guard !bars { house with onLongerContract := true } (date 2050 1 1)
#guard !bars { house with suit := .otherSuit } (date 2050 1 1)
#guard !bars { house with arises := .neither } (date 2050 1 1)
#guard !s16009f house (date 2025 3 3) false && s16009f house (date 2025 3 3) true
-- With Monday 16 January 2034 a holiday, a suit on the 17th is not barred.
#guard s16009f house (date 2034 1 17) true (fun d => d.n == (date 2034 1 16).n)
  && !s16009f house (date 2034 1 17) true

private theorem le_s072 (holiday closed : Holidays) (d : Day) : d ≤ s072 holiday closed d := by
  unfold s072
  split
  · exact Nat.le_trans (Nat.le_succ d.n) (LawCore.Day.le_rollPast _ (d.plus 1) _)
  · exact Nat.le_refl _

private theorem le_later_left (a b : Day) : a ≤ a.later b := LawCore.Day.le_later a b

/-- **Neither a written claim nor late harm ever shortens the period.** -/
theorem never_shortened (c : Construction) (holiday closed : Holidays) :
    baseLastDay c ≤ lastDayToSue c holiday closed := by
  have h1 : baseLastDay c ≤ s16009c c := by
    unfold s16009c
    split
    · split
      · exact le_later_left _ _
      · exact Nat.le_refl _
    · exact Nat.le_refl _
  have h2 : s16009c c ≤ s16009d c := by
    unfold s16009d
    split
    · split
      · exact le_later_left _ _
      · exact Nat.le_refl _
    · exact Nat.le_refl _
  exact Nat.le_trans h1 (Nat.le_trans h2 (le_s072 _ _ _))

/-- **A suit within the basic period is never barred.** -/
theorem in_period_not_barred (c : Construction) (filed : Day) (h : filed ≤ baseLastDay c) :
    bars c filed = false := by
  have := Nat.le_trans h (never_shortened c noHolidays noHolidays)
  have hn : ¬ lastDayToSue c < filed := Nat.not_lt.mpr this
  simp [bars, hn]

/-- **The three exceptions of (e) defeat the bar however late the suit.** -/
theorem excepted_not_barred (c : Construction) (filed : Day) (h : s16009e c = true) :
    bars c filed = false := by simp [bars, h]

/-- **The (a-2) six-year rule never gives a longer period** than the same facts
with a defendant who is not a contractor. A written warranty can still lengthen
the time to sue, under (e)(1) (`excepted_not_barred`). -/
theorem six_year_rule_never_lengthens (e : Edition) (c : Construction) :
    periodYears e c ≤ periodYears e { c with defendantIsContractor := false } := by
  cases e
  · exact Nat.le_refl _
  · exact Nat.le_refl _
  · have h : sixYearWarranty { c with defendantIsContractor := false } = false := rfl
    have h1 : s16009a1 { c with defendantIsContractor := false } = s16009a1 c := rfl
    simp only [periodYears, h, h1, Bool.and_false, Bool.false_eq_true, ↓reduceIte]
    cases s16009a1 c <;> cases (s16009a2 c && sixYearWarranty c) <;> decide

/-! ## 3. § 16.034: attorney's fees in adverse possession -/

inductive MailKind where
  | registered | certified | otherDelivery
  deriving DecidableEq, Repr

/-- A written demand "for that person to vacate the premises". -/
structure Demand where
  toVacate : Bool := true
  mail : MailKind := .certified
  /-- The day it was given by mail.
  **A choice:** the day it was mailed (`CaseLaw.demandGiven`). -/
  given : Day
  /-- (c): "that if the person unlawfully in possession does not vacate the
  premises within 10 days and a claim is filed by the person seeking possession" -/
  statesTenDaysAndClaim : Bool := true
  /-- (c): "the court may enter a judgment against the person unlawfully in
  possession for costs and attorney's fees" -/
  statesJudgmentForCostsAndFees : Bool := true
  /-- (c): "in an amount determined by the court to be reasonable" -/
  statesReasonableAmount : Bool := true
  deriving DecidableEq, Repr

structure PossessionSuit where
  /-- (a): "a suit for the possession of real property between a person claiming
  under record title to the property and one claiming by adverse possession" -/
  recordAgainstAdverse : Bool := true
  /-- (a): "the prevailing party recovers possession of the property from a
  person unlawfully in actual possession" -/
  recoversFromUnlawful : Bool := true
  /-- (a)(1): that person "made a claim of adverse possession". -/
  loserClaimedAdversely : Bool := true
  /-- (a)(1): the court finds the claim "groundless" -/
  foundGroundless : Bool := false
  /-- (a)(1): "and made in bad faith" -/
  foundBadFaith : Bool := false
  suitFiled : Day
  /-- (b): when "the claim for recovery of possession" was filed. -/
  claimFiled : Day
  demand : Option Demand := none
  deriving DecidableEq, Repr

inductive Award where
  | shall | may | notAllowed
  deriving DecidableEq, Repr

/-- (a)(1)–(2). For a suit filed before September 1, 2009 the court only "may
award" (H.B. 556 §§ 1–3). -/
def s16034a (s : PossessionSuit) : Award :=
  if !(s.recordAgainstAdverse && s.recoversFromUnlawful) then .notAllowed
  else if date 2009 9 1 ≤ s.suitFiled && s.loserClaimedAdversely && s.foundGroundless &&
      s.foundBadFaith then .shall
  else .may

/-- (b): "by registered or certified mail at least 10 days before filing the
claim for recovery of possession." -/
def s16034b (s : PossessionSuit) : Bool :=
  s.demand.any fun d =>
    d.toVacate && (d.mail == .registered || d.mail == .certified) &&
      decide (d.given.plus 10 ≤ s.claimFiled)

/-- (c): what the demand must state. -/
def s16034c (d : Demand) : Bool :=
  d.statesTenDaysAndClaim && d.statesJudgmentForCostsAndFees && d.statesReasonableAmount

/-- (b): "To recover attorney's fees": the demand conditions the fees, whether
they are mandatory or discretionary. -/
def attorneyFees (s : PossessionSuit) : Award :=
  if s16034b s && s.demand.any s16034c then s16034a s else .notAllowed

/-- Costs.
**A choice:** (b) names only attorney's fees, so costs do not wait on the demand
(`CaseLaw.demandAndCosts`). -/
def costs (s : PossessionSuit) : Award := s16034a s

def trespass : PossessionSuit :=
  { suitFiled := date 2026 3 11, claimFiled := date 2026 3 11,
    demand := some { given := date 2026 3 1 } }

#guard s16034a trespass == .may
#guard s16034a { trespass with foundGroundless := true, foundBadFaith := true } == .shall
#guard s16034a { trespass with foundGroundless := true } == .may
#guard s16034a { trespass with suitFiled := date 2009 8 31, foundGroundless := true,
                               foundBadFaith := true } == .may
#guard s16034a { trespass with recoversFromUnlawful := false } == .notAllowed
#guard s16034a { trespass with recordAgainstAdverse := false } == .notAllowed
#guard s16034b trespass   -- exactly ten days
#guard !s16034b { trespass with demand := some { given := date 2026 3 2 } }
#guard !s16034b { trespass with demand := some { given := date 2026 2 1, mail := .otherDelivery } }
#guard attorneyFees trespass == .may
#guard attorneyFees { trespass with demand := none } == .notAllowed
#guard costs { trespass with demand := none } == .may
#guard attorneyFees { trespass with
  demand := some { given := date 2026 3 1, statesReasonableAmount := false } } == .notAllowed

/-- **Without a demand there are no fees, even for a bad-faith claim.** -/
theorem no_demand_no_fees (s : PossessionSuit) (h : s.demand = none) :
    attorneyFees s = .notAllowed := by simp [attorneyFees, s16034b, h]

/-- **Fees are never more than (a) allows.** -/
theorem fees_within_a (s : PossessionSuit) :
    attorneyFees s = s16034a s ∨ attorneyFees s = .notAllowed := by
  unfold attorneyFees
  split
  · exact .inl rfl
  · exact .inr rfl

/-! ## 4. § 17.044: substituted service on the secretary of state -/

/-- One try to serve a resident agent. -/
structure Attempt where
  day : Day
  succeeded : Bool := false
  deriving DecidableEq, Repr

/-- A resident agent for service of process, and the tries to serve it. -/
structure Agent where
  attempts : List Attempt := []
  deriving DecidableEq, Repr

structure Target where
  who : Defendant
  conduct : Conduct := {}
  /-- (a)(1), (3): "required by statute to designate or maintain a resident
  agent". -/
  requiredToDesignate : Bool := false
  /-- The designated agents; none if none is designated or maintained. -/
  agents : List Agent := []
  /-- (b): "a regular place of business in this state" -/
  regularPlaceOfBusiness : Bool := false
  /-- (a)(3): when the cause of action arose in this state. -/
  causeAroseHere : Option Day := none
  /-- (a)(3): when the defendant became a nonresident. -/
  becameNonresident : Option Day := none
  /-- (a)(3): when the cause was "matured by suit in a court of competent
  jurisdiction". -/
  suitFiled : Option Day := none
  /-- (b): the proceeding "arises out of the business done in this state". -/
  arisesFromBusiness : Bool := false
  /-- (b): "to which the nonresident is a party" -/
  isParty : Bool := true
  deriving DecidableEq, Repr

/-- (a)(1): "is required by statute to designate or maintain a resident agent or
engages in business in this state, but has not designated or maintained a
resident agent". -/
def s17044a1 (t : Target) : Bool :=
  (t.requiredToDesignate || doesBusiness t.who t.conduct) && t.agents.isEmpty

/-- "two unsuccessful attempts have been made on different business days" to
serve this agent. -/
def twoFailures (holiday : Holidays) (a : Agent) : Bool :=
  a.attempts.any fun x => a.attempts.any fun y =>
    !x.succeeded && !y.succeeded && x.day != y.day &&
      isBusinessDay holiday x.day && isBusinessDay holiday y.day

/-- (a)(2): "has one or more resident agents ..., but two unsuccessful attempts
have been made on different business days to serve each agent". -/
def s17044a2 (holiday : Holidays) (t : Target) : Bool :=
  !t.agents.isEmpty && t.agents.all (twoFailures holiday)

/-- (a)(3): "is not required to designate an agent for service in this state,
but becomes a nonresident after a cause of action arises in this state but
before the cause is matured by suit". -/
def s17044a3 (t : Target) : Bool :=
  !t.requiredToDesignate &&
    match t.causeAroseHere, t.becameNonresident with
    | some a, some n => decide (a < n) && t.suitFiled.all (fun s => decide (n < s))
    | _, _ => false

/-- (a): the secretary of state is an agent for service "on a nonresident who"
is within (1), (2) or (3). -/
def s17044a (t : Target) (holiday : Holidays := noHolidays) : Bool :=
  isNonresident t.who && (s17044a1 t || s17044a2 holiday t || s17044a3 t)

/-- (b): "a nonresident who engages in business in this state, but does not
maintain a regular place of business in this state or a designated agent for
service of process".
**A choice:** "does not maintain ... or ..." means maintains neither
(`CaseLaw.neitherPlaceNorAgent`). -/
def s17044b (t : Target) : Bool :=
  isNonresident t.who && doesBusiness t.who t.conduct && !t.regularPlaceOfBusiness &&
    t.agents.isEmpty && t.arisesFromBusiness && t.isParty

/-- (a) or (b). -/
def secretaryIsAgent (t : Target) (holiday : Holidays := noHolidays) : Bool :=
  s17044a t holiday || s17044b t

/-- Who stands in for the nonresident. (c), (d). -/
inductive Successor where
  | administrator | executor | personalRepresentative | heir | guardian
  deriving DecidableEq, Repr

/-- (c): after the death of a nonresident for whom the secretary is agent, the
secretary is agent for "a nonresident administrator, executor, or personal
representative". If one "for the estate of the deceased nonresident is not
appointed", the secretary is agent for "an heir, as determined by the law of the
foreign jurisdiction". The text does not ask that the heir be a nonresident
(`CaseLaw.residentHeir`). -/
def s17044c (agentForDecedent : Bool) (who : Successor)
    (nonresident representativeAppointed : Bool) : Bool :=
  agentForDecedent &&
    match who with
    | .administrator | .executor | .personalRepresentative => nonresident
    | .heir => !representativeAppointed
    | .guardian => false

/-- (d): a nonresident "judged incompetent by a court of competent
jurisdiction": the secretary is agent for "a guardian or personal
representative". -/
def s17044d (agentFor judgedIncompetent : Bool) (who : Successor) : Bool :=
  agentFor && judgedIncompetent && (who == .guardian || who == .personalRepresentative)

def outsider : Target :=
  { who := .foreign .corporation, conduct := { tortInTexas := true },
    arisesFromBusiness := true }

#guard s17044a1 outsider && s17044a outsider && s17044b outsider
#guard !secretaryIsAgent { outsider with who := .individual true }
#guard s17044b { outsider with regularPlaceOfBusiness := false }
#guard !s17044b { outsider with regularPlaceOfBusiness := true }
-- Monday 2 and Tuesday 3 March 2026; Saturday 7 March is no business day.
def tried (a b : Day) : Agent := { attempts := [{ day := a }, { day := b }] }
#guard s17044a { outsider with agents := [tried (date 2026 3 2) (date 2026 3 3)] }
#guard !s17044a { outsider with agents := [tried (date 2026 3 2) (date 2026 3 2)] }
#guard !s17044a { outsider with agents := [tried (date 2026 3 2) (date 2026 3 7)] }
#guard !s17044a { outsider with agents := [tried (date 2026 3 2) (date 2026 3 3), {}] }
def movedAway : Target :=
  { who := .individual false, causeAroseHere := some (date 2025 1 6),
    becameNonresident := some (date 2025 6 2), suitFiled := some (date 2026 1 5) }
#guard s17044a movedAway
#guard !s17044a { movedAway with suitFiled := some (date 2025 3 3) }
#guard !s17044a { movedAway with becameNonresident := some (date 2024 3 4) }
#guard !s17044a { movedAway with requiredToDesignate := true, agents := [{}] }
#guard s17044c true .executor true true && !s17044c true .executor false true
#guard s17044c true .heir false false && !s17044c true .heir true true
#guard s17044d true true .guardian && !s17044d true false .guardian && !s17044d true true .heir

/-- **Whoever is within (b) is also within (a)(1)**, on the reading that (b)
asks for neither a place of business nor an agent. -/
theorem b_within_a1 (t : Target) (h : s17044b t = true) : s17044a1 t = true := by
  simp only [s17044b, Bool.and_eq_true] at h
  obtain ⟨⟨⟨⟨⟨_, hd⟩, _⟩, hag⟩, _⟩, _⟩ := h
  simp [s17044a1, hd, hag]

/-- **A Texas resident is never served through the secretary under (a) or (b).** -/
theorem resident_not_served (t : Target) (holiday : Holidays)
    (h : isNonresident t.who = false) : secretaryIsAgent t holiday = false := by
  simp [secretaryIsAgent, s17044a, s17044b, h]

/-! ## 5. § 35.003: filing and status of foreign judgments -/

/-- The court a judgment comes from. § 35.001: "a court of the United States or
of any other court that is entitled to full faith and credit in this state". -/
inductive Origin where
  | courtOfUnitedStates
  | otherCourt (entitledToFullFaithAndCredit : Bool)
  deriving DecidableEq, Repr

/-- § 35.001: "foreign judgment" -/
def isForeignJudgment : Origin → Bool
  | .courtOfUnitedStates => true
  | .otherCourt e => e

/-- (a): "authenticated in accordance with an act of congress or a statute of
this state" -/
inductive Authentication where
  | actOfCongress | texasStatute | neither
  deriving DecidableEq, Repr

structure Filing where
  origin : Origin
  authentication : Authentication
  /-- Filed with "the clerk of any court of competent jurisdiction of this
  state". -/
  competentCourt : Bool := true
  day : Day
  deriving DecidableEq, Repr

/-- (a): may the copy be filed? -/
def s35003a (f : Filing) : Bool :=
  isForeignJudgment f.origin && f.authentication != .neither && f.competentCourt

/-- (b): "The clerk shall treat the foreign judgment in the same manner as a
judgment of the court in which the foreign judgment is filed." Whatever the
clerk does for the court's own judgment. -/
def s35003b {α : Type} (ownJudgment : α) : α := ownJudgment

/-- The day the filed copy is a Texas judgment: the day of a proper filing
(`CaseLaw.filedIsFinal_ruling`). -/
def texasJudgmentFrom (f : Filing) : Option Day := if s35003a f then some f.day else none

/-- (c): the "procedures, defenses, and proceedings" it names. -/
inductive Proceeding where
  | reopening | vacating | staying | enforcing | satisfying
  deriving DecidableEq, Repr

/-- (c): "has the same effect and is subject to the same procedures, defenses,
and proceedings ... as a judgment of the court in which it is filed." `own` says
what is open against a judgment of that Texas court; what the rendering state
would allow (`_rendering`) does not matter (`CaseLaw.renderingRemedies_ruling`). -/
def s35003c {ρ : Type} (own _rendering : ρ → Bool) (remedy : ρ) : Bool := own remedy

def sisterState : Filing :=
  { origin := .otherCourt true, authentication := .actOfCongress, day := date 2026 2 2 }

#guard s35003a sisterState && texasJudgmentFrom sisterState == some (date 2026 2 2)
#guard s35003a { sisterState with origin := .courtOfUnitedStates, authentication := .texasStatute }
#guard !s35003a { sisterState with authentication := .neither }
#guard !s35003a { sisterState with origin := .otherCourt false }
#guard !s35003a { sisterState with competentCourt := false }
#guard s35003b (7 : Nat) == 7
#guard !s35003c (fun p : Proceeding => p != .satisfying) (fun _ => true) .satisfying

/-- **The rendering state's remedies add none**: two rendering states give the
same answer. -/
theorem rendering_irrelevant {ρ : Type} (own r₁ r₂ : ρ → Bool) (x : ρ) :
    s35003c own r₁ x = s35003c own r₂ x := rfl

/-! ## 6. § 37.010: review of a declaratory judgment -/

/-- How the trial court resolved the matter. -/
inductive Procedure where
  | summaryJudgment | benchTrial | juryTrial | pleaToJurisdiction
  deriving DecidableEq, Repr

structure Order where
  underChapter37 : Bool := true
  /-- The order is a final judgment. -/
  final : Bool
  /-- General law lets an appeal be taken from such a final judgment. -/
  finalAppealLies : Bool := true
  /-- A statute such as § 51.014 lets an appeal be taken before judgment. -/
  interlocutoryAuthority : Bool := false
  deriving DecidableEq, Repr

/-- "All orders, judgments, and decrees under this chapter may be reviewed as
other orders, judgments, and decrees." Whether an appeal lies is the answer the
general law gives. -/
def appealLies (o : Order) : Bool :=
  if o.final then o.finalAppealLies else o.interlocutoryAuthority

/-- The standard of review: the one that applies to the procedure that resolved
the matter, as for any other judgment (`CaseLaw.standardOfReview_ruling`).
`forOtherJudgments` is that general law. -/
def s37010 {σ : Type} (forOtherJudgments : Procedure → σ) (p : Procedure) : σ :=
  forOtherJudgments p

#guard appealLies { final := true }
#guard !appealLies { final := false }
#guard appealLies { final := false, interlocutoryAuthority := true }
#guard s37010 (fun p => p == .summaryJudgment) .summaryJudgment

/-- **Chapter 37 neither opens nor closes an appeal.** -/
theorem chapter37_adds_nothing (o : Order) (b : Bool) :
    appealLies { o with underChapter37 := b } = appealLies o := rfl

/-! ## 7. § 51.017: service of a notice of appeal on the court reporter -/

structure AppealNotice where
  day : Day
  /-- The notice "including an interlocutory appeal". -/
  interlocutory : Bool := false
  /-- Served as Rule 25.1(e), Texas Rules of Appellate Procedure, requires. -/
  rule251eMet : Bool := true
  /-- "each court reporter responsible for preparing the reporter's record" -/
  responsibleReporters : List String := []
  served : List String := []
  deriving DecidableEq, Repr

/-- (a): every responsible reporter is served. The section was added effective
September 1, 2019. -/
def s51017a (n : AppealNotice) : Bool :=
  decide (n.day < date 2019 9 1) || n.responsibleReporters.all n.served.contains

/-- (a): "In addition to requirements for service of notice of appeal imposed by
Rule 25.1(e)". -/
def noticeServed (n : AppealNotice) : Bool := n.rule251eMet && s51017a n

/-- (b), repealed effective December 4, 2025: "the supreme court may not amend
or adopt rules in conflict with this section." Was a rule conflicting with (a),
adopted on `day`, barred? -/
def s51017bBarred (day : Day) (conflicts : Bool) : Bool :=
  conflicts && decide (date 2019 9 1 ≤ day) && decide (day < date 2025 12 4)

def twoReporters : AppealNotice :=
  { day := date 2026 1 5, responsibleReporters := ["A", "B"], served := ["A", "B"] }

#guard noticeServed twoReporters
#guard !noticeServed { twoReporters with served := ["A"] }
#guard !noticeServed { twoReporters with served := ["A"], interlocutory := true }
#guard !noticeServed { twoReporters with rule251eMet := false }
#guard s51017a { twoReporters with served := [], day := date 2019 8 31 }
#guard s51017bBarred (date 2025 12 3) true && !s51017bBarred (date 2025 12 4) true

/-- **An interlocutory appeal is served the same way.** -/
theorem interlocutory_same (n : AppealNotice) (b : Bool) :
    noticeServed { n with interlocutory := b } = noticeServed n := rfl

/-! ## 8. § 71.021: survival of a personal injury action -/

/-- "personal injury to the health, reputation, or person" -/
inductive Injury where
  | health | reputation | person | notPersonal
  deriving DecidableEq, Repr

def Injury.isPersonal : Injury → Bool
  | .notPersonal => false
  | _ => true

/-- (a): does the action escape abatement on the death of the injured person or
of a person liable? For another kind of injury the section says nothing
(`none`). -/
def s71021a (i : Injury) (injuredDied liableDied : Bool) : Option Bool :=
  if i.isPersonal && (injuredDied || liableDied) then some true else none

/-- In whose favor the action survives. (b). -/
inductive Successor71 where
  | heir | legalRepresentative | estate | stranger
  deriving DecidableEq, Repr

/-- (b): "to and in favor of the heirs, legal representatives, and estate of the
injured person." -/
def s71021bInFavor (s : Successor71) : Bool := s != .stranger

/-- Against whom. -/
inductive Obligor where
  | liablePerson | liablePersonsRepresentative | other
  deriving DecidableEq, Repr

/-- (b): "The action survives against the liable person and the person's legal
representatives." -/
def s71021bAgainst (o : Obligor) : Bool := o != .other

/-- (c): "The suit may be instituted and prosecuted as if the liable person were
alive." The defenses are those of a living defendant: death changes nothing. -/
def s71021c {α : Type} (ifAlive : α) (_liableDied : Bool) : α := ifAlive

/-- The decedent's own claim was time-barred immediately before death:
`lastDay` is the last day the injured person could have sued
(`CaseLaw.survivalTimeBar_ruling`). -/
def barredAtDeath (lastDay : Option Day) (death : Day) : Bool :=
  lastDay.any fun d => decide (d < death)

structure Administration where
  /-- An administration of the estate is pending. -/
  pending : Bool
  /-- One is necessary. -/
  necessary : Bool
  deriving DecidableEq, Repr

/-- Who may maintain the suit. A legal representative may. An heir may on
alleging and proving that no administration is pending and none is necessary
(`CaseLaw.heirCapacity_ruling`).
**A choice:** the estate, though (b) names it, is not itself a plaintiff
(`CaseLaw.estateAsPlaintiff`).
**A choice:** the heir's answer does not turn on when the suit is brought,
though the words quoted in `CaseLaw.heirCapacity_ruling` speak of the four years
allowed for opening an administration. Whether the suit is in time is a
separate matter, not decided here (`CaseLaw.heirAfterFourYears`). -/
def mayMaintain (s : Successor71) (a : Administration) : Bool :=
  match s with
  | .legalRepresentative => true
  | .heir => !a.pending && !a.necessary
  | .estate => false
  | .stranger => false

#guard s71021a .reputation true false == some true
#guard s71021a .health false true == some true
#guard s71021a .notPersonal true true == none
#guard s71021bInFavor .estate && s71021bInFavor .heir && !s71021bInFavor .stranger
#guard s71021bAgainst .liablePersonsRepresentative && !s71021bAgainst .other
#guard s71021c "limitations" true == "limitations"
#guard !barredAtDeath (some (date 2026 3 2)) (date 2026 3 2)
#guard barredAtDeath (some (date 2026 3 2)) (date 2026 3 3)
#guard mayMaintain .heir { pending := false, necessary := false }
#guard !mayMaintain .heir { pending := false, necessary := true }
#guard mayMaintain .legalRepresentative { pending := true, necessary := true }
#guard !mayMaintain .estate { pending := false, necessary := false }

/-- **The death of either side never ends a personal injury action.** -/
theorem personal_injury_survives (i : Injury) (a b : Bool) (hi : i.isPersonal = true)
    (hd : (a || b) = true) : s71021a i a b = some true := by simp [s71021a, hi, hd]

/-! ## 9. § 73.002: privileged matters -/

/-- Who published. (a) names "a newspaper or other periodical"; courts do not
exclude other media (`CaseLaw.otherMedia_ruling`). -/
inductive Publisher where
  | newspaper | periodical | broadcaster | otherMedium | notMedia
  deriving DecidableEq, Repr

def coveredPublisher : Publisher → Bool
  | .notMedia => false
  | _ => true

/-- (b)(1)(A)–(D): what the account is of. -/
inductive Of where
  /-- (A), "unless the court has prohibited publication of a matter because in
  its judgment the interests of justice demand that the matter not be
  published". -/
  | judicialProceeding (courtProhibited : Bool)
  /-- (B): "an official proceeding, other than a judicial proceeding, to
  administer the law". -/
  | officialAdministration
  /-- (C) -/
  | executiveProceeding
  | legislativeProceeding
  /-- "a managing board of an educational or eleemosynary institution supported
  from the public revenue" -/
  | institutionBoard (supportedByPublicRevenue : Bool)
  | cityGoverningBody
  | commissionersCourt
  | publicSchoolBoard
  /-- (D): "a public meeting dealing with a public purpose" -/
  | publicMeeting (publicPurpose : Bool)
  | otherOccasion
  deriving DecidableEq, Repr

/-- Is the occasion one (b)(1) lists? A report of, or debate and statements made
in, one of the (C) proceedings is an account of it. -/
def Of.listed : Of → Bool
  | .judicialProceeding prohibited => !prohibited
  | .institutionBoard supported => supported
  | .publicMeeting purpose => purpose
  | .otherOccasion => false
  | _ => true

inductive Matter where
  /-- (1): an account. "True" is of the account, not of what was alleged in the
  proceeding (`CaseLaw.truthOfAccount_ruling`). -/
  | account (of : Of) (fair true_ impartial : Bool)
  /-- (2): "reasonable and fair comment on or criticism of an official act of a
  public official or other matter of public concern published for general
  information." `falseFact`: it rests on a substantially false statement of fact
  asserted or conveyed as true. -/
  | comment (reasonable fair officialActOrPublicConcern generalInformation falseFact : Bool)
  | otherMatter
  deriving DecidableEq, Repr

/-- (b)(1). -/
def s73002b1 : Matter → Bool
  | .account of fair tru impartial => of.listed && fair && tru && impartial
  | _ => false

/-- (b)(2), not reaching comment on a false statement of fact
(`CaseLaw.falseFactComment_ruling`). -/
def s73002b2 : Matter → Bool
  | .comment reasonable fair concern general falseFact =>
    reasonable && fair && concern && general && !falseFact
  | _ => false

/-- (b): the section applies to (1) and to (2). -/
def s73002b (m : Matter) : Bool := s73002b1 m || s73002b2 m

structure Republication where
  /-- "with actual malice" -/
  actualMalice : Bool
  /-- "after it had ceased to be of public concern" -/
  afterCeasedToConcern : Bool
  deriving DecidableEq, Repr

/-- (a), second sentence: the privilege is lost "if it is proved that the matter
was republished with actual malice after it had ceased to be of public
concern." `proved` is `none` for a first publication or nothing proved. -/
def republicationLoses (proved : Option Republication) : Bool :=
  proved.any fun r => r.actualMalice && r.afterCeasedToConcern

/-- (a): "The publication by a newspaper or other periodical of a matter covered
by this section is privileged". -/
def s73002a (who : Publisher) (m : Matter) (proved : Option Republication := none) : Bool :=
  coveredPublisher who && s73002b m && !republicationLoses proved

/-- "and is not a ground for a libel action": is there still a ground in a libel
as § 73.001 defines it? -/
def libelGround (p : Publication) (who : Publisher) (m : Matter)
    (proved : Option Republication := none) : Bool :=
  s73001 p && !s73002a who m proved

def trialReport : Matter := .account (.judicialProceeding false) true true true

#guard s73002a .newspaper trialReport && s73002a .broadcaster trialReport
#guard !s73002a .notMedia trialReport
#guard !s73002a .newspaper (.account (.judicialProceeding true) true true true)
#guard !s73002a .newspaper (.account (.judicialProceeding false) true true false)
#guard !s73002a .newspaper (.account (.institutionBoard false) true true true)
#guard s73002a .periodical (.account .publicSchoolBoard true true true)
#guard !s73002a .periodical (.account (.publicMeeting false) true true true)
#guard s73002a .newspaper (.comment true true true true false)
#guard !s73002a .newspaper (.comment true true true true true)
#guard !s73002a .newspaper (.comment false true true true false)
#guard !s73002a .newspaper trialReport (some { actualMalice := true, afterCeasedToConcern := true })
#guard s73002a .newspaper trialReport (some { actualMalice := true, afterCeasedToConcern := false })
#guard !libelGround { defamation := true, impeaches := [.honesty] } .newspaper trialReport
#guard libelGround { defamation := true, impeaches := [.honesty] } .notMedia trialReport

/-- **A privileged publication is no ground even when it is libel.** -/
theorem privileged_no_ground (p : Publication) (who : Publisher) (m : Matter)
    (r : Option Republication) (h : s73002a who m r = true) : libelGround p who m r = false := by
  simp [libelGround, h]

/-- **Malice alone does not lose the privilege**: the matter must also have
ceased to be of public concern. -/
theorem malice_alone_keeps (who : Publisher) (m : Matter) (b : Bool) :
    s73002a who m (some { actualMalice := b, afterCeasedToConcern := false }) = s73002a who m := by
  simp [s73002a, republicationLoses]

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.CP, "1.002"), (.CP, "9.001"), (.CP, "9.002"), (.CP, "9.004"), (.CP, "9.011"),
   (.CP, "9.012"), (.CP, "9.014"), (.CP, "10.004"), (.CP, "16.009"), (.CP, "16.034"),
   (.CP, "16.072"), (.CP, "17.041"), (.CP, "17.042"), (.CP, "17.044"), (.CP, "35.001"),
   (.CP, "35.003"), (.CP, "37.010"), (.CP, "51.017"), (.CP, "71.021"), (.CP, "73.001"),
   (.CP, "73.002"), (.PR, "27.001"), (.GV, "311.014")]

#guard citesExist cites

/-! ## Questions for case law -/

namespace CaseLaw

/-- `violates9011`. -/
def certificateKnowledge : OpenQuestion where
  sections := [(.CP, "9.011"), (.CP, "9.012")]
  question := "§ 9.011 makes the signature a certificate to the signatory's best knowledge and \
    belief after reasonable inquiry. Has a signatory who so believed violated it when the \
    pleading is in fact groundless and brought for an improper purpose?"
  assumed := "No: a true certificate is no violation."

theorem certificateKnowledge_settled : Settled certificateKnowledge := sorry

/-- `lastCureDay`. -/
def cureWindowWeekend : OpenQuestion where
  sections := [(.CP, "9.012"), (.GV, "311.014")]
  question := "§ 9.012(d) gives the time 'before the 90th day' after the determination. If the \
    89th day is a Saturday, Sunday or holiday, is the time extended?"
  assumed := "Yes, to the next day that is not one (Gov't Code § 311.014(b))."

def cureWindowWeekend_statute : StatuteAnswer cureWindowWeekend where
  citation := "Tex. Gov't Code § 311.014(b)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. The window in CPRC § 9.012(d), 'before the 90th day', is a period counted forward \
    whose last day is the 89th. CPRC § 1.002 applies ch. 311, so a weekend or holiday 89th day \
    carries the period to the next business day."
  changed := false

/-- `Setting.open`. -/
def noticeAtTrial : OpenQuestion where
  sections := [(.CP, "9.012")]
  question := "§ 9.012(c) imposes the sanction 'at the trial or hearing or at a separate hearing \
    following reasonable notice to the offending party'. Is the notice also required when it is \
    imposed at the trial or hearing?"
  assumed := "Not by these words: they go with the separate hearing."

theorem noticeAtTrial_settled : Settled noticeAtTrial := sorry

/-- `isResidence`. -/
def detachedDwellingHeight : OpenQuestion where
  sections := [(.CP, "16.009")]
  question := "Do the height and means-of-egress words of § 16.009(a-4)(2) reach a detached \
    one-family or two-family dwelling, or only a townhouse?"
  assumed := "Only a townhouse (and an accessory structure has its own height limit)."

theorem detachedDwellingHeight_settled : Settled detachedDwellingHeight := sorry

/-- `periodYears`. -/
def governmentResidence : OpenQuestion where
  sections := [(.CP, "16.009")]
  question := "Which period governs a governmental entity's claim arising out of work on a \
    residence, to which both § 16.009(a-1) (eight years) and (a-2) (ten or six) speak?"
  assumed := "Both must be met, so the shorter governs."

theorem governmentResidence_settled : Settled governmentResidence := sorry

/-- `s16009c`. -/
def extensionMeasure : OpenQuestion where
  sections := [(.CP, "16.009")]
  question := "§ 16.009(c) extends the period for 'two years from the date the claim is \
    presented'. Is that a new end two years (or one) after presentation, or two years (or one) \
    added to the end of the period?"
  assumed := "The later of the original end and the anniversary of the presentation."

theorem extensionMeasure_settled : Settled extensionMeasure := sorry

/-- `inLastYear`. -/
def lastYearOfExtended : OpenQuestion where
  sections := [(.CP, "16.009")]
  question := "Is 'the last year of the applicable limitations period' in § 16.009(d) counted \
    on the period as § 16.009(c) has extended it?"
  assumed := "No: on the period of (a), (a-1) or (a-2)."

theorem lastYearOfExtended_settled : Settled lastYearOfExtended := sorry

/-- `lastDayToSue`. -/
def reposeWeekend : OpenQuestion where
  sections := [(.CP, "16.009"), (.CP, "16.072")]
  question := "Is a repose period of § 16.009 that ends on a weekend or holiday extended by \
    § 16.072, which speaks of a 'limitations period under any statute of limitations'?"
  assumed := "Yes."

theorem reposeWeekend_settled : Settled reposeWeekend := sorry

/-- `s16034b`. -/
def demandGiven : OpenQuestion where
  sections := [(.CP, "16.034")]
  question := "Is the demand of § 16.034(b), given by registered or certified mail 'at least 10 \
    days before filing', given when it is mailed or when it is received?"
  assumed := "When it is mailed."

theorem demandGiven_settled : Settled demandGiven := sorry

/-- `costs`. -/
def demandAndCosts : OpenQuestion where
  sections := [(.CP, "16.034")]
  question := "§ 16.034(b) conditions 'attorney's fees' on a demand, while (a) awards costs and \
    fees. Are costs recoverable without the demand?"
  assumed := "Yes."

def demandAndCosts_statute : StatuteAnswer demandAndCosts where
  citation := "Tex. Civ. Prac. & Rem. Code § 16.034(a), (b)"
  code := .CP
  sect := "16.034"
  words := "To recover attorney's fees, the person seeking possession must give the person unlawfully \
    in possession a written demand"
  holding := "Yes. § 16.034(b) makes the written demand a condition of recovering attorney's fees only \
    and does not mention costs. That § 16.034(c) has the demand warn of a judgment for costs \
    as well as fees does not extend the condition in (b) to costs."
  changed := false

/-- `s17044b`. -/
def neitherPlaceNorAgent : OpenQuestion where
  sections := [(.CP, "17.044")]
  question := "Does § 17.044(b), for a nonresident that 'does not maintain a regular place of \
    business in this state or a designated agent', require that it maintain neither?"
  assumed := "Yes, neither."

def neitherPlaceNorAgent_statute : StatuteAnswer neitherPlaceNorAgent where
  citation := "Tex. Civ. Prac. & Rem. Code § 17.044(b)"
  code := .CP
  sect := "17.044"
  words := "does not maintain a regular place of business in this state or a designated agent for \
    service of process"
  holding := "The nonresident must maintain neither. 'Does not maintain A or B' negates both."
  changed := false

/-- `s17044c`. -/
def residentHeir : OpenQuestion where
  sections := [(.CP, "17.044")]
  question := "§ 17.044(c) names a 'nonresident' administrator, executor or personal \
    representative, but only 'an heir'. Is the secretary of state the agent of an heir who \
    resides in Texas?"
  assumed := "Yes: the text does not ask that the heir be a nonresident."

theorem residentHeir_settled : Settled residentHeir := sorry

/-- `texasJudgmentFrom`. -/
def filedIsFinal : OpenQuestion where
  sections := [(.CP, "35.003")]
  question := "§ 35.003 has a filed foreign judgment treated as a judgment of the court. Does \
    filing alone make it a final, enforceable Texas judgment?"
  assumed := "Yes, from the day of a proper filing."

def filedIsFinal_ruling : Ruling filedIsFinal :=
  { citation := "Dalton v. Dalton, No. 17-0155 (Tex. June 29, 2018)"
    opinion := 4290437
    court := .highest
    words := "We agree with Carol that the Oklahoma order became a final, enforceable Texas \
      judgment when she properly filed an authenticated copy of the order in a Texas court."
    holding := "A properly filed, authenticated copy is a final, enforceable Texas judgment."
    changed := false
    currency := "Section 35.003 has not been amended since 1985." }

/-- `s35003c`. -/
def renderingRemedies : OpenQuestion where
  sections := [(.CP, "35.003")]
  question := "May a filed foreign judgment be enforced by a remedy that the rendering state \
    allows but Texas does not allow for its own judgments?"
  assumed := "No: Texas law governs the methods of enforcement."

def renderingRemedies_ruling : Ruling renderingRemedies :=
  { citation := "Dalton v. Dalton, No. 17-0155 (Tex. June 29, 2018)"
    opinion := 4290437
    court := .highest
    words := "So the Texas trial court was required to accept the Oklahoma order as an \
      adjudication of the Daltons’ respective rights and obligations, but Texas law governs the \
      methods by which the Texas court could enforce those rights and obligations."
    holding := "The foreign judgment settles the rights; Texas law governs how they are \
      enforced, so Oklahoma's wage withholding for spousal support was not available."
    changed := false
    currency := "Section 35.003 has not been amended since 1985." }

/-- `s37010`. -/
def standardOfReview : OpenQuestion where
  sections := [(.CP, "37.010")]
  question := "§ 37.010 has declaratory judgments reviewed as other judgments. What fixes the \
    standard of review?"
  assumed := "The procedure by which the trial court resolved the matter."

def standardOfReview_ruling : Ruling standardOfReview :=
  { citation := "Bluntson v. Wuensche Servs., Inc., 374 S.W.3d 503 (Tex. App.—Houston [14th \
      Dist.] 2012)"
    opinion := 2989553
    court := .appeals
    words := "We consider the procedure used to resolve the issue in the trial court to \
      determine the standard of review on appeal."
    holding := "A declaratory judgment is reviewed under the standard for the procedure that \
      produced it, such as the summary-judgment standard."
    changed := false
    currency := "Section 37.010 has not been amended since 1985." }

/-- `s51017a`. -/
def reporterNotServed : OpenQuestion where
  sections := [(.CP, "51.017")]
  question := "§ 51.017 requires service on each responsible court reporter and states no \
    consequence. Does failing to serve one defeat or delay the appeal?"
  assumed := "The block computes only whether the service duty was met, and no consequence."

theorem reporterNotServed_settled : Settled reporterNotServed := sorry

/-- `barredAtDeath`. -/
def survivalTimeBar : OpenQuestion where
  sections := [(.CP, "71.021")]
  question := "Is a survival action barred when limitations had run on the injured person's own \
    claim before death?"
  assumed := "Yes."

def survivalTimeBar_ruling : Ruling survivalTimeBar :=
  { citation := "Russell v. Ingersoll-Rand Co., 841 S.W.2d 343 (Tex. 1992)"
    opinion := 2447600
    court := .highest
    words := "It follows from these general principles that if a decedent's action would have \
      been barred by limitations had it been asserted immediately prior to his death, a \
      survival action based upon the same alleged wrong is likewise barred."
    holding := "The survival action is derivative: a limitations bar against the decedent at \
      death bars it."
    changed := false
    currency := "Section 71.021 has not been amended since 1985." }

/-- `mayMaintain`. -/
def heirCapacity : OpenQuestion where
  sections := [(.CP, "71.021")]
  question := "§ 71.021(b) has the action survive to the heirs. May an heir maintain it whatever \
    the state of the estate's administration?"
  assumed := "No: only on alleging and proving that no administration is pending and none is \
    necessary."

def heirCapacity_ruling : Ruling heirCapacity :=
  { citation := "Shepherd v. Ledford, 962 S.W.2d 28, 31–34 (Tex. 1998)"
    opinion := 1774420
    court := .highest
    words := "Heirs at law can maintain a survival suit during the four-year period the law \
      allows for instituting administration proceedings if they allege and prove that there is \
      no administration pending ... and none necessary."
    holding := "Generally only the personal representative may sue, but an heir may maintain a \
      survival suit on alleging and proving that no administration is pending and none is \
      necessary; the Court held a surviving spouse could sue where a family agreement made \
      administration unnecessary. The rule is stated for the four years allowed for opening an \
      administration."
    changed := true
    currency := "Section 71.021 has not been amended since 1985; the probate statutes have since \
      moved to the Estates Code." }

/-- `mayMaintain`. -/
def heirAfterFourYears : OpenQuestion where
  sections := [(.CP, "71.021")]
  question := "§ 71.021(b) sets no time within which an heir must sue, and heirs have been said \
    to have capacity 'during the four-year period the law allows for instituting administration \
    proceedings'. May an heir who proves that no administration is pending or necessary maintain \
    the suit after those four years?"
  assumed := "Yes: capacity does not turn on the date; limitations is a separate matter. City \
    of Austin v. Membreno Lopez, No. 03-19-00786-CV (Tex. App.—Austin June 24, 2021), upheld an \
    heir's capacity in a suit filed more than four years after the death, where nothing \
    indicated a need for administration, but did not decide this point."

theorem heirAfterFourYears_settled : Settled heirAfterFourYears := sorry

/-- `mayMaintain`. *Austin Nursing Center, Inc. v. Lovato*, 171 S.W.3d 845, 849
(Tex. 2005), is reported by later courts to hold that an estate is not a legal
entity and may not sue as such; that opinion is not on disk, so no `Ruling`
quotes it. -/
def estateAsPlaintiff : OpenQuestion where
  sections := [(.CP, "71.021")]
  question := "§ 71.021(b) has the action survive to and in favor of the estate. May the estate \
    itself be the plaintiff?"
  assumed := "No: a representative or an heir sues."

def estateAsPlaintiff_ruling : Ruling estateAsPlaintiff where
  citation := "Austin Nursing Ctr., Inc. v. Lovato, 171 S.W.3d 845, 849 (Tex. 2005)"
  opinion := 894666
  court := .highest
  words := "a decedent’s estate “is not a legal entity and may not properly sue or be sued as such ... \
    Although a minor, incompetent, or estate may have suffered an injury and thus have a \
    justiciable interest in the controversy, these parties lack the legal authority to sue; \
    the law therefore grants another party the capacity to sue on their behalf"
  holding := "An estate is not a legal entity and cannot sue as such. Another party, such as the \
    personal representative (or heirs in some circumstances), has the capacity to sue for it."
  changed := false
  currency := "Sec. 71.021 has not been amended since its 1985 codification."

/-- `coveredPublisher`. -/
def otherMedia : OpenQuestion where
  sections := [(.CP, "73.002")]
  question := "§ 73.002(a) names publication 'by a newspaper or other periodical'. Is a \
    broadcaster or other medium outside the privilege?"
  assumed := "No: other media publications are not excluded."

def otherMedia_ruling : Ruling otherMedia :=
  { citation := "KBMT Operating Co. v. Toledo, 492 S.W.3d 710 (Tex. 2016)"
    opinion := 9824212
    court := .highest
    words := "The statute applies to a “publication by a newspaper or other periodical”, the \
      only media in existence in 1901, but does not exclude other media publications."
    holding := "The privilege is not limited to print; the Court had applied it to a \
      television broadcast."
    changed := true
    currency := "Section 73.002 has not been amended since 1985." }

/-- `s73002b1`. -/
def truthOfAccount : OpenQuestion where
  sections := [(.CP, "73.002")]
  question := "Does 'a fair, true, and impartial account' of a proceeding require that what was \
    alleged or said in the proceeding be true?"
  assumed := "No: truth is of the account."

def truthOfAccount_ruling : Ruling truthOfAccount :=
  { citation := "Dallas Morning News, Inc. v. Hall, 579 S.W.3d 370 (Tex. 2019)"
    opinion := 4396120
    court := .highest
    words := "The media enjoy a privilege to report on judicial and official proceedings \
      without regard for whether the information from such proceedings is actually true."
    holding := "The privilege measures the report against the proceeding, not against the \
      facts outside it."
    changed := false
    currency := "Section 73.002 has not been amended since 1985." }

/-- `s73002b2`. -/
def falseFactComment : OpenQuestion where
  sections := [(.CP, "73.002")]
  question := "Is a comment that rests on a substantially false statement of fact within the \
    'reasonable and fair comment' of § 73.002(b)(2)?"
  assumed := "No."

def falseFactComment_ruling : Ruling falseFactComment :=
  { citation := "D Magazine Partners, L.P. v. Rosenthal, 529 S.W.3d 429 (Tex. 2017)"
    opinion := 5287918
    court := .highest
    words := "if a comment is based upon a substantially false statement of fact the defendant \
      asserts or conveys as true, the comment is not protected by the fair comment privilege."
    holding := "Comment based on a substantially false statement of fact asserted as true is \
      not privileged."
    changed := false
    currency := "Section 73.002 has not been amended since 1985." }

end CaseLaw

end TxLaw.Rules.CP.PleadingsLimitationsAndForeignActions
