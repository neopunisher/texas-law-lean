import TxLaw.Rules.Core

/-!
# Penal Code §§ 3.02, 3.04, 8.05, 8.06: joinder, severance, duress, entrapment

From the official text, current through 2025, with § 3.01, which defines the
"criminal episode" § 3.02 turns on.

**Modelled.** § 3.01 (the episode); § 3.02(a)–(c) (single criminal action, the
30-day notice, the limit on a new trial); § 3.04(a)–(c) (the right to a
severance, sentencing after one, the exception for offenses "described by Section
3.03(b) or (c)"), with the three provisions elsewhere that displace it:
§§ 22.04(h) and 32.53(d) (all of § 3.04), and Local Government Code § 54.006
(§ 3.04(a)); § 8.05(a)–(e); § 8.06(a)–(b).

**Burdens.** § 8.05 is an affirmative defense: the defendant must prove it "by a
preponderance of evidence" (§ 2.04(d)). § 8.06 is a defense: once it is
submitted, "a reasonable doubt on the issue requires that the defendant be
acquitted" (§ 2.03(d)). The fields below are the findings made under those
burdens.

**Which text.**
* §§ 3.02, 8.05 and 8.06 date from the 1993 recodification (ch. 900), which
  "applies only to an offense committed on or after" 1 September 1994, an
  offense being committed before that date "if any element of the offense occurs
  before" it. Earlier texts are not modelled (as enacted in 1973, until the 1987
  amendment, a "criminal episode" in § 3.01 reached only repeated commission of an
  offense against property).
* § 3.04(c) was added in 1997 (reaching only § 3.03(b)(2)), widened to all of
  § 3.03(b) in 2005, and to "(b) or (c)" by H.B. 165 (2023). The offenses
  § 3.03 lists have changed many times since, last by S.B. 20 and H.B. 1422
  (2025), each applying "only to an offense committed on or after" 1 September
  2025. The list here is that of the current text only. `severanceOn` gives no
  answer if any joined offense has an element before that day.

**Not modelled.** The rest of § 3.03 (what sentences run together when there is
no severance); the separate joinder rule for drug offenses, Health and Safety
Code § 481.132, whose subsection (f) makes it "the exclusive method", so such
offenses are not joined "under Section 3.02"; joinder of counts in one
indictment (Code of Criminal Procedure art. 21.24); waiver of the right to a
severance and of the concurrent sentences that go with a single trial; harm
analysis on appeal; what follows from a missing or late notice under § 3.02(b),
which the section does not say; other ways a court may order separate trials;
pretrial hearing of entrapment (art. 28.01); how much evidence raises a defense.
Which ordinances § 54.012 describes is a finding.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.JoinderDuressAndEntrapment

/-! ## § 3.01: "criminal episode" -/

/-- The offenses said to make up one episode, and how they are related. -/
structure Episode where
  /-- How many offenses were committed. -/
  offenses : Nat
  /-- How many persons or items of property the harm reached. § 3.01 says this
  does not matter. -/
  victimsOrItems : Nat := 1
  /-- (1): "committed pursuant to the same transaction". -/
  sameTransaction : Bool := false
  /-- (1): "pursuant to two or more transactions that are connected". -/
  connectedTransactions : Bool := false
  /-- (1): or that "constitute a common scheme or plan". -/
  commonSchemeOrPlan : Bool := false
  /-- (2): "the repeated commission of the same or similar offenses". -/
  repeatedSameOrSimilar : Bool := false
  deriving DecidableEq, Repr

/-- § 3.01(1): "the offenses are committed pursuant to the same transaction or
pursuant to two or more transactions that are connected or constitute a common
scheme or plan". -/
def s3_01_1 (e : Episode) : Bool :=
  e.sameTransaction || e.connectedTransactions || e.commonSchemeOrPlan

/-- § 3.01(2): "the offenses are the repeated commission of the same or similar
offenses." -/
def s3_01_2 (e : Episode) : Bool := e.repeatedSameOrSimilar

/-- § 3.01: "'criminal episode' means the commission of two or more offenses,
regardless of whether the harm is directed toward or inflicted upon more than one
person or item of property, under the following circumstances". -/
def criminalEpisode (e : Episode) : Bool := 2 ≤ e.offenses && (s3_01_1 e || s3_01_2 e)

#guard criminalEpisode { offenses := 2, sameTransaction := true }
#guard criminalEpisode { offenses := 3, repeatedSameOrSimilar := true, victimsOrItems := 3 }
#guard !criminalEpisode { offenses := 1, sameTransaction := true }
#guard !criminalEpisode { offenses := 2 }
#guard s3_01_1 { offenses := 2, commonSchemeOrPlan := true } && !s3_01_2 { offenses := 2 }

/-! ## § 3.02: consolidation and joinder -/

/-- § 3.02(a): "A defendant may be prosecuted in a single criminal action for all
offenses arising out of the same criminal episode." A permission; the State need
not join them. -/
def s3_02a (e : Episode) : Bool := criminalEpisode e

#guard s3_02a { offenses := 2, connectedTransactions := true }
#guard !s3_02a { offenses := 2 }

/-- What § 3.02(b) asks about. -/
structure Notice where
  /-- Charging instruments "within the jurisdiction of the trial court" that the
  single action is based on. -/
  chargingInstruments : Nat
  trial : Day
  /-- The day the State filed written notice of the action, if it did. -/
  filed : Option Day := none
  deriving DecidableEq, Repr

/-- "When a single criminal action is based on more than one charging instrument
within the jurisdiction of the trial court". -/
def noticeRequired (n : Notice) : Bool := 2 ≤ n.chargingInstruments

/-- "not less than 30 days prior to the trial": the last day to file.
**A choice:** a day counted back from trial stays where it falls, on a weekend or
holiday too (`CaseLaw.noticeDayWeekend`). -/
def noticeDeadline (trial : Day) : Day := trial.minus 30

/-- § 3.02(b): whether the notice duty is met. Filing on the 30th day before
trial is "not less than 30 days prior". -/
def s3_02b (n : Notice) : Bool :=
  !noticeRequired n || n.filed.any fun d => decide (d ≤ noticeDeadline n.trial)

-- Trial on 15 June 2026: 16 May, the 30th day before, is in time; 17 May is not.
#guard noticeDeadline (date 2026 6 15) = date 2026 5 16
#guard s3_02b { chargingInstruments := 2, trial := date 2026 6 15, filed := some (date 2026 5 16) }
#guard !s3_02b { chargingInstruments := 2, trial := date 2026 6 15, filed := some (date 2026 5 17) }
#guard !s3_02b { chargingInstruments := 2, trial := date 2026 6 15 }
-- One instrument with two counts: no notice is asked for.
#guard s3_02b { chargingInstruments := 1, trial := date 2026 6 15 }

/-- "reversed, set aside, or vacated". -/
inductive Disturbance where
  | reversed | setAside | vacated
  deriving DecidableEq, Repr

/-- One offense the State would try in the new trial's single action. -/
structure NewTrial where
  /-- What happened to the "judgment of guilt"; `none` if it stands. -/
  judgment : Option Disturbance
  newTrialOrdered : Bool
  /-- The offense was "joined in the former prosecution". -/
  joinedInFormer : Bool
  /-- "evidence to establish probable guilt for that offense" was known "to the
  appropriate prosecuting official at the time the first prosecution
  commenced". -/
  probableGuiltEvidenceKnown : Bool
  deriving DecidableEq, Repr

/-- § 3.02(c): "the state may not prosecute in a single criminal action in the new
trial any offense not joined in the former prosecution unless evidence to
establish probable guilt for that offense was not known to the appropriate
prosecuting official at the time the first prosecution commenced." True when the
offense is barred from the single action. It does not bar a separate one. -/
def s3_02c (r : NewTrial) : Bool :=
  r.judgment.isSome && r.newTrialOrdered && !r.joinedInFormer && r.probableGuiltEvidenceKnown

/-- (a) and (c) together: may the offense be tried in the new trial's single
action? -/
def mayJoinInNewTrial (e : Episode) (r : NewTrial) : Bool := s3_02a e && !s3_02c r

#guard s3_02c ⟨some .reversed, true, false, true⟩
#guard !s3_02c ⟨some .vacated, true, false, false⟩   -- the evidence was not then known
#guard !s3_02c ⟨some .setAside, true, true, true⟩    -- joined the first time
#guard !s3_02c ⟨some .reversed, false, false, true⟩  -- no new trial ordered
#guard !s3_02c ⟨none, true, false, true⟩
#guard mayJoinInNewTrial { offenses := 2, sameTransaction := true } ⟨some .reversed, true, true, true⟩

/-! ## § 3.03(b) and (c): the offenses § 3.04(c) points to -/

/-- The result an offense under § 22.04(a) or (a-1) charges. -/
inductive Injury where
  /-- (1): serious bodily injury. -/
  | seriousBodilyInjury
  /-- (2): serious mental deficiency, impairment, or injury. -/
  | seriousMental
  /-- (3): bodily injury. -/
  | bodilyInjury
  deriving DecidableEq, Repr

/-- The section an offense is prosecuted under. An attempt is under § 15.01,
which § 3.03 does not list, so it is `otherPenalCode`. -/
inductive Statute where
  | s49_07 | s49_08
  | s33_021 | s21_02 | s21_11 | s25_02 | s43_25
  | s22_011 | s22_021
  | s21_15 | s43_26
  | s20A_02 | s20A_03 | s43_05
  /-- § 22.04, with the result charged and the grade. -/
  | s22_04 (result : Injury) (grade : Grade)
  | s43_235
  /-- § 22.02; `massShootingB4`: "punishable as a felony of the first degree under
  Section 22.02(b)(4)" (the assault was "part of a mass shooting"). -/
  | s22_02 (massShootingB4 : Bool)
  | s32_53
  | otherPenalCode
  /-- An offense outside the Penal Code, an ordinance included. -/
  | outsidePenalCode
  deriving DecidableEq, Repr

/-- A charge: its section and the victim's age in completed years when it was
committed. -/
structure Charge where
  statute : Statute
  victimAge : Nat := 30
  deriving DecidableEq, Repr

/-- One of the joined offenses. -/
structure Offense extends Charge where
  /-- The day of the offense's first element (see `currentListGoverns`). -/
  firstElement : Day := date 2026 1 1
  /-- "an offense for which the judgment in the case contains an affirmative
  finding under Article 42.0197" (gang activity). False until a judgment
  contains it (`CaseLaw.gangFindingBeforeJudgment`). -/
  gangFindingInJudgment : Bool := false
  /-- If "a plea agreement was reached" for this offense: everything the accused
  was charged with in that case. Empty if there was none. -/
  pleaCaseCharges : List Charge := []
  /-- LG § 54.006(1): "for the violation of an ordinance described by Section
  54.012". A finding. -/
  ordinanceOf54_012 : Bool := false
  /-- § 54.006(2): "punishable by fine only". -/
  fineOnly : Bool := false
  /-- § 54.006(3): "tried in a municipal court, regardless of whether the court is
  a municipal court of record". -/
  municipalCourt : Bool := false
  deriving DecidableEq, Repr

/-- The plea-agreement clauses: an offense for which a plea was reached "in a case
in which the accused was charged with more than one offense listed in" the
subdivision's Paragraph (A). -/
def pleaFrom (listed : Charge → Bool) (o : Offense) : Bool := 2 ≤ o.pleaCaseCharges.countP listed

/-- § 3.03(b)(1)(A): "under Section 49.07 or 49.08". -/
def listed1 (c : Charge) : Bool := c.statute == .s49_07 || c.statute == .s49_08

/-- § 3.03(b)(2)(A): "under Section 33.021 or an offense under Section 21.02,
21.11, 25.02, or 43.25 committed against a victim younger than 17".

**A choice:** the age clause is read as part of the second phrase only, which
begins "or an offense under", so a § 33.021 offense is listed whatever the age of
the person solicited, who may be an adult the actor believes to be under 17
(§ 33.021(a)(1)(B)) (`CaseLaw.ageClauseAndOnlineSolicitation`). -/
def listed2 (c : Charge) : Bool :=
  c.statute == .s33_021 ||
    ((c.statute == .s21_02 || c.statute == .s21_11 || c.statute == .s25_02 || c.statute == .s43_25)
      && c.victimAge < 17)

/-- § 3.03(b)(2-a)(A): "under Section 22.011 or 22.021", whatever the age. -/
def listed2a (c : Charge) : Bool := c.statute == .s22_011 || c.statute == .s22_021

/-- § 3.03(b)(3)(A): "under Section 21.15 or 43.26". -/
def listed3 (c : Charge) : Bool := c.statute == .s21_15 || c.statute == .s43_26

/-- § 3.03(b)(5)(A): "under Section 20A.02, 20A.03, or 43.05". -/
def listed5 (c : Charge) : Bool :=
  c.statute == .s20A_02 || c.statute == .s20A_03 || c.statute == .s43_05

/-- § 3.03(b)(6)(A): "under Section 22.04(a)(1) or (2) or Section 22.04(a-1)(1)
or (2) that is punishable as a felony of the first degree". -/
def listed6 (c : Charge) : Bool :=
  match c.statute with
  | .s22_04 r .first => r == .seriousBodilyInjury || r == .seriousMental
  | _ => false

/-- § 3.03(b)(1): (A), or (B), a plea from a case with more than one of (A). -/
def s3_03b1 (o : Offense) : Bool := listed1 o.toCharge || pleaFrom listed1 o

/-- § 3.03(b)(2): (A), or (B), a plea from a case with "more than one offense
listed in Paragraph (A) committed against a victim younger than 17", which here
holds for § 33.021 too. -/
def s3_03b2 (o : Offense) : Bool :=
  listed2 o.toCharge || pleaFrom (fun c => listed2 c && c.victimAge < 17) o

/-- § 3.03(b)(2-a). -/
def s3_03b2a (o : Offense) : Bool := listed2a o.toCharge || pleaFrom listed2a o

/-- § 3.03(b)(3). -/
def s3_03b3 (o : Offense) : Bool := listed3 o.toCharge || pleaFrom listed3 o

/-- § 3.03(b)(4) with (b-1): "Subsection (b)(4) does not apply to a defendant
whose case was transferred to the court under Section 54.02, Family Code." -/
def s3_03b4 (transferredFromJuvenileCourt : Bool) (o : Offense) : Bool :=
  o.gangFindingInJudgment && !transferredFromJuvenileCourt

/-- § 3.03(b)(5). -/
def s3_03b5 (o : Offense) : Bool := listed5 o.toCharge || pleaFrom listed5 o

/-- § 3.03(b)(6). -/
def s3_03b6 (o : Offense) : Bool := listed6 o.toCharge || pleaFrom listed6 o

/-- § 3.03(b)(7): "an offense under Section 43.235 or an offense for which a plea
agreement was reached in a case in which the accused was charged with more than
one offense under Section 43.235". -/
def s3_03b7 (o : Offense) : Bool :=
  o.statute == .s43_235 || pleaFrom (fun c => c.statute == .s43_235) o

/-- § 3.03(b): the offense is one of (1)–(7). Subdivision (8), "any combination
of offenses listed in Subdivisions (1)-(7)", is `all` of these over a list
(`s3_04c`). -/
def s3_03b (transferred : Bool) (o : Offense) : Bool :=
  s3_03b1 o || s3_03b2 o || s3_03b2a o || s3_03b3 o || s3_03b4 transferred o ||
    s3_03b5 o || s3_03b6 o || s3_03b7 o

/-- An assault "punishable as a felony of the first degree under Section
22.02(b)(4)". -/
def massShootingAssault (o : Offense) : Bool := o.statute == .s22_02 true

/-- § 3.03(c): "more than one offense under Section 22.02" in the single action,
each conviction "of an assault punishable as a felony of the first degree under
Section 22.02(b)(4)". One of the offenses so described, among those `joined`. -/
def s3_03c (joined : List Offense) (o : Offense) : Bool :=
  massShootingAssault o && 2 ≤ joined.countP massShootingAssault

#guard s3_03b false { statute := .s49_08 }
#guard s3_03b false { statute := .s21_11, victimAge := 16 }
#guard !s3_03b false { statute := .s21_11, victimAge := 17 }
#guard s3_03b false { statute := .s33_021, victimAge := 40 }
#guard s3_03b false { statute := .s22_021, victimAge := 40 }
#guard s3_03b false { statute := .s22_04 .seriousBodilyInjury .first }
#guard !s3_03b false { statute := .s22_04 .bodilyInjury .first }
#guard !s3_03b false { statute := .s22_04 .seriousBodilyInjury .second }
#guard s3_03b false { statute := .otherPenalCode, gangFindingInJudgment := true }
#guard !s3_03b true { statute := .otherPenalCode, gangFindingInJudgment := true }
-- A plea to another offense, from a case charging two intoxication offenses.
#guard s3_03b1 { statute := .otherPenalCode,
                 pleaCaseCharges := [⟨.s49_07, 30⟩, ⟨.s49_08, 30⟩] }
#guard !s3_03b1 { statute := .otherPenalCode, pleaCaseCharges := [⟨.s49_07, 30⟩] }
-- (2)(B) counts only offenses against a victim under 17, § 33.021 included.
#guard !s3_03b2 { statute := .otherPenalCode,
                  pleaCaseCharges := [⟨.s33_021, 20⟩, ⟨.s21_11, 12⟩] }
#guard s3_03b2 { statute := .otherPenalCode,
                 pleaCaseCharges := [⟨.s33_021, 13⟩, ⟨.s21_11, 12⟩] }
#guard s3_03b3 { statute := .s43_26 } && s3_03b5 { statute := .s43_05 } &&
  s3_03b7 { statute := .s43_235 } && s3_03b6 { statute := .s22_04 .seriousMental .first }
#guard s3_03c [{ statute := .s22_02 true }, { statute := .s22_02 true }] { statute := .s22_02 true }
#guard !s3_03c [{ statute := .s22_02 true }, { statute := .otherPenalCode }] { statute := .s22_02 true }

/-! ## § 3.04: severance -/

/-- The prosecution a severance is asked for. -/
structure Prosecution where
  offenses : List Offense
  /-- They were "consolidated or joined for trial under Section 3.02". A
  finding; offenses tried together on some other footing are outside (a).
  *Billings v. State*, 725 S.W.2d 757, 761 (Tex. App.—Houston [14th Dist.]
  1987), held that joinder under art. 21.24(b) is not joinder under § 3.02. It
  did so as an alternative ruling, after holding the point not preserved, over a
  separate opinion disputing that analysis, and under §§ 3.01–3.02 as they stood
  before 1987 (an episode was repeated property offenses), which this file does
  not model. Art. 21.24(a) joins offenses that "arise out of the same criminal
  episode, as defined in Chapter 3", so joinder in one indictment does not by
  itself take the right away. -/
  joinedUnder3_02 : Bool := true
  /-- The case was transferred under Family Code § 54.02 (§ 3.03(b-1)). -/
  transferredFromJuvenileCourt : Bool := false
  /-- "the court determines that the defendant or the state would be unfairly
  prejudiced by a joinder of offenses". -/
  unfairPrejudiceFound : Bool := false
  deriving DecidableEq, Repr

/-- § 3.04(a): "Whenever two or more offenses have been consolidated or joined for
trial under Section 3.02, the defendant shall have a right to a severance". The
condition for the right, before any exception. -/
def s3_04a (p : Prosecution) : Bool := 2 ≤ p.offenses.length && p.joinedUnder3_02

/-- Thefts aggregated under § 31.09 are one offense, not several
(`CaseLaw.aggregatedTheftIsOneOffense_ruling`): how many entries `takings` make
in `Prosecution.offenses`. -/
def offensesFromTakings (takings : Nat) (aggregatedUnder31_09 : Bool) : Nat :=
  if aggregatedUnder31_09 then min takings 1 else takings

#guard offensesFromTakings 3 true = 1 && offensesFromTakings 3 false = 3

/-- "criminal episodes prosecuted under both this section and another section of
this code". -/
def bothAnd (here : Statute → Bool) (p : Prosecution) : Bool :=
  p.offenses.any (fun o => here o.statute) &&
    p.offenses.any (fun o => !here o.statute && o.statute != .outsidePenalCode)

/-- § 22.04(h): "Section 3.04 does not apply to criminal episodes prosecuted under
both this section and another section of this code." -/
def s22_04h (p : Prosecution) : Bool :=
  bothAnd (fun s => match s with | .s22_04 _ _ => true | _ => false) p

/-- § 32.53(d): the same words. -/
def s32_53d (p : Prosecution) : Bool := bothAnd (· == .s32_53) p

/-- Local Government Code § 54.006: "Section 3.04(a), Penal Code, does not apply
to two or more offenses consolidated or joined for trial under Section 3.02,
Penal Code, if each of the offenses is" an ordinance violation described by
§ 54.012, punishable by fine only, and tried in a municipal court. -/
def s54_006 (p : Prosecution) : Bool :=
  s3_04a p && p.offenses.all fun o => o.ordinanceOf54_012 && o.fineOnly && o.municipalCourt

/-- "offenses described by Section 3.03(b) or (c)". -/
def described (p : Prosecution) (o : Offense) : Bool :=
  s3_03b p.transferredFromJuvenileCourt o || s3_03c p.offenses o

/-- The two ways to read "a prosecution for offenses described by". -/
inductive Reading where
  /-- Every joined offense is described. -/
  | each
  /-- At least one is. -/
  | any
  deriving DecidableEq, Repr

/-- § 3.04(c), the exception's condition. **A choice:** `each`, as § 3.03(b)
speaks of the case where "each sentence is for a conviction of" a listed offense
(`CaseLaw.listedAndUnlisted`). -/
def s3_04c (p : Prosecution) (r : Reading := .each) : Bool :=
  match r with
  | .each => p.offenses.all (described p)
  | .any => p.offenses.any (described p)

/-- What § 3.04 gives the defendant. -/
inductive Severance where
  /-- § 3.04 has nothing to say: nothing is joined under § 3.02, or § 22.04(h) or
  § 32.53(d) takes the episode out of it. -/
  | doesNotApply
  /-- "the defendant shall have a right to a severance". -/
  | right
  /-- No right, but "the judge may order the offenses to be tried separately or
  may order other relief as justice requires". -/
  | mayRelieve
  /-- No right and no relief under this section. -/
  | noRight
  deriving DecidableEq, Repr

/-- § 3.04(a) and (c) with the provisions that displace them. -/
def severance (p : Prosecution) (r : Reading := .each) : Severance :=
  if !s3_04a p || s22_04h p || s32_53d p then .doesNotApply
  else if s54_006 p then .noRight
  else if s3_04c p r then (if p.unfairPrejudiceFound then .mayRelieve else .noRight)
  else .right

/-- The transition clauses of S.B. 20 and H.B. 1422 (2025): "An offense committed
before the effective date of this Act is governed by the law in effect on the
date the offense was committed"; "committed before the effective date of this
Act if any element of the offense occurred before that date". -/
def currentListGoverns (firstElement : Day) : Bool := date 2025 9 1 ≤ firstElement

/-- `severance` for offenses the current list of § 3.03 governs; `none` if any
joined offense is older, which this file does not answer. -/
def severanceOn (p : Prosecution) : Option Severance :=
  if p.offenses.all (currentListGoverns ·.firstElement) then some (severance p) else none

/-- "the court in its discretion may order the sentences to run either
concurrently or consecutively." -/
inductive Running where
  | concurrently | consecutively
  deriving DecidableEq, Repr

/-- § 3.04(b): "In the event of severance under this section, the provisions of
Section 3.03 do not apply". The orders then open to the court; `none` when there
was no severance under § 3.04 and § 3.03 decides (not modelled). **A choice:**
separate trials ordered under (c) are a "severance under this section"
(`CaseLaw.cSeveranceUnderB`). -/
def s3_04b (severedUnderThisSection : Bool) : Option (List Running) :=
  if severedUnderThisSection then some [.concurrently, .consecutively] else none

private def dwi : Offense := { statute := .s49_07 }
private def theft : Offense := { statute := .otherPenalCode }
private def child : Offense := { statute := .s22_04 .seriousBodilyInjury .first }
private def ordinance : Offense :=
  { statute := .outsidePenalCode, ordinanceOf54_012 := true, fineOnly := true, municipalCourt := true }
private def mass : Offense := { statute := .s22_02 true }

#guard severance { offenses := [theft, theft] } = .right
#guard severance { offenses := [theft] } = .doesNotApply
#guard severance { offenses := [theft, theft], joinedUnder3_02 := false } = .doesNotApply
#guard severance { offenses := [dwi, dwi] } = .noRight
#guard severance { offenses := [dwi, dwi], unfairPrejudiceFound := true } = .mayRelieve
#guard severance { offenses := [dwi, theft] } = .right
#guard severance { offenses := [mass, mass] } = .noRight
#guard severance { offenses := [child, theft], unfairPrejudiceFound := true } = .doesNotApply
#guard severance { offenses := [child, child] } = .noRight
#guard severance { offenses := [{ statute := .s32_53 }, theft] } = .doesNotApply
-- § 22.04(h) speaks of another section "of this code" only.
#guard severance { offenses := [child, { statute := .outsidePenalCode }] } = .right
#guard severance { offenses := [ordinance, ordinance] } = .noRight
#guard severance { offenses := [ordinance, { ordinance with fineOnly := false }] } = .right
#guard severanceOn { offenses := [theft, theft] } = some .right
#guard severanceOn { offenses := [theft, { theft with firstElement := date 2025 8 31 }] } = none
#guard currentListGoverns (date 2025 9 1) && !currentListGoverns (date 2025 8 31)
#guard s3_04b true = some [.concurrently, .consecutively] && s3_04b false = none

/-! ## § 8.05: duress -/

/-- What § 8.05 asks about. "To himself or another" covers whoever was
threatened, so no field says who. -/
structure DuressFacts where
  /-- The grade of the offense prosecuted. -/
  offense : Grade
  /-- There was a threat of "death or serious bodily injury to himself or
  another". A threat may be made by conduct; whether one was is a finding. -/
  threatOfDeathOrSBI : Bool := false
  /-- That threat was of "imminent" death or injury. -/
  imminent : Bool := false
  /-- "force" was used. -/
  forceUsed : Bool := false
  /-- There was a "threat of force". -/
  forceThreatened : Bool := false
  /-- He "engaged in the proscribed conduct because he was compelled to do so"
  by it. -/
  actedBecauseOfIt : Bool := true
  /-- (c): the force or threat "would render a person of reasonable firmness
  incapable of resisting the pressure". -/
  overcomesReasonableFirmness : Bool := false
  /-- (d): the mental state with which the actor "placed himself" in the
  situation, if he did. -/
  placedHimself : Option Culpability := none
  /-- (d): in that situation "it was probable that he would be subjected to
  compulsion". -/
  compulsionProbable : Bool := false
  /-- (e): he acted "at the command or persuasion of his spouse". -/
  spouseCommandOrPersuasion : Bool := false
  deriving DecidableEq, Repr

/-- § 8.05(a): "compelled to do so by threat of imminent death or serious bodily
injury to himself or another." For any offense. -/
def s8_05a (f : DuressFacts) : Bool := f.threatOfDeathOrSBI && f.imminent && f.actedBecauseOfIt

/-- § 8.05(b): "In a prosecution for an offense that does not constitute a
felony", "compelled to do so by force or threat of force." A threat of death or
serious injury is a threat of force. **A choice:** (b) does not say "imminent",
and none is asked (`CaseLaw.misdemeanorThreatImminence`). -/
def s8_05b (f : DuressFacts) : Bool :=
  !f.offense.isFelony && (f.forceUsed || f.forceThreatened || f.threatOfDeathOrSBI)
    && f.actedBecauseOfIt

/-- § 8.05(c): "Compulsion within the meaning of this section exists only if the
force or threat of force would render a person of reasonable firmness incapable
of resisting the pressure." -/
def s8_05c (f : DuressFacts) : Bool := f.overcomesReasonableFirmness

/-- § 8.05(d): the defense "is unavailable if the actor intentionally, knowingly,
or recklessly placed himself in a situation in which it was probable that he
would be subjected to compulsion." Criminal negligence does not do it. -/
def s8_05d (f : DuressFacts) : Bool :=
  f.placedHimself.any (·.proves .reckless) && f.compulsionProbable

/-- The affirmative defense of § 8.05. -/
def duress (f : DuressFacts) : Bool := (s8_05a f || s8_05b f) && s8_05c f && !s8_05d f

/-- § 8.05(e): "It is no defense that a person acted at the command or persuasion
of his spouse, unless he acted under compulsion that would establish a defense
under this section." True when the spouse's command gives no defense. -/
def s8_05e (f : DuressFacts) : Bool := f.spouseCommandOrPersuasion && !duress f

private def gunToHead : DuressFacts :=
  { offense := .second, threatOfDeathOrSBI := true, imminent := true,
    overcomesReasonableFirmness := true }

#guard s8_05a gunToHead && !s8_05b gunToHead && duress gunToHead
#guard !duress { gunToHead with imminent := false }
#guard !duress { gunToHead with overcomesReasonableFirmness := false }
#guard !duress { gunToHead with actedBecauseOfIt := false }
#guard !duress { gunToHead with placedHimself := some .reckless, compulsionProbable := true }
#guard duress { gunToHead with placedHimself := some .criminalNegligence, compulsionProbable := true }
#guard duress { gunToHead with placedHimself := some .knowing, compulsionProbable := false }
#guard duress { offense := .classB, forceThreatened := true, overcomesReasonableFirmness := true }
#guard !duress { offense := .stateJail, forceThreatened := true, overcomesReasonableFirmness := true }
#guard s8_05e { offense := .classB, spouseCommandOrPersuasion := true }
#guard !s8_05e { gunToHead with spouseCommandOrPersuasion := true }

/-! ## § 8.06: entrapment -/

/-- Who did the inducing. -/
inductive Inducer where
  /-- "personnel of the state and local law enforcement agencies". -/
  | stateOrLocalPersonnel
  /-- Personnel of those agencies "of the United States". -/
  | unitedStatesPersonnel
  /-- "any person acting in accordance with instructions from such agents". -/
  | actingOnInstructions
  /-- Anyone else. (b) says "includes", so a finding that he is none the less a
  "law enforcement agent" is left open. A private person acting on his own is
  not one. -/
  | someoneElse (foundAgent : Bool)
  deriving DecidableEq, Repr

/-- § 8.06(b): "'law enforcement agent' includes" the three. -/
def s8_06b : Inducer → Bool
  | .stateOrLocalPersonnel | .unitedStatesPersonnel | .actingOnInstructions => true
  | .someoneElse found => found

/-- What the agent did. -/
inductive Means where
  /-- "Conduct merely affording a person an opportunity to commit an offense". -/
  | merelyOpportunity
  /-- "persuasion or other means"; `likelyToCausePersons`: "likely to cause
  persons to commit the offense". **A choice:** "persons" is people generally,
  not this actor (`CaseLaw.whosePersuasion`). -/
  | persuasionOrOther (likelyToCausePersons : Bool)
  deriving DecidableEq, Repr

structure EntrapmentFacts where
  inducer : Inducer
  means : Means
  /-- "the actor engaged in the conduct charged because he was induced to do
  so". -/
  actedBecauseInduced : Bool
  /-- The actor was already disposed to commit the offense. The text does not
  ask. -/
  predisposed : Bool := false
  deriving DecidableEq, Repr

/-- § 8.06(a), second sentence: merely affording an opportunity "does not
constitute entrapment". The means that can. -/
def s8_06a_means : Means → Bool
  | .merelyOpportunity => false
  | .persuasionOrOther likely => likely

/-- § 8.06(a): "the actor engaged in the conduct charged because he was induced
to do so by a law enforcement agent using persuasion or other means likely to
cause persons to commit the offense." -/
def s8_06a (f : EntrapmentFacts) : Bool :=
  s8_06b f.inducer && f.actedBecauseInduced && s8_06a_means f.means

private def pressed : EntrapmentFacts :=
  { inducer := .stateOrLocalPersonnel, means := .persuasionOrOther true, actedBecauseInduced := true }

#guard s8_06a pressed && s8_06a { pressed with inducer := .actingOnInstructions }
#guard s8_06a { pressed with inducer := .unitedStatesPersonnel }
#guard !s8_06a { pressed with inducer := .someoneElse false }
#guard !s8_06a { pressed with means := .merelyOpportunity }
#guard !s8_06a { pressed with means := .persuasionOrOther false }
#guard !s8_06a { pressed with actedBecauseInduced := false }

/-! ## What follows from the words -/

def cites : List (Code × String) :=
  [(.PE, "3.01"), (.PE, "3.02"), (.PE, "3.03"), (.PE, "3.04"), (.PE, "8.05"), (.PE, "8.06"),
   (.PE, "1.05"), (.PE, "2.03"), (.PE, "2.04"), (.PE, "22.02"), (.PE, "22.04"), (.PE, "32.53"),
   (.PE, "31.09"), (.PE, "33.021"), (.LG, "54.006"), (.LG, "54.012"), (.HS, "481.132"), (.CR, "21.24"),
   (.CR, "42.0197"), (.GV, "311.014")]

#guard citesExist cites

/-- A single offense is never an episode, however its facts are described. -/
theorem episode_needs_two (e : Episode) (h : e.offenses < 2) : criminalEpisode e = false := by
  simp [criminalEpisode]; omega

/-- "regardless of whether the harm is directed toward or inflicted upon more
than one person or item of property". -/
theorem victims_irrelevant (e : Episode) (n : Nat) :
    criminalEpisode { e with victimsOrItems := n } = criminalEpisode e := rfl

/-- A notice filed in time stays in time if filed earlier. -/
theorem earlier_notice (n : Notice) (d d' : Day) (hd : d' ≤ d)
    (h : s3_02b { n with filed := some d } = true) :
    s3_02b { n with filed := some d' } = true := by
  simp only [s3_02b, noticeRequired, Option.any_some, Bool.or_eq_true, decide_eq_true_eq] at h ⊢
  rcases h with h | h
  · exact Or.inl h
  · exact Or.inr (Nat.le_trans hd h)

/-- An offense joined the first time is never barred from the new trial. -/
theorem formerly_joined_not_barred (r : NewTrial) (h : r.joinedInFormer = true) :
    s3_02c r = false := by
  simp [s3_02c, h]

/-- Nor is one whose evidence was not then known. -/
theorem unknown_evidence_not_barred (r : NewTrial) (h : r.probableGuiltEvidenceKnown = false) :
    s3_02c r = false := by
  simp [s3_02c, h]

/-- Where the defendant has the right, a finding about prejudice changes
nothing. -/
theorem right_needs_no_prejudice (p : Prosecution) (b : Bool) (h : severance p = .right) :
    severance { p with unfairPrejudiceFound := b } = .right := by
  have e1 : s3_04a { p with unfairPrejudiceFound := b } = s3_04a p := rfl
  have e2 : s22_04h { p with unfairPrejudiceFound := b } = s22_04h p := rfl
  have e3 : s32_53d { p with unfairPrejudiceFound := b } = s32_53d p := rfl
  have e4 : s54_006 { p with unfairPrejudiceFound := b } = s54_006 p := rfl
  have e5 : s3_04c { p with unfairPrejudiceFound := b } = s3_04c p := rfl
  unfold severance at h ⊢
  rw [e1, e2, e3, e4, e5]
  split at h
  · cases h
  · split at h
    · cases h
    · split at h
      · split at h <;> cases h
      · simp [*]

/-- The right is the rule: joined under § 3.02, with none of the displacing
provisions and some offense that § 3.03 does not describe, the defendant has
it. -/
theorem unlisted_offense_gives_right (p : Prosecution) (o : Offense) (ho : o ∈ p.offenses)
    (hd : described p o = false) (ha : s3_04a p = true) (h1 : s22_04h p = false)
    (h2 : s32_53d p = false) (h3 : s54_006 p = false) : severance p = .right := by
  have hc : s3_04c p = false := by
    simp only [s3_04c, List.all_eq_false]
    exact ⟨o, ho, by simp [hd]⟩
  simp [severance, ha, h1, h2, h3, hc]

/-- **The two readings of (c) part ways** when an intoxication assault is joined
with a theft: a right under `each`, none under `any`. -/
theorem readings_differ :
    severance { offenses := [dwi, theft] } .each = .right ∧
    severance { offenses := [dwi, theft] } .any = .noRight := by decide

/-- **§ 22.04(h) removes more than (c) does.** A first degree injury to a child
joined with a theft would leave a right under (a) and (c) alone, as the theft is
not listed; (h) takes the episode out of § 3.04, and a finding of prejudice gives
no relief under it either. -/
theorem s22_04h_removes_all :
    s3_04c { offenses := [child, theft] } = false ∧
    severance { offenses := [child, theft], unfairPrejudiceFound := true } = .doesNotApply := by
  decide

/-- **Severance lifts mandatory stacking.** Joined, two mass-shooting assaults
carry sentences that "run consecutively" (§ 3.03(c)). If the court finds unfair
prejudice and tries them apart, (b) says § 3.03 does not apply, and concurrent
sentences are open. -/
theorem severed_mass_shooting_may_run_concurrently :
    severance { offenses := [mass, mass], unfairPrejudiceFound := true } = .mayRelieve ∧
    (s3_04b true).any (·.contains .concurrently) = true := by decide

/-- A felony takes a threat of imminent death or serious bodily injury; force or
a lesser threat is not enough. -/
theorem felony_needs_deadly_imminent_threat (f : DuressFacts) (hf : f.offense.isFelony = true)
    (h : duress f = true) : f.threatOfDeathOrSBI = true ∧ f.imminent = true := by
  simp [duress, s8_05a, s8_05b, hf] at h
  exact h.1.1.1

/-- For an offense that is not a felony, whatever meets (a) meets (b). -/
theorem a_within_b (f : DuressFacts) (hf : f.offense.isFelony = false) (h : s8_05a f = true) :
    s8_05b f = true := by
  simp only [s8_05a, Bool.and_eq_true] at h
  simp [s8_05b, hf, h.1.1, h.2]

/-- (c) governs both (a) and (b). -/
theorem duress_needs_firmness (f : DuressFacts) (h : f.overcomesReasonableFirmness = false) :
    duress f = false := by
  simp [duress, s8_05c, h]

/-- A spouse's command neither adds to the defense nor takes from it. -/
theorem spouse_irrelevant (f : DuressFacts) (b : Bool) :
    duress { f with spouseCommandOrPersuasion := b } = duress f := rfl

/-- "Conduct merely affording a person an opportunity" is never entrapment,
whoever offers it. -/
theorem opportunity_not_entrapment (f : EntrapmentFacts) (h : f.means = .merelyOpportunity) :
    s8_06a f = false := by
  simp [s8_06a, s8_06a_means, h]

/-- Under the reading computed, the actor's predisposition makes no
difference. -/
theorem predisposition_immaterial (f : EntrapmentFacts) (b : Bool) :
    s8_06a { f with predisposed := b } = s8_06a f := rfl

/-! ### Questions for case law -/

namespace CaseLaw

/-- Does the last day for the § 3.02(b) notice move off a weekend? -/
def noticeDayWeekend : OpenQuestion where
  sections := [(.PE, "3.02"), (.PE, "1.05"), (.GV, "311.014")]
  question := "When the 30th day before trial is a Saturday, Sunday or legal holiday, does the \
    last day for the notice of § 3.02(b) move?"
  assumed := "It does not move (`noticeDeadline`)."

theorem noticeDayWeekend_settled : Settled noticeDayWeekend := sorry

/-- `listed2`: whom the age clause of § 3.03(b)(2)(A) reaches. -/
def ageClauseAndOnlineSolicitation : OpenQuestion where
  sections := [(.PE, "3.03"), (.PE, "33.021")]
  question := "In § 3.03(b)(2)(A), does \"committed against a victim younger than 17 years of \
    age\" qualify an offense under § 33.021 too, or only one under § 21.02, 21.11, 25.02 or 43.25?"
  assumed := "Only the second group: any § 33.021 offense is listed (`listed2`)."

theorem ageClauseAndOnlineSolicitation_settled : Settled ageClauseAndOnlineSolicitation := sorry

/-- Listed and unlisted offenses tried together (`readings_differ`). *Werner v.
State*, Nos. PD-0326-13, PD-0327-13 (Tex. Crim. App.), says in passing that the
judge may not deny severance "unless the defendant has been charged with an
offense listed in Section 3.03(b)"; no listed offense was before it, so it does
not decide the mixed case. -/
def listedAndUnlisted : OpenQuestion where
  sections := [(.PE, "3.04"), (.PE, "3.03")]
  question := "When an offense described by § 3.03(b) or (c) is joined with one that is not, \
    does § 3.04(c) take away the right to sever?"
  assumed := "No: the exception applies only when every joined offense is described \
    (`s3_04c`, `.each`)."

theorem listedAndUnlisted_settled : Settled listedAndUnlisted := sorry

def gangFindingBeforeJudgment : OpenQuestion where
  sections := [(.PE, "3.04"), (.PE, "3.03"), (.CR, "42.0197")]
  question := "Before there is a judgment, is an offense on which the State seeks a finding under \
    art. 42.0197 one \"described by\" § 3.03(b)(4), so that severance is not of right?"
  assumed := "No: only an offense whose judgment contains the finding \
    (`Offense.gangFindingInJudgment`)."

theorem gangFindingBeforeJudgment_settled : Settled gangFindingBeforeJudgment := sorry

def cSeveranceUnderB : OpenQuestion where
  sections := [(.PE, "3.04"), (.PE, "3.03")]
  question := "Are separate trials ordered under § 3.04(c) a \"severance under this section\", so \
    that under (b) § 3.03 does not apply and the sentences may be stacked or not?"
  assumed := "Yes (`s3_04b`, `severed_mass_shooting_may_run_concurrently`)."

theorem cSeveranceUnderB_settled : Settled cSeveranceUnderB := sorry

def misdemeanorThreatImminence : OpenQuestion where
  sections := [(.PE, "8.05")]
  question := "For an offense that is not a felony, must the threat of force under § 8.05(b) be \
    of imminent force, as (a) requires of death or serious bodily injury?"
  assumed := "No: (b) does not say it (`s8_05b`)."

def misdemeanorThreatImminence_statute : StatuteAnswer misdemeanorThreatImminence where
  citation := "Tex. Penal Code § 8.05(b)"
  code := .PE
  sect := "8.05"
  words := "it is an affirmative defense to prosecution that the actor engaged in the proscribed \
    conduct because he was compelled to do so by force or threat of force."
  holding := "Subsection (a) requires a threat of 'imminent' death or serious bodily injury. Subsection \
    (b), for an offense that is not a felony, asks only for 'force or threat of force' and \
    omits the word, so imminence is not required. The force or threat must still meet the test \
    of compulsion in (c), and the defense is unavailable in the situation described in (d)."
  changed := false

/-- By whom "likely to cause persons" is measured. Opinion 1774623 (a court of
appeals), n.4, points to the discussion of the objective and subjective tests in
the panel opinion in *Langford v. State*, 571 S.W.2d 326, 328 (Tex. Crim. App.
1978), and says that opinion was later overruled en banc, 578 S.W.2d 737 (1979).
Neither *Langford* opinion has been read here, so this file does not rest on the
panel opinion. Later opinions carry the point: *Norman v. State*, 588 S.W.2d
340, 346 (Tex. Crim. App. 1979), cited in 1774623 for the "objective" test; and *England v. State*,
887 S.W.2d 902, 913 (Tex. Crim. App. 1994), which opinion 1591717 (a court of
appeals) reports as a two-pronged test, subjective (the actor was induced) and
objective (the conduct would have induced an ordinary person). The stub stays
because neither *Norman* nor *England* is filed under
`data/raw/caselaw/candidates/opinions/`, where `tools/check_rulings.py` could
check a quotation. -/
def whosePersuasion : OpenQuestion where
  sections := [(.PE, "8.06")]
  question := "Are the means \"likely to cause persons to commit the offense\" judged by their \
    effect on people generally, or on this actor with his predisposition?"
  assumed := "On people generally (an ordinary law-abiding person); predisposition is immaterial \
    (`Means.persuasionOrOther`, `predisposition_immaterial`)."

def whosePersuasion_ruling : Ruling whosePersuasion where
  citation := "England v. State, 887 S.W.2d 902, 914 (Tex. Crim. App. 1994)"
  opinion := 1756958
  court := .highest
  words := "Once inducement is shown, the issue becomes whether the persuasion was such as to cause an \
    ordinarily lawabiding person of average resistance nevertheless to commit the offense. \
    This is the objective component of § 8.06."
  holding := "The means are judged by their effect on an ordinarily law-abiding person of average \
    resistance, not on this actor. The actor must separately show that he was in fact induced, \
    and evidence bearing on his predisposition can be relevant to that separate question only."
  changed := false
  currency := "PE 8.06 was last amended in 1993 and its words are those England construed."

def aggregatedTheftIsOneOffense : OpenQuestion where
  sections := [(.PE, "3.04"), (.PE, "31.09")]
  question := "Are thefts aggregated under § 31.09 \"two or more offenses\" that the defendant \
    may sever under § 3.04(a)?"
  assumed := "No: aggregated, they are one offense (`offensesFromTakings`)."

def aggregatedTheftIsOneOffense_ruling : Ruling aggregatedTheftIsOneOffense where
  citation := "Wages v. State, 573 S.W.2d 804, 806 (Tex. Crim. App. 1978)"
  opinion := 1773842
  court := .highest
  words := "It is clear that the aggregation principle enunciated in Sec. 31.09 operates to \
    create one offense. This provision applies when the amounts taken are obtained “pursuant to \
    one scheme and continuing course of conduct.” It is axiomatic that you cannot sever one \
    offense."
  holding := "Theft amounts aggregated under § 31.09 make one offense, so § 3.04(a) gives no \
    right to sever them."
  changed := false
  currency := "§ 31.09 was last amended in 1993 and still says the conduct \"may be considered \
    as one offense\", the words the court quoted. § 3.04(a) reads as it did apart from the \
    dropped words \"of this code\". Later decisions were not searched."

end CaseLaw

end TxLaw.Rules.PE.JoinderDuressAndEntrapment
