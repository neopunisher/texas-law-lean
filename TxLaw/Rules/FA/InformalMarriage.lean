import TxLaw.Rules.Core

/-!
# Family Code §§ 2.401 and 2.402: informal ("common law") marriage

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text clause by clause, what
follows.

A marriage may be proved by a signed declaration, or by showing that the two
agreed to be married, then lived together in Texas as husband and wife and there
held themselves out as married. If no proceeding to prove it is begun before the
second anniversary of their separation, it is presumed, rebuttably, that they
never agreed. No one under 18, and no one married to a third person, can be a
party.

Modelled: the two ways of proof ((a)); the two-year presumption ((b)); the bars
((c), (d)).

Not modelled: the contents of the declaration form (§ 2.402(b)); the words "man
and woman" of (a), which federal constitutional law (Obergefell v. Hodges, 2015)
overrides and which this block does not test; what counts as holding out or living
together (findings); how the presumption of (b) is rebutted (a finding). This is a
reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.InformalMarriage

open TxLaw.Rules

/-! ## 1. Types -/

/-- What § 2.401 asks about a couple. -/
structure Couple where
  /-- Age in completed years of each, when the marriage would have begun. (c) -/
  age₁ : Nat
  age₂ : Nat
  /-- Either is "presently married to a person who is not the other party". (d) -/
  marriedToAnother : Bool := false
  /-- A declaration "has been signed as provided by this subchapter". (a)(1) -/
  declarationSigned : Bool := false
  /-- They "agreed to be married". (a)(2) -/
  agreed : Bool := false
  /-- After the agreement they "lived together in this state as husband and wife". (a)(2) -/
  livedTogetherInTexas : Bool := false
  /-- "and there represented to others that they were married". (a)(2) -/
  heldOutInTexas : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (c) and (d): the two may be parties to an informal marriage. -/
def mayBeParties (c : Couple) : Bool := 18 ≤ c.age₁ && 18 ≤ c.age₂ && !c.marriedToAnother

/-- (a)(2): agreement, cohabitation here and holding out here, all three. -/
def provedByConduct (c : Couple) : Bool :=
  c.agreed && c.livedTogetherInTexas && c.heldOutInTexas

/-- (a): proof by a declaration or by conduct. -/
def proof (c : Couple) : Bool := c.declarationSigned || provedByConduct c

/-- A marriage the text allows to be proved: parties who may be, and one of the proofs. -/
def informalMarriage (c : Couple) : Bool := mayBeParties c && proof c

/-- (b): "If a proceeding in which a marriage is to be proved as provided by
Subsection (a)(2) is not commenced before the second anniversary of the date on
which the parties separated and ceased living together, it is rebuttably presumed
that the parties did not enter into an agreement to be married." `true` = the
presumption arises. -/
def presumedNoAgreement (separated commenced : Day) : Bool :=
  plusYears separated 2 ≤ commenced

/-! ## 3. Citations -/

/-- The sections this file reads. -/
def cites : List (Code × String) := [(.FA, "2.401"), (.FA, "2.402")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ## 4. Statements and proofs -/

def couple : Couple :=
  { age₁ := 30, age₂ := 28, agreed := true, livedTogetherInTexas := true, heldOutInTexas := true }

example : informalMarriage couple = true := by decide

/-- Each element of (a)(2) is needed. -/
example : informalMarriage { couple with agreed := false } = false ∧
    informalMarriage { couple with livedTogetherInTexas := false } = false ∧
    informalMarriage { couple with heldOutInTexas := false } = false := by decide

/-- A signed declaration proves it alone. -/
example : informalMarriage { age₁ := 30, age₂ := 28, declarationSigned := true } = true := by decide

/-- Under 18, or married to someone else: no, even with a declaration. -/
example : informalMarriage { couple with age₂ := 17, declarationSigned := true } = false ∧
    informalMarriage { couple with marriedToAnother := true } = false := by decide

/-- Separated 1 June 2025: filing 31 May 2027 avoids the presumption, 1 June 2027 does not. -/
example : presumedNoAgreement (date 2025 6 1) (date 2027 5 31) = false ∧
    presumedNoAgreement (date 2025 6 1) (date 2027 6 1) = true := by decide

/-- A separation on 29 February: the second anniversary is 28 February. -/
example : presumedNoAgreement (date 2028 2 29) (date 2030 2 28) = true ∧
    presumedNoAgreement (date 2028 2 29) (date 2030 2 27) = false := by decide

/-- The bars of (c) and (d) apply to either way of proof. -/
theorem barred_never (c : Couple) (h : mayBeParties c = false) : informalMarriage c = false := by
  simp [informalMarriage, h]

/-! ## 5. What the text leaves open -/

namespace CaseLaw

/-- `presumedNoAgreement`. -/
def presumptionAndDeclaration : OpenQuestion where
  sections := [(.FA, "2.401")]
  question := "Subsection (b)'s presumption applies to a proceeding 'to be proved as provided \
    by Subsection (a)(2)'. If the couple also signed a declaration, does a late proceeding \
    have any presumption against it?"
  assumed := "No: (b) speaks only of proof under (a)(2); `presumedNoAgreement` is not \
    consulted for a signed declaration."

def presumptionAndDeclaration_statute : StatuteAnswer presumptionAndDeclaration where
  citation := "Tex. Fam. Code § 2.401(a)-(b)"
  code := .FA
  sect := "2.401"
  words := "If a proceeding in which a marriage is to be proved as provided by Subsection (a)(2) is \
    not commenced before the second anniversary"
  holding := "No. The presumption of no agreement attaches only where the marriage is to be proved under \
    (a)(2). A signed declaration is proof under (a)(1), which (b) does not mention. A party \
    who also pleads (a)(2) faces the presumption on that route only."
  changed := false

/-- `presumedNoAgreement` moves no date for a weekend or holiday. -/
def anniversaryOnAHoliday : OpenQuestion where
  sections := [(.FA, "2.401")]
  question := "If the last day before the second anniversary is a weekend or holiday, does \
    Gov't Code § 311.014(b) let the proceeding be commenced on the next business day without \
    the presumption?"
  assumed := "No: (b) names the second anniversary, not a period of days."

theorem anniversaryOnAHoliday_settled : Settled anniversaryOnAHoliday := sorry

end CaseLaw

end TxLaw.Rules.FA.InformalMarriage
