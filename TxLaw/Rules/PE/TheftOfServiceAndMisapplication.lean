import TxLaw.Rules.Core
import TxLaw.Rules.Theft

/-!
# Penal Code §§ 31.04 and 32.45: theft of service and misapplication of fiduciary property

From the official text, current through 2025 (§ 31.04 carries a 2025 amendment).

**Modelled.** § 31.04(b): the five presumptions of intent to avoid payment, with
the notice rules of (b-1) and (c), the receipt presumptions of (d), the
"rental agreement" carve-out of (d-2), the refutation of (d-4) and the business
day of (d-5). § 31.04(e): the seven value bands. § 32.45(c): the seven value
bands; (d): the one-step increase for an offense against an "elderly
individual", which § 22.04(c)(2) defines as "a person 65 years of age or older".
Periods of days are counted under Government Code § 311.014, which Penal Code
§ 1.05(b) applies "unless a different construction is required by the context".
Grades come from `TxLaw.Rules.Core`; the theft bands and `raise` from
`TxLaw.Rules.Theft`, so that "the bands match theft" is a theorem, not a remark.

**Recorded as choices, each with a witness that the choice matters.** Whether a
rent-to-own agreement ((d-2)(1)–(3)) is a "rental agreement" for (b)(3)–(4)
(`rentToOwn_reading_matters`); whether (b)(1)'s "in circumstances where payment
is ordinarily made immediately" qualifies "absconded" as well as "expressly
refused" (`b1_reading_matters`); and whether § 311.014(b) moves a fifth business
day that falls on a Saturday (`saturday_choice_matters`). The last is not a gap:
§ 1.05(b) and § 311.026(a) resolve it toward the extension, and this file follows them.

**Not modelled.** Whether an offense was committed (§ 31.04(a), § 32.45(a)–(b));
§ 31.04(d-1), (d-3), (f) and (g); § 32.45(e); how value is found (§§ 31.08,
32.02) beyond taking it as a number; § 31.06's check presumption, which also
reaches service secured by check; § 31.09's aggregation of amounts for grading;
the receipt presumption for (b)(3) notice, which neither (b-1) nor (c) governs;
§ 12.35(c). This is a reading aid, not legal advice.

**Increases not computed here.** § 12.48 (nursing home funds) and § 12.49 (a
controlled substance, theft of service) can raise these grades. For an offense
on or after February 6, 2024, apply
`TxLaw.Rules.PE.PunishmentIncreases.punishment` to the grade.
-/

namespace TxLaw.Rules.PE.TheftOfServiceAndMisapplication

open TxLaw.Rules

/-! ## 1. Types -/

/-- How a notice was sent. § 31.04(b-1)(2), (c)(2) -/
inductive Method where
  | certifiedMail | commercialDelivery | email | textMessage | other
  deriving DecidableEq, Repr

/-- Which of the actor's contacts it was sent to. § 31.04(b-1)(3), (c)(3) -/
inductive Contact where
  | mailingAddress | emailAddress | phoneNumber | otherContact
  deriving DecidableEq, Repr

/-- A notice demanding payment or return. -/
structure Notice where
  /-- "in writing". (b-1)(1), (c)(1) -/
  written : Bool := true
  /-- How it was sent. (b-1)(2), (c)(2); certified mail includes "registered" mail
  "with return receipt requested". -/
  method : Method := .certifiedMail
  /-- The contact it was sent to. (b-1)(3), (c)(3) -/
  contact : Contact := .mailingAddress
  /-- That contact is "shown on" the agreement, the records of the person whose
  service was secured, or the check or the drawee's records. (b-1)(3)(A)–(C), (c)(3)(A)–(C) -/
  shownOnRecords : Bool := true
  /-- It is a "notice demanding payment". (b)(2), (b)(3), (a)(4) -/
  demandsPayment : Bool := false
  /-- It is a "notice demanding return". (b)(4)(A)–(C), (b)(5)(A); one notice may
  demand both payment and return. -/
  demandsReturn : Bool := false
  deriving DecidableEq, Repr

/-- What the actor held property under. -/
inductive Holding where
  /-- No property is held. -/
  | none
  /-- A rental agreement that is not of the kind (d-2) describes. -/
  | rental
  /-- An agreement "described by Subsections (d-2)(1)-(3)": personal use, renewable
  with each payment, ownership possible. (b)(5), (d-2), (d-4) -/
  | rentToOwn
  deriving DecidableEq, Repr

/-- The facts § 31.04(b) asks about. -/
structure Facts where
  /-- "absconded without paying". (b)(1) -/
  absconded : Bool := false
  /-- "expressly refused to pay". (b)(1) -/
  expresslyRefused : Bool := false
  /-- "payment is ordinarily made immediately upon rendering of the service". (b)(1) -/
  payOnRendering : Bool := false
  /-- Payment was due "under a service agreement". (b)(2) -/
  serviceAgreement : Bool := false
  /-- What property, if any, was held and under what. (b)(3)–(5), (d-2), (d-4) -/
  holding : Holding := .none
  /-- The return was "after the expiration of the rental agreement". (b)(3).
  Meaningful only when the property was returned (`returnedOn` is `some`);
  `s3104b3` requires both, so incoherent facts raise no presumption. -/
  returnedAfterExpiration : Bool := false
  /-- The notice demanding payment or return, if any. (b)(2)–(5), (b-1), (c) -/
  notice : Option Notice := none
  /-- The day the actor received that notice. It matters only when there is a
  notice and something was paid or returned. (b)(2)–(5), (d) -/
  received : Day := ⟨0⟩
  /-- The day payment was made; `none` if never. (b)(2), (b)(3) -/
  paidOn : Option Day := none
  /-- The day the property was returned; `none` if never. (b)(3)–(5) -/
  returnedOn : Option Day := none
  /-- The value of the rented property, in cents. (b)(4)(A)–(C) -/
  value : Nat := 0
  /-- "complete payments under the agreement". (b)(5)(B) -/
  completePayments : Nat := 0
  /-- Days that are a "state or federal holiday" ((d-5)), taken to be the "legal
  holiday[s]" of Gov't Code § 311.014(b). -/
  holidays : List Day := []
  /-- The defendant "intended to return the property". (d-4)(1) -/
  intendedToReturn : Bool := false
  /-- The defendant "was unable to return the property". (d-4)(2) -/
  unableToReturn : Bool := false
  deriving DecidableEq, Repr

/-- Two readings of "rental agreement" in (b)(3)–(4). (d-2) takes rent-to-own
agreements out of "written rental agreement" only "for purposes of Subsection
(a)(3)"; (b) does not say whether they are "rental agreement[s]". -/
inductive Reading where
  | excludesRentToOwn | includesRentToOwn
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

`s3104b4A` is § 31.04(b)(4)(A); `s3104b_1` is § 31.04(b-1); `s3245c1` is § 32.45(c)(1). -/

/-! ### Counting days: Gov't Code § 311.014, through Penal Code § 1.05(b) -/

/-- "a Saturday, Sunday, or legal holiday". Gov't Code § 311.014(b) -/
def closed (hol : List Day) (d : Day) : Bool := isWeekend d || hol.contains d

/-- Gov't Code § 311.014(a)–(b): the last day of a period of `n` days after
`received` is the `n`th day after it ("the first day is excluded and the last day
is included"), "extended to include the next day that is not a Saturday, Sunday,
or legal holiday". `nominal` is that `n`th day. The search looks at `L = 3h + 3`
days, `h` the number of listed holidays: they hold at most `h` holidays and
`2⌊L/7⌋ + 2` weekend days, fewer than `L`, so it always finds an open day (an
argument, not a kernel proof). -/
def lastDay (hol : List Day) (nominal : Day) : Day :=
  nominal.rollPast (closed hol) (3 * hol.length + 2)

/-- Failed to pay or return "within `n` days after receiving notice". -/
def failedWithin (hol : List Day) (received : Day) (n : Nat) : Option Day → Bool
  | none => true
  | some d => lastDay hol (received.plus n) < d

/-- (d-5): "'business day' means a day other than Sunday or a state or federal
holiday". A Saturday is one, so this is not `isBusinessDay`. -/
def s3104d_5 (hol : List Day) (d : Day) : Bool := !isSunday d && !hol.contains d

/-- Business days after `received`, through `t` (the day of receipt excluded). -/
def businessDaysThrough (hol : List Day) (received t : Day) : Nat :=
  (List.range (daysBetween received t)).countP (fun i => s3104d_5 hol (received.plus (i + 1)))

/-- The day on which the `n`th business day after receipt falls. The search looks
`0` to `2(n + h) + 1` days ahead: in `t` days at most `h` are holidays and at most
`⌊t/7⌋ + 1` are Sundays, which leaves at least `n` business days once
`t = 2(n + h) + 1` (an argument, not a kernel proof). The fallback is the bound
itself, so the result is never before the `n`th day (`nthBusinessDay_ge`). -/
def nthBusinessDay (hol : List Day) (received : Day) (n : Nat) : Day :=
  received.plus (((List.range (2 * (n + hol.length) + 2)).find?
    (fun t => businessDaysThrough hol received (received.plus t) == n)).getD
      (2 * (n + hol.length) + 2))

/-- Failed to return "within five business days after receiving notice": the
property was not back by the end of the period. (d-5) decides which days count
toward the `n` (Saturday counts); § 311.014(b) then extends a period whose last
day is a Saturday, Sunday or legal holiday. **A choice**, but the one the
printed construction rules point to: § 1.05(b) applies § 311.014 "unless a
different construction is required by the context", and § 311.026(a) says a
general and a special provision are construed "if possible, so that effect is
given to both". Both can apply at once here, so nothing requires dropping the
extension. The reading that drops it is `failedWithinBusinessAlone`. -/
def failedWithinBusiness (hol : List Day) (received : Day) (n : Nat) : Option Day → Bool
  | none => true
  | some d => lastDay hol (nthBusinessDay hol received n) < d

/-- The reading not taken: (d-5) alone, the period ending with the `n`th business
day even if it is a Saturday. It departs from the § 1.05(b) default, and can give
a rent-to-own holder less time than an ordinary renter (`saturday_choice_matters`). -/
def failedWithinBusinessAlone (hol : List Day) (received : Day) (n : Nat) : Option Day → Bool
  | none => true
  | some d => n ≤ businessDaysThrough hol received (d.minus 1)

/-! ### Notice: (b-1), (c) -/

/-- (b-1), for (a)(4): written; sent by certified or registered mail, commercial
delivery, "e-mail" or "text message"; to a contact shown on the records. Whether
the contact suits the method ("as appropriate", (b-1)(3)) is not checked. -/
def s3104b_1 (n : Notice) : Bool :=
  n.written
    && (n.method == .certifiedMail || n.method == .commercialDelivery
        || n.method == .email || n.method == .textMessage)
    && n.shownOnRecords

/-- (c), for (b)(2), (b)(4) and (b)(5): written; sent by certified or registered
mail or commercial delivery; "using the actor's mailing address shown on" the records. -/
def s3104c (n : Notice) : Bool :=
  n.written && (n.method == .certifiedMail || n.method == .commercialDelivery)
    && n.contact == .mailingAddress && n.shownOnRecords

/-- A "notice demanding payment" that meets (c) was given. (b)(2) -/
def cPaymentNotice (f : Facts) : Bool := match f.notice with
  | some n => s3104c n && n.demandsPayment
  | none => false

/-- A "notice demanding return" that meets (c) was given. (b)(4), (b)(5)(A) -/
def cReturnNotice (f : Facts) : Bool := match f.notice with
  | some n => s3104c n && n.demandsReturn
  | none => false

/-- A "notice demanding payment" in any form was given. (b)(3) -/
def anyPaymentNotice (f : Facts) : Bool := match f.notice with
  | some n => n.demandsPayment
  | none => false

/-! ### The presumptions: (b)(1)–(5) -/

/-- Is the holding a "rental agreement" for (b)(3)–(4), under reading `r`? -/
def rentalAgreement (r : Reading) : Holding → Bool
  | .rental => true
  | .rentToOwn => r == .includesRentToOwn
  | .none => false

/-- (b)(1): "absconded without paying ... or expressly refused to pay ... in
circumstances where payment is ordinarily made immediately upon rendering of the
service, as in hotels, ... restaurants". **A choice:** the circumstances clause is
read as qualifying both alternatives, not only "expressly refused" (the last
antecedent); the list of hotels and restaurants describes the setting of the
whole paragraph. The other reading is `s3104b1LastAntecedent`; `b1_reading_matters`
shows they differ. -/
def s3104b1 (f : Facts) : Bool := (f.absconded || f.expresslyRefused) && f.payOnRendering

/-- The reading not taken: the circumstances clause qualifies only "expressly refused". -/
def s3104b1LastAntecedent (f : Facts) : Bool :=
  f.absconded || (f.expresslyRefused && f.payOnRendering)

/-- (b)(2): "failed to make payment under a service agreement within 10 days after
receiving notice demanding payment"; notice must meet (c). -/
def s3104b2 (f : Facts) : Bool :=
  f.serviceAgreement && cPaymentNotice f && failedWithin f.holidays f.received 10 f.paidOn

/-- (b)(3): "returns property held under a rental agreement after the expiration
of the rental agreement and fails to pay the applicable rental charge ... within 10
days after the date on which the actor received notice demanding payment". (c) does
not list (b)(3), so no form of notice is required here; it must still demand payment. -/
def s3104b3 (r : Reading) (f : Facts) : Bool :=
  rentalAgreement r f.holding && f.returnedOn.isSome && f.returnedAfterExpiration
    && anyPaymentNotice f && failedWithin f.holidays f.received 10 f.paidOn

/-- (b)(4)(A): "valued at less than $2,500". -/
def s3104b4A (v : Nat) : Bool := v < 2_500_00
/-- (b)(4)(B): "$2,500 or more but less than $10,000". -/
def s3104b4B (v : Nat) : Bool := 2_500_00 ≤ v && v < 10_000_00
/-- (b)(4)(C): "$10,000 or more". -/
def s3104b4C (v : Nat) : Bool := 10_000_00 ≤ v

/-- (b)(4)(A)–(C): "five days", "three days", "two days" after receiving notice demanding return. -/
def b4Days (v : Nat) : Nat :=
  if s3104b4A v then 5 else if s3104b4B v then 3 else 2

/-- (b)(4): "failed to return the property held under a rental agreement" within
the days (A)–(C) give after "receiving notice demanding return"; notice must meet (c). -/
def s3104b4 (r : Reading) (f : Facts) : Bool :=
  rentalAgreement r f.holding && cReturnNotice f
    && failedWithin f.holidays f.received (b4Days f.value) f.returnedOn

/-- (b)(5)(A): failed to return property held under a (d-2)(1)–(3) agreement
"within five business days after receiving notice demanding return"; notice must meet (c). -/
def s3104b5A (f : Facts) : Bool :=
  f.holding == .rentToOwn && cReturnNotice f
    && failedWithinBusiness f.holidays f.received 5 f.returnedOn

/-- (b)(5)(B): "has made fewer than three complete payments under the agreement". -/
def s3104b5B (f : Facts) : Bool := f.completePayments < 3

/-- (b)(5): (A) "and" (B). -/
def s3104b5 (f : Facts) : Bool := s3104b5A f && s3104b5B f

/-- (b): "intent to avoid payment is presumed if any of the following occurs". -/
def presumed (r : Reading) (f : Facts) : Bool :=
  s3104b1 f || s3104b2 f || s3104b3 r f || s3104b4 r f || s3104b5 f

/-- (d-4): a presumption "involving a defendant's failure to return property held
under an agreement described by Subsections (d-2)(1)-(3) may be refuted" by
showing the defendant "intended to return" and "was unable to return" it. -/
def s3104d_4 (f : Facts) : Bool :=
  f.holding == .rentToOwn && f.intendedToReturn && f.unableToReturn

/-- (b) after (d-4): the failure-to-return presumptions fall if refuted. **A
choice:** the showing is taken to refute; the text says only that the presumption
"may be refuted", which leaves the weight to the fact finder. -/
def presumptionStands (r : Reading) (f : Facts) : Bool :=
  s3104b1 f || s3104b2 f || s3104b3 r f || ((s3104b4 r f || s3104b5 f) && !s3104d_4 f)

/-! ### Receipt of notice: (d) -/

/-- The presumptions whose notice (d) dates. -/
inductive Presumed where
  | a4 | b2 | b4A | b4B | b4C | b5
  deriving DecidableEq, Repr

/-- (d): notice under (b-1) or (c) "is presumed ... received not later than two
days after the notice was sent", except that for "(b)(4)(A) and (B) and (b)(5)",
notice under (c) is presumed received "not later than five days after". (b)(4)(C)
is not in the exception. -/
def s3104d : Presumed → Nat
  | .b4A | .b4B | .b5 => 5
  | .a4 | .b2 | .b4C => 2

/-- Which tier of (b)(4) a value falls in. -/
def b4Tier (v : Nat) : Presumed :=
  if s3104b4A v then .b4A else if s3104b4B v then .b4B else .b4C

/-- Days from sending a (c) notice to the end of the (b)(4) period, before any
§ 311.014(b) extension: (d)'s receipt days plus (b)(4)'s return days. -/
def b4FromSending (v : Nat) : Nat := s3104d (b4Tier v) + b4Days v

/-! ### Grading: § 31.04(e) -/

def s3104e1 (v : Nat) : Bool := v < 100_00
def s3104e2 (v : Nat) : Bool := 100_00 ≤ v && v < 750_00
def s3104e3 (v : Nat) : Bool := 750_00 ≤ v && v < 2_500_00
def s3104e4 (v : Nat) : Bool := 2_500_00 ≤ v && v < 30_000_00
def s3104e5 (v : Nat) : Bool := 30_000_00 ≤ v && v < 150_000_00
def s3104e6 (v : Nat) : Bool := 150_000_00 ≤ v && v < 300_000_00
def s3104e7 (v : Nat) : Bool := 300_000_00 ≤ v

/-- § 31.04(e)(1)–(7): "the value of the service stolen" is in the band for `g`. -/
def appliesE (v : Nat) : Grade → Bool
  | .classC => s3104e1 v | .classB => s3104e2 v | .classA => s3104e3 v
  | .stateJail => s3104e4 v | .third => s3104e5 v | .second => s3104e6 v
  | .first => s3104e7 v | .capital => false

/-! ### Grading: § 32.45(c)–(d) -/

def s3245c1 (v : Nat) : Bool := v < 100_00
def s3245c2 (v : Nat) : Bool := 100_00 ≤ v && v < 750_00
def s3245c3 (v : Nat) : Bool := 750_00 ≤ v && v < 2_500_00
def s3245c4 (v : Nat) : Bool := 2_500_00 ≤ v && v < 30_000_00
def s3245c5 (v : Nat) : Bool := 30_000_00 ≤ v && v < 150_000_00
def s3245c6 (v : Nat) : Bool := 150_000_00 ≤ v && v < 300_000_00
def s3245c7 (v : Nat) : Bool := 300_000_00 ≤ v

/-- § 32.45(c)(1)–(7): "the value of the property misapplied" is in the band for `g`. -/
def appliesC (v : Nat) : Grade → Bool
  | .classC => s3245c1 v | .classB => s3245c2 v | .classA => s3245c3 v
  | .stateJail => s3245c4 v | .third => s3245c5 v | .second => s3245c6 v
  | .first => s3245c7 v | .capital => false

/-- The facts § 32.45(c)–(d) asks about. -/
structure Misapplication where
  /-- "the value of the property misapplied", in cents (§ 32.02). (c) -/
  value : Nat
  /-- Age of the individual the offense was "committed against"; `none` if not an individual. (d) -/
  victimAge : Option Nat := none
  deriving DecidableEq, Repr

/-- § 22.04(c)(2): "'Elderly individual' means a person 65 years of age or older". -/
def elderly : Option Nat → Bool
  | some a => 65 ≤ a
  | none => false

/-- § 32.45(c): the grade from value. -/
def gradeC (v : Nat) : Grade :=
  if s3245c1 v then .classC else if s3245c2 v then .classB else if s3245c3 v then .classA
  else if s3245c4 v then .stateJail else if s3245c5 v then .third
  else if s3245c6 v then .second else .first

/-- § 32.45(d): "An offense described ... by Subsections (c)(1)-(6) is increased to
the next higher category of offense if ... committed against an elderly individual". -/
def s3245d (m : Misapplication) : Bool :=
  elderly m.victimAge && !s3245c7 m.value

/-- The grade for punishment. -/
def punishedAs (m : Misapplication) : Grade :=
  if s3245d m then Grade.next (gradeC m.value) else gradeC m.value

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "31.04"), (.PE, "32.45"), (.PE, "22.04"), (.PE, "31.03"), (.PE, "31.08"),
   (.PE, "32.02"), (.PE, "31.06"), (.PE, "31.09"), (.PE, "1.05"), (.GV, "311.014"),
   (.GV, "311.021"), (.GV, "311.026")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The bands match theft -/

/-- § 31.04(e) leaves no gap and no overlap, and its bands are exactly the
§ 31.03(e)(1)–(7) value bands of theft. -/
theorem service_bands_are_theft_bands (v : Nat) (g : Grade) :
    appliesE v g = true ↔ g = Theft.band v := by
  unfold Theft.band
  repeat' split
  all_goals cases g <;>
    simp [appliesE, s3104e1, s3104e2, s3104e3, s3104e4, s3104e5, s3104e6, s3104e7] <;> omega

/-- § 32.45(c) likewise: one band for every value, and it is theft's. -/
theorem misapplication_bands_are_theft_bands (v : Nat) (g : Grade) :
    appliesC v g = true ↔ g = Theft.band v := by
  unfold Theft.band
  repeat' split
  all_goals cases g <;>
    simp [appliesC, s3245c1, s3245c2, s3245c3, s3245c4, s3245c5, s3245c6, s3245c7] <;> omega

/-- So the § 32.45(c) grade is the theft grade for the same value. -/
theorem gradeC_eq_theft_band (v : Nat) : gradeC v = Theft.band v := by
  simp only [gradeC, Theft.band, s3245c1, s3245c2, s3245c3, s3245c4, s3245c5, s3245c6,
    decide_eq_true_eq, Bool.and_eq_true]
  repeat' split
  all_goals first | rfl | omega

/-! ### § 32.45(d): the elderly increase -/

/-- Below first degree, an offense against an elderly individual is exactly one grade higher. -/
theorem elderly_one_step (m : Misapplication) (h : elderly m.victimAge = true)
    (hv : m.value < 300_000_00) :
    (punishedAs m).rank = (gradeC m.value).rank + 1 := by
  have hd : s3245d m = true := by simp [s3245d, h, s3245c7]; omega
  simp only [punishedAs, hd, ↓reduceIte, gradeC_eq_theft_band]
  unfold Theft.band
  repeat' split
  all_goals first | rfl | omega

/-- (d) reaches only "Subsections (c)(1)-(6)": at $300,000 or more the increase is
not available at all, and the grade is the (c)(7) first degree whatever the victim's
age. (That nothing passes first degree is not shown here as a consequence of the
guard: `Grade.next` already maps first degree to itself.) -/
theorem c7_not_increased (m : Misapplication) (hv : 300_000_00 ≤ m.value) :
    s3245d m = false ∧ punishedAs m = gradeC m.value ∧ gradeC m.value = .first := by
  have hd : s3245d m = false := by simp [s3245d, s3245c7, hv]
  refine ⟨hd, by simp [punishedAs, hd], ?_⟩
  simp only [gradeC, s3245c1, s3245c2, s3245c3, s3245c4, s3245c5, s3245c6,
    decide_eq_true_eq, Bool.and_eq_true]
  repeat' split
  all_goals first | rfl | omega

/-- An elderly victim's second degree case meets first degree, the top band, without passing it. -/
theorem elderly_second_becomes_first :
    punishedAs { value := 299_999_99, victimAge := some 65 } = .first ∧
    punishedAs { value := 300_000_00, victimAge := some 65 } = .first ∧
    punishedAs { value := 299_999_99, victimAge := some 64 } = .second := by
  simp [punishedAs, s3245d, elderly, s3245c7, gradeC, s3245c1, s3245c2, s3245c3,
    s3245c4, s3245c5, s3245c6, Grade.next]

/-- § 31.04 has no counterpart to § 32.45(d): for the same value, misapplication
against an elderly individual is graded one step above theft of service. -/
theorem elderly_misapplication_above_service (v : Nat) (age : Nat) (ha : 65 ≤ age)
    (hv : v < 300_000_00) (g : Grade) (hg : appliesE v g = true) :
    (punishedAs { value := v, victimAge := some age }).rank = g.rank + 1 := by
  rw [(service_bands_are_theft_bands v g).mp hg, ← gradeC_eq_theft_band]
  exact elderly_one_step { value := v, victimAge := some age } (by simp [elderly]; omega) hv

/-! ### § 31.04(b)(4): the days shrink as value rises -/

/-- (b)(4)(A)–(C) leave no gap and do not overlap: every value is in exactly one. -/
theorem b4_tiers_partition (v : Nat) :
    (s3104b4A v || s3104b4B v || s3104b4C v) = true ∧
    !(s3104b4A v && s3104b4B v) = true ∧ !(s3104b4A v && s3104b4C v) = true ∧
    !(s3104b4B v && s3104b4C v) = true := by
  simp only [s3104b4A, s3104b4B, s3104b4C]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> (simp; try omega)

/-- More valuable property, fewer days to return it. -/
theorem b4Days_antitone (v w : Nat) (h : v ≤ w) : b4Days w ≤ b4Days v := by
  simp only [b4Days, s3104b4A, s3104b4B, decide_eq_true_eq, Bool.and_eq_true]
  repeat' split
  all_goals omega

/-- Counted from sending, with (d)'s receipt presumption added, the order holds:
10 days under (A), 8 under (B), 4 under (C). (C)'s two-day receipt makes the
step from (B) to (C) the largest. -/
theorem b4FromSending_antitone (v w : Nat) (h : v ≤ w) : b4FromSending w ≤ b4FromSending v := by
  simp only [b4FromSending, b4Tier, b4Days, s3104b4A, s3104b4B, decide_eq_true_eq,
    Bool.and_eq_true]
  repeat' split
  all_goals simp only [s3104d]; omega

example : b4FromSending 1_000_00 = 10 ∧ b4FromSending 5_000_00 = 8 ∧ b4FromSending 20_000_00 = 4 := by
  simp [b4FromSending, b4Tier, b4Days, s3104b4A, s3104b4B, s3104d]

/-! ### Notice -/

/-- Every notice that meets (c) meets (b-1). -/
theorem c_within_b_1 (n : Notice) (h : s3104c n = true) : s3104b_1 n = true := by
  simp [s3104c, s3104b_1] at *
  obtain ⟨⟨⟨hw, hm⟩, _⟩, hs⟩ := h
  rcases hm with hm | hm <;> simp [hw, hm, hs]

/-- ... but not the reverse: an e-mail demanding payment can satisfy (b-1) for
the (a)(4) offense and still cannot raise the (b)(2) presumption, which (c) ties to mail. -/
theorem email_meets_b_1_not_c :
    s3104b_1 { method := .email, contact := .emailAddress } = true ∧
    s3104c { method := .email, contact := .emailAddress } = false := by decide

/-- A demand for payment is not a "notice demanding return". A (c)-compliant bill
for past-due rent, sent while the renter still holds $1,000 of property, raises no
(b)(4) presumption; the same letter also demanding return does. -/
theorem payment_demand_is_not_return_demand :
    s3104b4 .excludesRentToOwn
      { holding := .rental, notice := some { demandsPayment := true }, value := 1_000_00 } = false ∧
    s3104b4 .excludesRentToOwn
      { holding := .rental, notice := some { demandsPayment := true, demandsReturn := true },
        value := 1_000_00 } = true := by decide

/-- ... and a demand for return alone does not start (b)(2)'s ten days. -/
example : s3104b2 { serviceAgreement := true, notice := some { demandsReturn := true } } = false ∧
    s3104b2 { serviceAgreement := true, notice := some { demandsPayment := true } } = true := by
  decide

/-! ### Counting days -/

/-- § 311.014(b) never shortens a period. -/
theorem lastDay_ge (hol : List Day) (d : Day) : d ≤ lastDay hol d := Day.le_rollPast _ _ _

/-- A run of holidays the search must step over: notice received on Sunday, 1 March
2026, holidays on 2–6 and 9–13 March. A one-day period ends on Monday, 16 March. -/
example : lastDay [date 2026 3 2, date 2026 3 3, date 2026 3 4, date 2026 3 5, date 2026 3 6,
    date 2026 3 9, date 2026 3 10, date 2026 3 11, date 2026 3 12, date 2026 3 13]
    ((date 2026 3 1).plus 1) = date 2026 3 16 := by
  decide

/-- There are never more business days than days. -/
theorem businessDaysThrough_le (hol : List Day) (received t : Day) :
    businessDaysThrough hol received t ≤ daysBetween received t := by
  unfold businessDaysThrough
  exact Nat.le_trans List.countP_le_length (by simp)

/-- The `n`th business day is never before the `n`th day. -/
theorem nthBusinessDay_ge (hol : List Day) (received : Day) (n : Nat) :
    received.plus n ≤ nthBusinessDay hol received n := by
  refine Nat.add_le_add_left ?_ received.n
  cases hf : List.find? (fun t => businessDaysThrough hol received (received.plus t) == n)
      (List.range (2 * (n + hol.length) + 2)) with
  | none => simp; omega
  | some t =>
    have := List.find?_some hf
    have hb := businessDaysThrough_le hol received (received.plus t)
    simp only [beq_iff_eq] at this
    simp only [daysBetween, Day.plus] at *
    simp; omega

/-- Five business days, extended under § 311.014(b), are more than five raw days:
whenever (b)(5)(A) finds a failure to return, the property was out past the fifth day.
(This compares with five unextended days, not with (b)(4)(A)'s extended period.) -/
theorem business_period_exceeds_five_raw_days (hol : List Day) (received d : Day)
    (h : failedWithinBusiness hol received 5 (some d) = true) : received.plus 5 < d :=
  Nat.lt_of_le_of_lt
    (Nat.le_trans (nthBusinessDay_ge hol received 5) (lastDay_ge hol _)) (of_decide_eq_true h)

/-- **Whether § 311.014(b) moves a Saturday fifth business day matters.** Notice
received on Monday, 2 March 2026, no holidays: the fifth business day is Saturday,
7 March. Returned on Monday, 9 March: in time with the extension (this file's
reading), late without it. And without it a rent-to-own holder can have less time
than an ordinary renter: returned on Sunday, 8 March, late under (d-5) alone, but
in time under (b)(4)(A)'s five calendar days, which § 311.014(b) carries to Monday.
Not two answers: § 1.05(b) and § 311.026(a) resolve the point toward the extension. -/
theorem saturday_choice_matters :
    nthBusinessDay [] (date 2026 3 2) 5 = date 2026 3 7 ∧ isSaturday (date 2026 3 7) = true ∧
    failedWithinBusiness [] (date 2026 3 2) 5 (some (date 2026 3 9)) = false ∧
    failedWithinBusinessAlone [] (date 2026 3 2) 5 (some (date 2026 3 9)) = true ∧
    failedWithinBusinessAlone [] (date 2026 3 2) 5 (some (date 2026 3 8)) = true ∧
    failedWithin [] (date 2026 3 2) 5 (some (date 2026 3 8)) = false ∧
    failedWithinBusiness [] (date 2026 3 2) 5 (some (date 2026 3 8)) = false := by
  decide

/-- § 311.014(b) applies to (b)(4)'s calendar days: five days from a Monday end on
Saturday and run to Monday, so a return on Sunday is in time. -/
example : failedWithin [] (date 2026 3 2) 5 (some (date 2026 3 8)) = false ∧
    failedWithin [] (date 2026 3 2) 5 (some (date 2026 3 10)) = true := by decide

/-! ### Rent-to-own -/

/-- **Whether a rent-to-own agreement is a "rental agreement" changes the answer.**
A $1,000 rent-to-own television, notice under (c), never returned, after ten
complete payments: (b)(5) does not apply ((B) needs fewer than three payments), but
(b)(4)(A) does if the agreement counts as a "rental agreement". The text is silent.
`presumed` is called with `.excludesRentToOwn` in the worked cases below: **a
choice**, guided by Gov't Code § 311.021(2) ("the entire statute is intended to be
effective") and § 311.026(a): on the other reading (b)(4) also reaches rent-to-own
holders with three or more payments, whom (b)(5)(B) leaves out, and gives them two
or three days instead of five business days when the property is worth $2,500 or more.
Pointing the other way, (d-4) speaks of "a presumption established under
Subsection (b)" (not "(b)(5)") "involving ... failure to return property held under
an agreement described by Subsections (d-2)(1)-(3)", which suggests that more than
one paragraph of (b) can reach such property. -/
theorem rentToOwn_reading_matters :
    ∃ f : Facts, presumed .includesRentToOwn f = true ∧ presumed .excludesRentToOwn f = false :=
  ⟨{ holding := .rentToOwn, notice := some { demandsReturn := true }, value := 1_000_00,
     completePayments := 10 }, by decide⟩

/-- **(b)(1)'s reading matters.** Someone who absconded without paying for a
service ordinarily paid for later: no presumption on this file's reading, a
presumption if the circumstances clause qualifies only "expressly refused". -/
theorem b1_reading_matters :
    s3104b1 { absconded := true, payOnRendering := false } = false ∧
    s3104b1LastAntecedent { absconded := true, payOnRendering := false } = true := by decide

/-- (d-4) is narrower than the presumptions it qualifies: it never touches an
ordinary rental, whatever the defendant intended. -/
theorem d_4_spares_ordinary_rentals (r : Reading) (f : Facts) (h : f.holding = .rental) :
    presumptionStands r f = presumed r f := by
  have hne : (Holding.rental == Holding.rentToOwn) = false := by decide
  simp [presumptionStands, presumed, s3104d_4, h, s3104b5, s3104b5A, hne]

/-- (d-4) can defeat (b)(5): intent to return plus inability, shown, removes it. -/
example : presumed .excludesRentToOwn
      { holding := .rentToOwn, notice := some { demandsReturn := true }, completePayments := 1 } = true ∧
    presumptionStands .excludesRentToOwn
      { holding := .rentToOwn, notice := some { demandsReturn := true }, completePayments := 1,
        intendedToReturn := true, unableToReturn := true } = false := by decide

/-! ### Worked cases -/

-- A hotel guest who leaves without paying: (b)(1).
example : presumed .excludesRentToOwn { absconded := true, payOnRendering := true } = true := by decide
-- A $15,000 rented excavator, (c) notice, never returned: (b)(4)(C).
example : presumed .excludesRentToOwn
    { holding := .rental, notice := some { demandsReturn := true }, value := 15_000_00 } = true := by
  decide
-- The same excavator returned on the second day after receipt: in time, no presumption.
example : presumed .excludesRentToOwn
    { holding := .rental, notice := some { demandsReturn := true }, value := 15_000_00,
      received := date 2026 3 2, returnedOn := some (date 2026 3 4) } = false := by
  decide
-- An unpaid service bill, but the demand went by text message: no (b)(2) presumption.
example : presumed .excludesRentToOwn
    { serviceAgreement := true,
      notice := some { method := .textMessage, contact := .phoneNumber, demandsPayment := true } }
      = false := by decide
-- A late-returned rental car, the charge unpaid 11 days after an e-mailed demand for
-- payment: (b)(3), which asks no particular form of notice.
example : presumed .excludesRentToOwn
    { holding := .rental, returnedOn := some (date 2026 3 2), returnedAfterExpiration := true,
      notice := some { method := .email, contact := .emailAddress, demandsPayment := true },
      received := date 2026 3 2, paidOn := some (date 2026 3 13) } = true := by decide
-- Misapplication of $40,000 by a trustee: third degree; against a 70-year-old, second.
example : punishedAs { value := 40_000_00 } = .third ∧
    punishedAs { value := 40_000_00, victimAge := some 70 } = .second := by
  simp [punishedAs, s3245d, elderly, s3245c7, gradeC, s3245c1, s3245c2, s3245c3,
    s3245c4, s3245c5, Grade.next]

namespace CaseLaw

/-- `rentalAgreement`, `s3104b3`, `s3104b4` and the worked cases (`rentToOwn_reading_matters`). -/
def rentToOwnIsRentalAgreement : OpenQuestion where
  sections := [(.PE, "31.04"), (.GV, "311.021"), (.GV, "311.026")]
  question := "Is property held under a rent-to-own agreement described by § 31.04(d-2)(1)-(3) \
    held under a \"rental agreement\" for the presumptions of § 31.04(b)(3) and (b)(4), or does \
    (b)(5) alone reach it?"
  assumed := "No: (b)(5) alone reaches it (`Reading.excludesRentToOwn` in the worked cases); \
    `Reading.includesRentToOwn` is kept as the other reading."

/-- `s3104b1` against `s3104b1LastAntecedent` (`b1_reading_matters`). -/
def b1CircumstancesClause : OpenQuestion where
  sections := [(.PE, "31.04")]
  question := "In § 31.04(b)(1), does \"in circumstances where payment is ordinarily made \
    immediately upon rendering of the service\" qualify \"absconded without paying\" as well as \
    \"expressly refused to pay\"?"
  assumed := "Yes, it qualifies both (`s3104b1`), not only the last antecedent \
    (`s3104b1LastAntecedent`)."

/-- `failedWithinBusiness`, `s3104b5A` (`saturday_choice_matters`). -/
def businessDayPeriodExtended : OpenQuestion where
  sections := [(.PE, "31.04"), (.PE, "1.05"), (.GV, "311.014"), (.GV, "311.026")]
  question := "When the fifth business day under § 31.04(b)(5)(A) and (d-5) falls on a Saturday \
    (which (d-5) counts as a business day), does Gov't Code § 311.014(b), applied by Penal Code \
    § 1.05(b), extend the period to the next day that is not a Saturday, Sunday or legal holiday?"
  assumed := "Yes: (d-5) picks the days counted and § 311.014(b) then extends the period \
    (`failedWithinBusiness`), not (d-5) alone (`failedWithinBusinessAlone`)."

/-- `presumptionStands`, `s3104d_4`. -/
def d4ShowingRefutes : OpenQuestion where
  sections := [(.PE, "31.04")]
  question := "Under § 31.04(d-4), does a showing that the defendant intended to return the \
    property and was unable to return it defeat the failure-to-return presumption as a matter of \
    law, or does it only permit the fact finder to treat the presumption as refuted?"
  assumed := "The showing defeats the (b)(4) and (b)(5) presumptions for rent-to-own property \
    (`presumptionStands`)."

/-- `anyPaymentNotice`, `s3104b3`. -/
def b3NoticeForm : OpenQuestion where
  sections := [(.PE, "31.04")]
  question := "Because § 31.04(c) lists (b)(2), (b)(4) and (b)(5) but not (b)(3), may the \
    \"notice demanding payment\" of (b)(3) be given in any form (for example by e-mail)?"
  assumed := "Yes: any notice that demands payment will do (`anyPaymentNotice` in `s3104b3`)."

/-- `s3104d_5`, `closed`: both read the one `Facts.holidays` list. -/
def d5HolidaysAreLegalHolidays : OpenQuestion where
  sections := [(.PE, "31.04"), (.GV, "311.014")]
  question := "Are the \"state or federal holiday[s]\" excluded from business days by \
    § 31.04(d-5) the same days as the \"legal holiday[s]\" of Gov't Code § 311.014(b)?"
  assumed := "Yes: one list of holiday days serves both (`s3104d_5` and `closed`)."

theorem rentToOwnIsRentalAgreement_settled : Settled rentToOwnIsRentalAgreement := sorry
theorem b1CircumstancesClause_settled : Settled b1CircumstancesClause := sorry
theorem businessDayPeriodExtended_settled : Settled businessDayPeriodExtended := sorry
theorem d4ShowingRefutes_settled : Settled d4ShowingRefutes := sorry

def b3NoticeForm_statute : StatuteAnswer b3NoticeForm where
  citation := "Tex. Penal Code § 31.04(b)(3), (c)"
  code := .PE
  sect := "31.04"
  words := "For purposes of Subsections (b)(2), (b)(4), and (b)(5), notice must be:"
  holding := "Subsection (c) prescribes a form of notice only for (b)(2), (b)(4) and (b)(5), and (b-1) \
    only for Subsection (a)(4). Nothing prescribes a form for the (b)(3) 'notice demanding \
    payment', so any demand for payment the actor received, e-mail included, can support that \
    presumption. A charge under (a)(4) must still prove a notice in the form of (b-1) for that \
    element."
  changed := false

theorem d5HolidaysAreLegalHolidays_settled : Settled d5HolidaysAreLegalHolidays := sorry

end CaseLaw

end TxLaw.Rules.PE.TheftOfServiceAndMisapplication
