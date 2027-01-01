import TxLaw.Rules.Core

/-!
# Property Code § 51.002: sale under a deed of trust

From the official text, current through 2025 (last amended 2023).

**Modelled.** The sale day and hours ((a), (a-1), (c)), the notice of sale and
its 21 days ((b), (g)), the 20 days to cure on a residence ((d)), and when
service by certified mail is complete ((e)).

**Not modelled.** § 51.0021 and § 51.0074, the place of sale ((a), (h)), the
late posting of (b-1), the military-service statement ((i)) and what makes a
sale void. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.PR.NonjudicialForeclosure

/-! ## The day of the sale -/

/-- The first Tuesday of a month: a Tuesday (weekday 1) in the first seven days. -/
def isFirstTuesday (d : Day) : Bool := d.weekday == 1 && d.ymd.2.2 ≤ 7

/-- January 1 or July 4. -/
def isExcludedDay (d : Day) : Bool :=
  (d.ymd.2.1 == 1 && d.ymd.2.2 == 1) || (d.ymd.2.1 == 7 && d.ymd.2.2 == 4)

/-- (a) and (a-1). When the first Tuesday is January 1 or July 4 the sale moves
to "the first Wednesday of the month", which is then the next day. -/
def lawfulSaleDay (d : Day) : Bool :=
  (isFirstTuesday d && !isExcludedDay d) ||
    (d.weekday == 2 && isFirstTuesday (d.minus 1) && isExcludedDay (d.minus 1))

/-- (a) and (c), in minutes after midnight. The sale itself, not only the noticed
time, is to be held between 10 a.m. and 4 p.m. (a), and it begins at the noticed
time or within three hours after (c). (c) makes no exception to (a), so a sale
does not begin after 4 p.m. When the sale ends is not read. -/
def lawfulStart (noticed begun : Nat) : Bool :=
  600 ≤ noticed && noticed ≤ 960 && noticed ≤ begun && begun ≤ noticed + 180 && begun ≤ 960

/-! ## Notice -/

/-- (b)(1)–(3) and (e): the day each step was done. Mail is served when
deposited, so `mailed` is the deposit day. -/
structure NoticeOfSale where
  posted : Day
  filed : Day
  mailed : Day
  /-- The notice states the earliest time the sale will begin. -/
  statesTime : Bool
  deriving DecidableEq, Repr

/-- (g): the day of notice counts and the day of sale does not, so 21 days
before means `given + 21 ≤ sale`. -/
def given21 (noticed sale : Day) : Bool := noticed.plus 21 ≤ sale

def noticeOfSaleGood (n : NoticeOfSale) (sale : Day) : Bool :=
  n.statesTime && given21 n.posted sale && given21 n.filed sale && given21 n.mailed sale

/-- (d): the default notice's day counts and the day notice of sale is given
does not: 20 days to cure. -/
def cureRun (defaultMailed noticeGiven : Day) : Bool := defaultMailed.plus 20 ≤ noticeGiven

/-- The first day on which any step of the notice of sale was taken. -/
def NoticeOfSale.first (n : NoticeOfSale) : Day := n.posted.earlier (n.filed.earlier n.mailed)

/-- The conditions of §51.002 this file reads. `defaultMailed` is needed only on
a residence. -/
def noticesAndDayGood (residence : Bool) (defaultMailed : Option Day) (n : NoticeOfSale)
    (sale : Day) : Bool :=
  lawfulSaleDay sale && noticeOfSaleGood n sale &&
    (!residence || defaultMailed.any (cureRun · n.first))

/-! ## Statements and proofs -/

def cites : List (Code × String) := [(.PR, "51.002")]

#guard citesExist cites

/-- **On a residence, at least 41 days run from the default notice to the
sale**, when all three steps of the notice of sale are taken. -/
theorem at_least_41_days (d : Day) (n : NoticeOfSale) (sale : Day)
    (h : noticesAndDayGood true (some d) n sale = true) : d.plus 41 ≤ sale := by
  have ⟨hn, hc⟩ : noticeOfSaleGood n sale = true ∧ cureRun d n.first = true := by
    simp [noticesAndDayGood] at h; exact ⟨h.1.2, h.2⟩
  simp [noticeOfSaleGood, given21] at hn
  have hc' : d.plus 20 ≤ n.first := of_decide_eq_true hc
  obtain ⟨⟨⟨_, h₁⟩, h₂⟩, h₃⟩ := hn
  have m : n.first.n = min n.posted.n (min n.filed.n n.mailed.n) := by
    simp only [NoticeOfSale.first, Day.earlier_n]
  have e₀ : d.n + 20 ≤ n.first.n := hc'
  have e₁ : n.posted.n + 21 ≤ sale.n := h₁
  have e₂ : n.filed.n + 21 ≤ sale.n := h₂
  have e₃ : n.mailed.n + 21 ≤ sale.n := h₃
  show d.n + 41 ≤ sale.n
  omega

/-- **Twenty days before the sale is one day short.** -/
theorem twenty_is_short (g : Day) :
    given21 g (g.plus 20) = false ∧ given21 g (g.plus 21) = true := by
  constructor <;> simp [given21, Day.le_def, Day.plus]

/-- July 4, 2028 is a first Tuesday, so that month's sale is Wednesday the 5th. -/
example : lawfulSaleDay (date 2028 7 4) = false ∧ lawfulSaleDay (date 2028 7 5) = true := by decide
/-- January 1, 2030 is a Tuesday. -/
example : lawfulSaleDay (date 2030 1 2) = true ∧ lawfulSaleDay (date 2030 1 8) = false := by decide
example : lawfulSaleDay (date 2026 1 6) = true := by decide
example : lawfulStart 600 780 = true ∧ lawfulStart 600 781 = false := by decide
/-- A sale noticed for 4 p.m. may begin then, but not a minute later, although
(c)'s three hours have not run. -/
example : lawfulStart 960 960 = true ∧ lawfulStart 960 961 = false ∧
    lawfulStart 960 1140 = false := by decide

namespace CaseLaw

/-- `lawfulStart`. -/
def lateStart : OpenQuestion where
  sections := [(.PR, "51.002")]
  question := "§ 51.002(a) requires a sale 'held between 10 a.m. and 4 p.m.' and (c) lets it \
    begin up to three hours after the noticed time. May a sale noticed near 4 p.m. begin after it?"
  assumed := "No: the sale must be held, and so must begin, between 10 a.m. and 4 p.m.; first written as \
    (a) bounding the noticed time and (c) the start."

def lateStart_statute : StatuteAnswer lateStart where
  citation := "Tex. Prop. Code § 51.002(a), (c)"
  code := .PR
  sect := "51.002"
  words := "must be a public sale at auction held between 10 a.m. and 4 p.m. of the first Tuesday of a \
    month"
  holding := "(a) requires the sale itself, not just the noticed time, to be held between 10 a.m. and 4 \
    p.m. (c) adds a second limit, that it begin at the noticed time or not later than three \
    hours after; it grants no exception to (a). Both can be obeyed, so a sale may not begin \
    after 4 p.m."
  changed := true

end CaseLaw

end TxLaw.Rules.PR.NonjudicialForeclosure
