import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 32, Sec 17: alcoholic beverages in county parks

Sec 17 of the park rules (Order of 8-11-2015): "No person shall possess or
consume an alcoholic beverage in a park, except in compliance with the special
conditions and restrictions noted below", followed by a table of parks and
areas, each with one or more lettered conditions, and eight unlettered
paragraphs. Written from the text in `data/derived/harris/text.jsonl`, in
three passes as in `TxLaw.Rules.Theft`.

**Reading the letters.** The paragraphs after the table carry no letters in the
source. They are read here as conditions (a)–(h) in the order printed, which
fits every use in the table (e.g. Precinct 3's pavilions (b) carry the $125
deposit, its community centers (c) the hourly fee, Precinct 4's pavilions (h)
the Release and Indemnity form). This is a choice the text does not make.

Money is in cents, durations in hours.

Findings stated as theorems rather than settled silently:
* Condition (g) is only "Contact the community center director or park
  reservationist for rental information"; it imposes nothing. Doss Park's
  Mangum Howell, listed with (g) alone, therefore has no condition at all
  (`doss_park_unconditional`).
* Condition (c) says damage "shall be deducted from the deposit" but never
  requires a deposit (`c_requires_no_deposit`).
* Condition (e) is about "the baseball complex" and youth league games, yet it
  is assigned to Finnigan Park's *Sports Complex*, while Lincoln Park's
  *Baseball complex* gets (a) (f) and so no youth-game ban
  (`lincoln_baseball_no_youth_ban`).
* Condition (a) requires "the appropriate user fee" and "the appropriate
  deposit" without amounts; these are parameters (`Schedule`).
* "one (1) per 1-100 individuals" is read as one officer per 100 or part of
  100; (h) doubles it (`h_doubles_officers`).
* Gene Green Park is listed with no area: read as the whole park.

Not modelled: who decides the damage amount beyond the arithmetic of the
deposit refund; the content of concession agreements or rental contracts.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.ParksAlcohol

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The lettered conditions. -/
inductive Cond where
  | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

/-- A row of the table. -/
structure Entry where
  precinct : Nat
  park : String
  /-- Area within the park; `""` where the table gives none. -/
  area : String
  conds : List Cond
  deriving DecidableEq, Repr

/-- Amounts the text leaves to someone else: condition (a)'s "appropriate user
fee" and "appropriate deposit", set by the County outside these rules. -/
structure Schedule where
  /-- (a) user fee, cents. -/
  userFeeA : Nat
  /-- (a) deposit, cents. -/
  depositA : Nat
  deriving DecidableEq, Repr

/-- What the conditions ask about one use of a facility. -/
structure Use where
  reserved : Bool := false
  /-- User fee paid, cents. -/
  feePaid : Nat := 0
  /-- Deposit furnished, cents. -/
  deposit : Nat := 0
  /-- Hours of use (for condition (c)'s fee). -/
  hours : Nat := 0
  /-- Individuals attending. -/
  attendees : Nat := 0
  /-- Uniformed Texas certified peace officers employed and paid for the
  reserved period. -/
  officers : Nat := 0
  /-- A youth league game is in progress (condition (e)). -/
  youthGame : Bool := false
  /-- Authorized in a concessionaire's agreement or rental contract, or
  approved by Commissioners Court (condition (f)). -/
  contractOrCourt : Bool := false
  /-- A signed "Release and Indemnity" form (condition (h)). -/
  releaseSigned : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- The table, as printed. -/
def table : List Entry :=
  [ ⟨1, "Christia Adair Park", "Barbecue pavilions", [.a, .f]⟩,
    ⟨1, "Christia Adair Park", "Community building", [.a, .f]⟩,
    ⟨1, "Tom Bass Park, Section I", "Barbecue pavilions", [.a, .f]⟩,
    ⟨1, "Tom Bass Park, Section I", "Arts Pavilion", [.f, .h]⟩,
    ⟨1, "Tom Bass Park, Section II", "Clear Creek Golf Course", [.f]⟩,
    ⟨1, "Tom Bass Park, Section III", "Barbecue pavilions", [.a, .f]⟩,
    ⟨1, "Tom Bass Park, Section III", "Community building", [.g, .f]⟩,
    ⟨1, "Frankie Carter Park", "Barbecue pavilions", [.a, .f]⟩,
    ⟨1, "Challenger 7 Park", "Barbecue pavilions", [.a, .f]⟩,
    ⟨1, "Alexander Deussen Park", "Barbecue pavilions/shelters", [.a, .f]⟩,
    ⟨1, "Alexander Deussen Park", "Community building", [.g, .f]⟩,
    ⟨1, "Finnigan Park", "Sports Complex", [.e, .f]⟩,
    ⟨1, "Finnigan Park", "Community building", [.g, .f]⟩,
    ⟨1, "Barbara Jordan Park", "Community building", [.a, .f]⟩,
    ⟨1, "El Franco Lee Park", "Barbecue pavilion", [.a, .f]⟩,
    ⟨1, "El Franco Lee Park", "Community Center", [.g, .f]⟩,
    ⟨1, "Lincoln Park", "Community building", [.g, .f]⟩,
    ⟨1, "Lincoln Park", "Baseball complex", [.a, .f]⟩,
    ⟨1, "Gene Green Park", "", [.a, .f]⟩,
    ⟨2, "Leon Grayson Community Center/Baldree Buildings", "Community center", [.f, .g]⟩,
    ⟨2, "Highlands Park", "Highlands Community Center/San Jacinto Center", [.f, .g]⟩,
    ⟨2, "Edna Mae Washington Park", "J.D. Walker Community Center", [.f, .g]⟩,
    ⟨2, "Riley Chambers Park", "Riley Chambers Community Center/Barrett Station", [.f, .g]⟩,
    ⟨2, "North Shore Rotary Pavilion", "Pavilion", [.f, .g]⟩,
    ⟨2, "Clear Lake Park", "Landolt Pavilion", [.f, .g]⟩,
    ⟨2, "Clear Lake Park", "White Top Pavilion", [.f, .g]⟩,
    ⟨2, "Clear Lake Park", "Meeting Room", [.f, .g]⟩,
    ⟨2, "Clear Lake Park", "Bay Area Rowing Club", [.f, .g]⟩,
    ⟨2, "Clear Lake Park", "Bay Area Community Center", [.f, .g]⟩,
    ⟨2, "East Harris County Activity Center", "Community Center", [.f, .g]⟩,
    ⟨2, "V. V. Ramsey Center/ Flukinger Center", "Community Centers", [.f, .g]⟩,
    ⟨2, "Bill Crowley Park", "Picnic Area", [.d, .f]⟩,
    ⟨3, "Alief Amity Park", "Pavilion", [.b]⟩,
    ⟨3, "Bayland Park", "Pavilion", [.b]⟩,
    ⟨3, "Bayland Park", "Community Center", [.c]⟩,
    ⟨3, "Bear Creek Pioneers Park", "Pavilions", [.b]⟩,
    ⟨3, "Bear Creek Pioneers Park", "Community Center", [.c]⟩,
    ⟨3, "Bear Creek Pioneers Park", "Golf Course (Bear Creek Golf World)", [.f]⟩,
    ⟨3, "Bear Creek Pioneers Park", "Houston Farm & Ranch Club Pavilions", [.b]⟩,
    ⟨3, "George Bush Park", "Pavilions", [.b]⟩,
    ⟨3, "George Bush Park", "Shooting Range (American Shooting Centers, Inc.)", [.f]⟩,
    ⟨3, "Tracy Gee Community Center", "Community Building", [.c]⟩,
    ⟨3, "Katy Park", "Pavilion", [.b]⟩,
    ⟨3, "New Kentucky Park", "Pavilion", [.b]⟩,
    ⟨3, "Hockley Park", "Hockley Community Center", [.c]⟩,
    ⟨3, "Mary Jo Peckham Park", "Pavilion", [.b]⟩,
    ⟨4, "Cypresswood Golf Course", "Cypresswood Golf Club", [.f]⟩,
    ⟨4, "Dennis Johnston Park", "Big Stone Lodge", [.f, .g]⟩,
    ⟨4, "Spring Creek Park", "Pavilions", [.h]⟩,
    ⟨4, "Doss Park", "Mangum Howell", [.g]⟩,
    ⟨4, "Mercer Botanic Gardens", "Botanical Information Center", [.f]⟩,
    ⟨4, "Burroughs Park", "Pavilion", [.h]⟩ ]

/-- "one (1) per 1-100 individuals": one officer for each 100 or part of 100.
Choice: at least one even with no attendees counted. -/
def officersPer100 (attendees : Nat) : Nat := max 1 ((attendees + 99) / 100)

/-- Condition (h): "two (2) per 1-100 individuals". -/
def officersH (attendees : Nat) : Nat := 2 * officersPer100 attendees

/-- Condition (b): "a deposit of $125". -/
def depositB : Nat := 125_00

/-- Condition (c): "a user fee of $100.00 for the first 4 hours plus $20 an
hour up to 8 hours or the time the community center building closes".
Choice: hours past 8 are not charged (and not allowed, see `cHoursOk`). -/
def feeC (hours : Nat) : Nat := 100_00 + 20_00 * (min hours 8 - 4)

/-- Condition (c): use ends at 8 hours or at closing, whichever is first.
`hoursToClosing` is how long the building stays open after the start. -/
def cHoursOk (hours hoursToClosing : Nat) : Bool := hours ≤ min 8 hoursToClosing

/-- Each condition met? -/
def Cond.met (s : Schedule) (u : Use) : Cond → Bool
  /- (a): reservation, the appropriate user fee and deposit, officers. -/
  | .a => u.reserved && s.userFeeA ≤ u.feePaid && s.depositA ≤ u.deposit &&
      officersPer100 u.attendees ≤ u.officers
  /- (b): reservation, $125 deposit, officers. -/
  | .b => u.reserved && depositB ≤ u.deposit && officersPer100 u.attendees ≤ u.officers
  /- (c): reservation, the hourly fee, officers. -/
  | .c => u.reserved && feeC u.hours ≤ u.feePaid && officersPer100 u.attendees ≤ u.officers
  /- (d): the person using the area employs officers. -/
  | .d => officersPer100 u.attendees ≤ u.officers
  /- (e): none during youth league games; otherwise officers. -/
  | .e => !u.youthGame && officersPer100 u.attendees ≤ u.officers
  /- (f): concession agreement, rental contract, or Commissioners Court. -/
  | .f => u.contractOrCourt
  /- (g): "Contact the community center director or park reservationist for
  rental information" – no condition. -/
  | .g => true
  /- (h): reservation, signed Release and Indemnity, two officers per 100. -/
  | .h => u.reserved && u.releaseSigned && officersH u.attendees ≤ u.officers

/-- Sec 17: alcohol may be possessed or consumed in the listed area only if
every condition of its row is met; anywhere else, never. -/
def mayDrink (s : Schedule) (u : Use) (park area : String) : Bool :=
  table.any fun e => e.park == park && e.area == area && e.conds.all (Cond.met s u)

/-- Conditions (a), (b) and (c): the deposit is kept for cleanup and damage
"the Superintendent shall determine", and "the balance, if any, shall be
refunded". -/
def refund (deposit damage : Nat) : Nat := deposit - damage

/-- Condition (h): damage is recovered by the County Attorney from the person
who reserved – the whole amount, there being no deposit. -/
def recoveredByCountyAttorney (damage : Nat) : Nat := damage

/-! ## 3. Statements and proofs -/

/-- The table has 52 rows. -/
theorem table_rows : table.length = 52 := by decide

/-- Every row has at least one condition. -/
theorem every_row_conditioned : table.all (fun e => !e.conds.isEmpty) = true := by decide

/-- **Doss Park's Mangum Howell is unconditional**: its only condition is (g),
which imposes nothing, so anyone may drink there with no reservation, fee or
officer. -/
theorem doss_park_unconditional (s : Schedule) (u : Use) :
    mayDrink s u "Doss Park" "Mangum Howell" = true := by
  simp [mayDrink, table, Cond.met]

/-- (g) never matters: it is met by every use. -/
theorem g_imposes_nothing (s : Schedule) (u : Use) : Cond.met s u .g = true := rfl

/-- **(c) requires no deposit**, though it speaks of deducting from one. -/
theorem c_requires_no_deposit (s : Schedule) :
    Cond.met s { reserved := true, feePaid := 100_00, hours := 4, attendees := 50,
                 officers := 1, deposit := 0 } .c = true := by
  simp [Cond.met, feeC, officersPer100]

/-- **Lincoln Park's baseball complex has no youth-game ban**: (e) is not on
its row. With a contract and the fee, deposit and officer, alcohol is allowed
during a youth game there, but never at Finnigan Park's Sports Complex. -/
theorem lincoln_baseball_no_youth_ban :
    let s : Schedule := { userFeeA := 50_00, depositA := 100_00 }
    let u : Use := { reserved := true, feePaid := 50_00, deposit := 100_00, attendees := 80,
                     officers := 1, youthGame := true, contractOrCourt := true }
    mayDrink s u "Lincoln Park" "Baseball complex" = true ∧
    mayDrink s u "Finnigan Park" "Sports Complex" = false := by decide

/-- (h) needs exactly twice the officers of the other conditions. -/
theorem h_doubles_officers (n : Nat) : officersH n = 2 * officersPer100 n := rfl

/-- (c)'s fee: $100 up to four hours, $180 at eight, never more. -/
theorem feeC_values : feeC 0 = 100_00 ∧ feeC 4 = 100_00 ∧ feeC 5 = 120_00 ∧
    feeC 8 = 180_00 ∧ feeC 12 = 180_00 := by decide

theorem feeC_bounds (h : Nat) : 100_00 ≤ feeC h ∧ feeC h ≤ 180_00 := by
  unfold feeC; omega

/-- A park not in the table never allows alcohol. -/
theorem unlisted_park_dry (s : Schedule) (u : Use) :
    mayDrink s u "Jones Park" "Pavilion" = false := by
  simp [mayDrink, table]

/-- Wherever (f) applies, a Commissioners Court approval or contract is
indispensable. -/
theorem f_indispensable (s : Schedule) (u : Use) (park area : String)
    (hf : ∀ e ∈ table, e.park = park → e.area = area → Cond.f ∈ e.conds)
    (hc : u.contractOrCourt = false) : mayDrink s u park area = false := by
  unfold mayDrink
  rw [List.any_eq_false]
  intro e he hall
  simp only [Bool.and_eq_true, beq_iff_eq] at hall
  obtain ⟨⟨hp, ha⟩, hall⟩ := hall
  have hm := (List.all_eq_true.mp hall) .f (hf e he hp ha)
  simp [Cond.met, hc] at hm

/-- The refund never exceeds the deposit, and is all of it if there is no damage. -/
theorem refund_le (d x : Nat) : refund d x ≤ d ∧ refund d 0 = d := by
  unfold refund; omega

/-- Precinct 3 pavilions: a 150-person party with a reservation, $125 deposit
and two officers may drink; with one officer it may not. -/
example : mayDrink { userFeeA := 0, depositA := 0 }
    { reserved := true, deposit := 125_00, attendees := 150, officers := 2 }
    "Bayland Park" "Pavilion" = true := by decide
example : mayDrink { userFeeA := 0, depositA := 0 }
    { reserved := true, deposit := 125_00, attendees := 150, officers := 1 }
    "Bayland Park" "Pavilion" = false := by decide
-- Spring Creek Park pavilions, 150 people under (h): four officers.
example : officersH 150 = 4 := by decide
-- A six-hour rental of Hockley Community Center costs $140.
example : feeC 6 = 140_00 := by decide

/-! ### Citations -/

def countyCites : List (Nat × String) :=
  [(32, "Sec_17_Special_Conditions/Restrictions_Pertaining_To_The_Use_And_Consumption_Of_Alcoholic_Beverages")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.ParksAlcohol
