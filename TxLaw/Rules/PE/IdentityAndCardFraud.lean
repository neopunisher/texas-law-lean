import TxLaw.Rules.Core

/-!
# Penal Code §§ 32.51, 32.31, 32.41: identity fraud, card abuse, bad checks

From the official text, current through 2025.

**Modelled.**
* § 32.51 (fraudulent use or possession of identifying information): the three
  ways of committing the offense in (b)(1)–(3) as tests on one item; the
  presumption of intent in (b-1) and its exception in (b-2); the item-count
  grades of (c)(1)–(4); the one-step increase of (c-1).
* § 32.31 (credit card or debit card abuse): the grade under (d); the
  presumption of receipt of written notice in (c); (b)(9)'s "two or more
  incomplete" cards.
* § 32.41 (bad check): the presumption of knowledge in (b)(1)–(2), with its
  30-day and 10-day windows, the written notice of (c) and the 5-day
  presumption of receipt in (d); the grade under (f).
* "Elderly individual" from § 22.04(c)(2): "a person 65 years of age or older"
  (Core's `isElderly`), computed from the age of the individual the offense was
  committed against.
* Periods of days counted as Gov't Code § 311.014(a) says ("the first day is
  excluded and the last day is included"), made applicable by Penal Code
  § 1.05(b), over the calendar days of issue, presentation, notice and payment.
* § 311.014(b) for § 32.41(b)(2)'s 30-day and 10-day periods: a last day that is
  a Saturday, Sunday or legal holiday carries to the next day that is none of
  these (`lastDay`). Legal holidays are facts of the check (`Check.holidays`).

**Stated as theorems, not settled quietly.** § 32.51(c-1)(1) and § 32.31(d)
speak of an offense "committed against an elderly individual" without saying
whether that is the person whose information or card is used or the person
harmed or defrauded; the two readings give different grades
(`whose_age_matters`). The grading functions take that individual's age as an
input (`against` picks it under either reading).

**Not modelled.** What counts as one "item" of identifying information
(§ 32.51 does not define it; the count is taken as a fact); the remaining
offense elements of § 32.31(b) and § 32.41(a); § 32.31(c)'s presumption that
a person who received notice knew the card was revoked, cancelled or expired
(only its five-day presumption of receipt is modelled); restitution (§ 32.51(d),
§ 32.41(e)); § 32.41(g); Art. 62.102, Code of Criminal Procedure, beyond the
fact that (c-1)(2) names it; which days are legal holidays; enhancement under
§§ 12.35(c), 12.42. This is a reading aid, not legal advice.

**Increases not computed here.** § 12.48 (nursing home funds) and, for a §
32.51 offense not punishable under its (c-1), § 12.501 (retaliation against a
public servant) can raise these grades. For an offense on or after February 6,
2024, apply `TxLaw.Rules.PE.PunishmentIncreases.punishment` to the grade,
setting `underIdentityC1` where (c-1) applies.
-/

namespace TxLaw.Rules.PE.IdentityAndCardFraud

/-! ## 1. Types -/

/-- One item of information under § 32.51(b). -/
structure Item where
  /-- (b)(2): the person the information concerns is deceased (including a
  stillborn infant or fetus). -/
  ownerDeceased : Bool := false
  /-- (b)(3): the age of the person the information identifies. -/
  ownerAge : Nat := 30
  /-- (b)(1): "the other person's consent or effective consent". -/
  consent : Bool := false
  /-- (b)(2): obtained, possessed, transferred or used with "legal authorization". -/
  legalAuthorization : Bool := false
  deriving DecidableEq, Repr

/-- What the actor possesses, for the presumption of § 32.51(b-1)–(b-2). -/
structure Possession where
  /-- (b-1)(1): number of other (living) persons whose identifying information is possessed. -/
  livingPersons : Nat := 0
  /-- (b-1)(2): number of deceased persons whose information under (b)(2) is possessed. -/
  deceasedPersons : Nat := 0
  /-- (b-2): "a business or other commercial entity or a government agency that
  is engaged in a business activity or governmental function that does not
  violate a penal law of this state". -/
  lawfulEntity : Bool := false
  deriving DecidableEq, Repr

/-- Ways a notice can be sent, for § 32.31(c) and § 32.41(c). -/
inductive Method where
  /-- § 32.41(c)(1)(A): first class mail, evidenced by an affidavit of service. -/
  | firstClassWithAffidavit
  /-- § 32.31(c), § 32.41(c)(1)(B): registered or certified mail, return receipt requested. -/
  | registeredOrCertifiedRRR
  /-- § 32.31(c): telegram with report of delivery requested. -/
  | telegramWithReport
  /-- Any other way (plain first class mail, e-mail, ...). -/
  | other
  deriving DecidableEq, Repr

/-- A written notice. -/
structure Notice where
  /-- § 32.31(c), § 32.41(c)(1) -/
  method : Method
  /-- Day the notice was sent. -/
  sentDay : Day
  /-- § 32.31(c): "addressed to the cardholder at the last address shown by the
  records of the issuer". -/
  toCardholderRecordAddress : Bool := false
  /-- § 32.41(c)(2): addressed to the issuer at an address shown on the check,
  the bank's records, or the payee's records. -/
  toListedAddress : Bool := false
  /-- § 32.41(c)(3): contains the statement the subsection prints. -/
  containsStatement : Bool := false
  deriving DecidableEq, Repr

/-- The facts § 32.41(b) and (f) ask about. -/
structure Check where
  /-- (b): the day "he issued the check or order". -/
  issuedDay : Day
  /-- (b), parenthetical: "except in the case of a postdated check or order". -/
  postdated : Bool := false
  /-- (b)(1): "no account with the bank or other drawee at the time he issued". -/
  noAccount : Bool := false
  /-- (b)(2): payment was refused "for lack of funds or insufficient funds". -/
  refusedForFunds : Bool := false
  /-- (b)(2): day of presentation. -/
  presentedDay : Day := issuedDay
  /-- (b)(2), (c): day the issuer received notice of the refusal (actual notice,
  or written notice meeting (c)); `none` if never. -/
  noticeReceivedDay : Option Day := none
  /-- (b)(2): day the issuer paid the holder in full; `none` if never. -/
  paidInFullDay : Option Day := none
  /-- (f): "for a child support payment the obligation for which is established
  under a court order". -/
  childSupportUnderCourtOrder : Bool := false
  /-- Gov't Code § 311.014(b): the days that were a "legal holiday". Saturdays and
  Sundays need not be listed. -/
  holidays : List Day := []
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 32.51 -/

/-- § 32.51(b)(1): "identifying information of another person without the
other person's consent or effective consent". -/
def b1 (i : Item) : Bool := !i.ownerDeceased && !i.consent

/-- § 32.51(b)(2): information concerning a deceased natural person, "if the
item of information is obtained, possessed, transferred, or used without legal
authorization". -/
def b2 (i : Item) : Bool := i.ownerDeceased && !i.legalAuthorization

/-- § 32.51(b)(3): "identifying information of a child younger than 18 years of
age". No consent element. **A choice:** limited to a living child. (b)(2) calls
information about a deceased person what "would be identifying information of
that person were that person alive", which suggests it is not itself
"identifying information"; deceased persons are then left to (b)(2). -/
def b3 (i : Item) : Bool := !i.ownerDeceased && i.ownerAge < 18

/-- § 32.51(b): "with the intent to harm or defraud another", an item under
(b)(1), (2) or (3). -/
def b (intent : Bool) (i : Item) : Bool := intent && (b1 i || b2 i || b3 i)

/-- § 32.51(b-1)(1): "the identifying information of three or more other persons". -/
def b1_1 (p : Possession) : Bool := 3 ≤ p.livingPersons

/-- § 32.51(b-1)(2): "information described by Subsection (b)(2) concerning
three or more deceased persons". -/
def b1_2 (p : Possession) : Bool := 3 ≤ p.deceasedPersons

/-- § 32.51(b-1)(3): information under (1) or (2) "concerning three or more
persons or deceased persons" taken together. -/
def b1_3 (p : Possession) : Bool := 3 ≤ p.livingPersons + p.deceasedPersons

/-- § 32.51(b-1), with the exception of (b-2): intent to harm or defraud is presumed. -/
def intentPresumed (p : Possession) : Bool :=
  !p.lawfulEntity && (b1_1 p || b1_2 p || b1_3 p)

/-- § 32.51(c)(1): "less than five" items: state jail felony. -/
def c1 (n : Nat) : Bool := n < 5

/-- § 32.51(c)(2): "five or more but less than 10": third degree. -/
def c2 (n : Nat) : Bool := 5 ≤ n && n < 10

/-- § 32.51(c)(3): "10 or more but less than 50": second degree. -/
def c3 (n : Nat) : Bool := 10 ≤ n && n < 50

/-- § 32.51(c)(4): "50 or more": first degree. -/
def c4 (n : Nat) : Bool := 50 ≤ n

/-- § 32.51(c), read literally: grade `g` applies to `n` items if its subdivision is met. -/
def cApplies (n : Nat) : Grade → Bool
  | .stateJail => c1 n
  | .third => c2 n
  | .second => c3 n
  | .first => c4 n
  | _ => false

/-- § 32.51(c): the grade by number of items. -/
def gradeC (n : Nat) : Grade :=
  if c1 n then .stateJail else if c2 n then .third else if c3 n then .second else .first

/-- "committed against an elderly individual as defined by Section 22.04"
(§ 32.51(c-1)(1), § 32.31(d)); § 22.04(c)(2): "a person 65 years of age or
older". `against` is the age, in completed years, of the individual the offense
was committed against; `none` if it was committed against no individual (a
bank, a merchant) or the age is not shown. -/
def againstElderly (against : Option Nat) : Bool := against.any isElderly

/-- § 32.51(c-1)(1)–(2): it is shown that the offense was committed against an
elderly individual, or that the actor used identifying information to
facilitate an offense under Art. 62.102, Code of Criminal Procedure. -/
def c_1Shown (against : Option Nat) (facilitates62102 : Bool) : Bool :=
  againstElderly against || facilitates62102

/-- § 32.51(c-1): "An offense described for purposes of punishment by
Subsections (c)(1)-(3) is increased to the next higher category of offense".
One increase, however many of (c-1)(1)–(2) are shown: they are joined by "or"
in one sentence. -/
def punishedAs (n : Nat) (against : Option Nat) (facilitates62102 : Bool) : Grade :=
  if !c4 n && c_1Shown against facilitates62102 then Grade.next (gradeC n) else gradeC n

/-- Whose age (c-1)(1) and § 32.31(d) look to. The text does not say. -/
inductive Victim where
  /-- The person whose identifying information (or card) was used. -/
  | informationOwner
  /-- The person the actor intended to harm or defraud. -/
  | personHarmed
  deriving DecidableEq, Repr

/-- The age of the individual the offense was "committed against", under a
reading. `none` for the person harmed means it was not an individual (a bank,
a merchant). -/
def against (r : Victim) (ownerAge : Nat) (harmedAge : Option Nat) : Option Nat :=
  match r with
  | .informationOwner => some ownerAge
  | .personHarmed => harmedAge

/-! ### § 32.31 -/

/-- § 32.31(b)(9): "two or more incomplete credit cards or debit cards that
have not been issued to him with intent to complete them without the
effective consent of the issuer". -/
def cardB9 (incompleteCards : Nat) (intentToComplete : Bool) : Bool :=
  2 ≤ incompleteCards && intentToComplete

/-- § 32.31(d): "a state jail felony, except that the offense is a felony of
the third degree if ... committed against an elderly individual". -/
def cardD (against : Option Nat) : Grade :=
  if againstElderly against then .third else .stateJail

/-- § 32.31(c): written notice sent "by registered or certified mail with return
receipt requested, or by telegram with report of delivery requested, addressed
to the cardholder at the last address shown by the records of the issuer" is
presumed received "no later than five days after sent". The latest presumed
day of receipt, or `none` if the presumption does not apply. **A choice:** as in
`checkD`, the fifth day is not carried past a weekend or holiday. -/
def cardC (nt : Notice) : Option Day :=
  if (nt.method == .registeredOrCertifiedRRR || nt.method == .telegramWithReport)
      && nt.toCardholderRecordAddress then some (nt.sentDay.plus 5) else none

/-! ### § 32.41 -/

/-- § 32.41(c): written notice sent by (c)(1)(A) or (B), addressed as in (c)(2),
containing the statement of (c)(3). -/
def checkC (nt : Notice) : Bool :=
  (nt.method == .firstClassWithAffidavit || nt.method == .registeredOrCertifiedRRR)
    && nt.toListedAddress && nt.containsStatement

/-- § 32.41(d): "it is presumed that the notice was received no later than five
days after it was sent". The latest presumed day, or `none` if (c) is not met.
**A choice:** this dates a presumed receipt and is not a time in which anyone
must act, so it is not treated as a period that § 311.014(b) extends; see
`CaseLaw.presumedReceiptOnAWeekend`. -/
def checkD (nt : Notice) : Option Day :=
  if checkC nt then some (nt.sentDay.plus 5) else none

/-- § 32.41(b)(1): no account with the drawee when the check was issued. -/
def checkB1 (c : Check) : Bool := c.noAccount

/-- The last day of a period of `n` days after `d`. Gov't Code § 311.014(a): the
first day is excluded and the last included. (b): if that day "is a Saturday,
Sunday, or legal holiday, the period is extended to include the next day that is
not a Saturday, Sunday, or legal holiday". -/
def lastDay (n : Nat) (d : Day) (holidays : List Day := []) : Day :=
  (d.plus n).rollPast fun x => isWeekend x || holidays.contains x

/-- "Within N days after" day `d`: on or before the period's `lastDay`. -/
def within (n : Nat) (d day : Day) (holidays : List Day := []) : Bool :=
  day ≤ lastDay n d holidays

/-- § 32.41(b)(2), first half: "refused ... for lack of funds or insufficient
funds on presentation within 30 days after issue". -/
def presentedInTime (c : Check) : Bool :=
  c.refusedForFunds && within 30 c.issuedDay c.presentedDay c.holidays

/-- § 32.41(b)(2), second half: "the issuer failed to pay the holder in full
within 10 days after receiving notice of that refusal". **A choice:** a
payment in full made before the notice arrived counts as paid in time (the
holder has been paid in full, so there is nothing to fail to pay). -/
def failedToPay (c : Check) : Bool :=
  match c.noticeReceivedDay with
  | none => false
  | some r => match c.paidInFullDay with
    | none => true
    | some p => !within 10 r p c.holidays

/-- § 32.41(b)(2). -/
def checkB2 (c : Check) : Bool := presentedInTime c && failedToPay c

/-- § 32.41(b): the issuer's knowledge is presumed "(except in the case of a
postdated check or order)" if (b)(1) or (b)(2). -/
def knowledgePresumed (c : Check) : Bool := !c.postdated && (checkB1 c || checkB2 c)

/-- § 32.41(f): "a Class C misdemeanor", or "a Class B misdemeanor" for a court-ordered
child support payment. -/
def checkF (c : Check) : Grade := if c.childSupportUnderCourtOrder then .classB else .classC

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "32.51"), (.PE, "32.31"), (.PE, "32.41"), (.PE, "22.04"), (.PE, "1.05"),
   (.CR, "62.102"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### § 32.51(c): the item bands -/

/-- The bands of (c) leave no gap and do not overlap: for every count, exactly
one grade applies, and it is `gradeC`. -/
theorem bands_exactly_one (n : Nat) (g : Grade) : cApplies n g = true ↔ g = gradeC n := by
  cases g <;> simp [cApplies, gradeC, c1, c2, c3, c4] <;> (repeat' split) <;> simp_all <;> omega

/-- The four bands, as a case split for the proofs below. -/
theorem gradeC_cases (n : Nat) :
    (n < 5 ∧ gradeC n = .stateJail) ∨ (5 ≤ n ∧ n < 10 ∧ gradeC n = .third) ∨
    (10 ≤ n ∧ n < 50 ∧ gradeC n = .second) ∨ (50 ≤ n ∧ gradeC n = .first) := by
  by_cases h1 : n < 5
  · left; simp [gradeC, c1, h1]
  by_cases h2 : n < 10
  · right; left; simp [gradeC, c1, c2, h1, h2]; omega
  by_cases h3 : n < 50
  · right; right; left; simp [gradeC, c1, c2, c3, h1, h2, h3]; omega
  · right; right; right; simp [gradeC, c1, c2, c3, h1, h2, h3]; omega

/-- More items never mean a lower grade. -/
theorem gradeC_monotone (m n : Nat) (h : m ≤ n) : gradeC m ≤ gradeC n := by
  show (gradeC m).rank ≤ (gradeC n).rank
  rcases gradeC_cases m with ⟨_, g1⟩ | ⟨_, _, g1⟩ | ⟨_, _, g1⟩ | ⟨_, g1⟩ <;>
  rcases gradeC_cases n with ⟨_, g2⟩ | ⟨_, _, g2⟩ | ⟨_, _, g2⟩ | ⟨_, g2⟩ <;>
  first | omega | simp [g1, g2, Grade.rank]

/-- (c-1) applies exactly to counts under 50 when one of its findings is shown. -/
theorem punishedAs_eq (n : Nat) (e : Option Nat) (f : Bool) :
    punishedAs n e f = if n < 50 ∧ c_1Shown e f = true then Grade.next (gradeC n) else gradeC n := by
  simp [punishedAs, c4]

/-- The same holds after (c-1), with the findings under (c-1) held fixed. -/
theorem punishedAs_monotone (m n : Nat) (e : Option Nat) (f : Bool) (h : m ≤ n) :
    punishedAs m e f ≤ punishedAs n e f := by
  show (punishedAs m e f).rank ≤ (punishedAs n e f).rank
  rw [punishedAs_eq, punishedAs_eq]
  by_cases hm : m < 50 <;> by_cases hn : n < 50 <;> cases hs : c_1Shown e f <;>
  rcases gradeC_cases m with ⟨_, g1⟩ | ⟨_, _, g1⟩ | ⟨_, _, g1⟩ | ⟨_, g1⟩ <;>
  rcases gradeC_cases n with ⟨_, g2⟩ | ⟨_, _, g2⟩ | ⟨_, _, g2⟩ | ⟨_, g2⟩ <;>
  first | omega | simp [g1, g2, hm, hn, Grade.next, Grade.rank]

/-- (c-1) raises an offense under (c)(1)–(3) by exactly one grade. -/
theorem c_1_raises_one_step (n : Nat) (e : Option Nat) (f : Bool) (hn : n < 50)
    (hs : c_1Shown e f = true) :
    (punishedAs n e f).rank = (gradeC n).rank + 1 := by
  rw [punishedAs_eq]
  rcases gradeC_cases n with ⟨_, g⟩ | ⟨_, _, g⟩ | ⟨_, _, g⟩ | ⟨_, g⟩ <;>
  first | omega | simp [g, hs, hn, Grade.next, Grade.rank]

/-- A 50-or-more item offense against an elderly individual stays a first
degree felony: (c-1) reaches only (c)(1)–(3). -/
theorem fifty_items_elderly_stays_first (n : Nat) (e : Option Nat) (f : Bool) (h : 50 ≤ n) :
    punishedAs n e f = .first := by
  rw [punishedAs_eq]
  rcases gradeC_cases n with ⟨_, g⟩ | ⟨_, _, g⟩ | ⟨_, _, g⟩ | ⟨_, g⟩ <;>
  first | omega | simp [g, Nat.not_lt.mpr h]

/-- With (c-1) shown, every count from 10 up is a first degree felony: the
exclusion of (c)(4) only keeps the grade from rising past first degree. -/
theorem shown_from_ten_is_first (n : Nat) (e : Option Nat) (f : Bool) (h : 10 ≤ n)
    (hs : c_1Shown e f = true) : punishedAs n e f = .first := by
  rw [punishedAs_eq]
  by_cases hn : n < 50 <;>
  rcases gradeC_cases n with ⟨_, g⟩ | ⟨_, _, g⟩ | ⟨_, _, g⟩ | ⟨_, g⟩ <;>
  first | omega | simp [g, hs, hn, Grade.next]

/-! ### § 32.51(b), (b-1), (b-2) -/

/-- (b)(3) is wider than (b)(1) for children: a child's information used with
the child's consent is still within (b)(3), though outside (b)(1). -/
theorem b3_reaches_consenting_child :
    ∃ i : Item, b3 i = true ∧ b1 i = false :=
  ⟨{ ownerAge := 16, consent := true }, by decide⟩

/-- (b-1)(3) already contains (b-1)(1) and (b-1)(2): the presumption arises
exactly when (b-1)(3) does and (b-2) does not apply. -/
theorem b1_3_subsumes (p : Possession) :
    intentPresumed p = (!p.lawfulEntity && b1_3 p) := by
  cases p with
  | mk l d e =>
    cases e <;> simp [intentPresumed, b1_1, b1_2, b1_3] <;> omega

/-- …and is strictly wider: two living persons and one deceased meet (3) only. -/
theorem b1_3_strictly_wider :
    ∃ p : Possession, b1_3 p = true ∧ b1_1 p = false ∧ b1_2 p = false :=
  ⟨{ livingPersons := 2, deceasedPersons := 1 }, by decide⟩

/-- The presumption counts persons; the grade counts items. Sixty items about
one person are a first degree felony without the presumption of intent; one
item each about three persons raises the presumption but is a state jail felony. -/
theorem persons_versus_items :
    (gradeC 60 = .first ∧ intentPresumed { livingPersons := 1 } = false) ∧
    (gradeC 3 = .stateJail ∧ intentPresumed { livingPersons := 3 } = true) := by decide

/-! ### Whose age: § 32.51(c-1)(1), § 32.31(d) -/

/-- **The text gives two grades for one set of facts.** Three items of a
70-year-old's information used to defraud a bank: under the reading that looks
to the information's owner the offense is third degree; under the reading that
looks to the person defrauded it stays a state jail felony. Card abuse under
§ 32.31(d) on the same facts splits the same way. -/
theorem whose_age_matters :
    punishedAs 3 (against .informationOwner 70 none) false = .third ∧
    punishedAs 3 (against .personHarmed 70 none) false = .stateJail ∧
    cardD (against .informationOwner 70 none) = .third ∧
    cardD (against .personHarmed 70 none) = .stateJail := by decide

/-- 65 is the line (§ 22.04(c)(2)): the same three items are a state jail felony
against a person of 64 and a third degree felony against a person of 65, and
card abuse turns at the same birthday. -/
example : punishedAs 3 (some 64) false = .stateJail ∧ punishedAs 3 (some 65) false = .third ∧
    cardD (some 64) = .stateJail ∧ cardD (some 65) = .third := by decide

/-- § 32.51(e) lets the same conduct be prosecuted under § 32.51 and § 32.31.
Below five items, and without (c-1)(2), the two grade alike, elderly or not. -/
theorem card_and_identity_agree_below_five (n : Nat) (e : Option Nat) (h : n < 5) :
    punishedAs n e false = cardD e := by
  have : c1 n = true := by simp [c1, h]
  have h4 : c4 n = false := by simp [c4]; omega
  cases he : againstElderly e <;>
    simp [punishedAs, gradeC, cardD, c_1Shown, Grade.next, this, h4, he]

/-- From five items the identity-fraud grade is higher than the card-abuse grade. -/
theorem identity_outgrades_card_from_five (n : Nat) (e : Option Nat) (h : 5 ≤ n) :
    (cardD e).rank < (punishedAs n e false).rank := by
  rw [punishedAs_eq]
  by_cases hn : n < 50 <;> cases he : againstElderly e <;>
  rcases gradeC_cases n with ⟨_, g⟩ | ⟨_, _, g⟩ | ⟨_, _, g⟩ | ⟨_, g⟩ <;>
  first | omega | simp [g, hn, cardD, c_1Shown, Grade.next, Grade.rank, he]

/-! ### Notice presumptions: § 32.31(c) against § 32.41(c)–(d) -/

/-- A notice sent on day `sent` by `m`, correctly addressed under both sections
and carrying the § 32.41(c)(3) statement. -/
def wellAddressed (m : Method) (sent : Day) : Notice :=
  { method := m, sentDay := sent, toCardholderRecordAddress := true, toListedAddress := true,
    containsStatement := true }

/-- The two five-day presumptions reach different mail. First class mail with
an affidavit of service gets § 32.41(d)'s presumption but not § 32.31(c)'s; a
telegram with report of delivery gets § 32.31(c)'s but not § 32.41(d)'s. -/
theorem notice_methods_differ (sent : Day) :
    (checkD (wellAddressed .firstClassWithAffidavit sent) = some (sent.plus 5) ∧
      cardC (wellAddressed .firstClassWithAffidavit sent) = none) ∧
    (checkD (wellAddressed .telegramWithReport sent) = none ∧
      cardC (wellAddressed .telegramWithReport sent) = some (sent.plus 5)) := by
  simp [checkD, checkC, cardC, wellAddressed]

/-- Where both apply they agree: received no later than five days after sending. -/
theorem notice_presumptions_agree (nt : Notice) (hc : cardC nt ≠ none) (hd : checkD nt ≠ none) :
    cardC nt = checkD nt := by
  unfold cardC checkD at *
  split at hc <;> split at hd <;> simp_all

/-! ### § 32.41(b)(2): the windows -/

/-- Presented on day 30 after issue is in time; the day after the period's last
day is not. The last day is day 30 unless § 311.014(b) carries it further. -/
theorem thirty_day_line (c : Check) (h : c.refusedForFunds = true) :
    presentedInTime { c with presentedDay := c.issuedDay.plus 30 } = true ∧
    presentedInTime
      { c with presentedDay := (lastDay 30 c.issuedDay c.holidays).plus 1 } = false := by
  have h30 : c.issuedDay.plus 30 ≤ lastDay 30 c.issuedDay c.holidays :=
    LawCore.Day.le_rollPast _ _ _
  simp only [presentedInTime, within, h, Bool.true_and, decide_eq_true_eq, decide_eq_false_iff_not]
  exact ⟨h30, Nat.not_succ_le_self _⟩

/-- Paying later never helps: if the issuer failed to pay in time by paying on
day `p`, paying on a later day `q` fails too. -/
theorem later_payment_still_fails (c : Check) (p q : Day) (hpq : p ≤ q)
    (h : failedToPay { c with paidInFullDay := some p } = true) :
    failedToPay { c with paidInFullDay := some q } = true := by
  unfold failedToPay at *
  simp only at *
  split at h
  · simp at h
  · simp [within, Day.le_def] at *; omega

/-- The deadline computed two ways. With written notice sent on day `s` and
received on the day (d) presumes at the latest, five days after `s`, the issuer
avoids (b)(2) exactly by paying in full on or before the fifteenth day after `s`,
or, if that is a weekend or holiday, the next day that is neither. -/
theorem deadline_from_sending (c : Check) (nt : Notice) (p : Day) (hc : checkC nt = true)
    (hr : c.noticeReceivedDay = checkD nt) :
    failedToPay { c with paidInFullDay := some p } = false ↔
      p ≤ lastDay 15 nt.sentDay c.holidays := by
  have e : lastDay 10 (nt.sentDay.plus 5) c.holidays = lastDay 15 nt.sentDay c.holidays := rfl
  simp [failedToPay, hr, checkD, hc, within, e]

/-- Rolling forward keeps the order of two days. -/
private theorem rollPast_mono (closed : Day → Bool) (fuel : Nat) (a b : Day) (h : a ≤ b) :
    a.rollPast closed fuel ≤ b.rollPast closed fuel := by
  induction fuel generalizing a b with
  | zero => exact h
  | succ k ih =>
    by_cases ha : closed a = true
    · by_cases hb : closed b = true
      · simp only [LawCore.Day.rollPast, ha, hb, ite_true]
        exact ih (a.plus 1) (b.plus 1) (Nat.succ_le_succ h)
      · have hab : a.plus 1 ≤ b := by
          rcases Nat.eq_or_lt_of_le h with e | e
          · have same : a = b := congrArg LawCore.Day.mk e
            exact absurd (same ▸ ha) hb
          · exact e
        have stays : ∀ j, b.rollPast closed j = b := by
          intro j; cases j <;> simp [LawCore.Day.rollPast, hb]
        have := ih (a.plus 1) b hab
        rw [stays] at this
        rw [stays]
        simpa only [LawCore.Day.rollPast, ha, ite_true] using this
    · have : a.rollPast closed (k + 1) = a := by simp [LawCore.Day.rollPast, ha]
      rw [this]
      exact Nat.le_trans h (LawCore.Day.le_rollPast _ _ _)

/-- If payment comes after the last day of the fifteen after `s` (extended as
§ 311.014(b) says), the issuer failed to pay in time whatever day within (d)'s
presumption the notice actually arrived. -/
theorem late_after_fifteen (c : Check) (s r p : Day) (hr : r ≤ s.plus 5)
    (hp : lastDay 15 s c.holidays < p) (hn : c.noticeReceivedDay = some r) :
    failedToPay { c with paidInFullDay := some p } = true := by
  have h : lastDay 10 r c.holidays ≤ lastDay 15 s c.holidays :=
    rollPast_mono _ _ (r.plus 10) (s.plus 15) (Nat.add_le_add_right hr 10)
  simp only [failedToPay, hn, within, Bool.not_eq_true', decide_eq_false_iff_not]
  exact Nat.not_le.mpr (Nat.lt_of_le_of_lt h hp)

/-- (d) gives only a latest day of receipt, so a payment after the last day of
the ten after sending, and no later than the last day of the fifteen (each
extended as § 311.014(b) says), is timely or late depending on when the notice in
fact arrived. A check of 1 February 2024, notice sent 1 March, paid 13 March:
late if received 2 March, timely if received 6 March. -/
theorem presumed_receipt_is_only_a_bound :
    failedToPay
      { issuedDay := date 2024 2 1, noticeReceivedDay := some (date 2024 3 2),
        paidInFullDay := some (date 2024 3 13) } = true ∧
    failedToPay
      { issuedDay := date 2024 2 1, noticeReceivedDay := some (date 2024 3 6),
        paidInFullDay := some (date 2024 3 13) } = false := by
  decide

/-! ### Worked cases -/

-- 4 items: state jail; 5: third; 9: third; 10: second; 49: second; 50: first.
example : gradeC 4 = .stateJail ∧ gradeC 5 = .third ∧ gradeC 9 = .third ∧
    gradeC 10 = .second ∧ gradeC 49 = .second ∧ gradeC 50 = .first := by decide
-- 7 items used against a victim of 72: third degree raised to second.
example : punishedAs 7 (some 72) false = .second := by decide
-- 2 items used to facilitate failure to register (Art. 62.102): third degree.
example : punishedAs 2 none true = .third := by decide
-- Both (c-1)(1) and (2) shown on 2 items: still one increase.
example : punishedAs 2 (some 72) true = .third := by decide
-- Card abuse: state jail; against an individual of 72: third degree.
example : cardD none = .stateJail ∧ cardD (some 72) = .third := by decide
-- Possessing two incomplete cards with intent to complete them meets (b)(9); one does not.
example : cardB9 2 true = true ∧ cardB9 1 true = false := by decide
/-- A check issued 2 January 2024 and refused for insufficient funds. -/
private def refused : Check := { issuedDay := date 2024 1 2, refusedForFunds := true }
/-- The same, presented on 22 January, notice of the refusal received on 27 January. -/
private def noticed : Check :=
  { refused with presentedDay := date 2024 1 22, noticeReceivedDay := some (date 2024 1 27) }

-- Presented on 1 February, the 30th day after issue, the check is within (b)(2); on
-- 2 February, the 31st, it is not.
example : presentedInTime { refused with presentedDay := date 2024 2 1 } = true ∧
    presentedInTime { refused with presentedDay := date 2024 2 2 } = false := by decide
-- Notice received and the check never paid: knowledge is presumed.
example : knowledgePresumed noticed = true := by decide
-- Paid in full on 6 February (the tenth day after receipt): no presumption; paid on
-- 7 February, the eleventh: presumed.
example : knowledgePresumed { noticed with paidInFullDay := some (date 2024 2 6) } = false ∧
    knowledgePresumed { noticed with paidInFullDay := some (date 2024 2 7) } = true := by decide
-- Notice sent Friday 27 February 2026 and received Wednesday 4 March. The tenth day after
-- receipt is Saturday 14 March, so payment on Monday the 16th is in time and on Tuesday the
-- 17th is not; if the 16th were a legal holiday, the 17th would be in time.
private def weekendNotice : Check :=
  { issuedDay := date 2026 2 20, refusedForFunds := true, presentedDay := date 2026 2 24,
    noticeReceivedDay := some (date 2026 3 4), paidInFullDay := some (date 2026 3 16) }
#guard knowledgePresumed weekendNotice = false
#guard knowledgePresumed { weekendNotice with paidInFullDay := some (date 2026 3 17) } = true
#guard knowledgePresumed
  { weekendNotice with paidInFullDay := some (date 2026 3 17), holidays := [date 2026 3 16] }
    = false
-- A check issued Thursday 8 January 2026: day 30 is Saturday 7 February, so presentment on
-- Monday the 9th is within 30 days and on Tuesday the 10th is not.
private def presentedOn (d : Day) : Check :=
  { issuedDay := date 2026 1 8, refusedForFunds := true, presentedDay := d }
#guard presentedInTime (presentedOn (date 2026 2 9))
#guard !presentedInTime (presentedOn (date 2026 2 10))
-- A child support check under a court order: Class B; any other: Class C.
example : checkF { issuedDay := date 2024 1 2, childSupportUnderCourtOrder := true } = .classB ∧
    checkF { issuedDay := date 2024 1 2 } = .classC := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `b3` (living child only). -/
def deceasedChild : OpenQuestion where
  sections := [(.PE, "32.51")]
  question := "Does § 32.51(b)(3) (identifying information of a child younger than 18) reach \
    information about a deceased child, or is such information governed only by (b)(2), \
    which requires that it be used without legal authorization?"
  assumed := "Only by (b)(2): `b3` is limited to a living child."

/-- `failedToPay`, `checkB2`, `knowledgePresumed`. -/
def paymentBeforeNotice : OpenQuestion where
  sections := [(.PE, "32.41")]
  question := "Under § 32.41(b)(2), does a payment in full made before the issuer receives \
    notice of the refusal count as paying the holder in full 'within 10 days after receiving \
    notice'?"
  assumed := "Yes: `failedToPay` treats any payment on or before the tenth day after receipt \
    as timely."

/-- `checkD`, `cardC`. -/
def presumedReceiptOnAWeekend : OpenQuestion where
  sections := [(.PE, "32.41"), (.PE, "32.31"), (.GV, "311.014")]
  question := "If the fifth day after a notice is sent is a Saturday, Sunday, or legal \
    holiday, does Gov't Code § 311.014(b) move the latest presumed day of receipt under \
    § 32.41(d) or § 32.31(c) to the next business day?"
  assumed := "No: `checkD` and `cardC` give the fifth day itself; the presumption dates a \
    receipt and sets no time to act. The case law has not been searched for this."

theorem deceasedChild_settled : Settled deceasedChild := sorry

def paymentBeforeNotice_statute : StatuteAnswer paymentBeforeNotice where
  citation := "Tex. Penal Code § 32.41(b)(2)"
  code := .PE
  sect := "32.41"
  words := "the issuer failed to pay the holder in full within 10 days after receiving notice of that \
    refusal."
  holding := "An issuer who had already paid the holder in full before notice arrived has not 'failed to \
    pay the holder in full'. The ten days are the latest time for payment, so the presumption \
    does not arise."
  changed := false

theorem presumedReceiptOnAWeekend_settled : Settled presumedReceiptOnAWeekend := sorry

end CaseLaw

end TxLaw.Rules.PE.IdentityAndCardFraud
