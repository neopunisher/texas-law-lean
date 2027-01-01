import TxLaw.Rules.Core

/-!
# Family Code §§ 160.204, 160.606, 160.607, 160.609: presumed fathers and the time to sue

Written from the official text as downloaded (current through 2025), in three
passes: the facts the sections ask about, the text clause by clause, and what
follows from it.

**§ 160.204** makes a man the presumed father of a child in five cases: birth
during his marriage to the mother ((a)(1)); birth "before the 301st day after"
the marriage ends ((a)(2)); the same for a marriage in apparent compliance with
law that is or could be declared invalid ((a)(3)); marriage after the birth
plus a voluntary assertion of paternity in one of three forms ((a)(4)); two
years of living with the child and holding it out as his own ((a)(5)). (b) says
how the presumption may be rebutted.

**§§ 160.606–160.609** limit the time to commence a proceeding to adjudicate
parentage: none when the child has no presumed, acknowledged or adjudicated
father (§ 160.606); the fourth anniversary of the birth when it has a presumed
father (§ 160.607(a)), unless the court finds non-access or a misled presumed
father (§ 160.607(b)); § 160.308's window for a signatory of an acknowledgment
or denial (§ 160.609(a)); the fourth anniversary of the acknowledgment or
adjudication for anyone else but the child (§ 160.609(b)).

Time: every date is a `Day` from `TxLaw.Rules.Core`. § 160.204 counts days
(`Day.plus`) and, in (a)(5), two years of the child's life; the limitation
sections count anniversaries (`plusYears`). Days are whole: a marriage on the
day of the birth is taken to come first. The text turns on which event came
first, which a day count cannot show.

**Gov't Code § 311.014(b)** carries the last day of "any period" past a Saturday,
Sunday or legal holiday. `verdictOn`, which takes the holidays, applies it to the
two fourth anniversaries; `verdict` judges by the anniversary itself.

Proved below: the day-300/day-301 boundary (`born_day_300_vs_301`); (a)(1) and
(a)(2) together cover exactly the days from the wedding to the 300th day after
the marriage ends (`a1_a2_cover_exactly`); (a)(3) adds nothing for a valid
marriage (`a3_adds_nothing_when_valid`); a child can have two presumed fathers
(`two_presumed_fathers`); the four-year boundary (`four_year_boundary`); the
exceptions in § 160.607(b) only lengthen the time: more findings, for any of
the presumed fathers, never make a timely proceeding late
(`exceptions_only_lengthen`); so does § 311.014(b) (`verdictOn_of_verdict`).

Left open by the text and stated, not settled quietly: (a)(2) read literally
reaches a man who married the mother only after the birth
(`a2_literal_reaches_later_marriage`); whether "is married" in (a)(1) and
(a)(2) reaches a marriage that "is or could be declared invalid" (`a1`, `a2`
read it as a valid marriage); § 160.607(b) speaks of "the presumed
father" when there may be two (`exception_with_two_presumed_fathers`); a
presumed father who signs an acknowledgment (§ 160.302(c)) brings both
§ 160.607(a) and § 160.609(b) to bear, with different deadlines
(`presumed_and_acknowledged_two_deadlines`). §§ 160.606–160.609 set no period
for some petitioners at all (`no_period_stated`). § 160.308(c) bars a "collateral
attack" on an acknowledgment after an order affecting the child "notwithstanding
any other provision of this chapter" and does not say whether a non-signatory's
suit under § 160.609(b) is one (`verdict` says not; `verdictIfCollateral`).

Not modelled: whether a marriage is valid, void or voidable (an input); what
"apparent compliance with law" requires; the rescission period of § 160.307
and the grounds of § 160.308(a) (fraud, duress, material mistake), beyond its
"before the issuance of an order" window; standing (§ 160.602); the effect of
an adjudication or a denial (§§ 160.305, 160.637); assisted reproduction
(Subchapter H); what a man must do to have "continuously resided" in the
child's household (his stay is given as its first and last day); under
§ 160.308(c), an order issued while a proceeding is already pending (only the day
of commencement is judged). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.ParentagePresumptionAndLimits

/-! ## 1. Types -/

/-- A marriage, or attempted marriage, between a man and the child's mother. -/
structure Marriage where
  /-- The day of the marriage. (a)(1)–(4) -/
  start : Day
  /-- The day the marriage "is terminated by death, annulment, declaration of
  invalidity, or divorce"; `none` while it lasts. (a)(2), (a)(3) -/
  ended : Option Day := none
  /-- The marriage is valid: not one that "is or could be declared invalid"
  (so `false` covers both void and voidable marriages). (a)(1)–(3); see the
  choice in `a1` and `a2`. -/
  valid : Bool := true
  /-- Entered "in apparent compliance with law". (a)(3), (a)(4) -/
  apparentCompliance : Bool := true
  deriving DecidableEq, Repr

/-- A stay during which "he continuously resided in the household in which the
child resided": its first and last day. (a)(5) -/
structure Residence where
  first : Day
  last : Day
  deriving DecidableEq, Repr

/-- What § 160.204 asks about one man and one child. -/
structure Man where
  /-- His marriage to the mother, if any. (a)(1)–(4) -/
  marriage : Option Marriage := none
  /-- "He voluntarily asserted his paternity of the child." (a)(4) -/
  asserted : Bool := false
  /-- "The assertion is in a record filed with the vital statistics unit." (a)(4)(A) -/
  filedWithVSU : Bool := false
  /-- "He is voluntarily named as the child's father on the child's birth certificate." (a)(4)(B) -/
  namedOnCertificate : Bool := false
  /-- "He promised in a record to support the child as his own." (a)(4)(C) -/
  promisedSupport : Bool := false
  /-- His stay in the child's household, if any; `a5` tests it against "the
  first two years of the child's life". (a)(5) -/
  resided : Option Residence := none
  /-- In those two years "he represented to others that the child was his own".
  The text does not say for how long. (a)(5) -/
  heldOut : Bool := false
  /-- An adjudication under Subchapter G that he is not the father. (b)(1) -/
  adjudicatedNotFather : Bool := false
  /-- He filed a valid denial of paternity. (b)(2) -/
  filedDenial : Bool := false
  /-- Another person filed a valid acknowledgment of paternity, as § 160.305
  provides, in conjunction with that denial. (b)(2) -/
  otherAcknowledged : Bool := false
  /-- His status was "confirmed in a judicial proceeding". § 160.102(13) -/
  confirmed : Bool := false
  deriving DecidableEq, Repr

/-- "The fourth anniversary" of a date: same month and day, four years on (of
29 February, 28 February when the fourth year after has none: 2096 → 2100).
This is the day the statute names; `verdictOn` carries it past a weekend or
holiday under Gov't Code § 311.014(b). -/
def fourthAnniversary (d : Day) : Day := plusYears d 4

/-- Who brings the proceeding. § 160.607(a) names "a presumed father, the
mother, or another individual"; § 160.602(a)(4)–(5) also gives standing to
agencies, which are not individuals. -/
inductive Who where
  | presumedFather | mother | child | otherIndividual | agency
  deriving DecidableEq, Repr

def Who.individual : Who → Bool
  | .agency => false
  | _ => true

/-- What § 160.607(b) asks the court to determine about one presumed father. -/
structure PresumedFacts where
  /-- He and the mother "did not live together or engage in sexual intercourse
  with each other during the probable time of conception". § 160.607(b)(1) -/
  noAccess : Bool := false
  /-- He "was precluded from commencing a proceeding ... because of the mistaken
  belief that he was the child's biological father based on misrepresentations".
  § 160.607(b)(2) -/
  misled : Bool := false
  deriving DecidableEq, Repr

inductive Recognition where
  | acknowledged | adjudicated
  deriving DecidableEq, Repr

/-- The child's status when the proceeding is commenced. -/
structure Status where
  /-- "The date of the birth of the child." § 160.607(a) -/
  birth : Day
  /-- One entry per presumed father (§ 160.102(13): presumed, not yet rebutted
  or confirmed in a judicial proceeding). -/
  presumed : List PresumedFacts := []
  /-- An acknowledged or adjudicated father, with "the effective date of the
  acknowledgment or adjudication". § 160.609 -/
  recognized : Option (Recognition × Day) := none
  /-- The date of "an order affecting the child identified in the
  acknowledgment or denial". § 160.308(a), through § 160.609(a); § 160.308(c) -/
  orderIssued : Option Day := none
  deriving DecidableEq, Repr

/-- The proceeding and the person who commences it. -/
structure Proceeding where
  who : Who
  /-- The day the initial pleading is filed ("commence", § 160.102(4)). -/
  commenced : Day
  /-- A signatory to the acknowledgment. § 160.609(a), (b) -/
  signedAck : Bool := false
  /-- A signatory to the denial of paternity. § 160.609(a) -/
  signedDenial : Bool := false
  /-- A party to the adjudication. § 160.609(b) -/
  partyToAdjudication : Bool := false
  deriving DecidableEq, Repr

/-- A limit on when a proceeding may be commenced. -/
inductive Limit where
  /-- "At any time". -/
  | anyTime
  /-- "Not later than" the date: the date itself is in time. -/
  | notLaterThan (d : Day)
  /-- "Before" the date: the date itself is too late. -/
  | before (d : Day)
  deriving DecidableEq, Repr

def Limit.allows : Limit → Day → Bool
  | .anyTime, _ => true
  | .notLaterThan d, c => c ≤ d
  | .before d, c => c < d

/-! ## 2. The text, clause by clause

### § 160.204 -/

/-- "The child is born during the marriage": from the day of the marriage
through the day it ends. Whether the last day is "during" makes no difference;
(a)(2) covers it (`a1_a2_cover_exactly`). -/
def during (m : Marriage) (born : Day) : Bool :=
  m.start ≤ born && (match m.ended with | none => true | some e => born ≤ e)

/-- "Born before the 301st day after the date the marriage is terminated": on or
before the 300th day after. A marriage that has not ended has no such day. -/
def before301st (m : Marriage) (born : Day) : Bool :=
  match m.ended with
  | none => false
  | some e => born < e.plus 301

/-- (a)(1): "he is married to the mother of the child and the child is born
during the marriage". **A choice:** "is married" is read as a valid marriage
(`m.valid`), leaving marriages that are or could be declared invalid, void or
voidable, to (a)(3). The text does not say so: (a)(2) itself names "annulment"
and "declaration of invalidity" among the ways the marriage ends, which suggests
(a)(1)–(2) also reach an invalid marriage. The reading matters only for an
invalid marriage not entered "in apparent compliance with law", which (a)(3)
does not reach. -/
def a1 (born : Day) (x : Man) : Bool :=
  match x.marriage with
  | none => false
  | some m => m.valid && during m born

/-- (a)(2): "he is married to the mother of the child and the child is born
before the 301st day after the date the marriage is terminated".
**A choice:** "is married" is read as "was married when the child was
conceived or born", so the marriage must have begun on or before the birth.
Read literally, (a)(2) asks nothing about when the marriage began and so
reaches a man who married the mother after the birth and then divorced her
(`a2Literal`, `a2_literal_reaches_later_marriage`), whom (a)(4) presumes only on
further conditions. The choice follows the rule that the specific provision,
(a)(4), governs marriages after the birth. It also carries the choice in `a1`:
"is married" read as a valid marriage (`m.valid`). -/
def a2 (born : Day) (x : Man) : Bool :=
  match x.marriage with
  | none => false
  | some m => m.valid && m.start ≤ born && before301st m born

/-- (a)(2) without `a2`'s choice that the marriage began on or before the birth.
It keeps the other choice in `a1` and `a2`, a valid marriage (`m.valid`). -/
def a2Literal (born : Day) (x : Man) : Bool :=
  match x.marriage with
  | none => false
  | some m => m.valid && before301st m born

/-- (a)(3): "he married the mother of the child before the birth of the child in
apparent compliance with law, even if the attempted marriage is or could be
declared invalid, and the child is born during the invalid marriage or before
the 301st day after" it ends. -/
def a3 (born : Day) (x : Man) : Bool :=
  match x.marriage with
  | none => false
  | some m => m.apparentCompliance && m.start ≤ born && (during m born || before301st m born)

/-- (a)(4)(A): "the assertion is in a record filed with the vital statistics unit" -/
def a4A (x : Man) : Bool := x.filedWithVSU

/-- (a)(4)(B): "he is voluntarily named as the child's father on the child's birth certificate" -/
def a4B (x : Man) : Bool := x.namedOnCertificate

/-- (a)(4)(C): "he promised in a record to support the child as his own" -/
def a4C (x : Man) : Bool := x.promisedSupport

/-- (a)(4): "he married the mother of the child after the birth of the child in
apparent compliance with law, regardless of whether the marriage is or could be
declared invalid, he voluntarily asserted his paternity of the child, and" one
of (A)–(C). -/
def a4 (born : Day) (x : Man) : Bool :=
  match x.marriage with
  | none => false
  | some m => m.apparentCompliance && born < m.start && x.asserted && (a4A x || a4B x || a4C x)

/-- "During the first two years of the child's life": the stay runs from the
birth, or earlier, through the day before the second anniversary of the birth,
or later. -/
def Residence.coversFirstTwoYears (r : Residence) (born : Day) : Bool :=
  r.first ≤ born && plusYears born 2 ≤ r.last.plus 1

/-- (a)(5): "during the first two years of the child's life, he continuously
resided in the household in which the child resided and he represented to
others that the child was his own". -/
def a5 (born : Day) (x : Man) : Bool :=
  x.resided.any (·.coversFirstTwoYears born) && x.heldOut

/-- Born 10 May 2020: a stay through 9 May 2022 covers the first two years,
one that ends on 8 May does not, and neither does one that began the day after
the birth. -/
example :
    a5 (date 2020 5 10) { resided := some ⟨date 2020 5 10, date 2022 5 9⟩, heldOut := true } = true ∧
    a5 (date 2020 5 10) { resided := some ⟨date 2020 5 10, date 2022 5 8⟩, heldOut := true } = false ∧
    a5 (date 2020 5 10) { resided := some ⟨date 2020 5 11, date 2023 1 1⟩, heldOut := true } = false := by
  decide

/-- (a): "A man is presumed to be the father of a child if" any of (1)–(5). -/
def a (born : Day) (x : Man) : Bool :=
  a1 born x || a2 born x || a3 born x || a4 born x || a5 born x

/-- (b)(1): "an adjudication under Subchapter G". -/
def b1 (x : Man) : Bool := x.adjudicatedNotFather

/-- (b)(2): "a valid denial of paternity by a presumed father in conjunction with
the filing by another person of a valid acknowledgment of paternity". -/
def b2 (x : Man) : Bool := x.filedDenial && x.otherAcknowledged

/-- (b): the presumption "may be rebutted only by" (1) or (2). -/
def b (x : Man) : Bool := b1 x || b2 x

/-- § 160.102(13): a presumed father is recognized as the father "until that
status is rebutted or confirmed in a judicial proceeding". -/
def presumedFather (born : Day) (x : Man) : Bool := a born x && !b x && !x.confirmed

/-! ### §§ 160.606, 160.607, 160.609 -/

/-- § 160.606: a child "having no presumed, acknowledged, or adjudicated father":
the proceeding "may be commenced at any time". -/
def s606 (s : Status) : Bool := s.presumed.isEmpty && s.recognized.isNone

/-- § 160.607(b): the court determines (1) or (2). **A choice:** with more than
one presumed father, "the presumed father" is read as each of them; otherwise
the child would still have a presumed father for whom no exception is found.
The other reading is `b607Any` (`exception_with_two_presumed_fathers`). -/
def b607 (s : Status) : Bool := s.presumed.all fun f => f.noAccess || f.misled

/-- § 160.607(b) read as "any one presumed father". For comparison only. -/
def b607Any (s : Status) : Bool := s.presumed.any fun f => f.noAccess || f.misled

/-- § 160.607(a): "a proceeding brought by a presumed father, the mother, or
another individual ... shall be commenced not later than the fourth anniversary
of the date of the birth of the child". An agency is not an individual. -/
def a607 (s : Status) (p : Proceeding) : Option Limit :=
  if !s.presumed.isEmpty && p.who.individual then
    some (.notLaterThan (fourthAnniversary s.birth))
  else none

/-- § 160.607 as a whole: (a) "except as otherwise provided by Subsection (b)",
which allows the proceeding "at any time". -/
def s607 (s : Status) (p : Proceeding) : Option Limit :=
  if s.presumed.isEmpty then none
  else if b607 s then some .anyTime
  else a607 s p

/-- § 160.609(a): "if a child has an acknowledged father, a signatory to the
acknowledgment or denial of paternity may commence a proceeding ... only within
the time allowed under Section 160.308", which is "at any time before the
issuance of an order affecting the child" (§ 160.308(a)). -/
def a609 (s : Status) (p : Proceeding) : Option Limit :=
  match s.recognized with
  | some (.acknowledged, _) =>
    if p.signedAck || p.signedDenial then
      some (match s.orderIssued with | none => .anyTime | some o => .before o)
    else none
  | _ => none

/-- § 160.609(b): "an individual, other than the child, who is not a signatory
to the acknowledgment or a party to the adjudication ... must commence a
proceeding not later than the fourth anniversary of the effective date of the
acknowledgment or adjudication". -/
def b609 (s : Status) (p : Proceeding) : Option Limit :=
  match s.recognized with
  | some (_, eff) =>
    if p.who.individual && p.who != .child && !p.signedAck && !p.partyToAdjudication then
      some (.notLaterThan (fourthAnniversary eff))
    else none
  | none => none

/-- The limits of §§ 160.607 and 160.609 that reach this proceeding. -/
def limits (s : Status) (p : Proceeding) : List Limit :=
  [s607 s p, a609 s p, b609 s p].filterMap id

/-- Is the proceeding in time? `none` when §§ 160.606–160.609 set no period for
it at all. **A choice:** when more than one limit reaches the proceeding, it
must meet each, since each is worded as a restriction ("shall", "must",
"only"); see `presumed_and_acknowledged_two_deadlines`. **A choice:**
§ 160.308(c) is not applied to a non-signatory: a proceeding that § 160.609(b)
itself allows is not read as a "collateral attack" on the acknowledgment, a term
the chapter does not define. Nor is it applied to the child or an agency, whom
§ 160.609(b) does not reach, though § 160.308(c) names no petitioner. The other
reading is `verdictIfCollateral`; see
`CaseLaw.collateralAttackByNonSignatory`. An anniversary is judged as written;
`verdictOn` applies Gov't Code § 311.014(b). -/
def verdict (s : Status) (p : Proceeding) : Option Bool :=
  if s606 s then some true
  else if (limits s p).isEmpty then none
  else some ((limits s p).all fun l => l.allows p.commenced)

/-! ### § 160.308(c) -/

/-- § 160.308(c): "a collateral attack on an acknowledgment of paternity signed
under this chapter may not be maintained after the issuance of an order affecting
the child". True when the child has an acknowledged father and the proceeding is
commenced after the day of such an order. Whether a proceeding is a "collateral
attack" is not decided here. -/
def c308Bars (s : Status) (p : Proceeding) : Bool :=
  match s.recognized, s.orderIssued with
  | some (.acknowledged, _), some o => o < p.commenced
  | _, _ => false

/-- `verdict` if the proceeding is a "collateral attack" within § 160.308(c),
which applies "notwithstanding any other provision of this chapter",
§ 160.609(b) included. For comparison only. -/
def verdictIfCollateral (s : Status) (p : Proceeding) : Option Bool :=
  if c308Bars s p then some false else verdict s p

/-! ### Weekends and holidays (Gov't Code § 311.014(b)) -/

/-- The last day of a period, carried past a weekend or holiday. -/
def extended (holiday : Holidays) (d : Day) : Day := d.rollPast fun x => isWeekend x || holiday x

/-- § 311.014(b) moves the last day of a period: a "not later than" anniversary.
`.before` is measured from a court order (§ 160.308(a)), not the end of a period,
and stays. -/
def Limit.extend (holiday : Holidays) : Limit → Limit
  | .notLaterThan d => .notLaterThan (extended holiday d)
  | .anyTime => .anyTime
  | .before d => .before d

/-- `verdict` with § 311.014(b). **A choice:** the time "not later than the fourth
anniversary" (§§ 160.607(a), 160.609(b)) is a "period" within § 311.014(b); see
`CaseLaw.anniversaryOnAWeekend`. -/
def verdictOn (holiday : Holidays) (s : Status) (p : Proceeding) : Option Bool :=
  if s606 s then some true
  else if (limits s p).isEmpty then none
  else some ((limits s p).all fun l => (l.extend holiday).allows p.commenced)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.FA, "160.204"), (.FA, "160.606"), (.FA, "160.607"), (.FA, "160.609"),
   (.FA, "160.102"), (.FA, "160.201"), (.FA, "160.302"), (.FA, "160.305"),
   (.FA, "160.307"), (.FA, "160.308"), (.FA, "160.602"), (.FA, "160.608"),
   (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The presumptions -/

/-- **The 300-day boundary.** Whatever day a marriage ends, a child born on the
300th day after is presumed the former husband's; one born on the 301st day is
not, absent (a)(4) or (a)(5). -/
theorem born_day_300_vs_301 (s e : Day) (h : s ≤ e) :
    let x : Man := { marriage := some { start := s, ended := some e } }
    a (e.plus 300) x = true ∧ a (e.plus 301) x = false := by
  simp only [a, a1, a2, a3, a4, a5, during, before301st]
  constructor <;> (simp [Day.le_def, Day.lt_def, Day.plus] at h ⊢; try omega)

/-- (a)(1) and (a)(2) together cover exactly the days from the marriage through
the 300th day after it ends, with no gap at the day it ends. -/
theorem a1_a2_cover_exactly (m : Marriage) (born e : Day) (hv : m.valid = true)
    (he : m.ended = some e) (hs : m.start ≤ born) :
    (a1 born { marriage := some m } || a2 born { marriage := some m }) = true ↔ born ≤ e.plus 300 := by
  simp only [a1, a2, during, before301st, hv, he]
  simp [Day.le_def, Day.lt_def, Day.plus] at hs ⊢
  omega

/-- (a)(3) adds nothing for a valid marriage: it matters only for an invalid one. -/
theorem a3_adds_nothing_when_valid (m : Marriage) (born : Day) (hv : m.valid = true)
    (h3 : a3 born { marriage := some m } = true) :
    (a1 born { marriage := some m } || a2 born { marriage := some m }) = true := by
  simp only [a3, a1, a2, hv, Bool.true_and, Bool.and_eq_true, Bool.or_eq_true] at *
  rcases h3 with ⟨⟨_, hs⟩, hd | hb⟩
  · exact Or.inl hd
  · exact Or.inr ⟨by simpa using hs, hb⟩

/-- Under the reading in `a1`/`a2` ("is married" means a valid marriage), (a)(3)
reaches an invalid marriage that (a)(1) and (a)(2) do not. -/
theorem a3_reaches_invalid_marriage :
    ∃ (m : Marriage) (born : Day), a3 born { marriage := some m } = true ∧
      a1 born { marriage := some m } = false ∧ a2 born { marriage := some m } = false :=
  ⟨{ start := date 2020 1 1, ended := some (date 2020 4 10), valid := false }, date 2020 2 20,
    by decide⟩

/-- **Two presumed fathers.** A child born 200 days after the mother's divorce
from H1, who then marries H2, and H2 asserts paternity and is voluntarily named
on the birth certificate. H1 is presumed under (a)(2), H2 under (a)(4)(B).
§ 160.204 has no rule choosing between them; under (b) either presumption
yields only to an adjudication or a denial with another's acknowledgment. -/
theorem two_presumed_fathers :
    let divorced := date 2020 1 10
    let born := divorced.plus 200
    let h1 : Man := { marriage := some { start := date 2017 6 1, ended := some divorced } }
    let h2 : Man := { marriage := some { start := born.plus 100 }, asserted := true,
                      namedOnCertificate := true }
    presumedFather born h1 = true ∧ presumedFather born h2 = true ∧
      a2 born h1 = true ∧ a1 born h1 = false ∧ a4 born h2 = true ∧ a4 born h1 = false := by
  decide

/-- Under (b), H1's denial alone does not rebut his presumption; with another
man's acknowledgment it does. -/
theorem denial_needs_acknowledgment :
    let divorced := date 2020 1 10
    let born := divorced.plus 200
    let h1 : Man := { marriage := some { start := date 2017 6 1, ended := some divorced },
                      filedDenial := true }
    presumedFather born h1 = true ∧ presumedFather born { h1 with otherAcknowledged := true } = false := by
  decide

/-- **(a)(2) read literally reaches a later marriage.** A man marries the
mother 50 days after the birth, asserts nothing, and is divorced 300 days later.
Literal (a)(2) presumes him (the child was born before the 301st day after the
divorce); (a)(4) does not, nor does `a2`. While still married he was presumed
under neither. -/
theorem a2_literal_reaches_later_marriage :
    let born := date 2020 1 10
    let x : Man := { marriage := some { start := born.plus 50, ended := some (born.plus 350) } }
    a2Literal born x = true ∧ a born x = false ∧
      a born { x with marriage := some { start := born.plus 50 } } = false := by
  decide

/-! ### The time limits -/

/-- **The four-year boundary.** The mother may sue a child with a presumed
father on the fourth anniversary of the birth, not the day after. -/
theorem four_year_boundary :
    let s : Status := { birth := date 2020 3 15, presumed := [{}] }
    verdict s { who := .mother, commenced := date 2024 3 15 } = some true ∧
      verdict s { who := .mother, commenced := date 2024 3 16 } = some false := by
  decide

/-- § 160.606: with no presumed, acknowledged or adjudicated father, any
petitioner is in time on any date, adult child or not. -/
theorem no_father_no_limit (birth : Day) (p : Proceeding) :
    verdict { birth } p = some true := by
  simp [verdict, s606]

/-- One set of § 160.607(b) findings is at least another, presumed father by
presumed father: same fathers, and every determination made in the first is
made in the second. -/
def findingsLE : List PresumedFacts → List PresumedFacts → Bool
  | [], [] => true
  | f :: fs, g :: gs =>
    (!f.noAccess || g.noAccess) && (!f.misled || g.misled) && findingsLE fs gs
  | _, _ => false

theorem findingsLE_nil_iff (fs gs : List PresumedFacts) (h : findingsLE fs gs = true) :
    fs = [] ↔ gs = [] := by
  cases fs <;> cases gs <;> simp_all [findingsLE]

theorem findingsLE_b607 (fs gs : List PresumedFacts) (h : findingsLE fs gs = true)
    (hb : (fs.all fun f => f.noAccess || f.misled) = true) :
    (gs.all fun f => f.noAccess || f.misled) = true := by
  induction fs generalizing gs with
  | nil => cases gs <;> simp_all [findingsLE]
  | cons f fs ih =>
    cases gs with
    | nil => simp [findingsLE] at h
    | cons g gs =>
      simp only [findingsLE, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true',
        List.all_cons] at h hb ⊢
      obtain ⟨⟨h1, h2⟩, h3⟩ := h
      obtain ⟨hf, hr⟩ := hb
      refine ⟨?_, ih gs h3 hr⟩
      cases hn : f.noAccess <;> cases hm : f.misled <;> simp_all

/-- **The exceptions of § 160.607(b) only lengthen the time.** If the court
determines more under (b)(1) or (b)(2), for any of the presumed fathers, a
proceeding that was in time stays in time. -/
theorem exceptions_only_lengthen (s : Status) (p : Proceeding) (gs : List PresumedFacts)
    (hle : findingsLE s.presumed gs = true) (h : verdict s p = some true) :
    verdict { s with presumed := gs } p = some true := by
  have hn := findingsLE_nil_iff _ _ hle
  have hb := findingsLE_b607 _ _ hle
  have ea : a609 { s with presumed := gs } p = a609 s p := rfl
  have eb : b609 { s with presumed := gs } p = b609 s p := rfl
  by_cases he : s.presumed = []
  · have hg : gs = [] := hn.mp he
    have : s = { s with presumed := gs } := by cases s; simp_all
    rw [← this]; exact h
  · have hg : gs ≠ [] := fun hg => he (hn.mpr hg)
    simp only [verdict, s606, limits, s607, a607, b607, List.isEmpty_iff, he, hg, ea, eb]
      at h ⊢
    cases hx : (s.presumed.all fun f => f.noAccess || f.misled)
    · cases hy : (gs.all fun f => f.noAccess || f.misled) <;> simp_all [Limit.allows]
    · simp_all [Limit.allows]

/-- From no findings at all, any findings: the exceptions never shorten the time. -/
theorem no_findings_le (fs : List PresumedFacts) :
    findingsLE (fs.map fun _ => {}) fs = true := by
  induction fs with
  | nil => rfl
  | cons f fs ih => simp [findingsLE, ih]

/-- **"The presumed father", when there are two.** Two presumed fathers; the
court finds non-access for one only; the mother sues after the fourth
anniversary. If (b) must be met for each presumed father (`b607`, as chosen)
the proceeding is late; if for any one (`b607Any`) it is in time. -/
theorem exception_with_two_presumed_fathers :
    let s : Status := { birth := date 2020 1 1, presumed := [{ noAccess := true }, {}] }
    b607 s = false ∧ b607Any s = true ∧
      verdict s { who := .mother, commenced := date 2025 1 1 } = some false := by
  decide

/-- **Two deadlines.** The husband, presumed under § 160.204(a)(1), signs an
acknowledgment (§ 160.302(c) allows it), effective when the child is three.
Nothing in the text says he stops being a presumed father: § 160.102(13) ends
that status only when it is "rebutted or confirmed in a judicial proceeding".
Another man sues when the child is five. § 160.607(a) has run; § 160.609(b) has
not. Under `verdict` both apply and he is late. -/
theorem presumed_and_acknowledged_two_deadlines :
    let s : Status := { birth := date 2020 1 1, presumed := [{}],
                        recognized := some (.acknowledged, date 2023 1 1) }
    let p : Proceeding := { who := .otherIndividual, commenced := date 2025 1 1 }
    (s607 s p).map (·.allows p.commenced) = some false ∧
      (b609 s p).map (·.allows p.commenced) = some true ∧ verdict s p = some false := by
  decide

/-- A signatory of the denial (not of the acknowledgment) is reached by both
§ 160.609(a), through § 160.308, and § 160.609(b). After an order affecting the
child he is late under (a) though in time under (b). He is the former presumed
father, rebutted by his denial with the acknowledgment (§ 160.204(b)(2)), so the
child has no presumed father left and he sues as another individual. -/
theorem denial_signatory_two_limits :
    let s : Status := { birth := date 2020 1 1, recognized := some (.acknowledged, date 2021 1 1),
                        orderIssued := some (date 2021 6 1) }
    let p : Proceeding := { who := .otherIndividual, commenced := date 2022 1 1, signedDenial := true }
    (a609 s p).map (·.allows p.commenced) = some false ∧
      (b609 s p).map (·.allows p.commenced) = some true := by
  decide

/-- **No period stated.** §§ 160.606–160.609 set no time for (1) the child when
it has an acknowledged father and no presumed one (§ 160.609(b) excludes "the
child", (a) reaches only signatories), or (2) an agency when the child has a
presumed father and no exception is found (§ 160.607(a) names only
individuals; § 160.602(a) makes an agency's standing "subject to" § 160.607,
which a court might read as binding it, but § 160.607(a)'s own words do not
name it). Other law may set a period; these sections do not. -/
theorem no_period_stated :
    verdict { birth := date 2020 1 1, recognized := some (.acknowledged, date 2020 2 1) }
        { who := .child, commenced := date 2040 1 1 } = none ∧
      verdict { birth := date 2020 1 1, presumed := [{}] }
        { who := .agency, commenced := date 2030 1 1 } = none := by
  decide

/-! ### Weekends and holidays -/

theorem Limit.allows_extend (holiday : Holidays) (l : Limit) (c : Day) (h : l.allows c = true) :
    (l.extend holiday).allows c = true := by
  cases l with
  | anyTime => exact h
  | before d => exact h
  | notLaterThan d =>
    simp only [Limit.allows, Limit.extend, extended, decide_eq_true_eq] at h ⊢
    exact Nat.le_trans h (LawCore.Day.le_rollPast _ _ _)

/-- § 311.014(b) never makes a timely proceeding late. -/
theorem verdictOn_of_verdict (holiday : Holidays) (s : Status) (p : Proceeding)
    (h : verdict s p = some true) : verdictOn holiday s p = some true := by
  by_cases h6 : s606 s = true
  · simp [verdictOn, h6]
  · by_cases he : (limits s p).isEmpty = true
    · simp [verdict, h6, he] at h
    · simp only [verdict, verdictOn, h6, he, Bool.false_eq_true, ite_false, Option.some.injEq,
        List.all_eq_true] at h ⊢
      exact fun l hl => l.allows_extend holiday _ (h l hl)

/-- 16 March 2024, the fourth anniversary, is a Saturday: Monday the 18th is in
time and Tuesday the 19th is not. -/
example :
    let s : Status := { birth := date 2020 3 16, presumed := [{}] }
    verdict s { who := .mother, commenced := date 2024 3 18 } = some false ∧
      verdictOn noHolidays s { who := .mother, commenced := date 2024 3 18 } = some true ∧
      verdictOn noHolidays s { who := .mother, commenced := date 2024 3 19 } = some false := by
  decide

/-- § 160.609(b): the fourth anniversary of the acknowledgment is New Year's Day
2025, a holiday. -/
example :
    let s : Status := { birth := date 2020 1 1, recognized := some (.acknowledged, date 2021 1 1) }
    let p : Proceeding := { who := .otherIndividual, commenced := date 2025 1 2 }
    verdict s p = some false ∧ verdictOn (· == date 2025 1 1) s p = some true := by
  decide

/-! ### A collateral attack after an order -/

/-- A man who signed nothing sues within four years of the acknowledgment but
after a support order: in time under § 160.609(b) as `verdict` reads it, barred
if his suit is a "collateral attack". On the day of the order it is not yet
"after". -/
example :
    let s : Status := { birth := date 2020 1 1, recognized := some (.acknowledged, date 2021 1 1),
                        orderIssued := some (date 2021 6 1) }
    let p : Proceeding := { who := .otherIndividual, commenced := date 2022 1 1 }
    verdict s p = some true ∧ verdictIfCollateral s p = some false ∧
      verdictIfCollateral s { p with commenced := date 2021 6 1 } = some true := by
  decide

/-- The child, for whom §§ 160.606–160.609 state no period here: the same two
readings give no answer and a bar. -/
example :
    let s : Status := { birth := date 2020 1 1, recognized := some (.acknowledged, date 2021 1 1),
                        orderIssued := some (date 2021 6 1) }
    let p : Proceeding := { who := .child, commenced := date 2022 1 1 }
    verdict s p = none ∧ verdictIfCollateral s p = some false := by
  decide

/-! ### Worked cases -/

-- Married after the birth and named on the certificate, but never asserted paternity: not (a)(4).
example : a4 (date 2020 5 10)
    { marriage := some { start := date 2020 5 20 }, namedOnCertificate := true } = false := by decide
-- Two years in the household, holding the child out: (a)(5), no marriage needed.
example : presumedFather (date 2020 5 10)
    { resided := some ⟨date 2019 1 1, date 2022 12 31⟩, heldOut := true } = true := by decide
-- A non-signatory sues within four years of the acknowledgment: in time.
example : verdict { birth := date 2020 1 1, recognized := some (.acknowledged, date 2021 1 1) }
    { who := .otherIndividual, commenced := date 2024 12 31 } = some true := by decide
-- The mother signed the acknowledgment; no order yet: § 160.308's window is open.
example : verdict { birth := date 2020 1 1, recognized := some (.acknowledged, date 2021 1 1) }
    { who := .mother, commenced := date 2030 1 1, signedAck := true } = some true := by decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `a1`, `a2`, `a2Literal`, `a3_adds_nothing_when_valid`, `a3_reaches_invalid_marriage`. -/
def isMarriedMeansValid : OpenQuestion where
  sections := [(.FA, "160.204")]
  question := "Does \"he is married to the mother\" in § 160.204(a)(1) and (a)(2) reach a \
    marriage that is void or voidable (for example one not yet annulled), so that such a \
    man is presumed even if the marriage was not entered in apparent compliance with law, \
    as (a)(3) requires?"
  assumed := "No: (a)(1) and (a)(2) require a valid marriage (`a1`, `a2`); marriages that \
    are or could be declared invalid are presumed only under (a)(3) or (a)(4)."

/-- `a2`, `a`, `presumedFather`, `a2_literal_reaches_later_marriage`. -/
def a2NeedsMarriageBeforeBirth : OpenQuestion where
  sections := [(.FA, "160.204")]
  question := "Does § 160.204(a)(2) presume a man who married the mother only after the \
    child's birth, and whose marriage then ended within 300 days of the birth, although \
    (a)(4) presumes such a man only if he asserted paternity?"
  assumed := "No: (a)(2) requires the marriage to have begun on or before the birth \
    (`a2`), leaving later marriages to (a)(4)."

/-- `b607`, `s607`, `verdict`, `exception_with_two_presumed_fathers`. -/
def exceptionForEachPresumedFather : OpenQuestion where
  sections := [(.FA, "160.607")]
  question := "When a child has two presumed fathers, must the court make a § 160.607(b)(1) \
    or (b)(2) determination as to each of them for the proceeding to be maintained after \
    the fourth anniversary of the birth, or does one suffice?"
  assumed := "Each of them (`b607`), not any one (`b607Any`)."

/-- `verdict`, `presumed_and_acknowledged_two_deadlines`, `denial_signatory_two_limits`. -/
def overlappingLimitsAllApply : OpenQuestion where
  sections := [(.FA, "160.607"), (.FA, "160.609"), (.FA, "160.302")]
  question := "When more than one of § 160.607 and § 160.609(a)-(b) reaches the same \
    proceeding (for example a presumed father who has also signed an acknowledgment under \
    § 160.302(c), or a signatory of a denial), must the proceeding meet each limit, and \
    does such a man remain a presumed father for § 160.607?"
  assumed := "He remains a presumed father, and the proceeding must meet every limit that \
    reaches it (`verdict`)."

/-- `verdict`, `verdictIfCollateral`, `c308Bars`. -/
def collateralAttackByNonSignatory : OpenQuestion where
  sections := [(.FA, "160.308"), (.FA, "160.609")]
  question := "Is a proceeding to adjudicate parentage by an individual who signed neither the \
    acknowledgment nor the denial, brought within § 160.609(b)'s four years, a \"collateral \
    attack\" on the acknowledgment that § 160.308(c) forbids after the issuance of an order \
    affecting the child? And is a proceeding by the child or an agency, whom § 160.609(b) does not \
    reach, such an attack?"
  assumed := "No to both: § 160.609(b) governs the individual's suit, and `verdict` applies \
    § 160.308(c) to none of the three; the other reading is `verdictIfCollateral`."

/-- `verdictOn`, `Limit.extend`. -/
def anniversaryOnAWeekend : OpenQuestion where
  sections := [(.FA, "160.607"), (.FA, "160.609"), (.GV, "311.014")]
  question := "§§ 160.607(a) and 160.609(b) require a proceeding \"not later than the fourth \
    anniversary\". When that day is a Saturday, Sunday or legal holiday, does Gov't Code \
    § 311.014(b) allow it to be commenced on the next day that is none of these?"
  assumed := "Yes (`verdictOn`); `verdict` judges by the anniversary itself."

theorem collateralAttackByNonSignatory_settled : Settled collateralAttackByNonSignatory := sorry

def anniversaryOnAWeekend_statute : StatuteAnswer anniversaryOnAWeekend where
  citation := "Tex. Gov't Code § 311.014(b)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. §§ 160.607(a) and 160.609(b) require commencement not later than a fourth \
    anniversary, so the time allowed is a period ending on that day. Gov't Code § 311.014(b) \
    extends any period whose last day is a Saturday, Sunday or legal holiday to the next day \
    that is not one. It applies to the Family Code (§ 311.002), and neither section provides \
    otherwise."
  changed := false

theorem isMarriedMeansValid_settled : Settled isMarriedMeansValid := sorry
theorem a2NeedsMarriageBeforeBirth_settled : Settled a2NeedsMarriageBeforeBirth := sorry
theorem exceptionForEachPresumedFather_settled : Settled exceptionForEachPresumedFather := sorry
theorem overlappingLimitsAllApply_settled : Settled overlappingLimitsAllApply := sorry

end CaseLaw

end TxLaw.Rules.FA.ParentagePresumptionAndLimits
