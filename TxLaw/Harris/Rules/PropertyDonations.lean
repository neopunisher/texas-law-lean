import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 50, Subchapter 52C: Donations of Food or Water

The county's policy on donations of food or water (Order of 5-25-2021,
Agenda Item 21-2501), written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:
types, the text clause by clause, statements and proofs.

What is modelled: Sec 1 (authority to accept for a county function), Sec 3
(the yearly cap and every item rule), Sec 4 (who accepts, rejection,
ratification, delegation) and Sec 5 (indemnity and the County's immunity when
it passes food on). Sec 2 (scope) states purpose only.

Units: money in cents; time to expiration in whole months for packaged items
and in days for produce and fresh items; years are calendar years.

Findings, each a theorem below:

* Sec 3: "Donations of food or water from any source shall not exceed ...
  $2,500.00 per calendar year" can cap each source or all sources together;
  three $1,000 donors pass one reading and fail the other
  (`cap_readings_differ`).
* Sec 3 asks produce and fresh items for "an expiration date of at least ten
  days" and home grown items for a pick date; read literally, home grown
  produce also needs an expiration date, which it rarely carries
  (`home_grown_needs_both`).
* Sec 3 requires every donated food to be labeled with "the date of
  preparation", canned goods included (`canned_needs_preparation_date`).
* Sec 4 refers to "Section III above"; the section is numbered "Sec 3" in the
  code. Read as Sec 3.
* Sec 4 gives the County Judge's Office "sole discretion" yet says it "shall
  reject" a non-complying donation: the discretion is only in the
  determination (`must_reject_noncompliant`).

This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.PropertyDonations

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The kind of item, for Sec 3's separate rules. -/
inductive Kind where
  | cannedOrPackaged | produceFreshFrozen | homeGrown | water | homemadePrepared | other
  deriving DecidableEq, Repr

/-- One donated item, as Sec 3 asks about it. -/
structure Item where
  kind : Kind
  originalUndamagedPackaging : Bool := true
  /-- Whole months from the date of donation to the printed expiration date,
  if there is one. -/
  monthsToExpiry : Option Nat := none
  /-- Days from the date of donation to the printed expiration date, if any. -/
  daysToExpiry : Option Nat := none
  /-- Labeled with "the name of the food, the source of the food, and the date
  of preparation". -/
  labeledNameSourceDate : Bool := true
  heavilyDented : Bool := false
  completeManufacturerLabel : Bool := true
  /-- Subjected to fire, flooding, excessive heat, smoke, radiation, other
  environmental contamination, or prolonged storage. -/
  environmentallyExposed : Bool := false
  previouslyServed : Bool := false
  sealedContainer : Bool := true
  refrigeratedOrFrozen : Bool := true
  pickDateGiven : Bool := false
  /-- From a Central Preparation Facility, Food Establishment, Food
  Processing Plant, Mobile Food Unit or other License or Permit Holder
  (25 TAC § 228.2). -/
  fromPermitHolder : Bool := false
  /-- The donor complied with 25 TAC ch. 228. -/
  donorComplied228 : Bool := false
  /-- Complies with local, county, state and federal agriculture and health
  laws and rules (25 TAC § 228.83). -/
  meetsHealthLaws : Bool := true
  deriving DecidableEq, Repr

/-- A donation: who gave it, in which calendar year, its value in cents. -/
structure Donation where
  source : String
  year : Nat
  value : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Sec 1: Commissioners Court may accept donations of food or water "for the
purposes of performing a county function" (Loc. Gov't Code § 81.032). -/
def s1_mayAccept (forCountyFunction : Bool) : Bool := forCountyFunction

/-- Sec 3: "shall not exceed Two-Thousand, Five-Hundred Dollars ($2,500.00)
per calendar year". -/
def yearlyCap : Nat := 2_500_00

/-- Sum of the donations from `src` in `year`. -/
def fromSourceIn (ds : List Donation) (src : String) (year : Nat) : Nat :=
  ((ds.filter fun d => d.source == src && d.year == year).map (·.value)).sum

/-- Sum of all donations in `year`. -/
def allIn (ds : List Donation) (year : Nat) : Nat :=
  ((ds.filter fun d => d.year == year).map (·.value)).sum

/-- Sec 3, read per source: no one source gives more than $2,500 in a year. -/
def s3_capPerSource (ds : List Donation) : Bool :=
  ds.all fun d => fromSourceIn ds d.source d.year ≤ yearlyCap

/-- Sec 3, read as a total: all sources together give no more than $2,500 in
a year. -/
def s3_capTotal (ds : List Donation) : Bool :=
  ds.all fun d => allIn ds d.year ≤ yearlyCap

/-- Sec 3: canned and packaged items "only ... in their original, undamaged
packaging, including an expiration date no less than six months from the
date of donation". -/
def s3_packagedOk (i : Item) : Bool :=
  i.originalUndamagedPackaging &&
    match i.monthsToExpiry with
    | some m => 6 ≤ m
    | none => false

/-- Sec 3: produce and fresh or frozen items only if "kept under constant
refrigeration or frozen", with "an expiration date of at least ten days";
home grown items "only ... if the pick date is provided". -/
def s3_produceOk (i : Item) : Bool :=
  i.refrigeratedOrFrozen &&
    match i.daysToExpiry with
    | some d => 10 ≤ d
    | none => false

/-- Sec 3: the rules every item must meet. "Donated foods shall not exceed
the shelf life provided by the expiration date" needs no clause of its own
here: an expiration date is counted forward from the date of donation
(`monthsToExpiry`, `daysToExpiry`), so an expired item has none left and
fails the six-month and ten-day tests. -/
def s3_general (i : Item) : Bool :=
  i.meetsHealthLaws && i.labeledNameSourceDate && !i.heavilyDented
    && i.completeManufacturerLabel && !i.environmentallyExposed && !i.previouslyServed
    && (!i.fromPermitHolder || i.donorComplied228)

/-- Sec 3: the rules by kind. Home grown items are produce, so they meet the
produce rule and also need a pick date. -/
def s3_kindOk (i : Item) : Bool :=
  match i.kind with
  | .cannedOrPackaged => s3_packagedOk i
  | .produceFreshFrozen => s3_produceOk i
  | .homeGrown => s3_produceOk i && i.pickDateGiven
  | .water => i.sealedContainer
  | .homemadePrepared => false
  | .other => true

/-- Sec 3: may the item be donated? -/
def s3_ok (i : Item) : Bool := s3_general i && s3_kindOk i

/-- Sec 3: "Food is apparently wholesome if the food meets all quality
standards of Local, County, State, and Federal agricultural and health laws
and rules" (Civ. Prac. & Rem. Code § 76.003). -/
def apparentlyWholesome (meetsAllQualityStandards : Bool) : Bool := meetsAllQualityStandards

/-- Sec 4: who acts. The County Judge's Office accepts; the County Judge "may
delegate any, or all responsibilities" to a Commissioner or a Commissioner's
Office. -/
inductive Acceptor where
  | countyJudgesOffice | delegatedCommissioner
  deriving DecidableEq, Repr

def s4_mayAct (a : Acceptor) (delegated : Bool) : Bool :=
  match a with
  | .countyJudgesOffice => true
  | .delegatedCommissioner => delegated

/-- Sec 4: the office "shall reject a donation if [it] determines that the
donation fails to comply with Section III above". `determinedNoncompliant`
is that determination. -/
def s4_accepted (determinedNoncompliant : Bool) : Bool := !determinedNoncompliant

/-- Sec 4: "Commissioners Court shall ratify acceptance of the donation on the
next regular meeting agenda". Meetings are given as day numbers; the
ratifying meeting must be the first regular one after acceptance. -/
def s4_ratifiedOnTime (acceptedDay ratifiedAt : Nat) (regularMeetings : List Nat) : Bool :=
  match (regularMeetings.filter (acceptedDay < ·)).min? with
  | some next => ratifiedAt == next
  | none => false

/-- Sec 5: donors "agree to indemnify and hold harmless the County" for
damages, penalties, assessments, taxes or expenses resulting from a
donation, "to the extent authorized or allowed by law". What the donor owes
the County, given the County's cost and the part of it the law allows. -/
def s5_indemnity (countyCost lawAllows : Nat) : Nat := min countyCost lawAllows

/-- Sec 5: the County is not civilly or criminally liable for "the nature,
age, packaging, or condition of apparently wholesome food" that it donates
"in good faith to a church, not-for-profit or nonprofit organization if the
food is apparently wholesome at the time of donation". -/
def s5_countyImmune (wholesomeAtDonation goodFaith toChurchOrNonprofit : Bool) : Bool :=
  wholesomeAtDonation && goodFaith && toChurchOrNonprofit

/-! ## 3. Statements and proofs -/

/-- Three $1,000 donors in one year: within the cap per source, over it in
total. -/
theorem cap_readings_differ :
    let ds := [⟨"a", 2025, 1_000_00⟩, ⟨"b", 2025, 1_000_00⟩, ⟨"c", 2025, 1_000_00⟩]
    s3_capPerSource ds = true ∧ s3_capTotal ds = false := by decide

/-- One source giving $2,500.01 in a year fails either reading; the same
amount split over two years passes. -/
example : s3_capPerSource [⟨"a", 2025, 2_500_01⟩] = false ∧
    s3_capPerSource [⟨"a", 2025, 1_500_00⟩, ⟨"a", 2026, 1_000_01⟩] = true := by decide

/-- Home grown produce with a pick date but no expiration date is refused. -/
theorem home_grown_needs_both :
    s3_ok { kind := .homeGrown, pickDateGiven := true } = false ∧
    s3_ok { kind := .homeGrown, pickDateGiven := true, daysToExpiry := some 10 } = true := by
  decide

/-- A canned item without "the date of preparation" on its label is refused,
however long it keeps. -/
theorem canned_needs_preparation_date :
    s3_ok { kind := .cannedOrPackaged, monthsToExpiry := some 24,
            labeledNameSourceDate := false } = false := by decide

/-- Canned goods: six months to expiry pass, five do not. -/
example : s3_ok { kind := .cannedOrPackaged, monthsToExpiry := some 6 } = true ∧
    s3_ok { kind := .cannedOrPackaged, monthsToExpiry := some 5 } = false := by decide

/-- Homemade prepared food is never accepted. -/
theorem homemade_never (i : Item) (h : i.kind = .homemadePrepared) : s3_ok i = false := by
  simp [s3_ok, s3_kindOk, h]

/-- Previously served food is never accepted, whatever its kind. -/
theorem served_never (i : Item) (h : i.previouslyServed = true) : s3_ok i = false := by
  simp [s3_ok, s3_general, h]

/-- Unsealed water is refused. -/
example : s3_ok { kind := .water, sealedContainer := false } = false := by decide

/-- Food from a permit holder that has not complied with 25 TAC ch. 228 is
refused. -/
example : s3_ok { kind := .other, fromPermitHolder := true } = false := by decide

/-- Sec 4: a donation found non-compliant is always rejected; the "sole
discretion" does not reach the outcome. -/
theorem must_reject_noncompliant : s4_accepted true = false := rfl

/-- Sec 4: a Commissioner acts only by delegation. -/
example : s4_mayAct .delegatedCommissioner false = false := rfl

/-- Sec 4: accepted on day 3 with meetings on days 1, 10 and 24: ratification
belongs on day 10. -/
example : s4_ratifiedOnTime 3 10 [1, 10, 24] = true ∧ s4_ratifiedOnTime 3 24 [1, 10, 24] = false := by
  decide

/-- Sec 5: indemnity never exceeds the County's cost. -/
theorem indemnity_bounded (c l : Nat) : s5_indemnity c l ≤ c := Nat.min_le_left _ _

/-- Sec 5: passing food to a business, not a church or nonprofit, carries no
immunity. -/
theorem immunity_needs_charity (w g : Bool) : s5_countyImmune w g false = false := by
  simp [s5_countyImmune]

/-! ## Citations -/

/-- County provisions this block encodes. -/
def countyCites : List (Nat × String) :=
  [(50, "Sec_1_Purpose,_Donations_Of_Food_Or_Water"),
   (50, "Sec_3_Requirements_For_Donations"),
   (50, "Sec_4_Donation_Procedures"),
   (50, "Sec_5_Liability_For_Donation_Of_Food")]

#guard countyCitesExist countyCites

/-- State law the policy cites: Loc. Gov't Code § 81.032 (Sec 1) and Civ.
Prac. & Rem. Code §§ 76.003, 76.004 (Secs 3, 5). 25 TAC § 228.83 is an
administrative rule, not in the corpus. -/
def cites : List (Code × String) := [(.LG, "81.032"), (.CP, "76.003"), (.CP, "76.004")]

#guard citesExist cites

end TxLaw.Harris.Rules.PropertyDonations
