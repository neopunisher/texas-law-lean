import TxLaw.Rules.Core
import TxLaw.Rules.CR.DiscoveryAndChargingInstruments

/-!
# Code of Criminal Procedure arts. 21.03, 21.11, 21.15, 44.24, 44.25: what a charge must say, and reversal on appeal

Written from the official text as downloaded (current through the 89th
Legislature, 2025), with arts. 4.01, 4.03, 4.04, 21.17, 21.18, 21.23, 21.24, 27.08,
27.09, 44.29 and 44.46, Penal Code §§ 1.03, 1.07 and 2.01–2.04 and Gov't Code
§ 22.201 read where a rule turns on them. Art. 21.02 (requisites of an
indictment) is `CR.DiscoveryAndChargingInstruments`, which is imported.

**Modelled.**
* art. 21.03: what is "necessary to be proved" and so is to be stated, with
  Penal Code §§ 2.02–2.04 on exceptions and defenses, art. 21.17 (other words
  than the statute's), art. 21.18 (judicial notice) and art. 21.23
  (informations);
* art. 21.11: the sufficiency of a charge, and how a failure of it is raised,
  with art. 27.08(1) for a charge that shows no offense;
* art. 21.15: pleading the acts of recklessness or criminal negligence, and
  art. 21.24(c) (one sufficient paragraph or count);
* art. 44.24: **repealed**; only the days it was in force are computed;
* art. 44.25: which appellate courts may reverse, on the law and on the facts;
  the weight of the evidence only by the direct appellate court, which arts.
  4.03 and 4.04 § 2 identify; with art. 44.46 (a disqualified juror).

**Versions.** Art. 21.15 is read as amended effective January 1, 1974, and art.
21.24 as amended then; Penal Code §§ 2.02–2.04 as they have read since
September 1, 1994. The earlier texts are not modelled. Art. 44.25 was amended by
S.B. 1045 (88th Leg., 2023), effective September 1, 2023; "The changes in law
made by this Act apply to appeals perfected on or after September 1, 2024"
(§ 1.15(a)). The one court
the amendment leaves out, the Fifteenth, was created September 1, 2024 (§
1.14(a)), so one definition answers for every appeal.

**Not modelled.**
* art. 44.24: its former text (presumptions on appeal, and the judgments an
  appellate court could render, including reformation) was repealed effective
  September 1, 1986, by the Court of Criminal Appeals' order adopting the Texas
  Rules of Appellate Procedure. The former text is not in the corpus, and the
  rules that replaced it (Tex. R. App. P. 43.2, 44.2) are court rules, not
  sections of this code;
* what a person of common understanding would know, what gives notice, what is
  "reasonable certainty", and from which acts recklessness may be inferred
  (findings);
* art. 21.04 (certainty to plead the judgment in bar), arts. 21.05–21.10 and
  21.12–21.14 on particular allegations, and art. 21.24(a)–(b) on joinder;
* whether a defect is of form or substance (beyond a charge that shows no
  offense, art. 27.08(1), and the notice defects of art. 21.11), the other
  exceptions to substance, harm, and forfeiture of a defect not
  objected to before trial (art. 1.14(b), `CR.PleasAndWaivers`); art. 21.19 is
  in `CR.DiscoveryAndChargingInstruments`;
* art. 44.25: the standard of legal sufficiency, what judgment follows a
  reversal, review of a jury's rejection of a defense under Penal Code § 2.03,
  what the Court of Criminal Appeals may correct on discretionary review of how a
  court of appeals weighed the evidence, and art. 44.29 (effect of reversal).

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.ChargingLanguageAndAppealJudgments

open DiscoveryAndChargingInstruments (Indictment Requisite)

def cites : List (Code × String) :=
  [(.CR, "21.03"), (.CR, "21.11"), (.CR, "21.15"), (.CR, "21.17"), (.CR, "21.18"),
   (.CR, "21.23"), (.CR, "21.24"), (.CR, "21.02"), (.CR, "27.08"), (.CR, "27.09"),
   (.CR, "44.24"), (.CR, "44.25"), (.CR, "44.29"), (.CR, "44.46"), (.CR, "4.01"),
   (.CR, "4.03"), (.CR, "4.04"), (.PE, "1.03"), (.PE, "1.07"), (.PE, "2.01"), (.PE, "2.02"),
   (.PE, "2.03"), (.PE, "2.04"), (.GV, "22.201")]

#guard citesExist cites

/-! ## 1. Art. 21.23: which instruments the rules reach -/

/-- The charging instruments these articles name. -/
inductive Instrument where
  | indictment | information | complaint
  deriving DecidableEq, Repr

/-- Art. 21.23: "The rules with respect to allegations in an indictment and the
certainty required apply also to an information." So arts. 21.03 and 21.11,
which speak of an indictment, reach an information too; nothing here carries them
to a complaint. -/
def a2123_rulesApply : Instrument → Bool
  | .indictment | .information => true
  | .complaint => false

/-- Art. 21.15 names all three: "the complaint, information, or indictment". -/
def a2115_reaches : Instrument → Bool
  | .indictment | .information | .complaint => true

#guard a2123_rulesApply .information && !a2123_rulesApply .complaint && a2115_reaches .complaint

/-! ## 2. Art. 21.03: what should be stated -/

/-- A matter a charge might state, by what the law makes of it. -/
inductive Matter where
  /-- Penal Code § 1.07(a)(22)(A)–(C): "the forbidden conduct", "the required
  culpability", "any required result" -/
  | element
  /-- (a)(22)(D) and § 2.02: "the negation of any exception to the offense" -/
  | exceptionNegation
  /-- an exception of an offense enacted before the Penal Code, which § 2.02(c)
  says § 2.02 "does not affect"; whether the earlier law had the charge negate it
  is the finding -/
  | preCodeException (priorLawRequiresNegation : Bool)
  /-- a "defense to prosecution", § 2.03 -/
  | defense
  /-- an "affirmative defense to prosecution", § 2.04 -/
  | affirmativeDefense
  /-- art. 21.18: "Presumptions of law and matters of which judicial notice is
  taken" -/
  | presumptionOrJudicialNotice
  /-- a fact that only tends to prove one of the matters above -/
  | evidentiary
  /-- a prior conviction used to enhance punishment, not an element of the offense -/
  | priorConvictionEnhancement
  /-- a deadly weapon finding to be sought -/
  | deadlyWeaponFinding
  /-- a punishment issue put to the jury in a capital case -/
  | capitalSpecialIssue
  deriving DecidableEq, Repr

/-- Art. 21.03: "Everything should be stated in an indictment which is necessary
to be proved." Penal Code § 2.02(b): "The prosecuting attorney must negate the
existence of an exception in the accusation". §§ 2.03(b) and 2.04(b): the
prosecutor "is not required to negate the existence of" a defense or an
affirmative defense "in the accusation". Art. 21.18: presumptions and matters of
judicial notice "need not be stated".
Punishment matters are not "necessary to be proved" in this sense
(`CaseLaw.enhancementInIndictment_ruling`). -/
def a2103_necessary : Matter → Bool
  | .element | .exceptionNegation => true
  | .preCodeException prior => prior
  | .defense | .affirmativeDefense | .presumptionOrJudicialNotice | .evidentiary
  | .priorConvictionEnhancement | .deadlyWeaponFinding | .capitalSpecialIssue => false

#guard a2103_necessary .element && a2103_necessary .exceptionNegation
#guard !a2103_necessary .defense && !a2103_necessary .affirmativeDefense
#guard !a2103_necessary .presumptionOrJudicialNotice && !a2103_necessary .evidentiary
#guard a2103_necessary (.preCodeException true) && !a2103_necessary (.preCodeException false)
#guard !a2103_necessary .priorConvictionEnhancement && !a2103_necessary .capitalSpecialIssue

/-- Must the State plead it in some paper, in the indictment or not? Prior
convictions used as enhancements, and deadly weapon findings, "must be pled in
some form" (Brooks v. State, 957 S.W.2d 30, 34). -/
def mustBePledSomewhere (m : Matter) : Bool :=
  a2103_necessary m || m == .priorConvictionEnhancement || m == .deadlyWeaponFinding

#guard mustBePledSomewhere .priorConvictionEnhancement && mustBePledSomewhere .deadlyWeaponFinding
#guard mustBePledSomewhere .element && !mustBePledSomewhere .capitalSpecialIssue &&
  !mustBePledSomewhere .defense

/-- How the instrument words a matter. -/
inductive Wording where
  /-- the words "used in a statute to define an offense" -/
  | statutoryWords
  /-- "other words conveying the same meaning" -/
  | sameMeaning
  /-- other words "which include the sense of the statutory words" -/
  | includesSense
  /-- none of these: the matter is not stated -/
  | notStated
  deriving DecidableEq, Repr

/-- Art. 21.17: the statute's words "need not be strictly pursued in the
indictment; it is sufficient to use other words conveying the same meaning, or
which include the sense of the statutory words." -/
def a2117_states : Wording → Bool
  | .statutoryWords | .sameMeaning | .includesSense => true
  | .notStated => false

#guard a2117_states .sameMeaning && a2117_states .includesSense && !a2117_states .notStated

/-- The matters of art. 21.03 the instrument leaves out. `xs` lists the matters
of the case and how the instrument words each. -/
def a2103_unstated (xs : List (Matter × Wording)) : List Matter :=
  xs.filterMap fun (m, w) => if a2103_necessary m && !a2117_states w then some m else none

/-- Is everything "necessary to be proved" stated? The article says "should";
what follows from leaving a matter out is for arts. 1.14(b), 21.19 and 27.08. -/
def a2103_complete (xs : List (Matter × Wording)) : Bool := (a2103_unstated xs).isEmpty

#guard a2103_complete [(.element, .sameMeaning), (.defense, .notStated)]
#guard a2103_unstated [(.element, .statutoryWords), (.exceptionNegation, .notStated),
  (.affirmativeDefense, .notStated), (.evidentiary, .notStated)] == [.exceptionNegation]

/-! ## 3. Art. 21.11: certainty; what suffices -/

/-- What art. 21.11 asks of a charge. The words it makes unnecessary are kept as
facts so that the theorem `a2111_words_never_needed` can say they do not matter. -/
structure Charge2111 where
  /-- it "charges the commission of the offense": in the words of art. 27.08(1),
  it appears from the instrument "that an offense against the law was committed
  by the defendant" -/
  chargesAnOffense : Bool := true
  /-- and does so "in ordinary and concise language" -/
  ordinaryAndConcise : Bool := true
  /-- "in such a manner as to enable a person of common understanding to know
  what is meant" -/
  commonUnderstandingKnows : Bool := true
  /-- with certainty that "will give the defendant notice of the particular
  offense with which he is charged" -/
  noticeOfParticularOffense : Bool := true
  /-- and "enable the court, on conviction, to pronounce the proper judgment" -/
  enablesProperJudgment : Bool := true
  /-- it uses the words "force and arms" -/
  saysForceAndArms : Bool := false
  /-- it uses the words "contrary to the form of the statute" -/
  saysContraryToForm : Bool := false
  deriving DecidableEq, Repr

/-- The conditions of art. 21.11 on how the offense is charged: its language and
its certainty. -/
def a2111_languageAndCertainty (c : Charge2111) : Bool :=
  c.ordinaryAndConcise && c.commonUnderstandingKnows && c.noticeOfParticularOffense &&
    c.enablesProperJudgment

/-- Art. 21.11: "An indictment shall be deemed sufficient which charges the
commission of the offense in ordinary and concise language ..."; an offense must
be charged, and in that manner and with that certainty. -/
def a2111_sufficient (c : Charge2111) : Bool :=
  c.chargesAnOffense && a2111_languageAndCertainty c

/-- Art. 27.08(1), an exception to substance: "That it does not appear therefrom
that an offense against the law was committed by the defendant". -/
def a2708_1_exception (c : Charge2111) : Bool := !c.chargesAnOffense

/-- Under which requisite of art. 21.02 is a defect in art. 21.11's language or
certainty raised as an exception to form? Art. 27.09 does not list art. 21.11
among the exceptions to form; the complaint is made under art. 21.02(7), "plain
and intelligible words" (`CaseLaw.noticeExceptionUnder2111_ruling`). That no
offense appears at all is not such a defect of form: it is the exception to
substance of `a2708_1_exception`. Both can lie against one instrument. -/
def a2111_exceptionGround (c : Charge2111) : Option Requisite :=
  if a2111_languageAndCertainty c then none else some .offense

#guard a2111_sufficient {} && a2111_exceptionGround {} == none && !a2708_1_exception {}
#guard !a2111_sufficient { chargesAnOffense := false }
#guard a2708_1_exception { chargesAnOffense := false } &&
  a2111_exceptionGround { chargesAnOffense := false } == none
#guard !a2111_sufficient { ordinaryAndConcise := false }
#guard !a2111_sufficient { commonUnderstandingKnows := false }
#guard !a2111_sufficient { enablesProperJudgment := false }
#guard a2111_exceptionGround { noticeOfParticularOffense := false } == some .offense

/-! ## 4. Art. 21.15: acts of recklessness or criminal negligence -/

/-- How recklessness or criminal negligence figures in the offense. -/
inductive Role where
  /-- not at all -/
  | absent
  /-- one of several mental states the statute accepts, as when intent,
  knowledge or recklessness will do -/
  | alternative
  /-- a part the offense cannot be committed without, as when the accused must
  be reckless about who is present -/
  | necessary
  deriving DecidableEq, Repr

/-- The facts art. 21.15 asks about one paragraph of a charge. -/
structure RecklessCharge where
  role : Role := .absent
  /-- the mental states the instrument charges -/
  charged : List Culpability := []
  /-- it alleges "the act or acts relied upon to constitute recklessness or
  criminal negligence" -/
  allegesActs : Bool := false
  /-- recklessness or criminal negligence can be inferred from the acts alleged
  (`CaseLaw.actsMustShowRecklessness`) -/
  actsShowIt : Bool := false
  /-- the acts are alleged "with reasonable certainty" -/
  reasonableCertainty : Bool := false
  deriving DecidableEq, Repr

/-- "it is charged that the accused acted recklessly or with criminal
negligence". -/
def chargedReckless (p : RecklessCharge) : Bool :=
  p.charged.any fun m => m == .reckless || m == .criminalNegligence

/-- "Whenever recklessness or criminal negligence enters into or is a part or
element of any offense, or it is charged that the accused acted recklessly or
with criminal negligence": either limb is enough.
A choice: the first limb is read as the offense the instrument charges, so a
mental state the statute merely offers as an alternative, and that is not
charged, does not bring the article in
(`CaseLaw.recklessAlternativeUncharged`). -/
def a2115_applies (p : RecklessCharge) : Bool :=
  p.role == .necessary || chargedReckless p

/-- The other reading of the first limb: any offense whose statute mentions
recklessness. -/
def a2115_appliesBroad (p : RecklessCharge) : Bool :=
  p.role != .absent || chargedReckless p

/-- "the complaint, information, or indictment in order to be sufficient in any
such case must allege, with reasonable certainty, the act or acts relied upon to
constitute recklessness or criminal negligence". It asks nothing of the other
mental states charged (`CaseLaw.otherMentalStatesAlleged`). -/
def a2115_sufficient (p : RecklessCharge) : Bool :=
  !a2115_applies p || (p.allegesActs && p.actsShowIt && p.reasonableCertainty)

/-- A death caused recklessly, by driving at excessive speed while eluding an
officer: the acts are pleaded. -/
private def drove : RecklessCharge :=
  { role := .necessary, charged := [.reckless], allegesActs := true, actsShowIt := true,
    reasonableCertainty := true }
/-- An allegation that the accused was reckless, and no more. -/
private def merely : RecklessCharge := { role := .necessary, charged := [.reckless] }

#guard a2115_sufficient drove && !a2115_sufficient merely
#guard !a2115_sufficient { drove with actsShowIt := false }
#guard !a2115_sufficient { drove with reasonableCertainty := false }
#guard a2115_applies { charged := [.criminalNegligence] }
#guard a2115_applies { role := .necessary } && !a2115_applies { role := .alternative }
#guard a2115_sufficient { role := .alternative, charged := [.intentional, .knowing] }
#guard !a2115_sufficient { role := .alternative, charged := [.intentional, .knowing, .reckless] }

/-! ### Art. 21.24(c): one sufficient paragraph or count -/

/-- "A count is sufficient if any one of its paragraphs is sufficient."
`paragraphs` says of each whether it is sufficient. -/
def a2124c_count (paragraphs : List Bool) : Bool := paragraphs.any id

/-- "An indictment, information, or complaint is sufficient if any one of its
counts is sufficient." -/
def a2124c_instrument (counts : List (List Bool)) : Bool := counts.any a2124c_count

#guard a2124c_count [a2115_sufficient merely, a2115_sufficient drove]
#guard !a2124c_count [a2115_sufficient merely]
#guard a2124c_instrument [[false], [false, true]] && !a2124c_instrument [[false], []]

/-- Is one paragraph sufficient under both articles? Art. 21.15 is a further
condition "in order to be sufficient in any such case", so meeting art. 21.11
does not excuse it. -/
def paragraphSufficient (c : Charge2111) (p : RecklessCharge) : Bool :=
  a2111_sufficient c && a2115_sufficient p

#guard paragraphSufficient {} drove && !paragraphSufficient {} merely
#guard !paragraphSufficient { noticeOfParticularOffense := false } drove

/-! ## 5. Art. 44.24: repealed -/

/-- Art. 44.24 now reads only that by order of the Court of Criminal Appeals
"dated December 18, 1985, effective September 1, 1986, adopting the Texas Rules
of Appellate Procedure ... this article was repealed." It was added "eff.
January 1, 1966". Was the article in force on day `d`? What it said is not
modelled. -/
def a4424_inForce (d : Day) : Bool := decide (date 1966 1 1 ≤ d) && decide (d < date 1986 9 1)

#guard a4424_inForce (date 1966 1 1) && a4424_inForce (date 1986 8 31)
#guard !a4424_inForce (date 1986 9 1) && !a4424_inForce (date 1965 12 31)

/-! ## 6. Art. 44.25: reversal, on the law and on the facts -/

/-- A court asked to reverse a criminal judgment. -/
inductive Reviewing where
  /-- by district, Gov't Code § 22.201: 1 to 15 -/
  | courtOfAppeals (district : Nat)
  | courtOfCriminalAppeals
  /-- a court the article does not name -/
  | otherCourt
  deriving DecidableEq, Repr

/-- Art. 44.25: "The courts of appeals, other than the Court of Appeals of the
Fifteenth Court of Appeals District, or the Court of Criminal Appeals may reverse
the judgment in a criminal action". Arts. 4.01 and 4.03 leave the Fifteenth out
of criminal jurisdiction too. -/
def a4425_names : Reviewing → Bool
  | .courtOfAppeals d => decide (1 ≤ d) && decide (d ≤ 15) && d != 15
  | .courtOfCriminalAppeals => true
  | .otherCourt => false

#guard a4425_names (.courtOfAppeals 1) && a4425_names (.courtOfAppeals 14)
#guard !a4425_names (.courtOfAppeals 15) && !a4425_names (.courtOfAppeals 0)
#guard a4425_names .courtOfCriminalAppeals && !a4425_names .otherCourt

/-- "as well upon the law as upon the facts". -/
inductive Ground where
  | law | facts
  deriving DecidableEq, Repr

/-- What the article's words allow: either ground, to each court it names. -/
def a4425_textAllows (court : Reviewing) : Ground → Bool
  | .law | .facts => a4425_names court

/-- Who had to prove the matter the jury found. -/
inductive Burden where
  /-- an element of the offense, which the State must prove beyond a reasonable
  doubt, Penal Code § 2.01 -/
  | stateElement
  /-- an affirmative defense, which the defendant proves by a preponderance,
  Penal Code § 2.04(d) -/
  | affirmativeDefense
  deriving DecidableEq, Repr

/-- The facts about a criminal case on appeal that decide which court hears it. -/
structure Appeal where
  /-- a case "in which the death penalty has been assessed" -/
  deathAssessed : Bool := false
  /-- for a case "appealed from any inferior court to the county court, the county
  criminal court, or county court at law", "the fine imposed or affirmed" there;
  `none` for a case that did not come that way -/
  countyCourtAppealFine : Option Cents := none
  /-- "the sole issue is the constitutionality of the statute or ordinance on
  which the conviction is based" -/
  soleIssueConstitutionality : Bool := false
  deriving DecidableEq, Repr

/-- Art. 4.03: the courts of appeals have appellate jurisdiction "in all criminal
cases except those in which the death penalty has been assessed", and not of an
appeal from a county court on appeal where the fine "does not exceed one hundred
dollars, unless the sole issue is the constitutionality". -/
def a403_jurisdiction (a : Appeal) : Bool :=
  !a.deathAssessed &&
    (!a.countyCourtAppealFine.any (· ≤ 100_00) || a.soleIssueConstitutionality)

#guard a403_jurisdiction {} && !a403_jurisdiction { deathAssessed := true }
#guard !a403_jurisdiction { countyCourtAppealFine := some 100_00 }
#guard a403_jurisdiction { countyCourtAppealFine := some 100_01 }
#guard a403_jurisdiction { countyCourtAppealFine := some 100_00, soleIssueConstitutionality := true }

/-- Is `court` the direct appellate court of the case? A court of appeals where
art. 4.03 gives it jurisdiction (that it is the court of the case's own district
is not checked); the Court of Criminal Appeals only where death was assessed,
art. 4.04 § 2: "The appeal of all cases in which the death penalty has been
assessed shall be to the Court of Criminal Appeals." In other cases that court
reviews a court of appeals' decision, on discretionary review. -/
def directAppellateCourt (court : Reviewing) (a : Appeal) : Bool :=
  match court with
  | .courtOfAppeals _ => a4425_names court && a403_jurisdiction a
  | .courtOfCriminalAppeals => a.deathAssessed
  | .otherCourt => false

#guard directAppellateCourt (.courtOfAppeals 3) {} &&
  !directAppellateCourt .courtOfCriminalAppeals {}
#guard directAppellateCourt .courtOfCriminalAppeals { deathAssessed := true } &&
  !directAppellateCourt (.courtOfAppeals 3) { deathAssessed := true }
#guard !directAppellateCourt (.courtOfAppeals 15) {} && !directAppellateCourt .otherCourt {}

/-- May the judgment be reversed because the finding, though the evidence is
legally sufficient, is against the weight of the evidence? Not for an element
(`CaseLaw.factsReviewElements_ruling`); yes for an affirmative defense
(`CaseLaw.factsReviewAffirmativeDefense_ruling`). Which court may do it is a
separate condition (`a4425_mayReverseForWeight`). -/
def a4425_factualSufficiencyReview : Burden → Bool
  | .stateElement => false
  | .affirmativeDefense => true

/-- Reversal for the weight of the evidence: a court the article names, sitting
as the direct appellate court (`CaseLaw.factsReviewDirectOnly_ruling`), on a
finding that is open to that review. -/
def a4425_mayReverseForWeight (court : Reviewing) (a : Appeal) (b : Burden) : Bool :=
  a4425_textAllows court .facts && directAppellateCourt court a &&
    a4425_factualSufficiencyReview b

#guard a4425_mayReverseForWeight (.courtOfAppeals 3) {} .affirmativeDefense
#guard !a4425_mayReverseForWeight (.courtOfAppeals 3) {} .stateElement
#guard !a4425_mayReverseForWeight (.courtOfAppeals 15) {} .affirmativeDefense
#guard !a4425_mayReverseForWeight .courtOfCriminalAppeals {} .affirmativeDefense
#guard !a4425_mayReverseForWeight (.courtOfAppeals 3) { deathAssessed := true } .affirmativeDefense
#guard a4425_mayReverseForWeight .courtOfCriminalAppeals { deathAssessed := true }
  .affirmativeDefense
#guard a4425_textAllows .courtOfCriminalAppeals .law

/-- Art. 44.46: a conviction "may be reversed on appeal on the ground that a
juror in the case was absolutely disqualified ... only if: (1) the defendant
raises the disqualification before the verdict is entered; or (2) the
disqualification was not discovered or brought to the attention of the trial
court until after the verdict was entered and the defendant makes a showing of
significant harm". -/
def a4446_mayReverse (raisedBeforeVerdict notKnownUntilAfterVerdict significantHarm : Bool) : Bool :=
  raisedBeforeVerdict || (notKnownUntilAfterVerdict && significantHarm)

#guard a4446_mayReverse true false false && a4446_mayReverse false true true
#guard !a4446_mayReverse false true false && !a4446_mayReverse false false true

/-! ## Statements and proofs -/

/-- **Art. 21.03 leaves defenses and affirmative defenses out**, however the
instrument words them. -/
theorem defenses_never_unstated (w w' : Wording) :
    a2103_unstated [(.defense, w), (.affirmativeDefense, w')] = [] := by
  simp [a2103_unstated, a2103_necessary]

/-- **An instrument that words every matter in one of art. 21.17's three ways is
complete.** -/
theorem all_worded_complete (xs : List (Matter × Wording))
    (h : ∀ x ∈ xs, a2117_states x.2 = true) : a2103_complete xs = true := by
  have : a2103_unstated xs = [] := by
    unfold a2103_unstated
    rw [List.filterMap_eq_nil_iff]
    rintro ⟨m, w⟩ hx
    simp [show a2117_states w = true from h _ hx]
  simp [a2103_complete, this]

/-- **What must be stated must be pleaded.** -/
theorem pled_of_necessary (m : Matter) (h : a2103_necessary m = true) :
    mustBePledSomewhere m = true := by simp [mustBePledSomewhere, h]

/-- **"Force and arms" and "contrary to the form of the statute" make no
difference.** -/
theorem a2111_words_never_needed (c : Charge2111) (x y : Bool) :
    a2111_sufficient { c with saysForceAndArms := x, saysContraryToForm := y } =
      a2111_sufficient c := rfl

/-- **A charge art. 21.11 does not deem sufficient is open to one exception or
the other**: to substance, art. 27.08(1), or to form, under art. 21.02(7). -/
theorem a2111_insufficient_raised (c : Charge2111) (h : a2111_sufficient c = false) :
    a2708_1_exception c = true ∨ a2111_exceptionGround c = some .offense := by
  unfold a2111_sufficient at h
  unfold a2708_1_exception a2111_exceptionGround
  cases hc : c.chargesAnOffense <;> simp [hc] at h ⊢
  exact h

/-- **Saying only that the accused was reckless is never enough.** -/
theorem merely_reckless_never (p : RecklessCharge) (h : a2115_applies p = true)
    (ha : p.allegesActs = false) : a2115_sufficient p = false := by
  simp [a2115_sufficient, h, ha]

/-- **A charge of recklessness or criminal negligence brings art. 21.15 in**,
whatever the statute's own words. -/
theorem charged_applies (p : RecklessCharge) (h : chargedReckless p = true) :
    a2115_applies p = true := by simp [a2115_applies, h]

/-- **The two readings of the first limb differ only for an uncharged
alternative.** -/
theorem readings_differ_only_alternative (p : RecklessCharge)
    (h : a2115_applies p ≠ a2115_appliesBroad p) :
    p.role = .alternative ∧ chargedReckless p = false := by
  unfold a2115_applies a2115_appliesBroad at h
  cases hr : p.role <;> cases hc : chargedReckless p <;> simp [hr, hc] at h ⊢

/-- **Arts. 21.11 and 21.15 can answer differently**: a charge deemed sufficient
by the first and not sufficient under the second. The second is the further
condition (`paragraphSufficient`). -/
theorem a2111_yet_not_a2115 :
    ∃ (c : Charge2111) (p : RecklessCharge),
      a2111_sufficient c = true ∧ a2115_sufficient p = false ∧ paragraphSufficient c p = false :=
  ⟨{}, { role := .necessary }, by decide, by decide, by decide⟩

/-- A theft indictment that shows no signature of the foreman. -/
private def unsigned : Indictment :=
  { presentedInDistrictCourtOf := some "Travis", grandJuryCounty := "Travis",
    charged := { kind := .theft },
    face := { committed := date 2023 6 1, presented := date 2024 2 1 },
    signedByForeman := false }

/-- **One example for each of two "deemed sufficient" provisions.** There is a
charge meeting art. 21.11's conditions, and there is an indictment wanting a
requisite of art. 21.02 (the foreman's signature) so that an exception to its form
lies under art. 27.09(2) (subject to art. 21.19). The model records the two on
separate facts and does not tie them to one instrument, so the theorem says
nothing about how the two articles treat any one instrument. -/
theorem a2111_sufficient_and_a2102_excepted :
    ∃ (x : Indictment) (c : Charge2111), a2111_sufficient c = true ∧
      DiscoveryAndChargingInstruments.formExceptionLies x = true :=
  ⟨unsigned, {}, by decide, by decide⟩

/-- **One sufficient paragraph saves the count**, whatever the others say. -/
theorem one_good_paragraph (ps : List Bool) (h : true ∈ ps) : a2124c_count ps = true := by
  simp only [a2124c_count, List.any_eq_true, id]
  exact ⟨true, h, rfl⟩

/-- **From September 1, 1986, art. 44.24 supplies no rule.** -/
theorem a4424_gone (d : Day) (h : date 1986 9 1 ≤ d) : a4424_inForce d = false := by
  have : ¬ d < date 1986 9 1 := Nat.not_lt.mpr h
  simp [a4424_inForce, this]

/-- **On the words alone, the ground does not matter.** -/
theorem text_allows_both (court : Reviewing) :
    a4425_textAllows court .law = a4425_textAllows court .facts := rfl

/-- **The courts' reading is narrower than the words**: the article says "upon
the facts", and an element's weight is not reviewed. -/
theorem narrower_than_words :
    ∃ court a, a4425_textAllows court .facts = true ∧ directAppellateCourt court a = true ∧
      a4425_mayReverseForWeight court a .stateElement = false :=
  ⟨.courtOfCriminalAppeals, { deathAssessed := true }, by decide, by decide, by decide⟩

/-- **Only the direct appellate court reverses for weight**: never the Court of
Criminal Appeals where death was not assessed, and never a court of appeals where
it was. -/
theorem weight_only_direct (d : Nat) (a : Appeal) (b : Burden) :
    (a.deathAssessed = false →
        a4425_mayReverseForWeight .courtOfCriminalAppeals a b = false) ∧
      (a.deathAssessed = true → a4425_mayReverseForWeight (.courtOfAppeals d) a b = false) := by
  constructor <;> intro h <;>
    simp [a4425_mayReverseForWeight, directAppellateCourt, a403_jurisdiction, h]

/-! ## Questions the text leaves open -/

namespace CaseLaw

def enhancementInIndictment : OpenQuestion where
  sections := [(.CR, "21.03")]
  question := "Is a prior conviction used to enhance punishment something 'necessary to be \
    proved' that art. 21.03 requires the indictment itself to state?"
  assumed := "No: it must be pled in some form, not necessarily in the indictment \
    (`a2103_necessary`, `mustBePledSomewhere`)."

def enhancementInIndictment_ruling : Ruling enhancementInIndictment where
  citation := "Brooks v. State, 957 S.W.2d 30, 34 (Tex. Crim. App. 1997)"
  opinion := 2460055
  court := .highest
  words := "As with deadly weapon findings, prior convictions used as enhancements must be pled \
    in some form, but they need not be pled in the indictment"
  holding := "No. Art. 21.03 has been read to reach what must be proven to sustain a conviction \
    in the guilt or innocence phase; an enhancement must be pleaded, and a motion and order \
    giving notice of it sufficed."
  changed := false
  currency := "Art. 21.03 has not been amended since 1966, before the opinion."

def noticeExceptionUnder2111 : OpenQuestion where
  sections := [(.CR, "21.11"), (.CR, "27.09"), (.CR, "21.02")]
  question := "Art. 27.09 lists the only exceptions to the form of an indictment and does not \
    name art. 21.11. How is a charge that fails art. 21.11 excepted to?"
  assumed := "Not under art. 21.11 by itself, but as a more specific complaint under art. \
    21.02(7) (`a2111_exceptionGround`); that no offense appears is instead an exception to \
    substance, art. 27.08(1) (`a2708_1_exception`)."

def noticeExceptionUnder2111_ruling : Ruling noticeExceptionUnder2111 where
  citation := "Janecka v. State, 739 S.W.2d 813 (Tex. Crim. App. 1987) (footnote to the per \
    curiam opinion)"
  opinion := 9779087
  court := .highest
  words := "Though Art. 21.11, supra, may not be used as an enumerated exception to form, it is \
    an elucidation of Art. 21.02’s \"must be set forth in plain and intelligible words\" \
    requirement. As such it is appropriate for use in the exception to form context as a more \
    specific complaint under Art. 21.02 (7)"
  holding := "Art. 21.11 is not itself an enumerated exception to form; a notice complaint \
    under it is a particular form of the complaint under art. 21.02(7)."
  changed := false
  currency := "Arts. 21.02, 21.11 and 27.09 have not been amended since 1966, before the opinion. \
    The Court warned that its rulings on point one, made under the law before the December 1, 1985 \
    amendment of art. 28.10 (amending indictments), have 'questionable application' to later \
    indictments; that amendment did not change the three articles or the exceptions to form they \
    provide. On rehearing (November 12, 1987) the appeal was abated only for a hearing on harm."

def factsReviewAffirmativeDefense : OpenQuestion where
  sections := [(.CR, "44.25")]
  question := "Does 'as well upon the law as upon the facts' let an appellate court review the \
    weight of the evidence against a jury's rejection of an affirmative defense?"
  assumed := "Yes, in the direct appellate court (`a4425_factualSufficiencyReview`, \
    `a4425_mayReverseForWeight`)."

def factsReviewAffirmativeDefense_ruling : Ruling factsReviewAffirmativeDefense where
  citation := "Bigby v. State, 892 S.W.2d 864, 874-75 (Tex. Crim. App. 1994)"
  opinion := 1768830
  court := .highest
  words := "Clearly under either the statute or the constitution we are empowered to review ... \
    a case both upon the law and the facts."
  holding := "Yes. Art. 44.25 and the constitution let a direct appellate court review the \
    facts; the Court reviewed the weight of the evidence on the insanity defense."
  changed := false
  currency := "The words 'as well upon the law as upon the facts' are unchanged; the 2023 \
    amendment only left out the Fifteenth Court of Appeals. Lucio v. State (2011), on the \
    elements the State must prove, does not speak to affirmative defenses."

def factsReviewDirectOnly : OpenQuestion where
  sections := [(.CR, "44.25"), (.CR, "4.03"), (.CR, "4.04")]
  question := "Art. 44.25 names the courts of appeals and the Court of Criminal Appeals \
    without saying in what posture. May either reverse 'upon the facts' when it is not the \
    direct appellate court?"
  assumed := "No: only the direct appellate court reviews the weight of the evidence \
    (`directAppellateCourt`, `a4425_mayReverseForWeight`)."

def factsReviewDirectOnly_ruling : Ruling factsReviewDirectOnly where
  citation := "Zuliani v. State, 97 S.W.3d 589, 593 & n.4 (Tex. Crim. App. 2003)"
  opinion := 2188537
  court := .highest
  words := "Although we may not do our own factual sufficiency review, ... this Court has \
    jurisdiction to determine whether the courts of appeals have applied the correct standard of \
    review and the correct rule of law concerning the factual sufficiency of the evidence."
  holding := "No. On discretionary review the Court of Criminal Appeals does no \
    factual-sufficiency review of its own; it decides only whether the court of appeals applied \
    the correct standard and rule of law. It reviews the facts itself on direct appeal where death \
    was assessed."
  changed := true
  currency := "The words 'as well upon the law as upon the facts' are unchanged; the 2023 \
    amendment only left out the Fifteenth Court of Appeals. Bigby v. State, 892 S.W.2d 864, 875 \
    (1994), a capital direct appeal, had said factual review is limited to the direct appellate \
    courts. Brooks v. State (2010) later ended the weight-of-evidence review of elements that \
    Zuliani also discusses, not this limit on the Court's own review."

def factsReviewElements : OpenQuestion where
  sections := [(.CR, "44.25")]
  question := "May a judgment be reversed 'upon the facts' because the evidence of an element, \
    though legally sufficient, is factually insufficient?"
  assumed := "No (`a4425_factualSufficiencyReview`)."

def factsReviewElements_ruling : Ruling factsReviewElements where
  citation := "Lucio v. State, 351 S.W.3d 878 (Tex. Crim. App. 2011)"
  opinion := 9784522
  court := .highest
  words := "We do not review the factual sufficiency of the evidence to support a jury’s finding \
    on the elements of a criminal offense that the State is required to prove beyond a \
    reasonable doubt."
  holding := "No. Following Brooks v. State, 323 S.W.3d 893 (2010), the weight of the evidence \
    on an element is not reviewed. The passage does not discuss art. 44.25."
  changed := false
  currency := "Art. 44.25's words on the law and the facts are unchanged since the opinion."

def recklessAlternativeUncharged : OpenQuestion where
  sections := [(.CR, "21.15")]
  question := "Where a statute accepts recklessness as one of several mental states and the \
    instrument charges only the others, does recklessness 'enter into' the offense so that art. \
    21.15 asks for reckless acts?"
  assumed := "No: the first limb looks at the offense as charged (`a2115_applies`)."
theorem recklessAlternativeUncharged_settled : Settled recklessAlternativeUncharged := sorry

def actsMustShowRecklessness : OpenQuestion where
  sections := [(.CR, "21.15")]
  question := "Is it enough to name the act that is the forbidden conduct, or must the acts \
    alleged be ones from which recklessness or criminal negligence can be inferred?"
  assumed := "They must be ones from which it can be inferred (`RecklessCharge.actsShowIt`)."

def actsMustShowRecklessness_ruling : Ruling actsMustShowRecklessness where
  citation := "State v. Rodriguez, 339 S.W.3d 680, 682-85 (Tex. Crim. App. 2011)"
  opinion := 2546778
  court := .highest
  words := "the \"act or acts constituting recklessness\" under Article 21.15 are really those \
    \"circumstances\" surrounding the criminal act from which the trier of fact may infer that \
    the accused acted with the required recklessness ... Therefore, in this \"reckless \
    discharge\" statute, the State must allege something about the setting or circumstances of \
    discharging a firearm within city limits that demonstrates disregard of a known and \
    unjustifiable risk"
  holding := "The acts or circumstances alleged must be ones from which the trier of fact may infer the \
    required recklessness; pleading only the bare act (pulling the trigger) was not enough. \
    Art. 21.15 speaks of criminal negligence in the same terms, though Rodriguez concerned \
    recklessness."
  changed := false
  currency := "Art. 21.15 was last amended in 1973."

def otherMentalStatesAlleged : OpenQuestion where
  sections := [(.CR, "21.15"), (.CR, "21.24")]
  question := "Is a paragraph that charges intentional or knowing conduct as well as reckless \
    conduct insufficient for want of the reckless acts?"
  assumed := "Yes: art. 21.15 asks nothing about the other mental states (`a2115_sufficient`)."
theorem otherMentalStatesAlleged_settled : Settled otherMentalStatesAlleged := sorry

end CaseLaw

end TxLaw.Rules.CR.ChargingLanguageAndAppealJudgments
