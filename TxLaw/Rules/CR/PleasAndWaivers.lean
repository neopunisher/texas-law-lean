import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 26.13, 1.13, 1.14, 1.15: guilty pleas and waivers

Current text as downloaded (through the 89th Legislature, 2025), with earlier
texts where they change an answer. Art. 27.13 (26.13 governs felony pleas),
art. 27.14(a) (misdemeanor pleas) and art. 44.02 (appeal after a bargain) are
read with them, and arts. 1.051(e), 4.05, 27.18, 28.01 and 33.03 where a
definition turns on their words.

**Modelled.**
* art. 26.13(a): which admonishments were required of a plea of guilty or nolo
  contendere accepted on a given day; (a)(2) withdrawal when the bargain is
  rejected; (a)(3) with art. 44.02 and Tex. R. App. P. 25.2(a)(2), when an appeal
  needs permission; (b) competence and voluntariness, with the
  pre-1975 words; (c) substantial compliance and, on appeal, harm; (d), (d-1)
  oral or written form; (f), (h), (h-1) omissions that are no ground; (i);
* art. 1.13: the formalities of a jury waiver, defect by defect; what a defect
  did on appeal; withdrawing a waiver; art. 27.18(a), the videoconference that
  excuses presence in open court;
* art. 1.14(a): what may be waived and what silence loses; (b): forfeiture of a
  defect in an indictment or information, with the earlier deadline of art. 28.01
  Sec. 2;
* art. 1.15: what counts as evidence behind a felony plea to the court, element
  by element.

**Earlier texts.** Definitions taking a `Day` pick the text or the doctrine in
force then. Which day: the day the plea or waiver was taken, for the statutes;
the day of the appellate decision (`decided`), for harm analysis; the day the
charging instrument was presented, for art. 1.14(b).
* Art. 26.13 before June 19, 1975 ("admonished by the court of the
  consequences") is quoted in Alvarez v. State (1974) and Rogers v. State (1972).
* Art. 1.14 from January 1, 1966 let a capital defendant waive a jury, when the
  State gave up death, only on a "plea of guilty before the court" (quoted in
  Clardy v. State (1968)); the amendment of August 28, 1967 added nolo
  contendere and not guilty.
* The proviso of art. 44.02 "was repealed" effective September 1, 1986 (note on
  the official page); Tex. R. App. P. 40(b)(1), then 25.2, took its place. The
  words of the earlier rules were not checked.
* Art. 1.15 before 1991 let a jury be waived only in "felony cases less than
  capital" (from August 28, 1967 to June 14, 1973 also "capital cases where the
  state has waived the death penalty"; see `needsEvidence`), and before June 15,
  1971 allowed no oral stipulation: Smith v. State (1967), Beaty v. State (1971),
  Duran v. State (1977) quote the three texts.
* The dates of (a)(2)'s plea-bargain inquiry (1977), (a)(3) (1979), (a)(5)
  (1999), (a)(6) (2018), (d-1) (2019) and (h)'s "not a ground" (2005) are from
  the session laws or from opinions. The date of (a)(4) (June 14, 1985) is
  inferred from the section's source note; no text was checked.

**Case law built into definitions** (read in the sampled opinions; none is a
`Ruling`, as their texts are not in the candidate set): Cain (1997), Carranza
(1998), Martinez (1998), Burnett (2002), Gutierrez (2003), Loch (2021) on
art. 26.13; Lawrence (1981), Meek (1993), Hobbs (2009), Ogg (2021), Rios (2022)
Johnson (2002) and Lira (2023) on art. 1.13, with Marquez (1996) on
withdrawal; Chambers (1984), Marin (1993), Turner (1995), Teal (2007), Davison
(2013) and Tates (2025, concurrence only read) on art. 1.14; Beaty (1971),
Menefee (2009), Stringer (2007) on art. 1.15. Where an appellate
court weighs the whole record, the answer is `Review.weighed`, not a guess.

**Not modelled.** Competency procedure (ch. 46B); collateral attack on an
admonishment or on art. 1.15 evidence; the remedy (new trial or acquittal) when
art. 1.15 evidence is missing; the duty to withdraw a plea to a jury when
evidence of innocence appears; art. 26.13(e)'s inquiries themselves and (g)
(discretion); the family-violence firearm warning that was (a)(6) from 2007 to
2009; art. 27.19 beyond its effect on art. 1.13; art. 27.18(b)–(g), and the
words of (a) before the 2017 amendments; art. 28.01 beyond the deadline of
Sec. 2, its earlier words, and a cut-off that falls on a weekend or holiday;
misdemeanor waivers between 1991 and 1997 by a defendant without counsel. This
is a reading aid, not legal advice.

**Where the words and a court part.** Richards v. State (Tex. Crim. App. 1978)
held that a plea before a jury "obviates the necessity" of the (a)(2) "not
binding" admonishment. Art. 26.13(a) makes no such exception, and `required`
follows the words. Feagin and Vidaurri (Tex. Crim. App. 2001) held that the
limit on a bargained appeal does not reach a complaint unrelated to the
conviction; neither art. 26.13(a)(3) nor Tex. R. App. P. 25.2(a)(2) says so, and
`needsPermission` follows the words.

**Not modelled in forfeiture.** State v. Murk (Tex. Crim. App. 1991) held that a
defect first made by an amendment on the day of trial is not an art. 1.14(b)
case (preservation was then judged under Tex. R. App. P. 52(a)). `forfeited`
cannot say when a defect arose.
-/

namespace TxLaw.Rules.CR.PleasAndWaivers

def cites : List (Code × String) :=
  [(.CR, "26.13"), (.CR, "1.13"), (.CR, "1.14"), (.CR, "1.15"),
   (.CR, "27.13"), (.CR, "27.14"), (.CR, "27.18"), (.CR, "27.19"), (.CR, "28.01"),
   (.CR, "44.02"), (.CR, "1.051"), (.CR, "4.05"), (.CR, "33.03")]

#guard citesExist cites

/-- The sections for which the definitions below take the day into account. -/
def versioned : List (Code × String) :=
  [(.CR, "26.13"), (.CR, "1.13"), (.CR, "1.14"), (.CR, "1.15"), (.CR, "27.18")]

/-! ## 1. The charge -/

/-- What is charged, as arts. 1.13–1.15 and 27.13 divide it. A capital case is
split by what the State said about death, which is observable. -/
inductive Charge where
  | misdemeanor
  /-- a felony other than a capital felony -/
  | felony
  /-- a capital felony in which the State has not said it will forgo death -/
  | capitalDeathSought
  /-- a capital felony in which the State notified that it will not seek death -/
  | capitalDeathWaived
  deriving DecidableEq, Repr

def Charge.isFelony : Charge → Bool
  | .misdemeanor => false
  | _ => true

/-- Art. 27.13: in a felony plea "the proceedings shall be as provided in
Articles 26.13, 26.14 and 27.02". So art. 26.13 does not govern misdemeanor
pleas (Gutierrez v. State (Tex. Crim. App. 2003)). -/
def s2613Applies (c : Charge) : Bool := c.isFelony

/-- May a capital defendant waive a jury at all on day `d`? Art. 1.13(b) from
September 1, 1991; from January 1, 1966 to June 14, 1973 art. 1.14 let him when
the State gave up death (before August 28, 1967 only on a plea of guilty:
`capitalNeedsGuiltyPlea`); otherwise never. -/
def capitalWaivable (d : Day) : Bool :=
  decide (date 1991 9 1 ≤ d) || (decide (date 1966 1 1 ≤ d) && decide (d < date 1973 6 14))

/-- Art. 1.14 as first enacted in the 1965 Code: "the defendant may enter a plea
of guilty before the court and waive trial by jury". Not guilty and nolo
contendere were added effective August 28, 1967. -/
def capitalNeedsGuiltyPlea (d : Day) : Bool :=
  decide (date 1966 1 1 ≤ d) && decide (d < date 1967 8 28)

/-- Is this a case in which a jury may be waived on day `d`? Art. 1.13(a):
"other than a capital felony case in which the state notifies the court and the
defendant that it will seek the death penalty". -/
def juryWaivable (c : Charge) (d : Day) : Bool :=
  match c with
  | .misdemeanor | .felony => true
  | .capitalDeathSought => false
  | .capitalDeathWaived => capitalWaivable d

/-! ## 2. Art. 26.13(a): the admonishments -/

/-- The things the court must tell the defendant. -/
inductive Admonition where
  /-- (a)(1) "the range of the punishment"; before 1975, "the consequences" -/
  | range
  /-- (a)(2) the prosecutor's recommendation "is not binding on the court" -/
  | notBinding
  /-- (a)(2) proviso: whether the court "will follow or reject" the bargain -/
  | followOrReject
  /-- (a)(3) permission needed to appeal after a bargain is followed -/
  | appealPermission
  /-- (a)(4) "may result in deportation" -/
  | deportation
  /-- (a)(5) registration under Chapter 62 -/
  | registration
  /-- (a)(6) release from penalties after community supervision -/
  | release
  deriving DecidableEq, Repr

/-- What the defendant said. Art. 26.13(a) speaks of "a plea of guilty or a plea
of nolo contendere"; a plea of "true" to a motion to revoke or adjudicate is
neither (Gutierrez v. State (Tex. Crim. App. 2003)). -/
inductive PleaKind where
  | guilty
  | noloContendere
  | trueToViolation
  deriving DecidableEq, Repr

def PleaKind.isGuiltyOrNolo : PleaKind → Bool
  | .trueToViolation => false
  | _ => true

/-- What about the offense and the plea changes which admonishments are owed. -/
structure PleaContext where
  charge : Charge := .felony
  /-- "if an agreement exists" -/
  bargain : Bool := false
  /-- "an offense for which a person is subject to registration under that chapter" -/
  registrable : Bool := false
  plea : PleaKind := .guilty
  deriving DecidableEq, Repr

/-- Was `a` required of a plea accepted on day `d`? -/
def required (x : PleaContext) (d : Day) (a : Admonition) : Bool :=
  s2613Applies x.charge && x.plea.isGuiltyOrNolo &&
  match a with
  | .range => true
  | .notBinding => decide (date 1975 6 19 ≤ d)
  | .followOrReject => x.bargain && decide (date 1977 8 29 ≤ d)
  | .appealPermission => decide (date 1979 9 1 ≤ d)
  | .deportation => decide (date 1985 6 14 ≤ d)
  | .registration => x.registrable && decide (date 1999 9 1 ≤ d)
  | .release => decide (date 2018 1 1 ≤ d)

def allAdmonitions : List Admonition :=
  [.range, .notBinding, .followOrReject, .appealPermission, .deportation,
   .registration, .release]

def requiredList (x : PleaContext) (d : Day) : List Admonition :=
  allAdmonitions.filter (required x d)

/-- (a)(2): "Should the court reject the agreement, the defendant shall be
permitted to withdraw the defendant's plea of guilty or nolo contendere" (from
August 29, 1977). Only the charge and kind of plea are read from `x`; art. 27.13
applies art. 26.13 to felony pleas. -/
def mayWithdrawPlea (bargain courtRejects : Bool) (d : Day) (x : PleaContext := {}) : Bool :=
  decide (date 1977 8 29 ≤ d) && bargain && courtRejects && s2613Applies x.charge &&
  x.plea.isGuiltyOrNolo

/-- (a)(3), art. 44.02 and Tex. R. App. P. 25.2(a)(2). Does this appeal need the
trial court's permission? -/
structure BargainAppeal where
  /-- pleaded guilty or nolo contendere before the court -/
  pleaded : Bool := true
  /-- there was a recommendation "agreed to by the defendant" -/
  agreedRecommendation : Bool
  /-- "the punishment assessed does not exceed" that recommendation -/
  withinRecommendation : Bool
  /-- the matter was "raised by written motions filed prior to trial" -/
  pretrialWrittenMotion : Bool := false
  permissionGiven : Bool := false
  /-- that motion was also "ruled on before trial" (Rule 25.2(a)(2)(A); the
  repealed proviso of art. 44.02 asked only that it be filed) -/
  motionRuledOn : Bool := true
  /-- "the specific appeal is expressly authorized by statute" (Rule 25.2(a)(2)(C)) -/
  authorizedByStatute : Bool := false
  deriving DecidableEq, Repr

/-- The limit as art. 26.13(a)(3) and Rule 25.2(a)(2) word it. It has no
exception for a complaint unrelated to the conviction (see the header). -/
def needsPermission (x : BargainAppeal) : Bool :=
  x.pleaded && x.agreedRecommendation && x.withinRecommendation &&
  !(x.pretrialWrittenMotion && x.motionRuledOn) && !x.authorizedByStatute

def mayProsecuteAppeal (x : BargainAppeal) : Bool := !needsPermission x || x.permissionGiven

/-! ## 3. Art. 26.13(b): competent, free and voluntary -/

/-- What the record shows about the defendant when the plea was taken. -/
structure PleaState where
  /-- evidence before the court raised a doubt about competence, unresolved -/
  doubtAboutCompetence : Bool := false
  /-- force or a threat led to the plea ("any consideration of fear") -/
  threatened : Bool := false
  /-- an unkept or unfulfillable promise led to the plea -/
  unfulfillablePromise : Bool := false
  /-- the court, prosecutor or counsel told him something untrue about what the
  plea would get him (probation eligibility, an appeal preserved) and he pleaded
  because of it -/
  misinformedAndRelied : Bool := false
  /-- before June 19, 1975 only: the court asked about fear or force -/
  askedAboutFear : Bool := true
  /-- before June 19, 1975 only: the court asked about promises or persuasion -/
  askedAboutPersuasion : Bool := true
  /-- before June 19, 1975 only: the record shows some other way that no fear
  moved him (e.g. questions by his own counsel before judgment) -/
  fearShownOtherwise : Bool := false
  /-- likewise for persuasion or "delusive hope of pardon" -/
  persuasionShownOtherwise : Bool := false
  deriving DecidableEq, Repr

/-- (b): "unless it appears that the defendant is mentally competent and the
plea is free and voluntary". Before June 19, 1975: "unless it plainly appears
that he is sane, and is uninfluenced by any consideration of fear, or by any
persuasion, or delusive hope of pardon". The words do not say who must ask. A
record with nothing on fear or persuasion failed (Heathcock v. State (1973);
Wade v. State (1974)); counsel's questions helped supply it in Clayton v. State
(1973). -/
def mayAcceptPlea (s : PleaState) (d : Day) : Bool :=
  !s.doubtAboutCompetence && !s.threatened && !s.unfulfillablePromise &&
  !s.misinformedAndRelied &&
  (decide (date 1975 6 19 ≤ d) ||
    ((s.askedAboutFear || s.fearShownOtherwise) &&
     (s.askedAboutPersuasion || s.persuasionShownOtherwise)))

/-! ## 4. Art. 26.13(c): substantial compliance and harm -/

/-- How the admonishment was given. -/
inductive Delivery where
  | correct
  /-- given, but wrong or incomplete -/
  | inaccurate
  /-- never given, orally or in writing -/
  | omitted
  deriving DecidableEq, Repr

/-- The range told and the true range, in years (write life as 100), with the
sentence assessed. -/
structure RangeTold where
  actualMin : Nat
  actualMax : Nat
  statedMin : Nat
  statedMax : Nat
  sentence : Nat
  deriving DecidableEq, Repr

/-- "the actual sentence lies within both the actual and misstated" range
(Martinez v. State (Tex. Crim. App. 1998)). -/
def withinBoth (r : RangeTold) : Bool :=
  decide (r.actualMin ≤ r.sentence) && decide (r.sentence ≤ r.actualMax) &&
  decide (r.statedMin ≤ r.sentence) && decide (r.sentence ≤ r.statedMax)

inductive Citizenship where
  | citizen | notCitizen | recordSilent
  deriving DecidableEq, Repr

/-- One complaint about one admonishment, as the record shows it. -/
structure Complaint where
  item : Admonition
  delivery : Delivery
  /-- needed only when the range was misstated -/
  rangeTold : Option RangeTold := none
  /-- the record shows the defendant already knew, from another source, what he
  should have been told -/
  knewAnyway : Bool := false
  /-- "he was not aware of the consequences of his plea" -/
  didNotKnow : Bool := false
  /-- "he was misled or harmed": he pleaded because of the error -/
  pleadedBecauseOfError : Bool := false
  citizenship : Citizenship := .recordSilent
  /-- removable from the country whatever he pleaded (e.g. prior convictions) -/
  removableAnyway : Bool := false
  /-- with `removableAnyway`: removable only because he had no lawful status (an
  expired permit, an unlawful entry), not because of other convictions -/
  removableForStatusOnly : Bool := false
  deriving DecidableEq, Repr

/-- How a complaint about an admonishment comes out. -/
inductive Review where
  /-- no error: not required, or correctly given -/
  | noError
  /-- "substantial compliance by the court is sufficient" -/
  | substantialCompliance
  /-- (h), (h-1): the failure "is not a ground for the defendant to set aside" -/
  | notAGround
  | harmless
  | reversible
  /-- the appellate court weighs the whole record; no rule decides it -/
  | weighed
  deriving DecidableEq, Repr

/-- Is the plea or conviction left standing? `none` when the record must be weighed. -/
def Review.upheld : Review → Option Bool
  | .noError | .substantialCompliance | .notAGround | .harmless => some true
  | .reversible => some false
  | .weighed => none

/-- (h) (pleas from September 1, 2005) and (h-1) (from January 1, 2018, when
(a)(6) began). -/
def noGround (a : Admonition) (d : Day) : Bool :=
  (a == .registration && decide (date 2005 9 1 ≤ d)) || a == .release

/-- Has the court "addressed the admonishment in some form" closely enough? A
misstated range counts only if the sentence lies within both ranges. -/
def substantial (c : Complaint) : Bool :=
  c.delivery == .inaccurate &&
  (if c.item == .range then
    match c.rangeTold with
    | some r => withinBoth r
    | none => false
   else true)

/-- Harm from a failure to comply, on an appeal decided from June 18, 1997
(Cain v. State, 947 S.W.2d 262: no error is categorically exempt from harm
analysis; Tex. R. App. P. 44.2(b)). Deportation: a citizen is unharmed (Cain);
from 2013 one already removable is unharmed (State v. Guerrero (2013), which
concerned an undocumented immigrant, as read in Loch v. State (2021)); a
noncitizen who did not know is harmed if he was not otherwise removable, or (in
Carranza v. State, 980 S.W.2d 653 (1998)) removable only for want of lawful
status, because removal as a criminal deportee is worse. Art. 26.13(c) itself
draws no line at removability. Other items: Burnett v. State, 88 S.W.3d 633
(2002). -/
def harm (c : Complaint) (decided : Day) : Review :=
  if c.item == .deportation then
    if c.citizenship == .citizen then .harmless
    else if c.removableAnyway && decide (date 2013 1 1 ≤ decided) then .harmless
    else if c.citizenship == .notCitizen && (!c.removableAnyway || c.removableForStatusOnly) &&
        c.didNotKnow then .reversible
    else .weighed
  else if c.knewAnyway then .harmless
  else if c.didNotKnow && c.pleadedBecauseOfError then .reversible
  else .weighed

/-- The outcome of a complaint about a plea accepted on `plea`, decided on
`decided`.
* Before June 19, 1975 the admonishment was mandatory: any failure reversed.
* (c), from then: substantial compliance suffices unless the defendant
  affirmatively shows he was unaware and misled or harmed.
* No admonishment at all is never substantial compliance (Cain). Before Cain
  it reversed (Morales v. State (1994)), except where the courts divided on an
  immaterial omission (`weighed`). -/
def review (x : PleaContext) (c : Complaint) (plea decided : Day) : Review :=
  if !required x plea c.item || c.delivery == .correct then .noError
  else if noGround c.item plea then .notAGround
  else if decide (plea < date 1975 6 19) then .reversible
  else if substantial c then
    if c.didNotKnow && c.pleadedBecauseOfError then .reversible else .substantialCompliance
  else if decide (decided < date 1997 6 18) then
    if c.knewAnyway || (c.item == .deportation && c.citizenship == .citizen) then .weighed
    else .reversible
  else harm c decided

/-! ## 5. Art. 26.13(d)–(i) -/

/-- How one admonishment was delivered on paper and aloud. -/
structure Form where
  oral : Bool
  written : Bool
  /-- "a statement signed by the defendant and the defendant's attorney" -/
  signedByBoth : Bool := false
  /-- the defendant "is unable or refuses to sign" and the court made a record of it -/
  refusalRecorded : Bool := false
  deriving DecidableEq, Repr

/-- (d): oral, or written with the signed statement. (d-1), pleas from
September 1, 2019: the deportation admonishment both ways. -/
def properForm (a : Admonition) (f : Form) (d : Day) : Bool :=
  if a == .deportation && decide (date 2019 9 1 ≤ d) then
    f.oral && f.written && (f.signedByBoth || f.refusalRecorded)
  else f.oral || (f.written && f.signedByBoth)

/-- (f): failing to make the victim inquiries of (e) "is not grounds for the
defendant to set aside the conviction, sentence, or plea". -/
def victimInquiryGround : Bool := false

/-- (i): no order to mediate or arbitrate "unless upon written consent of the state". -/
def mayOrderMediation (stateConsentsInWriting : Bool) : Bool := stateConsentsInWriting

/-! ## 6. Art. 1.13: waiving the jury -/

/-- An appearance by videoconference, as art. 27.18(a) asks about it. -/
structure Videoconference where
  /-- (a)(1) "the defendant and the attorney representing the state file with the
  court written consent": the defendant's -/
  defendantConsentFiled : Bool := true
  /-- (a)(1), the State's -/
  stateConsentFiled : Bool := true
  /-- (a)(2) "simultaneous, compressed full motion video, and interactive
  communication of image and sound" between the judge, both lawyers and the
  defendant -/
  liveTwoWay : Bool := true
  /-- (a)(3) "on request of the defendant" -/
  privateTalkRequested : Bool := false
  /-- (a)(3) he and his lawyer could "communicate privately without being
  recorded or heard" -/
  privateTalkPossible : Bool := true
  deriving DecidableEq, Repr

/-- Art. 27.18(a): "Notwithstanding any provision of this code requiring that a
plea or a waiver of a defendant's right be made in open court, a court may
accept the plea or waiver by videoconference to the court if" (1)–(3) hold.
Added effective September 1, 1997. It needs both written consents, confined
defendant or not. -/
def videoMayBeAccepted (v : Videoconference) (d : Day) : Bool :=
  decide (date 1997 9 1 ≤ d) && v.defendantConsentFiled && v.stateConsentFiled &&
  v.liveTwoWay && (!v.privateTalkRequested || v.privateTalkPossible)

/-- The waiver as the record shows it. -/
structure Waiver where
  charge : Charge := .felony
  /-- the waiver goes with a plea of guilty or nolo contendere -/
  pleadingGuilty : Bool := true
  inPerson : Bool := true
  inWriting : Bool := true
  inOpenCourt : Bool := true
  courtApproved : Bool := true
  /-- court's consent "entered of record on the minutes" -/
  onMinutes : Bool := true
  /-- the State in fact agreed to try the case without a jury -/
  stateAgreed : Bool := true
  /-- State's consent "in writing, signed by that attorney" -/
  stateSigned : Bool := true
  /-- and "filed ... before the defendant enters the defendant's plea" -/
  stateFiledBeforePlea : Bool := true
  /-- (b): the State consented "in writing and in open court" -/
  stateConsentedInOpenCourt : Bool := true
  hasAttorney : Bool := true
  /-- a confined defendant's plea made as art. 27.19 provides (from 2011) -/
  under2719 : Bool := false
  /-- the videoconference by which the court accepted the waiver, if it did -/
  video : Option Videoconference := none
  deriving DecidableEq, Repr

inductive Defect where
  | notWaivable | notInPerson | notInWriting | notInOpenCourt | noCourtApproval
  | notOnMinutes | noStateConsent | stateConsentNotSigned | stateConsentNotFiled
  | noStateOpenCourtConsent | noAttorneyAppointed
  deriving DecidableEq, Repr

/-- Art. 1.13 reaches felonies before September 1, 1991 ("classified as a felony
less than capital") and "any offense" after; a misdemeanor guilty plea is under
art. 27.14(a), where "the defendant or his counsel may waive a jury". -/
def s113Reaches (w : Waiver) (d : Day) : Bool :=
  w.charge.isFelony || (decide (date 1991 9 1 ≤ d) && !w.pleadingGuilty)

/-- Every requirement of art. 1.13 the waiver misses on day `d`. "In person" and
"in open court" are excused under art. 27.19, and by a videoconference that
meets art. 27.18(a) (`videoMayBeAccepted`).
A choice: art. 27.18(a) names only provisions requiring "open court"; it is read
to excuse "in person" too (`CaseLaw.videoInPerson`). -/
def defects (w : Waiver) (d : Day) : List Defect :=
  if !juryWaivable w.charge d ||
      (w.charge == .capitalDeathWaived && capitalNeedsGuiltyPlea d && !w.pleadingGuilty) then
    [.notWaivable]
  else if !s113Reaches w d then []
  else
    let inmate := w.under2719 && decide (date 2011 9 1 ≤ d)
    let byVideo := w.video.any (videoMayBeAccepted · d)
    [(!w.inPerson && !inmate && !byVideo, Defect.notInPerson),
     (!w.inWriting, .notInWriting),
     (!w.inOpenCourt && !inmate && !byVideo, .notInOpenCourt),
     (!w.courtApproved, .noCourtApproval),
     (!w.onMinutes, .notOnMinutes),
     (!w.stateAgreed, .noStateConsent),
     (w.stateAgreed && !w.stateSigned, .stateConsentNotSigned),
     (w.stateAgreed && !w.stateFiledBeforePlea, .stateConsentNotFiled),
     -- (b)
     (w.charge == .capitalDeathWaived && decide (date 1991 9 1 ≤ d) &&
        !w.stateConsentedInOpenCourt, .noStateOpenCourtConsent),
     -- (c): a felony defendant with no attorney: "the court must appoint"
     (w.charge.isFelony && !w.hasAttorney, .noAttorneyAppointed)
    ].filterMap fun (bad, x) => if bad then some x else none

def validWaiver (w : Waiver) (d : Day) : Bool := (defects w d).isEmpty

/-- May the judge try the case without a jury? Art. 1.13(a) gives the right
"conditioned" on a waiver "made in person by the defendant in writing in open
court with the consent and approval of the court, and the attorney representing
the state", and art. 1.15 repeats it for felonies. So he may not without the
State's consent or the court's, and a bench judgment so obtained is a nullity
(In re State ex rel. Ogg, 618 S.W.3d 361 (Tex. Crim. App. 2021)), nor when
another of those conditions is missing (Lira v. State (Tex. Crim. App. 2023)).
Entry of the court's consent on the minutes records it and is not treated as a
condition. Where art. 1.13 does not reach (`s113Reaches`), only the two
consents are asked. -/
def mayTryWithoutJury (w : Waiver) (d : Day) : Bool :=
  w.courtApproved && w.stateAgreed && (defects w d).all (· == .notOnMinutes)

/-- A direct appeal by a defendant tried without a jury. -/
structure WaiverAppeal where
  waiver : Waiver
  /-- the record shows the defendant himself saying in court that he gives up a
  jury (a recital in a form judgment or a pass slip is not this) -/
  saidInCourt : Bool := false
  /-- he did not in fact agree to the way he appeared: he objected to being
  absent from the courtroom (a videoconference without consent under art. 27.18) -/
  objectedToAbsence : Bool := false
  deriving DecidableEq, Repr

/-- Does the record "expressly show" the defendant's own waiver? -/
def expressWaiver (a : WaiverAppeal) : Bool := a.waiver.inWriting || a.saidInCourt

/-- Is the judgment reversed on direct appeal for the way the jury was waived?
* A jury that could not be waived: yes.
* No express waiver anywhere in the record: yes, structural error (Rios v.
  State (Tex. Crim. App. 2022)); no harm analysis.
* Not "in person" or "in open court", over the defendant's objection: yes; the
  court lacked authority and no harm analysis saves it (Lira v. State (Tex.
  Crim. App. 2023), distinguishing cases with consent in fact).
* Express waiver but a formality missed: before Cain (June 18, 1997), a missing
  writing (Meek v. State, 851 S.W.2d 868 (1993)) or missing signed consent of
  the State (Lawrence v. State (1981)) reversed; since, the error is statutory
  and harmless (Johnson v. State, 72 S.W.3d 346 (2002)). -/
def waiverReversed (a : WaiverAppeal) (plea decided : Day) : Bool :=
  let ds := defects a.waiver plea
  if ds.contains .notWaivable then true
  else if ds.isEmpty || !s113Reaches a.waiver plea then false
  else if !expressWaiver a then true
  else if a.objectedToAbsence && (ds.contains .notInPerson || ds.contains .notInOpenCourt) then true
  else decide (decided < date 1997 6 18) &&
    (ds.contains .notInWriting || ds.contains .stateConsentNotSigned ||
     ds.contains .noStateConsent)

/-- A request to take back a valid jury waiver. -/
structure Withdrawal where
  /-- the defendant "establishes on the record" the matters below; his burden -/
  establishedOnRecord : Bool := false
  goodFaith : Bool := true
  /-- granting it would "interfere with the orderly administration of the business of the court" -/
  interferesWithCourt : Bool := false
  /-- would "result in unnecessary delay or inconvenience to witnesses" -/
  delaysOrInconveniences : Bool := false
  /-- would "prejudice the State" -/
  prejudicesState : Bool := false
  deriving DecidableEq, Repr

/-- Art. 1.13 says nothing about taking a waiver back. Marquez v. State, 921
S.W.2d 217 (Tex. Crim. App. 1996), and Hobbs v. State, 298 S.W.3d 193 (Tex.
Crim. App. 2009): the defendant must show on the record that there will be no
adverse consequences; then refusing the withdrawal is error. -/
def mustAllowWithdrawal (r : Withdrawal) : Bool :=
  r.establishedOnRecord && r.goodFaith && !r.interferesWithCourt && !r.delaysOrInconveniences && !r.prejudicesState

/-! ## 7. Art. 1.14(a): what may be waived -/

/-- Rights a case may turn on. -/
inductive Right where
  | juryTrial
  | counsel
  | confrontation
  | objectionToEvidence
  /-- expunction, statutory time limits and other rights "secured him by law" -/
  | otherStatutory
  /-- a complaint resting on a right no court had yet recognized when the trial
  was held -/
  | objectionNotYetAvailable
  /-- appointed counsel's ten days to prepare: art. 1.051(e) "may waive the
  preparation time with the consent of the defendant in writing or on the record
  in open court" -/
  | preparationTime
  /-- art. 33.03: "the defendant must be personally present at the trial"; the
  text lets the trial go on only when he "voluntarily absents himself" -/
  | personalPresence
  /-- the admonishments: art. 26.13(a) "the court shall admonish" -/
  | admonishment
  deriving DecidableEq, Repr

/-- (a): "may waive any rights secured him by law except" the capital jury,
which goes only "in the manner permitted by Article 1.13(b)". -/
def mayWaive (r : Right) (c : Charge) (d : Day) : Bool :=
  match r with
  | .juryTrial => juryWaivable c d
  | _ => true

/-- Is the right lost by failing to ask for it? Marin v. State, 851 S.W.2d 275
(Tex. Crim. App. 1993): jury and counsel must be expressly waived; most other
rights are forfeited by silence. Art. 1.14(a) speaks of waiver and says nothing
of silence, so the classes are case law, decided right by right: not forfeited
are a right not yet recognized at trial (Ex parte Chambers, 688 S.W.2d 483
(1984); later treatment not checked), the preparation time (Marin), personal
presence (Tates v. State (2025)) and the admonishments (Davison v. State, 405
S.W.3d 682 (2013)). `.otherStatutory` is for a right with no class of its own
here. -/
def lostBySilence : Right → Bool
  | .juryTrial | .counsel => false
  | .objectionNotYetAvailable | .preparationTime | .personalPresence | .admonishment => false
  | .confrontation | .objectionToEvidence => true
  | .otherStatutory => true

/-! ## 8. Art. 1.14(b): defects in the indictment or information -/

/-- What is wrong on the face of the charging instrument (art. 27.08 lists
those of substance). -/
inductive ChargeDefect where
  | missingElement
  | barredByLimitationsOnItsFace
  | showsDefenseOrBar
  /-- wording, notice and other matters of form -/
  | form
  deriving DecidableEq, Repr

/-- An art. 28.01 pretrial hearing for which the case was set. -/
structure PretrialSetting where
  /-- the day set for the hearing -/
  hearing : Day
  /-- the day the defendant was given notice of it (Sec. 3) -/
  noticed : Day
  /-- "except by permission of the court for good cause shown" -/
  leaveForGoodCause : Bool := false
  deriving DecidableEq, Repr

structure Charging where
  /-- the day the instrument was presented -/
  presented : Day
  /-- it accuses a named person of doing something -/
  accusesPerson : Bool := true
  /-- from its face one can tell which penal provision is alleged -/
  offenseIdentifiable : Bool := true
  /-- from its face it "intends to charge a felony or other offense" within the
  trial court's jurisdiction (for a district court, art. 4.05) -/
  showsCourtJurisdiction : Bool := true
  defect : ChargeDefect
  /-- the day the defendant objected, if he did -/
  objected : Option Day := none
  /-- the day the case was called to trial on the merits (or the plea taken) -/
  trialDay : Day
  /-- the pretrial hearing, if the case was set for one -/
  pretrial : Option PretrialSetting := none
  deriving DecidableEq, Repr

/-- Teal v. State, 230 S.W.3d 172 (Tex. Crim. App. 2007): a paper that does
all three is an indictment despite a missing element, and vests jurisdiction.
Art. 4.05 gives a district court felonies, misdemeanors involving official
misconduct and transferred misdemeanors, so a face showing only some other
misdemeanor does not vest it. -/
def isChargingInstrument (x : Charging) : Bool :=
  x.accusesPerson && x.offenseIdentifiable && x.showsCourtJurisdiction

/-- Art. 28.01 Sec. 2: "any such preliminary matters not raised or filed seven
days before the hearing will not thereafter be allowed to be raised or filed,
except by permission of the court for good cause shown; provided that the
defendant shall have sufficient notice of such hearing to allow him not less
than 10 days in which to raise or file such preliminary matters." Exceptions to
the form or substance of the indictment or information are such matters
(Sec. 1(4)). Is an objection first made on `objected` barred?
A choice: the ten days run from the notice to the cut-off seven days before the
hearing, so notice must come at least 17 days before it
(`CaseLaw.pretrialNotice`). -/
def barredByPretrial (p : PretrialSetting) (objected : Day) : Bool :=
  decide (p.noticed.plus 17 ≤ p.hearing) && decide (p.hearing < objected.plus 7) &&
  !p.leaveForGoodCause

/-- (b): an objection "before the date on which the trial on the merits
commences". The day of trial is too late (State v. Turner (Tex. Crim. App.
1995), a limitations bar on the face of the indictment). The court may require it
"at an earlier time in compliance with Article 28.01" (`barredByPretrial`). -/
def objectedInTime (x : Charging) : Bool :=
  match x.objected with
  | some d => decide (d < x.trialDay) && !x.pretrial.any (barredByPretrial · d)
  | none => false

/-- Has the right to complain been forfeited? (b) took effect December 1, 1985.
Before then a defect of substance could be raised for the first time at any
stage; one of form had to be raised before trial. -/
def forfeited (x : Charging) : Bool :=
  if decide (x.presented < date 1985 12 1) then x.defect == .form && !objectedInTime x
  else isChargingInstrument x && !objectedInTime x

def mayRaiseOnAppeal (x : Charging) : Bool := !forfeited x

/-! ## 9. Art. 1.15: evidence behind a felony conviction -/

/-- The forms proof takes. -/
inductive Proof where
  /-- the plea of guilty or nolo contendere itself -/
  | pleaItself
  /-- testimony under oath in open court, the defendant's or a witness's -/
  | liveTestimony
  /-- the defendant's sworn written statement admitting the allegations -/
  | swornConfession
  | writtenStipulation
  | oralStipulation
  /-- "affidavits, written statements of witnesses, and any other documentary evidence" -/
  | documents
  /-- the defendant's unsworn written confession made out of court, put in as
  documentary evidence -/
  | extrajudicialConfession
  deriving DecidableEq, Repr

structure Evidence where
  form : Proof
  /-- the elements of the charged offense it shows or admits -/
  covers : List String
  /-- it was introduced "into the record" -/
  inRecord : Bool := true
  deriving DecidableEq, Repr

/-- The second and third sentences: what must accompany stipulations and papers. -/
structure Consent where
  /-- "consents in writing, in open court, to waive the appearance,
  confrontation, and cross-examination of witnesses" -/
  waivedConfrontation : Bool := true
  toOralStipulation : Bool := true
  toDocuments : Bool := true
  /-- "approved by the court in writing" -/
  courtApprovedInWriting : Bool := true
  filed : Bool := true
  deriving DecidableEq, Repr

def formalitiesMet (k : Consent) : Bool :=
  k.waivedConfrontation && k.courtApprovedInWriting && k.filed

/-- May the court count this item? A plea is not evidence: "in no event shall a
person charged be convicted upon his plea without sufficient evidence". Sworn
testimony and a sworn confession need no stipulation formalities (Menefee v.
State, 287 S.W.3d 9 (Tex. Crim. App. 2009), "alternatively"). Oral
stipulations came in June 15, 1971. -/
def counts (k : Consent) (d : Day) (e : Evidence) : Bool :=
  e.inRecord &&
  match e.form with
  | .pleaItself => false
  | .liveTestimony | .swornConfession => true
  | .writtenStipulation | .documents | .extrajudicialConfession =>
    formalitiesMet k && k.toDocuments
  | .oralStipulation => decide (date 1971 6 15 ≤ d) && formalitiesMet k && k.toOralStipulation

/-- The elements no countable item covers. Items supplement one another. -/
def unproved (elements : List String) (es : List Evidence) (k : Consent) (d : Day) : List String :=
  elements.filter fun el => !es.any fun e => counts k d e && e.covers.contains el

/-- An extrajudicial confession standing alone is not "sufficient evidence":
"While such statement may be used in aid of the proof of the corpus delecti, it
does not alone establish the corpus delecti" (Beaty v. State (1971), spelled so
there, following Franklin v. State). Asked here only that some other countable
item show some element; which facts make up the corpus delicti, and later
exceptions to the rule, are not modelled. -/
def corroborated (elements : List String) (es : List Evidence) (k : Consent) (d : Day) : Bool :=
  !es.any (fun e => e.form == .extrajudicialConfession && counts k d e) ||
  es.any fun e => e.form != .extrajudicialConfession && counts k d e &&
    e.covers.any elements.contains

/-- "sufficient evidence to support" the plea: it "embraces every constituent
element of the charged offense" (Menefee), and does not rest on an extrajudicial
confession alone (`corroborated`). -/
def sufficientEvidence (elements : List String) (es : List Evidence) (k : Consent) (d : Day) :
    Bool :=
  !elements.isEmpty && (unproved elements es k d).isEmpty && corroborated elements es k d

/-- Does art. 1.15 require the State's evidence? Only for a felony without "the
verdict of a jury"; a plea of guilty tried to a jury is a jury verdict. No day:
the older words "felony cases less than capital" say in which cases a jury may
be waived, not which may rest on a plea without evidence; and a capital case in
which the State waived death "was in effect reduced to a non-capital case"
(Clardy v. State (1968), on a plea of May 1966). -/
def needsEvidence (c : Charge) (beforeJury : Bool) : Bool := c.isFelony && !beforeJury

/-- A felony conviction on a plea or a bench trial. -/
structure Conviction where
  waiver : Waiver := {}
  beforeJury : Bool := false
  elements : List String
  evidence : List Evidence
  consent : Consent := {}
  deriving DecidableEq, Repr

/-- Art. 1.15's evidence requirement is met (or does not apply). -/
def evidenceSatisfied (x : Conviction) (d : Day) : Bool :=
  !needsEvidence x.waiver.charge x.beforeJury || sufficientEvidence x.elements x.evidence x.consent d

/-- All the words of art. 1.15: a jury verdict, or a waiver "in accordance with
Articles 1.13 and 1.14" and sufficient evidence. What an appeal does with a
defective waiver is `waiverReversed`. -/
def s115Satisfied (x : Conviction) (d : Day) : Bool :=
  !x.waiver.charge.isFelony || x.beforeJury ||
  (validWaiver x.waiver d && sufficientEvidence x.elements x.evidence x.consent d)

/-- Stringer v. State (Tex. Crim. App. 2007): the art. 1.15
waiver of confrontation made with the plea does not reach the punishment
hearing; only a separate waiver does. -/
def confrontationWaivedAtPunishment (separateWaiver : Bool) : Bool := separateWaiver

/-! ## 10. Examples -/

private def y2020 : Day := date 2020 3 1

example : requiredList {} (date 1970 1 1) = [.range] := by decide
example : requiredList {} (date 1976 1 1) = [.range, .notBinding] := by decide
example : requiredList { bargain := true, registrable := true } y2020 = allAdmonitions := by decide
example : requiredList { charge := .misdemeanor } y2020 = [] := by decide

/-- Alvarez v. State (1974): told 2 to 20 years when it was 2 to life, got 10: reversed. -/
private def misstatedRange : Complaint :=
  { item := .range, delivery := .inaccurate, rangeTold := some ⟨2, 100, 2, 20, 10⟩ }

example : review {} misstatedRange (date 1973 3 1) (date 1974 7 17) = .reversible := by decide

/-- The same misstatement after 1975 is substantial compliance. -/
example : review {} misstatedRange (date 1980 3 1) (date 1982 1 1) = .substantialCompliance := by
  decide

/-- Cain v. State (1997): a citizen not told about deportation is unharmed. -/
private def noImmigrationWarning (cz : Citizenship) (removable : Bool := false) : Complaint :=
  { item := .deportation, delivery := .omitted, citizenship := cz, removableAnyway := removable }

example : review {} (noImmigrationWarning .citizen) (date 1993 1 1) (date 1997 6 18) =
    .harmless := by decide

/-- Loch v. State (2021): already removable for prior convictions. -/
example : review {} (noImmigrationWarning .notCitizen true) (date 2016 1 1) (date 2021 4 28) =
    .harmless := by decide

/-- A written waiver the defendant never signed, nothing said in court. -/
example : waiverReversed { waiver := { inWriting := false } } (date 2018 1 1) (date 2022 12 7) =
    true := by decide

/-- Signed, but not "in open court": harmless today. -/
example : waiverReversed { waiver := { inOpenCourt := false } } (date 2017 1 1) (date 2021 9 22) =
    false := by decide

example : validWaiver { charge := .capitalDeathWaived } (date 1984 1 1) = false := by decide
example : validWaiver { charge := .capitalDeathWaived } y2020 = true := by decide

/-- Clardy v. State (1968): death waived and a plea of guilty in May 1966. -/
example : validWaiver { charge := .capitalDeathWaived } (date 1966 5 2) = true := by decide
example : validWaiver { charge := .capitalDeathWaived, pleadingGuilty := false }
    (date 1966 5 2) = false := by decide

/-- Lira v. State (2023): a videoconference plea over objection. -/
private def videoPlea : WaiverAppeal :=
  { waiver := { inPerson := false, inOpenCourt := false }, objectedToAbsence := true }
example : waiverReversed videoPlea (date 2020 8 1) (date 2023 1 11) = true := by decide
example : mayTryWithoutJury { inPerson := false, inOpenCourt := false } (date 2020 8 1) = false := by
  decide

/-- Art. 27.18(a): both sides filed written consent to a videoconference. -/
private def consentedVideo : Waiver :=
  { inPerson := false, inOpenCourt := false, video := some {} }
example : defects consentedVideo (date 2020 8 1) = [] := by decide
example : mayTryWithoutJury consentedVideo (date 2020 8 1) = true := by decide
/-- Without the defendant's consent, and before art. 27.18 was added. -/
example : validWaiver { consentedVideo with video := some { defendantConsentFiled := false } }
    (date 2020 8 1) = false := by decide
example : validWaiver consentedVideo (date 1997 8 31) = false := by decide

/-- Menefee v. State (2009): a stipulation that omits the quantity does not support the plea. -/
example : sufficientEvidence ["possession", "intent to deliver", "1 to 4 grams"]
    [⟨.writtenStipulation, ["possession", "intent to deliver"], true⟩,
     ⟨.pleaItself, ["1 to 4 grams"], true⟩]
    {} y2020 = false := by decide

/-- Duran v. State (1977): stipulations with no written waiver or approval count for nothing. -/
example : sufficientEvidence ["robbery"] [⟨.oralStipulation, ["robbery"], true⟩]
    { waivedConfrontation := false, courtApprovedInWriting := false } (date 1975 1 1) = false := by
  decide

/-- Beaty v. State (1971): an oral stipulation, before the 1971 amendment. -/
example : sufficientEvidence ["theft"] [⟨.oralStipulation, ["theft"], true⟩] {} (date 1970 1 1) =
    false := by decide

/-- Teal (2007): a missing element, not objected to before trial, is forfeited. -/
private def tealCase : Charging :=
  { presented := date 2004 7 1, defect := .missingElement, trialDay := date 2005 1 1 }

example : mayRaiseOnAppeal tealCase = false := by decide

/-- Art. 28.01 Sec. 2: a hearing set for March 2, 2020 on ample notice; the first
objection is on March 30, two days before trial. -/
private def lateForPretrial : Charging :=
  { presented := date 2020 1 10, defect := .form, objected := some (date 2020 3 30),
    trialDay := date 2020 4 1,
    pretrial := some { hearing := date 2020 3 2, noticed := date 2020 1 15 } }
example : mayRaiseOnAppeal lateForPretrial = false := by decide
/-- With leave for good cause; with notice only 16 days before the hearing. -/
private def withLeave : PretrialSetting :=
  { hearing := date 2020 3 2, noticed := date 2020 1 15, leaveForGoodCause := true }
private def shortNotice : PretrialSetting :=
  { hearing := date 2020 3 2, noticed := date 2020 2 15 }
example : mayRaiseOnAppeal { lateForPretrial with pretrial := some withLeave } = true := by decide
example : mayRaiseOnAppeal { lateForPretrial with pretrial := some shortNotice } = true := by
  decide
/-- The seventh day before the hearing is in time, the sixth is not. -/
example : objectedInTime { lateForPretrial with objected := some (date 2020 2 24) } = true := by
  decide
example : objectedInTime { lateForPretrial with objected := some (date 2020 2 25) } = false := by
  decide

/-! ## 11. Theorems -/

/-- A death-sought capital jury can never be waived, on any day. -/
theorem death_jury_never_waived (w : Waiver) (d : Day) (h : w.charge = .capitalDeathSought) :
    validWaiver w d = false ∧ mayWaive .juryTrial w.charge d = false := by
  simp [validWaiver, defects, juryWaivable, mayWaive, h]

/-- A plea alone never supports a felony conviction, whatever it "covers". -/
theorem plea_is_not_evidence (k : Consent) (d : Day) (els : List String) (r : Bool) :
    counts k d ⟨.pleaItself, els, r⟩ = false := by
  simp [counts]

/-- Whoever never waived in writing leaves a felony court no power to try him
without a jury (art. 1.13(a)). -/
theorem no_bench_trial_without_writing (w : Waiver) (d : Day) (hc : w.charge = .felony)
    (h : w.inWriting = false) : mayTryWithoutJury w d = false := by
  cases hca : w.courtApproved <;> cases hsa : w.stateAgreed <;>
    simp [mayTryWithoutJury, defects, juryWaivable, s113Reaches, Charge.isFelony, hc, h, hca, hsa]

/-- A timely objection is never forfeited. -/
theorem timely_objection_preserved (x : Charging) (h : objectedInTime x = true) :
    mayRaiseOnAppeal x = true := by
  simp [mayRaiseOnAppeal, forfeited, h]

/-- A correct admonishment is never error. -/
theorem correct_is_no_error (x : PleaContext) (c : Complaint) (p q : Day)
    (h : c.delivery = .correct) : review x c p q = .noError := by
  simp [review, h]

/-- Art. 26.13 has nothing to say about a misdemeanor plea. -/
theorem misdemeanor_owes_no_admonishment (x : PleaContext) (d : Day) (a : Admonition)
    (h : x.charge = .misdemeanor) : required x d a = false := by
  simp [required, s2613Applies, Charge.isFelony, h]

/-! ## 12. Questions for case law -/

namespace CaseLaw

def swornConfessionFormalities : OpenQuestion where
  sections := [(.CR, "1.15")]
  question := "Must a sworn written confession put in as an exhibit meet the written waiver, \
    court approval and filing that art. 1.15 requires for documentary evidence?"
  assumed := "No: it counts on its own (`counts` of `.swornConfession`), as in Menefee's \
    'alternatively'."
theorem swornConfessionFormalities_settled : Settled swornConfessionFormalities := sorry

def minutesAndFiling : OpenQuestion where
  sections := [(.CR, "1.13")]
  question := "When the defendant's waiver is express but the court's consent is not on the \
    minutes, or the State's signed consent was filed late, or (on the defendant's appeal \
    decided from June 18, 1997) the State never consented, is the judgment reversed?"
  assumed := "No (`waiverReversed`)."
theorem minutesAndFiling_settled : Settled minutesAndFiling := sorry

def videoInPerson : OpenQuestion where
  sections := [(.CR, "27.18"), (.CR, "1.13")]
  question := "Does a videoconference that meets art. 27.18(a) excuse art. 1.13(a)'s 'in \
    person' as well as 'in open court', the only words art. 27.18(a) names?"
  assumed := "Yes (`defects`): otherwise a defendant outside the courtroom could never waive \
    a jury under it. Lira v. State (2023), where no consent was filed, spoke of art. 27.18 as a \
    way to waive other than 'in person'."
theorem videoInPerson_settled : Settled videoInPerson := sorry

def pretrialNotice : OpenQuestion where
  sections := [(.CR, "28.01")]
  question := "Do the 'not less than 10 days' of art. 28.01 Sec. 2 run to the cut-off seven days \
    before the hearing or to the hearing, and does mail deposited six days before it (Sec. 3(3)) \
    suffice?"
  assumed := "To the cut-off: notice 17 days or more before the hearing. Sec. 3(3)'s 'at least \
    six days' for mail is read as not shortening the ten days of Sec. 2 (`barredByPretrial`)."
theorem pretrialNotice_settled : Settled pretrialNotice := sorry

end CaseLaw

end TxLaw.Rules.CR.PleasAndWaivers
