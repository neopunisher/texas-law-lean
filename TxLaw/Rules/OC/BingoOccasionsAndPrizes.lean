import TxLaw.Rules.Core

/-!
# Occupations Code §§ 2001.419, 2001.420, 2001.502: bingo occasions, prize caps, prize fee

How often and how long bingo may be played (§ 2001.419), how much may be given
away on one occasion (§ 2001.420), and the five percent fee on cash prizes with
its split between the commission, the county, the municipality and the
organization's charitable fund (§ 2001.502). Written from the official text as
downloaded (current through 2025): types, then the text clause by clause, then
statements and proofs.

Times are minutes after midnight of the day an occasion begins. Money is in
cents. Money fields are `Nat`, not Core's `Cents`: the values are the same, but
`omega` does not unfold the `Cents` abbreviation on structure fields. Shares of
the prize fee are counted in quarters of the amount collected, the only
fractions § 2001.502(b) uses.

Left open by the words, and stated as theorems instead of settled quietly:

* § 2001.420(b)(2) excludes "bingo games that award individual prizes of $50 or
  less". Three readings: (i) a game is out only if every prize it awards is $50
  or less (this file, `S420.b2`); (ii) each prize of $50 or less is out,
  whatever else its game awards (`aggregatePrizeLevel`); (iii) a game is out if
  it awards any prize of $50 or less (`aggregateAny`). A game awarding $40 and
  $4,980 counts $5,020, $4,980 or $0 (`b2_readings_differ`). They agree on a
  game whose prizes all fall on one side of $50 (`readings_agree_unless_mixed`)
  and are ordered (iii) ≤ (ii) ≤ (i) (`readings_ordered`).
* § 2001.419(c) allows "a third bingo occasion" under a temporary license
  without saying whether "third" is the third in time (`c_third_readings_differ`).
* § 2001.502(b)(3) speaks of "neither the county or municipality"; a game held
  outside any municipality fits it only if the missing municipality counts as
  not having voted (`b3_narrow_reading_leaves_gap`).
* § 2001.502 sets five percent and quarter shares but no rounding to the cent;
  exact amounts can fall between cents (`fee_shares_not_whole_cents`). Rounding
  would come from the commission's rules for paying the fee (§ 2001.504(c)).

Not modelled: who holds a license or a temporary license, and the 12 or 48
temporary licenses of § 2001.103(c), (e); pull-tab accounting under
§ 2001.419(f); whether a door prize counts toward the § 2001.420(b) cap (the
text does not say); the pro rata deposit to members of a unit (§ 2001.431)
under § 2001.502(b)(3); a vote to discontinue the fee taken before November 1,
2019, which § 2001.502(c)'s second sentence does not address; quarterly
reporting and payment under § 2001.504. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.OC.BingoOccasionsAndPrizes

/-! ## 1. Types -/

/-- One bingo occasion. Times are minutes after midnight of the day it begins;
`stop` may pass `1440` if it runs past midnight. **A choice:** an occasion
belongs to the day it begins; § 2001.419(c) does not say. -/
structure Occasion where
  /-- Licensed start time. § 2001.419(b), (d)(2), (e) -/
  start : Nat
  /-- Licensed end time, "the conclusion of the bingo occasion". § 2001.419(b), (d)(2), (e) -/
  stop : Nat
  /-- Conducted under a temporary license (§ 2001.103), not a regular license. § 2001.419(a), (c) -/
  temporary : Bool := false
  /-- Announced separately from the other occasions at the premises that day. § 2001.419(d)(1) -/
  announcedSeparately : Bool := true
  deriving DecidableEq, Repr

/-- What is sold for an occasion. § 2001.419(d)(3) reaches only `card`;
§ 2001.419(e) reaches all three. -/
inductive SaleItem where
  /-- "bingo cards". § 2001.419(d)(3), (e) -/
  | card
  /-- "pull-tab bingo tickets". § 2001.419(e) -/
  | pullTab
  /-- "the use of card-minding devices". § 2001.419(e) -/
  | cardMinding
  deriving DecidableEq, Repr

/-- What a prize is. § 2001.502(a)(1), (d); § 2001.420(d). -/
inductive PrizeKind where
  /-- A "cash bingo prize". § 2001.502(a)(1). **A choice:** the text does not
  define "cash"; here it means money only, disjoint from the two kinds below,
  and there is no kind for cash equivalents (gift certificates, items with a
  cash price). On this encoding § 2001.502(d) excludes nothing (a)(1) does not
  already leave out; the canon against surplusage would give (d) work to do. -/
  | cash
  /-- "a merchandise prize ..., including a bingo card, a pull-tab bingo ticket,
  a bingo dauber, or other bingo merchandise". § 2001.502(d)(1) -/
  | merchandise
  /-- "the use of a card-minding device". § 2001.502(d)(2) -/
  | cardMindingUse
  /-- A ticket for a charitable raffle under Chapter 2002. § 2001.420(d) -/
  | raffleTicket
  deriving DecidableEq, Repr

/-- One prize. -/
structure Prize where
  /-- § 2001.502(a)(1), (d) -/
  kind : PrizeKind := .cash
  /-- What the prize is worth, in cents. § 2001.420(b), § 2001.502(a)(1) -/
  value : Nat
  /-- For a raffle ticket, "the cost to purchase the ticket". § 2001.420(d) -/
  ticketCost : Nat := 0
  deriving DecidableEq, Repr

/-- One bingo game on an occasion. -/
structure Game where
  /-- Pull-tab bingo (§ 2001.002). § 2001.420(b)(1) -/
  pullTab : Bool := false
  /-- The prizes it offers or awards. § 2001.420(b) -/
  prizes : List Prize := []
  deriving DecidableEq, Repr

/-- Where a bingo game is conducted, for § 2001.502(b)–(c). -/
structure Locale where
  /-- In "a county or municipality that was entitled to receive a portion of a
  bingo prize fee as of January 1, 2019". § 2001.502(b) -/
  entitled : Bool := false
  /-- The county "voted before November 1, 2019, to impose the prize fee". § 2001.502(b)(1)–(3) -/
  countyVoted : Bool := false
  /-- The location "is within the boundaries of a municipality". § 2001.502(b)(1)(A)–(B), (2) -/
  inMunicipality : Bool := false
  /-- That municipality voted before November 1, 2019, to impose the fee.
  Ignored when `inMunicipality` is false. § 2001.502(b)(1)(B), (2), (3) -/
  municipalityVoted : Bool := false
  /-- The county voted "on or after November 1, 2019, to discontinue the fee". § 2001.502(c) -/
  countyDiscontinued : Bool := false
  /-- The municipality voted on or after November 1, 2019, to discontinue the fee. § 2001.502(c) -/
  municipalityDiscontinued : Bool := false
  deriving DecidableEq, Repr

/-- Who receives the fee collected, in quarters of the amount collected. -/
structure Split where
  commission : Nat
  county : Nat
  municipality : Nat
  /-- "the general charitable fund of the organization" (or of a unit's members). -/
  charity : Nat
  deriving DecidableEq, Repr

def Split.total (s : Split) : Nat := s.commission + s.county + s.municipality + s.charity

/-! ## 2. The text, clause by clause -/

/-! ### § 2001.419: bingo occasions -/

/-- § 2001.419(a): "may not conduct more than three bingo occasions during a
calendar week under a regular license". `week` is one organization's occasions
in one calendar week; those under a temporary license are not counted. -/
def S419.a (week : List Occasion) : Bool :=
  (week.filter (fun o => !o.temporary)).length ≤ 3

/-- § 2001.419(b): "A bingo occasion may not exceed six hours." -/
def S419.b (o : Occasion) : Bool := o.start ≤ o.stop && o.stop ≤ o.start + 6 * 60

/-- § 2001.419(c): "No more than two bingo occasions ... at the same premises
during one day except that a third bingo occasion may be conducted under a
temporary license held by a licensed authorized organization at that premises".
`day` is every occasion at one premises on one day. Not modelled: who holds the
temporary license, and whether it is held at that premises.
**A choice:** the third may be any one of the three, so long as one is under a
temporary license; see `S419.cChronological` and `c_third_readings_differ`. -/
def S419.c (day : List Occasion) : Bool :=
  day.length ≤ 2 || (day.length == 3 && day.any (·.temporary))

/-- The other reading of (c): the occasion third in time must be the one under
a temporary license. `day` must be listed in order of start time. -/
def S419.cChronological : List Occasion → Bool
  | [_, _, o₃] => o₃.temporary
  | day => day.length ≤ 2

/-- § 2001.419(d)(1): when more than one occasion is held at the premises that
day, "the bingo occasions must be announced separately". -/
def S419.d1 (day : List Occasion) : Bool := day.length ≤ 1 || day.all (·.announcedSeparately)

/-- Two licensed times overlap. **A choice:** licensed times are half-open, so
an occasion ending at 12:00 and one starting at 12:00 do not overlap; the text
does not decide this. -/
def overlaps (x y : Occasion) : Bool := x.start < y.stop && y.start < x.stop

/-- § 2001.419(d)(2): "the licensed times may not overlap" (see `overlaps`). -/
def S419.d2 : List Occasion → Bool
  | [] => true
  | o :: os => os.all (fun p => !overlaps o p) && S419.d2 os

/-- § 2001.419(e): "Bingo cards, pull-tab bingo tickets, and the use of
card-minding devices ... may be sold ... at any time beginning one hour before
the bingo occasion and ending at the conclusion of the bingo occasion". A sale
at minute `t` for occasion `o`. -/
def S419.e (o : Occasion) (t : Nat) : Bool := o.start ≤ t + 60 && t ≤ o.stop

/-- § 2001.419(d)(3): "notwithstanding Subsection (e), bingo cards may be sold
during a bingo occasion [`p`] for play during a subsequent bingo occasion [`o`]
that is scheduled to begin at the same premises in not more than eight hours
after the sale of cards for the subsequent occasion begins". `salesBegin` is
when sales for `o` began; `t` is the sale in question. **A choice:** a
subsequent occasion starts at or after the earlier one ends (`p.stop ≤ o.start`);
for occasions of positive length this is the same as starting later once (d)(2)
holds (`subsequent_readings_agree`). -/
def S419.d3 (p o : Occasion) (salesBegin t : Nat) : Bool :=
  p.start ≤ t && t ≤ p.stop && p.stop ≤ o.start && salesBegin ≤ t
    && o.start ≤ salesBegin + 8 * 60

/-- A sale of `item` for `o`, one of the occasions `day` at its premises, is
allowed by (e), or, for bingo cards only and when there is more than one
occasion that day, by (d)(3). -/
def saleAllowed (day : List Occasion) (o : Occasion) (item : SaleItem) (salesBegin t : Nat) : Bool :=
  S419.e o t || (item == .card && 1 < day.length && day.any (fun p => S419.d3 p o salesBegin t))

/-- Licensed minutes in a list of occasions. -/
def minutes : List Occasion → Nat
  | [] => 0
  | o :: os => (o.stop - o.start) + minutes os

/-! ### § 2001.420: prizes -/

/-- § 2001.420(d): for a raffle ticket, "the bingo prize amount is the cost to
purchase the ticket"; for any other prize, its value. -/
def S420.d (p : Prize) : Nat :=
  match p.kind with
  | .raffleTicket => p.ticketCost
  | _ => p.value

/-- The prize amounts of a game, added. -/
def gameTotal : List Prize → Nat
  | [] => 0
  | p :: ps => S420.d p + gameTotal ps

/-- § 2001.420(b)(1): "pull-tab bingo" is left out of the cap. -/
def S420.b1 (g : Game) : Bool := g.pullTab

/-- § 2001.420(b)(2): "bingo games that award individual prizes of $50 or less"
are left out of the cap. **A choice:** the words exclude *games*, so a game is
left out only if every prize it awards is $50 or less (reading (i)). See
`S420.b2Any`, `aggregatePrizeLevel` and `b2_readings_differ`. -/
def S420.b2 (g : Game) : Bool := g.prizes.all (fun p => S420.d p ≤ 50_00)

/-- What a game adds to the § 2001.420(b) aggregate, reading (i). -/
def counted (g : Game) : Nat := if S420.b1 g || S420.b2 g then 0 else gameTotal g.prizes

/-- The aggregate value under § 2001.420(b), reading (i). -/
def aggregate : List Game → Nat
  | [] => 0
  | g :: gs => counted g + aggregate gs

/-- § 2001.420(b): "may not offer or award on a single bingo occasion prizes
with an aggregate value of more than $5,000". `games` is every game on the occasion. -/
def S420.b (games : List Game) : Bool := aggregate games ≤ 5_000_00

/-- Reading (ii) of (b)(2): each prize of $50 or less is left out, whatever
else its game awards. -/
def bigTotal : List Prize → Nat
  | [] => 0
  | p :: ps => (if 50_00 < S420.d p then S420.d p else 0) + bigTotal ps

/-- What a game adds on reading (ii). -/
def countedPrizeLevel (g : Game) : Nat := if S420.b1 g then 0 else bigTotal g.prizes

/-- The aggregate on reading (ii). -/
def aggregatePrizeLevel : List Game → Nat
  | [] => 0
  | g :: gs => countedPrizeLevel g + aggregatePrizeLevel gs

/-- Reading (iii) of (b)(2): a game that awards any prize of $50 or less is
left out whole. -/
def S420.b2Any (g : Game) : Bool := g.prizes.any (fun p => S420.d p ≤ 50_00)

/-- What a game adds on reading (iii). -/
def countedAny (g : Game) : Nat := if S420.b1 g || S420.b2Any g then 0 else gameTotal g.prizes

/-- The aggregate on reading (iii). -/
def aggregateAny : List Game → Nat
  | [] => 0
  | g :: gs => countedAny g + aggregateAny gs

/-- § 2001.420(c): no "door prize with a value of more than $250". -/
def S420.c (doorPrize : Nat) : Bool := doorPrize ≤ 250_00

/-! ### § 2001.502: the prize fee -/

/-- § 2001.502(a)(1): a fee is collected from "a person who wins a cash bingo
prize of more than $5". -/
def S502.a1 (p : Prize) : Bool := p.kind == .cash && 5_00 < p.value

/-- § 2001.502(a)(1): the fee is "five percent of the amount of the prize".
**A choice:** a fraction of a cent is dropped. § 2001.502 sets no rounding;
§ 2001.504(c) leaves "rules for the payment of the fee" to the commission. -/
def S502.a1Fee (p : Prize) : Nat := if S502.a1 p then p.value * 5 / 100 else 0

/-- § 2001.502(d)(1): the fee "does not apply to ... a merchandise prize". -/
def S502.d1 (p : Prize) : Bool := p.kind == .merchandise

/-- § 2001.502(d)(2): nor to "the use of a card-minding device awarded as a prize". -/
def S502.d2 (p : Prize) : Bool := p.kind == .cardMindingUse

/-- The fee on one prize: (a)(1), less the exclusions of (d). -/
def fee (p : Prize) : Nat := if S502.d1 p || S502.d2 p then 0 else S502.a1Fee p

/-- A municipality that voted, where the game is within one. -/
def muniVoted (l : Locale) : Bool := l.inMunicipality && l.municipalityVoted

/-- § 2001.502(b)(1)(A): the county voted and the location "is not within the
boundaries of a municipality": "50 percent ... to the county". -/
def S502.b1A (l : Locale) : Bool := l.countyVoted && !l.inMunicipality

/-- § 2001.502(b)(1)(B)(i): the county and the municipality voted: "50 percent
... in equal shares to the county and municipality". -/
def S502.b1Bi (l : Locale) : Bool := l.countyVoted && muniVoted l

/-- § 2001.502(b)(1)(B)(ii): the county voted, the municipality did not: "25
percent ... to the county" and the rest under (b)(3). -/
def S502.b1Bii (l : Locale) : Bool := l.countyVoted && l.inMunicipality && !l.municipalityVoted

/-- § 2001.502(b)(2): the county did not vote, the municipality did: "25
percent ... to the municipality" and the rest under (b)(3). -/
def S502.b2 (l : Locale) : Bool := !l.countyVoted && muniVoted l

/-- § 2001.502(b)(3): "neither the county or municipality ... voted": the
remainder to the charitable fund. **A choice:** outside any municipality, no
municipality voted, so (b)(3) applies; see `b3_narrow_reading_leaves_gap`. -/
def S502.b3 (l : Locale) : Bool := !l.countyVoted && !muniVoted l

/-- The narrower reading of (b)(3): a municipality must be there to not vote. -/
def S502.b3Narrow (l : Locale) : Bool := !l.countyVoted && l.inMunicipality && !l.municipalityVoted

/-- § 2001.502(a)(2) and (b), before (c): quarters of the amount collected.
Outside an entitled county or municipality, all of it to the commission; inside
one, "50 percent ... to the commission" and the rest by (b)(1)–(3). -/
def S502.bSplit (l : Locale) : Split :=
  if !l.entitled then ⟨4, 0, 0, 0⟩
  else if S502.b1A l then ⟨2, 2, 0, 0⟩
  else if S502.b1Bi l then ⟨2, 1, 1, 0⟩
  else if S502.b1Bii l then ⟨2, 1, 0, 1⟩
  else if S502.b2 l then ⟨2, 0, 1, 1⟩
  else ⟨2, 0, 0, 2⟩

/-- § 2001.502(c): after a vote on or after November 1, 2019, to discontinue,
"the fees to which the county or municipality ... was entitled before the vote"
are "deposited as provided by Subsection (b)(3)". -/
def S502.split (l : Locale) : Split :=
  let s := S502.bSplit l
  let cty := if l.countyDiscontinued then 0 else s.county
  let mun := if l.municipalityDiscontinued then 0 else s.municipality
  ⟨s.commission, cty, mun, s.charity + (s.county - cty) + (s.municipality - mun)⟩

/-- One share of `collected` cents, `q` quarters of it. **A choice:** a fraction
of a cent is dropped. The text sets no rounding; a rule would come from the
commission under § 2001.504(c). -/
def shareCents (collected q : Nat) : Nat := collected * q / 4

/-- Each recipient's whole cents of `collected`, on the rounding choice above. -/
def S502.splitCents (l : Locale) (collected : Nat) : Split :=
  let s := S502.split l
  ⟨shareCents collected s.commission, shareCents collected s.county,
   shareCents collected s.municipality, shareCents collected s.charity⟩

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.OC, "2001.419"), (.OC, "2001.420"), (.OC, "2001.502"), (.OC, "2001.002"),
   (.OC, "2001.103"), (.OC, "2001.431"), (.OC, "2001.504")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Occasions -/

-- (a): four occasions in a week, one under a temporary license, are within the
-- limit; four under the regular license are not.
example : let r : Occasion := { start := 0, stop := 60 }
    S419.a [{ r with temporary := true }, r, r, r] = true ∧ S419.a [r, r, r, r] = false := by decide

/-- One premises, one day: occasions that each keep to six hours (b) and number
no more than (c) allows give at most 18 licensed hours. -/
theorem day_at_most_18_hours (day : List Occasion) (hb : day.all S419.b = true)
    (hc : S419.c day = true) : minutes day ≤ 18 * 60 := by
  match day, hb, hc with
  | [], _, _ => simp [minutes]
  | [x], hb, _ =>
    simp [S419.b, minutes] at hb ⊢; omega
  | [x, y], hb, _ =>
    simp [S419.b, minutes] at hb ⊢; omega
  | [x, y, z], hb, _ =>
    simp [S419.b, minutes] at hb ⊢; omega
  | _ :: _ :: _ :: _ :: _, _, hc => simp [S419.c] at hc

/-- For two occasions of positive length whose licensed times do not overlap
((d)(2)), "subsequent" read as "starts later" and as "starts at or after the
other ends" agree. -/
theorem subsequent_readings_agree (p o : Occasion) (hp : p.start < p.stop)
    (ho : o.start < o.stop) (hd2 : overlaps p o = false) :
    p.start < o.start ↔ p.stop ≤ o.start := by
  simp only [overlaps, Bool.and_eq_false_iff, decide_eq_false_iff_not] at hd2
  omega

-- Back-to-back occasions, 8:00–12:00 and 12:00–16:00, do not overlap under (d)(2).
example : S419.d2 [{ start := 8 * 60, stop := 12 * 60 }, { start := 12 * 60, stop := 16 * 60 }]
    = true := by decide

/-- Every sale allowed by (e) or (d)(3) happens no more than eight hours before
the occasion it is for; under (e) alone the limit is one hour. -/
theorem sale_at_most_eight_hours_early (day : List Occasion) (o : Occasion) (item : SaleItem)
    (sb t : Nat) (h : saleAllowed day o item sb t = true) : o.start ≤ t + 8 * 60 := by
  simp only [saleAllowed, S419.e, S419.d3, Bool.or_eq_true, Bool.and_eq_true,
    decide_eq_true_eq, List.any_eq_true] at h
  rcases h with ⟨h1, _⟩ | ⟨_, p, _, ⟨⟨⟨⟨_, _⟩, _⟩, h4⟩, h5⟩⟩
  · omega
  · omega

/-- (d)(3) reaches sales (e) forbids, but only of bingo cards: during a
9:00–12:00 occasion, cards may be sold at 11:00 for a 14:00–18:00 occasion at
the same premises; pull-tab tickets may not. -/
theorem d3_reaches_beyond_e_for_cards_only :
    let p : Occasion := { start := 9 * 60, stop := 12 * 60 }
    let o : Occasion := { start := 14 * 60, stop := 18 * 60 }
    S419.e o (11 * 60) = false ∧ saleAllowed [p, o] o .card (11 * 60) (11 * 60) = true ∧
      saleAllowed [p, o] o .pullTab (11 * 60) (11 * 60) = false := by
  decide

/-- **"A third" occasion is not tied to an order.** A temporary-license occasion
in the morning followed by two regular ones: allowed if any one of three may be
the temporary one, not if it must be the third in time. -/
theorem c_third_readings_differ :
    let day : List Occasion :=
      [{ start := 8 * 60, stop := 12 * 60, temporary := true },
       { start := 13 * 60, stop := 17 * 60 }, { start := 18 * 60, stop := 22 * 60 }]
    S419.c day = true ∧ S419.cChronological day = false ∧ S419.d2 day = true := by
  decide

/-! ### Prizes -/

/-- Helper: prizes all of $50 or less add nothing on reading (ii). -/
theorem bigTotal_zero_of_small (ps : List Prize) (h : ps.all (fun p => S420.d p ≤ 50_00) = true) :
    bigTotal ps = 0 := by
  induction ps with
  | nil => rfl
  | cons p ps ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [bigTotal, ih h.2]
    split <;> omega

/-- Helper: prizes all over $50 count in full on reading (ii). -/
theorem bigTotal_eq_of_big (ps : List Prize) (h : ps.any (fun p => S420.d p ≤ 50_00) = false) :
    bigTotal ps = gameTotal ps := by
  induction ps with
  | nil => rfl
  | cons p ps ih =>
    simp only [List.any_cons, Bool.or_eq_false_iff, decide_eq_false_iff_not] at h
    simp only [bigTotal, gameTotal, ih h.2]
    split <;> omega

/-- Helper: counting only prizes over $50 never adds more than counting all. -/
theorem bigTotal_le (ps : List Prize) : bigTotal ps ≤ gameTotal ps := by
  induction ps with
  | nil => exact Nat.le_refl _
  | cons p ps ih => simp only [bigTotal, gameTotal]; split <;> omega

/-- **(b)(2) gives three answers.** One game awards $40 and $4,980. On reading
(i) it is not a game "that award[s] individual prizes of $50 or less", so
$5,020 counts and the cap is broken; on (ii) only $4,980 counts; on (iii) the
game awards a prize of $50 or less and nothing counts. -/
theorem b2_readings_differ :
    let gs : List Game := [{ prizes := [{ value := 40_00 }, { value := 4_980_00 }] }]
    aggregate gs = 5_020_00 ∧ S420.b gs = false ∧
      aggregatePrizeLevel gs = 4_980_00 ∧ aggregateAny gs = 0 := by
  simp [S420.b, aggregate, counted, S420.b1, S420.b2, gameTotal, aggregatePrizeLevel,
    countedPrizeLevel, bigTotal, aggregateAny, countedAny, S420.b2Any, S420.d]

/-- The three readings agree on any game whose prizes all fall on one side of
$50; they part only on games that mix small and large prizes. -/
theorem readings_agree_unless_mixed (g : Game)
    (h : S420.b2 g = true ∨ S420.b2Any g = false) :
    countedPrizeLevel g = counted g ∧ countedAny g = counted g := by
  rcases g with ⟨pt, _ | ⟨q, qs⟩⟩
  · simp [countedPrizeLevel, counted, countedAny, bigTotal, gameTotal]
  · rcases h with h | h
    · have h0 := bigTotal_zero_of_small _ h
      simp only [S420.b2, List.all_cons, Bool.and_eq_true] at h
      simp_all [countedPrizeLevel, counted, countedAny, S420.b1, S420.b2, S420.b2Any]
    · have he := bigTotal_eq_of_big _ h
      simp only [S420.b2Any, List.any_cons, Bool.or_eq_false_iff] at h
      simp at h
      have hq : (S420.d q ≤ 50_00) ↔ False := ⟨fun _ => by omega, False.elim⟩
      have hqs : (∃ x, x ∈ qs ∧ S420.d x ≤ 50_00) ↔ False :=
        ⟨fun ⟨x, hx, hle⟩ => by have := h.2 x hx; omega, False.elim⟩
      simp [countedPrizeLevel, counted, countedAny, S420.b1, S420.b2, S420.b2Any, he, hq, hqs]

/-- The readings are ordered: (iii) is never stricter than (ii), and (ii) never
stricter than (i), the reading this file uses. -/
theorem readings_ordered (gs : List Game) :
    aggregateAny gs ≤ aggregatePrizeLevel gs ∧ aggregatePrizeLevel gs ≤ aggregate gs := by
  induction gs with
  | nil => exact ⟨Nat.le_refl _, Nat.le_refl _⟩
  | cons g gs ih =>
    simp only [aggregateAny, aggregatePrizeLevel, aggregate]
    have h1 : countedAny g ≤ countedPrizeLevel g := by
      unfold countedAny countedPrizeLevel
      cases hb : S420.b1 g
      · cases ha : S420.b2Any g
        · simp [bigTotal_eq_of_big g.prizes ha]
        · simp
      · simp
    have h2 : countedPrizeLevel g ≤ counted g := by
      unfold countedPrizeLevel counted
      have hle := bigTotal_le g.prizes
      cases hb : S420.b1 g
      · cases h2 : S420.b2 g
        · simp [hle]
        · simp [bigTotal_zero_of_small g.prizes h2]
      · simp
    omega

/-- Pull-tab games never count toward the cap. (b)(1) -/
theorem pull_tab_never_counts (g : Game) (gs : List Game) (h : g.pullTab = true) :
    aggregate (g :: gs) = aggregate gs := by
  simp [aggregate, counted, S420.b1, h]

/-- On reading (ii), adding a prize of $50 or less to a game never changes the
aggregate. -/
theorem small_prize_never_counts_prizeLevel (p : Prize) (g : Game) (gs : List Game)
    (h : S420.d p ≤ 50_00) :
    aggregatePrizeLevel ({ g with prizes := p :: g.prizes } :: gs) = aggregatePrizeLevel (g :: gs) := by
  have : ¬ 50_00 < S420.d p := by omega
  cases hpt : g.pullTab <;> simp [aggregatePrizeLevel, countedPrizeLevel, S420.b1, bigTotal, this, hpt]

-- A raffle ticket for a $30,000 truck that costs $50 to buy is a $50 prize (420(d)),
-- so a game awarding only such tickets is outside the cap.
example : aggregate [{ prizes := [{ kind := .raffleTicket, value := 30_000_00, ticketCost := 50_00 }] }]
    = 0 := by simp [aggregate, counted, S420.b1, S420.b2, S420.d]

-- Exactly $5,000 is allowed; one cent more is not. A $250 door prize is allowed; $250.01 is not.
example : S420.b [{ prizes := [{ value := 5_000_00 }] }] = true ∧
    S420.b [{ prizes := [{ value := 5_000_01 }] }] = false := by
  simp [S420.b, aggregate, counted, S420.b1, S420.b2, gameTotal, S420.d]
example : S420.c 250_00 = true ∧ S420.c 250_01 = false := by decide

/-! ### The fee -/

/-- A prize of $5 or less pays no fee. -/
theorem five_dollars_pays_no_fee (p : Prize) (h : p.value ≤ 5_00) : fee p = 0 := by
  have : ¬ 5_00 < p.value := by omega
  simp [fee, S502.a1Fee, S502.a1, this]

/-- The fee never exceeds five percent of the prize. -/
theorem fee_at_most_five_percent (p : Prize) : fee p * 20 ≤ p.value := by
  unfold fee S502.a1Fee
  repeat' split
  all_goals omega

/-- The $5 line is a cliff: the winner of $5.01 keeps less than the winner of
$5.00 keeps (with or without the fraction of a cent). A consequence of "more
than $5", not a gap. -/
theorem fee_cliff :
    (5_01 : Nat) - fee { value := 5_01 } < 5_00 - fee { value := 5_00 } := by
  simp [fee, S502.d1, S502.d2, S502.a1Fee, S502.a1]

-- $100 cash prize: $5 fee. A $500 television: none.
example : fee { value := 100_00 } = 5_00 := by simp [fee, S502.d1, S502.d2, S502.a1Fee, S502.a1]
example : fee { kind := .merchandise, value := 500_00 } = 0 := by simp [fee, S502.d1]

/-! ### The split -/

/-- Where (b) applies, exactly one of (b)(1)(A), (1)(B)(i), (1)(B)(ii), (2), (3)
applies: no gap and no overlap, given the choice made in `S502.b3`. -/
theorem b_exactly_one (l : Locale) :
    ([S502.b1A l, S502.b1Bi l, S502.b1Bii l, S502.b2 l, S502.b3 l].filter id).length = 1 := by
  rcases l with ⟨e, cv, im, mv, cd, md⟩
  cases cv <;> cases im <;> cases mv <;> rfl

/-- On the narrower reading of (b)(3), a game in an entitled county that did
not vote, outside any municipality, falls under none of (b)(1)–(3). Read
naturally, "neither ... voted" covers it; this file so reads it. -/
theorem b3_narrow_reading_leaves_gap :
    ∃ l : Locale, l.entitled = true ∧
      [S502.b1A l, S502.b1Bi l, S502.b1Bii l, S502.b2 l, S502.b3Narrow l].all (· = false) :=
  ⟨{ entitled := true }, by decide⟩

/-- The shares always make up the whole fee collected: four quarters. -/
theorem shares_sum_to_fee (l : Locale) : (S502.split l).total = 4 := by
  rcases l with ⟨e, cv, im, mv, cd, md⟩
  cases e <;> cases cv <;> cases im <;> cases mv <;> cases cd <;> cases md <;> decide

/-- The commission always gets at least half. -/
theorem commission_at_least_half (l : Locale) : 2 ≤ (S502.split l).commission := by
  rcases l with ⟨e, cv, im, mv, cd, md⟩
  cases e <;> cases cv <;> cases im <;> cases mv <;> cases cd <;> cases md <;> decide

/-- In whole cents, the shares add up to the amount collected whenever it
divides into quarters. -/
theorem shares_sum_in_cents (l : Locale) (collected : Nat) (h : collected % 4 = 0) :
    (S502.splitCents l collected).total = collected := by
  rcases l with ⟨e, cv, im, mv, cd, md⟩
  cases e <;> cases cv <;> cases im <;> cases mv <;> cases cd <;> cases md <;>
    simp [S502.splitCents, S502.split, S502.bSplit, S502.b1A, S502.b1Bi, S502.b1Bii,
      S502.b2, muniVoted, Split.total, shareCents] <;> omega

/-- An entitled place inside a city, where county and city both voted before
November 1, 2019. -/
def bothVoted : Locale :=
  { entitled := true, countyVoted := true, inMunicipality := true, municipalityVoted := true }

/-- **No rounding rule in § 2001.502.** Five percent of a $5.01 cash prize is
25.05 cents, not a whole number of cents; and where county and city both voted,
the county's and the city's exact quarter of a 25-cent fee (6.25 cents) is not
whole either. § 2001.504(c) has the commission adopt rules for paying the fee,
which is where rounding would be set. As a consequence of this file's own
choice to drop fractions (`shareCents`), the floored shares of 25 cents add to 24. -/
theorem fee_shares_not_whole_cents :
    S502.a1 { value := 5_01 } = true ∧ (5_01 * 5) % 100 ≠ 0 ∧
      (25 * (S502.split bothVoted).county) % 4 ≠ 0 ∧
      (25 * (S502.split bothVoted).municipality) % 4 ≠ 0 ∧
      (S502.splitCents bothVoted 25).total = 24 := by
  decide

/-- A county that discontinues the fee on or after November 1, 2019, gets
nothing; its share goes to the charitable fund. (c) -/
theorem discontinued_county_gets_nothing (l : Locale) (h : l.countyDiscontinued = true) :
    (S502.split l).county = 0 := by
  simp [S502.split, h]

-- County and city both voted: half to the commission, a quarter each to county and city;
-- after the city discontinues, its quarter goes to the charitable fund.
example : S502.split bothVoted = ⟨2, 1, 1, 0⟩ ∧
    S502.split { bothVoted with municipalityDiscontinued := true } = ⟨2, 1, 0, 1⟩ := by decide
-- A pre-2019 county vote alone does not bring (b) in: outside an entitled county
-- or municipality the commission takes all.
example : S502.split { entitled := false, countyVoted := true } = ⟨4, 0, 0, 0⟩ := by decide
-- $100 collected, county voted, outside any city: $50 to the commission, $50 to the county.
example : S502.splitCents { entitled := true, countyVoted := true } 100_00 = ⟨50_00, 50_00, 0, 0⟩ := by
  decide

namespace CaseLaw

/-- `Occasion` and every per-day test (`S419.c`, `S419.d1`, `S419.d2`) depend on this. -/
def dayOfOccasion : OpenQuestion where
  sections := [(.OC, "2001.419")]
  question := "For § 2001.419(c) and (d), \"during one day\" and \"on the same day\": does an \
    occasion that runs past midnight belong to the day it begins, the day it ends, or both?"
  assumed := "The day it begins (`Occasion`, times counted from midnight of that day)."

/-- `S419.c` depends on this; `S419.cChronological` and `c_third_readings_differ` show the other reading. -/
def whichOccasionIsThird : OpenQuestion where
  sections := [(.OC, "2001.419")]
  question := "Under § 2001.419(c), must \"a third bingo occasion\" conducted under a temporary \
    license be the third in time that day, or may any one of three occasions be the temporary one?"
  assumed := "Any one of the three may be under the temporary license (`S419.c`), not only the \
    last in time (`S419.cChronological`)."

/-- `overlaps` and `S419.d2` depend on this. -/
def backToBackOverlap : OpenQuestion where
  sections := [(.OC, "2001.419")]
  question := "Under § 2001.419(d)(2), \"the licensed times may not overlap\": do an occasion \
    licensed to end at 12:00 and one licensed to start at 12:00 overlap?"
  assumed := "No: licensed times are half-open intervals, so back-to-back occasions do not \
    overlap (`overlaps`, `S419.d2`)."

/-- `S420.b2`, `counted`, `aggregate`, `S420.b` depend on this; `b2_readings_differ` shows the alternatives. -/
def individualPrizesExclusion : OpenQuestion where
  sections := [(.OC, "2001.420")]
  question := "Under § 2001.420(b)(2), which excludes \"bingo games that award individual prizes of \
    $50 or less\" from the $5,000 cap, is a game that awards both a $50-or-less prize and a larger \
    prize excluded whole, counted whole, or counted only for its prizes over $50?"
  assumed := "Counted whole: a game is excluded only if every prize it awards is $50 or less \
    (`S420.b2`, `aggregate`), not per prize (`aggregatePrizeLevel`) or on any small prize \
    (`S420.b2Any`, `aggregateAny`)."

/-- `PrizeKind.cash`, `S502.a1`, `fee` depend on this. -/
def cashPrizeMeaning : OpenQuestion where
  sections := [(.OC, "2001.502")]
  question := "Does a \"cash bingo prize\" in § 2001.502(a)(1) include cash equivalents such as \
    gift certificates, and if not, what work does the § 2001.502(d) exclusion of merchandise and \
    card-minding-device prizes do?"
  assumed := "Cash means money only (`PrizeKind.cash`); cash equivalents are not modelled, so \
    (d) (`S502.d1`, `S502.d2`) excludes nothing (a)(1) does not already exclude."

/-- `S502.a1Fee`, `shareCents`, `S502.splitCents` depend on this; `fee_shares_not_whole_cents` shows the gap. -/
def feeRounding : OpenQuestion where
  sections := [(.OC, "2001.502"), (.OC, "2001.504")]
  question := "§ 2001.502(a)(1) sets a fee of five percent and (b) splits it into 25 and 50 percent \
    shares, but neither says how amounts that fall between whole cents are rounded. How are they?"
  assumed := "Fractions of a cent are dropped, both in the fee (`S502.a1Fee`) and in each share \
    (`shareCents`), pending any commission rule under § 2001.504(c)."

/-- `S502.b3` and `S502.bSplit` depend on this; `b3_narrow_reading_leaves_gap` shows the other reading. -/
def b3OutsideMunicipality : OpenQuestion where
  sections := [(.OC, "2001.502")]
  question := "In an entitled county that did not vote to impose the fee, for a game outside any \
    municipality, does § 2001.502(b)(3) (\"neither the county or municipality ... voted\") apply, \
    sending the remainder to the charitable fund, when no municipality exists to have not voted?"
  assumed := "Yes: a missing municipality counts as not having voted, so (b)(3) applies \
    (`S502.b3`), not the narrower `S502.b3Narrow`."

theorem dayOfOccasion_settled : Settled dayOfOccasion := sorry
theorem whichOccasionIsThird_settled : Settled whichOccasionIsThird := sorry
theorem backToBackOverlap_settled : Settled backToBackOverlap := sorry
theorem individualPrizesExclusion_settled : Settled individualPrizesExclusion := sorry
theorem cashPrizeMeaning_settled : Settled cashPrizeMeaning := sorry
theorem feeRounding_settled : Settled feeRounding := sorry
theorem b3OutsideMunicipality_settled : Settled b3OutsideMunicipality := sorry

end CaseLaw

end TxLaw.Rules.OC.BingoOccasionsAndPrizes
