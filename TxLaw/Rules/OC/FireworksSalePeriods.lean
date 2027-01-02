import TxLaw.Rules.Core

/-!
# Occupations Code §§ 2154.202, 2154.251: retail fireworks sale periods and distance limits

When a retail fireworks permit holder may sell (§ 2154.202(g), (g-1), (h)), what
the permit costs and when it expires (§ 2154.202(b), (e)), and the distance and
other prohibitions of § 2154.251(a), with the grade § 2154.303 gives a
violation of them. Written from the official text as downloaded (current
through 2025): types, then the text clause by clause, then statements and proofs.

Dates are `Day`s (`date 2026 7 4`). A sale also carries the minute of the day,
which only (g-1) needs. Distances are in whole feet and miles; money in cents.

**The printed § 2154.202 has two subsections (g).** Both list June 24 – July 4,
December 20 – January 1 and the May 1 – 5 border period. The first also lists
June 14 – 19 (county approval required); the second lists the five days before
Lunar New Year instead. Each says the holder may sell "only during" its own
list, so read alone each forbids the other's extra period
(`two_gs_disagree_june`, `two_gs_disagree_lunar`). They agree everywhere else
(`versions_agree_outside_disputed`, `harmonized_differs_only_on_added_periods`).
Government Code § 311.025(b) says same-session amendments "shall be harmonized,
if possible, so that effect may be given to each", and § 311.025(c) says
reenacted text "is not considered to be irreconcilable with additions or
omissions in the same text made by another amendment"; `allowedHarmonized`
reads the two lists together. That is a rule of construction applied, recorded
as a choice, not a defect announced.

"Ending at midnight on" a day is read as including that day: (g-1) starts "at
12:01 a.m. on July 5, 2026", right after (g)(2) ends "at midnight on July 4",
which makes sense only if that midnight closes July 4 (`startOfDay_would_drop_named_days`).
The clock times of (g-1) are read as minute labels, so its period runs through
the 11:59 p.m. minute; read as instants it would stop one minute earlier
(`g_1_two_readings_of_1159`). Left open by the words and stated rather than
settled quietly: whether a violation causing no property damage is within
§ 2154.303(c) (`zero_damage_two_answers`).

Not modelled: who must hold a permit (§ 2154.202(a), § 2154.252(b)); the
website of (c); what "Lunar New Year" and "the first day" and "last day of
Diwali" are (the text does not say; they are given as facts, `Calendar`); how
distances in § 2154.251 are measured; § 2154.251(a)(8) and (b), which turn on
the rest of the chapter, including whether a sale outside the (g) periods is a
sale "except as provided by this chapter"; § 2154.004 local regulation; the
expiry of (g-1) on September 1, 2026, and its effect on liability; the periods
of (g) and (h) below the level of whole days (so the 12:00 a.m. minute of July 5,
2026, which on the minute-label reading is the "midnight" ending (g)(2), is not
credited to (g)(2) here); the second branch of § 2154.303(c) (violations of
§ 2154.254(a) or (b)); § 2154.303(d) (each day a separate offense). A reading
aid, not legal advice.
-/

namespace TxLaw.Rules.OC.FireworksSalePeriods

open TxLaw.Rules

/-! ## 1. Types -/

/-- Month and day as one number, `MMDD`: orders days within a year. The periods
of (g) and (h) are named by month and day and recur every year. -/
def md (d : Day) : Nat :=
  let (_, m, dd) := d.ymd
  m * 100 + dd

/-- One sale. -/
structure Sale where
  /-- The day of the sale. § 2154.202(g), (g-1), (h) -/
  date : Day
  /-- Minutes after midnight, 0–1439; minute `m` is the minute starting at `m`.
  Only (g-1) states times of day. -/
  minute : Nat := 720
  /-- Sold "to the public". § 2154.202(g), (g-1), (h) -/
  toPublic : Bool := true
  deriving DecidableEq, Repr

/-- The place of sale and its county's choices. -/
structure Place where
  /-- Miles from the Texas-Mexico border. (g)(4) of the first (g), (g)(3) of the second -/
  milesFromBorder : Nat := 1000
  /-- Commissioners court approved sale during June 14–19. (g)(1) of the first (g) -/
  approvedJune : Bool := false
  /-- Commissioners court approved sale during May 1–5. (g)(4) first, (g)(3) second -/
  approvedMay : Bool := false
  /-- Commissioners court approved sale before Lunar New Year. (g)(4) of the second (g) -/
  approvedLunar : Bool := false
  /-- Order under (h)(1): February 25 – March 2. -/
  orderFeb : Bool := false
  /-- Order under (h)(2): April 16 – 21. -/
  orderApr : Bool := false
  /-- Order under (h)(3): the days ending on the last Monday in May. -/
  orderMemorial : Bool := false
  /-- Order under (h)(4): Diwali. -/
  orderDiwali : Bool := false
  deriving DecidableEq, Repr

/-- Festival dates for the year of the sale. The statute does not say how
they are fixed; they are facts here. `none` means not given. -/
structure Calendar where
  /-- "Lunar New Year". (g)(4) of the second (g) -/
  lunarNewYear : Option Day := none
  /-- "the first day of Diwali" and "the last day of Diwali". (h)(4) -/
  diwali : Option (Day × Day) := none
  deriving DecidableEq, Repr

/-- Two readings of "ending at midnight on D". -/
inductive Midnight where
  /-- The midnight that ends D: D is the last day of the period. -/
  | endOfDay
  /-- The midnight that begins D: the period stops as D begins. -/
  | startOfDay
  deriving DecidableEq, Repr

/-- A period "beginning" on `start` and "ending at midnight on" `stop`, in any
day numbering (`md` within a year, or `Day.n`). -/
def through (r : Midnight) (start stop x : Nat) : Bool :=
  start ≤ x && match r with
    | .endOfDay => x ≤ stop
    | .startOfDay => x < stop

/-! ## 2. The text, clause by clause -/

/-- (b): "a retail fireworks permit fee in an amount not to exceed $20". -/
def b (feeCents : Nat) : Bool := feeCents ≤ 20_00

/-- (e): "A retail fireworks permit expires on January 31 each year": the year
of that January 31, from the year and month of issue.
**A choice:** a permit expires on the first January 31 on or after the day of
issue, so one issued on January 31 expires that same day. Whether a permit is
still good during January 31 itself is not decided here. -/
def expiryYear (issuedYear issuedMonth : Nat) : Nat :=
  if issuedMonth = 1 then issuedYear else issuedYear + 1

/-- (e): the day a permit issued on `issued` expires: January 31 of `expiryYear`. -/
def e (issued : Day) : Day :=
  let (y, m, _) := issued.ymd
  date (expiryYear y m) 1 31

/-! ### The first subsection (g): June 14–19 -/

/-- First (g)(1): "beginning June 14 and ending at midnight on June 19 in a
county in which the commissioners court … has approved the sale". -/
def gA1 (r : Midnight) (p : Place) (s : Sale) : Bool :=
  p.approvedJune && through r 614 619 (md s.date)

/-- First (g)(2): "beginning June 24 and ending at midnight on July 4". -/
def gA2 (r : Midnight) (s : Sale) : Bool := through r 624 704 (md s.date)

/-- First (g)(3): "beginning December 20 and ending at midnight on January 1
of the following year". -/
def gA3 (r : Midnight) (s : Sale) : Bool :=
  1220 ≤ md s.date || through r 101 101 (md s.date)

/-- First (g)(4): "beginning May 1 and ending at midnight on May 5 if … not
more than 150 miles from the Texas-Mexico border and … in a county in which the
commissioners court … has approved the sale". -/
def gA4 (r : Midnight) (p : Place) (s : Sale) : Bool :=
  p.milesFromBorder ≤ 150 && p.approvedMay && through r 501 505 (md s.date)

/-- The first (g): "may sell fireworks only to the public, and only during"
(g)(1)–(4). -/
def gA (r : Midnight) (p : Place) (s : Sale) : Bool :=
  s.toPublic && (gA1 r p s || gA2 r s || gA3 r s || gA4 r p s)

/-! ### The second subsection (g): Lunar New Year -/

/-- Second (g)(1): "beginning June 24 and ending at midnight on July 4". -/
def gB1 (r : Midnight) (s : Sale) : Bool := through r 624 704 (md s.date)

/-- Second (g)(2): "beginning December 20 and ending at midnight on January 1
of the following year". -/
def gB2 (r : Midnight) (s : Sale) : Bool :=
  1220 ≤ md s.date || through r 101 101 (md s.date)

/-- Second (g)(3): May 1 – 5, "not more than 150 miles from the Texas-Mexico
border" and county approval. -/
def gB3 (r : Midnight) (p : Place) (s : Sale) : Bool :=
  p.milesFromBorder ≤ 150 && p.approvedMay && through r 501 505 (md s.date)

/-- Second (g)(4): "beginning five days before Lunar New Year and ending at
midnight on Lunar New Year in a county in which the commissioners court … has
approved the sale". -/
def gB4 (r : Midnight) (p : Place) (c : Calendar) (s : Sale) : Bool :=
  p.approvedLunar && match c.lunarNewYear with
    | some l => through r (l.minus 5).n l.n s.date.n
    | none => false

/-- The second (g): "only to the public, and only during" (g)(1)–(4). -/
def gB (r : Midnight) (p : Place) (c : Calendar) (s : Sale) : Bool :=
  s.toPublic && (gB1 r s || gB2 r s || gB3 r p s || gB4 r p c s)

/-! ### (g-1) and (h) -/

/-- (g-1): "Notwithstanding Subsection (g), … may sell fireworks only to the
public during the period beginning at 12:01 a.m. on July 5, 2026, and ending at
11:59 p.m. on July 5, 2026." **A choice:** the clock times name minutes, so the
period runs from the minute labelled 12:01 a.m. through the minute labelled
11:59 p.m. (minutes 1 to 1439), the usual way of writing "the whole day" while
leaving the midnight minute out. `g_1Instant` reads them as instants instead. -/
def g_1 (s : Sale) : Bool :=
  s.toPublic && s.date == date 2026 7 5 && 1 ≤ s.minute && s.minute ≤ 1439

/-- (g-1) with its clock times read as instants: from the instant 12:01 a.m. to
the instant 11:59 p.m., so the minute starting at 11:59 p.m. is outside it
(minutes 1 to 1438). Not used by `allowed`. -/
def g_1Instant (s : Sale) : Bool :=
  s.toPublic && s.date == date 2026 7 5 && 1 ≤ s.minute && s.minute < 1439

/-- (h)(1): "beginning February 25 and ending at midnight on March 2". -/
def h1 (r : Midnight) (p : Place) (s : Sale) : Bool :=
  p.orderFeb && through r 225 302 (md s.date)

/-- (h)(2): "beginning April 16 and ending at midnight on April 21". -/
def h2 (r : Midnight) (p : Place) (s : Sale) : Bool :=
  p.orderApr && through r 416 421 (md s.date)

/-- The last Monday in May of year `y`, as a day of May (25–31): May 31 less
the days since Monday (`Day.weekday` counts them, Monday `0`). -/
def lastMondayOfMay (y : Nat) : Nat := 31 - (date y 5 31).weekday

/-- (h)(3): "beginning the Wednesday before the last Monday in May and ending
at midnight on the last Monday in May". Read as the Wednesday immediately
before, five days earlier: the only Wednesday the definite article can pick
out without further words (an earlier Wednesday would need "the second
Wednesday before" or similar). -/
def h3 (r : Midnight) (p : Place) (s : Sale) : Bool :=
  let (y, m, d) := s.date.ymd
  p.orderMemorial && m == 5 && through r (lastMondayOfMay y - 5) (lastMondayOfMay y) d

/-- (h)(4): "beginning five days before the first day of Diwali and ending at
midnight on the last day of Diwali". -/
def h4 (r : Midnight) (p : Place) (c : Calendar) (s : Sale) : Bool :=
  p.orderDiwali && match c.diwali with
    | some (first, last) => through r (first.minus 5).n last.n s.date.n
    | none => false

/-- (h): "In addition to the periods … under Subsection (g), the commissioners
court of a county by order may allow … only to the public and only during"
(h)(1)–(4). -/
def h (r : Midnight) (p : Place) (c : Calendar) (s : Sale) : Bool :=
  s.toPublic && (h1 r p s || h2 r p s || h3 r p s || h4 r p c s)

/-- May the holder sell, reading the first (g) as the only one. -/
def allowedA (r : Midnight) (p : Place) (c : Calendar) (s : Sale) : Bool :=
  gA r p s || g_1 s || h r p c s

/-- May the holder sell, reading the second (g) as the only one. -/
def allowedB (r : Midnight) (p : Place) (c : Calendar) (s : Sale) : Bool :=
  gB r p c s || g_1 s || h r p c s

/-- **A choice:** both lists of (g) together. Government Code § 311.025(b):
same-session amendments "shall be harmonized, if possible, so that effect may be
given to each". § 311.025(c): text reenacted under Const. art. III, § 36 "is
not considered to be irreconcilable with additions or omissions in the same
text made by another amendment". Each (g) reenacts the shared clauses and adds
one period, an addition of exactly that kind; giving each its added period is
possible, so this reads (g) as allowing every period either version lists. The
page's markers give the first (g) to 2025 ch. 169 (H.B. 554) and the second to
ch. 673 (H.B. 5084), but not their dates of enactment, so the "latest in date
of enactment" fallback of § 311.025(b) cannot be applied from it. -/
def allowedHarmonized (r : Midnight) (p : Place) (c : Calendar) (s : Sale) : Bool :=
  allowedA r p c s || allowedB r p c s

/-- May the holder sell: both (g)s harmonized, with "ending at midnight on" a
day read as including that day (`Midnight.endOfDay`). The text points that way:
(g-1) begins "at 12:01 a.m. on July 5, 2026", right after (g)(2) ends "at
midnight on July 4", a start that makes sense only if the midnight closing
July 4 already belongs to (g)(2); and every period would otherwise lose the very
day it names (`startOfDay_would_drop_named_days`). Recorded for case law as
`CaseLaw.midnightOn`. -/
def allowed (p : Place) (c : Calendar) (s : Sale) : Bool := allowedHarmonized .endOfDay p c s

/-! ### § 2154.251(a): prohibited conduct -/

/-- One place named in § 2154.251(a)(1): a church, a non-veterinary hospital,
an asylum, a licensed child care center, or a primary, secondary or higher
education school. -/
structure Protected where
  /-- Distance from the conduct, in feet. -/
  feet : Nat
  /-- "authorization in writing from that organization". -/
  writtenAuthorization : Bool := false
  deriving DecidableEq, Repr

/-- What a person does, and where. -/
structure Conduct where
  /-- "sell at retail". (a)(2) -/
  sellsAtRetail : Bool := false
  /-- "explode or ignite" fireworks. (a)(1)–(3); "ignite or discharge", (a)(4) -/
  ignites : Bool := false
  /-- Each protected place nearby. (a)(1) -/
  protectedPlaces : List Protected := []
  /-- Feet to "a place where flammable liquids or flammable compressed gasses
  are stored and dispensed" (both). (a)(2) -/
  feetToFuel : Option Nat := none
  /-- Feet to "a place where fireworks are stored or sold". (a)(3) -/
  feetToFireworksSite : Option Nat := none
  /-- Ignites or discharges "in or from a motor vehicle". (a)(4) -/
  inOrFromVehicle : Bool := false
  /-- Places ignited fireworks in, or throws them at, a motor vehicle. (a)(5) -/
  atVehicle : Bool := false
  /-- Conducts a public display that includes Fireworks 1.3G. (a)(6) -/
  publicDisplay13G : Bool := false
  /-- Is a licensed pyrotechnic operator. (a)(6) -/
  pyroOperator : Bool := false
  /-- Conducts a proximate display including Fireworks 1.3G or 1.4G. (a)(7) -/
  proximateDisplay : Bool := false
  /-- Is a licensed pyrotechnic special effects operator. (a)(7) -/
  specialEffectsOperator : Bool := false
  /-- Has the approval of the local fire prevention officer. (a)(7) -/
  fireOfficerApproval : Bool := false
  deriving DecidableEq, Repr

/-- "within N feet". **A choice:** exactly N feet is within. -/
def within (n : Nat) : Option Nat → Bool
  | some f => f ≤ n
  | none => false

/-- (a)(1): "explode or ignite fireworks within 600 feet of" a protected place
"unless the person receives authorization in writing from that organization".
Authorization is per organization. -/
def a1 (c : Conduct) : Bool :=
  c.ignites && c.protectedPlaces.any fun p => within 600 (some p.feet) && !p.writtenAuthorization

/-- (a)(2): "sell at retail, explode, or ignite fireworks within 100 feet of a
place where flammable liquids or flammable compressed gasses are stored and dispensed". -/
def a2 (c : Conduct) : Bool := (c.sellsAtRetail || c.ignites) && within 100 c.feetToFuel

/-- (a)(3): "explode or ignite fireworks within 100 feet of a place where
fireworks are stored or sold". -/
def a3 (c : Conduct) : Bool := c.ignites && within 100 c.feetToFireworksSite

/-- (a)(4): "ignite or discharge fireworks in or from a motor vehicle". -/
def a4 (c : Conduct) : Bool := c.ignites && c.inOrFromVehicle

/-- (a)(5): "place ignited fireworks in, or throw ignited fireworks at, a motor vehicle". -/
def a5 (c : Conduct) : Bool := c.atVehicle

/-- (a)(6): a public display with Fireworks 1.3G "unless the person is a
licensed pyrotechnic operator". -/
def a6 (c : Conduct) : Bool := c.publicDisplay13G && !c.pyroOperator

/-- (a)(7): a proximate display "unless the person is a licensed pyrotechnic
special effects operator and has the approval of the local fire prevention officer". -/
def a7 (c : Conduct) : Bool :=
  c.proximateDisplay && !(c.specialEffectsOperator && c.fireOfficerApproval)

/-- The subdivisions of § 2154.251(a). -/
inductive Sub where
  | a1 | a2 | a3 | a4 | a5 | a6 | a7 | a8
  deriving DecidableEq, Repr

/-- § 2154.303(c): "A violation of Section 2154.251(a)(1), (2), (3), (4), (5),
or (8) that results in property damage in an amount of less than $200 and does
not result in bodily injury or death". **A choice:** no damage at all counts
as damage "less than $200". -/
def c303 (sub : Sub) (damageCents : Nat) (injuryOrDeath : Bool) : Bool :=
  sub != .a6 && sub != .a7 && damageCents < 200_00 && !injuryOrDeath

/-- § 2154.303(c) read strictly: there must be some property damage. -/
def c303Strict (sub : Sub) (damageCents : Nat) (injuryOrDeath : Bool) : Bool :=
  0 < damageCents && c303 sub damageCents injuryOrDeath

/-- § 2154.303(a)–(c): (a) makes a violation of "Subchapter F" an offense and
(b) makes it Class B "Except as provided by Subsection (c)". The printed
sections read here do not list Subchapter F's members; that § 2154.251(a) is
among them is an assumption, supported by (c)'s express mention of
"Section 2154.251(a)(1), (2), (3), (4), (5), or (8)" as offenses under this
section. Class C under (c), else Class B. -/
def grade303 (sub : Sub) (damageCents : Nat) (injuryOrDeath : Bool) : Grade :=
  if c303 sub damageCents injuryOrDeath then .classC else .classB

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.OC, "2154.202"), (.OC, "2154.251"), (.OC, "2154.001"), (.OC, "2154.004"),
   (.OC, "2154.201"), (.OC, "2154.252"), (.OC, "2154.303"), (.GV, "311.025")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The two subsections (g) -/

/-- **The two (g)s disagree on June 15.** In a county far from the border
whose commissioners court approved June sales, a sale at noon on June 15, 2026
is allowed by the first (g) and forbidden by the second ("only during" its own
list), with no (h) order in place. -/
theorem two_gs_disagree_june :
    ∃ (p : Place) (s : Sale),
      allowedA .endOfDay p {} s = true ∧ allowedB .endOfDay p {} s = false :=
  ⟨{ approvedJune := true }, { date := date 2026 6 15 }, by decide⟩

/-- **And on the days before Lunar New Year.** Taking Lunar New Year as
February 17 (a calendar fact, not given by the statute), in a county that
approved Lunar New Year sales, a sale on February 14 is allowed by the second
(g) and forbidden by the first. -/
theorem two_gs_disagree_lunar :
    ∃ (p : Place) (c : Calendar) (s : Sale),
      allowedA .endOfDay p c s = false ∧ allowedB .endOfDay p c s = true :=
  ⟨{ approvedLunar := true }, { lunarNewYear := some (date 2026 2 17) },
   { date := date 2026 2 14 }, by decide⟩

/-- Outside the June 14–19 clause of the first (g) and the Lunar New Year
clause of the second, the two (g)s give the same answer. This records that their
other three clauses are word-for-word the same in the printed text (and so are
encoded by identical definitions); the disagreement is confined to those two periods. -/
theorem versions_agree_outside_disputed (r : Midnight) (p : Place) (c : Calendar) (s : Sale)
    (hJ : gA1 r p s = false) (hL : gB4 r p c s = false) :
    allowedA r p c s = allowedB r p c s := by
  simp only [allowedA, allowedB, gA, gB, hJ, hL, gA2, gB1, gA3, gB2, gA4, gB3,
    Bool.false_or, Bool.or_false]

/-- The harmonized reading departs from each version only on the other's added
period: where the Lunar New Year clause does not apply it is the first (g), and
where the June 14–19 clause does not apply it is the second. -/
theorem harmonized_differs_only_on_added_periods (r : Midnight) (p : Place) (c : Calendar)
    (s : Sale) :
    (gB4 r p c s = false → allowedHarmonized r p c s = allowedA r p c s) ∧
    (gA1 r p s = false → allowedHarmonized r p c s = allowedB r p c s) := by
  constructor <;> intro hx <;>
    simp only [allowedHarmonized, allowedA, allowedB, gA, gB, hx, gA2, gB1, gA3, gB2,
      gA4, gB3] <;>
    cases s.toPublic <;> cases gA1 r p s <;> cases gB4 r p c s <;>
    cases through r 624 704 (md s.date) <;> cases g_1 s <;> cases h r p c s <;> simp_all

/-! ### Midnight and July 5, 2026 -/

/-- **Reading "ending at midnight on" as the midnight that begins the day would
drop the named day.** On that reading every hour of July 4, 2026 and of
January 1, 2027 falls outside both versions of (g) (no county orders), although
(g)(2) and (g)(3) name those days. The text points the other way: (g-1) starts
"at 12:01 a.m. on July 5, 2026", which follows on only if the midnight ending
(g)(2) is the one that closes July 4. `allowed` uses `Midnight.endOfDay`. -/
theorem startOfDay_would_drop_named_days (m : Nat) :
    allowedHarmonized .endOfDay {} {} { date := date 2026 7 4, minute := m } = true ∧
    allowedHarmonized .startOfDay {} {} { date := date 2026 7 4, minute := m } = false ∧
    allowedHarmonized .endOfDay {} {} { date := date 2027 1 1, minute := m } = true ∧
    allowedHarmonized .startOfDay {} {} { date := date 2027 1 1, minute := m } = false := by
  have hJul : md (date 2026 7 4) = 704 := by decide
  have hJan : md (date 2027 1 1) = 101 := by decide
  have h1 : (date 2026 7 4 == date 2026 7 5) = false := by decide
  have h2 : (date 2027 1 1 == date 2026 7 5) = false := by decide
  simp [allowedHarmonized, allowedA, allowedB, gA, gB, gA1, gA2, gA3, gA4, gB1, gB2, gB3,
    gB4, g_1, h, TxLaw.Rules.OC.FireworksSalePeriods.h1, TxLaw.Rules.OC.FireworksSalePeriods.h2,
    h3, h4, through, hJul, hJan, h1, h2]

/-- **The 11:59 p.m. minute of July 5, 2026 turns on how (g-1)'s clock times
are read.** As minute labels (`g_1`, the reading `allowed` uses) "ending at
11:59 p.m." includes the minute so labelled; as instants (`g_1Instant`) the
period stops as that minute begins. Both readings agree on the rest of the day
from 12:01 a.m. on. No period follows (g-1), so this is where its period ends,
not a gap between periods. -/
theorem g_1_two_readings_of_1159 :
    g_1 { date := date 2026 7 5, minute := 1439 } = true ∧
    g_1Instant { date := date 2026 7 5, minute := 1439 } = false ∧
    (∀ m, 1 ≤ m → m < 1439 →
      g_1 { date := date 2026 7 5, minute := m } =
        g_1Instant { date := date 2026 7 5, minute := m }) := by
  refine ⟨by decide, by decide, ?_⟩
  intro m h1 h2
  simp [g_1, g_1Instant, h1, h2]
  omega

/-! ### (h)(3): the Memorial Day period -/

/-- The (h)(3) period always begins between May 20 and May 26 and runs six
days, ending on a Monday between May 25 and May 31. -/
theorem h3_window_in_late_may (y : Nat) :
    25 ≤ lastMondayOfMay y ∧ lastMondayOfMay y ≤ 31 ∧
    20 ≤ lastMondayOfMay y - 5 ∧ lastMondayOfMay y - 5 ≤ 26 := by
  simp only [lastMondayOfMay, Day.weekday]
  omega

/-- The day `lastMondayOfMay` picks is a Monday, in every year. -/
theorem lastMondayOfMay_is_monday (y : Nat) :
    (date y 5 (lastMondayOfMay y)).weekday = 0 := by
  simp only [lastMondayOfMay, Day.weekday, date]
  simp only [show ¬ (5 ≤ 2) from by decide, ite_false]
  omega

-- 2026: the last Monday in May is May 25, so (h)(3) runs May 20–25.
example : lastMondayOfMay 2026 = 25 := by decide
example : h3 .endOfDay { orderMemorial := true } { date := date 2026 5 20 } = true := by decide
example : h3 .endOfDay { orderMemorial := true } { date := date 2026 5 26 } = false := by decide

/-! ### The permit: fee and expiry -/

/-- Year, month and day as one number, `YYYYMMDD`: orders dates when month ≤ 12
and day ≤ 31. The three statements below are about every year, and are made on
the year and month `e` reads, in this order, not on `Day`s. -/
def key (y m d : Nat) : Nat := y * 10000 + m * 100 + d

/-- Every expiry under (e) is January 31 of `expiryYear`. -/
theorem e_is_january_31 (issued : Day) :
    e issued = date (expiryYear issued.ymd.1 issued.ymd.2.1) 1 31 := rfl

/-- No permit expires between December 20 and January 1: a permit (issued in
month `m` of year `y`) whose expiry date is no earlier than December 20 of year
`Y` expires after January 1 of `Y + 1`, since every expiry under (e) is a
January 31. So the winter period of (g) never outlasts a permit that was good
when it began. -/
theorem e_never_cuts_winter (y m Y : Nat)
    (hlive : key Y 12 20 ≤ key (expiryYear y m) 1 31) :
    key (Y + 1) 1 1 < key (expiryYear y m) 1 31 := by
  simp only [key] at *
  omega

/-- Every permit issued on or before January 28 of year `Y` (on day `d` of a
real month `m` of year `y`) expires on or before January 31 of `Y` under (e). -/
theorem e_issued_by_jan28 (y m d Y : Nat)
    (hm : 1 ≤ m ∧ m ≤ 12) (hi : key y m d ≤ key Y 1 28) :
    key (expiryYear y m) 1 31 ≤ key Y 1 31 := by
  by_cases h1 : m = 1 <;> simp only [expiryYear, h1, ite_true, ite_false, key] at hi ⊢
  · -- issued in January of year `y`: then `y ≤ Y`
    have hy : y ≤ Y := by
      apply Nat.le_of_not_lt
      intro hc
      have := Nat.mul_le_mul_right 10000 (Nat.succ_le_of_lt hc)
      omega
    exact Nat.add_le_add_right (Nat.add_le_add_right (Nat.mul_le_mul_right 10000 hy) _) _
  · -- issued in February or later of year `y`: then `y + 1 ≤ Y`
    have hy : y + 1 ≤ Y := by
      apply Nat.lt_of_not_le
      intro hc
      have := Nat.mul_le_mul_right 10000 hc
      omega
    exact Nat.add_le_add_right (Nat.add_le_add_right (Nat.mul_le_mul_right 10000 hy) _) _

/-- **The Lunar New Year period can straddle January 31.** The period of the
second (g)(4) includes both January 31 and February 1 when Lunar New Year falls
on February 1 to 5. With Lunar New Year on February 2, 2027 the period begins
January 28 and runs into February, while every permit good on January 28, 2027
(issued on or before it, in a real month) expires on or before January 31, 2027
(`e_issued_by_jan28`). So a holder who sells from the first day needs a second
permit to finish the period. -/
theorem lunar_period_can_straddle_expiry (y m d : Nat)
    (hm : 1 ≤ m ∧ m ≤ 12) (hi : key y m d ≤ key 2027 1 28) :
    gB4 .endOfDay { approvedLunar := true } { lunarNewYear := some (date 2027 2 2) }
        { date := date 2027 1 28 } = true ∧
    gB4 .endOfDay { approvedLunar := true } { lunarNewYear := some (date 2027 2 2) }
        { date := date 2027 2 1 } = true ∧
    key (expiryYear y m) 1 31 ≤ key 2027 1 31 :=
  ⟨by decide, by decide, e_issued_by_jan28 y m d 2027 hm hi⟩

-- A $20 fee is within (b); $20.01 is not.
example : b 20_00 = true ∧ b 20_01 = false := by decide
-- Bought February 1, 2026: good until January 31, 2027. Bought January 2, 2027:
-- expires 29 days later.
example : e (date 2026 2 1) = date 2027 1 31 := by decide
example : e (date 2027 1 2) = date 2027 1 31 := by decide
-- Issued on January 28, 2027: expires January 31, 2027, during the Lunar New Year period above.
example : e (date 2027 1 28) = date 2027 1 31 := by decide

/-! ### § 2154.251(a) and its grade -/

/-- Closer is never more lawful under (a)(1): for one protected place, a
violation at some distance stays a violation nearer in. -/
theorem a1_closer (c : Conduct) (f f' : Nat) (auth : Bool) (hf : f' ≤ f)
    (hv : a1 { c with protectedPlaces := [⟨f, auth⟩] } = true) :
    a1 { c with protectedPlaces := [⟨f', auth⟩] } = true := by
  cases auth <;> simp_all [a1, within]
  omega

/-- The same for (a)(2) and (a)(3). -/
theorem a2_a3_closer (c : Conduct) (f f' : Nat) (hf : f' ≤ f) :
    (a2 { c with feetToFuel := some f } = true → a2 { c with feetToFuel := some f' } = true) ∧
    (a3 { c with feetToFireworksSite := some f } = true →
      a3 { c with feetToFireworksSite := some f' } = true) := by
  simp only [a2, a3, within, Bool.and_eq_true, decide_eq_true_eq]
  constructor <;> intro ⟨h1, h2⟩ <;> exact ⟨h1, by omega⟩

/-- Authorization is "from that organization": a church's written consent does
not cover a school 300 feet away. -/
theorem one_authorization_does_not_cover_another :
    a1 { ignites := true, protectedPlaces := [⟨200, true⟩, ⟨300, false⟩] } = true ∧
    a1 { ignites := true, protectedPlaces := [⟨200, true⟩, ⟨300, true⟩] } = false := by decide

/-- **§ 2154.303(c) and a violation with no property damage.** Igniting
fireworks within 600 feet of a church, causing no damage and no injury: Class C
if "property damage in an amount of less than $200" includes none, Class B if
some damage is required. -/
theorem zero_damage_two_answers :
    c303 .a1 0 false = true ∧ c303Strict .a1 0 false = false ∧
    c303Strict .a1 50_00 false = true := by decide

/-- More damage never lowers the grade. -/
theorem grade303_monotone_damage (sub : Sub) (d d' : Nat) (inj : Bool) (h : d ≤ d') :
    grade303 sub d inj ≤ grade303 sub d' inj := by
  show (grade303 sub d inj).rank ≤ (grade303 sub d' inj).rank
  unfold grade303 c303
  repeat' split
  all_goals simp_all [Grade.rank]
  all_goals omega

/-! ### Worked cases -/

-- (a)(1) reaches only exploding or igniting: selling 10 feet from a church does not break it.
example : a1 { sellsAtRetail := true, protectedPlaces := [⟨10, false⟩] } = false := by decide
-- (a)(2) does: a stand 80 feet from a gas station pump.
example : a2 { sellsAtRetail := true, feetToFuel := some 80 } = true := by decide
-- (a)(7): a licensed special effects operator without fire officer approval.
example : a7 { proximateDisplay := true, specialEffectsOperator := true } = true := by decide
-- $199.99 of damage from (a)(3): Class C; $200: Class B; (a)(6) is never Class C.
example : grade303 .a3 199_99 false = .classC := by decide
example : grade303 .a3 200_00 false = .classB := by decide
example : grade303 .a6 0 false = .classB := by decide
-- New Year's Day statewide, harmonized reading; and May 3 needs the border and approval.
example : allowed {} {} { date := date 2027 1 1 } = true := by decide
example : allowed { milesFromBorder := 120, approvedMay := true } {} { date := date 2026 5 3 } = true := by decide
example : allowed { milesFromBorder := 151, approvedMay := true } {} { date := date 2026 5 3 } = false := by decide
-- Not to the public: no period helps.
example : allowed { approvedJune := true } {} { date := date 2026 7 1, toPublic := false } = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `allowedHarmonized`, `allowed`; see `two_gs_disagree_june`, `two_gs_disagree_lunar`. -/
def whichSubsectionG : OpenQuestion where
  sections := [(.OC, "2154.202"), (.GV, "311.025")]
  question := "§ 2154.202 prints two subsections (g), one listing June 14-19 and the other \
    the five days before Lunar New Year, each saying a holder may sell 'only during' its \
    own periods. Are both added periods allowed, or only one, and which?"
  assumed := "Both, harmonized under Gov't Code § 311.025(b) and (c): each (g) reenacts the \
    shared clauses and adds one period, and reenacted text is not irreconcilable with \
    another amendment's additions (`allowedHarmonized`)."

/-- `allowed`; see `startOfDay_would_drop_named_days`. -/
def midnightOn : OpenQuestion where
  sections := [(.OC, "2154.202")]
  question := "In § 2154.202(g) and (h), does a period 'ending at midnight on' a day \
    include that day (e.g. July 4, January 1)?"
  assumed := "Yes, as the text points: (g-1) begins at 12:01 a.m. on July 5, 2026, right \
    after (g)(2) ends at midnight on July 4, and the other reading would drop every named \
    day (`allowed` uses `Midnight.endOfDay`)."

/-- `g_1`, `allowed`; see `g_1_two_readings_of_1159`. -/
def july5ClockTimes : OpenQuestion where
  sections := [(.OC, "2154.202")]
  question := "Under § 2154.202(g-1), is a sale during the minute after 11:59 p.m. on \
    July 5, 2026 within the period 'ending at 11:59 p.m.', i.e. are the clock times minute \
    labels or instants?"
  assumed := "Minute labels: the period runs through the 11:59 p.m. minute (`g_1`), not \
    `g_1Instant`."

/-- `e`. -/
def permitExpiry : OpenQuestion where
  sections := [(.OC, "2154.202")]
  question := "Under § 2154.202(e), which January 31 does a permit expire on, in \
    particular one issued on January 31?"
  assumed := "The first January 31 on or after issue, so a permit issued on January 31 \
    expires that day (`e`)."

/-- `within`, `a1`, `a2`, `a3`. -/
def withinFeet : OpenQuestion where
  sections := [(.OC, "2154.251")]
  question := "Under § 2154.251(a)(1)-(3), is conduct exactly 600 (or 100) feet away \
    'within' that distance, and from what points is the distance measured?"
  assumed := "Exactly N feet is within (`within`); measurement is taken as a given fact."

/-- `c303`, `grade303`; see `zero_damage_two_answers`. -/
def zeroDamage : OpenQuestion where
  sections := [(.OC, "2154.303"), (.OC, "2154.251")]
  question := "Is a § 2154.251(a)(1)-(5) or (8) violation that causes no property damage \
    and no injury within § 2154.303(c) ('results in property damage in an amount of less \
    than $200'), making it Class C rather than Class B?"
  assumed := "Yes: no damage counts as less than $200 (`c303`), not `c303Strict`."

def whichSubsectionG_statute : StatuteAnswer whichSubsectionG where
  citation := "Tex. Gov't Code § 311.025(b)-(c); Tex. Occ. Code § 2154.202(g)"
  code := .GV
  sect := "311.025"
  words := "if amendments to the same statute are enacted at the same session of the legislature, one \
    amendment without reference to another, the amendments shall be harmonized, if possible, \
    so that effect may be given to each."
  holding := "Both (g)s are 2025 amendments of one subsection in a code to which chapter 311 applies. \
    Each adds one period to text it otherwise reenacts. § 311.025(c) says reenacted text is \
    not irreconcilable with another amendment's additions, so the 'only during' wording of \
    each does not cancel the other's added period. Both periods are allowed."
  changed := false

theorem midnightOn_settled : Settled midnightOn := sorry
theorem july5ClockTimes_settled : Settled july5ClockTimes := sorry
theorem permitExpiry_settled : Settled permitExpiry := sorry
theorem withinFeet_settled : Settled withinFeet := sorry
theorem zeroDamage_settled : Settled zeroDamage := sorry

end CaseLaw

end TxLaw.Rules.OC.FireworksSalePeriods
