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
* "Elderly individual" from § 22.04(c)(2): "a person 65 years of age or older".
* Periods of days counted as Gov't Code § 311.014(a) says ("the first day is
  excluded and the last day is included"), made applicable by Penal Code § 1.05(b).

**Stated as theorems, not settled quietly.** § 32.51(c-1)(1) and § 32.31(d)
speak of an offense "committed against an elderly individual" without saying
whether that is the person whose information or card is used or the person
harmed or defrauded; the two readings give different grades
(`whose_age_matters`). The grading functions take the finding as an input.

**Not modelled.** What counts as one "item" of identifying information
(§ 32.51 does not define it; the count is taken as a fact); the remaining
offense elements of § 32.31(b) and § 32.41(a); § 32.31(c)'s presumption that
a person who received notice knew the card was revoked, cancelled or expired
(only its five-day presumption of receipt is modelled); restitution (§ 32.51(d),
§ 32.41(e)); § 32.41(g); Art. 62.102, Code of Criminal Procedure, beyond the
fact that (c-1)(2) names it; weekend and holiday extensions under Gov't Code
§ 311.014(b); enhancement under §§ 12.35(c), 12.42. This is a reading aid, not
legal advice.
-/

namespace TxLaw.Rules.PE.IdentityAndCardFraud

/-! ## 1. Types -/

/-- "The next higher category of offense" (§ 32.51(c-1)). Only (c)(1)–(3) are
raised, so the grades that occur here are state jail, third and second. -/
def raise : Grade → Grade
  | .classC => .classB | .classB => .classA | .classA => .stateJail
  | .stateJail => .third | .third => .second | .second => .first
  | .first => .first | .capital => .capital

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
  sentDay : Nat
  /-- § 32.31(c): "addressed to the cardholder at the last address shown by the
  records of the issuer". -/
  toCardholderRecordAddress : Bool := false
  /-- § 32.41(c)(2): addressed to the issuer at an address shown on the check,
  the bank's records, or the payee's records. -/
  toListedAddress : Bool := false
  /-- § 32.41(c)(3): contains the statement the subsection prints. -/
  containsStatement : Bool := false
  deriving DecidableEq, Repr

/-- The facts § 32.41(b) and (f) ask about. Days are counted from the day of
issue (day 0), so a day can never fall before issue. -/
structure Check where
  /-- (b), parenthetical: "except in the case of a postdated check or order". -/
  postdated : Bool := false
  /-- (b)(1): "no account with the bank or other drawee at the time he issued". -/
  noAccount : Bool := false
  /-- (b)(2): payment was refused "for lack of funds or insufficient funds". -/
  refusedForFunds : Bool := false
  /-- (b)(2): day of presentation, in days after issue. -/
  presentedDay : Nat := 0
  /-- (b)(2), (c): day the issuer received notice of the refusal (actual notice,
  or written notice meeting (c)); `none` if never. -/
  noticeReceivedDay : Option Nat := none
  /-- (b)(2): day the issuer paid the holder in full; `none` if never. -/
  paidInFullDay : Option Nat := none
  /-- (f): "for a child support payment the obligation for which is established
  under a court order". -/
  childSupportUnderCourtOrder : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 22.04(c)(2): "'Elderly individual' means a person 65 years of age or older." -/
def elderly (age : Nat) : Bool := 65 ≤ age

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

/-- § 32.51(c-1)(1)–(2): it is shown that the offense was committed against an
elderly individual, or that the actor used identifying information to
facilitate an offense under Art. 62.102, Code of Criminal Procedure. -/
def c_1Shown (againstElderly facilitates62102 : Bool) : Bool := againstElderly || facilitates62102

/-- § 32.51(c-1): "An offense described for purposes of punishment by
Subsections (c)(1)-(3) is increased to the next higher category of offense".
One increase, however many of (c-1)(1)–(2) are shown: they are joined by "or"
in one sentence. -/
def punishedAs (n : Nat) (againstElderly facilitates62102 : Bool) : Grade :=
  if !c4 n && c_1Shown againstElderly facilitates62102 then raise (gradeC n) else gradeC n

/-- Whose age (c-1)(1) and § 32.31(d) look to. The text does not say. -/
inductive Victim where
  /-- The person whose identifying information (or card) was used. -/
  | informationOwner
  /-- The person the actor intended to harm or defraud. -/
  | personHarmed
  deriving DecidableEq, Repr

/-- "committed against an elderly individual", under a reading. `none` for the
person harmed means it was not an individual (a bank, a merchant). -/
def againstElderly (r : Victim) (ownerAge : Nat) (harmedAge : Option Nat) : Bool :=
  match r with
  | .informationOwner => elderly ownerAge
  | .personHarmed => match harmedAge with
    | some a => elderly a
    | none => false

/-! ### § 32.31 -/

/-- § 32.31(b)(9): "two or more incomplete credit cards or debit cards that
have not been issued to him with intent to complete them without the
effective consent of the issuer". -/
def cardB9 (incompleteCards : Nat) (intentToComplete : Bool) : Bool :=
  2 ≤ incompleteCards && intentToComplete

/-- § 32.31(d): "a state jail felony, except that the offense is a felony of
the third degree if ... committed against an elderly individual". -/
def cardD (againstElderly : Bool) : Grade := if againstElderly then .third else .stateJail

/-- § 32.31(c): written notice sent "by registered or certified mail with return
receipt requested, or by telegram with report of delivery requested, addressed
to the cardholder at the last address shown by the records of the issuer" is
presumed received "no later than five days after sent". The latest presumed
day of receipt, or `none` if the presumption does not apply. -/
def cardC (nt : Notice) : Option Nat :=
  if (nt.method == .registeredOrCertifiedRRR || nt.method == .telegramWithReport)
      && nt.toCardholderRecordAddress then some (nt.sentDay + 5) else none

/-! ### § 32.41 -/

/-- § 32.41(c): written notice sent by (c)(1)(A) or (B), addressed as in (c)(2),
containing the statement of (c)(3). -/
def checkC (nt : Notice) : Bool :=
  (nt.method == .firstClassWithAffidavit || nt.method == .registeredOrCertifiedRRR)
    && nt.toListedAddress && nt.containsStatement

/-- § 32.41(d): "it is presumed that the notice was received no later than five
days after it was sent". The latest presumed day, or `none` if (c) is not met. -/
def checkD (nt : Notice) : Option Nat := if checkC nt then some (nt.sentDay + 5) else none

/-- § 32.41(b)(1): no account with the drawee when the check was issued. -/
def checkB1 (c : Check) : Bool := c.noAccount

/-- "Within N days after" day `d`, counted under Gov't Code § 311.014(a): the
first day excluded, the last included, so the period ends on day `d + N`. -/
def within (n d day : Nat) : Bool := day ≤ d + n

/-- § 32.41(b)(2), first half: "refused ... for lack of funds or insufficient
funds on presentation within 30 days after issue". -/
def presentedInTime (c : Check) : Bool := c.refusedForFunds && within 30 0 c.presentedDay

/-- § 32.41(b)(2), second half: "the issuer failed to pay the holder in full
within 10 days after receiving notice of that refusal". **A choice:** a
payment in full made before the notice arrived counts as paid in time (the
holder has been paid in full, so there is nothing to fail to pay). -/
def failedToPay (c : Check) : Bool :=
  match c.noticeReceivedDay with
  | none => false
  | some r => match c.paidInFullDay with
    | none => true
    | some p => !within 10 r p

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
theorem punishedAs_eq (n : Nat) (e f : Bool) :
    punishedAs n e f = if n < 50 ∧ c_1Shown e f = true then raise (gradeC n) else gradeC n := by
  simp [punishedAs, c4]

/-- The same holds after (c-1), with the findings under (c-1) held fixed. -/
theorem punishedAs_monotone (m n : Nat) (e f : Bool) (h : m ≤ n) :
    punishedAs m e f ≤ punishedAs n e f := by
  show (punishedAs m e f).rank ≤ (punishedAs n e f).rank
  rw [punishedAs_eq, punishedAs_eq]
  by_cases hm : m < 50 <;> by_cases hn : n < 50 <;> cases hs : c_1Shown e f <;>
  rcases gradeC_cases m with ⟨_, g1⟩ | ⟨_, _, g1⟩ | ⟨_, _, g1⟩ | ⟨_, g1⟩ <;>
  rcases gradeC_cases n with ⟨_, g2⟩ | ⟨_, _, g2⟩ | ⟨_, _, g2⟩ | ⟨_, g2⟩ <;>
  first | omega | simp [g1, g2, hm, hn, raise, Grade.rank]

/-- (c-1) raises an offense under (c)(1)–(3) by exactly one grade. -/
theorem c_1_raises_one_step (n : Nat) (e f : Bool) (hn : n < 50) (hs : c_1Shown e f = true) :
    (punishedAs n e f).rank = (gradeC n).rank + 1 := by
  rw [punishedAs_eq]
  rcases gradeC_cases n with ⟨_, g⟩ | ⟨_, _, g⟩ | ⟨_, _, g⟩ | ⟨_, g⟩ <;>
  first | omega | simp [g, hs, hn, raise, Grade.rank]

/-- A 50-or-more item offense against an elderly individual stays a first
degree felony: (c-1) reaches only (c)(1)–(3). -/
theorem fifty_items_elderly_stays_first (n : Nat) (e f : Bool) (h : 50 ≤ n) :
    punishedAs n e f = .first := by
  rw [punishedAs_eq]
  rcases gradeC_cases n with ⟨_, g⟩ | ⟨_, _, g⟩ | ⟨_, _, g⟩ | ⟨_, g⟩ <;>
  first | omega | simp [g, Nat.not_lt.mpr h]

/-- With (c-1) shown, every count from 10 up is a first degree felony: the
exclusion of (c)(4) only keeps the grade from rising past first degree. -/
theorem shown_from_ten_is_first (n : Nat) (e f : Bool) (h : 10 ≤ n)
    (hs : c_1Shown e f = true) : punishedAs n e f = .first := by
  rw [punishedAs_eq]
  by_cases hn : n < 50 <;>
  rcases gradeC_cases n with ⟨_, g⟩ | ⟨_, _, g⟩ | ⟨_, _, g⟩ | ⟨_, g⟩ <;>
  first | omega | simp [g, hs, hn, raise]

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
    punishedAs 3 (againstElderly .informationOwner 70 none) false = .third ∧
    punishedAs 3 (againstElderly .personHarmed 70 none) false = .stateJail ∧
    cardD (againstElderly .informationOwner 70 none) = .third ∧
    cardD (againstElderly .personHarmed 70 none) = .stateJail := by decide

/-- 65 is the line (§ 22.04(c)(2)). -/
example : elderly 65 = true ∧ elderly 64 = false := by decide

/-- § 32.51(e) lets the same conduct be prosecuted under § 32.51 and § 32.31.
Below five items, and without (c-1)(2), the two grade alike, elderly or not. -/
theorem card_and_identity_agree_below_five (n : Nat) (e : Bool) (h : n < 5) :
    punishedAs n e false = cardD e := by
  have : c1 n = true := by simp [c1, h]
  have h4 : c4 n = false := by simp [c4]; omega
  cases e <;> simp [punishedAs, gradeC, cardD, c_1Shown, raise, this, h4]

/-- From five items the identity-fraud grade is higher than the card-abuse grade. -/
theorem identity_outgrades_card_from_five (n : Nat) (e : Bool) (h : 5 ≤ n) :
    (cardD e).rank < (punishedAs n e false).rank := by
  rw [punishedAs_eq]
  by_cases hn : n < 50 <;> cases e <;>
  rcases gradeC_cases n with ⟨_, g⟩ | ⟨_, _, g⟩ | ⟨_, _, g⟩ | ⟨_, g⟩ <;>
  first | omega | simp [g, hn, cardD, c_1Shown, raise, Grade.rank]

/-! ### Notice presumptions: § 32.31(c) against § 32.41(c)–(d) -/

/-- A notice sent on day 0 by `m`, correctly addressed under both sections
and carrying the § 32.41(c)(3) statement. -/
def wellAddressed (m : Method) : Notice :=
  { method := m, sentDay := 0, toCardholderRecordAddress := true, toListedAddress := true,
    containsStatement := true }

/-- The two five-day presumptions reach different mail. First class mail with
an affidavit of service gets § 32.41(d)'s presumption but not § 32.31(c)'s; a
telegram with report of delivery gets § 32.31(c)'s but not § 32.41(d)'s. -/
theorem notice_methods_differ :
    (checkD (wellAddressed .firstClassWithAffidavit) = some 5 ∧
      cardC (wellAddressed .firstClassWithAffidavit) = none) ∧
    (checkD (wellAddressed .telegramWithReport) = none ∧
      cardC (wellAddressed .telegramWithReport) = some 5) := by
  decide

/-- Where both apply they agree: received no later than five days after sending. -/
theorem notice_presumptions_agree (nt : Notice) (hc : cardC nt ≠ none) (hd : checkD nt ≠ none) :
    cardC nt = checkD nt := by
  unfold cardC checkD at *
  split at hc <;> split at hd <;> simp_all

/-! ### § 32.41(b)(2): the windows -/

/-- Presented on day 30 after issue is in time; day 31 is not. -/
theorem thirty_day_line (c : Check) (h : c.refusedForFunds = true) :
    presentedInTime { c with presentedDay := 30 } = true ∧
    presentedInTime { c with presentedDay := 31 } = false := by
  simp [presentedInTime, within, h]

/-- Paying later never helps: if the issuer failed to pay in time by paying on
day `p`, paying on a later day `q` fails too. -/
theorem later_payment_still_fails (c : Check) (p q : Nat) (hpq : p ≤ q)
    (h : failedToPay { c with paidInFullDay := some p } = true) :
    failedToPay { c with paidInFullDay := some q } = true := by
  unfold failedToPay at *
  simp only at *
  split at h
  · simp at h
  · simp [within] at *; omega

/-- The deadline computed two ways. With written notice sent on day `s` and
received on the day (d) presumes at the latest, `s + 5`, the issuer avoids
(b)(2) exactly by paying in full on or before `s + 15`. -/
theorem deadline_from_sending (c : Check) (nt : Notice) (p : Nat) (hc : checkC nt = true)
    (hr : c.noticeReceivedDay = checkD nt) :
    failedToPay { c with paidInFullDay := some p } = false ↔ p ≤ nt.sentDay + 15 := by
  simp [failedToPay, hr, checkD, hc, within]

/-- If payment comes after `s + 15`, the issuer failed to pay in time whatever
day within (d)'s presumption the notice actually arrived. -/
theorem late_after_fifteen (c : Check) (s r p : Nat) (hr : r ≤ s + 5) (hp : s + 15 < p)
    (hn : c.noticeReceivedDay = some r) :
    failedToPay { c with paidInFullDay := some p } = true := by
  simp [failedToPay, hn, within]
  omega

/-- (d) gives only a latest day of receipt, so a payment between the tenth and
fifteenth day after sending is timely or late depending on when the notice in
fact arrived. Sent day 0, paid day 12: late if received day 1, timely if
received day 5. -/
theorem presumed_receipt_is_only_a_bound :
    failedToPay { noticeReceivedDay := some 1, paidInFullDay := some 12 } = true ∧
    failedToPay { noticeReceivedDay := some 5, paidInFullDay := some 12 } = false := by
  decide

/-! ### Worked cases -/

-- 4 items: state jail; 5: third; 9: third; 10: second; 49: second; 50: first.
example : gradeC 4 = .stateJail ∧ gradeC 5 = .third ∧ gradeC 9 = .third ∧
    gradeC 10 = .second ∧ gradeC 49 = .second ∧ gradeC 50 = .first := by decide
-- 7 items used against an elderly victim: third degree raised to second.
example : punishedAs 7 true false = .second := by decide
-- 2 items used to facilitate failure to register (Art. 62.102): third degree.
example : punishedAs 2 false true = .third := by decide
-- Both (c-1)(1) and (2) shown on 2 items: still one increase.
example : punishedAs 2 true true = .third := by decide
-- Card abuse: state jail; against an elderly individual: third degree.
example : cardD false = .stateJail ∧ cardD true = .third := by decide
-- Possessing two incomplete cards with intent to complete them meets (b)(9); one does not.
example : cardB9 2 true = true ∧ cardB9 1 true = false := by decide
-- A bounced check: presented day 20, refused, notice received day 25, never paid.
example : knowledgePresumed
    { refusedForFunds := true, presentedDay := 20, noticeReceivedDay := some 25 } = true := by
  decide
-- The same, paid in full on day 35 (the tenth day after receipt): no presumption.
example : knowledgePresumed
    { refusedForFunds := true, presentedDay := 20, noticeReceivedDay := some 25,
      paidInFullDay := some 35 } = false := by decide
-- A child support check under a court order: Class B; any other: Class C.
example : checkF { childSupportUnderCourtOrder := true } = .classB ∧ checkF {} = .classC := by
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

theorem deceasedChild_settled : Settled deceasedChild := sorry
theorem paymentBeforeNotice_settled : Settled paymentBeforeNotice := sorry

end CaseLaw

end TxLaw.Rules.PE.IdentityAndCardFraud
