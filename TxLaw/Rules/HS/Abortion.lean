import TxLaw.Invalid

/-!
# Abortion: HS §§ 170A.001–170A.007, 170A.0021, 170A.0022, 170A.0023, 171.201–171.212, 171.2011, CV arts. 4512.1–4512.6

The Health and Safety Code chapter 170A (the Human Life Protection Act), chapter
171 subchapter H (the private civil action added by S.B. 8, 2021), §§ 170.002
and 245.002, and the pre-1973 criminal articles now printed as arts.
4512.1–4512.6 of Vernon's Civil Statutes. From the official text as downloaded
(current through the 89th Legislature, 2nd Called Session, 2025).

**Dated texts.** A rule that turns on a text that changed takes a `Day`.

| What | Before 20 June 2025 | From 20 June 2025 (S.B. 31) |
|---|---|---|
| § 170A.002(b) | three conditions, including (b)(3), the manner of the abortion | (b)(3) gone; (c-1), (c-2) added |
| unborn child's chance | a condition of the exception; excused by a "serious risk" of impairment | a separate duty, § 170A.0021; excused by a "greater risk" of impairment |
| accidental death | § 170A.002(d) | § 170A.0023(b) |
| § 171.002(3) "medical emergency" | its own definition | § 170A.002(b)(2) |
| § 171.2011 | not yet enacted | subchapter H reaches only abortions otherwise prohibited |
| art. 4512.6 | "medical advice ... saving the life of the mother" | "medical emergency" |

Chapter 170A took effect on 25 August 2022 (H.B. 1280 (2021) § 3: the 30th day
after a Supreme Court judgment returning the question to the states).
Subchapter H took effect 1 September 2021. The older texts are read from the
enrolled S.B. 31 (89th R.S.), H.B. 1280 (87th R.S.) and H.B. 3058 (88th R.S.),
in `data/raw/session-laws`.

**Court holdings recorded.** *Roe v. Wade*, 410 U.S. 113 (1973), struck the
Texas articles "as a unit"; *Dobbs* (24 June 2022) overruled *Roe*. Both are in
the `Invalidation`s of § 6. Art. 4512.5 was not attacked in *Roe* and has none.

**Readings taken from courts.** "Reasonable medical judgment" is met if some
reasonably prudent physician could reach the conclusion: the State must prove
that none would (*State v. Zurawski*, 690 S.W.3d 644 (Tex. 2024)). The
condition need not be imminent (*In re State*, 682 S.W.3d 890 (Tex. 2023)).
S.B. 31 (2025) § 15 says its exceptions are to be construed consistently with
both opinions. Its § 20 says a chapter of civil statute it amends, which takes
in arts. 4512.1–4512.6, is construed as consistent with the decisions that a
pregnant female who obtains or attempts an abortion for herself is not guilty,
as principal or accomplice (`byThePregnantWoman` in § 6).

**Facts, not conclusions.** A `Judgment` is what one reasonably prudent
physician, knowing the case, concludes about the patient's body. Whether such a
conclusion was open to a reasonable physician is a finding of fact; the block
takes the list as found and applies the statute to it.

**Not modelled.** Whether arts. 4512.1–4512.6 survive implied repeal
(`q4512InForce`); § 170A.0021(c)–(d) (treatment that need not be delayed);
§ 170A.0023(b) as an exception to art. 4512 (accidental death); the record
duties of §§ 171.203(d) and 171.205(b)–(c); the constitutional framework of *Roe* and *Planned
Parenthood v. Casey* (trimesters, viability, undue burden beyond § 171.209's
dates); state constitutional challenges; § 170A.006; professional discipline
under § 170A.007 and the Occupations Code; the Attorney General's lack of
criminal authority (*State v. Stephens*, a constitutional holding); the
aiding-or-abetting exclusions of § 171.2011(b); the affirmative defenses of
§ 171.208(f) (a reasonable belief, after a reasonable investigation, that the
physician had complied or would comply) and their burden of proof under (f-1);
venue and fees under
§§ 171.208–171.210; the time to sue, § 171.208(d), which is in
`TxLaw.Rules.HS.HeartbeatActLimitations`; subchapters A–G of chapter 171; H.B. 7 (2025, 2nd C.S.);
who is a party to an offense beyond the pregnant woman. Former CPRC § 74.552
and Penal Code § 9.35 (H.B. 3058, 2023; repealed 2025) are modelled from the
enrolled act: neither is in the corpus. This is a reading aid, not legal or
medical advice.
-/

namespace TxLaw.Rules.HS.Abortion

/-! ## 1. Types: what was done and what was found -/

/-- What the act was done to do, for the exclusions of § 245.002(1)(A)–(C). -/
inductive Purpose where
  | other
  /-- "save the life or preserve the health of an unborn child" -/
  | helpUnbornChild
  /-- "remove a dead, unborn child whose death was caused by spontaneous abortion" -/
  | removeDeadAfterMiscarriage
  /-- "remove an ectopic pregnancy" -/
  | removeEctopic
  deriving DecidableEq, Repr

/-- The pregnancy complication a treatment responded to, for former CPRC § 74.552(a). -/
inductive Complication where
  /-- "an ectopic pregnancy at any location" -/
  | ectopic
  /-- "a previable premature rupture of membranes" -/
  | previableRupture
  | other
  deriving DecidableEq, Repr

/-- An act done to or by a pregnant woman, under chapter 170A. -/
structure Act where
  /-- "using or prescribing an instrument, a drug, a medicine, or any other
  substance, device, or means" (§ 245.002(1)). -/
  usesInstrumentDrugOrMeans : Bool := true
  /-- The actor's intent: "with the intent to cause the death of an unborn child". -/
  intendsDeathOfUnbornChild : Bool := true
  /-- "of a woman known to be pregnant". -/
  womanKnownPregnant : Bool := true
  purpose : Purpose := .other
  /-- "birth control devices or oral contraceptives". -/
  birthControl : Bool := false
  /-- Nothing was performed or induced: an attempt. § 170A.002(a) reaches an
  attempt; § 170.002(a) says "perform" only, and § 171.204(a) "perform or
  induce" only. -/
  attemptOnly : Bool := false
  /-- § 170A.002(a): "knowingly". -/
  knowingly : Bool := true
  byLicensedPhysician : Bool := false
  /-- The actor is the pregnant female herself (§ 170A.003). -/
  byThePregnantWoman : Bool := false
  /-- "an unborn child dies as a result" (§ 170A.004(b)). -/
  unbornChildDies : Bool := true
  /-- § 170A.002(c): the person knew the risk "arose from a claim or diagnosis
  that the female would engage in conduct that might result in" her death or
  impairment. -/
  knewRiskFromSelfHarmClaim : Bool := false
  /-- The unborn child has a diagnosed severe and irreversible condition. No
  provision of chapter 170A reads this; § 170.002(b)(3) does. -/
  fetalDiagnosis : Bool := false
  /-- The actor believes in good faith that an exception is met. Chapter 170A
  does not read this either. -/
  goodFaithBelief : Bool := false
  /-- What the treatment responded to (former CPRC § 74.552(a)). -/
  respondsTo : Complication := .other
  /-- The actor "exercised reasonable medical judgment in providing medical
  treatment" (former CPRC § 74.552(a)); a finding of fact. -/
  treatedWithReasonableMedicalJudgment : Bool := false
  deriving Repr

/-- What one reasonably prudent physician, knowing the case, concludes about the
woman. Each field is a medical finding; § 170A.002(b)(2) names what must be
found. -/
structure Judgment where
  /-- "a ... physical condition" (not a psychological one, not a condition of the child only). -/
  physicalCondition : Bool
  /-- "aggravated by, caused by, or arising from a pregnancy". -/
  fromPregnancy : Bool
  /-- "life-threatening": "capable of causing death or potentially fatal" (§ 170A.002(c-2)). -/
  lifeThreatening : Bool
  /-- "places the female at risk of death ... unless the abortion is performed". -/
  riskOfDeath : Bool
  /-- "poses a serious risk of substantial impairment of a major bodily function
  unless the abortion is performed". -/
  riskOfImpairment : Bool
  /-- The risk is imminent. The exception does not read this (§ 170A.002(c-1)(1);
  *In re State*). -/
  imminent : Bool := false
  /-- She has already suffered physical impairment. Not read either ((c-1)(2)). -/
  alreadyImpaired : Bool := false
  deriving Repr

/-- The conclusions reasonably prudent physicians, knowing the case, could
reach. Empty: none would find any condition. -/
abbrev Judgments := List Judgment

/-- How the abortion is performed, for the unborn child's chance of survival.
The three risk fields are findings about the manner that gives that chance. The
former and present texts word the impairment risk differently, so it has two. -/
structure Manner where
  /-- "provides the best opportunity for the unborn child to survive". -/
  bestChanceForChild : Bool := true
  /-- That manner "would create ... a greater risk of the pregnant female's
  death" (former § 170A.002(b)(3)(A) and § 170A.0021(b)(1)). -/
  greaterRiskOfDeath : Bool := false
  /-- Former (b)(3)(B): "a serious risk of substantial impairment of a major
  bodily function of the pregnant female". -/
  seriousRiskOfImpairment : Bool := false
  /-- § 170A.0021(b)(2): "a greater risk of ... substantial impairment of a major
  bodily function of the pregnant female". -/
  greaterRiskOfImpairment : Bool := false
  deriving Repr

/-! ## 2. Definitions of "abortion" -/

/-- § 245.002(1), which §§ 170A.001(1) and 171.002(1) adopt: "the act of using
or prescribing [a means] with the intent to cause the death of an unborn child
of a woman known to be pregnant. The term does not include birth control devices
or oral contraceptives. An act is not an abortion if the act is done with the
intent to" (A) help the unborn child, (B) remove a child dead by spontaneous
abortion, or (C) remove an ectopic pregnancy. -/
def isAbortion (a : Act) : Bool :=
  a.usesInstrumentDrugOrMeans && a.intendsDeathOfUnbornChild && a.womanKnownPregnant &&
  !a.birthControl && a.purpose == .other

/-! ## 3. Chapter 170A -/

/-- The texts of § 170A.002. -/
inductive Version where
  /-- H.B. 1280 (2021), in force from 25 August 2022. -/
  | v2022
  /-- S.B. 31 (2025), in force from 20 June 2025. -/
  | v2025
  deriving DecidableEq, Repr

def Version.since : Version → Day
  | .v2022 => date 2022 8 25
  | .v2025 => date 2025 6 20

def Version.all : List Version := [.v2022, .v2025]

/-- The version in force on day `d`: the latest that took effect on or before it. -/
def versionOn (d : Day) : Option Version := inForceOn Version.since Version.all d

/-- The findings (b)(2) asks for, in one physician's judgment. -/
def Judgment.meets (j : Judgment) : Bool :=
  j.physicalCondition && j.fromPregnancy && j.lifeThreatening &&
  (j.riskOfDeath || j.riskOfImpairment)

/-- § 170A.002(b)(1): "the person performing, inducing, or attempting the
abortion is a licensed physician". -/
def s170A002b1 (a : Act) : Bool := a.byLicensedPhysician

/-- § 170A.002(b)(2): "in the exercise of reasonable medical judgment, the
pregnant female ... has a life-threatening physical condition aggravated by,
caused by, or arising from a pregnancy that places the female at risk of death
or poses a serious risk of substantial impairment of a major bodily function
unless the abortion is performed or induced." **Reading** (*Zurawski*): met if
some reasonably prudent physician could so conclude. -/
def s170A002b2 (js : Judgments) : Bool := js.any Judgment.meets

/-- Former § 170A.002(b)(3) (until 20 June 2025): the abortion is performed "in
a manner that, in the exercise of reasonable medical judgment, provides the best
opportunity for the unborn child to survive unless, in the reasonable medical
judgment, that manner would create: (A) a greater risk of the pregnant female's
death; or (B) a serious risk of substantial impairment of a major bodily
function". -/
def s170A002b3 (m : Manner) : Bool :=
  m.bestChanceForChild || m.greaterRiskOfDeath || m.seriousRiskOfImpairment

/-- § 170A.002(c): "A physician may not take an action authorized under
Subsection (b)" knowing the risk arose from a claim that she would harm herself. -/
def s170A002c (a : Act) : Bool := a.knewRiskFromSelfHarmClaim

/-- The exception of § 170A.002(b), with (c), in version `v`. -/
def exceptionIn (v : Version) (a : Act) (js : Judgments) (m : Manner) : Bool :=
  s170A002b1 a && s170A002b2 js && (v != .v2022 || s170A002b3 m) && !s170A002c a

/-- § 170A.002(a): "A person may not knowingly perform, induce, or attempt an
abortion", less the exception. -/
def prohibitedIn (v : Version) (a : Act) (js : Judgments) (m : Manner) : Bool :=
  isAbortion a && a.knowingly && !exceptionIn v a js m

/-- Does the act violate § 170A.002 on day `d`? `false` before 25 August 2022,
when the chapter was not in force. -/
def violates170AOn (d : Day) (a : Act) (js : Judgments) (m : Manner) : Bool :=
  match versionOn d with
  | none => false
  | some v => prohibitedIn v a js m

/-- Former CPRC § 74.552(a) and Penal Code § 9.35 (H.B. 3058), for conduct from
1 September 2023 until their repeal on 20 June 2025: that "the physician or
health care provider exercised reasonable medical judgment in providing medical
treatment to a pregnant woman in response to: (1) an ectopic pregnancy at any
location; or (2) a previable premature rupture of membranes." An affirmative
defense in a civil action and a justification in a criminal one. **A choice:** the window is
read by the day of the conduct. Health care providers who are not physicians are
not modelled. -/
def hb3058Defence (d : Day) (a : Act) : Bool :=
  date 2023 9 1 ≤ d && d < date 2025 6 20 && a.byLicensedPhysician &&
  a.treatedWithReasonableMedicalJudgment &&
  (a.respondsTo == .ectopic || a.respondsTo == .previableRupture)

/-- § 170A.004: "A person who violates Section 170A.002 commits an offense ...
a felony of the second degree, except that the offense is a felony of the first
degree if an unborn child dies as a result of the offense." § 170A.003 keeps the
chapter from reaching the pregnant female; former Penal Code § 9.35 justifies
while it was in force. -/
def offense170AOn (d : Day) (a : Act) (js : Judgments) (m : Manner) : Option Grade :=
  if violates170AOn d a js m && !a.byThePregnantWoman && !hb3058Defence d a then
    some (if a.unbornChildDies then .first else .second)
  else none

/-- § 170A.005: "a civil penalty of not less than $100,000 for each violation",
which "The attorney general shall file an action to recover". In cents; 0 if no
penalty lies. -/
def civilPenaltyMinimumOn (d : Day) (a : Act) (js : Judgments) (m : Manner) : Cents :=
  if violates170AOn d a js m && !a.byThePregnantWoman && !hb3058Defence d a then 100_000_00 else 0

/-- § 170A.0021(b): "It is an exception to the application of Subsection (a)
that, in a physician's reasonable medical judgment, the manner of treatment
required by that subsection would create a greater risk of: (1) the pregnant
female's death; or (2) substantial impairment of a major bodily function". -/
def s170A0021b (m : Manner) : Bool := m.greaterRiskOfDeath || m.greaterRiskOfImpairment

/-- § 170A.0021(a)–(b) (from 20 June 2025): a physician who treats a (b)(2)
condition "shall do so in a manner that, in the exercise of reasonable medical
judgment, provides the best opportunity for survival of an unborn child", less
(b). A duty of its own: § 170A.004 punishes violations of § 170A.002 only.
**A choice:** whether there is a (b)(2) condition is asked the same way as for
the exception (`s170A002b2`). -/
def breaches170A0021On (d : Day) (a : Act) (js : Judgments) (m : Manner) : Bool :=
  versionOn d == some .v2025 && a.byLicensedPhysician && s170A002b2 js &&
  !(m.bestChanceForChild || s170A0021b m)

/-! ## 4. A court order asked for in advance -/

/-- What a physician's verified pleading asserted (*In re State*, 2023). Each
field is whether the words are there, not whether they are true. -/
structure Pleading where
  /-- "good faith belief" that the patient meets the exception. -/
  assertsGoodFaithBelief : Bool
  /-- that this is her "reasonable medical judgment". -/
  assertsReasonableMedicalJudgment : Bool
  /-- that the patient has a "life-threatening physical condition". -/
  assertsLifeThreateningCondition : Bool
  /-- that the condition is "aggravated by, caused by, or arising from a
  pregnancy". -/
  assertsArisingFromPregnancy : Bool
  /-- that the condition places her at the risk (b)(2) names unless an abortion
  is performed. -/
  assertsRiskWithoutAbortion : Bool
  deriving Repr

/-- Does the pleading assert what § 170A.002(b)(2) requires? A good-faith belief
is not one of the elements. Only (b)(2) is asked about, the part the court
addressed. `false` before chapter 170A took effect: there was no such exception. -/
def pleadingShowsB2On (d : Day) (p : Pleading) : Bool :=
  (versionOn d).isSome && p.assertsReasonableMedicalJudgment &&
  p.assertsLifeThreateningCondition && p.assertsArisingFromPregnancy &&
  p.assertsRiskWithoutAbortion

/-! ## 5. Subchapter H of chapter 171 (S.B. 8) -/

/-- The heartbeat test and the physician's belief, §§ 171.203–171.205. -/
structure Heartbeat where
  /-- The physician tested as § 171.203(c) requires. -/
  tested : Bool := true
  /-- A fetal heartbeat was detected. -/
  detected : Bool := true
  /-- "a physician believes a medical emergency exists that prevents
  compliance" (§ 171.205(a)). "Medical emergency" is § 171.002(3): until 20 June
  2025 a life-threatening condition from pregnancy that, "as certified by a
  physician", places the woman in danger; since then "a condition described by
  Section 170A.002(b)(2)", which speaks of reasonable medical judgment. Whether
  the newer definition makes the belief answer to that judgment is not decided
  here: the field is the physician's belief, as § 171.205(a) words it. -/
  believesEmergency : Bool := false
  deriving Repr

/-- § 171.204(a)–(b): "Except as provided by Section 171.205, a physician may
not knowingly perform or induce an abortion on a pregnant woman if the physician
detected a fetal heartbeat ... or failed to perform a test"; a test that detects
none is no violation. From 20 June 2025 § 171.2011(a) adds: "only to an abortion
that is otherwise prohibited by law and that is not subject to an exception
provided by law", read here as chapter 170A. -/
def violatesSubchapterHOn (d : Day) (a : Act) (h : Heartbeat) (js : Judgments) (m : Manner) : Bool :=
  date 2021 9 1 ≤ d && isAbortion a && a.knowingly && a.byLicensedPhysician &&
  !a.attemptOnly && !h.believesEmergency && (h.detected || !h.tested) &&
  (d < date 2025 6 20 || violates170AOn d a js m)

/-- Who might act. -/
inductive Actor where
  /-- "Any person, other than an officer or employee of a state or local
  governmental entity" (§ 171.208(a)). -/
  | privatePerson
  /-- One "who impregnated the abortion patient through an act of rape, sexual
  assault, incest," or another prohibited act (§ 171.208(j)). -/
  | impregnatorByCrime
  | attorneyGeneral
  | medicalBoard
  | nursingBoard
  | pharmacyBoard
  | healthAndHumanServices
  | prosecutor
  /-- Any other state or local officer, employee or political subdivision. -/
  | otherPublic
  deriving DecidableEq, Repr

/-- By what proceeding. -/
inductive Vehicle where
  /-- The civil action of § 171.208. -/
  | civilAction
  /-- Discipline of a licensee under the Occupations Code or agency rules. -/
  | licenceDiscipline
  /-- Prosecution under Penal Code chapters 19 and 22. -/
  | homicideOrAssaultCharge
  /-- The civil penalty of § 170A.005. -/
  | civilPenalty170A
  deriving DecidableEq, Repr

/-- What the proceeding says was violated. -/
inductive Basis where
  /-- The testing and heartbeat requirements of subchapter H. -/
  | subchapterH
  /-- Another law that itself regulates or prohibits abortion. -/
  | otherAbortionLaw
  deriving DecidableEq, Repr

/-- Does §§ 171.207–171.208 bar this proceeding? (a): subchapter H "shall be
enforced exclusively through the private civil actions described in Section
171.208. No enforcement of this subchapter, and no enforcement of Chapters 19
and 22, Penal Code, in response to violations of this subchapter, may be taken
or threatened by" any public actor. (b)(3): not to "limit the enforceability of
any other laws that regulate or prohibit abortion". **Reading** (*Whole Woman's
Health v. Jackson*, 2022): a licensing statute that lets an agency discipline is
not itself such a law, so discipline based on subchapter H is barred. `false`
before 1 September 2021, when there was no such limit. -/
def barredBy207On (d : Day) (who : Actor) (how : Vehicle) (basis : Basis) : Bool :=
  date 2021 9 1 ≤ d &&
  match basis with
  | .otherAbortionLaw => false
  | .subchapterH => !(who == .privatePerson && how == .civilAction)

/-- § 171.208(a), (j): who may bring the civil action. -/
def mayBringSuitOn (d : Day) (who : Actor) : Bool := date 2021 9 1 ≤ d && who == .privatePerson

/-- § 171.208(b)(2): "statutory damages in an amount of not less than $10,000
for each abortion", less § 171.208(c): "a court may not award relief under this
section" for performing or aiding "if the defendant demonstrates that the
defendant previously paid the full amount of statutory damages under Subsection
(b)(2) in a previous action for that particular abortion" (or for the particular
aiding conduct). `paidBefore` counts those of the `abortions` for which the
defendant demonstrates it. In cents. -/
def statutoryDamagesMinimum (abortions : Nat) (paidBefore : Nat := 0) : Cents :=
  (abortions - paidBefore) * 10_000_00

-- § 171.208(c): damages once paid in full are not awarded again.
#guard statutoryDamagesMinimum 1 == 10_000_00
#guard statutoryDamagesMinimum 1 (paidBefore := 1) == 0
#guard statutoryDamagesMinimum 3 (paidBefore := 1) == 20_000_00

/-- § 171.209(e): the undue-burden defense "is not available if the United States
Supreme Court overrules Roe v. Wade ... or Planned Parenthood v. Casey ...,
regardless of whether the conduct ... occurred before". Keyed on the day the
court is asked, not the day of the conduct. -/
def undueBurdenDefenceOpen (askedOn : Day) (_conduct : Day) : Bool := askedOn < date 2022 6 24

/-! ## 6. The articles of 1925, now CV arts. 4512.1–4512.6

Before 1 January 1974 these were Penal Code arts. 1191–1196. -/

/-- An act under the old articles. -/
structure OldAct where
  womanPregnant : Bool := true
  /-- "any drug or medicine, or ... any violence or means whatever". -/
  usesDrugOrMeans : Bool := true
  /-- "designedly". -/
  designedly : Bool := true
  withHerConsent : Bool := true
  /-- "the life of the fetus or embryo shall be destroyed in the woman's womb". -/
  destroysInWomb : Bool := true
  /-- "or that a premature birth thereof be caused". -/
  causesPrematureBirth : Bool := false
  byLicensedPhysician : Bool := false
  /-- procured or attempted "by medical advice". -/
  onMedicalAdvice : Bool := false
  /-- "for the purpose of saving the life of the mother". -/
  toSaveMothersLife : Bool := false
  /-- Since 20 June 2025: procured, performed or attempted "due to a medical
  emergency" (art. 4512.6(a)). -/
  dueToMedicalEmergency : Bool := true
  /-- Art. 4512.3: "that such means were calculated to produce that result". -/
  calculatedToProduce : Bool := true
  motherDies : Bool := false
  /-- The actor is the pregnant female herself, who obtains or procures the
  abortion, or attempts to, "for herself" (S.B. 31 (2025) § 20(a)). -/
  byThePregnantWoman : Bool := false
  deriving Repr

/-- Art. 4512.1, second sentence: "By 'abortion' is meant that the life of the
fetus or embryo shall be destroyed in the woman's womb or that a premature birth
thereof be caused." -/
def isAbortion4512 (x : OldAct) : Bool := x.destroysInWomb || x.causesPrematureBirth

/-- Art. 4512.6 (art. 1196). Before 20 June 2025: "Nothing in this chapter
applies to an abortion procured or attempted by medical advice for the purpose
of saving the life of the mother." After (S.B. 31): "It is an exception to the
application of this chapter that an abortion is procured, performed, or
attempted due to a medical emergency", a condition described by
§ 170A.002(b)(2). -/
def s4512_6On (d : Day) (x : OldAct) (js : Judgments) : Bool :=
  if date 2025 6 20 ≤ d then x.dueToMedicalEmergency && s170A002b2 js
  else x.onMedicalAdvice && x.toSaveMothersLife

/-- Art. 4512.1: what the words reach on day `d`, the pregnant female left out:
S.B. 31 (2025) § 20(a) construes the chapter so that one "who obtains, attempts
to obtain, procures, or attempts to procure an abortion for herself is not
guilty as a party, principal, perpetrator, or accomplice". **A choice:** read
for every day, since the decisions § 20(b) cites run from 1880 to 1991
(`q4512WomanBefore2025`). Says nothing about whether the act can be punished;
see `punishable4512_1On`. -/
def reaches4512_1On (d : Day) (x : OldAct) (js : Judgments) : Bool :=
  !x.byThePregnantWoman &&
  x.designedly && x.womanPregnant && x.usesDrugOrMeans && isAbortion4512 x && !s4512_6On d x js

/-- Art. 4512.1: "not less than two nor more than five years; if it be done
without her consent, the punishment shall be doubled." Years. -/
def sentence4512_1 (x : OldAct) : Nat × Nat := if x.withHerConsent then (2, 5) else (4, 10)

/-- What § 4512.2 asks about a supplier. -/
structure Furnisher where
  /-- "furnishes the means for procuring an abortion". -/
  furnishesMeans : Bool
  /-- "knowing the purpose intended". -/
  knowsPurpose : Bool
  /-- The supplier is the pregnant female herself, furnishing the means for her
  own abortion (S.B. 31 (2025) § 20(a)). -/
  byThePregnantWoman : Bool := false
  deriving Repr

/-- Art. 4512.2: "Whoever furnishes the means for procuring an abortion knowing
the purpose intended is guilty as an accomplice." Less art. 4512.6, and less the
pregnant female herself (S.B. 31 § 20(a), as for `reaches4512_1On`). Another who
supplies her is not left out: `x.byThePregnantWoman` does not excuse `f`. -/
def accomplice4512_2On (d : Day) (x : OldAct) (js : Judgments) (f : Furnisher) : Bool :=
  f.furnishesMeans && f.knowsPurpose && !f.byThePregnantWoman && !s4512_6On d x js

/-- Art. 4512.3: "If the means used shall fail to produce an abortion, the
offender is nevertheless guilty of an attempt to produce abortion, provided it
be shown that such means were calculated to produce that result". Less art.
4512.6, and less the pregnant female herself (S.B. 31 § 20(a): "attempts to
obtain ... or attempts to procure"). -/
def attempt4512_3On (d : Day) (x : OldAct) (js : Judgments) : Bool :=
  !x.byThePregnantWoman && x.designedly && x.womanPregnant && x.usesDrugOrMeans && !isAbortion4512 x &&
  x.calculatedToProduce && !s4512_6On d x js

/-- Art. 4512.3: the fine for an attempt, "not less than one hundred nor more
than one thousand dollars". Cents. -/
def fine4512_3 : Cents × Cents := (100_00, 1_000_00)

/-- Art. 4512.4: "If the death of the mother is occasioned by an abortion so
produced or by an attempt to effect the same it is murder." -/
def murder4512_4On (d : Day) (x : OldAct) (js : Judgments) : Bool :=
  (reaches4512_1On d x js || attempt4512_3On d x js) && x.motherDies

/-- What art. 4512.5 asks. -/
structure Parturition where
  /-- "during parturition of the mother". -/
  duringParturition : Bool
  /-- "destroy the vitality or life in a child in a state of being born and
  before actual birth". -/
  destroysChildBeingBorn : Bool
  /-- "which child would otherwise have been born alive". -/
  wouldHaveBeenBornAlive : Bool
  deriving Repr

/-- Art. 4512.5: what the words reach. How art. 4512.6, which speaks of "an
abortion", bears on it is not modelled. -/
def reaches4512_5 (p : Parturition) : Bool :=
  p.duringParturition && p.destroysChildBeingBorn && p.wouldHaveBeenBornAlive

/-- *Roe v. Wade*, on one article. Art. 4512.5 was "not attacked". -/
def roe (art : String) : Invalidation :=
  { target := (.CV, art)
    provision := ""
    citation := "Roe v. Wade, 410 U.S. 113 (1973)"
    court := .scotus
    decided := date 1973 1 22
    facial := true
    words := "Our conclusion that Art. 1196 is unconstitutional means, of course, that the Texas abortion statutes, as a unit, must fall."
    holding := "The Texas criminal abortion articles (then Penal Code arts. 1191-1194 and 1196) violate the Due Process Clause of the Fourteenth Amendment. Overruled by Dobbs v. Jackson Women's Health Organization, 597 U.S. 215 (2022)."
    overruledOn := some (date 2022 6 24) }

def roe4512_1 : Invalidation := roe "4512.1"
def roe4512_2 : Invalidation := roe "4512.2"
def roe4512_3 : Invalidation := roe "4512.3"
def roe4512_4 : Invalidation := roe "4512.4"
def roe4512_6 : Invalidation := roe "4512.6"

/-- Every holding against these articles. -/
def holdings : List Invalidation := [roe4512_1, roe4512_2, roe4512_3, roe4512_4, roe4512_6]

/-- Is the article barred for conduct on `d`? -/
def barredOn (d : Day) (art : String) : Bool := barred holdings (.CV, art) d

/-- Can the act be punished under art. 4512.1? The words reach it and no holding
bars it. Assumes the article was not impliedly repealed (`q4512InForce`). -/
def punishable4512_1On (d : Day) (x : OldAct) (js : Judgments) : Bool :=
  reaches4512_1On d x js && !barredOn d "4512.1"

/-! ## 7. § 170.002, the third trimester -/

/-- What the physician "concludes in good faith according to the physician's best
medical judgment" (§ 170.002(b)), for a viable child in the third trimester. -/
structure ThirdTrimester where
  /-- "intentionally or knowingly". -/
  knowingly : Bool := true
  viable : Bool := true
  thirdTrimester : Bool := true
  byPhysician : Bool := true
  /-- (b)(1): "the fetus is not a viable fetus and the pregnancy is not in the third trimester". -/
  concludesNotViableNotThird : Bool := false
  /-- (b)(2): "necessary to prevent the death or a substantial risk of serious
  impairment to the physical or mental health of the woman". -/
  concludesNecessaryForHerHealth : Bool := false
  /-- (b)(3): "the fetus has a severe and irreversible abnormality, identified by
  reliable diagnostic procedures". -/
  concludesSevereAbnormality : Bool := false
  deriving Repr

/-- § 170.002(a)–(b): "a person may not intentionally or knowingly perform an
abortion on a woman who is pregnant with a viable unborn child during the third
trimester". "Abortion" is § 245.002(1) (§ 170.001(1)). (a) says "perform" only,
so an attempt, in which nothing was performed (`Act.attemptOnly`), is not
reached, unlike under § 170A.002(a). Current text; (b) "does not prohibit" a
physician who so concludes "at the time of the abortion". -/
def violates170_002 (a : Act) (t : ThirdTrimester) : Bool :=
  isAbortion a && !a.attemptOnly && t.knowingly && t.viable && t.thirdTrimester &&
  !(t.byPhysician && (t.concludesNotViableNotThird || t.concludesNecessaryForHerHealth ||
      t.concludesSevereAbnormality))

-- § 170.002(a) reaches performing, not attempting; § 170A.002(a) reaches both.
#guard violates170_002 { byLicensedPhysician := true } {}
#guard !violates170_002 { byLicensedPhysician := true, attemptOnly := true } {}
#guard violates170AOn (date 2023 1 1) { byLicensedPhysician := true, attemptOnly := true } [] {}

/-! ## 8. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.HS, "170A.001"), (.HS, "170A.002"), (.HS, "170A.0021"), (.HS, "170A.0022"),
   (.HS, "170A.0023"), (.HS, "170A.003"), (.HS, "170A.004"), (.HS, "170A.005"),
   (.HS, "171.002"), (.HS, "171.2011"), (.HS, "171.203"), (.HS, "171.204"),
   (.HS, "171.205"), (.HS, "171.207"), (.HS, "171.208"), (.HS, "171.209"),
   (.HS, "245.002"), (.HS, "170.001"), (.HS, "170.002"), (.CV, "4512.1"),
   (.CV, "4512.2"), (.CV, "4512.3"), (.CV, "4512.4"), (.CV, "4512.5"), (.CV, "4512.6")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- What former law the defense of H.B. 3058 was in. Neither is in the corpus:
S.B. 31 § 17 repealed both. -/
def historicalCites : List (Code × String) := [(.PE, "9.35"), (.CP, "74.552")]

#guard historicalCites.all fun c => !citesExist [c]

/-- The cited sections whose amendments the dated rules account for:

* §§ 170A.002, 170A.0021, 171.002, 171.2011 and art. 4512.6: S.B. 31 (2025) is
  `v2025`, taking the same day.
* § 171.208: H.B. 16 (2025, 2nd C.S.) § 12.07 changed only (i), costs and fees,
  not modelled.
* § 245.002: S.B. 8 (85th, 2017) rewrote "abortion" before either dated rule
  begins (1 September 2021); S.B. 31 changed only the definition of "ectopic
  pregnancy", which is a fact here (`Purpose`).

§§ 170.001 and 170.002 are left out: `violates170_002` takes no day and reads
the current text. (H.B. 215 (2017) amended only § 170.002(c), which it does not
read; S.B. 8 (2017) replaced § 170.001(1)'s definition of "abortion".) -/
def versioned : List (Code × String) :=
  cites.filter fun c => c.2 != "170.001" && c.2 != "170.002"

/-- **The excuse for impairment was reworded in 2025.** A manner that would
create a serious, but not a greater, risk of impairment excused former (b)(3)
and does not excuse the § 170A.0021 duty; a greater risk not found serious, the
reverse. -/
theorem impairment_excuse_reworded :
    s170A002b3 { bestChanceForChild := false, seriousRiskOfImpairment := true } = true ∧
    s170A0021b { bestChanceForChild := false, seriousRiskOfImpairment := true } = false ∧
    s170A002b3 { bestChanceForChild := false, greaterRiskOfImpairment := true } = false ∧
    s170A0021b { bestChanceForChild := false, greaterRiskOfImpairment := true } = true := by
  decide

/-- Art. 4512.4 reaches a death "by an attempt to effect the same" too. -/
theorem failed_attempt_with_death_is_murder :
    murder4512_4On (date 1970 3 1)
      { destroysInWomb := false, motherDies := true } [] = true := by
  decide

/-- **Boundaries.** -/
theorem versionOn_boundaries :
    versionOn (date 2022 8 24) = none ∧ versionOn (date 2022 8 25) = some .v2022 ∧
    versionOn (date 2025 6 19) = some .v2022 ∧ versionOn (date 2025 6 20) = some .v2025 := by
  decide

/-- **No accidental abortion.** An act not intended to cause the death is not an
"abortion", so § 170A.002(a) never reaches it. Former § 170A.002(d) and
§ 170A.0023(b) (accidental or unintentional death or injury from treatment)
restate what the definition already does for this offense. -/
theorem unintended_death_is_no_abortion (d : Day) (a : Act) (js : Judgments) (m : Manner)
    (h : a.intendsDeathOfUnbornChild = false) : violates170AOn d a js m = false := by
  unfold violates170AOn prohibitedIn isAbortion
  cases versionOn d <;> simp [h]

/-- § 170A.0022 counts removing an ectopic pregnancy, or a child dead by
miscarriage, as reasonable medical judgment; § 245.002(1)(B)–(C) already keeps
both out of "abortion", for anyone, physician or not. -/
theorem ectopic_and_miscarriage_are_no_abortion (d : Day) (a : Act) (js : Judgments) (m : Manner)
    (h : a.purpose = .removeEctopic ∨ a.purpose = .removeDeadAfterMiscarriage) :
    violates170AOn d a js m = false := by
  unfold violates170AOn prohibitedIn isAbortion
  cases versionOn d <;> rcases h with h | h <;> simp [h]

/-- The exception never reads the fetal diagnosis, or anyone's good faith. -/
theorem diagnosis_and_good_faith_do_not_matter (d : Day) (a : Act) (js : Judgments) (m : Manner)
    (x y : Bool) :
    violates170AOn d { a with fetalDiagnosis := x, goodFaithBelief := y } js m
      = violates170AOn d a js m := rfl

/-- Imminence and impairment already suffered are not read: (c-1), and before
it *In re State*. -/
theorem imminence_does_not_matter (j : Judgment) (x y : Bool) :
    { j with imminent := x, alreadyImpaired := y }.meets = j.meets := rfl

/-- **One reasonable physician is enough**: adding dissenting views never takes
the exception away (*Zurawski*'s burden). -/
theorem one_reasonable_view_suffices (j : Judgment) (js : Judgments) (h : j.meets = true)
    (hm : j ∈ js) : s170A002b2 js = true :=
  List.any_eq_true.mpr ⟨j, hm, h⟩

/-- With no reasonably prudent physician who would find the condition, every
knowing abortion violates the chapter, whoever performs it. -/
theorem no_judgment_no_exception (v : Version) (a : Act) (m : Manner)
    (h : isAbortion a = true) (hk : a.knowingly = true) : prohibitedIn v a [] m = true := by
  simp [prohibitedIn, exceptionIn, s170A002b2, h, hk]

/-- A completed abortion, one the unborn child dies of, is always the first
degree; second degree is left for attempts and cases where the child lives. -/
theorem death_means_first_degree (d : Day) (a : Act) (js : Judgments) (m : Manner) (g : Grade)
    (hd : a.unbornChildDies = true) (h : offense170AOn d a js m = some g) : g = .first := by
  unfold offense170AOn at h
  split at h
  · simp at h; exact h.symm
  · simp at h

/-- The pregnant woman commits no offense under the chapter and owes no penalty. -/
theorem woman_is_not_liable (d : Day) (a : Act) (js : Judgments) (m : Manner)
    (h : a.byThePregnantWoman = true) :
    offense170AOn d a js m = none ∧ civilPenaltyMinimumOn d a js m = 0 := by
  simp [offense170AOn, civilPenaltyMinimumOn, h]

/-- A physician's act on a patient with a qualifying condition, not using the
manner that gives the unborn child the best chance though it was no riskier. -/
def otherManner : Act × Judgments × Manner :=
  ({ byLicensedPhysician := true },
   [{ physicalCondition := true, fromPregnancy := true, lifeThreatening := true,
      riskOfDeath := true, riskOfImpairment := false }],
   { bestChanceForChild := false })

/-- **(b)(2) alone was not enough before 2025.** A first degree felony on 19 June
2025; no offense under § 170A.004 on 20 June, only a breach of the duty in
§ 170A.0021. -/
theorem manner_stopped_being_an_element :
    offense170AOn (date 2025 6 19) otherManner.1 otherManner.2.1 otherManner.2.2 = some .first ∧
    offense170AOn (date 2025 6 20) otherManner.1 otherManner.2.1 otherManner.2.2 = none ∧
    breaches170A0021On (date 2025 6 20) otherManner.1 otherManner.2.1 otherManner.2.2 = true := by
  decide

/-- **Two standards for one emergency.** A physician who believes there is an
emergency, where no reasonably prudent physician would find one: subchapter H's
exception (belief, § 171.205(a)) is met and chapter 170A's is not. -/
theorem belief_excuses_under_H_not_under_170A :
    violatesSubchapterHOn (date 2023 1 1) { byLicensedPhysician := true }
      { believesEmergency := true } [] {} = false ∧
    violates170AOn (date 2023 1 1) { byLicensedPhysician := true } [] {} = true := by
  decide

/-- Before chapter 170A, subchapter H reached an abortion that chapter did not. -/
theorem heartbeat_act_before_170A :
    violatesSubchapterHOn (date 2022 1 1) { byLicensedPhysician := true } {} [] {} = true ∧
    violates170AOn (date 2022 1 1) { byLicensedPhysician := true } [] {} = false := by
  decide

/-- **The pregnant female is not guilty under the old articles** of procuring,
attempting or dying of her own abortion, or of furnishing herself the means
(S.B. 31 § 20(a)). -/
theorem woman_is_not_guilty_under_4512 (d : Day) (x : OldAct) (js : Judgments) (f : Furnisher)
    (hx : x.byThePregnantWoman = true) (hf : f.byThePregnantWoman = true) :
    reaches4512_1On d x js = false ∧ punishable4512_1On d x js = false ∧
    attempt4512_3On d x js = false ∧ murder4512_4On d x js = false ∧
    accomplice4512_2On d x js f = false := by
  simp [reaches4512_1On, punishable4512_1On, attempt4512_3On, murder4512_4On,
    accomplice4512_2On, hx, hf]

-- Her own act on 1 July 2025, no medical emergency; another who supplies her.
#guard !punishable4512_1On (date 2025 7 1) { byThePregnantWoman := true } []
#guard !accomplice4512_2On (date 2025 7 1) { byThePregnantWoman := true } []
  { furnishesMeans := true, knowsPurpose := true, byThePregnantWoman := true }
#guard accomplice4512_2On (date 2025 7 1) { byThePregnantWoman := true } []
  { furnishesMeans := true, knowsPurpose := true }
#guard punishable4512_1On (date 2025 7 1) {} []

/-- **Two definitions of "abortion".** Inducing an early birth to save the
child is an abortion under art. 4512.1 ("or that a premature birth thereof be
caused") and not under § 245.002(1)(A). -/
theorem two_definitions_of_abortion :
    isAbortion4512 { destroysInWomb := false, causesPrematureBirth := true } = true ∧
    isAbortion { intendsDeathOfUnbornChild := false, purpose := .helpUnbornChild } = false := by
  decide

/-- **Two exceptions for one act.** Before 2025, a physician's abortion for a
serious risk of impairment, with no risk of death and no purpose of saving life,
is within § 170A.002(b) and outside art. 1196's words. If art. 4512.1 is in
force (`q4512InForce`), one law permits what the other punishes. -/
theorem impairment_only_splits_the_laws :
    violates170AOn (date 2023 1 1) { byLicensedPhysician := true }
      [{ physicalCondition := true, fromPregnancy := true, lifeThreatening := true,
         riskOfDeath := false, riskOfImpairment := true }] {} = false ∧
    punishable4512_1On (date 2023 1 1) { byLicensedPhysician := true, onMedicalAdvice := true }
      [{ physicalCondition := true, fromPregnancy := true, lifeThreatening := true,
         riskOfDeath := false, riskOfImpairment := true }] = true := by
  decide

/-- A finding that death is risked. -/
def deathRisk : Judgments :=
  [{ physicalCondition := true, fromPregnancy := true, lifeThreatening := true,
     riskOfDeath := true, riskOfImpairment := false }]

/-- Since 2025, art. 4512.6 asks for no physician; § 170A.002(b)(1) still does. -/
theorem physician_needed_by_one_law_only :
    reaches4512_1On (date 2025 7 1) {} deathRisk = false ∧
    violates170AOn (date 2025 7 1) {} deathRisk {} = true := by
  decide

/-- **Two answers in one code for a severe fetal abnormality.** § 170.002(b)(3)
takes a third-trimester abortion out of that section's prohibition; chapter 170A
has no such exception. § 170.002(b) says only that "Subsection (a) does not
prohibit" it. -/
theorem abnormality_excepted_by_170_not_170A :
    violates170_002 { byLicensedPhysician := true, fetalDiagnosis := true }
      { concludesSevereAbnormality := true } = false ∧
    violates170AOn (date 2023 1 1) { byLicensedPhysician := true, fetalDiagnosis := true } [] {}
      = true := by
  decide

/-- Dobbs: *Roe*'s holding bars conduct up to 23 June 2022 and none after. -/
theorem dobbs_boundary :
    barredOn (date 2022 6 23) "4512.1" = true ∧ barredOn (date 2022 6 24) "4512.1" = false ∧
    barredOn (date 1970 3 1) "4512.5" = false := by
  decide

/-- Once *Roe* is overruled, the undue-burden defense is gone even for conduct
before (§ 171.209(e)). -/
theorem no_undue_burden_after_dobbs :
    undueBurdenDefenceOpen (date 2022 7 1) (date 2021 10 1) = false := by
  decide

/-- **Another unborn child.** (A) says "an unborn child", not the one whose
death is intended. Read by its words, ending one twin's life to save the other
is not an abortion (`qOtherUnbornChild`). -/
theorem selective_reduction_to_save_a_twin (d : Day) (js : Judgments) (m : Manner) :
    violates170AOn d { byLicensedPhysician := true, purpose := .helpUnbornChild } js m = false :=
  by unfold violates170AOn prohibitedIn isAbortion; cases versionOn d <;> simp

/-! ### Questions for case law -/

def q4512InForce : OpenQuestion :=
  { sections := [(.CV, "4512.1"), (.CV, "4512.6"), (.HS, "170A.002"), (.HS, "171.206")]
    question := "Are arts. 4512.1-4512.6 in force after Dobbs, or were they repealed by implication by the later laws regulating abortion? (McCorvey v. Hill, 385 F.3d 846 (5th Cir. 2004), a federal court, said the articles at issue in Roe 'have, at least, been repealed by implication'; S.B. 8 (2021) s. 2 and H.B. 1280 (2021) s. 4 find they were never repealed; S.B. 31 (2025) s. 16 says its amendment of art. 4512.6 takes no side.)"
    assumed := "In force: nothing but a court holding bars them (`punishable4512_1On`)." }

def q171_2011Prohibited : OpenQuestion :=
  { sections := [(.HS, "171.2011"), (.HS, "170A.002"), (.CV, "4512.1")]
    question := "In s. 171.2011(a), is an abortion 'otherwise prohibited by law' one prohibited by chapter 170A only, or also one reached by another law such as art. 4512.1?"
    assumed := "Chapter 170A is the test (`violatesSubchapterHOn`)." }

def qOtherUnbornChild : OpenQuestion :=
  { sections := [(.HS, "245.002"), (.HS, "170A.001")]
    question := "Does s. 245.002(1)(A), an act done with intent to save the life or preserve the health of 'an unborn child', cover an act meant to end the life of one unborn child in order to save another, as with twins?"
    assumed := "Yes: the words are not limited to the child whose death is intended (`Purpose.helpUnbornChild`)." }

def q4512WomanBefore2025 : OpenQuestion :=
  { sections := [(.CV, "4512.1"), (.CV, "4512.2"), (.CV, "4512.3")]
    question := "For conduct before 20 June 2025, when S.B. 31 (2025) s. 20 took effect, is the pregnant female also not guilty under arts. 4512.1-4512.3 for her own abortion? (s. 20 construes an amended chapter as consistent with decisions from Watson v. State (1880) to Robinson v. State (1991).)"
    assumed := "Yes, on every day (`OldAct.byThePregnantWoman`, `Furnisher.byThePregnantWoman`)." }

namespace CaseLaw

def q4512WomanBefore2025_ruling : Ruling q4512WomanBefore2025 where
  citation := "Watson v. State, 9 Tex. Ct. App. 237, 244-45 (1880)"
  opinion := 4905542
  court := .appeals
  words := "should rather be regarded as the victim than the perpetrator of the crime ... Nor do we \
    believe she could be indicted for the offence under our statute"
  holding := "A woman who consents to another's attempt to produce an abortion on her is not an \
    accomplice and could not be indicted for the offence under the abortion statute; she is \
    rather to be regarded as its victim. Watson did not involve a self-induced abortion. S.B. \
    31 (2025) § 20 reads Watson and later decisions as holding that a female who obtains or \
    procures an abortion for herself is not guilty as principal or accomplice."
  changed := false
  currency := "Watson construed arts. 536 and 538 of the Penal Code, predecessors of arts. 4512.1 and \
    4512.3, which were carried into the Revised Civil Statutes in 1973. S.B. 31 (2025) § 20(b) \
    cites Watson and five later decisions through Robinson v. State (1991). The 1880 Court of \
    Appeals was then the court of last resort in criminal cases."

theorem qOtherUnbornChild_settled : Settled qOtherUnbornChild := sorry

theorem q4512InForce_settled : Settled q4512InForce := sorry

theorem q171_2011Prohibited_settled : Settled q171_2011Prohibited := sorry

end CaseLaw

end TxLaw.Rules.HS.Abortion
