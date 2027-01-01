import TxLaw.Rules.Core
import TxLaw.Rules.CP.TcpaMotionTimeline
import TxLaw.Rules.CP.ExemplaryDamagesCap

/-!
# Civil Practice and Remedies Code ch. 11, ch. 12 and § 27.002: vexatious
litigants, fraudulent liens and court records, and what the TCPA is for

Read from the official text as downloaded (current through 2025).

**Modelled.**
1. §§ 11.001, 11.002: who chapter 11 reaches.
2. §§ 11.051–11.057: the motion, its deadline, the stay, the hearing, the three
   grounds of § 11.054, security and dismissal. A suit, its appeals and its
   petitions for review are one "litigation" (*Serafine v. Crump*, 2024).
3. §§ 11.101–11.104: the prefiling order, where it applies, permission,
   mandamus, the clerk's duties, mistaken filings and the state list.
4. §§ 12.001–12.007: the two prohibitions, the damages, the Property Code ch. 53
   exception, who may sue, disclosure, void judgment liens, venue, fees and
   costs. Also Gov't Code § 51.901(c), (c-1), (e), which §§ 12.003(b) and
   12.006 turn on ("fraudulent, as described by"). The exemplary damages are
   limited by chapter 41 (§§ 41.002(b), 41.003, 41.004), with the cap of
   § 41.008 as `ExemplaryDamagesCap` computes it.
5. §§ 27.002 and 27.011: the two purposes of chapter 27, and construction. The
   motion itself is `TcpaMotionTimeline`, used here, and what is protected is
   `TcpaProtectedActivity`.

**Dates and versions.** One version, the current text. Transition clauses:
* S.B. 1630 (2013), which rewrote much of ch. 11 (it added "pro se" to the
  definition of plaintiff), "applies only to an action commencing on or after"
  September 1, 2013; earlier actions are not modelled.
* H.B. 40 (2025) added the business court to § 11.101(e), effective September
  1, 2025, for civil actions commenced on or after September 1, 2024
  (`reach`).
* H.B. 2566 (2007), which added § 12.002(a-1), applies to documents presented
  for recording on or after September 1, 2007 (`violatesA1`).
* H.B. 669 (2009), which added § 12.002(c), applies to causes of action
  accruing on or after September 1, 2009 (`exemptC`).
* S.B. 647 (2025), which reworded § 12.003(b) and Gov't Code § 51.901(c) and
  added (c-1), "appl[ies] only to a document or instrument conveying or
  purporting to convey an interest in real or personal property filed,
  recorded, or offered for filing or recording on or after" September 1, 2025
  (§ 3); S.B. 1734 (2025) added § 51.901(c)(4) the same day. The law for earlier
  ones is not modelled.

**Periods.** A last day for an act ("on or before the 90th day", "not later than
the 30th day") that falls on a Saturday, Sunday or legal holiday moves to the
next day that is none of those: Gov't Code § 311.014(b), which CPRC § 1.002
applies. "Not required to plead before the 10th day" is a floor, not a period to
act in, and is not moved; nor are the seven years and the two years of
§ 11.054(1), which look back.

**Not modelled.** What "reasonable probability", "repeatedly", "finally
determined", "frivolous or groundless", "merit", "harassment or delay",
"knowledge", "intent", "injured person", "actual damages" and "reasonable"
fees mean (findings); the amounts of security and fees, and the exemplary
amount the court would give before any cap; the unanimity § 41.003(d) asks of a
jury and the evidence of § 41.011; how contempt, appeals and mandamus proceed; the Penal Code §§ 1.07, 37.01 and
Bus. & Com. Code § 9.102 definitions § 12.001 borrows (findings, or the
inductive types here), except that "filing office" is computed from § 9.501;
the filing offices of another state, whose law § 9.501 does not reach; Gov't
Code § 51.901(a), (b), (d)–(d-2), (f), (g) (the
clerk's notices and screening); the definitions of § 27.001 and the exemptions
of § 27.010. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.VexatiousAndFraudulentFilings

open TxLaw.Rules

/-- A day on which a period cannot end, § 311.014(b). -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-- "Not later than the `n`th day after" `d`: the last day, moved past weekends
and holidays (§ 311.014(b)). -/
def lastDayAfter (holiday : Holidays) (d : Day) (n : Nat) : Day :=
  (d.plus n).rollPast (closed holiday)

/-! ## 1. Chapter 11: who it reaches (§§ 11.001, 11.002) -/

/-- The person said to be vexatious. -/
structure Filer where
  /-- § 11.001(5): "an individual", not an entity or a government. -/
  individual : Bool := true
  /-- § 11.001(5): "commences or maintains a litigation pro se". -/
  proSe : Bool := true
  /-- § 11.002(a): "an attorney licensed to practice law in this state". -/
  texasAttorney : Bool := false
  deriving DecidableEq, Repr

/-- § 11.001(5): "'Plaintiff' means an individual who commences or maintains a
litigation pro se." -/
def isPlaintiff (f : Filer) : Bool := f.individual && f.proSe

/-- § 11.002: "(a) This chapter does not apply to an attorney licensed to
practice law in this state unless the attorney proceeds pro se. (b) This chapter
does not apply to a municipal court." -/
def chapterApplies (f : Filer) (municipalCourt : Bool) : Bool :=
  !(f.texasAttorney && !f.proSe) && !municipalCourt

#guard isPlaintiff {} && !isPlaintiff { individual := false } && !isPlaintiff { proSe := false }
#guard chapterApplies { texasAttorney := true } false
#guard !chapterApplies { texasAttorney := true, proSe := false } false
#guard !chapterApplies {} true

/-! ## 2. The motion, the stay and the hearing (§§ 11.051–11.053) -/

/-- When the moving defendant (§ 11.001(4): one "who moves for an order under
Section 11.051") appeared. -/
structure Appearance where
  originalAnswer : Option Day := none
  specialAppearance : Option Day := none
  deriving DecidableEq, Repr

/-- § 11.051: "the defendant may, on or before the 90th day after the date the
defendant files the original answer or makes a special appearance, move the
court". With neither yet, the motion is not late. **A choice:** with both on
file, a motion within 90 days of either is timely, so the later one controls
(`CaseLaw.ninetyDaysFromWhich`). -/
def s11_051 (holiday : Holidays) (a : Appearance) (motion : Day) : Bool :=
  match a.originalAnswer, a.specialAppearance with
  | none, none => true
  | some x, none => motion ≤ lastDayAfter holiday x 90
  | none, some y => motion ≤ lastDayAfter holiday y 90
  | some x, some y => motion ≤ lastDayAfter holiday x 90 || motion ≤ lastDayAfter holiday y 90

-- Answer on 1 March 2027: the 90th day is Sunday 30 May, Monday 31 May is a
-- holiday when the case says so, so the last day is 1 June.
#guard s11_051 noHolidays { originalAnswer := some (date 2027 3 1) } (date 2027 5 31)
#guard !s11_051 noHolidays { originalAnswer := some (date 2027 3 1) } (date 2027 6 1)
#guard s11_051 (· == date 2027 5 31) { originalAnswer := some (date 2027 3 1) } (date 2027 6 1)
#guard s11_051 noHolidays {} (date 2027 6 1)
-- Special appearance in January, answer in March: the March answer still opens it.
#guard s11_051 noHolidays
  { specialAppearance := some (date 2027 1 4), originalAnswer := some (date 2027 3 1) }
  (date 2027 5 3)

/-- How the § 11.051 motion came out. -/
inductive MotionOutcome where
  | denied (on : Day)
  /-- `notice`: the day "the moving defendant receives written notice that the
  plaintiff has furnished the required security", if it has. -/
  | granted (notice : Option Day)
  deriving DecidableEq, Repr

/-- § 11.052(a): "the moving defendant is not required to plead: (1) if the
motion is denied, before the 10th day after the date it is denied; or (2) if the
motion is granted, before the 10th day after the date the moving defendant
receives written notice that the plaintiff has furnished the required
security." The first day pleading may be required, if there is one yet. -/
def s11_052a : MotionOutcome → Option Day
  | .denied d => some (d.plus 10)
  | .granted notice => notice.map (·.plus 10)

/-- May the moving defendant be required to plead on `d`? -/
def mayBeRequiredToPlead (o : MotionOutcome) (d : Day) : Bool :=
  (s11_052a o).any (· ≤ d)

/-- § 11.052(b): "On the filing of a motion under Section 11.051 on or after the
date the trial starts, the litigation is stayed for a period the court
determines." -/
def s11_052b (motion : Day) (trialStarts : Option Day) : Bool :=
  trialStarts.any (· ≤ motion)

#guard !mayBeRequiredToPlead (.denied (date 2027 3 1)) (date 2027 3 10)
#guard mayBeRequiredToPlead (.denied (date 2027 3 1)) (date 2027 3 11)
#guard !mayBeRequiredToPlead (.granted none) (date 2030 1 1)
#guard mayBeRequiredToPlead (.granted (some (date 2027 3 1))) (date 2027 3 11)
#guard s11_052b (date 2027 3 1) (some (date 2027 3 1)) && !s11_052b (date 2027 3 1) none

/-- § 11.053(a): on receipt of the motion "the court shall, after notice to all
parties, conduct a hearing". Was the hearing the one required? -/
def s11_053a (noticeToAllParties held : Bool) : Bool := noticeToAllParties && held

/-- § 11.053(b): the forms of evidence named. The list follows "including". -/
inductive EvidenceForm where
  | written | oral | witness | affidavit | other
  deriving DecidableEq, Repr

/-- § 11.053(b): "The court may consider any evidence material to the ground of
the motion". The form does not matter. -/
def s11_053b (materialToGround : Bool) (_form : EvidenceForm) : Bool := materialToGround

#guard s11_053a true true && !s11_053a false true && !s11_053a true false
#guard s11_053b true .other && !s11_053b false .affidavit

/-! ## 3. The grounds (§ 11.054) -/

/-- What a filing is. "Litigation" is "a civil action commenced, maintained, or
pending in any state or federal court" (§ 11.001(2)). `appeal` takes in a
petition for review. -/
inductive ProceedingKind where
  | suit | appeal | originalProceeding
  deriving DecidableEq, Repr

/-- One earlier proceeding of the plaintiff, as the defendant lists it. -/
structure Litigation where
  /-- § 11.001(2): "a civil action", in any state or federal court. -/
  civil : Bool := true
  kind : ProceedingKind := .suit
  commenced : Day
  /-- The day it stopped being pending; `none` if still pending. -/
  ended : Option Day := none
  /-- "as a pro se litigant" -/
  proSe : Bool := true
  /-- "other than in a small claims court" -/
  smallClaimsCourt : Bool := false
  /-- (A) "finally determined adversely to the plaintiff". Of one stage of an
  action: did the action, as this stage left it, stand decided against the
  plaintiff? Of an original proceeding, which counts on its own (`sameAction`):
  was the petition itself finally decided against the plaintiff? -/
  finallyDeterminedAdversely : Bool := false
  /-- (B) "permitted to remain pending" -/
  permittedToRemain : Bool := true
  /-- (B): the first day it was "brought to trial or hearing". -/
  broughtToTrialOrHearing : Option Day := none
  /-- (C) "determined by a trial or appellate court to be frivolous or
  groundless under state or federal laws or rules of procedure". A finding
  since set aside is not one. -/
  foundFrivolous : Bool := false
  /-- Which civil action it belongs to: a suit, its appeals and its petitions
  for review carry the same number, and different actions different numbers.
  There is no default, so that an appeal cannot be listed without saying whose
  it is. -/
  civilAction : Nat
  /-- All that is adverse here is the Supreme Court's denial of a petition for
  review. -/
  reviewDenialOnly : Bool := false
  deriving DecidableEq, Repr

/-- "in the seven-year period immediately preceding the date the defendant makes
the motion ... has commenced, prosecuted, or maintained": was it pending at some
time in the period? One begun earlier counts if still maintained in it.
**A choice:** the period starts on the same date seven years before (included)
and ends the day before the motion (`CaseLaw.sevenYearEdges`). -/
def inSevenYears (motion : Day) (l : Litigation) : Bool :=
  decide (l.commenced < motion) && l.ended.all (fun e => minusYears motion 7 ≤ e)

/-- (B): "permitted to remain pending at least two years without having been
brought to trial or hearing". The wait ends at a trial or hearing or at the end
of the case. **A choice:** for one still waiting, it is counted to the day of
the motion (`CaseLaw.twoYearsMeasuredTo`). -/
def s11_054_1B (motion : Day) (l : Litigation) : Bool :=
  let stop := (l.ended.getD motion).earlier ((l.broughtToTrialOrHearing.getD motion).earlier motion)
  l.permittedToRemain && decide (plusYears l.commenced 2 ≤ stop)

/-- (A) "finally determined adversely to the plaintiff". "[B]ecause the denial
of a petition for review is not a ruling on the merits, its denial alone is not
an adverse determination" (*Serafine v. Crump*, n.4). -/
def determinedAdversely (l : Litigation) : Bool :=
  l.finallyDeterminedAdversely && !l.reviewDenialOnly

/-- Does one proceeding, with nothing else of its civil action listed, count
toward the five of § 11.054(1)? It need meet any one of (A), (B) or (C). -/
def counts (motion : Day) (l : Litigation) : Bool :=
  l.civil && l.proSe && !l.smallClaimsCourt && inSevenYears motion l &&
    (determinedAdversely l || s11_054_1B motion l || l.foundFrivolous)

/-- Are `a` and `b` stages of one "litigation"? "[A]n appeal and a petition for
review from a judgment or order in a civil action are part of the same civil
action and count as a single 'litigation'" (*Serafine v. Crump*, No. 23-0272
(Tex. June 21, 2024) (per curiam)). **A choice:** an original proceeding is
joined to nothing, whatever its number; *Serafine* did not decide how to count
one (`CaseLaw.originalProceedingsCounted`). -/
def sameAction (a b : Litigation) : Bool :=
  a.civilAction == b.civilAction &&
    a.kind != .originalProceeding && b.kind != .originalProceeding

/-- Put a proceeding with the others of its action, or start a new one. -/
def addToActions (l : Litigation) : List (List Litigation) → List (List Litigation)
  | [] => [[l]]
  | g :: gs => if g.any (sameAction l) then (l :: g) :: gs else g :: addToActions l gs

/-- The list as civil actions, each with its listed stages. An action listed
only by its appeal is still one. -/
def civilActions (ls : List Litigation) : List (List Litigation) := ls.foldr addToActions []

/-- The dates of two stages of one action taken together: it runs from the first
filing until the last stage ends, and was brought to trial or hearing when
either was. -/
def joinStages (a b : Litigation) : Litigation :=
  { a with
    commenced := a.commenced.earlier b.commenced
    ended := a.ended.bind fun x => b.ended.map x.later
    broughtToTrialOrHearing :=
      match a.broughtToTrialOrHearing, b.broughtToTrialOrHearing with
      | some x, some y => some (x.earlier y)
      | x, y => x.or y
    permittedToRemain := a.permittedToRemain && b.permittedToRemain }

/-- (B) asked of the whole action, which on appeal is the same action "pending"
in another court. **A choice:** the two years run from the first filing to the
end of the last stage, time on appeal included, and the wait ends at the first
trial or hearing in any stage, so that one before two years have run defeats
(B); *Serafine* did not reach (B) (`CaseLaw.twoYearsAcrossStages`). -/
def actionWaitedTwoYears (motion : Day) : List Litigation → Bool
  | [] => false
  | l :: rest => s11_054_1B motion (rest.foldl joinStages l)

/-- Did stage `m` end no later than stage `l`? One still pending is later than
any that has ended. -/
def endsNoLater (m l : Litigation) : Bool :=
  match m.ended, l.ended with
  | _, none => true
  | none, some _ => false
  | some x, some y => x ≤ y

/-- (A) asked of the whole action. **A choice:** the outcome is that of the
stage that ended last, leaving aside a bare denial of review: a loss that a
later stage did not leave standing, or one on an interlocutory appeal from a
suit still pending or later won, is no final determination of the action.
*Serafine* did not say which stage's outcome is the action's; it assumed,
without deciding, that a partly lost appeal was adverse (n.1)
(`CaseLaw.stageThatDetermines`). -/
def actionDeterminedAdversely (stages : List Litigation) : Bool :=
  stages.any fun l =>
    determinedAdversely l && stages.all fun m => m.reviewDenialOnly || endsNoLater m l

/-- Does one civil action count? **A choice:** it is enough that the plaintiff
conducted any one stage of it pro se, outside a small claims court, in the
seven years (`CaseLaw.stageThatQualifies`). The outcome may then come from a
stage outside them (*Serafine*, n.1). **A choice:** (C) is met by such a
determination at any stage, however the action came out
(`CaseLaw.stageThatIsFrivolous`). -/
def countsAction (motion : Day) (stages : List Litigation) : Bool :=
  stages.any (fun l => l.civil && l.proSe && !l.smallClaimsCourt && inSevenYears motion l) &&
    (actionDeterminedAdversely stages || actionWaitedTwoYears motion stages ||
      stages.any (·.foundFrivolous))

/-- § 11.054(1): "at least five litigations", counted by civil action. -/
def s11_054_1 (motion : Day) (ls : List Litigation) : Bool :=
  5 ≤ ((civilActions ls).filter (countsAction motion)).length

/-- The other reading of an original proceeding, for contrast: it counts with
the action it arose from, as an appeal does. -/
def s11_054_1OriginalsJoined (motion : Day) (ls : List Litigation) : Bool :=
  s11_054_1 motion
    (ls.map fun l => if l.kind == .originalProceeding then { l with kind := .appeal } else l)

/-- What a later filing goes after. -/
inductive RelitigationTarget where
  /-- (2)(A) "the validity of the determination" -/
  | validityOfDetermination
  /-- (2)(B) "the cause of action, claim, controversy, or any of the issues of
  fact or law determined or concluded by the final determination" -/
  | matterDetermined
  | somethingElse
  deriving DecidableEq, Repr

structure Relitigation where
  /-- "after a litigation has been finally determined against the plaintiff" -/
  afterFinalDeterminationAgainst : Bool
  /-- "the plaintiff repeatedly relitigates or attempts to relitigate" -/
  repeatedly : Bool
  /-- "pro se" -/
  proSe : Bool
  target : RelitigationTarget
  /-- "against the same defendant as to whom the litigation was finally
  determined" (not necessarily the one now moving). -/
  sameDefendant : Bool
  deriving DecidableEq, Repr

/-- § 11.054(2). No five and no seven years here. -/
def s11_054_2 (r : Relitigation) : Bool :=
  r.afterFinalDeterminationAgainst && r.repeatedly && r.proSe &&
    r.target != .somethingElse && r.sameDefendant

/-- (3): what the earlier declaration's proceeding was based on, beside this
one: "the same or substantially similar facts, transition, or occurrence"
("transition" is the statute's word). -/
inductive DeclarationBasis where
  | same | substantiallySimilar | different
  deriving DecidableEq, Repr

/-- § 11.054(3): "previously been declared to be a vexatious litigant by a state
or federal court". `none`: never declared. -/
def s11_054_3 (earlier : Option DeclarationBasis) : Bool :=
  earlier.any (· != .different)

/-- What the defendant shows on a § 11.051 motion. -/
structure Grounds where
  motion : Day
  /-- "there is not a reasonable probability that the plaintiff will prevail in
  the litigation against the defendant" -/
  noReasonableProbability : Bool
  litigations : List Litigation := []
  relitigation : Option Relitigation := none
  earlierDeclaration : Option DeclarationBasis := none
  deriving Repr

/-- One of (1), (2), (3). -/
def anyGround (g : Grounds) : Bool :=
  s11_054_1 g.motion g.litigations || g.relitigation.any s11_054_2 ||
    s11_054_3 g.earlierDeclaration

/-- § 11.054: "A court may find a plaintiff a vexatious litigant if the defendant
shows that there is not a reasonable probability that the plaintiff will prevail
in the litigation against the defendant and that:" one of the three. May the
court so find? It is not required to. -/
def s11_054 (f : Filer) (municipalCourt : Bool) (g : Grounds) : Bool :=
  chapterApplies f municipalCourt && isPlaintiff f && g.noReasonableProbability && anyGround g

/-- A suit begun and lost in year `y`, its civil action numbered `y`. -/
def lost (y : Nat) : Litigation :=
  { civilAction := y, commenced := date y 2 1, ended := some (date y 12 1),
    finallyDeterminedAdversely := true }

-- Five losses begun 2021–2025, motion in March 2027.
#guard s11_054_1 (date 2027 3 1) [lost 2021, lost 2022, lost 2023, lost 2024, lost 2025]
#guard !s11_054_1 (date 2027 3 1) [lost 2021, lost 2022, lost 2023, lost 2024]
-- The first one ended before March 2020, so it falls outside the seven years.
#guard !s11_054_1 (date 2027 3 1) [lost 2019, lost 2022, lost 2023, lost 2024, lost 2025]
-- Ended on the first day of the period: still inside.
#guard counts (date 2027 3 1)
  { civilAction := 1, commenced := date 2018 1 5, ended := some (date 2020 3 1),
    finallyDeterminedAdversely := true }
#guard !counts (date 2027 3 1)
  { civilAction := 1, commenced := date 2018 1 5, ended := some (date 2020 2 29),
    finallyDeterminedAdversely := true }
-- (B): two years to the day is "at least two years"; a day short is not.
#guard s11_054_1B (date 2027 3 1) { civilAction := 1, commenced := date 2025 3 1 }
#guard !s11_054_1B (date 2027 3 1) { civilAction := 1, commenced := date 2025 3 2 }
#guard !s11_054_1B (date 2027 3 1)
  { civilAction := 1, commenced := date 2022 3 1,
    broughtToTrialOrHearing := some (date 2023 3 1) }
#guard !counts (date 2027 3 1) { lost 2024 with smallClaimsCourt := true }

/-- The six proceedings the court of appeals counted in *Serafine*: an appeal
and a petition for review from one judgment, a federal suit and its appeal, and
two mandamus petitions. -/
def serafineList : List Litigation :=
  [{ lost 2022 with kind := .appeal, civilAction := 1 },
   { lost 2023 with kind := .appeal, civilAction := 1, reviewDenialOnly := true },
   { lost 2023 with kind := .originalProceeding, civilAction := 1 },
   { lost 2022 with civilAction := 2 },
   { lost 2023 with kind := .appeal, civilAction := 2 },
   { lost 2024 with kind := .originalProceeding, civilAction := 2 }]

-- Four "litigations", not six, so the ground of § 11.054(1) fails.
#guard (civilActions serafineList).length = 4
#guard !s11_054_1 (date 2027 3 1) serafineList
-- A denied petition for review is, by itself, no adverse determination.
#guard !counts (date 2027 3 1) { lost 2024 with kind := .appeal, reviewDenialOnly := true }
-- The suit was lost before the seven years began; its appeal kept the action pending in them.
#guard countsAction (date 2027 3 1)
  [{ civilAction := 1, commenced := date 2018 1 5, ended := some (date 2019 6 1),
     finallyDeterminedAdversely := true },
   { civilAction := 1, commenced := date 2019 7 1, ended := some (date 2021 5 1),
     kind := .appeal, reviewDenialOnly := true }]
-- Heard in 2023: the action has not waited two years untried, though its appeal has.
#guard !countsAction (date 2027 3 1)
  [{ civilAction := 1, commenced := date 2022 3 1, ended := some (date 2023 3 1),
     broughtToTrialOrHearing := some (date 2023 3 1) },
   { civilAction := 1, commenced := date 2023 4 1, kind := .appeal }]
-- Suit won, an interlocutory appeal in it lost: the action was not lost.
#guard !countsAction (date 2027 3 1)
  [{ lost 2024 with finallyDeterminedAdversely := false },
   { lost 2024 with kind := .appeal, ended := some (date 2024 6 1) }]
-- The same, but that appeal was found frivolous: the action counts under (C).
#guard countsAction (date 2027 3 1)
  [{ lost 2024 with finallyDeterminedAdversely := false },
   { lost 2024 with kind := .appeal, ended := some (date 2024 6 1), foundFrivolous := true }]
-- Lost in a small claims court, then won pro se on appeal: not lost either.
#guard !countsAction (date 2027 3 1)
  [{ lost 2024 with smallClaimsCourt := true },
   { lost 2025 with kind := .appeal, civilAction := 2024, finallyDeterminedAdversely := false }]
-- Lost after a hearing, the appeal still pending: not yet finally determined.
#guard !countsAction (date 2027 3 1)
  [{ lost 2025 with broughtToTrialOrHearing := some (date 2025 11 1) },
   { civilAction := 2025, kind := .appeal, commenced := date 2026 1 5 }]
-- Dismissed in eleven months with no hearing recorded, the appeal pending two
-- more years: (B) counts the time on appeal.
#guard countsAction (date 2027 3 1)
  [{ civilAction := 1, commenced := date 2024 1 5, ended := some (date 2024 12 1) },
   { civilAction := 1, commenced := date 2025 1 5, kind := .appeal }]
#guard s11_054 {} false
  { motion := date 2027 3 1, noReasonableProbability := true, earlierDeclaration := some .same }
#guard !s11_054 {} false
  { motion := date 2027 3 1, noReasonableProbability := false, earlierDeclaration := some .same }

/-! ## 4. Security and dismissal (§§ 11.055–11.057) -/

/-- § 11.055(a): the court "shall order" security "if the court, after hearing
the evidence on the motion, determines that the plaintiff is a vexatious
litigant". Is the order required? -/
def s11_055a (heard determinesVexatious : Bool) : Bool := heard && determinesVexatious

/-- An expense of the moving defendant. -/
structure Expense where
  /-- "reasonable expenses", "including costs and attorney's fees" -/
  reasonable : Bool
  /-- "incurred in or in connection with a litigation commenced, caused to be
  commenced, maintained, or caused to be maintained by the plaintiff" -/
  fromPlaintiffsLitigation : Bool
  deriving DecidableEq, Repr

/-- § 11.055(c): what the security undertakes to pay. The date by which it is due
is the court's (§ 11.055(b)). -/
def s11_055c (e : Expense) : Bool := e.reasonable && e.fromPlaintiffsLitigation

/-- § 11.056: "The court shall dismiss a litigation as to a moving defendant if a
plaintiff ordered to furnish security does not furnish the security within the
time set by the order." Must it be dismissed by day `asOf`, as to a defendant
who moved? The order's date is included in "within". -/
def s11_056 (movingDefendant ordered : Bool) (due : Day) (furnished : Option Day)
    (asOf : Day) : Bool :=
  movingDefendant && ordered && decide (due < asOf) && !furnished.any (· ≤ due)

/-- § 11.057: "If the litigation is dismissed on its merits, the moving defendant
has recourse to the security furnished by the plaintiff in an amount determined
by the court." No more than was furnished can be reached. -/
def s11_057 (dismissedOnMerits : Bool) (furnished determined : Cents) : Cents :=
  if dismissedOnMerits then min determined furnished else 0

#guard s11_055a true true && !s11_055a true false
#guard s11_055c ⟨true, true⟩ && !s11_055c ⟨false, true⟩ && !s11_055c ⟨true, false⟩
#guard !s11_056 true true (date 2027 3 1) (some (date 2027 3 1)) (date 2027 4 1)
#guard s11_056 true true (date 2027 3 1) (some (date 2027 3 2)) (date 2027 4 1)
#guard !s11_056 true true (date 2027 3 1) none (date 2027 3 1)
#guard !s11_056 false true (date 2027 3 1) none (date 2027 4 1)
#guard s11_057 true 5000_00 9000_00 = 5000_00 && s11_057 false 5000_00 9000_00 = 0

/-! ## 5. The prefiling order (§ 11.101) -/

/-- The courts the subchapter distinguishes, and those it does not name. -/
inductive CourtKind where
  | justice | constitutionalCounty | statutoryCounty | district | business
  | statutoryProbate | appellate | municipal
  deriving DecidableEq, Repr

structure Forum where
  kind : CourtKind
  id : Nat := 0
  deriving DecidableEq, Repr

/-- § 11.101(a): the order may be entered "on its own motion or the motion of any
party" if the court "finds, after notice and hearing as provided by Subchapter
B, that the person is a vexatious litigant". A municipal court is outside the
chapter (§ 11.002(b)). **A choice:** the 90 days of § 11.051 are not read into
this (`CaseLaw.prefilingAfterNinetyDays`). -/
def s11_101a (court : CourtKind) (noticeAndHearing foundVexatious : Bool) : Bool :=
  court != .municipal && noticeAndHearing && foundVexatious

/-- § 11.101(b): "A person who disobeys an order under Subsection (a) is subject
to contempt of court." -/
def s11_101b (disobeys : Bool) : Bool := disobeys

/-- § 11.101(c): "A litigant may appeal from a prefiling order entered under
Subsection (a) designating the person a vexatious litigant." -/
def s11_101c (orderDesignates : Bool) : Bool := orderDesignates

/-- How far an order reaches. -/
inductive Reach where
  | thisCourtOnly
  | everyCourtInState
  /-- Neither (d) nor (e) names the court that entered it. -/
  | notSaid
  deriving DecidableEq, Repr

/-- § 11.101(d): an order "by a justice or constitutional county court applies
only to the court that entered the order". (e): one "by a district court, a
statutory county court, or the business court applies to each court in this
state". The business court is in (e) for orders from September 1, 2025, in
civil actions commenced on or after September 1, 2024 (H.B. 40 §§ 1, 72). § 72
also excepts older actions transferred under Gov't Code § 25A.021; those are not
modelled. -/
def reach (entered : CourtKind) (signed commenced : Day) : Reach :=
  match entered with
  | .justice | .constitutionalCounty => .thisCourtOnly
  | .district | .statutoryCounty => .everyCourtInState
  | .business =>
    if date 2025 9 1 ≤ signed ∧ date 2024 9 1 ≤ commenced then .everyCourtInState else .notSaid
  | .statutoryProbate | .appellate | .municipal => .notSaid

structure Order where
  entered : Forum
  signed : Day
  /-- When the civil action the order was entered in was commenced. -/
  commenced : Day
  deriving DecidableEq, Repr

/-- Is `target` a "court to which the order applies"? Never a municipal court
(§ 11.002(b)). `none`: the text does not say. -/
def appliesTo (o : Order) (target : Forum) : Option Bool :=
  if target.kind == .municipal then some false
  else match reach o.entered.kind o.signed o.commenced with
    | .thisCourtOnly => some (decide (target = o.entered))
    | .everyCourtInState => some true
    | .notSaid => none

def districtOrder : Order :=
  { entered := ⟨.district, 1⟩, signed := date 2027 1 4, commenced := date 2026 1 5 }
def justiceOrder : Order :=
  { entered := ⟨.justice, 2⟩, signed := date 2027 1 4, commenced := date 2026 1 5 }

#guard s11_101a .district true true && !s11_101a .district false true
#guard !s11_101a .municipal true true
#guard s11_101b true && s11_101c true
#guard appliesTo districtOrder ⟨.appellate, 9⟩ == some true
#guard appliesTo districtOrder ⟨.municipal, 9⟩ == some false
#guard appliesTo justiceOrder ⟨.justice, 2⟩ == some true
#guard appliesTo justiceOrder ⟨.justice, 3⟩ == some false
#guard reach .business (date 2027 1 4) (date 2024 8 31) = .notSaid
#guard reach .business (date 2027 1 4) (date 2024 9 1) = .everyCourtInState

/-! ## 6. Permission (§ 11.102) -/

/-- Who may give permission. -/
inductive Approver where
  /-- (a)(1): "the local administrative judge of the type of court in which the
  vexatious litigant intends to file". -/
  | localAdministrativeJudge (ofType : CourtKind)
  /-- (a)(2): "the local administrative district judge of the county". -/
  | localAdministrativeDistrictJudge
  deriving DecidableEq, Repr

/-- § 11.102(a): (2) for a justice or constitutional county court, (1) otherwise.
For an appellate court (1) is taken at its word (`CaseLaw.appellatePermission`). -/
def s11_102a (target : CourtKind) : Approver :=
  match target with
  | .justice | .constitutionalCounty => .localAdministrativeDistrictJudge
  | k => .localAdministrativeJudge k

/-- § 11.102(b): the litigant "shall provide a copy of the request to all
defendants named in the proposed litigation". -/
def s11_102b (named sentTo : List Nat) : Bool := named.all (sentTo.contains ·)

/-- § 11.102(c): the judge may decide "with or without a hearing"; if one is
necessary, "may require" notice to all named defendants. May notice be
required? -/
def s11_102c (hearingNecessary : Bool) : Bool := hearingNecessary

/-- § 11.102(d): permission "only if it appears to the judge that the litigation:
(1) has merit; and (2) has not been filed for the purposes of harassment or
delay". May it be granted? -/
def s11_102d (hasMerit forHarassment forDelay : Bool) : Bool :=
  hasMerit && !forHarassment && !forDelay

/-- § 11.102(e): the judge "may condition permission on the furnishing of
security for the benefit of the defendant". -/
inductive Decision where
  | granted | grantedOnSecurity | denied
  deriving DecidableEq, Repr

/-- § 11.102(f): a decision "denying a litigant permission" or "conditioning
permission" on security "is not grounds for appeal". Is the decision one of
those? Of a plain grant (f) says nothing. -/
def s11_102fNoAppeal (d : Decision) : Bool := d != .granted

/-- § 11.102(f): "The denial of a writ of mandamus by the court of appeals is not
grounds for appeal to the supreme court or court of criminal appeals." -/
def s11_102fAppealFromDenialOfWrit : Bool := false

/-- § 11.102(f): "except that the litigant may apply for a writ of mandamus with
the court of appeals not later than the 30th day after the date of the
decision". (f) gives this for a denial or a condition, not a plain grant. -/
def s11_102fMandamus (holiday : Holidays) (d : Decision) (decided applied : Day) : Bool :=
  d != .granted && decide (applied ≤ lastDayAfter holiday decided 30)

#guard s11_102a .justice = .localAdministrativeDistrictJudge
#guard s11_102a .district = .localAdministrativeJudge .district
#guard s11_102b [1, 2] [2, 1] && !s11_102b [1, 2] [1]
#guard s11_102c true && !s11_102c false
#guard s11_102d true false false && !s11_102d true false true && !s11_102d false false false
#guard s11_102fNoAppeal .denied && s11_102fNoAppeal .grantedOnSecurity && !s11_102fNoAppeal .granted
#guard !s11_102fAppealFromDenialOfWrit
-- Decided Monday 1 March 2027: the 30th day is Wednesday 31 March.
#guard s11_102fMandamus noHolidays .denied (date 2027 3 1) (date 2027 3 31)
#guard !s11_102fMandamus noHolidays .denied (date 2027 3 1) (date 2027 4 1)
#guard !s11_102fMandamus noHolidays .granted (date 2027 3 1) (date 2027 3 2)

/-! ## 7. The clerk, and mistaken filings (§§ 11.103, 11.1035) -/

inductive FilingKind where
  | litigation | originalProceeding | appeal | otherClaim
  | appealFromPrefilingOrder
  /-- "a timely filed writ of mandamus under Section 11.102" -/
  | mandamus11_102
  deriving DecidableEq, Repr

structure Presented where
  kind : FilingKind
  proSe : Bool := true
  /-- By a vexatious litigant "subject to a prefiling order under Section 11.101". -/
  subjectToOrder : Bool := true
  /-- "an order from the appropriate local administrative judge ... permitting
  the filing" -/
  permitted : Bool := false
  /-- The clerk is a clerk of a court of appeals. -/
  courtOfAppealsClerk : Bool := false
  /-- The mandamus is "timely filed". -/
  timely : Bool := false
  deriving DecidableEq, Repr

/-- § 11.103(d): "A clerk of a court of appeals may file an appeal from a
prefiling order ... or a timely filed writ of mandamus under Section 11.102." -/
def s11_103d (p : Presented) : Bool :=
  p.courtOfAppealsClerk &&
    (p.kind == .appealFromPrefilingOrder || (p.kind == .mandamus11_102 && p.timely))

/-- § 11.103(a), read literally: "Except as provided by Subsection (d), a clerk
of a court may not file a litigation, original proceeding, appeal, or other
claim presented, pro se, by a vexatious litigant subject to a prefiling order
under Section 11.101 unless the litigant obtains an order". It says "a clerk of
a court", not of a court the order applies to. -/
def s11_103aLiteral (p : Presented) : Bool :=
  !(p.proSe && p.subjectToOrder) || p.permitted || s11_103d p

/-- May the clerk file it? **A choice:** the bar reaches only a court the order
applies to (`CaseLaw.clerkBarBeyondOrder`). -/
def clerkMayFile (orderAppliesToCourt : Bool) (p : Presented) : Bool :=
  !orderAppliesToCourt || s11_103aLiteral p

/-- § 11.103(c): after an order permitting the filing, "the litigation remains
stayed and the defendant need not plead until the 10th day after the date the
defendant is served with a copy of the order". May the defendant be required to
plead on `d`? -/
def s11_103c (served : Option Day) (d : Day) : Bool := served.any (·.plus 10 ≤ d)

#guard !clerkMayFile true { kind := .appeal }
#guard clerkMayFile true { kind := .appeal, permitted := true }
#guard clerkMayFile true { kind := .appeal, proSe := false }
#guard clerkMayFile true { kind := .appealFromPrefilingOrder, courtOfAppealsClerk := true }
#guard !clerkMayFile true { kind := .mandamus11_102, courtOfAppealsClerk := true }
#guard !s11_103c (some (date 2027 3 1)) (date 2027 3 10)
#guard s11_103c (some (date 2027 3 1)) (date 2027 3 11) && !s11_103c none (date 2030 1 1)

/-- § 11.1035(a): if the clerk "mistakenly files" pro se litigation without the
order, "any party may file with the clerk and serve on the plaintiff and the
other parties" a notice. May a party file one? -/
def s11_1035a (mistakenlyFiled isParty : Bool) : Bool := mistakenlyFiled && isParty

/-- § 11.1035(b): "Not later than the next business day after the date the clerk
receives notice ... the clerk shall notify the court". -/
def s11_1035bClerkDue (holiday : Holidays) (received : Day) : Day :=
  plusBusinessDays holiday received 1

/-- Where a mistakenly filed litigation stands. -/
inductive MistakenFiling where
  | stayed | dismissalRequired | permitted
  deriving DecidableEq, Repr

/-- § 11.1035(b): the court "shall immediately stay the litigation and shall
dismiss the litigation unless the plaintiff, not later than the 10th day after
the date the notice is filed, obtains an order". Its standing on day `asOf`,
once the court has the clerk's notice. **A choice:** "the notice" that is
"filed" is the one of (a) (`CaseLaw.whichNoticeStartsCure`). -/
def s11_1035b (holiday : Holidays) (noticeFiled : Day) (orderObtained : Option Day)
    (asOf : Day) : MistakenFiling :=
  let last := lastDayAfter holiday noticeFiled 10
  if orderObtained.any (fun o => o ≤ last && o ≤ asOf) then .permitted
  else if asOf ≤ last then .stayed else .dismissalRequired

/-- § 11.1035(c): "An order dismissing litigation that was mistakenly filed by a
clerk may not be appealed." -/
def s11_1035cAppealable : Bool := false

#guard s11_1035a true true && !s11_1035a true false
-- Received Friday 5 March 2027: due Monday the 8th.
#guard s11_1035bClerkDue noHolidays (date 2027 3 5) = date 2027 3 8
-- Notice filed Wednesday 3 March: the 10th day is Saturday the 13th, so Monday the 15th.
#guard s11_1035b noHolidays (date 2027 3 3) (some (date 2027 3 15)) (date 2027 4 1) = .permitted
#guard s11_1035b noHolidays (date 2027 3 3) (some (date 2027 3 16)) (date 2027 4 1)
  = .dismissalRequired
#guard s11_1035b noHolidays (date 2027 3 3) none (date 2027 3 15) = .stayed
-- An order not yet signed on the day asked about leaves the case stayed.
#guard s11_1035b noHolidays (date 2027 3 3) (some (date 2027 3 12)) (date 2027 3 8) = .stayed
#guard !s11_1035cAppealable

/-! ## 8. The state list (§ 11.104) -/

/-- § 11.104(a): the clerk sends the Office of Court Administration a copy "not
later than the 30th day after the date the prefiling order is signed". -/
def s11_104aDue (holiday : Holidays) (signed : Day) : Day := lastDayAfter holiday signed 30

/-- § 11.104(b): "On request of a person designated a vexatious litigant, the
list shall indicate whether the person ... has filed an appeal of that
designation." What the list says about an appeal; `none` if no one asked, when
it need say nothing. -/
def s11_104b (requested appealed : Bool) : Option Bool :=
  if requested then some appealed else none

/-- Who sends the Office a paper. -/
inductive OrderSource where
  | courtThatEntered | appellateCourt | other
  deriving DecidableEq, Repr

/-- § 11.104(c): the office "may not remove the name" unless it "receives a
written order from the court that entered the prefiling order or from an
appellate court". -/
def s11_104cMayRemove (writtenOrder : Bool) (source : OrderSource) : Bool :=
  writtenOrder && source != .other

/-- § 11.104(c): "An order of removal affects only a prefiling order entered ...
by the same court", and a reversal "affects only the validity of an order entered
by the reversed court". The courts whose orders keep the name listed after an
order of removal or reversal concerning `court`
(`CaseLaw.appellateRemovalOrder`). -/
def s11_104cRemaining (ordersBy : List Nat) (court : Nat) : List Nat :=
  ordersBy.filter (· != court)

#guard s11_104aDue noHolidays (date 2027 3 1) = date 2027 3 31
#guard s11_104b true false == some false && s11_104b false true == none
#guard s11_104cMayRemove true .appellateCourt && !s11_104cMayRemove false .courtThatEntered
#guard !s11_104cMayRemove true .other
#guard s11_104cRemaining [1, 2] 1 = [2]

/-! ## 9. Fraudulent documents: the prohibitions (§§ 12.001, 12.002(a)–(a-2), (c)) -/

/-- § 12.002(a): "make, present, or use". -/
inductive DocumentAct where
  | make | present | use
  deriving DecidableEq, Repr

/-- § 12.002(a)(1): what the document is. "Court record" is Penal Code § 37.01's;
a "lien" is "a claim in property for the payment of a debt and includes a
security interest" (§ 12.001(1), (3)). -/
inductive Falsity where
  | fraudulentCourtRecord
  | fraudulentLienOrClaim
  | neither
  deriving DecidableEq, Repr

/-- § 12.002(a)(3). -/
inductive Harm where
  | physicalInjury | financialInjury | mentalAnguishOrEmotionalDistress
  deriving DecidableEq, Repr

structure Conduct where
  act : Option DocumentAct
  document : Falsity
  /-- (1) "knowledge that the document or other record is" that. -/
  knows : Bool
  /-- (2) "intent that the document or other record be given the same legal
  effect as a court record or document of a court ... evidencing a valid lien or
  claim". **A choice:** "evidencing ..." limits "a court record" too
  (`CaseLaw.legalEffectNeedsLien`). -/
  intendsLegalEffect : Bool
  /-- (3) the harms the actor intends another to suffer. -/
  intendedHarms : List Harm
  /-- (c): "A person claiming a lien under Chapter 53, Property Code", for a
  document used "in connection with the assertion of the claim". -/
  ch53Claimant : Bool := false
  /-- (c): "acts with intent to defraud". -/
  intentToDefraud : Bool := false
  deriving DecidableEq, Repr

/-- § 12.002(a): an act, with (1), (2) and (3) together. -/
def violatesA (c : Conduct) : Bool :=
  c.act.isSome && c.document != .neither && c.knows && c.intendsLegalEffect &&
    !c.intendedHarms.isEmpty

/-- § 12.002(c): a ch. 53 lien claimant "is not liable under this section ...
unless the person acts with intent to defraud", for causes of action accruing on
or after September 1, 2009. The intent is needed on top of (a). -/
def exemptC (ch53Claimant intentToDefraud : Bool) (accrued : Day) : Bool :=
  decide (date 2009 9 1 ≤ accrued) && ch53Claimant && !intentToDefraud

/-- What (a-1) names. -/
inductive Paper where
  | abstractOfJudgment
  /-- "an instrument concerning real or personal property" -/
  | propertyInstrument
  | financingStatement
  | other
  deriving DecidableEq, Repr

inductive FiledWith where
  | court
  /-- In Texas the county clerk records instruments (Prop. Code § 11.004), so
  this is also "the office designated for the filing or recording of a record of
  a mortgage" of Bus. & Com. Code § 9.501(a)(1). -/
  | countyClerk
  /-- § 9.501(a)(2), (b): "the office of the Secretary of State". -/
  | secretaryOfState
  | elsewhere
  deriving DecidableEq, Repr

/-- § 12.001(2-a): "'Filing office' has the meaning assigned by Section 9.102,
Business & Commerce Code", which is "an office designated in Section 9.501 as the
place to file a financing statement" (§ 9.102(a)(37)). § 9.501 designates the
real property records office for some statements and the Secretary of State for
the rest. **A choice:** each is a filing office whatever the particular
statement covers (`CaseLaw.whichFilingOffice`). -/
def isFilingOffice : FiledWith → Bool
  | .countyClerk | .secretaryOfState => true
  | .court | .elsewhere => false

/-- What a financing statement covers, as § 9.501(a) sorts it. -/
inductive Collateral where
  /-- (a)(1)(A): "as-extracted collateral or timber to be cut". -/
  | asExtractedOrTimber
  /-- (a)(1)(B): "filed as a fixture filing and the collateral is goods that are
  or are to become fixtures". -/
  | fixtureFiling
  /-- (a)(2): "all other cases". -/
  | otherCollateral
  deriving DecidableEq, Repr

/-- § 9.501: the office in which to file this statement to perfect. (b): for "a
transmitting utility" it is the Secretary of State whatever is covered. -/
def s9_501 (transmittingUtility : Bool) (c : Collateral) : FiledWith :=
  if transmittingUtility then .secretaryOfState
  else match c with
    | .asExtractedOrTimber | .fixtureFiling => .countyClerk
    | .otherCollateral => .secretaryOfState

/-- (a-2)(1), (2): what the statement in the document indicates. -/
inductive InmateStatement where
  | filerIsInmate | filingForInmate
  deriving DecidableEq, Repr

structure Filing where
  paper : Paper
  office : FiledWith
  /-- The day it was presented for recording. -/
  presented : Day
  /-- (a-1)(1), § 12.001(2-c): "a person housed in a secure correctional
  facility". -/
  filerIsInmate : Bool := false
  /-- (a-1)(2): "licensed or regulated under Title 11, Insurance Code". -/
  title11 : Bool := false
  /-- (a-1)(2): filing on behalf of a person who is an inmate. -/
  forAnInmate : Bool := false
  /-- (a-1)(2): the filer "knows" that. -/
  knowsPrincipalIsInmate : Bool := false
  statement : Option InmateStatement := none
  ch53Claimant : Bool := false
  intentToDefraud : Bool := false
  deriving DecidableEq, Repr

/-- "an abstract of a judgment or an instrument ... with a court or county clerk,
or a financing statement with a filing office". A county clerk is a "filing
office" too (`isFilingOffice`). -/
def reachedByA1 (p : Paper) (o : FiledWith) : Bool :=
  match p with
  | .abstractOfJudgment | .propertyInstrument => o == .court || o == .countyClerk
  | .financingStatement => isFilingOffice o
  | .other => false

/-- (a-1)(1) or (2). The Title 11 words are in (2) only. -/
def personInA1 (f : Filing) : Bool :=
  f.filerIsInmate || (!f.title11 && f.forAnInmate && f.knowsPrincipalIsInmate)

/-- § 12.002(a-1), (a-2). No knowledge of falsity and no intent is asked.
**A choice:** either statement of (a-2) serves, whichever case fits
(`CaseLaw.statementMustMatch`). -/
def violatesA1 (f : Filing) : Bool :=
  decide (date 2007 9 1 ≤ f.presented) && reachedByA1 f.paper f.office && personInA1 f &&
    f.statement.isNone

/-- Liability for an (a) violation: (a), less the (c) exception. -/
def liableA (accrued : Day) (c : Conduct) : Bool :=
  violatesA c && !exemptC c.ch53Claimant c.intentToDefraud accrued

/-- Liability for an (a-1) violation. **A choice:** filing is "presentation, or
use", so (c) reaches it too (`CaseLaw.ch53ReachesFiling`). -/
def liableA1 (accrued : Day) (f : Filing) : Bool :=
  violatesA1 f && !exemptC f.ch53Claimant f.intentToDefraud accrued

def fakeLien : Conduct :=
  { act := some .present, document := .fraudulentLienOrClaim, knows := true,
    intendsLegalEffect := true, intendedHarms := [.financialInjury] }

#guard liableA (date 2027 1 4) fakeLien
#guard !liableA (date 2027 1 4) { fakeLien with knows := false }
#guard !liableA (date 2027 1 4) { fakeLien with intendsLegalEffect := false }
#guard !liableA (date 2027 1 4) { fakeLien with intendedHarms := [] }
#guard !liableA (date 2027 1 4) { fakeLien with ch53Claimant := true }
#guard liableA (date 2027 1 4) { fakeLien with ch53Claimant := true, intentToDefraud := true }
#guard liableA (date 2009 8 31) { fakeLien with ch53Claimant := true }

def inmateFiling : Filing :=
  { paper := .financingStatement, office := .secretaryOfState, presented := date 2027 1 4,
    filerIsInmate := true }

#guard violatesA1 inmateFiling && !violatesA1 { inmateFiling with statement := some .filerIsInmate }
#guard violatesA1 { inmateFiling with office := .countyClerk }
#guard !violatesA1 { inmateFiling with office := .court }
#guard violatesA1 { inmateFiling with paper := .propertyInstrument, office := .countyClerk }
#guard !violatesA1 { inmateFiling with paper := .propertyInstrument }
#guard s9_501 false .fixtureFiling = .countyClerk && s9_501 true .fixtureFiling = .secretaryOfState
#guard s9_501 false .otherCollateral = .secretaryOfState
#guard violatesA1 { inmateFiling with title11 := true }
#guard !violatesA1 { inmateFiling with filerIsInmate := false, forAnInmate := true }
#guard violatesA1
  { inmateFiling with filerIsInmate := false, forAnInmate := true, knowsPrincipalIsInmate := true }

/-! ## 10. Damages and who may sue (§§ 12.002(b), 12.003) -/

/-- § 12.002(b). -/
structure Recovery where
  damages : Cents
  courtCosts : Cents
  attorneysFees : Cents
  exemplary : Cents
  deriving DecidableEq, Repr

/-- What chapter 41 asks before exemplary damages are given under
§ 12.002(b)(4), and what it limits them by. "This chapter establishes the
maximum damages that may be awarded in an action subject to this chapter,
including an action for which damages are awarded under another law of this
state" (§ 41.002(b)); § 41.002(d) does not except chapter 12. -/
structure Chapter41 where
  /-- § 41.003(c): "the claimant proves by clear and convincing evidence that
  the damages result from the specified circumstances or culpable mental state"
  that § 12.002 states. -/
  proved : Bool
  /-- What § 41.008 reads: the economic and noneconomic damages found, the
  conduct of (c) described as a felony (among it forgery, (c)(8), and fraudulent
  securing of document execution, (c)(11)) and the methamphetamine of (f). No
  default: the cap is measured by these findings, which the `actual` damages of
  § 12.002(b)(1) do not split into economic and noneconomic. -/
  cap : ExemplaryDamagesCap.Claim
  /-- § 41.004(b): "a claimant who elects to have his recovery multiplied under
  another statute". -/
  electsMultipliedRecovery : Bool := false
  deriving DecidableEq, Repr

/-- § 12.002(b): the violator "is liable to each injured person for: (1) the
greater of: (A) $10,000; or (B) the actual damages caused by the violation; (2)
court costs; (3) reasonable attorney's fees; and (4) exemplary damages in an
amount determined by the court." For one injured person and one violation
(`CaseLaw.minimumPerViolation`). `exemplary` is the amount the court would give;
chapter 41 allows it only on the proof of § 41.003(c), never to a claimant who
elects multiplied recovery (§ 41.004(b)), and up to the cap of § 41.008(b)
unless (c) or (f) removes it, by § 41.002(b). § 41.004(a)'s "damages other than
nominal damages" are always there, (1) being at least $10,000, which is not
exemplary damages. -/
def s12_002b (actual costs reasonableFees exemplary : Cents) (x : Chapter41) : Recovery :=
  { damages := max 10000_00 actual, courtCosts := costs, attorneysFees := reasonableFees,
    exemplary :=
      if x.proved && !x.electsMultipliedRecovery then ExemplaryDamagesCap.limited x.cap exemplary
      else 0 }

/-- No proof under § 41.003(c), and no findings. -/
def noProof : Chapter41 := { proved := false, cap := { findings := { economic := 0 } } }

#guard (s12_002b 0 400_00 2000_00 0 noProof).damages = 10000_00
#guard (s12_002b 25000_00 0 0 1_00 noProof).damages = 25000_00
-- Nothing exemplary without the proof.
#guard (s12_002b 25000_00 0 0 1_000_000_00 noProof).exemplary = 0
-- Proved, with no damages found to measure by: $200,000 of the court's $1,000,000.
#guard (s12_002b 0 0 0 1_000_000_00
  { proved := true, cap := { findings := { economic := 0 } } }).exemplary = 200_000_00
-- $300,000 economic and $100,000 noneconomic: 2 × $300,000 + $100,000.
#guard (s12_002b 400_000_00 0 0 1_000_000_00
  { proved := true,
    cap := { findings := { economic := 300_000_00, noneconomic := 100_000_00 } } }).exemplary
  = 700_000_00
-- The violation is forgery committed intentionally, a felony: no cap.
#guard (s12_002b 0 0 0 1_000_000_00
  { proved := true,
    cap := { findings := { economic := 0 },
             conduct := some { item := .c8, grade := .stateJail, mental := .intentional } } }).exemplary
  = 1_000_000_00
-- Proved, but recovery multiplied under another statute was elected: nothing.
#guard (s12_002b 25000_00 0 0 1_000_000_00
  { proved := true, cap := { findings := { economic := 0 } },
    electsMultipliedRecovery := true }).exemplary = 0

/-- § 12.003(a)(1)–(6) are officials; (7), (8) private persons. -/
inductive Suitor where
  | attorneyGeneral | districtAttorney | criminalDistrictAttorney
  | countyAttorneyWithFelonyResponsibilities | countyAttorney | municipalAttorney
  /-- "the person against whom the judgment is rendered" -/
  | judgmentDebtor
  | obligorOrDebtor
  /-- "a person who owns an interest in the real or personal property" -/
  | propertyOwner
  /-- Anyone else, injured or not. -/
  | otherPerson
  deriving DecidableEq, Repr

/-- What the action is about. -/
inductive ActionSubject where
  | fraudulentJudgmentLien
  /-- Another fraudulent lien or claim against property. -/
  | otherFraudulentLienOrClaim
  /-- Not a fraudulent lien or claim: say, a genuine instrument an inmate filed
  without the (a-2) statement. (An (a) violation always needs the intent of
  (a)(2).) -/
  | otherRecord
  deriving DecidableEq, Repr

/-- § 12.003(a): who "may bring an action to enjoin violation of this chapter or
to recover damages". (8) covers a judgment lien too, being a lien against
property. -/
def s12_003a (s : Suitor) (a : ActionSubject) : Bool :=
  match s with
  | .attorneyGeneral | .districtAttorney | .criminalDistrictAttorney
  | .countyAttorneyWithFelonyResponsibilities | .countyAttorney | .municipalAttorney => true
  | .judgmentDebtor => a == .fraudulentJudgmentLien
  | .obligorOrDebtor | .propertyOwner => a != .otherRecord
  | .otherPerson => false

#guard s12_003a .municipalAttorney .otherRecord
#guard s12_003a .judgmentDebtor .fraudulentJudgmentLien
#guard !s12_003a .judgmentDebtor .otherFraudulentLienOrClaim
#guard s12_003a .propertyOwner .fraudulentJudgmentLien && !s12_003a .otherPerson .otherRecord

/-- § 12.003(b): no "duty to disclose" a record that is "fraudulent, as described
by Section 51.901(c)", purporting to create a lien against or assert a claim to
real property, "in connection with a sale, conveyance, mortgage, or other
transfer". Is the duty negated? -/
def s12_003bNoDuty (fraudulentAsDescribed claimsRealProperty inConnectionWithTransfer : Bool) :
    Bool :=
  fraudulentAsDescribed && claimsRealProperty && inConnectionWithTransfer

/-- § 12.003(c): a purported judgment lien, or a document establishing or
purporting to establish one, "against property in this state", "issued or
purportedly issued by a court or a purported court other than a court
established under the laws of this state or the United States, is void". -/
def s12_003cVoid (judgmentLienDocument againstTexasProperty courtOfTexasOrUS : Bool) : Bool :=
  judgmentLienDocument && againstTexasProperty && !courtOfTexasOrUS

#guard s12_003bNoDuty true true true && !s12_003bNoDuty true true false
#guard s12_003cVoid true true false && !s12_003cVoid true true true && !s12_003cVoid true false false

/-! ## 11. Venue, fees, costs, other law (§§ 12.004–12.007) -/

/-- § 12.004: "may be brought in any district court in the county in which the
recorded document is recorded or in which the real property is located". Is the
county one the section names? -/
def s12_004 (county : String) (recordedIn propertyIn : Option String) : Bool :=
  recordedIn == some county || propertyIn == some county

/-- § 12.005(a): the filing fee "is the fee that generally applies to the filing
of a civil case". ((b) and (d) are repealed.) -/
def s12_005a (civilFee : Cents) : Cents := civilFee

/-- § 12.005(c): a plaintiff "unable to pay the filing fee and fee for service of
notice may file ... an affidavit of inability to pay". -/
def s12_005c (unableToPay : Bool) : Bool := unableToPay

/-- § 12.006(a): the court "shall award the plaintiff the costs of bringing the
action if: (1) the plaintiff prevails; and (2) the court finds that the
defendant, at the time the defendant caused the recorded document to be recorded
or filed, knew or should have known" it is fraudulent as Gov't Code § 51.901(c)
describes. -/
def s12_006a (prevails knewThen shouldHaveKnownThen : Bool) : Bool :=
  prevails && (knewThen || shouldHaveKnownThen)

/-- § 12.006(b): costs "include all court costs, attorney's fees, and related
expenses of bringing the action, including investigative expenses". No
"reasonable" here, unlike § 12.002(b)(3). -/
def s12_006b (courtCosts attorneysFees relatedExpenses investigative : Cents) : Cents :=
  courtCosts + attorneysFees + relatedExpenses + investigative

/-- § 12.007: "cumulative of other law under which a person may obtain judicial
relief". Having chapter 12 takes nothing from other relief. -/
def s12_007 (reliefUnderOtherLaw _chapter12Available : Bool) : Bool := reliefUnderOtherLaw

#guard s12_004 "Travis" (some "Travis") (some "Hays") && s12_004 "Hays" (some "Travis") (some "Hays")
#guard !s12_004 "Bexar" (some "Travis") (some "Hays")
#guard s12_005a 350_00 = 350_00 && s12_005c true && !s12_005c false
#guard s12_006a true false true && !s12_006a false true true && !s12_006a true false false
#guard s12_006b 400_00 2000_00 100_00 500_00 = 3000_00
#guard s12_007 true true && !s12_007 false true

/-! ## 12. "Fraudulent, as described by" Gov't Code § 51.901(c) -/

structure Instrument where
  /-- (c)(1): "a purported judgment or other document purporting to memorialize
  or evidence an act, an order, a directive, or process" of a court or judicial
  officer. -/
  evidencesCourtAct : Bool := false
  /-- (c)(1)(A), (B): that court is "expressly created or established under the
  constitution or the laws of this state or of the United States". -/
  courtExpresslyEstablished : Bool := false
  /-- (c)(2), (3): "purports to create a lien against or assert a claim to or an
  interest in real or personal property". -/
  lienOrClaim : Bool := false
  /-- (c)(2)(A), negated: "provided for by the constitution or laws". -/
  providedForByLaw : Bool := false
  /-- (c)(2)(B): consent is "required under the laws of this state". -/
  consentRequired : Bool := true
  /-- (c)(2)(B): "implied or express consent or agreement" was given. -/
  consented : Bool := false
  /-- (c)(2)(C), negated: a lien "imposed by a court with jurisdiction". -/
  courtImposed : Bool := false
  /-- (c)(3): "filed by an inmate or on behalf of an inmate". -/
  byOrForInmate : Bool := false
  /-- (c)(4): "purports to convey title to or an interest in real property". -/
  conveysRealProperty : Bool := false
  /-- (c)(4)(A): a conviction under Title 7 or 8, Penal Code, for conduct with
  respect to it. -/
  titleSevenOrEightConviction : Bool := false
  /-- (c)(4)(B): an owner's affidavit under Prop. Code § 5.0206, not timely
  controverted. -/
  uncontrovertedAffidavit : Bool := false
  /-- (c-1)(1): the filer provides a document with the owner's signature. -/
  signedSupport : Bool := false
  /-- (c-1)(2): the filer is "engaged solely in the business of providing
  closing, settlement, or other transactional services". -/
  closingBusiness : Bool := false
  /-- (e): the sworn, notarized statement of the obligor, debtor or owner. -/
  sworn51_901e : Bool := false
  deriving DecidableEq, Repr

/-- § 51.901(c)(2), read literally: (A), "or" (B), "or" (C), any one. -/
def s51_901c2 (i : Instrument) : Bool :=
  i.lienOrClaim &&
    (!i.providedForByLaw || (i.consentRequired && !i.consented) || !i.courtImposed)

/-- § 51.901(c): presumed fraudulent, under (1), (2), (3) (unless rebutted under
(e)) or (4). -/
def presumedFraudulent (i : Instrument) : Bool :=
  (i.evidencesCourtAct && !i.courtExpresslyEstablished) || s51_901c2 i ||
    (i.lienOrClaim && i.byOrForInmate && !i.sworn51_901e) ||
    (i.conveysRealProperty && (i.titleSevenOrEightConviction || i.uncontrovertedAffidavit))

/-- § 51.901(c-1): "presumed to not be fraudulent if the prospective filer" does
(1) or is (2). -/
def presumedNotFraudulent (i : Instrument) : Bool := i.signedSupport || i.closingBusiness

#guard presumedFraudulent { evidencesCourtAct := true }
#guard !presumedFraudulent { evidencesCourtAct := true, courtExpresslyEstablished := true }
#guard !presumedFraudulent
  { lienOrClaim := true, providedForByLaw := true, consented := true, courtImposed := true }
#guard presumedFraudulent
  { conveysRealProperty := true, uncontrovertedAffidavit := true }
#guard presumedNotFraudulent { signedSupport := true } && !presumedNotFraudulent {}

/-! ## 13. Chapter 27: purpose and construction (§§ 27.002, 27.011) -/

/-- What § 27.002 names. -/
inductive Aim where
  | petition | speakFreely | associateFreely | participateInGovernment
  | fileMeritoriousSuits
  deriving DecidableEq, Repr

/-- § 27.002: "to encourage and safeguard the constitutional rights of persons to
petition, speak freely, associate freely, and otherwise participate in
government to the maximum extent permitted by law and, at the same time, protect
the rights of a person to file meritorious lawsuits for demonstrable injury." -/
def s27_002 : List Aim :=
  [.petition, .speakFreely, .associateFreely, .participateInGovernment, .fileMeritoriousSuits]

/-- Why the movant's conduct is said to be unlawful. -/
inductive Unlawfulness where
  | notAlleged
  /-- Unlawful only if the plaintiff is right on the merits, as where the suit
  says the statute the movant relied on is unconstitutional. -/
  | turnsOnMerits
  /-- "certain alleged criminal conduct, such as assault and stalking"
  (*Weldon*, n.13). -/
  | allegedCriminalConduct
  deriving DecidableEq, Repr

/-- Step one of § 27.005(b), with the purposes adding no condition to it.
Unlawfulness that turns on the merits waits for § 27.005(c) and (d), and the
merit of the suit "generally is not relevant at the first step"
(`CaseLaw.purposeAtStepOne_ruling`, *Weldon v. Lilith Fund*). **A choice:**
alleged criminal conduct does not fail step one either, since § 27.005(b) states
no such exception. *Weldon* took no position on that, and some courts of appeals
hold otherwise (`CaseLaw.criminalConductAtStepOne`). -/
def stepOne (s : TcpaMotionTimeline.Showing) (_conduct : Unlawfulness) (_suitHasMerit : Bool) :
    Bool :=
  TcpaMotionTimeline.s005b s

/-- The other reading, for contrast: suits on alleged criminal conduct are
outside the chapter. -/
def stepOneCrimeOutside (s : TcpaMotionTimeline.Showing) (conduct : Unlawfulness) : Bool :=
  TcpaMotionTimeline.s005b s && conduct != .allegedCriminalConduct

/-- § 27.011(a): the chapter "does not abrogate or lessen any other defense,
remedy, immunity, or privilege". Whether one is available does not turn on the
motion. ((b), liberal construction, computes nothing.) -/
def s27_011a (availableUnderOtherLaw _tcpaMotionDenied : Bool) : Bool := availableUnderOtherLaw

#guard s27_002.length = 5
#guard stepOne { petition := true } .turnsOnMerits true
#guard !stepOne {} .notAlleged false
#guard stepOne { petition := true } .allegedCriminalConduct true
#guard !stepOneCrimeOutside { petition := true } .allegedCriminalConduct
#guard s27_011a true true && !s27_011a false true

/-! ## 14. Statements and proofs -/

def cites : List (Code × String) :=
  [(.CP, "11.001"), (.CP, "11.002"), (.CP, "11.051"), (.CP, "11.052"), (.CP, "11.053"),
   (.CP, "11.054"), (.CP, "11.055"), (.CP, "11.056"), (.CP, "11.057"), (.CP, "11.101"),
   (.CP, "11.102"), (.CP, "11.103"), (.CP, "11.1035"), (.CP, "11.104"), (.CP, "12.001"),
   (.CP, "12.002"), (.CP, "12.003"), (.CP, "12.004"), (.CP, "12.005"), (.CP, "12.006"),
   (.CP, "12.007"), (.CP, "27.002"), (.CP, "27.005"), (.CP, "27.011"), (.CP, "1.002"),
   (.CP, "41.002"), (.CP, "41.003"), (.CP, "41.004"), (.CP, "41.008"), (.GV, "27.060"), (.GV, "51.901"), (.GV, "311.014"),
   (.PE, "37.01"), (.BC, "9.102"), (.BC, "9.501"), (.PR, "11.004")]

#guard citesExist cites

/-- **For a plaintiff, § 11.002(a) takes nothing away**: a "plaintiff" is pro se
already, and a pro se attorney is within the chapter. -/
theorem attorney_clause_idle (f : Filer) (h : isPlaintiff f = true) :
    chapterApplies f false = true := by
  simp [isPlaintiff] at h
  simp [chapterApplies, h.2]

/-- **An entity or a represented person is never found vexatious** here. -/
theorem only_pro_se_individuals (f : Filer) (m : Bool) (g : Grounds)
    (h : isPlaintiff f = false) : s11_054 f m g = false := by
  simp [s11_054, h]

/-- **No finding without the probability showing**, however long the record. -/
theorem probability_needed (f : Filer) (m : Bool) (g : Grounds)
    (h : g.noReasonableProbability = false) : s11_054 f m g = false := by
  simp [s11_054, h]

/-- **An earlier declaration on the same facts needs no count of five.** -/
theorem declaration_alone (g : Grounds) (h : g.earlierDeclaration = some .same) :
    anyGround g = true := by
  simp [anyGround, s11_054_3, h]

/-- **A proceeding in a small claims court, taken alone, never counts.** -/
theorem small_claims_never_counts (m : Day) (l : Litigation) (h : l.smallClaimsCourt = true) :
    counts m l = false := by
  simp [counts, h]

/-- **A proceeding with nothing else of its action listed** is counted by itself. -/
theorem single_stage_action (m : Day) (l : Litigation) : countsAction m [l] = counts m l := by
  have h : actionDeterminedAdversely [l] = determinedAdversely l := by
    have he : endsNoLater l l = true := by
      unfold endsNoLater
      cases l.ended with
      | none => rfl
      | some x => exact decide_eq_true (Nat.le_refl _)
    simp [actionDeterminedAdversely, he]
  simp [countsAction, counts, actionWaitedTwoYears, h]

/-- **A suit and its appeals count once**: three lost suits, two of them
appealed and lost, are five proceedings but not five litigations. -/
theorem appeals_count_with_their_suit :
    let ls := [lost 2021, { lost 2022 with kind := .appeal, civilAction := 2021 },
      lost 2023, { lost 2024 with kind := .appeal, civilAction := 2023 }, lost 2025]
    s11_054_1 (date 2027 3 1) ls = false ∧ (ls.filter (counts (date 2027 3 1))).length = 5 := by
  decide +kernel

/-- **The two ways of counting an original proceeding differ** on four lost
suits and one lost mandamus petition arising from the fourth. -/
theorem original_proceeding_readings_differ :
    let ls := [lost 2021, lost 2022, lost 2023, lost 2024,
      { lost 2025 with kind := .originalProceeding, civilAction := 2024 }]
    s11_054_1 (date 2027 3 1) ls = true ∧ s11_054_1OriginalsJoined (date 2027 3 1) ls = false := by
  decide +kernel

/-- **Once the due date has passed, security was furnished in time or the case is
dismissed** as to the moving defendant. -/
theorem security_or_dismissal (due asOf : Day) (furnished : Option Day) (h : due < asOf) :
    furnished.any (· ≤ due) = true ∨ s11_056 true true due furnished asOf = true := by
  cases hf : furnished.any (· ≤ due) <;> simp [s11_056, hf, h]

/-- **A probate court's prefiling order**: neither (d) nor (e) says how far it
reaches. -/
theorem probate_reach_not_said (s c : Day) : reach .statutoryProbate s c = .notSaid := rfl

/-- **§ 11.103(a)'s words and § 11.101(d)'s reach give two answers**: a justice
court's order does not apply to another justice court, yet the clerk there is
told not to file. -/
theorem clerk_bar_two_answers :
    appliesTo justiceOrder ⟨.justice, 3⟩ = some false ∧
    s11_103aLiteral { kind := .litigation } = false ∧
    clerkMayFile false { kind := .litigation } = true := by
  decide +kernel

/-- **No injured person recovers less than $10,000** in damages per violation. -/
theorem statutory_floor (a c f e : Cents) (x : Chapter41) :
    10000_00 ≤ (s12_002b a c f e x).damages :=
  Nat.le_max_left _ _

/-- **No exemplary damages without clear and convincing proof.** -/
theorem exemplary_needs_proof (a c f e : Cents) (x : Chapter41) (h : x.proved = false) :
    (s12_002b a c f e x).exemplary = 0 := by
  simp [s12_002b, h]

/-- **The exemplary damages never pass chapter 41's limit**, whatever amount the
court would have given. -/
theorem exemplary_within_cap (a c f e : Cents) (x : Chapter41) :
    ExemplaryDamagesCap.withinLimit x.cap (s12_002b a c f e x).exemplary = true := by
  cases h : (x.proved && !x.electsMultipliedRecovery)
  · simp only [s12_002b, h, ExemplaryDamagesCap.withinLimit]
    cases ExemplaryDamagesCap.limit x.cap <;> simp
  · simpa [s12_002b, h] using (ExemplaryDamagesCap.limited_is_within x.cap e).1

/-- **Liable to one who may not sue.** § 12.002(b) runs to "each injured person",
but § 12.003(a) lists no one merely for being injured: a fraudulent lien aimed
at causing anguish, say to the owner's relative, who is not an official, debtor
or owner. -/
theorem injured_without_suit :
    liableA (date 2027 1 4)
        { fakeLien with intendedHarms := [.mentalAnguishOrEmotionalDistress] } = true ∧
      ∀ a : ActionSubject, s12_003a .otherPerson a = false :=
  ⟨by decide +kernel, fun _ => rfl⟩

/-- **Every statement filed where § 9.501 sends it is reached by (a-1)**, a
fixture filing with the county clerk among them. -/
theorem designated_office_reached (transmittingUtility : Bool) (c : Collateral) :
    reachedByA1 .financingStatement (s9_501 transmittingUtility c) = true := by
  cases transmittingUtility <;> cases c <;> rfl

/-- **An ordinary statement given to a county clerk**: § 9.501 does not send it
there, yet (a-1) reaches it, the clerk's office being a "filing office" on the
reading of `isFilingOffice` (`CaseLaw.whichFilingOffice`). -/
theorem county_clerk_ordinary_statement :
    s9_501 false .otherCollateral ≠ .countyClerk ∧
      violatesA1 { inmateFiling with office := .countyClerk } = true := by
  decide +kernel

/-- **A ch. 53 claimant is liable only with intent to defraud**, for a cause of
action accruing from September 1, 2009. -/
theorem ch53_needs_intent (d : Day) (c : Conduct) (hd : date 2009 9 1 ≤ d)
    (h53 : c.ch53Claimant = true) (hi : c.intentToDefraud = false) : liableA d c = false := by
  simp [liableA, exemptC, hd, h53, hi]

/-- **The Title 11 licence does not help an inmate** who files without the
statement. -/
theorem title11_not_for_inmates (f : Filing) (h : f.filerIsInmate = true) (t : Bool) :
    violatesA1 { f with title11 := t } = violatesA1 f := by
  simp [violatesA1, personInA1, h]

/-- **A sister state's judgment lien on Texas land is void** by § 12.003(c),
though its judgment is a "court record" under Penal Code § 37.01(1)(B). -/
theorem sister_state_judgment_lien_void : s12_003cVoid true true false = true := rfl

/-- **Read literally, an agreed lien is presumed fraudulent**: a deed of trust the
law provides for and the owner signed is still not "imposed by a court". -/
theorem consensual_lien_presumed_fraudulent :
    presumedFraudulent
      { lienOrClaim := true, providedForByLaw := true, consented := true } = true := by
  decide

/-- **Both presumptions at once**: a sham court's judgment offered by a closing
company. -/
theorem both_presumptions :
    ∃ i, presumedFraudulent i = true ∧ presumedNotFraudulent i = true :=
  ⟨{ evidencesCourtAct := true, closingBusiness := true }, by decide⟩

/-- **§ 12.006(a)(2) states a wider mental state than § 12.002(a)(1)**: "should
have known" earns costs, but is not the "knowledge" that (a) asks. The plaintiff
must still prevail, which takes some violation; (a-1), which asks no knowledge
of falsity, is one such a defendant can lose on. -/
theorem costs_mental_state_wider :
    s12_006a true false true = true ∧ violatesA { fakeLien with knows := false } = false ∧
      violatesA1 inmateFiling = true := by
  decide +kernel

/-- **The meritorious-suit purpose is carried out at step two**: a claimant with a
prima facie case and no defense shown against it is not dismissed. -/
theorem prima_facie_suit_kept (s : TcpaMotionTimeline.Showing) (h : s.primaFacie = true)
    (hd : s.defenseAsMatterOfLaw = false) : TcpaMotionTimeline.dismiss s = false := by
  simp [TcpaMotionTimeline.dismiss, TcpaMotionTimeline.s005c, TcpaMotionTimeline.s005d, h, hd]

/-- **The merit of the suit changes nothing at step one.** -/
theorem step_one_ignores_merit (s : TcpaMotionTimeline.Showing) (u : Unlawfulness)
    (m m' : Bool) : stepOne s u m = stepOne s u m' := rfl

/-- **Nor does unlawfulness that turns on the merits.** -/
theorem step_one_defers_merits_unlawfulness (s : TcpaMotionTimeline.Showing) (m : Bool) :
    stepOne s .turnsOnMerits m = stepOne s .notAlleged m := rfl

/-- **Alleged criminal conduct gets two answers**, the one *Weldon* left open. -/
theorem criminal_conduct_two_readings :
    ∃ s, stepOne s .allegedCriminalConduct true = true ∧
      stepOneCrimeOutside s .allegedCriminalConduct = false :=
  ⟨{ petition := true }, by decide +kernel⟩

/-! ## Questions for case law -/

namespace CaseLaw

/-- `s11_051`. -/
def ninetyDaysFromWhich : OpenQuestion where
  sections := [(.CP, "11.051")]
  question := "§ 11.051 gives 90 days after the defendant \"files the original answer or makes a \
    special appearance\". When both are filed on different days, from which do the 90 days run?"
  assumed := "From either, so the later one controls."

/-- `inSevenYears`. -/
def sevenYearEdges : OpenQuestion where
  sections := [(.CP, "11.054")]
  question := "Does the \"seven-year period immediately preceding the date the defendant makes \
    the motion\" include the same date seven years earlier, and the date of the motion?"
  assumed := "It includes the date seven years earlier and not the date of the motion."

/-- `s11_054_1B`. -/
def twoYearsMeasuredTo : OpenQuestion where
  sections := [(.CP, "11.054")]
  question := "For a litigation still pending and never brought to trial or hearing, to what day \
    is \"at least two years\" under § 11.054(1)(B) counted?"
  assumed := "To the day the § 11.051 motion is made."

/-- `sameAction`, `s11_054_1`. -/
def appealsCounted : OpenQuestion where
  sections := [(.CP, "11.001"), (.CP, "11.054")]
  question := "Is an appeal or a petition for review from a judgment or order in a civil action a \
    \"litigation\" counted on its own toward the five of § 11.054(1), apart from the suit it came \
    from?"
  assumed := "No: a suit, its appeals and its petitions for review are one litigation (`civilActions`); \
    first written as each appeal counting on its own."

/-- `sameAction`, `original_proceeding_readings_differ`. -/
def originalProceedingsCounted : OpenQuestion where
  sections := [(.CP, "11.001"), (.CP, "11.054")]
  question := "Is an original proceeding, such as a petition for a writ of mandamus, a \
    \"litigation\" counted on its own toward the five of § 11.054(1), apart from the civil action \
    it arose from?"
  assumed := "Yes: an original proceeding the defendant lists counts on its own (`sameAction`); \
    the other reading is `s11_054_1OriginalsJoined`."

/-- `actionDeterminedAdversely`. -/
def stageThatDetermines : OpenQuestion where
  sections := [(.CP, "11.001"), (.CP, "11.054")]
  question := "When a suit, its appeals and its petitions for review are one litigation and their \
    outcomes differ, which of them shows whether it was \"finally determined adversely to the \
    plaintiff\"?"
  assumed := "The stage that ended last, leaving aside a bare denial of review; while a stage is \
    pending, a loss at an earlier one is not final."

/-- `countsAction`. -/
def stageThatQualifies : OpenQuestion where
  sections := [(.CP, "11.001"), (.CP, "11.054")]
  question := "For a litigation with several stages, must the plaintiff have conducted all of \
    it pro se, outside a small claims court and within the seven years for it to count under \
    § 11.054(1), or is one such stage enough?"
  assumed := "One such stage is enough."

/-- `countsAction`. -/
def stageThatIsFrivolous : OpenQuestion where
  sections := [(.CP, "11.001"), (.CP, "11.054")]
  question := "When a suit, its appeals and its petitions for review are one litigation, is it one \
    \"determined ... to be frivolous or groundless\" under § 11.054(1)(C) if only one stage of it, \
    such as an interlocutory appeal, was found to be so?"
  assumed := "Yes: such a determination at any stage is enough, however the action came out \
    (`countsAction`)."

/-- `actionWaitedTwoYears`. -/
def twoYearsAcrossStages : OpenQuestion where
  sections := [(.CP, "11.001"), (.CP, "11.054")]
  question := "Under § 11.054(1)(B), does time on appeal count toward the two years that a \
    litigation was \"permitted to remain pending\" without having been brought to trial or \
    hearing?"
  assumed := "Yes: the two years run from the first filing to the end of the last stage, and the \
    wait ends at the first trial or hearing in any stage, so that one before two years have run \
    defeats (B)."

/-- `counts`: the Legislature moved small claims to justice court from
August 31, 2013 (Gov't Code § 27.060). -/
def smallClaimsToday : OpenQuestion where
  sections := [(.CP, "11.054"), (.GV, "27.060")]
  question := "§ 11.054(1) excepts litigations \"in a small claims court\". Does the exception \
    reach a small claims case heard in a justice court?"
  assumed := "The block takes the court as a fact (`Litigation.smallClaimsCourt`) and does not \
    treat a justice court small claims case as one unless the caller says so."

/-- `s11_101a`. -/
def prefilingAfterNinetyDays : OpenQuestion where
  sections := [(.CP, "11.051"), (.CP, "11.101")]
  question := "§ 11.101(a) allows a prefiling order on a finding \"after notice and hearing as \
    provided by Subchapter B\". Do the 90 days of § 11.051 limit a motion for a prefiling order?"
  assumed := "No."

/-- `probate_reach_not_said`. -/
def probatePrefilingReach : OpenQuestion where
  sections := [(.CP, "11.101")]
  question := "How far does a prefiling order of a statutory probate court reach? § 11.101(d) and \
    (e) name justice, constitutional county, district, statutory county and business courts only."
  assumed := "The text does not say (`appliesTo` gives no answer)."

/-- `s11_102a`. -/
def appellatePermission : OpenQuestion where
  sections := [(.CP, "11.102"), (.CP, "11.103")]
  question := "§ 11.103(a) bars a clerk from filing an appeal or original proceeding without an \
    order of the local administrative judge described by § 11.102(a). Which judge is that for a \
    filing in an appellate court?"
  assumed := "The text's words alone: the local administrative judge of the type of court."

/-- `clerk_bar_two_answers`. -/
def clerkBarBeyondOrder : OpenQuestion where
  sections := [(.CP, "11.101"), (.CP, "11.103")]
  question := "Does § 11.103(a)'s bar on \"a clerk of a court\" reach a court to which the \
    prefiling order does not apply, such as another justice court?"
  assumed := "No: only a court the order applies to."

/-- `s11_1035b`. -/
def whichNoticeStartsCure : OpenQuestion where
  sections := [(.CP, "11.1035")]
  question := "§ 11.1035(b) gives the plaintiff until the 10th day after \"the notice is filed\". \
    Is that the party's notice under (a), or the clerk's notice to the court?"
  assumed := "The party's notice under (a)."

/-- `s11_104cRemaining`. -/
def appellateRemovalOrder : OpenQuestion where
  sections := [(.CP, "11.104")]
  question := "§ 11.104(c) lets an appellate court order a name removed, but says an order of \
    removal affects only a prefiling order entered \"by the same court\". Whose prefiling order \
    does an appellate court's order of removal affect?"
  assumed := "That of the court whose order the appellate court's order concerns."

/-- `Conduct.intendsLegalEffect`. -/
def legalEffectNeedsLien : OpenQuestion where
  sections := [(.CP, "12.002")]
  question := "In § 12.002(a)(2), does \"evidencing a valid lien or claim\" limit \"a court \
    record\" as well as \"document of a court\", so that a sham court record meant to pass as \
    one, with no lien or claim in view, does not violate § 12.002(a)?"
  assumed := "Yes: the words limit both."

/-- `violatesA1`. -/
def statementMustMatch : OpenQuestion where
  sections := [(.CP, "12.002")]
  question := "Under § 12.002(a-2), must the statement match the filer's case (an inmate says so, \
    one filing for an inmate says that), or does either statement serve?"
  assumed := "Either serves."

/-- `liableA1`. -/
def ch53ReachesFiling : OpenQuestion where
  sections := [(.CP, "12.002")]
  question := "§ 12.002(c) excepts \"the making, presentation, or use of a document\". Does it \
    reach a filing barred by § 12.002(a-1)?"
  assumed := "Yes: filing is presentation or use."

/-- `s12_002b`. -/
def minimumPerViolation : OpenQuestion where
  sections := [(.CP, "12.002")]
  question := "Is the $10,000 of § 12.002(b)(1) owed to each injured person once for each \
    violation (each document), or once in the action?"
  assumed := "Once for each violation."

/-- `s12_002b`. -/
def exemplaryUnderChapter41 : OpenQuestion where
  sections := [(.CP, "12.002"), (.CP, "41.002"), (.CP, "41.008")]
  question := "Are the exemplary damages of § 12.002(b)(4), \"in an amount determined by the \
    court\", subject to the conditions and cap of chapter 41?"
  assumed := "Yes: chapter 41 conditions and caps the exemplary amount (`s12_002b`, §§ 41.002(b) and \
    41.008); first written as taking the court's amount with no cap."

/-- `injured_without_suit`. -/
def injuredStanding : OpenQuestion where
  sections := [(.CP, "12.002"), (.CP, "12.003")]
  question := "May a person injured by a violation, but not listed in § 12.003(a), sue for the \
    damages § 12.002(b) makes the violator liable for \"to each injured person\"?"
  assumed := "No: § 12.003(a) lists who may bring the action."

/-- `sister_state_judgment_lien_void`. -/
def sisterStateJudgmentLien : OpenQuestion where
  sections := [(.CP, "12.003")]
  question := "Does § 12.003(c) void a judgment lien document issued by another state's court, \
    which is not \"established under the laws of this state or the United States\"?"
  assumed := "Yes, by its words."

/-- `consensual_lien_presumed_fraudulent`. -/
def lienPresumptionDisjunctive : OpenQuestion where
  sections := [(.GV, "51.901")]
  question := "In Gov't Code § 51.901(c)(2), joined by \"or\", does any one of (A), (B) or (C) \
    alone raise the presumption, so that an agreed lien no court imposed is presumed fraudulent?"
  assumed := "Yes, read literally."

/-- `stepOne`. -/
def purposeAtStepOne : OpenQuestion where
  sections := [(.CP, "27.002")]
  question := "Do § 27.002's two purposes add a condition at step one of § 27.005, such as that \
    the movant's conduct be lawful as the plaintiff sees the merits, or that applying the \
    chapter not block a meritorious suit?"
  assumed := "No: the three-step procedure is how both purposes are balanced."

/-- `stepOne`, `stepOneCrimeOutside`. -/
def criminalConductAtStepOne : OpenQuestion where
  sections := [(.CP, "27.002"), (.CP, "27.005")]
  question := "Is a legal action based on or in response to alleged criminal conduct, such as \
    assault or stalking, outside step one of § 27.005(b)?"
  assumed := "No: § 27.005(b) states no such exception (`stepOne`). Some courts of appeals hold \
    otherwise (`stepOneCrimeOutside`)."

/-- `isFilingOffice`. -/
def whichFilingOffice : OpenQuestion where
  sections := [(.CP, "12.001"), (.CP, "12.002"), (.BC, "9.102"), (.BC, "9.501")]
  question := "Is a county clerk a \"filing office\" under § 12.002(a-1) for a financing statement \
    that Bus. & Com. Code § 9.501 sends to the Secretary of State, and the Secretary of State \
    for one that it sends to the real property records?"
  assumed := "Yes: any office § 9.501 designates for financing statements is one \
    (`isFilingOffice`)."

theorem criminalConductAtStepOne_settled : Settled criminalConductAtStepOne := sorry

theorem whichFilingOffice_settled : Settled whichFilingOffice := sorry

theorem ninetyDaysFromWhich_settled : Settled ninetyDaysFromWhich := sorry

theorem sevenYearEdges_settled : Settled sevenYearEdges := sorry

theorem twoYearsMeasuredTo_settled : Settled twoYearsMeasuredTo := sorry

def appealsCounted_ruling : Ruling appealsCounted where
  citation := "Serafine v. Crump, No. 23-0272 (Tex. June 21, 2024) (per curiam)"
  opinion := 10224512
  court := .highest
  words := "we conclude that an appeal and a petition for review from a judgment or order in a civil \
    action are part of the same civil action and count as a single “litigation.”"
  holding := "No. An appeal and a petition for review from a judgment or order in a civil action are \
    part of the same civil action and count with it as a single litigation. The Court did not \
    decide how to count original proceedings, or which stage's outcome is the action's."
  changed := true
  currency := "Secs. 11.001 and 11.054 were last amended in 2013, so Serafine construes the current text."

theorem originalProceedingsCounted_settled : Settled originalProceedingsCounted := sorry

theorem stageThatDetermines_settled : Settled stageThatDetermines := sorry

theorem stageThatQualifies_settled : Settled stageThatQualifies := sorry

theorem stageThatIsFrivolous_settled : Settled stageThatIsFrivolous := sorry

theorem twoYearsAcrossStages_settled : Settled twoYearsAcrossStages := sorry

theorem smallClaimsToday_settled : Settled smallClaimsToday := sorry

theorem prefilingAfterNinetyDays_settled : Settled prefilingAfterNinetyDays := sorry

theorem probatePrefilingReach_settled : Settled probatePrefilingReach := sorry

theorem appellatePermission_settled : Settled appellatePermission := sorry

theorem clerkBarBeyondOrder_settled : Settled clerkBarBeyondOrder := sorry

theorem whichNoticeStartsCure_settled : Settled whichNoticeStartsCure := sorry

theorem appellateRemovalOrder_settled : Settled appellateRemovalOrder := sorry

theorem legalEffectNeedsLien_settled : Settled legalEffectNeedsLien := sorry

theorem statementMustMatch_settled : Settled statementMustMatch := sorry

theorem ch53ReachesFiling_settled : Settled ch53ReachesFiling := sorry

theorem minimumPerViolation_settled : Settled minimumPerViolation := sorry

def exemplaryUnderChapter41_statute : StatuteAnswer exemplaryUnderChapter41 where
  citation := "Tex. Civ. Prac. & Rem. Code § 41.002(b)"
  code := .CP
  sect := "41.002"
  words := "This chapter establishes the maximum damages that may be awarded in an action subject to \
    this chapter, including an action for which damages are awarded under another law of this \
    state."
  holding := "Yes. Chapter 41 sets the maximum even for damages awarded under another law (§ 41.002(b)), \
    and § 41.002(d) does not except chapter 12. Exemplary damages under § 12.002(b)(4) require \
    clear and convincing proof of the circumstances or mental state § 12.002 specifies (§ \
    41.003(c)) and are capped by § 41.008(b) unless § 41.008(c) or (f) applies. § 41.004 \
    applies, so none go to a claimant who elects multiplied recovery under another statute. The \
    $10,000 minimum of § 12.002(b)(1)(A) is not exemplary damages."
  changed := true

theorem injuredStanding_settled : Settled injuredStanding := sorry

theorem sisterStateJudgmentLien_settled : Settled sisterStateJudgmentLien := sorry

theorem lienPresumptionDisjunctive_settled : Settled lienPresumptionDisjunctive := sorry

def purposeAtStepOne_ruling : Ruling purposeAtStepOne where
  citation := "Weldon v. Lilith Fund for Reprod. Equity, 735 S.W.3d 702 (Tex. 2026) \
    (No. 24-0250, slip op. at 9, May 15, 2026)"
  opinion := 11328857
  court := .highest
  words := "This approach misunderstands the TCPA. The Legislature chose to implement and \
    balance both of its stated policies—safeguarding protected rights while protecting \
    meritorious suits—by establishing the three-step dismissal procedure we have explained."
  holding := "No. The court of appeals had read the meritorious-suit purpose and a lawfulness \
    requirement into step one; both purposes are served by the three steps themselves, and \
    whether the movant's conduct was unlawful because the statute it relied on is \
    unconstitutional is a merits question for steps two and three. The court took no \
    position on whether alleged criminal conduct, such as assault and stalking, falls outside \
    step one (n.13)."
  changed := false
  currency := "§ 27.002 has not been amended since it was enacted in 2011, and § 27.005 not since \
    H.B. 2730 (eff. Sept. 1, 2019); the 2026 opinion read the current text."

end CaseLaw

end TxLaw.Rules.CP.VexatiousAndFraudulentFilings
