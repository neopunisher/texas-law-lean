import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 55A.051–55A.054: expunction when there was no charge, a dismissal, or limitations ran

Written from the official text as downloaded (Chapter 55A, added by Acts
2023, 88th Leg., ch. 765 (H.B. 4504), eff. Jan. 1, 2025; current through
2025).

**Modelled:** Subchapter B of Chapter 55A, clause by clause.
* Art. 55A.051, who the subchapter reaches: released, no final conviction, no
  pending charge, no community supervision except for a Class C misdemeanor.
* Art. 55A.052(a), no indictment or information presented: the three waiting
  periods from the date of arrest (180 days for Class C, one year for Class B
  or A, three years for a felony or where a felony charge arose from the same
  transaction) and the prosecutor's certification in (a)(4). A "year" is 12
  consecutive months (Gov't Code § 311.005(12)), counted on the calendar from
  the date of arrest when `Arrest.arrested` gives it (`yearsInDays`).
* Art. 55A.053, indictment or information dismissed or quashed for one of the
  reasons in (a)(2)(A)–(E), with the one-time limits of (b) and (c) on
  veterans treatment court and mental health court dismissals.
* Art. 55A.054, limitations expired.
* Three neighbours that cut into these articles by their own terms: art.
  55A.151 (no expunction of an arrest for an offense of which the person is
  acquitted while convicted of, or still subject to prosecution for, another
  offense of the same criminal episode), art.
  55A.153 (an arrest on a warrant under art. 42A.751(b) is never expunged under
  Subchapters A–C) and art. 55A.154 (an absconder loses 55A.052(a)(1)–(3) and
  55A.054, but not (a)(4) or 55A.053).

**Stated as theorems:** the three periods leave no gap and do not overlap, and
agree with a single "waiting period" function (`periods_agree`); the period is
monotone in grade (`waitDays_monotone`); a felony charge from the same
transaction shuts (a)(1) and (a)(2) and leaves only the three-year period
whatever the grade of the arrest (`felony_charge_controls`), and never shortens
the wait (`felony_charge_never_helps`); the "felony charge" of (a)(1)–(3) can
matter only if it was not presented by indictment or information
(`felony_charge_short_of_instrument`); where 55A.151, 55A.153 and 55A.154 do
not bar it, 55A.054 suffices once limitations has run, whatever the grade, the time since arrest, any felony charge or
presentment (`limitations_always_suffices`), and is not redundant
(`art054_not_redundant`); an absconder can use art. 55A.052 only through a
certification (`absconder_needs_certification`); the one-time limit of
55A.053(b) cannot be avoided through (a)(2)(C) (`one_time_limit_holds_under_C`).

**Not modelled:** whether an arrest, charge, dismissal or certification
happened, and what the court must "find"; how the limitations period is
computed (arts. 12.01–12.05; the expiry is taken as given); art. 55A.152
(driver's license records); petition contents, hearing and order (arts.
55A.203, 55A.251–55A.258); an arrest for several offenses of different
grades. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.ExpunctionWaitingPeriods

/-! ## 1. Types -/

/-- The kind of program whose completion the court finds led to the dismissal.
Art. 55A.053(a)(2)(A)–(C). -/
inductive Program where
  /-- A veterans treatment court program created under Gov't Code ch. 124 or former law. (a)(2)(A) -/
  | veteransCourt
  /-- A mental health court program created under Gov't Code ch. 125 or former law. (a)(2)(B) -/
  | mentalHealthCourt
  /-- Any other program. Whether it counts under (a)(2)(C) depends on `Dismissal.under76011`. -/
  | other
  deriving DecidableEq, Repr

/-- What arts. 55A.051, 55A.052, 55A.054, 55A.151, 55A.153 and 55A.154 ask
about the person and the arrest. -/
structure Arrest where
  /-- How the offense for which the person was arrested is punishable.
  55A.052(a)(1)–(3). **A choice:** one offense per arrest. -/
  grade : Grade := .classC
  /-- "The person has been released." 55A.051(1) -/
  released : Bool := true
  /-- "The charge, if any, has ... resulted in a final conviction." 55A.051(2) -/
  finalConviction : Bool := false
  /-- "The charge, if any, ... is ... pending." 55A.051(2) -/
  chargePending : Bool := false
  /-- Court-ordered community supervision under ch. 42A "for the offense":
  `none` if there was none, else the grade of the offense it was ordered for.
  55A.051(3). **A choice:** the Class C exception is tested on the grade of
  the offense for which supervision was ordered, which may differ from `grade`
  (the offense of arrest), e.g. a Class B arrest ending in supervision on a
  Class C. The text says only "for the offense, other than for a Class C
  misdemeanor". -/
  supervision : Option Grade := none
  /-- The arrest "occurs pursuant to a warrant issued under Article 42A.751(b)". 55A.153 -/
  warrant42A751b : Bool := false
  /-- The person "intentionally or knowingly absconds from the jurisdiction
  after being released under Chapter 17 following" the arrest. 55A.154 -/
  absconded : Bool := false
  /-- Whole days elapsed "from the date of arrest". 55A.052(a)(1)–(3) -/
  daysSinceArrest : Nat := 0
  /-- "There was a felony charge arising out of the same transaction for which
  the person was arrested." 55A.052(a)(1)–(3) -/
  felonyCharge : Bool := false
  /-- An indictment or information "charging the person with the commission of
  a misdemeanor offense based on the person's arrest or ... any felony offense
  arising out of the same transaction" has been presented at any time
  following the arrest. 55A.052(a) opening words, 55A.053(a)(1) -/
  instrumentPresented : Bool := false
  /-- "The attorney representing the state certifies that the applicable arrest
  records and files are not needed for use in any criminal investigation or
  prosecution." 55A.052(a)(4) -/
  prosecutorCertifies : Bool := false
  /-- "Prosecution of the person for the offense for which the person was
  arrested is no longer possible because the limitations period has expired." 55A.054 -/
  limitationsExpired : Bool := false
  /-- "The date of arrest". 55A.052(a)(1)–(3). With it, `daysSinceArrest` ends
  on `arrested.plus daysSinceArrest` and the one and three years are counted on
  the calendar. Without it they are the longest they can be (366 and 1,096
  days; see `yearsInDays`). -/
  arrested : Option Day := none
  /-- The person "is subsequently acquitted, whether by the trial court, a court
  of appeals, or the court of criminal appeals" of the offense of arrest. 55A.151 -/
  acquitted : Bool := false
  /-- That offense "arose out of a criminal episode, as defined by Section 3.01,
  Penal Code". 55A.151 -/
  criminalEpisode : Bool := false
  /-- The person "was convicted of or remains subject to prosecution for at least
  one other offense occurring during the criminal episode". 55A.151 -/
  otherEpisodeOffense : Bool := false
  deriving DecidableEq, Repr

/-- What art. 55A.053 asks about a presented indictment or information. -/
structure Dismissal where
  /-- The indictment or information "was dismissed or quashed". 55A.053(a)(1) -/
  dismissedOrQuashed : Bool := false
  /-- The program whose completion the court finds caused the dismissal, if
  any. 55A.053(a)(2)(A)–(C). **A choice:** at most one program. -/
  completed : Option Program := none
  /-- That program is "a pretrial intervention program authorized under
  Section 76.011, Government Code". 55A.053(a)(2)(C) -/
  under76011 : Bool := false
  /-- Presentment was "made because of mistake, false information, or other
  similar reason indicating absence of probable cause". 55A.053(a)(2)(D) -/
  noProbableCause : Bool := false
  /-- "The indictment or information was void." 55A.053(a)(2)(E) -/
  void : Bool := false
  /-- The person has previously received an expunction under (a)(2)(A). 55A.053(b)(1) -/
  priorVeteransExpunction : Bool := false
  /-- The person submits the affidavit (b)(2) requires. 55A.053(b)(2) -/
  veteransAffidavit : Bool := false
  /-- The person has previously received an expunction under (a)(2)(B). 55A.053(c)(1) -/
  priorMentalHealthExpunction : Bool := false
  /-- The person submits the affidavit (c)(2) requires. 55A.053(c)(2) -/
  mentalHealthAffidavit : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- The length in days of `y` years from the date of arrest. "'Year' means 12
consecutive months", Gov't Code § 311.005(12), so with the date this is Core's
`plusYears`, as `CR.CriminalLimitations` counts: the years have elapsed on the
anniversary (from 29 February, in a year with none, on the 28th, § 311.014(c)).
Without the date, 365 days a year and one more, the most that `y` of one or
three years can hold, so that the count never says they have elapsed early; it
can say so a day late where no 29 February falls in them. -/
def yearsInDays (arrested : Option Day) (y : Nat) : Nat :=
  match arrested with
  | none => 365 * y + 1
  | some d => daysBetween d (plusYears d y)

/-- 55A.051(1): "the person has been released" -/
def art051_1 (a : Arrest) : Bool := a.released

/-- 55A.051(2): "the charge, if any, has not resulted in a final conviction and
is no longer pending". **A choice:** "the charge" is the charge on the arrest;
a still-pending felony charge from the same transaction is not separately
tested, since the article does not name it. -/
def art051_2 (a : Arrest) : Bool := !a.finalConviction && !a.chargePending

/-- 55A.051(3): "there was no court-ordered community supervision under Chapter
42A for the offense, other than for a Class C misdemeanor". **A choice:** the
exception reads the grade recorded in `supervision`, not `grade`; see that
field. -/
def art051_3 (a : Arrest) : Bool :=
  match a.supervision with
  | none => true
  | some g => g == .classC

/-- 55A.051: "This subchapter applies to a person ... if" (1), (2) and (3). -/
def art051 (a : Arrest) : Bool := art051_1 a && art051_2 a && art051_3 a

/-- 55A.052(a), opening words: an indictment or information ... "has not been
presented against the person at any time following the arrest". -/
def art052a (a : Arrest) : Bool := !a.instrumentPresented

/-- 55A.052(a)(1): "at least 180 days have elapsed from the date of arrest if
the arrest ... was for an offense punishable as a Class C misdemeanor and there
was no felony charge arising out of the same transaction" -/
def art052a1 (a : Arrest) : Bool :=
  a.grade == .classC && !a.felonyCharge && 180 ≤ a.daysSinceArrest

/-- 55A.052(a)(2): "at least one year has elapsed ... if the arrest ... was for
an offense punishable as a Class B or A misdemeanor and there was no felony
charge arising out of the same transaction" -/
def art052a2 (a : Arrest) : Bool :=
  (a.grade == .classB || a.grade == .classA) && !a.felonyCharge
    && yearsInDays a.arrested 1 ≤ a.daysSinceArrest

/-- 55A.052(a)(3): "at least three years have elapsed ... if the arrest ... was
for an offense punishable as a felony or there was a felony charge arising out
of the same transaction" -/
def art052a3 (a : Arrest) : Bool :=
  (a.grade.isFelony || a.felonyCharge) && yearsInDays a.arrested 3 ≤ a.daysSinceArrest

/-- 55A.052(a)(4): "the attorney representing the state certifies that the
applicable arrest records and files are not needed" -/
def art052a4 (a : Arrest) : Bool := a.prosecutorCertifies

/-- 55A.053(a)(1): an indictment or information, "when presented at any time
following the arrest, was dismissed or quashed" -/
def art053a1 (a : Arrest) (d : Dismissal) : Bool := a.instrumentPresented && d.dismissedOrQuashed

/-- 55A.053(b): eligible under (a)(2)(A) "only if the person (1) has not
previously received an expunction under that paragraph; and (2) submits ... an
affidavit". **A choice:** whether an expunction under former law counts as one
"under that paragraph" is left to the caller's `priorVeteransExpunction`. -/
def art053b (d : Dismissal) : Bool := !d.priorVeteransExpunction && d.veteransAffidavit

/-- 55A.053(c): the same two conditions for (a)(2)(B). -/
def art053c (d : Dismissal) : Bool := !d.priorMentalHealthExpunction && d.mentalHealthAffidavit

/-- 55A.053(a)(2)(A): "completed a veterans treatment court program ...
subject to Subsection (b)" -/
def art053a2A (d : Dismissal) : Bool := d.completed == some .veteransCourt && art053b d

/-- 55A.053(a)(2)(B): "completed a mental health court program ... subject to
Subsection (c)" -/
def art053a2B (d : Dismissal) : Bool := d.completed == some .mentalHealthCourt && art053c d

/-- 55A.053(a)(2)(C): "completed a pretrial intervention program authorized
under Section 76.011, Government Code, other than a program described by
Paragraph (A) or (B)" -/
def art053a2C (d : Dismissal) : Bool :=
  d.completed.isSome && d.under76011
    && d.completed != some .veteransCourt && d.completed != some .mentalHealthCourt

/-- 55A.053(a)(2)(D): mistake, false information, or other absence of probable cause -/
def art053a2D (d : Dismissal) : Bool := d.noProbableCause

/-- 55A.053(a)(2)(E): "the indictment or information was void" -/
def art053a2E (d : Dismissal) : Bool := d.void

/-- 55A.053(a)(2): the court finds one of (A)–(E). -/
def art053a2 (d : Dismissal) : Bool :=
  art053a2A d || art053a2B d || art053a2C d || art053a2D d || art053a2E d

/-- 55A.054: "prosecution ... is no longer possible because the limitations
period has expired" -/
def art054 (a : Arrest) : Bool := a.limitationsExpired

/-- 55A.151: "A court may not order the expunction of records and files relating
to an arrest for an offense for which a person is subsequently acquitted" if the
offense "arose out of a criminal episode" and the person "was convicted of or
remains subject to prosecution for at least one other offense" of it. True when
the bar applies. The article names no subchapter, so it reaches this one. -/
def art151 (a : Arrest) : Bool := a.acquitted && a.criminalEpisode && a.otherEpisodeOffense

/-- 55A.153: "Notwithstanding any provision of Subchapter A, B, or C, a person
may not expunge records and files relating to an arrest that occurs pursuant to
a warrant issued under Article 42A.751(b)." True when the bar applies. -/
def art153 (a : Arrest) : Bool := a.warrant42A751b

/-- 55A.154: an absconder "is not eligible under Article 55A.052(a)(1), (2), or
(3) or 55A.054". True when the bar applies. -/
def art154 (a : Arrest) : Bool := a.absconded

/-- Entitlement under 55A.052: subchapter applies, nothing presented, and a
waiting period has run (unless 55A.154 bars it) or the state certifies.
55A.052(b): limitations does not matter, so `limitationsExpired` is not read. -/
def route052 (a : Arrest) : Bool :=
  art051 a && art052a a
    && (((art052a1 a || art052a2 a || art052a3 a) && !art154 a) || art052a4 a)

/-- Entitlement under 55A.053. 55A.053(d): limitations does not matter. -/
def route053 (a : Arrest) (d : Dismissal) : Bool := art051 a && art053a1 a d && art053a2 d

/-- Entitlement under 55A.054, unless 55A.154 bars it. -/
def route054 (a : Arrest) : Bool := art051 a && art054 a && !art154 a

/-- Entitled to expunction under Subchapter B, subject to 55A.151 and 55A.153. -/
def entitled (a : Arrest) (d : Dismissal) : Bool :=
  !art151 a && !art153 a && (route052 a || route053 a d || route054 a)

/-- The waiting period of 55A.052(a)(1)–(3), in days, as one function. -/
def waitDays (g : Grade) (felonyCharge : Bool) (arrested : Option Day := none) : Nat :=
  if g.isFelony || felonyCharge then yearsInDays arrested 3
  else if g == .classC then 180
  else yearsInDays arrested 1

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "55A.001"), (.CR, "55A.002"), (.CR, "55A.051"), (.CR, "55A.052"), (.CR, "55A.053"),
   (.CR, "55A.054"), (.CR, "55A.151"), (.CR, "55A.152"), (.CR, "55A.153"), (.CR, "55A.154"),
   (.CR, "55A.203"), (.CR, "55A.253"), (.CR, "55A.254"), (.PE, "3.01"),
   (.GV, "311.005"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- (a)(1)–(3) leave no gap and do not overlap: together they say exactly that
the one waiting period `waitDays` has run. Every grade falls in one band. -/
theorem periods_agree (a : Arrest) :
    (art052a1 a || art052a2 a || art052a3 a) = true
      ↔ waitDays a.grade a.felonyCharge a.arrested ≤ a.daysSinceArrest := by
  cases a with
  | mk g r fc cp s w ab days fch ip pc le ar aq ce oe =>
    cases g <;> cases fch <;>
      simp [art052a1, art052a2, art052a3, waitDays, Grade.isFelony, Grade.rank]

/-- At most one of (a)(1)–(3) is met for any arrest. -/
theorem periods_disjoint (a : Arrest) :
    ¬ (art052a1 a = true ∧ art052a2 a = true) ∧ ¬ (art052a1 a = true ∧ art052a3 a = true)
      ∧ ¬ (art052a2 a = true ∧ art052a3 a = true) := by
  cases a with
  | mk g r fc cp s w ab days fch ip pc le ar aq ce oe =>
    cases g <;> cases fch <;> simp [art052a1, art052a2, art052a3, Grade.isFelony, Grade.rank]

/-- One year is never shorter than the 180 days of (a)(1), nor longer than
three, with the date of arrest or without it. -/
theorem yearsInDays_order (arrested : Option Day) :
    180 ≤ yearsInDays arrested 1 ∧ yearsInDays arrested 1 ≤ yearsInDays arrested 3 := by
  cases arrested with
  | none => decide
  | some d =>
    have h1 : d.plus 365 ≤ plusYears d 1 := (plusMonths_bounds d).2.2.2.1.1
    have h3 : plusYears d 1 ≤ plusYears d 3 :=
      plusYears_mono (by omega) (Nat.le_refl d.n : d ≤ d)
    simp only [Day.le_def, Day.plus] at h1 h3
    simp only [yearsInDays, daysBetween]
    omega

/-- The periods are monotone in grade: a more serious arrest never waits less. -/
theorem waitDays_monotone (g h : Grade) (fc : Bool) (hle : g ≤ h)
    (arrested : Option Day := none) : waitDays g fc arrested ≤ waitDays h fc arrested := by
  have h' : g.rank ≤ h.rank := hle
  have o := yearsInDays_order arrested
  cases g <;> cases h <;> cases fc <;> simp [Grade.rank] at h' <;>
    simp [waitDays, Grade.isFelony, Grade.rank] <;> omega

/-- **A felony charge from the same transaction controls**, whatever the
arrest was for: (a)(1) and (a)(2) are both shut ("and there was no felony
charge"), and (a)(3) is met exactly when three years have run. -/
theorem felony_charge_controls (a : Arrest) (h : a.felonyCharge = true) :
    art052a1 a = false ∧ art052a2 a = false
      ∧ (art052a3 a = true ↔ yearsInDays a.arrested 3 ≤ a.daysSinceArrest) := by
  simp [art052a1, art052a2, art052a3, h]

/-- 55A.052 read with the single waiting period: (a)(1)–(3) together are `waitDays`. -/
theorem route052_eq (a : Arrest) :
    route052 a = (art051 a && art052a a
      && ((decide (waitDays a.grade a.felonyCharge a.arrested ≤ a.daysSinceArrest) && !art154 a)
        || art052a4 a)) := by
  have h : (art052a1 a || art052a2 a || art052a3 a)
      = decide (waitDays a.grade a.felonyCharge a.arrested ≤ a.daysSinceArrest) := by
    rw [Bool.eq_iff_iff, periods_agree, decide_eq_true_iff]
  simp only [route052, h]

/-- Time only helps under 55A.052: an arrest entitled on its day count stays entitled on every later day. -/
theorem route052_monotone_in_time (a : Arrest) (n : Nat) (hn : a.daysSinceArrest ≤ n)
    (h : route052 a = true) : route052 { a with daysSinceArrest := n } = true := by
  rw [route052_eq] at h ⊢
  cases a with
  | mk g r fc cp s w ab days fch ip pc le ar aq ce oe =>
    dsimp only at h hn ⊢
    simp only [art051, art051_1, art051_2, art051_3, art052a, art052a4, art154] at h ⊢
    simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h ⊢
    refine ⟨h.1, ?_⟩
    rcases h.2 with ⟨hw, hab⟩ | hc
    · exact Or.inl ⟨by omega, hab⟩
    · exact Or.inr hc

/-- A felony charge from the same transaction never helps under 55A.052: if
the person is entitled with one, the person is entitled without one. -/
theorem felony_charge_never_helps (a : Arrest) (h : route052 { a with felonyCharge := true } = true) :
    route052 { a with felonyCharge := false } = true := by
  rw [route052_eq] at h ⊢
  have hw : waitDays a.grade false a.arrested ≤ waitDays a.grade true a.arrested := by
    have o := yearsInDays_order a.arrested
    cases a.grade <;> simp [waitDays, Grade.isFelony, Grade.rank] <;> omega
  cases a with
  | mk g r fc cp s w ab days fch ip pc le ar aq ce oe =>
    dsimp only at h hw ⊢
    simp only [art051, art051_1, art051_2, art051_3, art052a, art052a4, art154] at h ⊢
    simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h ⊢
    refine ⟨h.1, ?_⟩
    rcases h.2 with ⟨hd, hab⟩ | hc
    · exact Or.inl ⟨by omega, hab⟩
    · exact Or.inr hc

/-- **The "felony charge" of 55A.052(a)(1)–(3) is a charge short of an
indictment or information.** Whenever 55A.052 is available, nothing was
presented (the opening words cover an indictment or information for "any felony
offense arising out of the same transaction"); yet the felony-charge clause
still moves a Class C arrest at day 200 from entitled to not entitled. So the
charge that clause reads can only be one made some other way (e.g. by
complaint). -/
theorem felony_charge_short_of_instrument :
    (∀ a : Arrest, route052 a = true → a.instrumentPresented = false)
    ∧ route052 { grade := .classC, daysSinceArrest := 200 } = true
    ∧ route052 { grade := .classC, daysSinceArrest := 200, felonyCharge := true } = false := by
  refine ⟨?_, by decide, by decide⟩
  intro a h
  simp only [route052, art052a, Bool.and_eq_true] at h
  simpa using h.1.2

/-- 55A.052 and 55A.053 never both apply: one needs an indictment or
information never presented, the other one presented and dismissed. -/
theorem routes_052_053_exclusive (a : Arrest) (d : Dismissal) :
    ¬ (route052 a = true ∧ route053 a d = true) := by
  simp [route052, route053, art052a, art053a1]
  intro _ _ h _ _
  simp_all

/-- **55A.054 always suffices once limitations has run**, for a person the
subchapter reaches who did not abscond, was not arrested on a 42A.751(b)
warrant and is not under the bar of 55A.151: the grade, the days since arrest, any felony charge, whether an
indictment or information was presented, and how it ended can all be changed
without losing entitlement. (`art054_not_redundant` shows this route is
sometimes the only one open.) -/
theorem limitations_always_suffices (a : Arrest) (d : Dismissal)
    (g : Grade) (n : Nat) (fc ip : Bool)
    (h051 : art051 a = true) (hw : a.warrant42A751b = false) (hab : a.absconded = false)
    (hl : a.limitationsExpired = true) (h151 : art151 a = false) :
    entitled { a with grade := g, daysSinceArrest := n, felonyCharge := fc,
                      instrumentPresented := ip } d = true := by
  cases a with
  | mk g0 r fcv cp s w ab days fch ip0 pc le ar aq ce oe =>
    dsimp only at hw hab hl ⊢
    simp only [art051, art051_1, art051_2, art051_3] at h051
    simp only [art151] at h151
    simp [entitled, route054, art054, art151, art153, art154, art051, art051_1, art051_2,
      art051_3, h051, h151, hw, hab, hl]

/-- 55A.052(b), 55A.053(d) and 55A.054 together: limitations running never takes
an expunction away. -/
theorem limitations_never_hurts (a : Arrest) (d : Dismissal) (h : entitled a d = true) :
    entitled { a with limitationsExpired := true } d = true := by
  have h52 : route052 { a with limitationsExpired := true } = route052 a := by cases a; rfl
  have h53 : route053 { a with limitationsExpired := true } d = route053 a d := by cases a; rfl
  have h51 : art051 { a with limitationsExpired := true } = art051 a := by cases a; rfl
  have h151 : art151 { a with limitationsExpired := true } = art151 a := by cases a; rfl
  revert h
  simp only [entitled, route054, art054, art153, art154, h52, h53, h51, h151]
  cases art151 a <;> cases route052 a <;> cases route053 a d <;> cases art051 a <;>
    cases a.absconded <;> intro h <;> simp_all

/-- 55A.054 is not redundant: an indictment presented and then dismissed for a
reason outside 55A.053(a)(2) closes both 55A.052 and 55A.053, yet once
limitations has run the person is entitled under 55A.054. -/
theorem art054_not_redundant :
    ∃ (a : Arrest) (d : Dismissal), route052 a = false ∧ route053 a d = false ∧ entitled a d = true :=
  ⟨{ grade := .third, daysSinceArrest := 4_000, instrumentPresented := true,
     limitationsExpired := true },
   { dismissedOrQuashed := true }, by decide⟩

/-- **55A.154:** an absconder can use 55A.052 only through the state's
certification under (a)(4); no waiting period is ever enough. -/
theorem absconder_needs_certification (a : Arrest) (hab : a.absconded = true) :
    route052 a = (art051 a && art052a a && a.prosecutorCertifies) := by
  simp [route052, art154, art052a4, hab]

/-- And 55A.154 does not touch 55A.053: a void indictment, dismissed, still
entitles an absconder, while ten years and expired limitations do not. -/
theorem absconder_keeps_053 :
    entitled { absconded := true, instrumentPresented := true } { dismissedOrQuashed := true, void := true } = true
    ∧ entitled { absconded := true, daysSinceArrest := 3_650, limitationsExpired := true } {} = false := by
  decide

/-- **55A.053(b) cannot be avoided through (a)(2)(C).** A veterans treatment
court program that is also authorized under Gov't Code § 76.011 is "a program
described by Paragraph (A)", so (C) excludes it: with a prior (a)(2)(A)
expunction the person is not entitled under 55A.053, and without one (and with
the affidavit) the person is. -/
theorem one_time_limit_holds_under_C :
    let a : Arrest := { grade := .classA, instrumentPresented := true }
    let d : Dismissal := { dismissedOrQuashed := true, completed := some .veteransCourt,
                           under76011 := true, veteransAffidavit := true }
    route053 a { d with priorVeteransExpunction := true } = false ∧ route053 a d = true := by
  decide

/-- 55A.051(3): community supervision for a Class C misdemeanor does not shut
the subchapter; for a Class B it does. -/
theorem class_C_supervision_tolerated :
    art051 { supervision := some .classC } = true ∧ art051 { supervision := some .classB } = false := by
  decide

/-! ### Worked cases -/

-- Class C arrest, nothing filed: day 179 is too soon, day 180 is enough.
example : entitled { grade := .classC, daysSinceArrest := 179 } {} = false := by decide
example : entitled { grade := .classC, daysSinceArrest := 180 } {} = true := by decide
-- Class A arrest with no date given: 365 days may fall short of a year (one with
-- a 29 February has 366), so only the 366th day is certain.
example : entitled { grade := .classA, daysSinceArrest := 365 } {} = false := by decide
example : entitled { grade := .classA, daysSinceArrest := 366 } {} = true := by decide
-- Class B arrest on 1 March 2023: on 29 February 2024, 365 days on, the year has
-- not elapsed; on 1 March 2024 it has.
example : (date 2023 3 1).plus 365 = date 2024 2 29 := by decide
example : entitled { grade := .classB, arrested := some (date 2023 3 1), daysSinceArrest := 365 } {}
    = false := by decide
example : entitled { grade := .classB, arrested := some (date 2023 3 1), daysSinceArrest := 366 } {}
    = true := by decide
-- With no 29 February in between, the anniversary is day 365.
example : entitled { grade := .classA, arrested := some (date 2022 3 1), daysSinceArrest := 364 } {}
    = false := by decide
example : entitled { grade := .classA, arrested := some (date 2022 3 1), daysSinceArrest := 365 } {}
    = true := by decide
-- Felony arrest on 10 January 2023: three years are up on 10 January 2026, not on
-- the 9th, which is 1,095 days on.
example : (date 2023 1 10).plus 1_095 = date 2026 1 9 := by decide
example : entitled { grade := .third, arrested := some (date 2023 1 10), daysSinceArrest := 1_095 } {}
    = false := by decide
example : entitled { grade := .third, arrested := some (date 2023 1 10), daysSinceArrest := 1_096 } {}
    = true := by decide
-- Class C arrest with a felony charge from the same transaction: two years is not enough.
example : entitled { grade := .classC, felonyCharge := true, daysSinceArrest := 730 } {} = false := by decide
example : entitled { grade := .classC, felonyCharge := true, daysSinceArrest := 1_096 } {} = true := by decide
-- State jail felony arrest, day 10, prosecutor certifies: entitled at once under (a)(4).
example : entitled { grade := .stateJail, daysSinceArrest := 10, prosecutorCertifies := true } {} = true := by decide
-- An information presented and still pending: no route at all, limitations included (55A.051(2)).
example : entitled { grade := .classB, daysSinceArrest := 2_000, instrumentPresented := true,
                     chargePending := true, limitationsExpired := true } {} = false := by decide
-- An information presented that ended other than by dismissal (e.g. acquittal):
-- Subchapter B gives no route except 55A.054.
example : entitled { grade := .classB, daysSinceArrest := 2_000, instrumentPresented := true } {} = false := by decide
example : entitled { grade := .classB, daysSinceArrest := 2_000, instrumentPresented := true,
                     limitationsExpired := true } {} = true := by decide
-- 55A.151: acquitted, but convicted of another offense of the same criminal
-- episode. Limitations having run does not help; without the other offense it does.
example : entitled { grade := .classB, daysSinceArrest := 2_000, instrumentPresented := true,
                     limitationsExpired := true, acquitted := true, criminalEpisode := true,
                     otherEpisodeOffense := true } {} = false := by decide
example : entitled { grade := .classB, daysSinceArrest := 2_000, instrumentPresented := true,
                     limitationsExpired := true, acquitted := true, criminalEpisode := true } {}
    = true := by decide
-- 55A.153: a 42A.751(b) warrant arrest stays unexpunged even with certification and limitations run.
example : entitled { warrant42A751b := true, prosecutorCertifies := true, limitationsExpired := true } {} = false := by decide

/-! ### Questions the text leaves open

Recorded, not decided; no theorem depends on them. Each `Settled` stub is a
placeholder for case law (see `OpenQuestion` in `TxLaw.Rules.Core`). -/

namespace CaseLaw

/-- 55A.051(2) speaks of "the charge"; 55A.052(a)(3) speaks of a felony charge
from the same transaction. -/
def pendingSameTransactionCharge : OpenQuestion where
  sections := [(.CR, "55A.051"), (.CR, "55A.052")]
  question := "Does a still-pending felony charge arising out of the same transaction keep \
    art. 55A.051(2) from being met, or only the charge on the arrest itself?"
  assumed := "Only the charge on the arrest (`art051_2`)."

/-- 55A.053(b)(1) and (c)(1): "an expunction under that paragraph". -/
def priorUnderFormerLaw : OpenQuestion where
  sections := [(.CR, "55A.053")]
  question := "Does an expunction received under the former law (before Chapter 55A took \
    effect) for completing a veterans or mental health court program count as one \
    received 'under that paragraph'?"
  assumed := "Left to the caller (`priorVeteransExpunction`, `priorMentalHealthExpunction`)."

/-- `art051_3`, `art051`, `class_C_supervision_tolerated` and every route read
`Arrest.supervision`. -/
def supervisionGrade : OpenQuestion where
  sections := [(.CR, "55A.051")]
  question := "Art. 55A.051(3) excepts community supervision 'for the offense' when it is \
    'for a Class C misdemeanor'. Is that tested on the grade of the offense for which \
    supervision was actually ordered (e.g. a Class B arrest that ends in supervision on a \
    Class C), or on the grade of the offense of arrest?"
  assumed := "The grade of the offense for which supervision was ordered (`Arrest.supervision`, \
    `art051_3`), not `Arrest.grade`."

def pendingSameTransactionCharge_ruling : Ruling pendingSameTransactionCharge where
  citation := "Ex parte R.P.G.P., 623 S.W.3d 313 (Tex. 2021)"
  opinion := 4687184
  court := .highest
  words := "we hold that the prerequisites to expunction in Article 55.01(a)(2) are offense-based ... \
    The use of \"the\" in referring to \"the charge\" and \"the offense\" indicates the \
    Legislature, as with Article 55.01(a)(1), intended to tie an arrest to a single offense \
    under Article 55.01(a)(2)"
  holding := "The prerequisite that 'the charge' not have resulted in a final conviction and no longer \
    be pending looks only at the single offense whose records are sought (the Court was \
    unanimous on this). A felony from the same transaction is not tested there. It matters \
    under the proviso, now arts. 55A.052 and 55A.053, which the majority held is not \
    offense-based for felonies."
  changed := false
  currency := "Former art. 55.01(a)(2) was recodified without substantive change as arts. 55A.051-55A.053 \
    (Acts 2023, ch. 765, eff. 1/1/2025); the words 'the charge, if any' and 'no longer \
    pending' are the same."

theorem priorUnderFormerLaw_settled : Settled priorUnderFormerLaw := sorry
theorem supervisionGrade_settled : Settled supervisionGrade := sorry

end CaseLaw

end TxLaw.Rules.CR.ExpunctionWaitingPeriods
