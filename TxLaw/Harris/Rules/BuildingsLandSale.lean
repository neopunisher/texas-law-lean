import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 40, Subchapter 40G: public sale of real property

The *Order Designating Space for Real Property Sales at the Bayou City Event
Center* (Order of 8/8/2023) and its Exhibit A (the findings of the Order dated
October 27, 2015). Exhibit B, the map of the ballrooms, is a linked PDF that is
not in the data (recorded as external in `data/harris/coverage/C40.csv`).

Written from `data/derived/harris/text.jsonl` in the three passes of
`TxLaw.Rules.Theft`:

1. **Types** – the kinds of sale, the rooms of the Event Center, a calendar day.
2. **The text** – which rooms take which sales (Order ¶¶ 2–3), the statutory
   test the designation must meet (Order ¶ 1, Exhibit A, PR § 51.002,
   TX § 34.01, CP § 34.041(b)), the figures Exhibit A finds, recording (¶ 4).
3. **Statements and proofs.**

Findings stated as theorems rather than settled silently:
* Exhibit A finds the lease keeps the Center available "on the first Tuesday of
  every month", and that it is open to the public that day 8:00 AM–4:00 PM.
  PR § 51.002(a-1) moves a trustee's sale to the first *Wednesday* when the
  first Tuesday is January 1 or July 4; the findings say nothing of those days
  (`wednesday_sale_days_uncovered`).
* The 8 AM–4 PM opening covers the 10 AM–4 PM window of PR § 51.002(a)
  (`opening_covers_statutory_window`).
* Exhibit A's capacity (about 1,600) exceeds the largest average attendance it
  reports (1,200) (`capacity_exceeds_attendance`).
* Trustee sales (one ballroom) and execution/tax sales (three ballrooms) never
  share a room (`rooms_disjoint`).
* Order ¶ 3 says the designated space "shall the areas" (a missing "be"); read
  as "shall be".

Not modelled: the reasons in Exhibit A beyond their numbers (weather, noise,
parking prices). This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BuildingsLandSale

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The kinds of real property sale named in the subchapter title and ¶¶ 2–3. -/
inductive SaleKind where
  /-- Sale under a power of sale by a trustee (PR § 51.002). -/
  | trustee
  /-- Sale at execution (CP ch. 34). -/
  | execution
  /-- Sale under a tax warrant (TX § 34.01). -/
  | taxWarrant
  /-- Foreclosure of a tax lien (TX § 34.01). -/
  | taxLienForeclosure
  deriving DecidableEq, Repr

/-- The rooms of the Bayou City Event Center named in the Order. -/
inductive Room where
  | magnoliaSouth | magnoliaNorth | cypress | lakeview | other
  deriving DecidableEq, Repr

/-- A day for the sale-date rules: whether it is the first Tuesday or first
Wednesday of its month, and whether it is January 1 or July 4. -/
structure Day where
  firstTuesday : Bool
  firstWednesday : Bool
  janFirstOrJulyFourth : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Order ¶¶ 2–3: the designated rooms for each kind of sale. -/
def designatedRooms : SaleKind → List Room
  | .trustee => [.magnoliaSouth]
  | .execution | .taxWarrant | .taxLienForeclosure => [.cypress, .magnoliaNorth, .lakeview]

/-- A sale is held in its designated space. -/
def roomOk (k : SaleKind) (r : Room) : Bool := (designatedRooms k).contains r

/-- The statutory test for a place other than the courthouse (CP § 34.041(b),
recited for PR § 51.002 and TX § 34.01 in Exhibit A): a public place within a
reasonable proximity of the courthouse, as accessible to the public as the
courthouse door, as determined by Commissioners Court; and recorded in the
real property records. -/
structure Designation where
  publicPlace : Bool
  reasonableProximity : Bool
  asAccessibleAsCourthouseDoor : Bool
  recorded : Bool
  deriving DecidableEq, Repr

/-- The designation is valid if every element is found and it is recorded. -/
def Designation.valid (d : Designation) : Bool :=
  d.publicPlace && d.reasonableProximity && d.asAccessibleAsCourthouseDoor && d.recorded

/-- Order ¶ 1 and Exhibit A: the Court's findings for the Bayou City Event
Center; ¶ 4: the County Clerk is authorized to record the Order. -/
def bayouCity (recorded : Bool) : Designation :=
  { publicPlace := true, reasonableProximity := true, asAccessibleAsCourthouseDoor := true,
    recorded := recorded }

/-- Exhibit A's figures. Distances in tenths of a mile; time in minutes;
hours on a 24-hour clock. -/
structure Findings where
  capacity : Nat := 1600
  attendanceLow : Nat := 800
  attendanceHigh : Nat := 1200
  milesFromCourthouseTenths : Nat := 101
  driveMinutesBelow : Nat := 20
  railTenthsMile : Nat := 5
  busQuarterMile : Bool := true
  busRoutes : Nat := 2
  parkingLot : Nat := 700
  extraParking : Nat := 100
  disabledSpaces : Nat := 8
  openFromHour : Nat := 8
  openToHour : Nat := 16
  /-- The lease keeps the facility available on the first Tuesday of each month. -/
  availableFirstTuesday : Bool := true
  availableFirstWednesday : Bool := false
  deriving Repr

/-- PR § 51.002(a), (a-1): a trustee's sale is held between 10 a.m. and
4 p.m. on the first Tuesday, or on the first Wednesday when the first Tuesday
is January 1 or July 4. -/
def trusteeSaleDay (d : Day) : Bool :=
  (d.firstTuesday && !d.janFirstOrJulyFourth) || (d.firstWednesday && d.janFirstOrJulyFourth)

/-- The statutory sale window, hours: 10 to 16. -/
def saleWindow : Nat × Nat := (10, 16)

/-- Exhibit A: the Center is available on a given sale day. -/
def available (f : Findings) (d : Day) : Bool :=
  (d.firstTuesday && f.availableFirstTuesday) || (d.firstWednesday && f.availableFirstWednesday)

/-- Order ¶ 5: officials and employees may do what is necessary to accomplish
the Order's purposes – a general authorization, modelled as always granted. -/
def staffAuthorized : Bool := true

/-! ## 3. Statements and proofs -/

/-- Trustee sales and execution/tax sales never share a room. -/
theorem rooms_disjoint (k : SaleKind) (hk : k ≠ .trustee) (r : Room) :
    !(roomOk .trustee r && roomOk k r) := by
  cases k <;> cases r <;> simp_all [roomOk, designatedRooms]

/-- No sale is designated to an unnamed room. -/
theorem other_room_never (k : SaleKind) : roomOk k .other = false := by
  cases k <;> rfl

/-- The designation is valid exactly when the Order is recorded. -/
theorem valid_iff_recorded (r : Bool) : (bayouCity r).valid = r := by
  cases r <;> rfl

/-- Exhibit A: capacity exceeds the highest average attendance. -/
theorem capacity_exceeds_attendance : (({} : Findings).attendanceHigh) < ({} : Findings).capacity := by
  decide

/-- The 8 AM–4 PM opening covers the statutory 10 AM–4 PM window. -/
theorem opening_covers_statutory_window :
    ({} : Findings).openFromHour ≤ saleWindow.1 ∧ saleWindow.2 ≤ ({} : Findings).openToHour := by
  decide

/-- Finding: when the first Tuesday is January 1 or July 4, PR § 51.002(a-1)
moves the trustee's sale to the first Wednesday, a day the findings do not say
the Center is available. -/
theorem wednesday_sale_days_uncovered :
    let d : Day := { firstTuesday := false, firstWednesday := true, janFirstOrJulyFourth := true }
    trusteeSaleDay d = true ∧ available {} d = false := by decide

/-- And on an ordinary first Tuesday both hold. -/
example :
    let d : Day := { firstTuesday := true, firstWednesday := false, janFirstOrJulyFourth := false }
    trusteeSaleDay d = true ∧ available {} d = true := by decide

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(40, "Subchapter_40G_Public_Sale_Of_Real_Property"),
   (40, "Exhibit_A_(Order_Dated_October_27,_2015)")]

#guard countyCitesExist countyCites

def cites : List (Code × String) :=
  [(.PR, "51.002"), (.TX, "34.01"), (.CP, "34.041")]

#guard citesExist cites

end TxLaw.Harris.Rules.BuildingsLandSale
