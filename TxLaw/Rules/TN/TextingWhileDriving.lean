import TxLaw.Rules.Core

/-!
# Transportation Code § 545.4251: electronic messaging while driving

Written from the official text as downloaded (current through the 89th
Legislature, 2025). Modelled: § 545.4251(a)–(f); the limits the subtitle puts on
it, § 542.001 (highways only), § 542.004 (people and equipment working on a
highway) and § 542.404(a)–(b) (doubled fines in a work zone); the definitions it
borrows from § 545.425(a)(1)–(2), § 541.001(1-a) ("operator"), § 541.201(1),
(11), § 541.302(5) ("highway") and § 472.022(e)(2) ("construction or maintenance
work zone"); Penal Code § 1.03(b), § 2.04 (who
proves an affirmative defense), § 12.21 (Class A) and § 12.41 (how a conviction
outside the Penal Code is classified).

Three layers are kept apart, because the text keeps them apart:
* the offense in (b), which by its own words does not reach a vehicle that is
  stopped;
* (d), which says (b) "does not apply" — no offense at all (as §§ 542.001 and
  542.004 also leave none off a highway or during highway work);
* (c), affirmative defenses — the offense is committed, but the defendant who
  proves the defense (Penal Code § 2.04(d), made applicable by § 1.03(b)) is not
  convicted.
Then the punishment: (e) by prior convictions, displaced by (f) on death or
serious bodily injury; either fine range is doubled in a work zone (§ 542.404).

What the text leaves open is stated rather than settled quietly:
* (d)(2) can be read to exempt an FCC licensee's texting while also operating a
  radio, or to exempt only the radio, which (b) never reaches
  (`d2_readings_differ`);
* § 12.41(2) asks whether jail "is affixed to the offense as a possible
  punishment"; read per offense, every § 545.4251 conviction is Class B for
  Subchapter D, read per range applied, a conviction under (e) is Class C
  (`readings_of_12_41_differ`);
* § 542.404(a) speaks of "any written notice to appear issued", which may or may
  not require that one was issued; read here as conditioning only a notice that
  exists (`workZone`, `CaseLaw.noNoticeIssued`).

Recorded choices, each settled by a rule the text supplies:
* (f) says "a fine ... and confinement", but it classifies the offense as "a
  Class A misdemeanor", so by Penal Code § 1.03(b) the Class A punishment of
  § 12.21 applies: fine, confinement, or both (`f_and_reading_rejected`);
* (f) calls the offense Class A, while § 12.41(2) would classify a
  non-Penal-Code conviction carrying jail as Class B; the file takes (f)'s
  specific designation over § 12.41's general rule (`f_class_A_vs_12_41`), as
  the Court of Criminal Appeals reads § 12.41 (Childress v. State, 1990: § 12.41
  is not called into play for an outside offense whose punishment is classified
  in Penal Code terms; `CaseLaw.fGradeFor1241_ruling`);
* the defenses of (c) are tested against the purpose of the use charged
  (`Defense`).

Not modelled: what "portable" means (undefined; taken as a fact); what a "law
enforcement vehicle" is beyond § 541.201(1)(A); whether "stopped" includes a
stop in traffic; (g) (prosecution under other laws), (h) (signs), (i) (no
inspection of the device), (j) (preemption); who must negate (d) (§ 2.02 speaks
only of Penal Code exceptions so labeled); jail terms in days; court costs.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TN.TextingWhileDriving

/-! ## 1. Types -/

/-- The three verbs of (b): "to read, write, or send". **A choice:** one act per
charge; reading a message and then replying is two acts. -/
inductive Act where
  | read | write | send
  deriving DecidableEq, Repr

/-- The conduct charged under (b). -/
structure Conduct where
  /-- An "operator" ("a person who drives or has physical control of a vehicle",
  § 541.001(1-a)) operating a "motor vehicle": "a self-propelled vehicle or a
  vehicle that is propelled by electric power from overhead trolley wires. The
  term does not include an electric bicycle or an electric personal assistive
  mobility device, as defined by Section 551.201" (§ 541.201(11)). So `false` for
  the rider of an e-bike or of such a device. (b) "while operating a motor vehicle" -/
  operatingMotorVehicle : Bool := true
  /-- (b) "unless the vehicle is stopped" -/
  stopped : Bool := false
  /-- The device is "portable". (b), (c); the word is not defined. -/
  portable : Bool := true
  /-- The device "uses a commercial mobile service, as defined by 47 U.S.C.
  Section 332". (a)(2), § 545.425(a)(2) -/
  commercialMobileService : Bool := true
  /-- What the operator did with the message. (b) -/
  act : Act := .read
  /-- The data was read or entered "for the purpose of communicating with
  another person". (a)(1) -/
  toCommunicateWithAnother : Bool := true
  /-- Committed "in the presence of or within the view of a peace officer". (b) -/
  inOfficersView : Bool := true
  /-- Or "established by other evidence". (b) -/
  otherEvidence : Bool := false
  /-- The operation was on a "highway or street": "the width between the boundary
  lines of a publicly maintained way any part of which is open to the public for
  vehicular travel" (§ 541.302(5)). § 542.001 -/
  onHighway : Bool := true
  /-- The person or vehicle was then "engaged in work on a highway"; `false`
  while "traveling to or from that work". § 542.004 -/
  engagedInHighwayWork : Bool := false
  deriving DecidableEq, Repr

/-- Who the operator is, for (d). -/
structure Status where
  /-- Operator of "an authorized emergency or law enforcement vehicle"
  (§ 541.201(1): includes a police vehicle). (d)(1) -/
  emergencyOrLawVehicle : Bool := false
  /-- "while acting in an official capacity". (d)(1) -/
  officialCapacity : Bool := false
  /-- "licensed by the Federal Communications Commission". (d)(2) -/
  fccLicensed : Bool := false
  /-- "while operating a radio frequency device other than a portable wireless
  communication device". (d)(2) -/
  operatingOtherRFDevice : Bool := false
  deriving DecidableEq, Repr

/-- The facts of (c). Each field means the defendant **proved** it by a
preponderance of the evidence (Penal Code § 2.04(d)); a defense raised but not
proved is `false`. **A choice:** (c) says "the operator used a portable wireless
communication device" for the listed purpose; each field states the purpose of
the use charged in `Conduct`, not of some other use of the device at the same
time. Texting while music plays from a tap made at the same moment is not (c)(6). -/
structure Defense where
  /-- "in conjunction with a hands-free device, as defined by Section 545.425"
  (§ 545.425(a)(1): use "without use of either of the operator's hands"). (c)(1) -/
  handsFree : Bool := false
  /-- "to navigate using a global positioning system or navigation system". (c)(2) -/
  navigate : Bool := false
  /-- "to report illegal activity". (c)(3) -/
  reportIllegal : Bool := false
  /-- "summon emergency help". (c)(3) -/
  summonHelp : Bool := false
  /-- "enter information into a software application that provides information
  relating to traffic and road conditions". (c)(3) -/
  trafficApp : Bool := false
  /-- The message was one "the person reasonably believed concerned an
  emergency". (c)(4) -/
  believedEmergency : Bool := false
  /-- The device "was permanently or temporarily affixed to the vehicle". (c)(5) -/
  affixed : Bool := false
  /-- "to relay information in the course of the operator's occupational duties". (c)(5) -/
  occupationalDuties : Bool := false
  /-- Between the operator and "a dispatcher". (c)(5)(A) -/
  withDispatcher : Bool := false
  /-- Between the operator and "a digital network or software application
  service". (c)(5)(B) -/
  withNetwork : Bool := false
  /-- "to activate a function that plays music". (c)(6) -/
  playMusic : Bool := false
  deriving DecidableEq, Repr

/-- What bears on the punishment: what is "shown on the trial of the offense"
((e), (f)) and the work-zone facts of § 542.404(a). -/
structure Trial where
  /-- Prior convictions "of an offense under this section". (e) -/
  priorConvictions : Nat := 0
  /-- "the defendant caused the death or serious bodily injury of another
  person" (Penal Code § 1.07(a)(46)). (f) -/
  causedDeathOrSBI : Bool := false
  /-- § 472.022(e)(2)(A): a portion of a highway or street "where highway
  construction or maintenance is being undertaken, other than mobile operations" -/
  underWork : Bool := false
  /-- § 472.022(e)(2)(B)(i): marked by signs "indicating that it is a construction
  or maintenance work zone" -/
  signsZone : Bool := false
  /-- § 472.022(e)(2)(B)(ii): signs "indicating where the zone begins and ends" -/
  signsBounds : Bool := false
  /-- § 472.022(e)(2)(B)(iii): signs "stating: 'Fines double when workers present.'" -/
  signsDouble : Bool := false
  /-- § 542.404(a): "when workers are present" -/
  workersPresent : Bool := false
  /-- § 542.404(a): "any written notice to appear issued for the offense states on
  its face that workers were present". `none`: no notice was issued; `some b`: one
  was, and `b` says whether it states that. -/
  notice : Option Bool := none
  deriving DecidableEq, Repr

/-- A punishment range. Fines in cents. -/
structure Range where
  /-- The grade the text names, if it names one. **A choice:** for (f) this is
Class A, as (f) says, over § 12.41(2)'s Class B (`f_class_A_vs_12_41`). -/
  grade : Option Grade
  minFine : Cents
  maxFine : Cents
  maxJail : Term
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (a)(2), § 545.425(a)(2), with "portable" from (b): a portable wireless
communication device. -/
def a2 (c : Conduct) : Bool := c.portable && c.commercialMobileService

/-- (a)(1): an "electronic message" is data "read from or entered into a
wireless communication device for the purpose of communicating with another person". -/
def a1 (c : Conduct) : Bool := c.toCommunicateWithAnother

/-- (b), first sentence: the operator "uses a portable wireless communication
device to read, write, or send an electronic message while operating a motor
vehicle unless the vehicle is stopped". Every act of `Act` is one of the three verbs. -/
def b (c : Conduct) : Bool :=
  c.operatingMotorVehicle && a2 c && a1 c && !c.stopped

/-- (b), second sentence: "must be committed in the presence of or within the
view of a peace officer or established by other evidence". -/
def bEvidence (c : Conduct) : Bool := c.inOfficersView || c.otherEvidence

/-- (d)(1): "an operator of an authorized emergency or law enforcement vehicle
using a portable wireless communication device while acting in an official capacity". -/
def d1 (s : Status) : Bool := s.emergencyOrLawVehicle && s.officialCapacity

/-- (d)(2): "an operator who is licensed by the Federal Communications
Commission while operating a radio frequency device other than a portable
wireless communication device". **A choice:** read literally, as exempting the
operator while so operating, whatever else the operator does; see `d2Narrow`. -/
def d2 (s : Status) : Bool := s.fccLicensed && s.operatingOtherRFDevice

/-- The other reading of (d)(2): it exempts only the use of the other device, so
it reaches the charged conduct only if the charged device is not a portable
wireless communication device. -/
def d2Narrow (c : Conduct) (s : Status) : Bool :=
  s.fccLicensed && s.operatingOtherRFDevice && !a2 c

/-- (d): "Subsection (b) does not apply". -/
def d (s : Status) : Bool := d1 s || d2 s

/-- § 542.001: a provision "relating to the operation of a vehicle applies only
to the operation of a vehicle on a highway unless the provision specifically
applies to a different place". § 545.4251 names no other place. -/
def s542_001 (c : Conduct) : Bool := c.onHighway

/-- § 542.004: "This subtitle does not apply to a person, team, motor vehicle, or
other equipment engaged in work on a highway unless the provision is
specifically made applicable". § 545.4251 is not. `true` means the exception
applies. -/
def s542_004 (c : Conduct) : Bool := c.engagedInHighwayWork

/-- An offense is committed: the subtitle reaches the conduct (§§ 542.001,
542.004), (b) is met and (d) does not take it out of (b). -/
def commits (c : Conduct) (s : Status) : Bool := s542_001 c && !s542_004 c && b c && !d s

/-- (c)(1) -/
def c1 (x : Defense) : Bool := x.handsFree
/-- (c)(2) -/
def c2 (x : Defense) : Bool := x.navigate
/-- (c)(3): "to report illegal activity, summon emergency help, or enter
information into a software application" about traffic and road conditions. -/
def c3 (x : Defense) : Bool := x.reportIllegal || x.summonHelp || x.trafficApp
/-- (c)(4): "to read an electronic message that the person reasonably believed
concerned an emergency". Only reading: the verb is "read". -/
def c4 (c : Conduct) (x : Defense) : Bool := c.act == .read && x.believedEmergency
/-- (c)(5): affixed, occupational duties, and "(A) a dispatcher; or (B) a
digital network or software application service". -/
def c5 (x : Defense) : Bool :=
  x.affixed && x.occupationalDuties && (x.withDispatcher || x.withNetwork)
/-- (c)(6) -/
def c6 (x : Defense) : Bool := x.playMusic

/-- (c): some affirmative defense is proved. -/
def c (cd : Conduct) (x : Defense) : Bool :=
  c1 x || c2 x || c3 x || c4 cd x || c5 x || c6 x

/-- Convicted: an offense committed, the second sentence of (b) satisfied, and
no affirmative defense proved. -/
def convicted (cd : Conduct) (s : Status) (x : Defense) : Bool :=
  commits cd s && bEvidence cd && !c cd x

/-- (e), first offense: "a fine of at least $25 and not more than $99". (e)
names no class. -/
def eFirst : Range := { grade := none, minFine := 25_00, maxFine := 99_00, maxJail := .none }

/-- (e), with a prior conviction: "a fine of at least $100 and not more than $200". -/
def eRepeat : Range := { grade := none, minFine := 100_00, maxFine := 200_00, maxJail := .none }

/-- (e): the repeat range if "previously convicted at least one time". -/
def e (t : Trial) : Range := if 1 ≤ t.priorConvictions then eRepeat else eFirst

/-- (f): "a Class A misdemeanor punishable by a fine not to exceed $4,000 and
confinement in jail for a term not to exceed one year". No minimum fine.
**A choice:** the grade is (f)'s Class A, the specific designation, rather than
the Class B that § 12.41(2) assigns in general (`f_class_A_vs_12_41`). The
maximums equal § 12.21's (checked below). -/
def f : Range := { grade := some .classA, minFine := 0, maxFine := 4_000_00, maxJail := .years 1 }

/-- § 472.022(e)(2), by § 542.404(b): a "construction or maintenance work zone"
is (A) under work and (B) marked by all three signs. -/
def zone472 (t : Trial) : Bool := t.underWork && t.signsZone && t.signsBounds && t.signsDouble

/-- § 542.404(a): committed in such a zone "when workers are present and any written
notice to appear issued for the offense states on its face that workers were
present". **A choice:** "any written notice ... issued" conditions only a notice
that exists, so where none was issued (`notice = none`) the fine still doubles
(`CaseLaw.noNoticeIssued`). -/
def workZone (t : Trial) : Bool := zone472 t && t.workersPresent && t.notice != some false

/-- § 542.404(a)(1)–(2): for "an offense under this subtitle", § 545.4251 not
being among those excepted, the minimum and the maximum fine are each "twice"
those outside the zone. Jail and grade are not touched. -/
def s542_404 (t : Trial) (r : Range) : Range :=
  if workZone t then { r with minFine := 2 * r.minFine, maxFine := 2 * r.maxFine } else r

/-- (f) applies "Notwithstanding Subsection (e)"; § 542.404 doubles the fines of
whichever applies, since (f) displaces only (e). -/
def punishment (t : Trial) : Range := s542_404 t (if t.causedDeathOrSBI then f else e t)

/-- A fine within a range. -/
def finePermitted (r : Range) (x : Cents) : Bool := r.minFine ≤ x && x ≤ r.maxFine

/-- A sentence: a fine (cents) and whether jail is imposed (length not modelled). -/
structure Sentence where
  fine : Cents
  jail : Bool
  deriving DecidableEq, Repr

/-- (f), outside a work zone, read with § 12.21: "(1) a fine ...; (2)
confinement ...; or (3) both".
**A choice, settled by the text:** Penal Code § 1.03(b) applies "the punishment
affixed to an offense defined outside this code ... unless the punishment is
classified in accordance with this code"; (f) classifies it ("a Class A
misdemeanor"), so the Class A punishment of § 12.21 applies. A zero fine means
no fine. -/
def fPermitsOrBoth (s : Sentence) : Bool := s.fine ≤ f.maxFine && (0 < s.fine || s.jail)

/-- (f) on its bare words, "a fine ... and confinement": both a (nonzero) fine
and jail in every sentence. Displaced by § 1.03(b) and § 12.21; kept only to show
what that displacement changes. -/
def fPermitsAnd (s : Sentence) : Bool := 0 < s.fine && s.fine ≤ f.maxFine && s.jail

/-- Penal Code § 12.41(2)–(3), for Subchapter D: a non-felony conviction outside
the Penal Code is Class B if "confinement in a jail is affixed to the offense as
a possible punishment", Class C if "punishable by fine only". **A choice:**
classified by the range of the subsection applied to the conviction, not by the
offense as a whole; see `classify1241Offense`. -/
def classify1241 (r : Range) : Grade := if r.maxJail = .none then .classC else .classB

/-- Every range the section affixes to "an offense under this section". -/
def affixedRanges : List Range := [eFirst, eRepeat, f]

/-- The other reading of § 12.41: look at the offense as a whole. (f) affixes
jail to "an offense under this section", so jail is a possible punishment for
the offense, whatever subsection is applied. -/
def classify1241Offense : Grade :=
  if affixedRanges.all (fun r => r.maxJail = .none) then .classC else .classB

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TN, "545.4251"), (.TN, "545.425"), (.TN, "541.001"), (.TN, "541.201"),
   (.TN, "541.302"), (.TN, "551.201"), (.TN, "542.001"), (.TN, "542.004"),
   (.TN, "542.404"), (.TN, "472.022"),
   (.PE, "1.03"), (.PE, "1.07"),
   (.PE, "2.02"), (.PE, "2.04"), (.PE, "12.21"), (.PE, "12.41")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- The two fine ranges of (e) do not overlap, and every first-offense fine is
below every repeat-offense fine. -/
theorem e_ranges_ordered (x y : Nat) (hx : finePermitted eFirst x = true)
    (hy : finePermitted eRepeat y = true) : x < y := by
  simp only [finePermitted, eFirst, eRepeat, Bool.and_eq_true] at hx hy
  have h1 : x ≤ 99_00 := of_decide_eq_true hx.2
  have h2 : 100_00 ≤ y := of_decide_eq_true hy.1
  omega

/-- No fine is permitted in both ranges of (e). -/
theorem e_ranges_disjoint (x : Nat) :
    ¬ (finePermitted eFirst x = true ∧ finePermitted eRepeat x = true) := by
  intro ⟨hx, hy⟩
  have := e_ranges_ordered x x hx hy
  omega

/-- (f) overrides (e) both ways: with death or serious bodily injury, the
number of priors makes no difference; without it, one prior changes the range. -/
theorem injury_overrides_priors (n m : Nat) :
    punishment { priorConvictions := n, causedDeathOrSBI := true }
      = punishment { priorConvictions := m, causedDeathOrSBI := true } ∧
    punishment { priorConvictions := 0 } ≠ punishment { priorConvictions := 1 } := by
  simp [punishment, s542_404, workZone, zone472, e, eFirst, eRepeat]

/-- (f) is a range of its own, not either range of (e), in a work zone or out. -/
theorem f_is_neither_e_range (t : Trial) (h : t.causedDeathOrSBI = true) :
    punishment t ≠ eFirst ∧ punishment t ≠ eRepeat := by
  unfold punishment s542_404
  simp only [h, ite_true]
  split <;> simp [f, eFirst, eRepeat]

/-- **(f) lowers the floor.** (f) sets no minimum fine, and "Notwithstanding
Subsection (e)" displaces (e)'s minimums: a $10 fine is within the range for a
defendant who caused serious bodily injury, and within no range of (e) whatever
the priors. -/
theorem injury_lowers_minimum_fine :
    finePermitted (punishment { causedDeathOrSBI := true }) 10_00 = true ∧
    ∀ n, finePermitted (punishment { priorConvictions := n }) 10_00 = false := by
  refine ⟨by decide, fun n => ?_⟩
  simp only [punishment, s542_404, workZone, zone472, e, Bool.and_self, Bool.false_and,
    Bool.false_eq_true, ite_false]
  split <;> simp [finePermitted, eFirst, eRepeat]

/-- The ceiling only rises: more priors, adding death or serious bodily injury,
or coming within the work-zone rule of § 542.404(a), never lowers the maximum
fine. -/
theorem maxFine_monotone (t t' : Trial) (hp : t.priorConvictions ≤ t'.priorConvictions)
    (hi : t.causedDeathOrSBI = true → t'.causedDeathOrSBI = true)
    (hz : workZone t = true → workZone t' = true) :
    (punishment t).maxFine ≤ (punishment t').maxFine := by
  have base : (if t.causedDeathOrSBI then f else e t).maxFine
      ≤ (if t'.causedDeathOrSBI then f else e t').maxFine := by
    unfold e
    by_cases h1 : 1 ≤ t.priorConvictions <;> by_cases h2 : 1 ≤ t'.priorConvictions <;>
      cases h : t.causedDeathOrSBI <;> cases h' : t'.causedDeathOrSBI <;>
      simp_all [f, eFirst, eRepeat] <;> omega
  unfold punishment s542_404
  cases h : workZone t <;> cases h' : workZone t' <;>
    simp only [Bool.false_eq_true, ite_false, ite_true]
  · exact base
  · exact Nat.le_trans base (Nat.le_mul_of_pos_left _ (by decide))
  · simp [h, h'] at hz
  · exact Nat.mul_le_mul_left 2 base

-- Transcription check: (f)'s maximums are those of § 12.21 as recorded in `Core`.
example : f.maxFine = maxFine .classA * 100 ∧ f.maxJail = maxConfinement .classA := by
  simp [f, maxFine, maxConfinement]

/-- **(f) and § 12.41 name different classes.** (f) says "a Class A
misdemeanor"; § 12.41(2) classifies, for Subchapter D, a non-Penal-Code
conviction for which jail is possible as Class B. The specific designation in
(f) controls under the specific-over-general rule, so this is a recorded choice
(see `f`), not a defect. -/
theorem f_class_A_vs_12_41 :
    (punishment { causedDeathOrSBI := true }).grade = some .classA ∧
    classify1241 (punishment { causedDeathOrSBI := true }) = .classB := by
  decide

/-- On the per-range reading (**a choice**, see `classify1241`), a conviction
under (e) is fine-only, so § 12.41(3) makes it Class C, whatever the priors. -/
theorem e_is_class_C_for_12_41 (n : Nat) :
    classify1241 (punishment { priorConvictions := n }) = .classC := by
  simp only [punishment, s542_404, workZone, zone472, e, Bool.and_self, Bool.false_and,
    Bool.false_eq_true, ite_false]
  split <;> rfl

/-- **§ 12.41 gives two answers for a plain first conviction.** Read per range
applied, a first-offense (e) conviction is Class C; read per offense, jail is
"affixed to the offense" by (f), so the same conviction is Class B. -/
theorem readings_of_12_41_differ :
    classify1241 (punishment {}) = .classC ∧ classify1241Offense = .classB := by
  decide

/-- **The bare "and" of (f) is displaced, not a second answer.** Read alone it
would forbid a fine without jail and jail without a fine; § 1.03(b) applies the
Class A punishment of § 12.21 instead, which allows both. -/
theorem f_and_reading_rejected :
    fPermitsOrBoth { fine := 500_00, jail := false } = true ∧
    fPermitsAnd { fine := 500_00, jail := false } = false ∧
    fPermitsOrBoth { fine := 0, jail := true } = true ∧
    fPermitsAnd { fine := 0, jail := true } = false := by
  decide

/-- **An affirmative defense is not non-application.** The same conduct, two
ways out: under (d)(1) no offense is committed at all; under (c)(1) the offense
is committed and the defendant who proves the defense is not convicted. Without
either, the same conduct is a conviction. -/
theorem defense_is_not_nonapplication :
    ∃ cd : Conduct,
      commits cd { emergencyOrLawVehicle := true, officialCapacity := true } = false ∧
      (commits cd {} = true ∧ convicted cd {} { handsFree := true } = false) ∧
      convicted cd {} {} = true :=
  ⟨{}, by decide⟩

/-- (c)(4) is narrower than (c)(3) for emergencies: a text *written* to summon
help about an emergency the driver believed in fails (c)(4), whose verb is
"read", but passes (c)(3). -/
theorem emergency_text_needs_c3 :
    c4 { act := .write } { believedEmergency := true } = false ∧
    c3 { believedEmergency := true, summonHelp := true } = true ∧
    convicted { act := .write } {} { believedEmergency := true } = true ∧
    convicted { act := .write } {} { believedEmergency := true, summonHelp := true } = false := by
  decide

/-- **(d)(2) gives two answers.** On the narrow reading it can never matter,
because (b) reaches only a portable wireless communication device and the
narrow reading exempts only use of some other device. On the literal reading,
a licensed radio operator who texts while also operating a radio commits no
offense. -/
theorem d2_readings_differ :
    (∀ cd s, b cd = true → d2Narrow cd s = false) ∧
    ∃ cd s, b cd = true ∧ d2 s = true ∧ commits cd s = false ∧
      (b cd && !(d1 s || d2Narrow cd s)) = true := by
  refine ⟨fun cd s h => ?_, ⟨{ act := .send }, { fccLicensed := true, operatingOtherRFDevice := true },
    by decide⟩⟩
  simp [b] at h
  simp [d2Narrow, h]

/-- (c)(5) needs both the device affixed and occupational use: a courier
messaging a dispatcher on a hand-held phone has no (c)(5) defense. -/
theorem c5_needs_affixed :
    c5 { occupationalDuties := true, withDispatcher := true } = false ∧
    c5 { affixed := true, occupationalDuties := true, withDispatcher := true } = true := by
  decide

/-! ### Worked cases -/

-- Reading a text at highway speed, seen by an officer: convicted, $25–$99.
example : convicted {} {} {} = true := by decide
example : punishment {} = eFirst := by decide
-- The same at a red light, vehicle stopped: no offense.
example : commits { stopped := true } {} = false := by decide
-- An officer on duty in a patrol car: (d)(1), no offense.
example : commits {} { emergencyOrLawVehicle := true, officialCapacity := true } = false := by decide
-- Dictating a text by voice: offense committed, hands-free defense proved.
example : commits { act := .write } {} = true ∧
    convicted { act := .write } {} { handsFree := true } = false := by decide
-- Entering an address into a map app is not "communicating with another person".
example : commits { act := .write, toCommunicateWithAnother := false } {} = false := by decide
-- Second offense: $150 is permitted, $99 is not.
example : finePermitted (punishment { priorConvictions := 1 }) 150_00 = true ∧
    finePermitted (punishment { priorConvictions := 1 }) 99_00 = false := by decide
-- Caused serious bodily injury, three priors: Class A, up to $4,000 and one year.
example : punishment { priorConvictions := 3, causedDeathOrSBI := true } = f := by decide
-- A text read while driving on a private ranch road: not a highway, no offense.
example : convicted { onHighway := false } {} {} = false := by decide
-- A grader operator texting while resurfacing: the subtitle does not apply.
example : commits { engagedInHighwayWork := true } {} = false := by decide
/-- A marked work zone with workers present; no notice to appear unless set. -/
private def atWork : Trial :=
  { underWork := true, signsZone := true, signsBounds := true, signsDouble := true,
    workersPresent := true }

-- First offense in a work zone, workers noted on the notice: $50–$198.
example : finePermitted (punishment { atWork with notice := some true }) 150_00 = true ∧
    finePermitted (punishment { atWork with notice := some true }) 30_00 = false := by decide
-- A notice issued without that statement: the fine is not doubled.
example : punishment { atWork with notice := some false } = eFirst := by decide
-- No notice issued at all: doubled, on the recorded reading (`CaseLaw.noNoticeIssued`).
example : punishment atWork = { eFirst with minFine := 50_00, maxFine := 198_00 } := by decide
-- No sign "Fines double when workers present": not a § 472.022 work zone.
example : punishment { atWork with signsDouble := false } = eFirst := by decide
-- Workers gone home: not doubled.
example : punishment { atWork with workersPresent := false } = eFirst := by decide
-- Repeat offense in the zone: $200–$400.
example : punishment { atWork with priorConvictions := 1 }
    = { eRepeat with minFine := 200_00, maxFine := 400_00 } := by decide
-- Serious injury in the zone: up to $8,000, still Class A.
example : punishment { atWork with causedDeathOrSBI := true }
    = { f with maxFine := 8_000_00 } := by decide

/-! ### Questions for case law

Recorded as `OpenQuestion`s (see `TxLaw.Rules.Core`), each with a `Settled`
stub proved by `sorry`; nothing else in this file depends on them. -/

namespace CaseLaw

/-- (d)(2) has two readings (`d2_readings_differ`). -/
def d2Scope : OpenQuestion where
  sections := [(.TN, "545.4251")]
  question := "Does § 545.4251(d)(2) exempt an FCC licensee's use of a portable wireless \
    communication device while the licensee is also operating another radio frequency device, \
    or only the use of that other device?"
  assumed := "The literal reading: the operator is exempt while so operating (`d2`)."

/-- § 12.41 read per offense or per range applied (`readings_of_12_41_differ`). -/
def class1241 : OpenQuestion where
  sections := [(.TN, "545.4251"), (.PE, "12.41")]
  question := "For Penal Code Chapter 12, Subchapter D, is a conviction under \
    § 545.4251(e) Class C (fine only as applied) or Class B (jail is affixed to the offense \
    by § 545.4251(f))?"
  assumed := "Per range applied: Class C under (e) (`classify1241`)."

/-- The unit of prosecution under (b) (`Act`, one act per `Conduct`). -/
def unitOfProsecution : OpenQuestion where
  sections := [(.TN, "545.4251")]
  question := "Under § 545.4251(b), \"to read, write, or send an electronic message\", is \
    reading a message and then replying to it one offense or two?"
  assumed := "One act per charge: reading and replying are two acts, each charged \
    separately (`Act`, `Conduct.act`)."

/-- The (c) defenses are tested against the use charged (`Defense`, `c`, `convicted`). -/
def defensePurpose : OpenQuestion where
  sections := [(.TN, "545.4251")]
  question := "Under § 545.4251(c), \"the operator used a portable wireless communication \
    device\" for a listed purpose: must that purpose be the purpose of the very use charged \
    under (b), or does a contemporaneous listed use of the device (for example (c)(2) \
    navigation or (c)(6) music) suffice?"
  assumed := "The purpose of the use charged: each `Defense` field is about the use in \
    `Conduct`, so a simultaneous navigation or music use does not defend a text (`Defense`)."

/-- (f)'s "and" read through § 1.03(b) and § 12.21 (`fPermitsOrBoth`, `f_and_reading_rejected`). -/
def fAndOrBoth : OpenQuestion where
  sections := [(.TN, "545.4251"), (.PE, "1.03"), (.PE, "12.21")]
  question := "§ 545.4251(f) makes the offense \"a Class A misdemeanor punishable by a fine not \
    to exceed $4,000 and confinement in jail\". Must every sentence under (f) include both a \
    fine and jail, or, because (f) classifies the punishment, does § 1.03(b) apply the \
    § 12.21 Class A range of fine, confinement, or both?"
  assumed := "The § 12.21 range: fine, confinement, or both (`fPermitsOrBoth`), not the bare \
    \"and\" (`fPermitsAnd`)."

/-- (f)'s Class A against § 12.41(2)'s Class B (`f`, `Range.grade`, `f_class_A_vs_12_41`). -/
def fGradeFor1241 : OpenQuestion where
  sections := [(.TN, "545.4251"), (.PE, "12.41")]
  question := "For Penal Code Chapter 12, Subchapter D, is a conviction under \
    § 545.4251(f) a Class A misdemeanor, as (f) designates it, or a Class B misdemeanor under \
    § 12.41(2), which classifies \"any conviction not obtained from a prosecution under this \
    code\" carrying possible jail?"
  assumed := "Class A, (f)'s specific designation over § 12.41(2)'s general rule \
    (`f`, `Range.grade`)."

/-- `workZone`, and through it `punishment`. -/
def noNoticeIssued : OpenQuestion where
  sections := [(.TN, "542.404"), (.TN, "545.4251")]
  question := "Under § 542.404(a) ('and any written notice to appear issued for the offense \
    states on its face that workers were present'), does the fine for an offense under \
    § 545.4251 double when no written notice to appear was issued, or only when a notice was \
    issued and says so?"
  assumed := "It doubles with no notice: the words condition any notice that is issued and \
    do not require one (`workZone`)."

theorem d2Scope_settled : Settled d2Scope := sorry
theorem class1241_settled : Settled class1241 := sorry
theorem unitOfProsecution_settled : Settled unitOfProsecution := sorry
theorem defensePurpose_settled : Settled defensePurpose := sorry
theorem fAndOrBoth_settled : Settled fAndOrBoth := sorry
theorem noNoticeIssued_settled : Settled noNoticeIssued := sorry

/-- Childress: § 12.41 classifies only an outside offense "not classified in
accordance with" the Penal Code; (f) classifies its offense as Class A. -/
def fGradeFor1241_ruling : Ruling fGradeFor1241 where
  citation := "Childress v. State, 784 S.W.2d 361, 365 (Tex. Crim. App. 1990)"
  opinion := 1636666
  court := .highest
  words := "In our judgment, whether a conviction was obtained from a prosecution under the \
    penal code depends on whether the \"outside\" statute defining the offense affixes \
    punishment as classified in the penal code. ... Because punishment for the offense was \
    classified in terms consonant with punishment provisions of the Penal Code, § 12.41(1), \
    supra, was not called into play."
  holding := "Penal Code § 12.41 classifies, for Subchapter D, only a conviction for an offense \
    defined outside the Penal Code whose punishment is not classified in Penal Code terms. An \
    outside statute that itself classifies the offense in Penal Code terms (there, a second \
    degree felony) keeps that classification and § 12.41 does not apply. § 545.4251(f) calls \
    the offense \"a Class A misdemeanor\", so a conviction under (f) is Class A for \
    Subchapter D, not Class B under § 12.41(2)."
  changed := false
  currency := "Penal Code § 12.41 was amended after the opinion (Acts 1993, eff. Sept. 1, 1994; \
    S.B. 1969, eff. Sept. 1, 2009); subdivision (1) now reads \"imprisonment in the Texas \
    Department of Criminal Justice or another penitentiary\" where the court quoted \"confinement \
    in a penitentiary\", but the introductory words the court construed, \"any conviction not \
    obtained from a prosecution under this code\", read today as the court quoted them, and the \
    answer turns on those words, not on the subdivisions. § 1.03(b)'s proviso on punishments \
    \"classified in accordance with this code\" is in force as amended in 1993. § 545.4251 was \
    enacted in 2017 (H.B. 62) and not amended since; its (f) designates the offense a Class A \
    misdemeanor, the kind of Penal Code classification the court held takes the offense outside \
    § 12.41."

end CaseLaw

end TxLaw.Rules.TN.TextingWhileDriving
