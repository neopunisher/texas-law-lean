import TxLaw.Rules.Core

/-!
# Water Code §§ 7.177, 7.179, 7.182, 7.183, 7.187, 7.188, 7.252: Clean Air Act crimes and their penalties

Four offenses of Water Code ch. 7, subch. E, written from the official text as
downloaded (current through 2025):

* **§ 7.177** intentional or knowing violation of the Clean Air Act provisions
  listed in (a)(1)–(5);
* **§ 7.179** false representations in Clean Air Act documents;
* **§ 7.182** reckless emission of an air contaminant and endangerment;
* **§ 7.183** intentional or knowing emission and knowing endangerment.

None of them states its own punishment. Each picks a lettered paragraph of the
§ 7.187(a)(1) fine table and of the § 7.187(a)(2) confinement table for an
individual ((b) of each section), and a fine paragraph alone for "a person other
than an individual" ((c)). § 7.188 doubles the maximum fine and confinement for
a repeat conviction of the same offense. § 7.187(b) takes outdoor burning out of
that scheme and grades it as a Class C, B or A misdemeanor by what was burned
and by prior violations; those grades are punished under Penal Code
§§ 12.21–12.23 (`maxFine`, `maxConfinement` in `TxLaw.Rules.Core`).

§ 7.252 gives two affirmative defenses to prosecution under §§ 7.182 and 7.183:
informed consent to a hazard of an occupation or treatment, and an employee's
normal activities under the employer's orders, "unless the person charged engaged
in knowing and wilful violations" (`s7252`). They are not elements: `s7182a` and
`s7183a` say whether (a) is met, `s7252` whether a defense is.

Money is in cents. A confinement cap is a `Term` (days or years); a "year" is
"12 consecutive months" (Gov't Code § 311.005(12)), so 365 or 366 days, and caps
are compared only where the answer is the same either way (`shorter`).

What the text leaves open, stated rather than settled quietly:
* § 7.187(b)(2)(B) and (b)(3)(A) both reach a repeat burning of a (b)(1)
  substance together with a (b)(2)(A)(ii) substance after clean priors
  (`b_gives_two_grades`); `burningGrade` takes the higher.
* Whether § 7.188 doubles the punishment of an outdoor-burning conviction graded
  under § 7.187(b) (`burning_7188_readings_differ`); `burningMaxFine` assumes not,
  against the more literal reading of § 7.188.
* The four sections cite "Section 7.187(1)(B)" and so on, without "(a)", though
  § 7.187 is now divided into (a) and (b); they are read as citing (a)
  (`refs_cannot_be_to_b`).

Not modelled: § 7.178, § 7.180, § 7.181 and the other offenses of subchapter E;
the elements of § 7.179(a); what counts as "the same offense" for § 7.188 (taken
as a found fact); § 7.186 (each day a separate offense); Health and Safety Code
§ 382.018(f) (prosecution only under a municipal ordinance); punishment of a
non-individual for a misdemeanor graded under § 7.187(b) (Penal Code § 12.51);
the "(H)" fee-based fine, which none of these sections picks;
whether a substance falls in a listed class (a found fact); §§ 7.251 and 7.256,
under which an event "caused solely" by "an act of God, war, strike, riot, or
other catastrophe" (§ 7.251), or "solely by compliance with the general duty
clause" of the federal Occupational Safety and Health Act (§ 7.256), is not a
violation; proof of an affirmative defense (Penal Code § 2.04). This is a reading
aid, not legal advice.
-/

namespace TxLaw.Rules.WA.CleanAirActOffenses

/-! ## 1. Types -/

/-- Who is punished: (b) of each offense section speaks of "an individual", (c)
of "a person other than an individual". -/
inductive Defendant where
  | individual | other
  deriving DecidableEq, Repr

/-- The four offenses of this block, by section. -/
inductive Offense where
  | s7177 | s7179 | s7182 | s7183
  deriving DecidableEq, Repr

/-- The fine paragraphs of § 7.187(a)(1), (A) to (H). -/
inductive FineLetter where
  | A | B | C | D | E | F | G | H
  deriving DecidableEq, Repr

/-- The confinement paragraphs of § 7.187(a)(2), (A) to (J). -/
inductive ConfLetter where
  | A | B | C | D | E | F | G | H | I | J
  deriving DecidableEq, Repr

/-- Position of a fine paragraph in the table. -/
def FineLetter.rank : FineLetter → Nat
  | .A => 0 | .B => 1 | .C => 2 | .D => 3 | .E => 4 | .F => 5 | .G => 6 | .H => 7

/-- Position of a confinement paragraph in the table. -/
def ConfLetter.rank : ConfLetter → Nat
  | .A => 0 | .B => 1 | .C => 2 | .D => 3 | .E => 4 | .F => 5 | .G => 6 | .H => 7
  | .I => 8 | .J => 9

/-- A fine "not less than" `min` "or more than" `max`, in cents. -/
structure FineRange where
  /-- Lowest fine; 0 where the paragraph sets only a ceiling. -/
  min : Cents
  /-- Highest fine. -/
  max : Cents
  deriving DecidableEq, Repr

/-- Culpable mental states, lowest first. Penal Code § 6.02(d) ranks them
"from highest to lowest" as intentional, knowing, reckless, criminal negligence. -/
inductive Mental where
  | none | negligent | reckless | knowing | intentional
  deriving DecidableEq, Repr

/-- Position in the § 6.02(d) order. -/
def Mental.rank : Mental → Nat
  | .none => 0 | .negligent => 1 | .reckless => 2 | .knowing => 3 | .intentional => 4

/-- The facts the (a) subsections of §§ 7.177, 7.182 and 7.183 ask about. -/
structure Conduct where
  /-- The actor's culpable mental state "with respect to the person's conduct".
  §§ 7.177(a), 7.182(a), 7.183(a) -/
  mental : Mental := .none
  /-- Violates one of § 7.177(a)(1)–(5): Health and Safety Code § 382.0518(a),
  § 382.054, § 382.056(a), § 382.058(a), or an order, permit, exemption or rule
  under ch. 382. -/
  violatesListed : Bool := false
  /-- "emits an air contaminant". §§ 7.182(a), 7.183(a) -/
  emits : Bool := false
  /-- The emission "places another person in imminent danger of death or serious
  bodily injury". § 7.182(a) -/
  placesInDanger : Bool := false
  /-- The actor is aware of that danger: "with the knowledge that the person is
  placing another person in imminent danger of death or serious bodily injury".
  § 7.183(a) -/
  knowsOfDanger : Bool := false
  /-- "made in strict compliance with Chapter 382 ... or a permit, variance, or
  order issued or a rule adopted by the commission". §§ 7.182(a), 7.183(a) -/
  strictCompliance : Bool := false
  deriving DecidableEq, Repr

/-- The facts § 7.252 asks about, for a prosecution under § 7.182 or § 7.183. -/
structure Endangerment where
  /-- (1): "the conduct charged was freely consented to by the person endangered". -/
  freelyConsented : Bool := false
  /-- (1): "the danger and conduct charged were reasonably foreseeable hazards of
  the person's occupation, business, or profession or a medical treatment or
  medical or scientific experimentation conducted by professionally approved
  methods". -/
  foreseeableHazard : Bool := false
  /-- (1): "the person endangered had been made aware of the risks involved before
  giving consent". -/
  awareBeforeConsent : Bool := false
  /-- (2): "the person charged was an employee". -/
  employee : Bool := false
  /-- (2): "who was carrying out the person's normal activities". -/
  normalActivities : Bool := false
  /-- (2): "was acting under orders from the person's employer". -/
  underOrders : Bool := false
  /-- (2): "the person charged engaged in knowing and wilful violations". -/
  knowingAndWilful : Bool := false
  deriving DecidableEq, Repr

/-- What one outdoor burning involved, for § 7.187(b). -/
structure Burned where
  /-- "heavy oils, asphaltic materials, potentially explosive materials, or
  chemical wastes". § 7.187(b)(1) -/
  list1 : Bool := false
  /-- "insulation on electrical wire or cable, treated lumber, plastics, non-wood
  construction or demolition materials, furniture, carpet, or items containing
  natural or synthetic rubber". § 7.187(b)(2)(A)(ii) -/
  list2 : Bool := false
  deriving DecidableEq, Repr

/-- An outdoor-burning violation and the violations before it. § 7.187(b) -/
structure Burning where
  /-- What the violation now charged involved. § 7.187(b)(1)–(3) -/
  now : Burned := {}
  /-- The prior violations, one entry each. Empty means a "first violation"
  ((b)(1)); otherwise it is "a second or subsequent violation" ((b)(2), (b)(3)(B)). -/
  priors : List Burned := []
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 7.187(a)(1): "a fine, as imposed under the section creating the offense,
of: (A) not more than $1,000; (B) not less than $1,000 or more than $50,000; ...
(G) not less than $10,000 or more than $1,500,000; or (H) not more than twice
the amount of the required fee". `fee` matters only to (H). -/
def a1 (fee : Cents) : FineLetter → FineRange
  | .A => ⟨0, 1_000_00⟩
  | .B => ⟨1_000_00, 50_000_00⟩
  | .C => ⟨1_000_00, 100_000_00⟩
  | .D => ⟨1_000_00, 250_000_00⟩
  | .E => ⟨2_000_00, 500_000_00⟩
  | .F => ⟨5_000_00, 1_000_000_00⟩
  | .G => ⟨10_000_00, 1_500_000_00⟩
  | .H => ⟨0, 2 * fee⟩

/-- § 7.187(a)(2): "confinement for a period, as imposed by the section creating
the offense, not to exceed: (A) 30 days; (B) 90 days; (C) 180 days; (D) one
year; (E) two years; (F) five years; (G) 10 years; (H) 15 years; (I) 20 years;
or (J) 30 years". -/
def a2 : ConfLetter → Term
  | .A => .days 30 | .B => .days 90 | .C => .days 180 | .D => .years 1 | .E => .years 2
  | .F => .years 5 | .G => .years 10 | .H => .years 15 | .I => .years 20 | .J => .years 30

/-- `s` is shorter than `t` however long each year is: a year is "12 consecutive
months" (Gov't Code § 311.005(12)), 365 or 366 days, so `n` years is taken as
at least `365 * n` and at most `366 * n` days. -/
def shorter : Term → Term → Bool
  | _, .none => false
  | .none, .days b => 0 < b
  | .none, .years b => 0 < b
  | .none, .life => true
  | .life, _ => false
  | .days _, .life | .years _, .life => true
  | .days a, .days b => a < b
  | .days a, .years b => a < 365 * b
  | .years a, .days b => 366 * a < b
  | .years a, .years b => a < b

/-- § 7.177(a): "intentionally or knowingly, with respect to the person's
conduct, violates" one of (a)(1)–(5). A higher mental state proves a lower one
(Penal Code § 6.02(e)), so "knowing or higher". -/
def s7177a (c : Conduct) : Bool := Mental.knowing.rank ≤ c.mental.rank && c.violatesListed

/-- § 7.177(b): "punishable for an individual under Section 7.187(1)(B) or
Section 7.187(2)(C) or both". -/
def s7177b : FineLetter × ConfLetter := (.B, .C)

/-- § 7.177(c): "for a person other than an individual under Section 7.187(1)(C)". -/
def s7177c : FineLetter := .C

/-- § 7.179(b): "for an individual under Section 7.187(1)(C) or Section
7.187(2)(D) or both". -/
def s7179b : FineLetter × ConfLetter := (.C, .D)

/-- § 7.179(c): "for a person other than an individual under Section 7.187(1)(D)". -/
def s7179c : FineLetter := .D

/-- § 7.182(a): "recklessly, with respect to the person's conduct, emits an air
contaminant that places another person in imminent danger ..., unless the
emission is made in strict compliance". Reckless or higher (§ 6.02(e)). -/
def s7182a (c : Conduct) : Bool :=
  Mental.reckless.rank ≤ c.mental.rank && c.emits && c.placesInDanger && !c.strictCompliance

/-- § 7.182(b): "for an individual under Section 7.187(1)(D) or Section
7.187(2)(F) or both". -/
def s7182b : FineLetter × ConfLetter := (.D, .F)

/-- § 7.182(c): "for a person other than an individual under Section 7.187(1)(E)". -/
def s7182c : FineLetter := .E

/-- § 7.183(a): "intentionally or knowingly, with respect to the person's
conduct, emits an air contaminant with the knowledge that the person is placing
another person in imminent danger ... unless the emission is made in strict
compliance". Knowledge of a circumstance is being "aware ... that the
circumstances exist" (Penal Code § 6.03(b)), so the danger must in fact exist:
`placesInDanger` as well as `knowsOfDanger`. -/
def s7183a (c : Conduct) : Bool :=
  Mental.knowing.rank ≤ c.mental.rank && c.emits && c.placesInDanger && c.knowsOfDanger &&
    !c.strictCompliance

/-- § 7.183(b): "for an individual under Section 7.187(1)(E) or Section
7.187(2)(F) or both". -/
def s7183b : FineLetter × ConfLetter := (.E, .F)

/-- § 7.183(c): "for a person other than an individual under Section 7.187(1)(F)". -/
def s7183c : FineLetter := .F

/-- § 7.252(1): "the conduct charged was freely consented to by the person
endangered and that the danger and conduct charged were reasonably foreseeable
hazards of the person's occupation ... and the person endangered had been made
aware of the risks involved before giving consent". -/
def s7252_1 (e : Endangerment) : Bool :=
  e.freelyConsented && e.foreseeableHazard && e.awareBeforeConsent

/-- § 7.252(2): "the person charged was an employee who was carrying out the
person's normal activities and was acting under orders from the person's
employer, unless the person charged engaged in knowing and wilful violations". -/
def s7252_2 (e : Endangerment) : Bool :=
  e.employee && e.normalActivities && e.underOrders && !e.knowingAndWilful

/-- § 7.252: "It is an affirmative defense to prosecution under Section ...
7.182, or 7.183 that: (1) ...; or (2) ...". Of this block's offenses only those
two are named. -/
def s7252 (o : Offense) (e : Endangerment) : Bool :=
  (o == .s7182 || o == .s7183) && (s7252_1 e || s7252_2 e)

/-- The fine paragraph each section picks, from its (b) and (c). -/
def fineLetter : Offense → Defendant → FineLetter
  | .s7177, .individual => s7177b.1 | .s7177, .other => s7177c
  | .s7179, .individual => s7179b.1 | .s7179, .other => s7179c
  | .s7182, .individual => s7182b.1 | .s7182, .other => s7182c
  | .s7183, .individual => s7183b.1 | .s7183, .other => s7183c

/-- The confinement paragraph each section picks: only (b), for an individual. -/
def confLetter : Offense → Defendant → Option ConfLetter
  | .s7177, .individual => some s7177b.2
  | .s7179, .individual => some s7179b.2
  | .s7182, .individual => some s7182b.2
  | .s7183, .individual => some s7183b.2
  | _, .other => none

/-- § 7.188: on a prior conviction "of the same offense under this subchapter,
the maximum punishment is doubled with respect to both the fine and
confinement". The minimum is untouched. -/
def repeatFine (r : FineRange) : FineRange := { r with max := 2 * r.max }

/-- § 7.188, for confinement: the cap is doubled. -/
def doubleTerm : Term → Term
  | .days n => .days (2 * n)
  | .years n => .years (2 * n)
  | t => t

/-- The fine range for a section and defendant, doubled under § 7.188 when a
prior conviction of the same offense is shown. None of §§ 7.177, 7.179, 7.182,
7.183 "specifies otherwise". -/
def fineRange (o : Offense) (d : Defendant) (priorSame : Bool) : FineRange :=
  let r := a1 0 (fineLetter o d)
  if priorSame then repeatFine r else r

/-- The confinement cap, doubled likewise; `none` for a non-individual. -/
def confCap (o : Offense) (d : Defendant) (priorSame : Bool) : Option Term :=
  (confLetter o d).map fun l => if priorSame then doubleTerm (a2 l) else a2 l

/-- A fine of `x` cents is inside the range. -/
def fineAllowed (r : FineRange) (x : Cents) : Bool := r.min ≤ x && x ≤ r.max

/-! ### § 7.187(b): outdoor burning -/

/-- No prior violation: a "first violation". -/
def first (b : Burning) : Bool := b.priors.isEmpty

/-- § 7.187(b)(1): Class C "if the violation is a first violation and does not
involve the burning of" a (b)(1) substance. -/
def b1 (b : Burning) : Bool := first b && !b.now.list1

/-- § 7.187(b)(2)(A): "the violation does not involve the burning of: (i)
substances described by Subdivision (1); or (ii)" the (A)(ii) list. -/
def b2A (b : Burning) : Bool := !b.now.list1 && !b.now.list2

/-- No prior violation involved a (b)(1) or (b)(2)(A)(ii) substance. -/
def priorsClean (b : Burning) : Bool := b.priors.all fun p => !p.list1 && !p.list2

/-- § 7.187(b)(2)(B): "the violation involves the burning of substances
described by Paragraph (A)(ii) and none of the prior violations involved the
burning of substances described by Subdivision (1) or Paragraph (A)(ii)". -/
def b2B (b : Burning) : Bool := b.now.list2 && priorsClean b

/-- § 7.187(b)(2): Class B "if the violation is a second or subsequent violation
and" (A) or (B). -/
def b2 (b : Burning) : Bool := !first b && (b2A b || b2B b)

/-- § 7.187(b)(3)(A): Class A if the violation "involves the burning of
substances described by Subdivision (1)". -/
def b3A (b : Burning) : Bool := b.now.list1

/-- § 7.187(b)(3)(B): Class A if the violation "is a second or subsequent
violation and involves the burning of substances described by Subdivision
(2)(A)(ii) and one or more of the prior violations involved" a listed substance. -/
def b3B (b : Burning) : Bool :=
  !first b && b.now.list2 && b.priors.any fun p => p.list1 || p.list2

/-- § 7.187(b), read literally: grade `g` applies if a subdivision for `g` is met. -/
def bApplies (b : Burning) : Grade → Bool
  | .classC => b1 b
  | .classB => b2 b
  | .classA => b3A b || b3B b
  | _ => false

/-- The grade under § 7.187(b). **A choice:** where (b)(2)(B) and (b)(3)(A) both
apply (`b_gives_two_grades`) this takes Class A. Nothing in (b) says which
governs; under this reading (b)(3)(A) means what it says, that burning a (b)(1)
substance is always Class A. -/
def burningGrade (b : Burning) : Grade :=
  if bApplies b .classA then .classA else if bApplies b .classB then .classB else .classC

/-- Highest fine for an individual's outdoor-burning conviction, in cents, under
Penal Code §§ 12.21–12.23 (`maxFine` is in dollars; an entity is under § 12.51,
not modelled).

**A choice:** § 7.188 doubling is not applied on top of § 7.187(b). The text
points both ways (`burning_7188_readings_differ`).
* For doubling, and the more literal reading: § 7.188 reaches every offense
  "under this subchapter" "unless the section creating the offense specifies
  otherwise". The creating section is § 7.177(a)(5) (Health and Safety Code
  § 382.018 only empowers the commission to make burning rules), and § 7.177
  specifies nothing. § 7.187(b) displaces only "Section 7.177(a)(5)", whereas
  § 7.1831(b) shows the drafters writing "Notwithstanding any other law" when
  they meant to exclude everything else. And (b) grades by prior *violations*,
  § 7.188 by a prior *conviction*, so they do not count the same thing.
* Against: (b) calls it "an offense under Section 382.018", not one under this
  subchapter, and makes it "punishable as a Class B misdemeanor" (or C or A), a
  class whose punishment Penal Code § 12.22 fixes; doubling would leave a
  "Class B" offense outside that class's range, and (b) already climbs by priors.
The default here goes against the more literal reading of § 7.188. -/
def burningMaxFine (b : Burning) : Cents := maxFine (burningGrade b) * 100

/-- The other reading: § 7.188 also doubles the maximum when a prior conviction
of the same offense is shown. For an individual, like `burningMaxFine`. -/
def burningMaxFineDoubled (b : Burning) (priorConviction : Bool) : Cents :=
  if priorConviction then 2 * burningMaxFine b else burningMaxFine b

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.WA, "7.177"), (.WA, "7.179"), (.WA, "7.182"), (.WA, "7.183"), (.WA, "7.187"),
   (.WA, "7.188"), (.WA, "7.186"), (.WA, "7.001"), (.WA, "7.251"), (.WA, "7.252"),
   (.WA, "7.256"), (.HS, "382.018"), (.PE, "6.02"),
   (.PE, "6.03"), (.PE, "12.21"), (.PE, "12.22"), (.PE, "12.23"), (.PE, "12.51"),
   (.WA, "7.1831"), (.GV, "311.005")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The tables -/

/-- Down the fine table, (A) to (G), neither the floor nor the ceiling ever
falls. (H) depends on the fee and is left out. -/
theorem a1_monotone (fee : Cents) (x y : FineLetter) (hx : x ≠ .H) (hy : y ≠ .H)
    (h : x.rank ≤ y.rank) :
    (a1 fee x).min ≤ (a1 fee y).min ∧ (a1 fee x).max ≤ (a1 fee y).max := by
  cases x <;> cases y <;> simp_all [a1, FineLetter.rank]

/-- Each confinement paragraph is longer than the one before it, whether a year
is counted as 365 days or 366: the table orders the same both ways. -/
theorem a2_strictly_increasing (x y : ConfLetter) (h : x.rank < y.rank) :
    shorter (a2 x) (a2 y) = true := by
  cases x <;> cases y <;> simp_all [a2, shorter, ConfLetter.rank]

/-- **The references omit "(a)".** Since § 7.187 was divided into (a) and (b),
it has no top-level (1) or (2), and the four sections cite "Section 7.187(1)(B)",
"Section 7.187(2)(C)" and so on. They cannot mean (b): (b)(1) has no lettered
paragraphs at all, and (b)(2) has only (A) and (B), while every confinement
paragraph picked is (C) or later. So they are read as citing (a)(1) and (a)(2). -/
theorem refs_cannot_be_to_b (o : Offense) :
    (confLetter o .individual).all (fun l => 2 ≤ l.rank) = true := by
  cases o <;> decide

/-! ### Individuals and other persons -/

/-- For every offense, the fine paragraph for a person other than an individual
is the next one down the table from the individual's. -/
theorem entity_letter_is_next (o : Offense) :
    (fineLetter o .other).rank = (fineLetter o .individual).rank + 1 := by
  cases o <;> rfl

/-- So an entity's fine range is never below an individual's, floor or ceiling. -/
theorem entity_fine_at_least_individual (o : Offense) (p : Bool) :
    (fineRange o .individual p).min ≤ (fineRange o .other p).min ∧
    (fineRange o .individual p).max ≤ (fineRange o .other p).max := by
  cases o <;> cases p <;>
    simp [fineRange, repeatFine, fineLetter, a1, s7177b, s7177c, s7179b, s7179c,
      s7182b, s7182c, s7183b, s7183c]

/-- An individual's repeat-offense ceiling under § 7.188 equals an entity's
first-offense ceiling for §§ 7.177, 7.182 and 7.183, but not for § 7.179
($200,000 against $250,000). -/
theorem repeat_individual_meets_entity (o : Offense) :
    (fineRange o .individual true).max = (fineRange o .other false).max ↔ o ≠ .s7179 := by
  cases o <;>
    simp [fineRange, repeatFine, fineLetter, a1, s7177b, s7177c, s7179b, s7179c,
      s7182b, s7182c, s7183b, s7183c]

/-! ### Knowing and reckless endangerment -/

/-- § 7.183 is the narrower offense: conduct that meets it also meets § 7.182,
because knowing proves reckless (Penal Code § 6.02(e)). -/
theorem knowing_is_reckless (c : Conduct) (h : s7183a c = true) : s7182a c = true := by
  simp only [s7183a, s7182a, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at *
  obtain ⟨⟨⟨⟨hm, he⟩, hd⟩, _⟩, hs⟩ := h
  refine ⟨⟨⟨?_, he⟩, hd⟩, hs⟩
  simp [Mental.rank] at hm ⊢
  omega

/-- And strictly narrower: reckless endangerment need not be knowing. -/
theorem reckless_need_not_be_knowing :
    ∃ c : Conduct, s7182a c = true ∧ s7183a c = false :=
  ⟨{ mental := .reckless, emits := true, placesInDanger := true }, by decide⟩

/-- The knowing tier's fine is at least the reckless tier's, for every defendant,
first offense or repeat. -/
theorem knowing_fine_at_least_reckless (d : Defendant) (p : Bool) :
    (fineRange .s7182 d p).min ≤ (fineRange .s7183 d p).min ∧
    (fineRange .s7182 d p).max ≤ (fineRange .s7183 d p).max := by
  cases d <;> cases p <;>
    simp [fineRange, repeatFine, fineLetter, a1, s7182b, s7182c, s7183b, s7183c]

/-- But not its confinement: both §§ 7.182(b) and 7.183(b) pick § 7.187(2)(F),
five years. Knowing endangerment carries no more confinement than reckless. -/
theorem knowing_confinement_same_as_reckless (p : Bool) :
    confCap .s7183 .individual p = confCap .s7182 .individual p := by
  cases p <;> rfl

/-- A repeat reckless endangerment can be punished more than a first knowing
one: the same $500,000 ceiling, and ten years' confinement against five. -/
theorem repeat_reckless_vs_first_knowing :
    (fineRange .s7182 .individual true).max = (fineRange .s7183 .individual false).max ∧
    confCap .s7182 .individual true = some (.years 10) ∧
    confCap .s7183 .individual false = some (.years 5) := by
  simp [fineRange, repeatFine, fineLetter, a1, confCap, confLetter, a2, doubleTerm,
    s7182b, s7183b]

/-! ### § 7.252: affirmative defenses to endangerment -/

-- An employee doing his normal work under his employer's orders recklessly emits:
-- § 7.182(a) is met, and § 7.252(2) is a defense, unless the violations were
-- knowing and wilful.
#guard s7182a { mental := .reckless, emits := true, placesInDanger := true } &&
  s7252 .s7182 { employee := true, normalActivities := true, underOrders := true }
#guard !s7252 .s7182
  { employee := true, normalActivities := true, underOrders := true, knowingAndWilful := true }
-- Informed consent to an occupational hazard is a defense under either section,
-- and not one to § 7.177.
#guard
  let e : Endangerment :=
    { freelyConsented := true, foreseeableHazard := true, awareBeforeConsent := true }
  s7252 .s7182 e && s7252 .s7183 e && !s7252 .s7177 e
-- Consent given before the person was told of the risks is not enough.
#guard !s7252 .s7183 { freelyConsented := true, foreseeableHazard := true }

/-! ### § 7.188: doubling -/

/-- Doubling keeps the order of confinement caps, however long a year is. -/
theorem doubling_keeps_order (s t : Term) (h : shorter s t = true) :
    shorter (doubleTerm s) (doubleTerm t) = true := by
  cases s <;> cases t <;> simp_all [shorter, doubleTerm] <;> omega

/-- Doubling keeps the order of fine ceilings too, and every fine allowed for a
first offense is still allowed for a repeat: § 7.188 raises only the maximum. -/
theorem doubling_keeps_fines (r s : FineRange) (h : r.max ≤ s.max) (x : Cents)
    (hx : fineAllowed r x = true) :
    (repeatFine r).max ≤ (repeatFine s).max ∧ fineAllowed (repeatFine r) x = true := by
  obtain ⟨rmin, rmax⟩ := r
  obtain ⟨smin, smax⟩ := s
  simp only [fineAllowed, repeatFine, Bool.and_eq_true, decide_eq_true_eq] at *
  obtain ⟨h1, h2⟩ := hx
  exact ⟨Nat.mul_le_mul_left 2 h, decide_eq_true h1,
    decide_eq_true (Nat.le_trans h2 (Nat.le_mul_of_pos_left rmax (by decide)))⟩

/-! ### § 7.187(b): outdoor burning -/

/-- "One or more of the prior violations involved" a listed substance ((b)(3)(B))
is exactly the negation of "none of the prior violations involved" one ((b)(2)(B)). -/
theorem some_prior_iff_not_clean (l : List Burned) :
    (l.any fun p => p.list1 || p.list2) = !(l.all fun p => !p.list1 && !p.list2) := by
  induction l with
  | nil => rfl
  | cons p t ih =>
    rcases p with ⟨p1, p2⟩
    cases p1 <;> cases p2 <;> simp_all

/-- (b)(3)(B) restated with `priorsClean`, the test (b)(2)(B) uses. -/
theorem b3B_eq (b : Burning) : b3B b = (!first b && b.now.list2 && !priorsClean b) := by
  simp only [b3B, priorsClean, some_prior_iff_not_clean]

/-- (b) leaves no outdoor burning ungraded: one of (b)(1)–(3) always applies. -/
theorem b_no_gap (b : Burning) : bApplies b (burningGrade b) = true := by
  simp only [burningGrade, bApplies, b1, b2, b2A, b2B, b3A, b3B_eq]
  rcases Bool.eq_false_or_eq_true (first b) with hf | hf <;>
  rcases Bool.eq_false_or_eq_true (priorsClean b) with hc | hc <;>
  rcases Bool.eq_false_or_eq_true b.now.list1 with h1 | h1 <;>
  rcases Bool.eq_false_or_eq_true b.now.list2 with h2 | h2 <;>
  simp [hf, hc, h1, h2]

/-- **(b) gives two grades for one set of facts.** A second violation that burns
both chemical waste ((b)(1)) and plastics ((b)(2)(A)(ii)), after a prior that
burned neither, is Class B under (b)(2)(B), which does not exclude (b)(1)
substances, and Class A under (b)(3)(A). -/
theorem b_gives_two_grades :
    ∃ b : Burning, bApplies b .classB = true ∧ bApplies b .classA = true :=
  ⟨{ now := { list1 := true, list2 := true }, priors := [{}] }, by decide⟩

/-- `burningGrade` is the highest grade (b) gives. -/
theorem burningGrade_is_highest (b : Burning) (g : Grade) (h : bApplies b g = true) :
    g ≤ burningGrade b := by
  show g.rank ≤ (burningGrade b).rank
  cases g <;> simp only [bApplies] at h <;> simp only [burningGrade] <;>
    (repeat' split) <;> simp_all [Grade.rank, bApplies]

/-- One more prior violation never lowers the grade. -/
theorem prior_never_lowers (b : Burning) (p : Burned) :
    burningGrade b ≤ burningGrade { b with priors := p :: b.priors } := by
  show (burningGrade b).rank ≤ (burningGrade { b with priors := p :: b.priors }).rank
  have hf : first { b with priors := p :: b.priors } = false := rfl
  have hc : priorsClean { b with priors := p :: b.priors }
      = (!p.list1 && !p.list2 && priorsClean b) := by simp [priorsClean]
  simp only [burningGrade, bApplies, b2, b2A, b2B, b3A, b3B_eq, hf, hc]
  rcases Bool.eq_false_or_eq_true (first b) with hf | hf <;>
  rcases Bool.eq_false_or_eq_true (priorsClean b) with hc | hc <;>
  rcases Bool.eq_false_or_eq_true b.now.list1 with h1 | h1 <;>
  rcases Bool.eq_false_or_eq_true b.now.list2 with h2 | h2 <;>
  rcases Bool.eq_false_or_eq_true p.list1 with h3 | h3 <;>
  rcases Bool.eq_false_or_eq_true p.list2 with h4 | h4 <;>
  simp [hf, hc, h1, h2, h3, h4, Grade.rank]

/-- The carve-out cuts both ways against § 7.177(b), which would otherwise
govern a violation of a burning rule ((a)(5)). A Class C ceiling ($500) is below
the $1,000 floor of § 7.187(1)(B), when a fine is imposed (§ 7.177(b) also
permits confinement alone); a Class A cap (one year) is longer than the 180 days
of § 7.187(2)(C). -/
theorem carveout_cuts_both_ways :
    maxFine .classC * 100 < (a1 0 s7177b.1).min ∧
    shorter (a2 s7177b.2) (maxConfinement .classA) = true := by
  decide

/-- **Whether § 7.188 reaches § 7.187(b) matters.** A second plain violation
after a conviction for the first is Class B under (b)(2)(A). On the doubling
reading its fine ceiling is a Class A misdemeanor's ($4,000), above the $2,000
that Penal Code § 12.22 allows for the Class B misdemeanor (b) calls it. -/
theorem burning_7188_readings_differ :
    ∃ b : Burning, burningGrade b = .classB ∧
      burningMaxFineDoubled b true = maxFine .classA * 100 ∧
      maxFine .classB * 100 < burningMaxFineDoubled b true :=
  ⟨{ priors := [{}] }, by decide⟩

/-! ### Worked cases -/

-- A first burning of plastics is Class C; the second is Class B; after a prior
-- plastics burning, Class A.
example : burningGrade { now := { list2 := true } } = .classC := by decide
example : burningGrade { now := { list2 := true }, priors := [{}] } = .classB := by decide
example : burningGrade { now := { list2 := true }, priors := [{ list2 := true }] } = .classA := by
  decide
-- Heavy oils, first time: Class A.
example : burningGrade { now := { list1 := true } } = .classA := by decide
-- A $750 fine is too low for an individual under § 7.177 ($1,000 floor).
example : fineAllowed (fineRange .s7177 .individual false) 750_00 = false := by decide
-- A company convicted a second time under § 7.183: up to $2,000,000, at least $5,000.
example : fineRange .s7183 .other true = ⟨5_000_00, 2_000_000_00⟩ := by rfl
-- An individual convicted a second time under § 7.179: up to two years.
example : confCap .s7179 .individual true = some (.years 2) := by rfl

/-! ### Questions for case law -/

namespace CaseLaw

/-- `burningGrade` depends on this (`b_gives_two_grades`). -/
def burningOverlap : OpenQuestion where
  sections := [(.WA, "7.187")]
  question := "A second or subsequent outdoor-burning violation involves both a § 7.187(b)(1) \
    substance and a (b)(2)(A)(ii) substance, and no prior violation involved either. \
    (b)(2)(B) makes it Class B and (b)(3)(A) Class A. Which governs?"
  assumed := "Class A under (b)(3)(A) (`burningGrade` takes the higher grade)."

/-- `burningMaxFine` depends on this (`burning_7188_readings_differ`). -/
def burning7188 : OpenQuestion where
  sections := [(.WA, "7.187"), (.WA, "7.188")]
  question := "Does § 7.188 double the maximum punishment of an outdoor-burning conviction \
    graded under § 7.187(b), when the defendant was previously convicted of the same offense? \
    For: § 7.188 covers offenses under the subchapter unless 'the section creating the \
    offense' (§ 7.177(a)(5)) specifies otherwise, and it does not; § 7.187(b) overrides \
    only 'Section 7.177(a)(5)', not 'any other law' as § 7.1831(b) does; (b) counts prior \
    violations, § 7.188 a prior conviction. Against: (b) speaks of 'an offense under \
    Section 382.018' and makes it 'punishable as a Class B misdemeanor' (or C or A), \
    whose range Penal Code § 12.22 fixes."
  assumed := "No, against the more literal reading of § 7.188: § 7.187(b) alone sets the \
    punishment (`burningMaxFine`, not `burningMaxFineDoubled`)."

theorem burningOverlap_settled : Settled burningOverlap := sorry
theorem burning7188_settled : Settled burning7188 := sorry

end CaseLaw

end TxLaw.Rules.WA.CleanAirActOffenses
