import TxLaw.Rules.Core

/-!
# Occupations Code § 1956.040: metal recycling offenses and how they are graded

The criminal-penalty section of Subchapter A-3 of Chapter 1956 (practice by
metal recycling entities): what grade each offense is, how a prior conviction
raises it, the catalytic-converter and explosive-device rules, the $10,000 fine
cap of (a-2), the 10 percent collection fee of (a-4), the storage window of
(c-4) and the cease-business order of (d). Written from the official text as
downloaded (current through 2025), in three parts: types, the text clause by
clause, statements and proofs.

Naming: a hyphenated subsection becomes an underscore and a numbered paragraph
a plain digit, so `a_2` is (a-2), `b_1` is (b-1), `b1` is (b)(1), `d2` is (d)(2).

Left open by the words, and stated as theorems instead of settled quietly:

* (a) steps up on a prior conviction "of a violation of this subchapter". A
  prior (a-1) conviction for violating § 1956.021 or § 1956.023(d) is a
  conviction under this subchapter's § 1956.040 for violating a section of
  Subchapter A-2. The two readings grade one set of facts differently
  (`a_subchapter_readings_differ`).
* (a-2) makes an (a-1) offense "a Class A misdemeanor, except that any fine
  imposed may not exceed $10,000". Read as a second cap on top of § 12.21's
  $4,000 it would change nothing for an individual (`a_2_readings_differ`),
  though it would still limit a business entity's Penal Code § 12.51 fine
  (`a_2_limits_entity_gain_fine`); this file reads it as replacing the Class A
  cap.
* The $10,000 words sit in the Class A sentence of (a-2). This file does not
  carry them over to the repeat state jail felony, where a business entity's cap
  is § 12.51's, not § 12.35(b)'s (`a_2_entity_cap_rises_with_prior`).
* (c-5) speaks of "the detonation of an explosive device", not "the" device of
  the offense (`c_5_readings_differ`).
* (d)(1) says "a first offense" without saying first of what; on one reading
  both paragraphs of (d) reach the same entity (`d_overlaps_on_narrow_reading`).

Not modelled: whether the conduct violates §§ 1956.021, 1956.023(d),
1956.036(a), 1956.038 or 1956.039 at all; "knowingly"; whether property is
stolen or is "regulated material" (§ 1956.001(9)–(10); a catalytic converter is
regulated metal only when "not attached to a vehicle"); what an "explosive
device" is (§ 1956.001(6-a)); the documentation rules of § 1956.032(h);
restitution under (d-1); the comptroller account of (a-4)(1)–(2); prosecution
under other law (e); § 12.35(c); priors under earlier versions of the section;
whether a business entity is criminally responsible at all (Penal Code § 7.22,
which for a felony asks in (b) that the governing body or a high managerial
agent authorized, performed or recklessly tolerated it, among other acts).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.OC.MetalRecyclingOffenses

open TxLaw.Rules

/-! ## 1. Types -/

/-- The sections whose knowing violation is an offense under (a-1). -/
inductive A1Section where
  /-- § 1956.021: acting as a metal recycling entity without registration (Subchapter A-2). -/
  | s021
  /-- § 1956.023(d): acting on an expired certificate (Subchapter A-2). -/
  | s023d
  /-- § 1956.036(a): the electronic transaction report (Subchapter A-3). -/
  | s036a
  /-- § 1956.039: hours for purchasing (Subchapter A-3). -/
  | s039
  deriving DecidableEq, Repr

/-- The offenses § 1956.040 creates, by the subsection that defines each. -/
inductive Offense where
  /-- (a): knowingly violating § 1956.038. -/
  | a
  /-- (a-1): knowingly violating one of the listed sections. -/
  | a_1 (s : A1Section)
  /-- (b)(1): knowingly buying stolen regulated material. -/
  | b1
  /-- (b)(2): knowingly buying burned insulated communications wire without the
  fire-salvage documentation. -/
  | b2
  /-- (c): knowingly selling stolen regulated material. -/
  | c
  /-- (c-1): knowingly selling an explosive device to a metal recycling entity. -/
  | c_1
  /-- (c-2): a metal recycling entity knowingly buying an explosive device. -/
  | c_2
  /-- (c-4): a metal recycling entity knowingly storing an explosive device. -/
  | c_4
  deriving DecidableEq, Repr

/-- A prior conviction, as (a), (a-2), (b-1), (b-2), (c) and (d)(2) ask about it. -/
structure Prior where
  /-- The subsection of § 1956.040 the conviction was under; `none` for a
  conviction under any other law. -/
  under : Option Offense := none
  /-- (a): the violation "involv[ed] a catalytic converter"; (b-2): "the
  regulated material purchased was a catalytic converter". -/
  catalytic : Bool := false
  deriving DecidableEq, Repr

/-- The facts of the offense on trial. -/
structure Facts where
  /-- Which offense. -/
  offense : Offense
  /-- (a): the offense is one "involving a catalytic converter"; (b-2): "the
  regulated material purchased was a catalytic converter". Ignored for the
  other offenses. -/
  catalytic : Bool := false
  /-- Prior convictions "shown on trial of the offense". -/
  priors : List Prior := []
  /-- (c-5): "a person suffered death or serious bodily injury, as defined by
  Section 1.07, Penal Code, as a result of the detonation of an explosive device". -/
  deathOrSBI : Bool := false
  /-- (c-5): the device that detonated was the device the offense concerned.
  The words do not ask this; see `c_5_readings_differ`. -/
  sameDevice : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- "a violation of this subchapter" (a). § 1956.040 is in Subchapter A-3
(§§ 1956.030–1956.041); §§ 1956.021 and 1956.023 are in Subchapter A-2.
**A choice:** a prior counts if the rule broken is in Subchapter A-3: every
offense § 1956.040 itself defines, and (a-1) only for § 1956.036(a) or
§ 1956.039. The other reading counts every conviction under § 1956.040
(`underSection1956040`); see `a_subchapter_readings_differ`. -/
def inSubchapter (p : Prior) : Bool :=
  match p.under with
  | none => false
  | some (.a_1 s) => s == .s036a || s == .s039
  | some _ => true

/-- A conviction "under this section", § 1956.040. Used by (d)(2), and the
other reading of "a violation of this subchapter" in (a). -/
def underSection1956040 (p : Prior) : Bool := p.under.isSome

/-- (a), with the test for "a violation of this subchapter" as a parameter.
"Class A misdemeanor unless ... previously been convicted of a violation of this
subchapter, in which event ... a state jail felony. An offense under this
subsection involving a catalytic converter is a state jail felony unless ...
previously been convicted of a violation of this subchapter involving a
catalytic converter, in which event ... a felony of the third degree."
The catalytic sentence is what "Except as otherwise provided by this
subsection" points to, so it governs a catalytic offense. -/
def aWith (counts : Prior → Bool) (catalytic : Bool) (priors : List Prior) : Grade :=
  if catalytic then
    if priors.any (fun p => counts p && p.catalytic) then .third else .stateJail
  else
    if priors.any counts then .stateJail else .classA

/-- (a), with "this subchapter" read as `inSubchapter`. -/
def a (catalytic : Bool) (priors : List Prior) : Grade := aWith inSubchapter catalytic priors

/-- (a-2), first sentence: "a Class A misdemeanor"; second sentence: "previously
been convicted of a violation of that subsection, the offense is a state jail felony". -/
def a_2 (priors : List Prior) : Grade :=
  if priors.any (fun p => p.under matches some (.a_1 _)) then .stateJail else .classA

/-- (a-2): "any fine imposed may not exceed $10,000", in cents, for an
individual convicted of an (a-1) offense of grade `g`; a business entity is
under `a_2EntityFineCap`. **A choice:** the exception replaces § 12.21(1)'s
$4,000 for the Class A grade, since an exception to the grade that names a
higher figure reads as raising the cap; the other reading, an extra cap, leaves
an individual at $4,000 (`a_2_readings_differ`). For a state jail felony the cap
is § 12.35(b)'s, also $10,000. -/
def a_2FineCap (g : Grade) : Nat := if g == .classA then 10_000_00 else min (maxFine g * 100) 10_000_00

/-- (a-2) read as a second cap on top of the grade's own, for an individual. -/
def a_2FineCapCumulative (g : Grade) : Nat := min (maxFine g * 100) 10_000_00

/-- Penal Code § 12.51(b)–(c), for the two grades an (a-1) offense can have: the
most a court may fine "a corporation, an association, a limited liability
company, or another business entity", before (a-2)'s own limit. (b)(2) $10,000
for a Class A misdemeanor; (b)(1) $20,000 for a felony; (b)(4) $50,000 if "an
individual suffers serious bodily injury or death" as a result; (c) "in lieu of"
these, "double the amount gained or caused ... to be lost or damaged, whichever
is greater" (`gainOrLoss` is that greater amount, 0 without such a finding). -/
def entityCap1251 (g : Grade) (gainOrLoss : Cents) (seriousInjuryOrDeath : Bool) : Cents :=
  max (if seriousInjuryOrDeath then 50_000_00 else if g.isFelony then 20_000_00 else 10_000_00)
    (2 * gainOrLoss)

/-- (a-2) for a business entity, which § 12.51 fines (§ 1.03(b)). Class A: "any
fine imposed may not exceed $10,000", which limits the § 12.51(b)(4) and (c)
amounts too. State jail felony: the second sentence of (a-2) sets no limit, so
§ 12.51's. **A choice:** the $10,000 words stay in their own sentence; see
`CaseLaw.a2CapOnRepeatOffense`. A metal recycling entity that is a sole
proprietor is an individual, under `a_2FineCap`. -/
def a_2EntityFineCap (g : Grade) (gainOrLoss : Cents := 0)
    (seriousInjuryOrDeath : Bool := false) : Cents :=
  if g == .classA then 10_000_00 else entityCap1251 g gainOrLoss seriousInjuryOrDeath

/-- (a-3): "an affirmative defense to prosecution of a violation of Section
1956.021 or 1956.023(d) that the person made a diligent effort to obtain or
renew a certificate of registration at the time of the violation". -/
def a_3 (s : A1Section) (diligentEffort : Bool) : Bool :=
  (s == .s021 || s == .s023d) && diligentEffort

/-- (a-4): a municipality or county "may retain 10 percent of the money
collected from a fine" for an (a-1) offense. **A choice:** cents are rounded
down, so the remainder remitted is never short. -/
def a_4Retained (collected : Nat) : Nat := collected / 10

/-- (a-4): "the clerk of the court shall remit the remainder ... to the comptroller". -/
def a_4Remitted (collected : Nat) : Nat := collected - a_4Retained collected

/-- (b-1): "Class A misdemeanor unless ... previously been convicted under
Subsection (b), in which event the offense is a state jail felony". -/
def b_1 (priors : List Prior) : Grade :=
  if priors.any (fun p => p.under == some .b1 || p.under == some .b2) then .stateJail else .classA

/-- (b-2): an offense under (b)(1) for a catalytic converter "is a state jail
felony unless ... previously been convicted of an offense under Subsection
(b)(1) in which the regulated material purchased was a catalytic converter, in
which event the offense is a felony of the third degree". -/
def b_2 (priors : List Prior) : Grade :=
  if priors.any (fun p => p.under == some .b1 && p.catalytic) then .third else .stateJail

/-- (c): "a state jail felony unless ... previously been convicted under this
subsection, in which event the offense is a third degree felony". -/
def c (priors : List Prior) : Grade :=
  if priors.any (fun p => p.under == some .c) then .third else .stateJail

/-- (c-5): "a felony of the second degree if ... a person suffered death or
serious bodily injury ... as a result of the detonation of an explosive device".
**A choice:** read as written, any explosive device; `sameDevice` is not asked. -/
def c_5 (f : Facts) : Bool := f.deathOrSBI

/-- (c-5) read as requiring the device of the offense. -/
def c_5SameDevice (f : Facts) : Bool := f.deathOrSBI && f.sameDevice

/-- (c-3) and (c-4), second sentence: "Except as provided by Subsection (c-5),
... a Class A misdemeanor". -/
def c_3 (f : Facts) : Grade := if c_5 f then .second else .classA

/-- The grade of an offense under § 1956.040. -/
def grade (f : Facts) : Grade :=
  match f.offense with
  | .a => a f.catalytic f.priors
  | .a_1 _ => a_2 f.priors
  | .b1 => if f.catalytic then b_2 f.priors else b_1 f.priors
  | .b2 => b_1 f.priors
  | .c => c f.priors
  | .c_1 | .c_2 | .c_4 => c_3 f

/-- (c-4): the entity "is considered to store an explosive device on the
entity's premises beginning not earlier than 72 hours after the time a person
presents the explosive device ... and ending at the time the entity reports" it
to the department. Times in whole hours; `reportedAt = none` if never reported.
**A choice:** storage begins at exactly 72 hours, the earliest the words allow. -/
def c_4Storing (presentedAt : Nat) (reportedAt : Option Nat) (t : Nat) : Bool :=
  presentedAt + 72 ≤ t && (match reportedAt with | none => true | some r => t < r)

/-- (d)(1)–(2): on conviction of a metal recycling entity for an offense under
(b), the longest cease-business order, in days: "30 days ... for each violation
that forms the basis of the conviction for a first offense" and "180 days ...
for each violation ... if ... previously been convicted under this section".
**A choice:** "a first offense" means no prior conviction under § 1956.040,
so exactly one paragraph applies (see `d_overlaps_on_narrow_reading`); and "an
offense punishable under Subsection (b)" is read as an offense under (b),
whose punishment (b-1) and (b-2) set. `none` when (d) does not apply. -/
def d (f : Facts) (metalRecyclingEntity : Bool) (violations : Nat) : Option Nat :=
  if metalRecyclingEntity && (f.offense == .b1 || f.offense == .b2) then
    if f.priors.any underSection1956040 then some (180 * violations)   -- (d)(2)
    else some (30 * violations)                                         -- (d)(1)
  else none

/-- (d)(1) on the narrow reading of "a first offense": no prior conviction under (b). -/
def d1Narrow (f : Facts) : Bool :=
  !f.priors.any (fun p => p.under == some .b1 || p.under == some .b2)

/-- (d)(2): "previously been convicted under this section". -/
def d2 (f : Facts) : Bool := f.priors.any underSection1956040

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.OC, "1956.040"), (.OC, "1956.001"), (.OC, "1956.021"), (.OC, "1956.023"),
   (.OC, "1956.032"), (.OC, "1956.036"), (.OC, "1956.038"), (.OC, "1956.039"),
   (.PE, "1.03"), (.PE, "1.07"), (.PE, "7.21"), (.PE, "7.22"), (.PE, "12.21"), (.PE, "12.33"), (.PE, "12.34"),
   (.PE, "12.35"), (.PE, "12.51")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- A step-up "unless ... previously been convicted": one more prior can only
turn the test from false to true. -/
private theorem stepUp_rank (b c : Bool) (x y : Grade) (hxy : y.rank ≤ x.rank) :
    (if c = true then x else y).rank ≤ (if (b || c) = true then x else y).rank := by
  cases b <;> cases c <;> simp [hxy]

/-- **A prior conviction never lowers the grade**, whatever the offense and
whatever the prior. -/
theorem prior_never_lowers (f : Facts) (p : Prior) :
    grade f ≤ grade { f with priors := p :: f.priors } := by
  show (grade f).rank ≤ (grade { f with priors := p :: f.priors }).rank
  cases h : f.offense <;> cases hc : f.catalytic <;>
    simp only [grade, h, hc, a, aWith, a_2, b_1, b_2, c, List.any_cons, Bool.false_eq_true,
      ite_true, ite_false] <;>
    first
      | exact Nat.le_refl _
      | exact stepUp_rank _ _ _ _ (by decide)

/-- A catalytic converter never lowers the grade under (a) or (b)(1). -/
theorem catalytic_never_lowers (o : Offense) (ho : o = .a ∨ o = .b1) (ps : List Prior) :
    grade { offense := o, priors := ps } ≤ grade { offense := o, catalytic := true, priors := ps } := by
  show (grade _).rank ≤ (grade _).rank
  rcases ho with rfl | rfl <;>
    simp only [grade, a, aWith, b_1, b_2] <;> (repeat' split) <;> simp_all [Grade.rank]

/-- Under (b-2) a prior (b) conviction that did not involve a catalytic
converter changes nothing for a catalytic-converter purchase, though under
(b-1) it raises an ordinary purchase to a state jail felony. -/
theorem b_2_ignores_noncatalytic_priors :
    grade { offense := .b1, catalytic := true, priors := [{ under := some .b2 }] } = .stateJail ∧
    grade { offense := .b1, catalytic := true } = .stateJail ∧
    grade { offense := .b1, priors := [{ under := some .b2 }] } = .stateJail ∧
    grade { offense := .b1 } = .classA := by decide

/-- The explosive-device offenses have no step-up for priors: (c-3), (c-4)
and (c-5) ask nothing about them, so a record of any length leaves the grade
where a first offense would be. -/
theorem explosive_ignores_priors (f : Facts) (ps : List Prior)
    (h : f.offense = .c_1 ∨ f.offense = .c_2 ∨ f.offense = .c_4) :
    grade { f with priors := ps } = grade { f with priors := [] } := by
  rcases h with h | h | h <;> simp only [grade, h, c_3, c_5] <;> rfl

/-- Every grade § 1956.040 assigns lies between Class A and second degree:
nothing in the section is a Class B or C misdemeanor or a first degree felony. -/
theorem grade_bounds (f : Facts) : Grade.classA ≤ grade f ∧ grade f ≤ Grade.second := by
  constructor <;> show Grade.rank _ ≤ Grade.rank _ <;>
    cases h : f.offense <;> cases hd : f.deathOrSBI <;> cases hc : f.catalytic <;>
    simp only [grade, h, hd, hc, a, aWith, a_2, b_1, b_2, c, c_3, c_5, ite_true, ite_false,
      Bool.false_eq_true] <;>
    (repeat' split) <;> decide

/-- **"This subchapter" can be read two ways.** A § 1956.038 violation by a
person once convicted under (a-1) of operating unregistered (§ 1956.021, in
Subchapter A-2): a Class A misdemeanor if the subchapter is that of the rule
broken, a state jail felony if it is that of § 1956.040. -/
theorem a_subchapter_readings_differ :
    let ps : List Prior := [{ under := some (.a_1 .s021) }]
    a false ps = .classA ∧ aWith underSection1956040 false ps = .stateJail := by decide

/-- On either reading, an (a-1) prior for a § 1956.039 hours violation counts. -/
theorem a_hours_prior_counts :
    let ps : List Prior := [{ under := some (.a_1 .s039) }]
    a false ps = .stateJail ∧ aWith underSection1956040 false ps = .stateJail := by decide

/-- An individual's (a-2) fine cap is $10,000 for every (a-1) offense, first or
repeat: a prior raises the grade, not the fine. -/
theorem a_2_cap_ignores_priors (s : A1Section) (ps : List Prior) :
    a_2FineCap (grade { offense := .a_1 s, priors := ps }) = 10_000_00 := by
  simp only [grade, a_2]
  split <;> simp [a_2FineCap, maxFine]

/-- **A business entity's cap does rise with a prior**: $10,000 for a first
(a-1) offense, $20,000 (§ 12.51(b)(1)) for the state jail felony, with no
finding under § 12.51(b)(4) or (c). -/
theorem a_2_entity_cap_rises_with_prior (s s' : A1Section) :
    a_2EntityFineCap (grade { offense := .a_1 s }) = 10_000_00 ∧
    a_2EntityFineCap (grade { offense := .a_1 s, priors := [{ under := some (.a_1 s') }] })
      = 20_000_00 := by
  cases s <;> cases s' <;> decide

/-- **(a-2) read as a second cap does nothing for an individual.** For a first
(a-1) offense, § 12.21(1) already caps the fine at $4,000; only if the exception
replaces that cap does "$10,000" change an individual's fine. -/
theorem a_2_readings_differ (s : A1Section) :
    a_2FineCap (grade { offense := .a_1 s }) = 10_000_00 ∧
    a_2FineCapCumulative (grade { offense := .a_1 s }) = maxFine .classA * 100 := by
  simp [grade, a_2, a_2FineCap, a_2FineCapCumulative, maxFine]

/-- **The $10,000 words do limit a business entity.** An LLC that gained $50,000
could be fined $100,000 for a Class A misdemeanor under § 12.51(c); (a-2) stops
it at $10,000, whether it replaces the ordinary cap or adds to it. -/
theorem a_2_limits_entity_gain_fine :
    entityCap1251 .classA 50_000_00 false = 100_000_00 ∧
    min (entityCap1251 .classA 50_000_00 false) 10_000_00 = 10_000_00 ∧
    a_2EntityFineCap .classA 50_000_00 = 10_000_00 := by decide

/-- (a-4): of an individual's (a-1) fine the county or city keeps at most $1,000,
and what it keeps and what it remits add up to what was collected. A business
entity's repeat-offense fine can be larger, and the 10 percent with it. -/
theorem a_4_split (s : A1Section) (ps : List Prior) (collected : Nat)
    (h : collected ≤ a_2FineCap (grade { offense := .a_1 s, priors := ps })) :
    a_4Retained collected ≤ 1_000_00 ∧ a_4Retained collected + a_4Remitted collected = collected := by
  rw [a_2_cap_ignores_priors] at h
  simp only [a_4Retained, a_4Remitted]
  constructor <;> omega

/-- (c-4): an entity that reports within 72 hours of the device's presentation
is never considered to store it. -/
theorem c_4_prompt_report_never_stores (p r t : Nat) (h : r ≤ p + 72) :
    c_4Storing p (some r) t = false := by
  simp only [c_4Storing, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  omega

/-- **(c-5) says "an explosive device".** Injury from some other device's
detonation makes a sale of a device to an entity second degree as written; on
the reading that requires the device of the offense it stays Class A. -/
theorem c_5_readings_differ :
    let f : Facts := { offense := .c_1, deathOrSBI := true, sameDevice := false }
    grade f = .second ∧ (if c_5SameDevice f then Grade.second else .classA) = .classA := by decide

/-- **(d): the order cap is monotone** in the number of violations and in a
prior conviction under this section. -/
theorem d_monotone (o : Offense) (ho : o = .b1 ∨ o = .b2) (cat : Bool) (p : Prior) (ps : List Prior)
    (v w : Nat) (hvw : v ≤ w) :
    ∃ m n, d { offense := o, catalytic := cat, priors := ps } true v = some m ∧
      d { offense := o, catalytic := cat, priors := p :: ps } true w = some n ∧ m ≤ n := by
  rcases ho with rfl | rfl <;> simp only [d, List.any_cons] <;>
    by_cases h1 : underSection1956040 p = true <;> by_cases h2 : ps.any underSection1956040 = true <;>
    simp (config := { decide := true }) [h1, h2] <;> omega

/-- The order and the grade count different priors. An entity once convicted
under (a-1) of the § 1956.039 hours rule, now convicted of buying stolen
regulated material: the grade under (b-1) is still Class A, but the order may
run 180 days per violation under (d)(2). -/
theorem d_counts_priors_the_grade_ignores :
    let f : Facts := { offense := .b1, priors := [{ under := some (.a_1 .s039) }] }
    grade f = .classA ∧ d f true 2 = some 360 := by decide

/-- **"A first offense" in (d)(1).** If it means a first offense under (b),
an entity whose only prior is a (c) conviction meets both (d)(1) (cap 30 days
per violation) and (d)(2) (180 days). `d` reads "first offense" as no prior
under § 1956.040, so only (d)(2) applies. -/
theorem d_overlaps_on_narrow_reading :
    let f : Facts := { offense := .b1, priors := [{ under := some .c }] }
    d1Narrow f = true ∧ d2 f = true ∧ d f true 1 = some 180 := by decide

/-! ### Worked cases -/

-- False ID shown to sell scrap, no priors: Class A under (a).
example : grade { offense := .a } = .classA := by decide
-- The same to sell a catalytic converter: state jail under (a), second sentence.
example : grade { offense := .a, catalytic := true } = .stateJail := by decide
-- ... with a prior subchapter conviction involving a catalytic converter: third degree.
example : grade { offense := .a, catalytic := true, priors := [{ under := some .b1, catalytic := true }] }
    = .third := by decide
-- Buying a stolen catalytic converter with a prior one: third degree under (b-2).
example : grade { offense := .b1, catalytic := true, priors := [{ under := some .b1, catalytic := true }] }
    = .third := by decide
-- Selling stolen material, second time: third degree under (c).
example : grade { offense := .c, priors := [{ under := some .c }] } = .third := by decide
-- An entity storing a device that injures someone on detonation: second degree under (c-5).
example : grade { offense := .c_4, deathOrSBI := true } = .second := by decide
-- (a-3) covers operating unregistered with a diligent renewal effort, not the hours rule.
example : a_3 .s021 true = true ∧ a_3 .s039 true = false := by decide
-- First (b) conviction, three violations: order up to 90 days under (d)(1).
example : d { offense := .b2 } true 3 = some 90 := by decide
-- A $10,000 (a-1) fine: $1,000 kept locally, $9,000 to the comptroller.
example : a_4Retained 10_000_00 = 1_000_00 ∧ a_4Remitted 10_000_00 = 9_000_00 := by
  simp [a_4Retained, a_4Remitted]
-- An LLC's second § 1956.039 hours offense: state jail felony, fine up to $20,000, of which
-- the county may keep $2,000.
#guard
  let g := grade { offense := .a_1 .s039, priors := [{ under := some (.a_1 .s039) }] }
  g == .stateJail && a_2EntityFineCap g == 20_000_00 && a_4Retained (a_2EntityFineCap g) == 2_000_00
-- The same LLC having gained $50,000: § 12.51(c) allows double. An individual stays at $10,000.
#guard a_2EntityFineCap .stateJail 50_000_00 == 100_000_00 && a_2FineCap .stateJail == 10_000_00
-- § 12.51(b)(4): $50,000 if someone is seriously hurt as a result of the repeat offense.
#guard a_2EntityFineCap .stateJail 0 true == 50_000_00 && a_2EntityFineCap .classA 0 true == 10_000_00

namespace CaseLaw

/-- `inSubchapter`, `a`, `grade`; the other reading is `aWith underSection1956040` (`a_subchapter_readings_differ`). -/
def whatIsAViolationOfThisSubchapter : OpenQuestion where
  sections := [(.OC, "1956.040")]
  question := "For the enhancement in § 1956.040(a), does a prior conviction under (a-1) for \
    violating § 1956.021 or § 1956.023(d) (rules in Subchapter A-2) count as \"a violation of \
    this subchapter\", or only priors for breaking a rule in Subchapter A-3?"
  assumed := "Only priors for breaking a rule in Subchapter A-3: every offense § 1956.040 \
    defines, and (a-1) priors only for § 1956.036(a) or § 1956.039 (`inSubchapter`, `a`)."

/-- `a_2FineCap`, `a_2EntityFineCap`; the other reading, an extra cap, is
`a_2FineCapCumulative` for an individual (`a_2_readings_differ`). Either reading
stops a business entity's first offense at $10,000 (`a_2_limits_entity_gain_fine`). -/
def a2FineCap : OpenQuestion where
  sections := [(.OC, "1956.040"), (.PE, "12.21"), (.PE, "12.51")]
  question := "Does § 1956.040(a-2)'s \"except that any fine imposed may not exceed $10,000\" \
    raise the Class A fine cap above § 12.21's $4,000, or is it only a further cap?"
  assumed := "It replaces the $4,000 cap with $10,000 for the Class A grade (`a_2FineCap`), \
    and it also limits a business entity's Penal Code § 12.51 fine to $10,000 \
    (`a_2EntityFineCap`)."

/-- `a_2EntityFineCap`, `entityCap1251`. -/
def a2CapOnRepeatOffense : OpenQuestion where
  sections := [(.OC, "1956.040"), (.PE, "12.35"), (.PE, "12.51")]
  question := "Does the limit in the first sentence of § 1956.040(a-2), \"any fine imposed may \
    not exceed $10,000\", also bind the state jail felony of the second sentence, holding a \
    business entity below the fines Penal Code § 12.51 allows for a felony?"
  assumed := "No: the limit belongs to the Class A offense, so a business entity's repeat (a-1) \
    offense has § 12.51's caps: $20,000, or $50,000 under (b)(4), or double the gain or loss \
    under (c) (`a_2EntityFineCap`). An individual's cap is $10,000 either way (§ 12.35(b))."

/-- `a_4Retained`, `a_4Remitted`. -/
def a4Rounding : OpenQuestion where
  sections := [(.OC, "1956.040")]
  question := "When 10 percent of a fine collected under § 1956.040(a-4) is not a whole number \
    of cents, how is the retained share rounded?"
  assumed := "Rounded down, with the remainder remitted to the comptroller (`a_4Retained`)."

/-- `c_4Storing`. -/
def c4StorageStart : OpenQuestion where
  sections := [(.OC, "1956.040")]
  question := "Under § 1956.040(c-4), storage begins \"not earlier than 72 hours\" after the \
    device is presented: does it begin exactly at 72 hours, or at some later time?"
  assumed := "Exactly at 72 hours, ending when the report is made (`c_4Storing`)."

/-- `c_5`, `c_3`, `grade`; the other reading is `c_5SameDevice` (`c_5_readings_differ`). -/
def c5WhichDevice : OpenQuestion where
  sections := [(.OC, "1956.040"), (.PE, "1.07")]
  question := "Does § 1956.040(c-5) require that the death or serious bodily injury result from \
    the detonation of the explosive device the (c-1), (c-2) or (c-4) offense concerned, or does \
    any explosive device suffice?"
  assumed := "Any explosive device, as the words say (`c_5`)."

/-- `d`; the narrow reading is `d1Narrow` (`d_overlaps_on_narrow_reading`). -/
def dFirstOffense : OpenQuestion where
  sections := [(.OC, "1956.040")]
  question := "In § 1956.040(d)(1), is \"a first offense\" one with no prior conviction under \
    § 1956.040 (making (d)(1) and (d)(2) complementary), or no prior under Subsection (b); and \
    is \"an offense punishable under Subsection (b)\" an offense under (b)?"
  assumed := "No prior conviction under § 1956.040, and an offense under (b); the cap is the \
    per-violation period times the number of violations (`d`)."

theorem whatIsAViolationOfThisSubchapter_settled : Settled whatIsAViolationOfThisSubchapter := sorry
theorem a2FineCap_settled : Settled a2FineCap := sorry
theorem a2CapOnRepeatOffense_settled : Settled a2CapOnRepeatOffense := sorry
theorem a4Rounding_settled : Settled a4Rounding := sorry
theorem c4StorageStart_settled : Settled c4StorageStart := sorry
theorem c5WhichDevice_settled : Settled c5WhichDevice := sorry
theorem dFirstOffense_settled : Settled dFirstOffense := sorry

end CaseLaw

end TxLaw.Rules.OC.MetalRecyclingOffenses
