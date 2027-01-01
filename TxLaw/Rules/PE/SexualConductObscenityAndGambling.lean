import TxLaw.Rules.Core

/-!
# Penal Code §§ 21.08, 21.12, 43.23 and 47.03: indecent exposure, educator and student, obscenity, gambling promotion

From the official text, current through 2025. A reading aid, not legal advice.

**Modelled.**
* § 21.08: the offense and the (b) ladder, with the Class B grade for offenses
  before September 1, 2023.
* § 21.12: (a)(1)–(3), (b), the affirmative defenses of (b-1), (c), the student's
  name (d), release of the employee's name (d-1) and "sexual contact" (e). (d-1)
  and (e) are for offenses on or after September 1, 2021 (H.B. 246, §§ 2–4);
  before that day "sexual contact" has the § 21.01 meaning. Read with
  § 21.01(1), (3), § 33.021(b)–(c) and the positions of Education Code
  § 21.003(a)–(b).
* § 43.23: (a)–(j), with the definitions of § 43.21(a) and the two earlier forms
  of the (h) increase.
* § 47.03: (a)(1)–(5) and (b), with "bet", "bookmaking", "gambling place",
  "lottery" and "thing of value" (§ 47.01), the deposits that are not
  consideration (§ 47.11) and the defenses of § 47.09(a).

**Dates.** An offense is committed before an amendment if any element occurred
before its effective date, so the day to give is that of the first element.

**Not modelled.**
* Findings are inputs: intent, knowledge, recklessness, community standards,
  prurient appeal, serious value, "bona fide", whether a contrivance is a
  gambling device (§ 47.01(4) is not applied).
* § 21.08: repeat-offender ranges under §§ 12.42–12.43; what counts as a
  previous conviction; the text before September 1, 1994.
* § 21.12: (a) as it stood before September 1, 2017; whether the same act is
  another offense (given as a finding for (c)); the § 33.021(e) defenses, which
  are to prosecution "under this section", that is § 33.021.
* § 43.23: § 43.21(b) (severability); whether the Constitution allows the
  prosecution (a federal court of appeals has held the device provisions
  unconstitutional, *Reliable Consultants v. Earle*, 517 F.3d 738 (5th Cir.
  2008); that is not applied here, and the opinion was not checked); §§ 43.22,
  43.24–43.26; the text before September 1, 1994.
* § 47: gambling itself (§ 47.02) and §§ 47.04–47.06, with the private-place
  defenses that belong to them and the vessel defense of § 47.09(b), none of
  which reaches § 47.03; evidence and immunity (§§ 47.07–47.08); § 47.09(a)(3)
  as it named lottery authorities before 2025. § 47.11 and § 47.09(a)(1)(E),
  both from H.B. 471 (effective November 7, 2017), are applied without a date.
* Constitutional challenges to § 21.12 (rejected in *Ex parte Morales*, *Ex
  parte Shaw* and *Toledo v. State*).
-/

namespace TxLaw.Rules.PE.SexualConductObscenityAndGambling

/-! ## 1. Shared facts -/

/-- The parts of the body the sections name. "Genitals" covers "any part of the
genitals". -/
inductive BodyPart where
  | anus | breast | genitals | other
  deriving DecidableEq, Repr

/-- "the anus, breast, or any part of the genitals". §§ 21.01(2), 21.12(e) -/
def BodyPart.listed (p : BodyPart) : Bool := p == .anus || p == .breast || p == .genitals

/-! ## 2. § 21.08: indecent exposure -/

structure Exposure where
  /-- The part exposed. (a) -/
  exposed : BodyPart
  /-- "with intent to arouse or gratify the sexual desire of any person". (a) -/
  intentToArouse : Bool
  /-- The actor's mental state "about whether another is present who will be
  offended or alarmed by his act"; `none` if he gave it no culpable thought. (a)
  **A choice:** nobody need in fact be present, so there is no field for it
  (`CaseLaw.anotherMustBePresent`). -/
  aboutPresence : Option Culpability
  deriving DecidableEq, Repr

/-- § 21.08(a): "exposes his anus or any part of his genitals with intent to
arouse or gratify the sexual desire of any person, and he is reckless about
whether another is present who will be offended or alarmed". The breast is not
named. "His" includes "her" (§ 1.05(b); Gov't Code § 311.012(c)). -/
def indecentExposure (x : Exposure) : Bool :=
  (x.exposed == .anus || x.exposed == .genitals) && x.intentToArouse
    && x.aboutPresence.any (·.proves .reckless)

/-- § 21.08(b), current: "a Class B misdemeanor, except that the offense is: (1)
a Class A misdemeanor if ... previously convicted one time of an offense under
this section; (2) a state jail felony if ... two or more times ...; or (3) a
felony of the third degree if the actor is civilly committed as a sexually
violent predator under Chapter 841, Health and Safety Code."
**A choice:** where (3) and (1) or (2) both fit, the highest
(`CaseLaw.committedWithPriors`). -/
def grade2108 (priorConvictions : Nat) (civilCommitted : Bool) : Grade :=
  if civilCommitted then .third
  else if 2 ≤ priorConvictions then .stateJail
  else if priorConvictions == 1 then .classA
  else .classB

/-- (b) by the day of the offense. Before September 1, 2023, "An offense under
this section is a Class B misdemeanor." (1) and (2) come from H.B. 1730 (88th),
(3) from S.B. 1179 (88th); S.B. 1610 (89th) reenacted the three together. Each
reaches only offenses on or after its effective date. -/
def grade2108On (d : Day) (priorConvictions : Nat) (civilCommitted : Bool) : Option Grade :=
  if d < date 1994 9 1 then none
  else if d < date 2023 9 1 then some .classB
  else some (grade2108 priorConvictions civilCommitted)

#guard indecentExposure { exposed := .genitals, intentToArouse := true, aboutPresence := some .reckless }
#guard indecentExposure { exposed := .anus, intentToArouse := true, aboutPresence := some .knowing }
#guard !indecentExposure { exposed := .breast, intentToArouse := true, aboutPresence := some .reckless }
#guard !indecentExposure { exposed := .genitals, intentToArouse := false, aboutPresence := some .intentional }
#guard !indecentExposure { exposed := .genitals, intentToArouse := true, aboutPresence := some .criminalNegligence }
#guard !indecentExposure { exposed := .genitals, intentToArouse := true, aboutPresence := none }

#guard grade2108 0 false == .classB && grade2108 1 false == .classA
#guard grade2108 2 false == .stateJail && grade2108 5 false == .stateJail
#guard grade2108 0 true == .third
#guard grade2108On (date 2023 8 31) 3 true == some .classB
#guard grade2108On (date 2023 9 1) 3 false == some .stateJail
#guard grade2108On (date 1994 8 31) 0 false == none

/-- **More priors never lower the grade.** -/
theorem grade2108_monotone (a b : Nat) (s : Bool) (h : a ≤ b) : grade2108 a s ≤ grade2108 b s := by
  unfold grade2108
  cases s
  · simp only [Bool.false_eq_true, ite_false, beq_iff_eq]
    split <;> split <;> (try split) <;> (try split) <;> first | decide | omega
  · exact Nat.le_refl _

/-- **Civil commitment and two priors both fit**, and (b)(3) is the higher. -/
theorem commitment_and_priors_both_fit :
    grade2108 2 false = .stateJail ∧ grade2108 2 true = .third := by decide

/-! ## 3. § 21.12: improper relationship between educator and student -/

/-- A position "described by Section 21.003(a) or (b), Education Code", whether
or not the employee holds the certificate or license for it. (a)(2) -/
inductive Position where
  /-- § 21.003(a) -/
  | teacher | teacherIntern | teacherTrainee | librarian | educationalAide | administrator
  | educationalDiagnostician | schoolCounselor
  /-- § 21.003(b) -/
  | audiologist | occupationalTherapist | physicalTherapist | physician | nurse
  | schoolPsychologist | associateSchoolPsychologist | licensedProfessionalCounselor
  | marriageAndFamilyTherapist | socialWorker | speechLanguagePathologist
  /-- Any other job: coach who is not a teacher, custodian, bus driver. -/
  | other
  deriving DecidableEq, Repr

/-- **A choice:** the kind of position counts, at a private school too, although
§ 21.003 speaks of employment "by a school district"
(`CaseLaw.positionOutsideDistrict`). -/
def Position.described (p : Position) : Bool := p != .other

/-- Where the other person is enrolled, as against the employee. -/
inductive Enrollment where
  /-- At a public or private primary or secondary school "at which the employee
  works". (a)(1) -/
  | employeesSchool
  /-- At such a school "other than a school described by Subdivision (1)". (a)(2)(A) -/
  | otherSchool
  | notEnrolled
  deriving DecidableEq, Repr

/-- The activity of (a)(2)(B). -/
structure Activity where
  /-- "sponsored by a school district or a public or private primary or secondary
  school" -/
  sponsoredBySchoolOrDistrict : Bool
  /-- "students enrolled in a public or private primary or secondary school are the
  primary participants" -/
  enrolledStudentsArePrimary : Bool
  deriving DecidableEq, Repr

/-- The other person. Age is not a fact of the offense; birth days matter only to
the defense of (b-1)(2). -/
structure Other where
  enrollment : Enrollment
  participatesIn : Option Activity := none
  /-- "a person the employee knows is" described by (2)(A) or (B). -/
  employeeKnowsStatus : Bool := false
  /-- "the spouse of the enrolled person at the time of the offense". (b-1)(1) -/
  marriedToActor : Bool := false
  born : Option Day := none
  /-- The day a relationship with the actor began, which still existed "at the
  time of the offense". (b-1)(2) -/
  relationshipBegan : Option Day := none
  deriving DecidableEq, Repr

/-- § 21.01(1): (A) "any contact between any part of the genitals of one person
and the mouth or anus of another person; or (B) the penetration of the genitals
or the anus of another person with an object". -/
inductive Deviate where
  | genitalsWithMouthOrAnus | penetrationWithObject
  deriving DecidableEq, Repr

/-- A touching between the employee and the other person. -/
structure Touch where
  /-- The part of the other person's body touched. -/
  otherPart : BodyPart
  /-- The part of the employee's body that touched it. -/
  employeePart : BodyPart
  /-- "committed with the intent to arouse or gratify the sexual desire of any
  person" -/
  intentToArouse : Bool
  deriving DecidableEq, Repr

/-- § 21.12(e): (1) "any touching by an employee ... of the anus, breast, or any
part of the genitals of" the person, or (2) "any touching of any part of the
body of the" person "with the anus, breast, or any part of the genitals of the
employee". -/
def contactE (t : Touch) : Bool := t.intentToArouse && (t.otherPart.listed || t.employeePart.listed)

/-- § 21.01(2), which governed before September 1, 2021: "any touching of the
anus, breast, or any part of the genitals of another person with intent to arouse
or gratify". **A choice:** "of another person" is read as the employee's touching
of the other person's part, not the reverse (`CaseLaw.formerContact`). -/
def contactFormer (t : Touch) : Bool := t.intentToArouse && t.otherPart.listed

/-- "sexual contact" on the day of the offense. (e) was added by H.B. 246 (87th)
for offenses on or after September 1, 2021. -/
def sexualContactOn (d : Day) (t : Touch) : Bool :=
  if date 2021 9 1 ≤ d then contactE t else contactFormer t

/-- "conduct described by Section 33.021". -/
inductive OnlineConduct where
  /-- § 33.021(b)(1): "communicates in a sexually explicit manner", and (b)(2):
  "distributes sexually explicit material", each "with the intent to commit an
  offense listed in Article 62.001(5)(A), (B), or (K)", "intentionally". -/
  | sexuallyExplicit (intentToCommitListedOffense : Bool)
  /-- § 33.021(c): "knowingly solicits a minor to meet another person, including
  the actor, with the intent that the minor will engage in sexual contact, sexual
  intercourse, or deviate sexual intercourse". -/
  | solicitsMeeting (intendsSexualAct : Bool)
  deriving DecidableEq, Repr

inductive Act where
  /-- "sexual contact" -/
  | contact (t : Touch)
  /-- § 21.01(3): "any penetration of the female sex organ by the male sex organ" -/
  | intercourse
  /-- "deviate sexual intercourse" -/
  | deviate (k : Deviate)
  /-- Over "the Internet, by electronic mail or text message or other electronic
  message service or system, or through a commercial online service". § 33.021(b)–(c) -/
  | online (overElectronicMeans : Bool) (c : OnlineConduct)
  deriving DecidableEq, Repr

structure SchoolCase where
  /-- "An employee of a public or private primary or secondary school". (a) -/
  schoolEmployee : Bool
  position : Position := .other
  /-- The state of mind for the conduct and, under (a)(1), for the enrollment. The
  section names none there (§ 6.02(c); `CaseLaw.mentalState`). -/
  mental : Culpability := .intentional
  act : Act
  other : Other
  actorBorn : Option Day := none
  /-- The first day of the actor's employment at a public or private primary or
  secondary school. (b-1)(2) -/
  employedAtSchoolSince : Option Day := none
  /-- The day of the offense. -/
  on : Day := date 2026 1 1
  deriving DecidableEq, Repr

/-- "engages in sexual contact, sexual intercourse, or deviate sexual
intercourse". (a)(1)–(2) -/
def physicalAct (d : Day) : Act → Bool
  | .contact t => sexualContactOn d t
  | .intercourse => true
  | .deviate _ => true
  | .online .. => false

/-- (a)(3): "engages in conduct described by Section 33.021". **A choice:** the
conduct carries the intent and mental state § 33.021(b) or (c) states, but not
that the person be a minor ("regardless of the age of that person"), nor (b)'s
age for the actor (`CaseLaw.onlineElements`). -/
def onlineAct (mental : Culpability) : Act → Bool
  | .online electronic (.sexuallyExplicit listedIntent) =>
    electronic && listedIntent && mental.proves .intentional
  | .online electronic (.solicitsMeeting intends) => electronic && intends && mental.proves .knowing
  | _ => false

/-- "a person described by Subdivision (1)" -/
def Other.byA1 (o : Other) : Bool := o.enrollment == .employeesSchool
/-- (a)(2)(A) -/
def Other.byA2A (o : Other) : Bool := o.enrollment == .otherSchool
/-- (a)(2)(B): "a student participant in an educational activity" so sponsored,
"if students enrolled ... are the primary participants". -/
def Other.byA2B (o : Other) : Bool :=
  o.participatesIn.any fun a => a.sponsoredBySchoolOrDistrict && a.enrolledStudentsArePrimary

/-- (a)(1). -/
def offenseA1 (c : SchoolCase) : Bool :=
  c.schoolEmployee && physicalAct c.on c.act && c.other.byA1 && c.mental.proves .reckless

/-- (a)(2): the position, and "a person the employee knows is" (A) or (B). -/
def offenseA2 (c : SchoolCase) : Bool :=
  c.schoolEmployee && c.position.described && physicalAct c.on c.act
    && c.mental.proves .reckless && c.other.employeeKnowsStatus && (c.other.byA2A || c.other.byA2B)

/-- (a)(3). **A choice:** it takes the persons of (2)(A) and (B) and not the
position (2) asks of the employee (`CaseLaw.onlinePosition`). -/
def offenseA3 (c : SchoolCase) : Bool :=
  c.schoolEmployee && onlineAct c.mental c.act
    && (c.other.byA1 || (c.other.employeeKnowsStatus && (c.other.byA2A || c.other.byA2B)))

/-- § 21.12(a), for offenses on or after September 1, 2017 (S.B. 7, 85th);
`none` before. -/
def elementsOn (c : SchoolCase) : Option Bool :=
  if date 2017 9 1 ≤ c.on then some (offenseA1 c || offenseA2 c || offenseA3 c) else none

/-- "the actor was not more than three years older than the enrolled person".
**A choice:** birth day to birth day, as `PE.ChallengedOffenses` reads § 33.021(e)(2)
(`CaseLaw.threeYearsOlder`). Without both birth days it is not shown. -/
def notMoreThanThreeYearsOlder (actorBorn otherBorn : Option Day) : Bool :=
  match actorBorn, otherBorn with
  | some a, some o => decide (o ≤ plusYears a 3)
  | _, _ => false

/-- (b-1)(2): "in a relationship that began before the actor's employment at a
public or private primary or secondary school". A relationship begun that day did
not begin before it. **A choice:** "employment at a ... school" is the actor's
first such employment, not only that at the present school
(`CaseLaw.whichEmployment`). -/
def beganBeforeEmployment (c : SchoolCase) : Bool :=
  match c.other.relationshipBegan, c.employedAtSchoolSince with
  | some began, some employed => decide (began < employed)
  | _, _ => false

/-- (b-1): the two affirmative defenses. **A choice:** "the enrolled person" leaves
out a participant under (a)(2)(B) who is enrolled nowhere
(`CaseLaw.defenseUnenrolled`). -/
def affirmativeDefense2112 (c : SchoolCase) : Bool :=
  c.other.enrollment != .notEnrolled &&
    (c.other.marriedToActor ||
      (notMoreThanThreeYearsOlder c.actorBorn c.other.born && beganBeforeEmployment c))

/-- (b) and (b-1): "a felony of the second degree", where (a) is met and no defense of
(b-1) is proved. -/
def grade2112 (c : SchoolCase) : Option Grade :=
  if elementsOn c == some true && !affirmativeDefense2112 c then some .second else none

/-- What the actor may be prosecuted under. -/
inductive ChargeChoice where
  | only2112 | onlyOther | both
  deriving DecidableEq, Repr

/-- (c): where the conduct "also constitutes an offense under another section of
this code, the actor may be prosecuted under either section or both sections". -/
def chargeChoices (also : Bool) : List ChargeChoice :=
  if also then [.only2112, .onlyOther, .both] else [.only2112]

/-- (d): the name of an enrolled person "involved in an improper relationship with
an educator" "may not be released to the public and is not public information".
Whether it may be released to the public. -/
def studentNamePublic (o : Other) (involved : Bool) : Bool :=
  !(involved && o.enrollment != .notEnrolled)

/-- Why a school releases an accused employee's name. (d-1) -/
inductive Necessity where
  /-- (1)(A): report "to the Texas Education Agency, another state agency, or local
  law enforcement or as otherwise required by law". -/
  | reportToAuthorities
  /-- (1)(B): report "to the school's members or community in accordance with the
  school's policies or procedures or with the religious law observed by the
  school". -/
  | reportToCommunity
  /-- (2): "conduct an investigation of the accusation". -/
  | investigation
  | none
  deriving DecidableEq, Repr

/-- (d-1): a school "may not release externally to the general public the name of
an employee ... accused ... until the employee is indicted", save as necessary for
(1) or (2). H.B. 246 added (d-1) for offenses on or after September 1, 2021, so
`offense` is the day of the first element of the offense alleged. `true`: (d-1)
does not forbid the release. -/
def schoolMayRelease (offense : Day) (externallyToPublic indicted : Bool) (why : Necessity) :
    Bool :=
  offense < date 2021 9 1 || !externallyToPublic || indicted || why != .none

private def pupil : Other := { enrollment := .employeesSchool, born := some (date 2008 6 1) }
private def teacher : SchoolCase := { schoolEmployee := true, position := .teacher, act := .intercourse, other := pupil }

#guard offenseA1 teacher && grade2112 teacher == some .second
-- (a)(1) reaches any employee; (a)(2) only a listed position with knowledge.
#guard offenseA1 { teacher with position := .other }
#guard offenseA2 { teacher with other := { enrollment := .otherSchool, employeeKnowsStatus := true } }
#guard !offenseA2 { teacher with other := { enrollment := .otherSchool } }
#guard !offenseA2 { teacher with position := .other,
                                 other := { enrollment := .otherSchool, employeeKnowsStatus := true } }
#guard offenseA2 { teacher with other := { enrollment := .notEnrolled, employeeKnowsStatus := true,
                                           participatesIn := some ⟨true, true⟩ } }
#guard !offenseA2 { teacher with other := { enrollment := .notEnrolled, employeeKnowsStatus := true,
                                            participatesIn := some ⟨true, false⟩ } }
#guard offenseA3 { teacher with position := .other, act := .online true (.solicitsMeeting true),
                                other := { enrollment := .otherSchool, employeeKnowsStatus := true } }
#guard !offenseA3 { teacher with act := .online true (.sexuallyExplicit false) }
#guard !offenseA3 { teacher with act := .online false (.solicitsMeeting true) }
#guard !offenseA3 { teacher with act := .online true (.sexuallyExplicit true), mental := .knowing }
#guard offenseA3 { teacher with act := .online true (.solicitsMeeting true), mental := .knowing }
#guard !offenseA1 { teacher with mental := .criminalNegligence } && offenseA1 { teacher with mental := .reckless }
#guard elementsOn { teacher with on := date 2017 8 31 } == none
#guard sexualContactOn (date 2021 9 1) ⟨.other, .genitals, true⟩
#guard !sexualContactOn (date 2021 8 31) ⟨.other, .genitals, true⟩
#guard sexualContactOn (date 2021 8 31) ⟨.breast, .other, true⟩
#guard !contactE ⟨.breast, .other, false⟩
-- The defense: born three years apart to the day, and a relationship begun first.
private def young : SchoolCase :=
  { teacher with actorBorn := some (date 2005 6 1), employedAtSchoolSince := some (date 2026 8 1),
                 other := { pupil with relationshipBegan := some (date 2026 7 31) }, on := date 2026 9 1 }
#guard affirmativeDefense2112 young && grade2112 young == none
#guard !affirmativeDefense2112 { young with other := { young.other with relationshipBegan := some (date 2026 8 1) } }
#guard !affirmativeDefense2112 { young with actorBorn := some (date 2005 5 31) }
#guard affirmativeDefense2112 { teacher with other := { pupil with marriedToActor := true } }
#guard !affirmativeDefense2112 { teacher with other := { enrollment := .notEnrolled, marriedToActor := true } }
#guard chargeChoices true == [.only2112, .onlyOther, .both] && chargeChoices false == [.only2112]
#guard !studentNamePublic pupil true && studentNamePublic pupil false
#guard !schoolMayRelease (date 2021 9 1) true false .none
#guard schoolMayRelease (date 2021 8 31) true false .none
#guard schoolMayRelease (date 2026 1 1) true true .none
#guard schoolMayRelease (date 2026 1 1) true false .investigation
#guard schoolMayRelease (date 2026 1 1) false false .none

/-- **The current definition of sexual contact takes in all the former one did.** -/
theorem contactE_covers_former (t : Touch) (h : contactFormer t = true) : contactE t = true := by
  simp only [contactFormer, contactE, Bool.and_eq_true, Bool.or_eq_true] at *
  exact ⟨h.1, Or.inl h.2⟩

/-- **Without marriage, no defense unless the relationship came first.** -/
theorem no_defense_without_prior_relationship (c : SchoolCase)
    (hm : c.other.marriedToActor = false) (hb : beganBeforeEmployment c = false) :
    affirmativeDefense2112 c = false := by
  simp [affirmativeDefense2112, hm, hb]

/-- **Every grade under § 21.12 is second degree.** -/
theorem grade2112_second (c : SchoolCase) (g : Grade) (h : grade2112 c = some g) : g = .second := by
  unfold grade2112 at h
  split at h
  · exact (Option.some.inj h).symm
  · exact absurd h (by simp)

/-! ## 4. § 43.23: obscenity -/

/-- The verbs of § 43.21(a)(5), "Promote". `other` is anything else. -/
inductive Verb where
  | manufacture | issue | sell | give | provide | lend | mail | deliver | transfer | transmit
  | publish | distribute | circulate | disseminate | present | exhibit | advertise | other
  deriving DecidableEq, Repr

/-- The verbs of § 43.21(a)(6): "to manufacture, issue, sell, provide, mail,
deliver, transfer, transmit, publish, distribute, circulate, disseminate". It
leaves out give, lend, present, exhibit and advertise. -/
def Verb.wholesaleListed : Verb → Bool
  | .manufacture | .issue | .sell | .provide | .mail | .deliver | .transfer | .transmit
  | .publish | .distribute | .circulate | .disseminate => true
  | _ => false

/-- A dealing done, offered or agreed to ("or to offer or agree to do the same"),
or, for possession, intended. -/
structure Deal where
  verb : Verb
  /-- "for purpose of resale" -/
  forResale : Bool := false
  deriving DecidableEq, Repr

/-- § 43.21(a)(5): "Promote". -/
def Deal.promotes (d : Deal) : Bool := d.verb != .other

/-- § 43.21(a)(6): "Wholesale promote". **A choice:** "for purpose of resale"
qualifies every act listed, not only an offer or agreement
(`CaseLaw.purposeOfResale`). -/
def Deal.wholesalePromotes (d : Deal) : Bool := d.verb.wholesaleListed && d.forResale

/-- What is depicted or described, as § 43.21(a)(1)(B)(i)–(ii) sorts it. -/
inductive SexualMatter where
  /-- (i): "ultimate sexual acts, normal or perverted, actual or simulated,
  including sexual intercourse, sodomy, and sexual bestiality". -/
  | ultimateSexualAct
  /-- (ii) -/
  | masturbation | excretoryFunctions | sadism | masochism | lewdExhibitionOfGenitals
  | genitalsAroused | coveredMaleGenitalsTurgid | stimulationDevice
  | other
  deriving DecidableEq, Repr

structure Depiction where
  subject : SexualMatter
  /-- (a)(4): "so offensive on its face as to affront current community standards
  of decency". -/
  patentlyOffensive : Bool
  deriving DecidableEq, Repr

/-- § 43.21(a)(1)(B): a "patently offensive" representation or description of a
listed matter. -/
def Depiction.describedByB (x : Depiction) : Bool := x.subject != .other && x.patentlyOffensive

inductive SeriousValue where
  | literary | artistic | political | scientific
  deriving DecidableEq, Repr

/-- Material or a performance, as (a)(1) tests it. -/
structure Work where
  /-- (A): "the average person, applying contemporary community standards, would
  find that taken as a whole appeals to the prurient interest in sex". -/
  appealsToPrurient : Bool
  depictions : List Depiction
  /-- The serious values the work has, taken as a whole. (C) -/
  seriousValue : List SeriousValue := []
  deriving DecidableEq, Repr

/-- § 43.21(a)(1): "Obscene" needs (A), (B) and (C): it "lacks serious literary,
artistic, political, and scientific value". -/
def Work.obscene (w : Work) : Bool :=
  w.appealsToPrurient && w.depictions.any (·.describedByB) && w.seriousValue.isEmpty

/-- What the offense is about. -/
inductive Item where
  /-- § 43.21(a)(2): "anything tangible that is capable of being used or adapted to
  arouse interest", not "an actual three dimensional obscene device". -/
  | material (w : Work)
  /-- (a)(7): "a device including a dildo or artificial vagina, designed or marketed
  as useful primarily for the stimulation of human genital organs". -/
  | device (designedOrMarketedForStimulation : Bool)
  /-- (a)(3): "a play, motion picture, dance, or other exhibition performed before
  an audience". -/
  | performance (w : Work)
  deriving DecidableEq, Repr

/-- "any obscene material or obscene device" -/
def Item.obsceneMaterialOrDevice : Item → Bool
  | .material w => w.obscene
  | .device d => d
  | .performance _ => false

inductive ObscenityConduct where
  /-- Promotes or wholesale promotes: does, offers or agrees to the dealing. -/
  | deals (d : Deal)
  /-- "possesses with intent to" promote or wholesale promote. -/
  | possessesWithIntent (d : Deal)
  /-- "produces, presents, or directs". (c)(2) -/
  | producesPresentsOrDirects
  /-- "participates in a portion thereof that is obscene or that contributes to its
  obscenity". (c)(2) -/
  | participates (portionObscene contributesToObscenity : Bool)
  deriving DecidableEq, Repr

/-- The purposes of (g). -/
inductive Purpose where
  | medical | psychiatric | judicial | legislative | lawEnforcement | other
  deriving DecidableEq, Repr

structure ObscenityCase where
  item : Item
  conduct : ObscenityConduct
  /-- "knowing its content and character". (a), (c) -/
  knowsContentAndCharacter : Bool
  /-- (g), where the purpose is bona fide. -/
  bonaFidePurpose : Purpose := .other
  deriving DecidableEq, Repr

/-- § 43.23(a): "wholesale promotes or possesses with intent to wholesale promote
any obscene material or obscene device". -/
def offense43A (c : ObscenityCase) : Bool :=
  c.knowsContentAndCharacter && c.item.obsceneMaterialOrDevice &&
    match c.conduct with
    | .deals d | .possessesWithIntent d => d.wholesalePromotes
    | _ => false

/-- (c)(1): "promotes or possesses with intent to promote any obscene material or
obscene device". -/
def offense43C1 (c : ObscenityCase) : Bool :=
  c.knowsContentAndCharacter && c.item.obsceneMaterialOrDevice &&
    match c.conduct with
    | .deals d | .possessesWithIntent d => d.promotes
    | _ => false

/-- (c)(2): "produces, presents, or directs an obscene performance or participates
in a portion thereof that is obscene or that contributes to its obscenity". -/
def offense43C2 (c : ObscenityCase) : Bool :=
  c.knowsContentAndCharacter &&
    match c.item with
    | .performance w => w.obscene &&
      match c.conduct with
      | .producesPresentsOrDirects => true
      | .participates obscenePortion contributes => obscenePortion || contributes
      | _ => false
    | _ => false

/-- (g): an affirmative defense for "the person who possesses or promotes material
or a device" for "a bona fide medical, psychiatric, judicial, legislative, or law
enforcement purpose". It does not speak of performances. -/
def affirmativeDefense43 (c : ObscenityCase) : Bool :=
  c.bonaFidePurpose != .other &&
    match c.item, c.conduct with
    | .material _, .deals _ | .material _, .possessesWithIntent _ => true
    | .device _, .deals _ | .device _, .possessesWithIntent _ => true
    | _, _ => false

/-- The person a visual depiction shows, as (h)(1)–(3) sorts it. -/
inductive Depicted where
  /-- (h)(1): "a child younger than 18 years of age at the time the image of the
  child was made": the age then. -/
  | actualPerson (ageWhenImageMade : Nat)
  /-- (h)(2): "an image that to a reasonable person would be virtually
  indistinguishable from the image of a child younger than 18". -/
  | image (virtuallyIndistinguishable : Bool)
  /-- (h)(3), (i): an image "created, adapted, or modified to be the image of" a
  person "recognizable as an actual person", with the age when the depiction was
  made and the age in any source image. -/
  | identifiable (recognizable : Bool) (ageWhenCreated ageInImageUsed : Option Nat)
  deriving DecidableEq, Repr

/-- (i): "identifiable child". -/
def identifiableChild (recognizable : Bool) (ageWhenCreated ageInImageUsed : Option Nat) : Bool :=
  recognizable && (ageWhenCreated.any (· < 18) || ageInImageUsed.any (· < 18))

/-- (j): the state "is not required to prove the actual identity of an
identifiable child". `Depicted.identifiable` has no name to prove. -/
def stateMustProveIdentity : Bool := false

def Depicted.childUnderH : Depicted → Bool
  | .actualPerson age => age < 18
  | .image indistinguishable => indistinguishable
  | .identifiable r c u => identifiableChild r c u

/-- One visual depiction in the material of an activity "described by Section
43.21(a)(1)(B)", and who engages in it. -/
structure VisualDepiction where
  activity : Depiction
  person : Depicted
  deriving DecidableEq, Repr

/-- (h): "obscene material that is the subject of the offense visually depicts"
such activities "engaged in by" one of (1)–(3). Devices and performances are not
"obscene material". **A choice:** "activities described by" § 43.21(a)(1)(B)
takes in that paragraph's "patently offensive", so the child's depiction must
itself be patently offensive (`CaseLaw.offensiveChildDepiction`). -/
def increasedUnderH (item : Item) (shown : List VisualDepiction) : Bool :=
  match item with
  | .material w => w.obscene && shown.any fun v => v.activity.describedByB && v.person.childUnderH
  | _ => false

/-- The offenses the facts make out, each with its grade before (h): (b) "a state
jail felony" for (a), (d) "a Class A misdemeanor" for (c). -/
inductive ObscenityOffense where
  | wholesale | promotionOrPerformance
  deriving DecidableEq, Repr

def obscenityOffenses (c : ObscenityCase) : List ObscenityOffense :=
  if affirmativeDefense43 c then [] else
    (if offense43A c then [.wholesale] else []) ++
      (if offense43C1 c || offense43C2 c then [.promotionOrPerformance] else [])

/-- The grade of one offense on the day it was committed. (h) was added for
offenses on or after September 1, 2003 (H.B. 236, 78th): (a) to a third degree
felony, (c) to a state jail felony. H.B. 8 (83rd) made both second degree for
offenses on or after September 1, 2013. `none` before September 1, 1994. -/
def grade43On (d : Day) (o : ObscenityOffense) (underH : Bool) : Option Grade :=
  if d < date 1994 9 1 then none
  else if underH && date 2013 9 1 ≤ d then some .second
  else if underH && date 2003 9 1 ≤ d then
    some (match o with | .wholesale => .third | .promotionOrPerformance => .stateJail)
  else some (match o with | .wholesale => .stateJail | .promotionOrPerformance => .classA)

/-- (b), (d) and (h): every offense the facts make out, with its grade on the day.
Where (a) and (c) both fit, both are listed: the text does not merge them
(`a_is_also_c`). -/
def obscenityGrades (d : Day) (c : ObscenityCase) (shown : List VisualDepiction) :
    List (ObscenityOffense × Option Grade) :=
  (obscenityOffenses c).map fun o => (o, grade43On d o (increasedUnderH c.item shown))

/-- (e): the text presumes "knowledge of its content and character" of one who
promotes or wholesale promotes "or possesses the same with intent to" do so "in
the course of his business". **A choice:** "in the course of his business"
qualifies both (`CaseLaw.businessClause`). -/
def knowledgePresumedByText (c : ObscenityCase) (inCourseOfBusiness : Bool) : Bool :=
  inCourseOfBusiness && c.item.obsceneMaterialOrDevice &&
    match c.conduct with
    | .deals d | .possessesWithIntent d => d.promotes || d.wholesalePromotes
    | _ => false

/-- Whether knowledge can go to the jury. **A choice:** (e)'s presumption is not
used, because the Court of Criminal Appeals held it unconstitutional in *Davis v.
State*, 658 S.W.2d 572 (Tex. Crim. App. 1983), which is recounted in *Green v.
State*, 893 S.W.2d 536 (`CaseLaw.knowledgePresumption`). -/
def knowledgeForJury (evidenceOfKnowledge : Bool) : Bool := evidenceOfKnowledge

/-- (f): "six or more obscene devices or identical or similar obscene articles"
raise a presumption of "intent to promote". **A choice:** the devices need not be
alike; the articles must be (`CaseLaw.sixOrMore`). -/
def intentPresumed (obsceneDevices alikeObsceneArticles : Nat) : Bool :=
  6 ≤ obsceneDevices || 6 ≤ alikeObsceneArticles

/-- Whether intent to promote goes to the jury: on evidence, or on the facts
raising (f)'s presumption, which the jury may but need not accept (§ 2.05(a)). -/
def intentForJury (evidenceOfIntent : Bool) (devices articles : Nat) : Bool :=
  evidenceOfIntent || intentPresumed devices articles

private def filth : Work := { appealsToPrurient := true, depictions := [⟨.ultimateSexualAct, true⟩] }
private def shipment : ObscenityCase :=
  { item := .material filth, conduct := .deals ⟨.sell, true⟩, knowsContentAndCharacter := true }

#guard filth.obscene && !{ filth with seriousValue := [.artistic] }.obscene
#guard !{ filth with appealsToPrurient := false }.obscene
#guard !{ filth with depictions := [⟨.ultimateSexualAct, false⟩] }.obscene
#guard offense43A shipment && offense43C1 shipment
#guard !offense43A { shipment with conduct := .deals ⟨.sell, false⟩ }
#guard !offense43A { shipment with conduct := .deals ⟨.give, true⟩ }
#guard offense43C1 { shipment with conduct := .deals ⟨.lend, false⟩ }
#guard offense43C1 { shipment with item := .device true, conduct := .possessesWithIntent ⟨.sell, false⟩ }
#guard !offense43C1 { shipment with knowsContentAndCharacter := false }
#guard offense43C2 { shipment with item := .performance filth, conduct := .participates false true }
#guard !offense43C2 { shipment with item := .performance filth, conduct := .participates false false }
#guard !offense43C1 { shipment with item := .performance filth }
#guard obscenityOffenses shipment == [.wholesale, .promotionOrPerformance]
#guard obscenityOffenses { shipment with bonaFidePurpose := .lawEnforcement } == []
#guard affirmativeDefense43 { shipment with bonaFidePurpose := .medical }
#guard !affirmativeDefense43 { shipment with item := .performance filth,
                                             conduct := .producesPresentsOrDirects,
                                             bonaFidePurpose := .medical }
#guard identifiableChild true (some 17) none && identifiableChild true (some 30) (some 12)
#guard !identifiableChild true (some 18) none && !identifiableChild false (some 10) none
#guard increasedUnderH (.material filth) [⟨⟨.masturbation, true⟩, .actualPerson 17⟩]
#guard !increasedUnderH (.material filth) [⟨⟨.masturbation, true⟩, .actualPerson 18⟩]
-- The choice: a listed activity not itself found patently offensive.
#guard !increasedUnderH (.material filth) [⟨⟨.masturbation, false⟩, .actualPerson 10⟩]
#guard increasedUnderH (.material filth) [⟨⟨.masturbation, true⟩, .image true⟩]
#guard increasedUnderH (.material filth) [⟨⟨.sadism, true⟩, .identifiable true none (some 9)⟩]
#guard !increasedUnderH (.performance filth) [⟨⟨.masturbation, true⟩, .actualPerson 17⟩]
#guard grade43On (date 2013 9 1) .wholesale true == some .second
#guard grade43On (date 2013 8 31) .wholesale true == some .third
#guard grade43On (date 2013 8 31) .promotionOrPerformance true == some .stateJail
#guard grade43On (date 2003 8 31) .promotionOrPerformance true == some .classA
#guard grade43On (date 2026 1 1) .wholesale false == some .stateJail
#guard !stateMustProveIdentity
#guard obscenityGrades (date 2026 1 1) shipment [] ==
  [(.wholesale, some .stateJail), (.promotionOrPerformance, some .classA)]
#guard obscenityGrades (date 2026 1 1) shipment [⟨⟨.masturbation, true⟩, .actualPerson 12⟩] ==
  [(.wholesale, some .second), (.promotionOrPerformance, some .second)]
#guard knowledgePresumedByText shipment true && !knowledgePresumedByText shipment false
#guard !knowledgeForJury false && knowledgeForJury true
#guard intentPresumed 6 0 && intentPresumed 0 6 && !intentPresumed 5 5
#guard intentForJury true 0 0 && intentForJury false 6 0 && !intentForJury false 5 0

/-- **Every wholesale promotion is a promotion.** -/
theorem wholesale_is_promotion (d : Deal) (h : d.wholesalePromotes = true) : d.promotes = true := by
  obtain ⟨v, r⟩ := d
  cases v <;> simp_all [Deal.wholesalePromotes, Deal.promotes, Verb.wholesaleListed]

/-- **So one set of facts meets (a) and (c), with two grades.** -/
theorem a_is_also_c (c : ObscenityCase) (h : offense43A c = true) : offense43C1 c = true := by
  simp only [offense43A, offense43C1, Bool.and_eq_true] at h ⊢
  refine ⟨h.1, ?_⟩
  have h2 := h.2
  revert h2
  cases c.conduct <;> intro h2 <;> first
    | exact wholesale_is_promotion _ h2
    | exact absurd h2 (by simp)

/-- **(h) never lowers a grade.** -/
theorem h_never_lowers (d : Day) (o : ObscenityOffense) (g g' : Grade)
    (h : grade43On d o false = some g) (h' : grade43On d o true = some g') : g ≤ g' := by
  unfold grade43On at h h'
  by_cases c0 : d < date 1994 9 1
  · simp [c0] at h
  · simp only [c0, ite_false, Bool.false_and, Bool.false_eq_true, Bool.true_and,
      decide_eq_true_eq] at h h'
    injection h with h
    subst h
    split at h'
    · injection h' with h'; subst h'; cases o <;> decide
    · split at h'
      · injection h' with h'; subst h'; cases o <;> decide
      · injection h' with h'; subst h'; exact Nat.le_refl _

/-! ## 5. § 47.03: gambling promotion -/

/-- What is won or lost. § 47.01(9) -/
inductive Stake where
  | benefit
  /-- "an unrecorded and immediate right of replay not exchangeable for value" -/
  | unrecordedImmediateReplay
  deriving DecidableEq, Repr

/-- § 47.01(9): "any benefit", but not such a replay. -/
def Stake.isThingOfValue (v : Stake) : Bool := v == .benefit

/-- The exclusions of § 47.01(1)(A)–(C). -/
inductive BetExclusion where
  /-- (A): "contracts of indemnity or guaranty, or life, health, property, or
  accident insurance". -/
  | indemnityOrInsurance
  /-- (B): a prize "to the actual contestants in a bona fide contest" of "skill,
  speed, strength, or endurance or to the owners of" animals or craft entered. -/
  | contestantOrOwnerPrize
  /-- (C): merchandise offered by the proprietor of a bona fide carnival contest
  at a carnival of a listed nonprofit group, its value in cents, and whether the
  one to receive it is the one who performs the contest. -/
  | carnivalPrize (value : Cents) (toPerformer : Bool)
  | none
  deriving DecidableEq, Repr

structure Agreement where
  stake : Stake := .benefit
  /-- "solely or partially by chance" -/
  byChance : Bool := true
  exclusion : BetExclusion := .none
  deriving DecidableEq, Repr

/-- § 47.01(1)(A)–(C). The carnival prize is excluded at "a value not greater than
$25". -/
def BetExclusion.applies : BetExclusion → Bool
  | .indemnityOrInsurance | .contestantOrOwnerPrize => true
  | .carnivalPrize v toPerformer => v ≤ 25_00 && toPerformer
  | .none => false

/-- § 47.01(1): "an agreement to win or lose something of value solely or
partially by chance". -/
def Agreement.isBet (a : Agreement) : Bool :=
  a.stake.isThingOfValue && a.byChance && !a.exclusion.applies

/-- A bet or an offer to bet that someone handled. -/
structure Wager where
  agreement : Agreement := {}
  /-- When, in minutes from any fixed start. -/
  minute : Nat
  amount : Cents
  received : Bool := false
  recorded : Bool := false
  forwarded : Bool := false
  deriving DecidableEq, Repr

/-- "to receive and record or to forward". § 47.01(2)(A)–(B) -/
def Wager.handled (w : Wager) : Bool := (w.received && w.recorded) || w.forwarded

/-- The handled bets in the 24 hours that begin with `w`. **A choice:** "a period
of 24 hours" takes in its first minute and not the same minute a day later
(`CaseLaw.twentyFourHours`). -/
def period (ws : List Wager) (w : Wager) : List Wager :=
  ws.filter fun v => v.agreement.isBet && v.handled && w.minute ≤ v.minute && v.minute < w.minute + 1440

/-- § 47.01(2)(A): "more than five bets or offers to bet in a period of 24 hours". -/
def bookmakingA (ws : List Wager) : Bool := ws.any fun w => 5 < (period ws w).length

/-- (2)(B): "bets or offers to bet totaling more than $1,000 in a period of 24
hours". One bet can be enough (Gov't Code § 311.012(b)). -/
def bookmakingB (ws : List Wager) : Bool :=
  ws.any fun w => 1_000_00 < ((period ws w).map (·.amount)).sum

/-- (2)(C): "a scheme by three or more persons to receive, record, or forward a bet
or an offer to bet". `schemers` is the number in such a scheme. -/
def bookmakingC (schemers : Nat) : Bool := 3 ≤ schemers

/-- A use of a property. § 47.01(3) -/
inductive PlaceUse where
  | makingOrSettlingBets | bookmaking | conductingLottery | playingGamblingDevices | other
  deriving DecidableEq, Repr

/-- § 47.01(3): property "one of the uses of which is" a listed one. -/
def gamblingPlace (uses : List PlaceUse) : Bool := uses.any (· != .other)

/-- What the entrants gave for a chance. -/
inductive Given where
  /-- They "paid or promised consideration". § 47.01(7) -/
  | paidOrPromised
  /-- Nothing but "opening or making a deposit in a savings account or other
  savings program subject to a savings promotion raffle under Chapter 280,
  Finance Code", which "does not constitute consideration". § 47.11 -/
  | savingsRaffleDeposit
  | nothing
  deriving DecidableEq, Repr

/-- § 47.01(7): "prizes are distributed by chance among persons who have paid or
promised consideration for a chance to win anything of value", whatever the
scheme is called. -/
structure Scheme where
  prizes : Nat
  byChance : Bool
  entrantsGave : Given
  deriving DecidableEq, Repr

def Scheme.isLottery (s : Scheme) : Bool :=
  1 ≤ s.prizes && s.byChance && s.entrantsGave == .paidOrPromised

/-- What a chance is sold on. (a)(4) -/
inductive ChanceOn where
  /-- "the partial or final result of or ... the margin of victory in any game or
  contest" -/
  | gameResultOrMargin
  /-- "the performance of any participant in any game or contest" -/
  | participantPerformance
  /-- "the result of any political nomination, appointment, or election" -/
  | politicalResult
  /-- "the degree of success of any nominee, appointee, or candidate" -/
  | candidateSuccess
  | other
  deriving DecidableEq, Repr

/-- The lottery acts of (a)(5). -/
inductive LotteryAct where
  /-- "sets up or promotes any lottery" -/
  | setsUpOrPromotes
  /-- "sells or offers to sell" a "card, stub, ticket, check, or other device
  designed to serve as evidence of participation in any lottery" -/
  | sellsOrOffersToSell
  /-- "knowingly possesses for transfer" one -/
  | possessesForTransfer
  /-- "transfers" one -/
  | transfers
  deriving DecidableEq, Repr

inductive Promotion where
  /-- (a)(1): "operates or participates in the earnings of a gambling place". -/
  | gamblingPlaceInterest (uses : List PlaceUse) (operates sharesEarnings : Bool)
  /-- (a)(2): "engages in bookmaking". -/
  | bookmaking (wagers : List Wager) (schemers : Nat)
  /-- (a)(3): "for gain, becomes a custodian of anything of value bet or offered to
  be bet". `under` is the agreement under which the thing is bet or offered to be
  bet, `none` if there is none. § 47.01(1), (9) say whether it is a bet. -/
  | custodian (forGain : Bool) (under : Option Agreement)
  /-- (a)(4): "sells chances on" the listed results. It says nothing of gain. -/
  | sellsChances (on : ChanceOn)
  /-- (a)(5). `device` says the card or ticket is designed to show participation. -/
  | lottery (forGain : Bool) (scheme : Scheme) (act : LotteryAct) (device : Bool)
  deriving DecidableEq, Repr

/-- § 47.03(a)(1)–(5). **A choice:** the "for gain" that opens (5) governs every
act in it (`CaseLaw.forGainInLottery`). -/
def promotionAct : Promotion → Bool
  | .gamblingPlaceInterest uses operates shares => gamblingPlace uses && (operates || shares)
  | .bookmaking ws n => bookmakingA ws || bookmakingB ws || bookmakingC n
  | .custodian forGain under => forGain && under.any (·.isBet)
  | .sellsChances on => on != .other
  | .lottery forGain s act device =>
    forGain && s.isLottery && (act == .setsUpOrPromotes || device)

/-- Who authorized a necessary incident of the state lottery. (a)(3)(A)–(C) of
§ 47.09, as S.B. 3070 (2025) names them. -/
inductive LotteryAuthority where
  | chapter466 | departmentOfLicensing | executiveDirector | other
  deriving DecidableEq, Repr

/-- § 47.09(a): the conduct's authority. -/
inductive Authority where
  /-- (1)(A)–(C): Occupations Code chapters 2001 (bingo), 2002, 2004 (raffles). -/
  | occupationsChapter2001 | occupationsChapter2002 | occupationsChapter2004
  /-- (1)(D): the Texas Racing Act. -/
  | racingAct
  /-- (1)(E) -/
  | financeCodeChapter280
  /-- (2): "consisted entirely of participation in the state lottery". -/
  | stateLotteryParticipation
  /-- (3): "a necessary incident to the operation of the state lottery" and
  "directly or indirectly authorized by" the one named. -/
  | lotteryIncident (necessary : Bool) (by_ : LotteryAuthority)
  | none
  deriving DecidableEq, Repr

/-- § 47.09(a): a defense to prosecution under chapter 47. -/
def authorized : Authority → Bool
  | .lotteryIncident necessary who => necessary && who != .other
  | .none => false
  | _ => true

structure PromotionCase where
  act : Promotion
  /-- "intentionally or knowingly". (a) -/
  mental : Culpability := .intentional
  authority : Authority := .none
  deriving DecidableEq, Repr

/-- § 47.03(a)–(b), with § 47.09(a): "a Class A misdemeanor". -/
def grade4703 (c : PromotionCase) : Option Grade :=
  if c.mental.proves .knowing && promotionAct c.act && !authorized c.authority then some .classA
  else none

private def bet (m : Nat) (a : Cents) : Wager := { minute := m, amount := a, forwarded := true }

#guard ({} : Agreement).isBet && !{ stake := .unrecordedImmediateReplay : Agreement }.isBet
#guard !{ byChance := false : Agreement }.isBet
#guard !{ exclusion := .carnivalPrize 25_00 true : Agreement }.isBet
#guard { exclusion := .carnivalPrize 25_01 true : Agreement }.isBet
#guard !bookmakingA ((List.range 5).map fun i => bet i 1_00)
#guard bookmakingA ((List.range 6).map fun i => bet i 1_00)
#guard !bookmakingA ([bet 1440 1_00] ++ (List.range 5).map fun i => bet i 1_00)
#guard bookmakingA ([bet 1439 1_00] ++ (List.range 5).map fun i => bet i 1_00)
#guard !bookmakingB [bet 0 1_000_00] && bookmakingB [bet 0 1_000_01]
#guard bookmakingB [bet 0 600_00, bet 100 600_00] && !bookmakingB [bet 0 600_00, bet 1440 600_00]
#guard !bookmakingB [{ minute := 0, amount := 5_000_00, received := true }]
#guard bookmakingB [{ minute := 0, amount := 5_000_00, received := true, recorded := true }]
#guard bookmakingC 3 && !bookmakingC 2
#guard gamblingPlace [.other, .playingGamblingDevices] && !gamblingPlace [.other]
#guard promotionAct (.gamblingPlaceInterest [.bookmaking] false true)
#guard !promotionAct (.gamblingPlaceInterest [.bookmaking] false false)
#guard !promotionAct (.custodian false (some {})) && promotionAct (.custodian true (some {}))
#guard !promotionAct (.custodian true none)
#guard !promotionAct (.custodian true (some { exclusion := .contestantOrOwnerPrize }))
#guard !promotionAct (.custodian true (some { stake := .unrecordedImmediateReplay }))
#guard promotionAct (.sellsChances .politicalResult)
#guard promotionAct (.lottery true ⟨1, true, .paidOrPromised⟩ .setsUpOrPromotes false)
#guard !promotionAct (.lottery true ⟨1, true, .nothing⟩ .setsUpOrPromotes false)
#guard !promotionAct (.lottery true ⟨1, true, .savingsRaffleDeposit⟩ .setsUpOrPromotes false)
#guard !promotionAct (.lottery false ⟨1, true, .paidOrPromised⟩ .transfers true)
#guard !promotionAct (.lottery true ⟨1, true, .paidOrPromised⟩ .transfers false)
#guard grade4703 { act := .sellsChances .gameResultOrMargin } == some .classA
#guard grade4703 { act := .sellsChances .gameResultOrMargin, mental := .reckless } == none
#guard grade4703 { act := .sellsChances .gameResultOrMargin, authority := .occupationsChapter2002 } == none
#guard authorized (.lotteryIncident true .chapter466) && !authorized (.lotteryIncident false .chapter466)
#guard !authorized (.lotteryIncident true .other)

/-- **An authorized act is no offense, whatever it is.** -/
theorem authorized_never_offense (c : PromotionCase) (h : authorized c.authority = true) :
    grade4703 c = none := by
  simp [grade4703, h]

/-- **A scheme of three or more is bookmaking with no bet counted at all.** -/
theorem scheme_needs_no_volume (n : Nat) (h : 3 ≤ n) : promotionAct (.bookmaking [] n) = true := by
  simp [promotionAct, bookmakingA, bookmakingB, bookmakingC, h]

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.PE, "21.08"), (.PE, "21.12"), (.PE, "21.01"), (.PE, "33.021"), (.PE, "6.02"),
   (.ED, "21.003"), (.PE, "43.21"), (.PE, "43.23"), (.PE, "2.05"),
   (.PE, "47.01"), (.PE, "47.03"), (.PE, "47.09"), (.PE, "47.11"), (.PE, "1.05"), (.GV, "311.012")]

#guard citesExist cites

/-! ## Questions the text leaves open -/

namespace CaseLaw

/-- `Exposure.aboutPresence`. *Ex parte Amador*, 326 S.W.3d 202 (Tex. Crim. App.
2010), says in passing that the offense "requires the presence of a person";
that case did not turn on it. -/
def anotherMustBePresent : OpenQuestion where
  sections := [(.PE, "21.08")]
  question := "Must another person in fact be present, or is it enough that the actor is reckless \
    about whether one is?"
  assumed := "Recklessness is enough: § 21.08(a) asks that the actor be 'reckless about whether \
    another is present'."

/-- `grade2108`. -/
def committedWithPriors : OpenQuestion where
  sections := [(.PE, "21.08")]
  question := "Where § 21.08(b)(3) and (b)(1) or (2) all fit the actor, which grade is the offense?"
  assumed := "The highest: a third degree felony under (b)(3)."

/-- `SchoolCase.mental`, `offenseA1`. -/
def mentalState : OpenQuestion where
  sections := [(.PE, "21.12"), (.PE, "6.02")]
  question := "§ 21.12 names no culpable mental state for (a)(1). Is one required, and does \
    recklessness suffice?"
  assumed := "Yes: intent, knowledge or recklessness (§ 6.02(c)). Ex parte Shaw, 204 S.W.3d 9, \
    16 (Tex. App.—Texarkana 2006, pet. ref'd), said so of § 21.12 in passing, on a due-process \
    claim it held not cognizable; Ex parte Morales (Tex. App.—Austin 2006, pet. ref'd) assumed, \
    on the State's concession, intent or knowledge as to enrollment."

/-- `offenseA3`. -/
def onlinePosition : OpenQuestion where
  sections := [(.PE, "21.12")]
  question := "Under § 21.12(a)(3), with a person 'described by Subdivision (2)(A) or (B)', must \
    the employee also hold a position described by Education Code § 21.003(a) or (b)?"
  assumed := "No: the words take the persons (2)(A) and (B) describe, not the position (2) asks of \
    the employee."

/-- `onlineAct`. -/
def onlineElements : OpenQuestion where
  sections := [(.PE, "21.12"), (.PE, "33.021")]
  question := "Which elements of § 33.021 are part of the 'conduct described by Section 33.021' in \
    § 21.12(a)(3): the intent of (b) and (c), the actor's age, the defenses of (e)?"
  assumed := "The conduct with its stated intent and mental state; not the minor's or actor's age, \
    and not the § 33.021(e) defenses."

/-- `contactFormer`. -/
def formerContact : OpenQuestion where
  sections := [(.PE, "21.01"), (.PE, "21.12")]
  question := "Before September 1, 2021, was it 'sexual contact' under § 21.12 for the other \
    person to touch the employee's anus, breast or genitals?"
  assumed := "Not modelled as contact: only the employee's touching of the other person's part."

/-- `affirmativeDefense2112`. -/
def defenseUnenrolled : OpenQuestion where
  sections := [(.PE, "21.12")]
  question := "Are the defenses of § 21.12(b-1), which speak of 'the enrolled person', open where \
    the other person is a student participant under (a)(2)(B) who is not enrolled?"
  assumed := "No."

/-- `Position.described`. -/
def positionOutsideDistrict : OpenQuestion where
  sections := [(.PE, "21.12"), (.ED, "21.003")]
  question := "§ 21.003 describes positions held in employment 'by a school district'. Does \
    § 21.12(a)(2) reach the same position at a private school?"
  assumed := "Yes: the kind of position counts, whoever the employer is."

/-- `notMoreThanThreeYearsOlder`. -/
def threeYearsOlder : OpenQuestion where
  sections := [(.PE, "21.12")]
  question := "Is 'not more than three years older than the enrolled person' measured from birth \
    day to birth day, or in completed years of age?"
  assumed := "Birth day to birth day: a day over three years is more."

/-- `beganBeforeEmployment`. *Toledo v. State*, 519 S.W.3d 273, paraphrases it as
employment "at the school that the student attends", in passing. -/
def whichEmployment : OpenQuestion where
  sections := [(.PE, "21.12")]
  question := "§ 21.12(b-1)(2) asks for a relationship begun before 'the actor's employment at a \
    public or private primary or secondary school'. Is that the first such employment, or the one \
    held at the time of the offense?"
  assumed := "The first: the words say 'a' school."

/-- `Deal.wholesalePromotes`. -/
def purposeOfResale : OpenQuestion where
  sections := [(.PE, "43.21"), (.PE, "43.23")]
  question := "Does 'for purpose of resale' in § 43.21(a)(6) qualify every act listed, or only an \
    offer or agreement to do one?"
  assumed := "Every act listed."

/-- `knowledgePresumedByText`. -/
def businessClause : OpenQuestion where
  sections := [(.PE, "43.23")]
  question := "In § 43.23(e), does 'in the course of his business' qualify promoting as well as \
    possessing with intent to promote?"
  assumed := "Both."

/-- `knowledgeForJury`. -/
def knowledgePresumption : OpenQuestion where
  sections := [(.PE, "43.23")]
  question := "May § 43.23(e)'s presumption of knowledge still be used?"
  assumed := "No: Davis v. State, 658 S.W.2d 572 (Tex. Crim. App. 1983), held it \
    unconstitutional. That opinion is not on disk, so no ruling is recorded."

/-- `intentPresumed`. -/
def sixOrMore : OpenQuestion where
  sections := [(.PE, "43.23")]
  question := "In § 43.23(f), does 'identical or similar' qualify the six devices, or only the \
    articles, and may devices and articles be added together?"
  assumed := "Only the articles, and the two are counted apart."

/-- `increasedUnderH`. -/
def offensiveChildDepiction : OpenQuestion where
  sections := [(.PE, "43.23"), (.PE, "43.21")]
  question := "Does § 43.23(h), by 'activities described by Section 43.21(a)(1)(B)', require the \
    depiction of the child to be patently offensive, or is it enough that it shows an activity \
    listed there, in material that is obscene?"
  assumed := "The child's depiction must be patently offensive."

/-- `period`. -/
def twentyFourHours : OpenQuestion where
  sections := [(.PE, "47.01"), (.PE, "47.03")]
  question := "Does 'a period of 24 hours' in § 47.01(2) take in a bet made exactly 24 hours after \
    the first?"
  assumed := "No."

/-- `promotionAct`. -/
def forGainInLottery : OpenQuestion where
  sections := [(.PE, "47.03")]
  question := "Does 'for gain' in § 47.03(a)(5) govern selling, possessing and transferring lottery \
    tickets, or only setting up or promoting a lottery?"
  assumed := "Every act in (5)."

theorem anotherMustBePresent_settled : Settled anotherMustBePresent := sorry
theorem committedWithPriors_settled : Settled committedWithPriors := sorry
theorem mentalState_settled : Settled mentalState := sorry
theorem onlinePosition_settled : Settled onlinePosition := sorry
theorem onlineElements_settled : Settled onlineElements := sorry
theorem formerContact_settled : Settled formerContact := sorry
theorem defenseUnenrolled_settled : Settled defenseUnenrolled := sorry
theorem positionOutsideDistrict_settled : Settled positionOutsideDistrict := sorry
theorem threeYearsOlder_settled : Settled threeYearsOlder := sorry
theorem whichEmployment_settled : Settled whichEmployment := sorry
theorem purposeOfResale_settled : Settled purposeOfResale := sorry
theorem businessClause_settled : Settled businessClause := sorry

def knowledgePresumption_ruling : Ruling knowledgePresumption where
  citation := "Davis v. State, 658 S.W.2d 572, 580 (Tex. Crim. App. 1983)"
  opinion := 1783180
  court := .highest
  words := "The presumption provided by Section 43.23(e) is constitutionally invalid, and its \
    application to this cause is impermissible because (1) it infringes upon the freedom of \
    expression guaranteed by the First Amendment"
  holding := "No. The presumption of knowledge in § 43.23(e) is constitutionally invalid and may not be \
    applied. The case concerned a film; the court did not separately discuss the \
    obscene-device limb of (e)."
  changed := false
  currency := "§ 43.23 was amended in 1993, 2003 and 2013, but current (e) reads word for word as the (e) \
    Davis quoted, so the holding applies. The State's motion for rehearing was denied with an \
    opinion adhering to the original decision."

theorem sixOrMore_settled : Settled sixOrMore := sorry
theorem offensiveChildDepiction_settled : Settled offensiveChildDepiction := sorry
theorem twentyFourHours_settled : Settled twentyFourHours := sorry
theorem forGainInLottery_settled : Settled forGainInLottery := sorry

end CaseLaw

end TxLaw.Rules.PE.SexualConductObscenityAndGambling
