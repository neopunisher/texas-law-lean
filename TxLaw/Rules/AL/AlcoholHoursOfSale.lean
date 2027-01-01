import TxLaw.Rules.Core

/-!
# Alcoholic Beverage Code §§ 105.01, 105.03, 105.04, 105.05: hours of sale

Written from the official text as downloaded (current through 2025):
1. **Types** – the day, the minute, the seller, the place, a few flags.
2. **The text, clause by clause** – § 105.01 (`Liquor`), § 105.03 (`Mixed`),
   § 105.05 (`Malt`), § 105.04 (`WineMalt`), each a `Bool` test of one `Sale`;
   `Liquor.permittedWithExceptions` folds the § 105.03 and § 105.04 holders into
   the "Except as provided" of § 105.01(a).
3. **Statements and proofs.**

Two answers, left open: a beer at a mixed beverage bar is a "mixed beverage"
(§ 1.04(13)) and a malt beverage, and §§ 105.03 and 105.05 give it different
late hours (`beer_at_a_mixed_beverage_bar_after_midnight`).

Choices, each marked "**A choice:**" where made, with its ground:
* § 105.01(b) closes the Monday (`b_is_what_closes_the_monday`): § 311.021(2).
* §§ 105.081 (distillery), 105.051 (distributor), 105.082 (brewer) conflict on
  their face with §§ 105.01(a), 105.05(a) (`distillery_is_not_on_the_list`,
  `distributor_and_brewer_are_not_on_any_list`): § 311.026(b), the special
  section prevails; the text shows no "manifest intent" otherwise.
* whose § 105.05 hours § 105.04 borrows (`wine_malt_105_04_does_not_say_whose`):
  no rule; the nearest parallel licence.
* the Sunday "sell" carries the other verbs (`sunday_sentence_names_only_selling`):
  no rule compels it; it avoids a sale lawful when the offer is not (§ 311.021(3)).
* where "between", "before", "after" end (`between_readings_part_at_one_two_and_noon`):
  no rule; consecutive windows meet without sharing an instant.
* § 105.03(d) adopts all of the late hours or none (`any_part_is_in_105_05_d_only`):
  the contrast with "or any part" in § 105.05(d).
* the holidays of § 105.01(a)(1): borrowed from Gov't Code § 662.003(a).

Not modelled: what kind of beverage is sold, beyond the section asked; the
other sections § 105.01(a) yields to (§§ 105.02, 105.08, 105.091); §§ 105.07 and
105.09 ("notwithstanding", 10 a.m. to noon); consumption hours (§ 105.06); the
penalty; who may hold which permit; wet and dry areas; what "the service of
food" is; whether a population figure is met. §§ 105.051, 105.081, 105.082
appear only as one-line tests for witnesses. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.AL.AlcoholHoursOfSale

/-! ## 1. Types -/

inductive Weekday where
  | sunday | monday | tuesday | wednesday | thursday | friday | saturday
  deriving DecidableEq, Repr

/-- What chapter 105 asks about a day: its weekday, and its month and day of the
month for the holidays § 105.01 names. Not Core's `Day`: no period is counted, so
these are given as facts, and no year is needed. The defaults give an ordinary
day in June. -/
structure Day where
  /-- § 105.01(a)(2), (b); §§ 105.03(b), 105.05(b) ("any day except Sunday"). -/
  weekday : Weekday
  /-- 1 to 12. § 105.01(a)(1), (b). -/
  month : Nat := 6
  /-- § 105.01(a)(1), (b). -/
  dayOfMonth : Nat := 15
  deriving DecidableEq, Repr

/-- The verbs of §§ 105.01(a) and 105.05(a). § 105.03(a) names only the first two. -/
inductive Act where
  | sell | offer | deliver
  deriving DecidableEq, Repr

/-- Who is acting, as the sections name them. -/
inductive Seller where
  /-- "a mixed beverage permittee", § 105.03(b)–(d) -/
  | mixedBeverage
  /-- "a wine and malt beverage retailer's permit", § 105.04 -/
  | wineMaltOn
  /-- "a wine and malt beverage retailer's off-premise permit", § 105.04 -/
  | wineMaltOff
  /-- "a retail dealer's on-premise license", § 105.05(b)(2), (c), (d) -/
  | retailDealerOn
  /-- "a retail dealer's off-premise license", § 105.05(b)(2) -/
  | retailDealerOff
  /-- Any other "person" (§§ 105.01(a), 105.05(a)); the flag: "authorized to
  sell for on-premise consumption" (§ 105.05(b)(1)). -/
  | other (onPremise : Bool)
  deriving DecidableEq, Repr

/-- § 105.05(b)(1) "permittees or licensees authorized to sell for on-premise
consumption", as §§ 25.01, 26.01, 28.01, 69.01, 71.01 say. -/
def Seller.onPremise : Seller → Bool
  | .mixedBeverage | .wineMaltOn | .retailDealerOn => true
  | .wineMaltOff | .retailDealerOff => false
  | .other b => b

/-- Where the premises are. §§ 105.03(c)–(d), 105.05(c)–(d). -/
structure Place where
  /-- In "an incorporated city or town" ((d)(2)), not "unincorporated areas" ((d)(1)). -/
  incorporated : Bool := true
  /-- The city has "a population of 800,000 or more ... or 500,000 or more" as (c) counts. -/
  cityLarge : Bool := false
  /-- The county meets the same test. (c) -/
  countyLarge : Bool := false
  /-- (d)(1): a commissioners court order adopts late hours from midnight to
  this many minutes after it; 0 is no order, `2 * 60` is all of them. -/
  orderUntil : Nat := 0
  /-- (d)(2): the same, by city ordinance. -/
  ordinanceUntil : Nat := 0
  deriving DecidableEq, Repr

/-- One act at one moment. -/
structure Sale where
  day : Day
  /-- Minutes after the midnight that begins `day`, 0 to 1439. **A choice:** a
  minute is an instant, so "9 p.m." is `21 * 60` exactly and the midnight that
  ends a day is minute 0 of the next. -/
  minute : Nat
  /-- §§ 105.01(a), 105.03(a), 105.05(a) -/
  act : Act := .sell
  seller : Seller
  place : Place := {}
  /-- Holds "a retailer late hours certificate". §§ 105.03(c)–(d), 105.05(c)–(d) -/
  lateHoursCertificate : Bool := false
  /-- "during the service of food to the customer". §§ 105.03(b), 105.05(b)(1) -/
  duringFoodService : Bool := false
  /-- "for off-premise consumption". § 105.05(b)(2) -/
  forOffPremise : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- "between `lo` and `hi`", in minutes. **A choice:** the first instant is in
and the last out, so Saturday's "7 a.m. and midnight" and Sunday's "midnight
and 1:00 a.m." meet without sharing an instant. -/
def between (lo hi m : Nat) : Bool := lo ≤ m && m < hi

/-- The other reading: both ends in. Windows ending at midnight read the same
either way here, as that midnight is minute 0 of the next day. -/
def betweenClosed (lo hi m : Nat) : Bool := lo ≤ m && m ≤ hi

def Day.isSunday (d : Day) : Bool := d.weekday == .sunday

/-- **A choice:** the Code does not define the holidays of § 105.01(a)(1);
these follow Gov't Code § 662.003(a)(1), (8), (9). -/
def Day.isNewYearsDay (d : Day) : Bool := d.month == 1 && d.dayOfMonth == 1

/-- "the fourth Thursday in November": the Thursday dated 22 to 28. -/
def Day.isThanksgivingDay (d : Day) : Bool :=
  d.month == 11 && d.weekday == .thursday && 22 ≤ d.dayOfMonth && d.dayOfMonth ≤ 28

def Day.isChristmasDay (d : Day) : Bool := d.month == 12 && d.dayOfMonth == 25

/-- (c) "In a city or county having a population of ...": premises in a large
county are "in a ... county" of that size even inside a small city; (d) only
grants hours and takes away none of what (c) gives. -/
def Place.describedByC (p : Place) : Bool := (p.incorporated && p.cityLarge) || p.countyLarge

/-! ### § 105.01, liquor -/
namespace Liquor

/-- (a)(1): "on New Year's Day, Thanksgiving Day, or Christmas Day" -/
def a1 (s : Sale) : Bool :=
  s.day.isNewYearsDay || s.day.isThanksgivingDay || s.day.isChristmasDay

/-- (a)(2): "on Sunday" -/
def a2 (s : Sale) : Bool := s.day.isSunday

/-- (a)(3): "before 10 a.m. or after 9 p.m. on any other day". **A choice:**
exactly 10 a.m. is not before it and exactly 9 p.m. is not after it. -/
def a3 (s : Sale) : Bool := !a1 s && !a2 s && (s.minute < 10 * 60 || 21 * 60 < s.minute)

/-- (b): "the following Monday" after a Sunday Christmas or New Year's Day:
Monday 26 December or Monday 2 January. -/
def b (s : Sale) : Bool :=
  s.day.weekday == .monday &&
    ((s.day.month == 12 && s.day.dayOfMonth == 26) || (s.day.month == 1 && s.day.dayOfMonth == 2))

/-- (a) alone. To the letter (b) adds nothing: (a) already "applies to" every
Monday, through (a)(3). -/
def prohibitedLiteral (s : Sale) : Bool := a1 s || a2 s || a3 s

/-- (a) with (b). **A choice:** (b) closes the Monday as (a)(1) closes the
holiday, the reading under which (b) has any effect (§ 311.021(2)). -/
def prohibited (s : Sale) : Bool := prohibitedLiteral s || b s

/-- § 105.01(a)–(b) alone, whoever the seller: none of the excepted sections
(105.02, 105.03, 105.04, 105.08, 105.091) is folded in here; for §§ 105.03 and
105.04 see `permittedWithExceptions`. -/
def permitted (s : Sale) : Bool := !prohibited s

end Liquor

/-! ### § 105.03, mixed beverages

(a): "No person may sell or offer for sale mixed beverages at any time not
permitted by this section." (b)–(d) permit only a mixed beverage permittee.
Each test takes the reading of "between" as `btw`, by default `between`. -/
namespace Mixed

def mb (s : Sale) : Bool := s.seller == .mixedBeverage

/-- (b): "between 7 a.m. and midnight on any day except Sunday" -/
def bWeekday (s : Sale) (btw := between) : Bool :=
  mb s && !s.day.isSunday && btw (7 * 60) (24 * 60) s.minute

/-- (b): "On Sunday he may sell mixed beverages between midnight and 1:00 a.m.
and between 10 a.m. and midnight" -/
def bSunday (s : Sale) (btw := between) : Bool :=
  mb s && s.day.isSunday && (btw 0 (1 * 60) s.minute || btw (10 * 60) (24 * 60) s.minute)

/-- (b): "an alcoholic beverage served to a customer between 10 a.m. and 12 noon
on Sunday must be provided during the service of food". True when met. -/
def bFood (s : Sale) (btw := between) : Bool :=
  !(s.day.isSunday && btw (10 * 60) (12 * 60) s.minute) || s.duringFoodService

/-- (c): in a described place a permittee "who holds a retailer late hours
certificate may also sell ... between midnight and 2 a.m. on any day" -/
def c (s : Sale) (btw := between) : Bool :=
  s.place.describedByC && mb s && s.lateHoursCertificate && btw 0 (2 * 60) s.minute

/-- (d)(1)–(2): elsewhere "the extended hours prescribed in Subsection (c) are
effective" if adopted by court order (unincorporated areas) or ordinance (in a
city). **A choice:** (d) lacks the "or any part" of § 105.05(d), so only
adopting all the hours counts. -/
def d (s : Sale) (btw := between) : Bool :=
  !s.place.describedByC && mb s && s.lateHoursCertificate && btw 0 (2 * 60) s.minute &&
    (if s.place.incorporated then 2 * 60 ≤ s.place.ordinanceUntil else 2 * 60 ≤ s.place.orderUntil)

/-- § 105.03 governs only "sell or offer for sale"; it says nothing of delivery. -/
def governs (s : Sale) : Bool := s.act != .deliver

/-- § 105.03, answering for selling and offering only (`act` is not read; see
`governs`). **A choice:** the Sunday "sell" carries "offer for sale" with it. -/
def permitted (s : Sale) (btw := between) : Bool :=
  bWeekday s btw || (bSunday s btw && bFood s btw) || c s btw || d s btw

/-- Verb by verb: the Sunday sentence of (b) permits only selling. -/
def permittedLiteral (s : Sale) : Bool :=
  bWeekday s || (s.act == .sell && bSunday s && bFood s) || c s || d s

end Mixed

/-! ### § 105.05, malt beverages

(a): "A person may sell, offer for sale, or deliver malt beverages only at a
time permitted by this section." -/
namespace Malt

/-- (b): "between 7 a.m. and midnight on any day except Sunday" -/
def bWeekday (s : Sale) : Bool := !s.day.isSunday && between (7 * 60) (24 * 60) s.minute

/-- (b): "On Sunday a person may sell malt beverages between midnight and
1:00 a.m. and between noon and midnight" -/
def bSunday (s : Sale) : Bool :=
  s.day.isSunday && (between 0 (1 * 60) s.minute || between (12 * 60) (24 * 60) s.minute)

/-- (b)(1): on-premise sellers "may sell ... between 10:00 a.m. and noon if ...
served to a customer during the service of food" -/
def b1 (s : Sale) : Bool :=
  s.day.isSunday && s.seller.onPremise && s.duringFoodService && between (10 * 60) (12 * 60) s.minute

/-- (b)(2): retail dealers on- or off-premise "may also sell malt beverages for
off-premise consumption between 10:00 a.m. and noon" -/
def b2 (s : Sale) : Bool :=
  s.day.isSunday && (s.seller == .retailDealerOn || s.seller == .retailDealerOff) &&
    s.forOffPremise && between (10 * 60) (12 * 60) s.minute

/-- (c), (d): late hours only for "a holder of a retail dealer's on-premise
license who holds a retailer late hours certificate" -/
def lateHolder (s : Sale) : Bool := s.seller == .retailDealerOn && s.lateHoursCertificate

/-- (c): in a described place, "between midnight and 2 a.m. on any day" -/
def c (s : Sale) : Bool := s.place.describedByC && lateHolder s && between 0 (2 * 60) s.minute

/-- (d)(1)–(2): elsewhere, "the extended hours ... or any part of" them, adopted
by order or ordinance. **A choice:** a part runs from midnight. -/
def d (s : Sale) : Bool :=
  !s.place.describedByC && lateHolder s &&
    between 0 (min (if s.place.incorporated then s.place.ordinanceUntil else s.place.orderUntil)
      (2 * 60)) s.minute

/-- § 105.05. **A choice:** the Sunday "sell" carries "offer for sale, or
deliver" with it. -/
def permitted (s : Sale) : Bool := bWeekday s || bSunday s || b1 s || b2 s || c s || d s

/-- Verb by verb: the Sunday sentence and (b)(1)–(2) say only "sell". -/
def permittedLiteral (s : Sale) : Bool :=
  bWeekday s || (s.act == .sell && (bSunday s || b1 s || b2 s)) || c s || d s

end Malt

/-! ### § 105.04, wine and malt beverage retailers -/
namespace WineMalt

/-- The two permits § 105.04 names. -/
def holder (s : Sale) : Bool := s.seller == .wineMaltOn || s.seller == .wineMaltOff

/-- The retail dealer whose place a § 105.04 permittee takes. -/
def standIn : Seller → Seller
  | .wineMaltOn => .retailDealerOn
  | .wineMaltOff => .retailDealerOff
  | s => s

/-- § 105.04: hours "are the same as those prescribed for the sale of malt
beverages under Section 105.05". **A choice:** § 105.05 prescribes different
hours for different holders and § 105.04 does not say whose; each permit takes
the matching licence's. No late hours: § 29.01 does not give them the certificate. -/
def permitted (s : Sale) : Bool :=
  Malt.permitted { s with seller := standIn s.seller, lateHoursCertificate := false }

end WineMalt

/-- § 105.01(a) with "Except as provided in Sections ... 105.03, 105.04".
**A choice:** each exception goes to the holder its section names, and
§ 105.03 excepts no delivery, since it governs none. -/
def Liquor.permittedWithExceptions (s : Sale) : Bool :=
  Liquor.permitted s || (Mixed.governs s && Mixed.permitted s) ||
    (WineMalt.holder s && WineMalt.permitted s)

/-- § 105.051: a distributor may act "24 hours a day Monday through Saturday and
between midnight and 1 a.m. and between noon and midnight on Sunday". -/
def distributor105_051 (s : Sale) : Bool :=
  !s.day.isSunday || between 0 (1 * 60) s.minute || between (12 * 60) (24 * 60) s.minute

/-- § 105.082: a brewer may sell "between 8 a.m. and midnight on any day except
Sunday" and "between 10 a.m. and midnight on Sunday". -/
def brewer105_082 (s : Sale) : Bool :=
  between (if s.day.isSunday then 10 * 60 else 8 * 60) (24 * 60) s.minute

/-- § 105.081(a): a distillery may sell distilled spirits for on-premises
consumption "during the same hours mixed beverages may be sold ... under
Section 105.03(b)". -/
def distillery105_081 (s : Sale) : Bool :=
  Mixed.bWeekday { s with seller := .mixedBeverage } ||
    (Mixed.bSunday { s with seller := .mixedBeverage } && Mixed.bFood s)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.AL, "105.01"), (.AL, "105.02"), (.AL, "105.03"), (.AL, "105.04"), (.AL, "105.05"),
   (.AL, "105.051"), (.AL, "105.06"), (.AL, "105.07"), (.AL, "105.08"), (.AL, "105.081"),
   (.AL, "105.082"), (.AL, "105.09"), (.AL, "105.091"), (.AL, "1.04"), (.AL, "25.01"),
   (.AL, "26.01"), (.AL, "28.01"), (.AL, "29.01"), (.AL, "29.02"), (.AL, "69.01"),
   (.AL, "71.01"), (.GV, "662.003"), (.GV, "311.021"), (.GV, "311.026")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- Whenever § 105.01 lets liquor be sold, § 105.05 lets anyone sell malt
beverages: the liquor hours lie inside the weekday malt beverage hours. -/
theorem liquor_hours_inside_malt_hours (s : Sale) (h : Liquor.permitted s = true) :
    Malt.bWeekday s = true := by
  simp only [Liquor.permitted, Liquor.prohibited, Liquor.prohibitedLiteral, Liquor.a3,
    Liquor.a2] at h
  simp only [Malt.bWeekday, between]
  cases ha : Liquor.a1 s <;> cases hs : s.day.isSunday <;> simp_all <;> omega

/-- The exceptions of § 105.01(a) reach only the holders they name: for anyone
else (a package store, say) the folded-in test is § 105.01 alone. -/
theorem exceptions_reach_only_their_holders (s : Sale) (o : Bool) (h : s.seller = .other o) :
    Liquor.permittedWithExceptions s = Liquor.permitted s := by
  have hm : (s.seller == .mixedBeverage) = false := by rw [h]; cases o <;> rfl
  have hw : (s.seller == .wineMaltOn || s.seller == .wineMaltOff) = false := by
    rw [h]; cases o <;> rfl
  simp [Liquor.permittedWithExceptions, Mixed.permitted, Mixed.bWeekday, Mixed.bSunday, Mixed.c,
    Mixed.d, Mixed.mb, WineMalt.holder, hm, hw]

/-- And they matter: at 3 p.m. on a Sunday § 105.01(a)(2) alone closes every
seller, and a mixed beverage permittee may still sell under § 105.03. -/
theorem sunday_afternoon_105_03_excepts :
    ∃ s : Sale, Liquor.permitted s = false ∧ Liquor.permittedWithExceptions s = true :=
  ⟨{ day := { weekday := .sunday }, minute := 15 * 60, seller := .mixedBeverage }, by decide⟩

/-- **A choice (§ 311.026).** On its face § 105.01(a) forbids what § 105.081(a)
allows: at 10 p.m. on a Friday a distillery may sell distilled spirits, which are
liquor (§ 1.04(3), (5)), and § 105.081 is not in (a)'s list. § 311.026(b) makes
the special section prevail unless the general one is later and "the manifest
intent is that the general provision prevail"; the text shows no such intent,
so § 105.081 is read as an exception. The witness is the facial conflict. -/
theorem distillery_is_not_on_the_list :
    ∃ s : Sale, distillery105_081 s = true ∧ Liquor.permitted s = false :=
  ⟨{ day := { weekday := .friday }, minute := 22 * 60, seller := .other true }, by decide⟩

/-- **A choice (§ 311.026).** § 105.05(a) lists no exceptions. On its face it
forbids a distributor's delivery at 3 a.m. on a Tuesday (§ 105.051 allows it)
and a brewer's sale to go at 10:30 a.m. on a Sunday (§ 105.082(2) allows it).
§ 311.026(a)–(b) gives the special sections effect as exceptions; the text
shows no manifest intent otherwise. -/
theorem distributor_and_brewer_are_not_on_any_list :
    (∃ s : Sale, distributor105_051 s = true ∧ Malt.permitted s = false) ∧
    (∃ s : Sale, brewer105_082 s = true ∧ Malt.permitted s = false) :=
  ⟨⟨{ day := { weekday := .tuesday }, minute := 3 * 60, act := .deliver, seller := .other false },
    by decide⟩,
   ⟨{ day := { weekday := .sunday }, minute := 10 * 60 + 30, seller := .other true,
      forOffPremise := true }, by decide⟩⟩

/-- **§ 105.01(b) read to the letter does nothing.** The two readings part
exactly on the Monday (b) names, from 10 a.m. through 9 p.m. -/
theorem b_is_what_closes_the_monday (s : Sale) :
    Liquor.prohibited s ≠ Liquor.prohibitedLiteral s ↔
      (Liquor.b s = true ∧ 10 * 60 ≤ s.minute ∧ s.minute ≤ 21 * 60) := by
  rcases s with ⟨⟨w, mo, dm⟩, m, _, _, _, _, _, _⟩
  cases w <;>
    simp [Liquor.prohibited, Liquor.prohibitedLiteral, Liquor.a1, Liquor.a2, Liquor.a3, Liquor.b,
      Day.isSunday, Day.isNewYearsDay, Day.isThanksgivingDay, Day.isChristmasDay] <;>
    omega

/-- A late hours certificate only adds time, under § 105.03 and § 105.05 alike. -/
theorem late_hours_only_add (s : Sale) :
    (Mixed.permitted { s with lateHoursCertificate := false } = true →
      Mixed.permitted { s with lateHoursCertificate := true } = true) ∧
    (Malt.permitted { s with lateHoursCertificate := false } = true →
      Malt.permitted { s with lateHoursCertificate := true } = true) := by
  constructor <;> intro h
  · simp only [Mixed.permitted, Mixed.c, Mixed.d, Mixed.bWeekday, Mixed.bSunday, Mixed.bFood,
      Mixed.mb, Bool.and_false, Bool.false_and, Bool.or_false] at h ⊢
    rw [h]; rfl
  · simp only [Malt.permitted, Malt.c, Malt.d, Malt.lateHolder, Malt.bWeekday, Malt.bSunday,
      Malt.b1, Malt.b2, Bool.and_false, Bool.false_and, Bool.or_false] at h ⊢
    rw [h]; rfl

/-- In a place (c) describes, the certificate adds midnight to 2 a.m. on other
days and only 1 a.m. to 2 a.m. on Sunday: the hours § 29.02 gives it. -/
theorem c_adds_what_29_02_says (s : Sale) (hp : s.place.describedByC = true)
    (hs : s.seller = .mixedBeverage) :
    (Mixed.permitted { s with lateHoursCertificate := true } = true ∧
      Mixed.permitted { s with lateHoursCertificate := false } = false) ↔
    (if s.day.isSunday then 1 * 60 ≤ s.minute ∧ s.minute < 2 * 60 else s.minute < 2 * 60) := by
  simp only [Mixed.permitted, Mixed.bWeekday, Mixed.bSunday, Mixed.bFood, Mixed.mb, Mixed.c,
    Mixed.d, between, hp, hs]
  cases hd : s.day.isSunday <;> cases s.duringFoodService <;> simp <;> omega

/-- From 2 a.m. to 7 a.m., and on Sunday from 2 a.m. to 10 a.m., the tests built
from §§ 105.01, 105.03, 105.04 and 105.05 (`Liquor.permittedWithExceptions`,
`Malt.permitted`) refuse every `Sale`. That is not a closing time for every
seller: sections not folded in permit some sales then, among them a wholesaler
to a retailer (§ 105.02(a), "anytime except Sunday and Christmas Day"), a local
distributor to a retailer from 5 a.m. (§ 105.02(b)), a hotel bar to a
registered guest "at any time" (§ 105.091(b)), and a distributor's malt
beverages Monday through Saturday (§ 105.051, `distributor105_051`). -/
theorem closed_hours (s : Sale) (h₁ : 2 * 60 ≤ s.minute)
    (h₂ : s.minute < 7 * 60 ∨ (s.day.isSunday = true ∧ s.minute < 10 * 60)) :
    Liquor.permittedWithExceptions s = false ∧ Malt.permitted s = false := by
  simp only [Liquor.permittedWithExceptions, Liquor.permitted, Liquor.prohibited,
    Liquor.prohibitedLiteral, Liquor.a2, Liquor.a3, Mixed.permitted, Mixed.bWeekday,
    Mixed.bSunday, Mixed.c, Mixed.d, WineMalt.permitted, Malt.permitted, Malt.bWeekday,
    Malt.bSunday, Malt.b1, Malt.b2, Malt.c, Malt.d, between]
  have : ¬ s.minute < 1 * 60 := by omega
  have : ¬ s.minute < 2 * 60 := by omega
  cases hd : s.day.isSunday <;> simp_all <;> omega

/-- `closed_hours` is about those two tests only: at 3 a.m. on a Tuesday both
refuse a distributor's sale of malt beverages that § 105.051 permits. -/
example :
    let s : Sale := { day := { weekday := .tuesday }, minute := 3 * 60, seller := .other false }
    Liquor.permittedWithExceptions s = false ∧ Malt.permitted s = false ∧
      distributor105_051 s = true := by decide

/-- Sunday from 10 a.m. to noon a mixed beverage permittee may sell exactly
when the drink goes with food. -/
theorem sunday_morning_turns_on_food (s : Sale) (hs : s.seller = .mixedBeverage)
    (hd : s.day.isSunday = true) (h₁ : 10 * 60 ≤ s.minute) (h₂ : s.minute < 12 * 60) :
    Mixed.permitted s = s.duringFoodService := by
  have h₃ : ¬ s.minute < 2 * 60 := by omega
  have h₄ : s.minute < 24 * 60 := by omega
  simp [Mixed.permitted, Mixed.bWeekday, Mixed.bSunday, Mixed.bFood, Mixed.mb, Mixed.c, Mixed.d,
    between, hs, hd, h₁, h₂, h₃, h₄]

/-- **Two sections, two answers.** A beer a mixed beverage permittee serves is a
"mixed beverage" (§ 1.04(13)) and a malt beverage. With a certificate in a large
county at 1 a.m. on a Tuesday, § 105.03(c) permits the sale; § 105.05, "only at
a time permitted by this section", gives late hours only to a retail dealer's
on-premise licensee. § 29.02 points to § 105.03; this file does not decide. -/
theorem beer_at_a_mixed_beverage_bar_after_midnight :
    ∃ s : Sale, s.seller = .mixedBeverage ∧ Mixed.permitted s = true ∧ Malt.permitted s = false :=
  ⟨{ day := { weekday := .tuesday }, minute := 1 * 60, seller := .mixedBeverage,
     place := { countyLarge := true }, lateHoursCertificate := true }, by decide⟩

/-- **A choice: § 105.04 does not say whose hours.** A grocer with the
off-premise wine and malt beverage permit, 10:30 Sunday morning, beer to go:
§ 105.05 applied to the grocer as it stands gives noon ((b)(2) names only
retail dealers); in the off-premise dealer's place, as here, 10 a.m. -/
theorem wine_malt_105_04_does_not_say_whose :
    ∃ s : Sale, s.seller = .wineMaltOff ∧ Malt.permitted s = false ∧ WineMalt.permitted s = true :=
  ⟨{ day := { weekday := .sunday }, minute := 10 * 60 + 30, seller := .wineMaltOff,
     forOffPremise := true }, by decide⟩

/-- **A choice: the Sunday sentences say "sell" and no more.** Offering beer at
3 p.m. on a Sunday is permitted if "sell" carries the other verbs with it, not
if each sentence keeps its own verbs; § 105.03(b) drops "offer" the same way. -/
theorem sunday_sentence_names_only_selling :
    ∃ s : Sale, s.act = .offer ∧
      Malt.permitted s = true ∧ Malt.permittedLiteral s = false ∧
      Mixed.permitted { s with seller := .mixedBeverage } = true ∧
      Mixed.permittedLiteral { s with seller := .mixedBeverage } = false :=
  ⟨{ day := { weekday := .sunday }, minute := 15 * 60, act := .offer, seller := .retailDealerOn },
   by decide⟩

/-- "Or any part" is in § 105.05(d) only. An ordinance adopts late hours to
1 a.m.: at 12:30 a.m. on a Tuesday a retail dealer with a certificate may sell
beer, and a mixed beverage permittee with one gets nothing from § 105.03(d). -/
theorem any_part_is_in_105_05_d_only :
    ∃ s : Sale, Malt.permitted { s with seller := .retailDealerOn } = true ∧
      Mixed.permitted { s with seller := .mixedBeverage } = false :=
  ⟨{ day := { weekday := .tuesday }, minute := 30, seller := .retailDealerOn,
     place := { ordinanceUntil := 1 * 60 }, lateHoursCertificate := true }, by decide⟩

/-- **A choice: where "between" ends.** For a mixed beverage permittee the
half-open reading used here and the closed one part at 1 a.m. Sunday (closed:
open), at 2 a.m. under (c) (closed: open), and at Sunday noon without food
(closed: the food condition still binds, so shut). -/
theorem between_readings_part_at_one_two_and_noon :
    let sun1 : Sale := { day := { weekday := .sunday }, minute := 1 * 60, seller := .mixedBeverage }
    let tue2 : Sale := { day := { weekday := .tuesday }, minute := 2 * 60,
                         seller := .mixedBeverage, place := { countyLarge := true },
                         lateHoursCertificate := true }
    let noon : Sale := { day := { weekday := .sunday }, minute := 12 * 60, seller := .mixedBeverage }
    (Mixed.permitted sun1 = false ∧ Mixed.permitted sun1 betweenClosed = true) ∧
    (Mixed.permitted tue2 = false ∧ Mixed.permitted tue2 betweenClosed = true) ∧
    (Mixed.permitted noon = true ∧ Mixed.permitted noon betweenClosed = false) := by
  decide

/-! ### Worked cases -/

/-- A package store counter. -/
def store (wd : Weekday) (mo dm m : Nat) : Sale :=
  { day := { weekday := wd, month := mo, dayOfMonth := dm }, minute := m, seller := .other false }

/-- A bar, no certificate, in a small city inside a large county. -/
def bar (wd : Weekday) (m : Nat) : Sale :=
  { day := { weekday := wd }, minute := m, seller := .mixedBeverage, place := { countyLarge := true } }

-- 9 p.m. is not "after 9 p.m." and 10 a.m. not "before"; 9:01 p.m. is after. Christmas on a
-- Sunday closes the 25th and Monday the 26th, not the 27th; Thanksgiving is closed.
example : Liquor.permitted (store .friday 6 15 (21 * 60)) && Liquor.permitted (store .friday 6 15 600) &&
    !Liquor.permitted (store .friday 6 15 (21 * 60 + 1)) && !Liquor.permitted (store .sunday 12 25 720) &&
    !Liquor.permitted (store .monday 12 26 720) && Liquor.permitted (store .tuesday 12 27 720) &&
    !Liquor.permitted (store .thursday 11 27 720) := by decide
-- 11:59 p.m. Monday yes, Tuesday minute 0 no; Sunday 12:59 a.m. yes; with a certificate,
-- 1 a.m. Tuesday yes, as (c) reaches the small city through its county.
example : Mixed.permitted (bar .monday (23 * 60 + 59)) && !Mixed.permitted (bar .tuesday 0) &&
    Mixed.permitted (bar .sunday 59) &&
    Mixed.permitted { bar .tuesday 60 with lateHoursCertificate := true } := by decide
-- A county order reaches the unincorporated area ((d)(1)), not inside a city.
example : let s : Sale := { day := { weekday := .friday }, minute := 30, seller := .retailDealerOn,
                            place := { orderUntil := 2 * 60 }, lateHoursCertificate := true }
    !Malt.permitted s && Malt.permitted { s with place.incorporated := false } := by decide

namespace CaseLaw

/-- `between`, `Liquor.a3` and every window test; `between_readings_part_at_one_two_and_noon`. -/
def whereTimeWindowsEnd : OpenQuestion where
  sections := [(.AL, "105.01"), (.AL, "105.03"), (.AL, "105.05")]
  question := "Does a window 'between' two times in §§ 105.03(b)-(c) and 105.05(b)-(c) include \
    its closing instant (so that a mixed beverage sale at exactly 1 a.m. Sunday, 2 a.m. under \
    § 105.03(c), or a Sunday noon sale without food is in the earlier window), and is exactly \
    10 a.m. or 9 p.m. 'before 10 a.m. or after 9 p.m.' under § 105.01(a)(3)?"
  assumed := "Half-open windows: the opening instant is in, the closing instant out (`between`, \
    not `betweenClosed`); exactly 10 a.m. and exactly 9 p.m. are permitted under § 105.01(a)(3) \
    (`Liquor.a3`)."

/-- `Liquor.b`, `Liquor.prohibited`; `b_is_what_closes_the_monday`. -/
def mondayAfterSundayHoliday : OpenQuestion where
  sections := [(.AL, "105.01"), (.GV, "311.021")]
  question := "When Christmas Day or New Year's Day falls on a Sunday, does § 105.01(b) \
    ('Subsection (a) ... applies to the following Monday') close the whole Monday as (a)(1) \
    closes the holiday, or only apply (a)(3) hours as on any other Monday?"
  assumed := "The whole Monday is closed, as (a)(1) closes the holiday; otherwise (b) has no \
    effect (§ 311.021(2)) (`Liquor.b`, `Liquor.prohibited`)."

/-- `Malt.permitted`, `Mixed.permitted`; `sunday_sentence_names_only_selling`. -/
def sundaySellCarriesOtherVerbs : OpenQuestion where
  sections := [(.AL, "105.03"), (.AL, "105.05")]
  question := "The Sunday sentences of §§ 105.03(b) and 105.05(b), and § 105.05(b)(1)-(2), say \
    only 'sell'. Do they also permit offering for sale (and, for malt beverages, delivering) in \
    those Sunday hours?"
  assumed := "Yes: the Sunday 'sell' carries the other verbs (`Malt.permitted`, \
    `Mixed.permitted`), not verb by verb (`Malt.permittedLiteral`, `Mixed.permittedLiteral`)."

/-- `Liquor.permittedWithExceptions`, `Mixed.governs`. -/
def mixedBeverageDeliveryOfLiquor : OpenQuestion where
  sections := [(.AL, "105.01"), (.AL, "105.03")]
  question := "§ 105.01(a) bars delivering liquor 'Except as provided in Section 105.03', but \
    § 105.03 speaks only of selling and offering for sale. Does a mixed beverage permittee's \
    delivery of liquor at a time § 105.03 permits sales fall within the exception?"
  assumed := "No: § 105.03 excepts only selling and offering, so delivery stays under § 105.01(a) \
    (`Mixed.governs`, `Liquor.permittedWithExceptions`)."

/-- `distillery_is_not_on_the_list`, `distributor_and_brewer_are_not_on_any_list`. -/
def specialHoursSectionsPrevail : OpenQuestion where
  sections := [(.AL, "105.01"), (.AL, "105.05"), (.AL, "105.051"), (.AL, "105.081"),
    (.AL, "105.082"), (.GV, "311.026")]
  question := "§§ 105.081, 105.051 and 105.082 allow sales or deliveries at times §§ 105.01(a) \
    and 105.05(a) forbid, and neither general section lists them as exceptions. Do the special \
    sections prevail under § 311.026(b)?"
  assumed := "Yes, each prevails for the holder it names; the text shows no manifest intent that \
    the general provision prevail. They are not folded into `Liquor.permitted` or \
    `Malt.permitted`."

/-- `Mixed.d`; `any_part_is_in_105_05_d_only`. -/
def mixedPartialLateHours : OpenQuestion where
  sections := [(.AL, "105.03"), (.AL, "105.05")]
  question := "Under § 105.03(d), may a commissioners court or city adopt only part of the \
    midnight-to-2 a.m. extended hours for mixed beverages, given that § 105.05(d) says 'or any \
    part of the extended hours' and § 105.03(d) does not?"
  assumed := "No: only an adoption of all the extended hours makes any of them effective under \
    § 105.03(d) (`Mixed.d`)."

def mixedPartialLateHours_ag : AgOpinion mixedPartialLateHours where
  citation := "Tex. Att'y Gen. Op. No. JM-577 (1986)"
  opinion := 3897420
  words := "The plain meaning of the language used in both versions of the statute is that \
    smaller counties have only one alternative to the hours set out in section 105.03(b). ... \
    Section 105.03 does not allow for the possibility that a county might have \"partially \
    extended\" hours, thereby indicating that section 105.03 of the code gives counties only \
    two options: standard hours or extended hours."
  holding := "A commissioners court under § 105.03(d)(1) may adopt only the whole of the \
    (c) extended hours or none of them; it may not adopt midnight-to-2 a.m. sales on some \
    mornings but not others. The Legislature said the smaller county may adopt 'the extended \
    hours prescribed in Subsection (c)', and could have said, as § 109.32 does for beer, that \
    it may adopt any hours within them. This is the reading assumed."
  agrees := true
  currency := "The opinion is also in the collection as opinion 4130892. Since 1986 § 105.03 \
    was amended in 1993, 2003, 2005 (H.B. 833) and 2021 (H.B. 1545): the (c) population \
    tests were changed and extended to cities, the late hours permit became a retailer late \
    hours certificate, and the Sunday hours in (b) were widened. The words of (d) the opinion \
    construed ('the extended hours prescribed in Subsection (c) ... are effective ... if the \
    extended hours are adopted by an order ... [or] an ordinance') are unchanged. Meanwhile \
    § 105.05(d) for malt beverages now adds 'or any part of the extended hours prescribed in \
    Subsection (c)', words § 105.03(d) still lacks, which supports the opinion's reading. The \
    opinion speaks of a commissioners court; its plain-meaning ground covers a city ordinance \
    under (d)(2) in the same words, though it noted that a home-rule city's own powers raise \
    a separate question (Hewlett v. TABC, contra Royer v. Ritter). No later court decision \
    departing from it was found."

/-- `Malt.d`. -/
def maltPartialLateHoursFromMidnight : OpenQuestion where
  sections := [(.AL, "105.05")]
  question := "When a commissioners court or city adopts 'any part of the extended hours' under \
    § 105.05(d), which part may it adopt: must it run from midnight, or may it be any interval \
    between midnight and 2 a.m.?"
  assumed := "A part runs from midnight to the adopted end (`Place.orderUntil`, \
    `Place.ordinanceUntil`, `Malt.d`)."

/-- `WineMalt.permitted`, `WineMalt.standIn`; `wine_malt_105_04_does_not_say_whose`. -/
def wineMaltBorrowsWhoseHours : OpenQuestion where
  sections := [(.AL, "105.04"), (.AL, "105.05"), (.AL, "29.01")]
  question := "§ 105.04 gives wine and malt beverage retailers 'the same' hours as § 105.05, \
    which prescribes different hours for different holders ((b)(1), (b)(2), (c), (d)). Whose \
    § 105.05 hours does each § 105.04 permittee take?"
  assumed := "The on-premise permit takes a retail dealer's on-premise licence's hours and the \
    off-premise permit a retail dealer's off-premise licence's, without late hours \
    (`WineMalt.standIn`, `WineMalt.permitted`)."

/-- `Place.describedByC`, and through it `Mixed.c`, `Mixed.d`, `Malt.c`, `Malt.d`. -/
def largeCountyReachesSmallCity : OpenQuestion where
  sections := [(.AL, "105.03"), (.AL, "105.05")]
  question := "Are premises inside a city below the population thresholds of §§ 105.03(c) and \
    105.05(c), but in a county above them, 'in a city or county' (c) describes, so that late hours \
    apply there without a (d) ordinance?"
  assumed := "Yes: a large county brings all premises in it within (c), whatever the city \
    (`Place.describedByC`)."

theorem whereTimeWindowsEnd_settled : Settled whereTimeWindowsEnd := sorry

def mondayAfterSundayHoliday_statute : StatuteAnswer mondayAfterSundayHoliday where
  citation := "Tex. Alco. Bev. Code § 105.01(b)"
  code := .AL
  sect := "105.01"
  words := "When Christmas Day or New Year's Day falls on a Sunday, Subsection (a) of this section \
    applies to the following Monday."
  holding := "For sales and deliveries governed by § 105.01(a), the Monday is closed as the holiday \
    would be, subject to the exceptions (a) names. Subsection (a)(3) already governs hours on \
    an ordinary Monday, so any narrower reading gives (b) no effect, contrary to Gov't Code § \
    311.021(2), applied by Alco. Bev. Code § 1.02."
  changed := false

theorem sundaySellCarriesOtherVerbs_settled : Settled sundaySellCarriesOtherVerbs := sorry
theorem mixedBeverageDeliveryOfLiquor_settled : Settled mixedBeverageDeliveryOfLiquor := sorry

def specialHoursSectionsPrevail_statute : StatuteAnswer specialHoursSectionsPrevail where
  citation := "Tex. Gov't Code § 311.026(b)"
  code := .GV
  sect := "311.026"
  words := "the special or local provision prevails as an exception to the general provision, unless \
    the general provision is the later enactment and the manifest intent is that the general \
    provision prevail."
  holding := "Yes. §§ 105.051, 105.081 and 105.082 each grant a particular license or permit holder its \
    own hours, and where those hours cannot be reconciled with § 105.01(a) or § 105.05, the \
    special section prevails as an exception (Gov't Code § 311.026(b), applied by Alco. Bev. \
    Code § 1.02). Neither the omission of these sections from a list of exceptions nor § \
    105.05(a)'s 'only at a time permitted by this section' shows a manifest intent to override \
    those specific grants, which would otherwise lose their effect (§ 311.021(2)). § \
    105.081(b) borrows package-store hours and so does not conflict."
  changed := false

theorem mixedPartialLateHours_settled : Settled mixedPartialLateHours := sorry
theorem maltPartialLateHoursFromMidnight_settled : Settled maltPartialLateHoursFromMidnight := sorry
theorem wineMaltBorrowsWhoseHours_settled : Settled wineMaltBorrowsWhoseHours := sorry
theorem largeCountyReachesSmallCity_settled : Settled largeCountyReachesSmallCity := sorry

end CaseLaw

end TxLaw.Rules.AL.AlcoholHoursOfSale
