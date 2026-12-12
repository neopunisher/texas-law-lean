import TxLaw.Rules.Core

/-!
# Penal Code § 34.02(a)(2), (e): money laundering through a transaction

With the predicate felony of *DeLay v. State*, 465 S.W.3d 232 (Tex. Crim. App.
2014): a corporate political contribution made in violation of Election Code
chapter 253.

**(a)(2)** has read the same since 1993: a person commits an offense if the
person knowingly "conducts, supervises, or facilitates a transaction involving
the proceeds of criminal activity". **(e)**, the grade by value, has three texts,
the older two read from the struck words of the acts that changed them:

| Version | In force from | third / second / first degree from | state jail from |
|---|---|---|---|
| `v1993` | 1993-09-01 | $3,000 / $20,000 / $100,000 | none |
| `v2005` | 2005-09-01 (H.B. 3376) | $20,000 / $100,000 / $200,000 | $1,500 |
| `v2015` | 2015-09-01 (H.B. 1396) | $30,000 / $150,000 / $300,000 | $2,500 |

Each act reaches only offenses committed on or after its effective date.

**The predicate** (Election Code as it stood in 2002). § 253.094(a), then: "A
corporation or labor organization may not make a political contribution or
political expenditure that is not authorized by this subchapter." § 253.100(a),
then: a corporation "may make one or more political expenditures to finance the
establishment or administration of a general-purpose committee" (as *DeLay*
quotes it). § 253.003(a): "A person may not knowingly make a political
contribution in violation of this chapter", a third degree felony under (e) when
the violation is of Subchapter D.

*DeLay* held that "knowingly" reaches the violation itself: the contributor must
actually realize that the contribution, in those circumstances, violates the
Election Code; and that § 253.094(c), which names no mental state, is not a
second, easier felony. Both readings it rejected are stated below so they can be
compared.

**Not modelled.** § 34.02(a)(1), (3), (4) and the defenses; subsection (a-1),
added in 2005 (knowledge of the specific nature of the criminal activity is not
required); aggregation under (f). Also not modelled: the other felony route in
§ 253.003(b) and (e), *knowingly accepting* a contribution "the person knows to
have been made in violation of this chapter". The DeLay indictment did not allege
it and the Court "express[ed] no opinion" on it, so a result here that money is
not proceeds speaks only to the contributor's felony. Also not modelled: the
other contributions Subchapter D authorizes (measure committees,
political parties under § 253.104, stockholder solicitation); criminal
conspiracy beyond its grade; sufficiency review. This is a reading aid, not legal
advice.
-/

namespace TxLaw.Rules.PE.MoneyLaundering

/-! ## 1. Types -/

/-- One contribution of money to a candidate or political committee. -/
structure Contribution where
  /-- The contributor is a corporation or labor organization. -/
  byCorporationOrUnion : Bool := true
  /-- It went to a candidate (otherwise to a general-purpose committee). -/
  toCandidate : Bool := false
  /-- The contributor designated it for the establishment or administration of
  the committee only. -/
  designatedForAdministration : Bool := false
  /-- The contributor knew it was handing over money to a committee or candidate. -/
  knewItWasAContribution : Bool := true
  /-- The contributor was aware of, and disregarded, a substantial and
  unjustifiable risk that the circumstances making it unlawful existed
  (Penal Code § 6.03(c)). -/
  awareOfRisk : Bool := false
  /-- **A finding of fact:** the contributor actually realized that making this
  contribution in these circumstances violated the Election Code. -/
  knewViolation : Bool := false
  deriving DecidableEq, Repr

/-- One movement of money, and what the accused had to do with it. -/
structure Transaction where
  /-- The accused conducted, supervised or facilitated it. -/
  conducted : Bool := true
  /-- The contribution whose money this transaction moved, if it moved money
  received by contribution from a corporation or union; `none` if the money that
  moved did not come from one. -/
  source : Option Contribution := none
  /-- **A finding of fact:** the accused was aware that the money was the
  proceeds of felony criminal activity (not that moving it was money laundering:
  Penal Code § 8.03(a)). -/
  knewProceeds : Bool := false
  /-- The value of the funds. -/
  value : Cents
  deriving DecidableEq, Repr

/-! ## 2. The predicate felony -/

/-- § 253.100(a): an expenditure "to finance the establishment or administration
of a general-purpose committee" is permitted; a contribution to a candidate is
not such an expenditure. -/
def s253_100a (c : Contribution) : Bool := c.designatedForAdministration && !c.toCandidate

/-- § 253.094(a): a corporate or union contribution "not authorized by this
subchapter". The conduct only; no mental state. -/
def s253_094a (c : Contribution) : Bool := c.byCorporationOrUnion && !s253_100a c

/-- § 253.003(a) and (e) as *DeLay* read them: the felony needs knowledge that the
contribution violates the Code. -/
def s253_003a (c : Contribution) : Bool := s253_094a c && c.knewViolation

/-- The reading of *Osterberg v. Peca*, 12 S.W.3d 31 (Tex. 2000), for the civil
statute, which *DeLay* declined to follow for the penal one: "knowingly" modifies
only the making of the contribution. -/
def s253_003a_conductOnly (c : Contribution) : Bool := s253_094a c && c.knewItWasAContribution

/-- § 253.094(c) read alone: no mental state is named, so under Penal Code
§ 6.02(c) "intent, knowledge, or recklessness suffices". *DeLay* rejected this as
a separate offense. -/
def s253_094c_alone (c : Contribution) : Bool :=
  s253_094a c && (c.awareOfRisk || c.knewViolation)

/-! ## 3. Money laundering -/

/-- § 34.01(1), (4): the money is "proceeds of criminal activity" when what
produced it was a felony; here the contribution felony. -/
def proceeds (source : Option Contribution) : Bool := source.any s253_003a

/-- § 34.02(a)(2): "knowingly ... conducts, supervises, or facilitates a
transaction involving the proceeds of criminal activity". *DeLay*: the knowledge
reaches the fact that the money is proceeds. -/
def s34_02a2 (t : Transaction) : Bool := t.conducted && proceeds t.source && t.knewProceeds

/-- The texts of § 34.02(e). -/
inductive Version where
  | v1993 | v2005 | v2015
  deriving DecidableEq, Repr

def Version.since : Version → Day
  | .v1993 => date 1993 9 1 | .v2005 => date 2005 9 1 | .v2015 => date 2015 9 1

/-- The text of (e) in force on `d`; `none` before § 34.02 took effect. -/
def versionOn (d : Day) : Option Version :=
  if Version.v2015.since ≤ d then some .v2015
  else if Version.v2005.since ≤ d then some .v2005
  else if Version.v1993.since ≤ d then some .v1993
  else none

/-- § 34.02(e): the grade by the value of the funds. `none`: below the lowest
amount the subsection grades. -/
def s34_02e (v : Version) (value : Cents) : Option Grade :=
  match v with
  | .v1993 =>
    if 100_000_00 ≤ value then some .first else if 20_000_00 ≤ value then some .second
    else if 3_000_00 ≤ value then some .third else none
  | .v2005 =>
    if 200_000_00 ≤ value then some .first else if 100_000_00 ≤ value then some .second
    else if 20_000_00 ≤ value then some .third else if 1_500_00 ≤ value then some .stateJail
    else none
  | .v2015 =>
    if 300_000_00 ≤ value then some .first else if 150_000_00 ≤ value then some .second
    else if 30_000_00 ≤ value then some .third else if 2_500_00 ≤ value then some .stateJail
    else none

/-- The grade of laundering by a transaction on `committed`; `none` if no offense. -/
def gradeOn (committed : Day) (t : Transaction) : Option Grade :=
  if s34_02a2 t then (versionOn committed).bind fun v => s34_02e v t.value else none

/-- Penal Code § 15.02(d): conspiracy "is one category lower than the most serious
felony that is the object", and a Class A misdemeanor for a state jail felony.
(Capital objects are not reached here.) -/
def s15_02d : Grade → Grade
  | .capital => .first
  | .first => .second
  | .second => .third
  | .third => .stateJail
  | _ => .classA

/-! ## 4. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "34.02"), (.PE, "34.01"), (.PE, "15.02"), (.PE, "6.02"), (.PE, "6.03"), (.PE, "8.03"),
   (.EL, "253.003"), (.EL, "253.094"), (.EL, "253.100"), (.EL, "251.001")]

#guard citesExist cites

/-- The sections whose amendments since 1993 the dated rules account for. The
predicate is stated as it stood in 2002. -/
def versioned : List (Code × String) := [(.PE, "34.02")]

/-- Money that did not come from a corporate or union contribution is not
tainted by one, whatever the accused believed about it (on (a)(2)). -/
theorem no_source_no_laundering (t : Transaction) (h : t.source = none) :
    s34_02a2 t = false := by simp [s34_02a2, proceeds, h]

/-- Without a contributor who realized the violation the contributor committed no
felony, so on that theory there are no proceeds and no (a)(2) offense by anyone
who later moves the money. (A recipient's knowing acceptance under § 253.003(b)
is a separate theory, not modelled.) -/
theorem innocent_contributor_clears_the_transaction (t : Transaction) (c : Contribution)
    (hs : t.source = some c) (h : c.knewViolation = false) : s34_02a2 t = false := by
  simp [s34_02a2, proceeds, hs, s253_003a, h]

/-- A contribution designated for administration only is no violation on any
reading. -/
theorem designated_is_lawful (c : Contribution) (h : s253_100a c = true) :
    s253_003a c = false ∧ s253_003a_conductOnly c = false ∧ s253_094c_alone c = false := by
  simp [s253_003a, s253_003a_conductOnly, s253_094c_alone, s253_094a, h]

/-- **The three readings of the mental state separate** on a corporation that knew
it was contributing and was aware of the risk, but did not realize it broke the
law. -/
theorem readings_differ :
    let c : Contribution := { awareOfRisk := true }
    s253_003a c = false ∧ s253_003a_conductOnly c = true ∧ s253_094c_alone c = true := by
  decide

/-- **The same $190,000 is first degree in 2002 and second degree since 2005.** -/
theorem grade_of_190000 :
    let t : Transaction :=
      { source := some { knewViolation := true }, knewProceeds := true, value := 190_000_00 }
    gradeOn (date 2002 9 13) t = some .first ∧ gradeOn (date 2010 1 4) t = some .second ∧
      gradeOn (date 2020 1 6) t = some .second := by decide

/-- "$100,000 or more" includes $100,000 itself. -/
theorem first_degree_at_exactly_100000 :
    s34_02e .v1993 100_000_00 = some .first ∧ s34_02e .v1993 99_999_99 = some .second := by
  decide

-- Under the 1993 text there was no state jail grade: $2,000 is ungraded.
example : s34_02e .v1993 2_000_00 = none ∧ s34_02e .v2005 2_000_00 = some .stateJail := by decide
-- Conspiracy to commit first degree laundering is second degree.
example : s15_02d .first = .second := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `proceeds`, `Transaction.source`. -/
def agreementAsContribution : OpenQuestion where
  sections := [(.EL, "251.001"), (.EL, "253.094")]
  question := "A 'contribution' includes 'an agreement made ... to make a transfer'. Can an \
    agreement between two committees to exchange corporate money for money from individuals be \
    an unlawful corporate contribution when neither the corporations nor the candidates are \
    parties to it? (DeLay raised both points and did not resolve them.)"
  assumed := "Not reached: the taint is tested on a contribution a corporation or union made."

theorem agreementAsContribution_settled : Settled agreementAsContribution := sorry

end CaseLaw

end TxLaw.Rules.PE.MoneyLaundering
