import TxLaw.Rules.Core

/-!
# Tax Code §§ 152.021–152.026: motor vehicle sales, use, gift, exchange and rental taxes

Written from the official text as downloaded (current through the 89th
Legislature, 2025), in three parts: the facts the sections ask about, the text
clause by clause, and what follows.

Modelled: the 6-1/4 percent retail sales tax (§ 152.021) and, because other
sections point to it, the 6-1/4 percent use tax on a vehicle bought outside the
state (§ 152.022); the Texas emissions reduction plan surcharge (§ 152.0215(a),
(a-1)); the new-resident tax of $90, or for an exhibition vehicle the lesser of
$90 and 6.25 percent (§ 152.023); the $5 tax on each party to an even exchange
(§ 152.024); the $10 gift tax and its closed list of qualifying transfers
(§ 152.025), with § 152.001(1)(D), which makes any other transfer without
consideration a "sale"; the rental tax of 10 percent for 30 days or less and
6-1/4 percent for longer (§ 152.026(b)), on a "rental" as § 152.001(5) defines it
(180 days or less, or any length from the original manufacturer or for
re-rental), its suspension of §§ 152.021–152.022
for a rental-registered vehicle (§ 152.026(d)), and its floor (§ 152.026(c)),
with the credit for rental tax paid to another state (§ 152.046(c)) and the
duty to remit any unpaid portion once rental use stops (§ 152.046(a)); the
exemption of a rental for re-rental from the receipts tax, with its credit
toward the floor (§ 152.085); and one exemption that bears directly on § 152.025:
the transfer of a vehicle from an estate to a distributee or under a rights of
survivorship agreement (§ 152.094(b), the § 152.094 added by S.B. 2064, the act
that also amended § 152.025).

Amounts are exact: tax is kept in ten-thousandths of a cent (`Exact`), so
6-1/4 percent of `c` cents is `c * 625` with nothing lost. These sections say
nothing about rounding to whole cents, so none is done.

Things the text leaves open are stated as theorems, not settled quietly:
§ 152.023(c) displaces only § 152.022, so on the words the surcharge still
reaches a new resident's heavy diesel and the $90 is not a cap on what such a
resident pays (`new_resident_can_pay_more_than_90`); § 152.026(d) suspends only
§§ 152.021–152.022, so the surcharge is still due on a rental-registered
vehicle's purchase (`rental_registration_keeps_surcharge`); the gift list is
not closed under its own converse — a guardian's gift to a ward qualifies, a
ward's gift to a guardian does not (`gift_list_not_symmetric`). Points that
must be settled to compute are marked "**A choice:**" in the docstrings; among
them, whether § 152.094(b)'s "taxes imposed by this chapter" reaches the
surcharge, and how often the surcharge's "use" is charged (`surchargeBase`).

Not modelled: what is a "retail sale" beyond the general case (the dealer and
manufacturer exceptions of § 152.001(2)); how total consideration is found
(§ 152.002, and the standard presumptive value of § 152.0412 for a used
vehicle — total consideration is taken as an input); which weight "over 14,000
pounds" measures; the expiry of § 152.0215 under (c); collection and
administration (§ 152.0215(b)); who is liable; the § 152.046(b) credit of sales
or use tax already paid against rental receipts tax; the other exemptions of
§§ 152.081–152.095 (public agencies, handicapped drivers, fire trucks,
religious use, farm or timber use, vehicles taken out of state, child-care
facilities, the other § 152.094 for nonprofit food banks, housing providers,
and others), any of which can take a transaction modelled here out of tax
entirely, so `total` is the tax only when none of them applies; the surcharge on
a lease (§ 152.001(6)), which § 152.0215(a) names (an agreement entered as
`.rental` that is in law a lease gets no § 152.026 tax, and its 0 surcharge says
nothing about whether one is due); rounding
to whole cents. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TX.MotorVehicleSalesTax

/-! ## 1. Types -/

/-- Tax in ten-thousandths of a cent, so every rate in these sections is exact:
`c` cents at `bp` hundredths of one percent is `c * bp`. -/
abbrev Exact := Nat

/-- A flat dollar amount, given in cents, as `Exact`. -/
def flat (c : Cents) : Exact := c * 10_000

/-- Rates in hundredths of one percent. "6-1/4 percent", §§ 152.021(b),
152.022(b), 152.026(b); "6.25 percent", § 152.023(b-1). -/
def r625 : Nat := 625
/-- "10 percent", § 152.026(b). -/
def r1000 : Nat := 1_000
/-- "2.5 percent", § 152.0215(a). -/
def r250 : Nat := 250
/-- "one percent", § 152.0215(a). -/
def r100 : Nat := 100

/-- What § 152.0215 asks about the vehicle itself. -/
structure Vehicle where
  /-- An "on-road diesel motor vehicle". § 152.0215(a) -/
  onRoadDiesel : Bool := false
  /-- Weight in pounds. **A choice:** the text says "over 14,000 pounds" without
  naming which weight (empty, gross, rated); the figure is taken as given. § 152.0215(a) -/
  weightLb : Nat := 4_000
  /-- Model year. § 152.0215(a) -/
  modelYear : Nat := 2024
  /-- A recreational vehicle as defined by Transportation Code § 522.004(b): "a
  motor vehicle primarily designed as temporary living quarters for recreational
  camping or travel use". § 152.0215(a-1) -/
  recreational : Bool := false
  /-- "held or used for the production of income". § 152.0215(a-1) -/
  heldForIncome : Bool := false
  deriving DecidableEq, Repr

/-- What § 152.023 (and, as its fallback, § 152.022) asks about a new resident's vehicle. -/
structure NewResident where
  /-- "registered previously in the new resident's name in any other state or
  foreign country". § 152.023(a)(1) -/
  registeredInOwnName : Bool := false
  /-- "that the person leased in another state or foreign country". § 152.023(a)(2) -/
  leasedElsewhere : Bool := false
  /-- "eligible to be issued exhibition vehicle specialty license plates under
  Section 504.502, Transportation Code". § 152.023(b-1) -/
  exhibitionEligible : Bool := false
  /-- Total consideration, in cents. § 152.023(b-1); also the surcharge base. -/
  totalConsideration : Cents := 0
  /-- "purchased at retail sale outside this state". § 152.022(a) -/
  purchasedAtRetailOutside : Bool := false
  deriving DecidableEq, Repr

/-- From whom a vehicle is received without consideration. The first nine are
§ 152.025(a)(1)(A)(i)–(vi); the two trusts are (a)(1)(B) and (C); the rest are
relations the list does not name. -/
inductive Donor where
  | spouse | parent | stepparent | grandparent | grandchild | child | stepchild
  | sibling | guardian
  /-- (a)(1)(B): a Texas Trust Code trust "revocable by a decedent" or jointly by
  a decedent and spouse. -/
  | decedentRevocableTrust
  /-- (a)(1)(C): a Texas Trust Code trust "revocable by the person receiving the
  motor vehicle" or jointly by the recipient and spouse. -/
  | recipientRevocableTrust
  | ward | parentInLaw | childInLaw | auntOrUncle | nieceOrNephew | cousin | unrelated
  deriving DecidableEq, Repr

/-- A transfer of a vehicle without payment of consideration. -/
structure Transfer where
  /-- § 152.025(a)(1) -/
  donor : Donor := .unrelated
  /-- The recipient "is a trust subject to the Texas Trust Code that is revocable
  by the transferor" or jointly by the transferor and spouse. § 152.025(a)(2) -/
  recipientTransferorTrust : Bool := false
  /-- The recipient is exempt under IRC § 501(a) by being listed under § 501(c)(3). § 152.025(a)(3) -/
  recipient501c3 : Bool := false
  /-- "the vehicle will be used for the purposes of the organization". § 152.025(a)(3) -/
  usedForPurposes : Bool := false
  /-- The transfer is "from an estate to a distributee": a decedent's property
  (Estates Code § 22.012) to a person "entitled to a part of the estate of a
  decedent under a lawful will or the statutes of descent and distribution"
  (Estates Code § 22.010). § 152.094(b)(1) -/
  estateToDistributee : Bool := false
  /-- The transfer is "under a rights of survivorship agreement described by
  Section 501.031, Transportation Code". § 152.094(b)(2) -/
  survivorship : Bool := false
  /-- The amount the tax would be computed on if the transfer is a "sale" under
  § 152.001(1)(D), in cents (for a used vehicle, § 152.002(f) and § 152.0412,
  not modelled). -/
  taxableAmount : Cents := 0
  deriving DecidableEq, Repr

/-- The transactions these sections tax. -/
inductive Transaction where
  /-- § 152.021: a retail sale in this state, at a total consideration in cents;
  the flag is registration as a rental vehicle under § 152.061 (§ 152.026(d)). -/
  | retailSale (totalConsideration : Cents) (rentalRegistered : Bool := false)
  /-- § 152.022: a vehicle bought at retail outside the state and used on Texas highways. -/
  | outOfStatePurchase (totalConsideration : Cents) (rentalRegistered : Bool := false)
  /-- § 152.023 -/
  | newResident (n : NewResident)
  /-- § 152.024: an even exchange of two motor vehicles. -/
  | evenExchange
  /-- § 152.025, or § 152.001(1)(D) if it does not qualify; none at all under § 152.094(b). -/
  | transfer (t : Transfer)
  /-- § 152.026: consideration in cents under an owner's agreement giving exclusive
  use of a vehicle for `days` days. The flags are § 152.001(5)(B), the agreement
  is by the original manufacturer, and (5)(C), it is for re-rental purposes;
  `s001_5` says whether it is a "rental", and `s085a` exempts the re-rental one. -/
  | rental (receipts : Cents) (days : Nat) (byManufacturer : Bool := false)
      (forReRental : Bool := false)
  deriving Repr

/-! ## 2. The text, clause by clause -/

/-- § 152.021(b): "The tax rate is 6-1/4 percent of the total consideration." -/
def s021b (tc : Cents) : Exact := tc * r625

/-- § 152.022(b): "The tax rate is 6-1/4 percent of the total consideration." -/
def s022b (tc : Cents) : Exact := tc * r625

/-- § 152.0215(a): an "on-road diesel motor vehicle that is over 14,000 pounds". -/
def s0215a (v : Vehicle) : Bool := v.onRoadDiesel && 14_000 < v.weightLb

/-- § 152.0215(a): "a model year 1996 or earlier". -/
def s0215a_early (v : Vehicle) : Bool := v.modelYear ≤ 1996

/-- § 152.0215(a): "a model year 1997 or later". -/
def s0215a_late (v : Vehicle) : Bool := 1997 ≤ v.modelYear

/-- § 152.0215(a): "2.5 percent" for the early years, "one percent" for the late. -/
def s0215a_rate (v : Vehicle) : Nat :=
  if s0215a_early v then r250 else if s0215a_late v then r100 else 0

/-- § 152.0215(a-1): "does not apply to a recreational vehicle ... that is not
held or used for the production of income". `true` when the exception applies. -/
def s0215a1 (v : Vehicle) : Bool := v.recreational && !v.heldForIncome

/-- § 152.0215(a) with (a-1): the surcharge on a total consideration of `tc` cents. -/
def surcharge (v : Vehicle) (tc : Cents) : Exact :=
  if s0215a v && !s0215a1 v then tc * s0215a_rate v else 0

/-- § 152.023(a): "(1) ... registered previously in the new resident's name in
any other state or foreign country; or (2) that the person leased in another state". -/
def s023a (n : NewResident) : Bool := n.registeredInOwnName || n.leasedElsewhere

/-- § 152.023(b): "the tax is $90 for each vehicle". -/
def s023b : Exact := flat 90_00

/-- § 152.023(b-1): "the lesser of $90 or 6.25 percent of the total consideration". -/
def s023b1 (tc : Cents) : Exact := min (flat 90_00) (tc * r625)

/-- § 152.023(b), "except as provided by Subsection (b-1)". -/
def s023 (n : NewResident) : Exact :=
  if n.exhibitionEligible then s023b1 n.totalConsideration else s023b

/-- § 152.024(b): "The tax on each party is $5." -/
def s024b : Exact := flat 5_00

/-- § 152.024(c): "No transfer of title in an even exchange shall be accomplished
until the taxes have been paid." **A choice:** "the taxes" is read as both
parties' taxes, so neither title passes until both are paid. -/
def s024c (paidA paidB : Bool) : Bool := paidA && paidB

/-- § 152.025(a)(1)(A): the person's "(i) spouse; (ii) parent or stepparent;
(iii) grandparent or grandchild; (iv) child or stepchild; (v) sibling; or (vi) guardian". -/
def s025a1A : Donor → Bool
  | .spouse | .parent | .stepparent | .grandparent | .grandchild | .child
  | .stepchild | .sibling | .guardian => true
  | _ => false

/-- § 152.025(a)(1)(B): a trust revocable by a decedent (alone or with spouse). -/
def s025a1B (d : Donor) : Bool := d == .decedentRevocableTrust

/-- § 152.025(a)(1)(C): a trust revocable by the recipient (alone or with spouse). -/
def s025a1C (d : Donor) : Bool := d == .recipientRevocableTrust

/-- § 152.025(a)(2): the recipient is a trust revocable by the transferor. -/
def s025a2 (t : Transfer) : Bool := t.recipientTransferorTrust

/-- § 152.025(a)(3): a § 501(c)(3) organization, "and the vehicle will be used
for the purposes of the organization". -/
def s025a3 (t : Transfer) : Bool := t.recipient501c3 && t.usedForPurposes

/-- § 152.025(a): "This section applies only if" one of (1)–(3). -/
def s025a (t : Transfer) : Bool :=
  s025a1A t.donor || s025a1B t.donor || s025a1C t.donor || s025a2 t || s025a3 t

/-- § 152.025(b): "The tax is $10." -/
def s025b : Exact := flat 10_00

/-- § 152.094(b): "The taxes imposed by this chapter do not apply to the transfer
of a motor vehicle: (1) from an estate to a distributee; or (2) under a rights of
survivorship agreement". -/
def s094b (t : Transfer) : Bool := t.estateToDistributee || t.survivorship

/-- § 152.026(b): "for 30 days or less". **A choice:** days are whole days of the
rental's term; the text does not say how a part day counts. -/
def s026b_short (days : Nat) : Bool := days ≤ 30

/-- § 152.026(b): "for longer than 30 days". -/
def s026b_long (days : Nat) : Bool := 30 < days

/-- § 152.001(5): "Rental" means "(A) an agreement by the owner of a motor vehicle
to give for not longer than 180 days the exclusive use of that vehicle to another
for consideration; (B) an agreement by the original manufacturer ...; or (C) an
agreement to give exclusive use ... for re-rental purposes." Exclusive use for
consideration is assumed. Any other owner's agreement for longer than 180 days
is a "lease" (§ 152.001(6)). -/
def s001_5 (days : Nat) (byManufacturer : Bool := false) (forReRental : Bool := false) : Bool :=
  days ≤ 180 || byManufacturer || forReRental

/-- § 152.085(a): the taxes on gross rental receipts "do not apply to the rental
of a motor vehicle for the purpose of re-rental". -/
def s085a (forReRental : Bool) : Bool := forReRental

/-- § 152.026(a)–(b): tax on the receipts "from the rental of a rented motor
vehicle", "10 percent ... for 30 days or less and 6-1/4 percent ... for longer
than 30 days". None on a lease, which is not a rental (`s001_5`), nor on a
rental for re-rental (`s085a`). -/
def s026b (receipts : Cents) (days : Nat) (byManufacturer : Bool := false)
    (forReRental : Bool := false) : Exact :=
  if !s001_5 days byManufacturer forReRental || s085a forReRental then 0
  else if s026b_short days then receipts * r1000
  else if s026b_long days then receipts * r625 else 0

/-- What § 152.026(c) asks about a rental fleet vehicle. -/
structure FleetVehicle where
  /-- Total consideration for the vehicle, in cents. -/
  totalConsideration : Cents
  /-- The tax is "paid by the owner, as defined by Section 152.001(9)(A)": "a
  person named in the certificate of title as the owner". -/
  titledOwner : Bool := true
  /-- "registered under Section 152.061". -/
  registered061 : Bool := true
  /-- "a destroyed motor vehicle". -/
  destroyed : Bool := false
  /-- "an unrecovered stolen motor vehicle". -/
  unrecoveredStolen : Bool := false
  /-- Gross rental receipts tax on this vehicle "the owner has paid to any other
  state", in cents. Credited "for the purpose of determining the amount of
  minimum tax due under Section 152.026(c) ... only". § 152.046(c) -/
  otherStateRentalTaxPaid : Cents := 0
  /-- § 152.001(5)(B): the owner is the vehicle's original manufacturer, so its
  agreements are rentals at any length. -/
  originalManufacturer : Bool := false
  /-- § 152.001(5)(C): the agreements counted give use "for re-rental purposes",
  so they are rentals at any length, and exempt (`s085a`). One flag covers all
  of them. -/
  forReRental : Bool := false
  /-- § 152.085(b): "gross rental receipts taxes paid to the comptroller on the
  re-rental" of this vehicle, in cents. -/
  reRentalTaxPaid : Cents := 0
  deriving DecidableEq, Repr

/-- § 152.026(c): the total rental tax paid "may not be less than an amount equal
to the tax that would be imposed by Section 152.021 or 152.022 ... but for
Subsection (d)". Both those sections set 6-1/4 percent of total consideration,
so the "or" changes nothing; § 152.021 is used. -/
def s026c_floor (f : FleetVehicle) : Exact :=
  if f.titledOwner && f.registered061 && !f.destroyed && !f.unrecoveredStolen
  then s021b f.totalConsideration else 0

/-- Texas rental tax paid over a list of agreements, each `(receipts, days)`; a
lease or a rental for re-rental adds nothing (`s026b`). (The § 152.046(b) credit
of sales or use tax already paid is not modelled.) -/
def rentalTaxPaid (rs : List (Cents × Nat)) (byManufacturer : Bool := false)
    (forReRental : Bool := false) : Exact :=
  rs.foldl (fun acc r => acc + s026b r.1 r.2 byManufacturer forReRental) 0

/-- § 152.046(c): the owner "may credit against the amount of gross rental
receipts due an amount equal to the tax on gross rental receipts the owner has
paid to any other state", for the § 152.026(c) minimum only. -/
def s046c (f : FleetVehicle) : Exact := flat f.otherStateRentalTaxPaid

/-- § 152.085(b): for a re-rented vehicle the minimum "remains the obligation of
the owner", who "may credit all gross rental receipts taxes paid to the
comptroller on the re-rental" toward it. -/
def s085b (f : FleetVehicle) : Exact := flat f.reRentalTaxPaid

/-- What is still owed to meet the § 152.026(c) floor, after the § 152.046(c)
and § 152.085(b) credits. -/
def s026c_shortfall (f : FleetVehicle) (rs : List (Cents × Nat)) : Exact :=
  s026c_floor f - (rentalTaxPaid rs f.originalManufacturer f.forReRental + s046c f + s085b f)

/-- § 152.046(a): if the owner "ceases to use the vehicle for rental, the owner
shall report and remit on the next report required to be filed with the
comptroller by Section 152.045(a) ... any unpaid portion of gross rental receipts
tax imposed by Section 152.026". The amount due on that report.

**A choice:** "unpaid portion" is read as what is still short of the
§ 152.026(c) minimum (receipts tax collected but not yet remitted is not
modelled); nothing is due under this subsection while rental use continues. -/
def s046a (ceasedRental : Bool) (f : FleetVehicle) (rs : List (Cents × Nat)) : Exact :=
  if ceasedRental then s026c_shortfall f rs else 0

/-- The tax other than the surcharge, assuming none of the exemptions of
§§ 152.081–152.095 applies except §§ 152.085 and 152.094(b).

* Retail and out-of-state purchases: § 152.026(d), "not due ... as long as it is
  registered as a rental vehicle".
* New resident: § 152.023(c), "in lieu of the tax imposed by Section 152.022".
  **A choice:** when § 152.023(a) is not met (the vehicle was neither registered
  in the resident's name nor leased elsewhere), the file falls back to § 152.022
  if the vehicle was "purchased at retail sale outside this state", and to 0
  otherwise. It assumes the new resident is a "Texas resident" using the
  vehicle "on the public highways of this state" (§ 152.022(a)); those
  conditions are not separate fields.
* Even exchange: both parties' $5 together.
* Transfer: none under § 152.094(b); otherwise $10 if § 152.025(a) is met;
  otherwise, by § 152.001(1)(D), a transfer without consideration that "does not
  qualify as a gift under Section 152.025" is a "sale", taxed by § 152.021.
  § 152.094(b) is applied first even to a transfer that also meets § 152.025(a)
  (say, between spouses under a survivorship agreement): its words, "the taxes
  imposed by this chapter do not apply", reach the § 152.025 tax too. -/
def baseTax : Transaction → Exact
  | .retailSale tc r => if r then 0 else s021b tc
  | .outOfStatePurchase tc r => if r then 0 else s022b tc
  | .newResident n =>
      if s023a n then s023 n
      else if n.purchasedAtRetailOutside then s022b n.totalConsideration else 0
  | .evenExchange => 2 * s024b
  | .transfer t => if s094b t then 0 else if s025a t then s025b else s021b t.taxableAmount
  | .rental receipts days mfr rerent => s026b receipts days mfr rerent

/-- The total consideration the § 152.0215 surcharge is measured by.

**A choice**, in several parts. The surcharge reaches "every retail sale, lease,
or use". Read literally, "use" is a trigger of its own, and it would reach not
only a new resident's vehicle but each renter's use of a rented heavy diesel and
each purchaser's later use of a vehicle already surcharged on its sale. The
file instead charges the surcharge once per acquisition: on a retail or
out-of-state purchase, on a new resident's bringing the vehicle in (it is "used
in this state", and § 152.023(c) displaces only § 152.022), and on a transfer
that § 152.001(1)(D) makes a "sale". Rentals are not separately surcharged, and
later use is not. In an even exchange § 152.002(b)(5) excludes "the value of a
motor vehicle taken by a seller" and a qualifying gift has no consideration, so
the base is 0. For a § 152.094(b) transfer the base is also 0: the text does not
say whether the surcharge is one of "the taxes imposed by this chapter"
(§ 152.0215(b) speaks of the surcharge and "the tax imposed under this chapter"
as two things), and the file takes the exemption to reach it. The surcharge on a
lease, which (a) names, is not modelled: a `.rental` that is in law a lease also
has base 0 here, which does not say that none is due. -/
def surchargeBase : Transaction → Cents
  | .retailSale tc _ => tc
  | .outOfStatePurchase tc _ => tc
  | .newResident n => n.totalConsideration
  | .evenExchange => 0
  | .transfer t => if s094b t || s025a t then 0 else t.taxableAmount
  | .rental .. => 0

/-- Total tax and surcharge on one transaction involving vehicle `v`. -/
def total (v : Vehicle) (t : Transaction) : Exact :=
  baseTax t + surcharge v (surchargeBase t)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TX, "152.021"), (.TX, "152.0215"), (.TX, "152.023"), (.TX, "152.024"),
   (.TX, "152.025"), (.TX, "152.026"), (.TX, "152.001"), (.TX, "152.002"),
   (.TX, "152.022"), (.TX, "152.0412"), (.TX, "152.061"), (.TX, "152.045"),
   (.TX, "152.046"), (.TX, "152.085"),
   (.TX, "152.094"),
   (.TN, "522.004"), (.TN, "504.502"), (.TN, "501.031"),
   (.ES, "22.010"), (.ES, "22.012")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- § 152.023(b)–(b-1): the new-resident tax never exceeds $90. -/
theorem new_resident_tax_le_90 (n : NewResident) : s023 n ≤ flat 90_00 := by
  unfold s023 s023b s023b1
  split
  · exact Nat.min_le_left _ _
  · exact Nat.le_refl _

/-- § 152.023(b-1): an exhibition vehicle pays the full $90 exactly when its total
consideration is $1,440 or more (6.25 percent of $1,440 is $90). -/
theorem exhibition_break_even (tc : Cents) :
    s023b1 tc = flat 90_00 ↔ 1_440_00 ≤ tc := by
  unfold s023b1 flat r625
  rw [Nat.min_def]
  dsimp only [Cents, Exact] at *
  split <;> constructor <;> intro <;> omega

/-- § 152.023(c) at work: a new resident who bought a $30,000 car at retail in
another state and registered it there pays $90, not the $1,875 of § 152.022. -/
theorem new_resident_in_lieu :
    baseTax (.newResident
      { registeredInOwnName := true, purchasedAtRetailOutside := true, totalConsideration := 30_000_00 })
      = flat 90_00 ∧
    s022b 30_000_00 = flat 1_875_00 := by
  constructor <;> rfl

/-- **The $90 is not a cap on what a new resident pays.** § 152.023(c) displaces
only § 152.022; § 152.0215(a) reaches every "use" of a heavy on-road diesel in
the state. On the words (see `surchargeBase`), a new resident bringing a
2015 diesel truck of 30,000 pounds bought for $100,000 pays $90 and a $1,000
surcharge. -/
theorem new_resident_can_pay_more_than_90 :
    ∃ (v : Vehicle) (n : NewResident), s023a n = true ∧
      total v (.newResident n) = flat 1_090_00 := by
  refine ⟨{ onRoadDiesel := true, weightLb := 30_000, modelYear := 2015 },
    { registeredInOwnName := true, totalConsideration := 100_000_00 }, rfl, ?_⟩
  rfl

/-- § 152.0215(a): the model-year bands "1996 or earlier" and "1997 or later"
leave no year out and share none. -/
theorem surcharge_years_partition (v : Vehicle) :
    (s0215a_early v = true ∨ s0215a_late v = true) ∧
    ¬ (s0215a_early v = true ∧ s0215a_late v = true) := by
  simp only [s0215a_early, s0215a_late, decide_eq_true_eq]
  omega

/-- So the surcharge rate is always 2.5 or 1 percent, never the fallback 0. -/
theorem surcharge_rate_cases (v : Vehicle) :
    s0215a_rate v = r250 ∨ s0215a_rate v = r100 := by
  unfold s0215a_rate s0215a_early s0215a_late
  by_cases h : v.modelYear ≤ 1996
  · simp [h]
  · have h' : 1997 ≤ v.modelYear := by omega
    simp [h, h']

/-- § 152.0215(a): "over 14,000 pounds" is strict. A diesel truck of exactly
14,000 pounds bought for $50,000 owes no surcharge; one pound more owes $500. -/
theorem weight_threshold_strict :
    surcharge { onRoadDiesel := true, weightLb := 14_000 } 50_000_00 = 0 ∧
    surcharge { onRoadDiesel := true, weightLb := 14_001 } 50_000_00 = flat 500_00 := by
  constructor <;> rfl

/-- § 152.0215(a-1) is narrower than (a): it only removes vehicles (a) covers,
and it does not remove an RV held for the production of income. -/
theorem rv_exception_narrower (v : Vehicle) (tc : Cents) (h : 0 < tc) :
    (0 < surcharge v tc → s0215a v = true) ∧
    (s0215a v = true → v.heldForIncome = true → 0 < surcharge v tc) := by
  constructor
  · intro hs
    unfold surcharge at hs
    split at hs
    · simp_all
    · exact absurd hs (Nat.lt_irrefl 0)
  · intro ha hi
    have hr := surcharge_rate_cases v
    unfold surcharge s0215a1
    simp only [ha, hi, Bool.not_true, Bool.and_false, Bool.not_false, Bool.and_self,
      ↓reduceIte]
    rcases hr with hr | hr <;> rw [hr] <;> simp [r250, r100] <;> omega

/-- A personal motor home over 14,000 pounds pays no surcharge; the same motor
home held for income does. -/
example :
    let home : Vehicle :=
      { onRoadDiesel := true, weightLb := 20_000, modelYear := 2010, recreational := true }
    surcharge home 200_000_00 = 0 ∧
    surcharge { home with heldForIncome := true } 200_000_00 = flat 2_000_00 := by
  constructor <;> rfl

/-- **§ 152.026(d) suspends only §§ 152.021 and 152.022.** A rental-registered
heavy diesel bought for $80,000 owes no § 152.021 tax while so registered, but
§ 152.0215 still reaches its "retail sale": $800 surcharge. -/
theorem rental_registration_keeps_surcharge :
    let v : Vehicle := { onRoadDiesel := true, weightLb := 26_000, modelYear := 2022 }
    baseTax (.retailSale 80_000_00 true) = 0 ∧
    total v (.retailSale 80_000_00 true) = flat 800_00 := by
  constructor <;> rfl

/-- § 152.026(b): the two rental bands meet exactly at day 30 — every rental is
in exactly one. -/
theorem rental_bands_partition (d : Nat) :
    (s026b_short d = true ∨ s026b_long d = true) ∧
    ¬ (s026b_short d = true ∧ s026b_long d = true) := by
  simp only [s026b_short, s026b_long, decide_eq_true_eq]
  omega

/-- Day 30 is in the 10 percent band, day 31 in the 6-1/4 percent band. -/
theorem rental_rate_at_30_and_31 (r : Cents) :
    s026b r 30 = r * r1000 ∧ s026b r 31 = r * r625 := by
  simp [s026b, s001_5, s085a, s026b_short, s026b_long]

/-- The cliff: for the same receipts, a 31-day rental owes less than a 30-day one. -/
theorem rental_cliff (r : Cents) (h : 0 < r) : s026b r 31 < s026b r 30 := by
  have e := rental_rate_at_30_and_31 r
  rw [e.1, e.2]
  simp only [r1000, r625]
  dsimp only [Cents, Exact] at *
  omega

/-- § 152.026(c): the floor is met through short rentals once receipts reach
62.5 percent of total consideration, but through long rentals only at 100 percent.
A $40,000 car with $25,000 of receipts and no tax paid to another state: met if
the rentals were 30 days or less, short by $937.50 if they were longer. By
§ 152.046(a) that $937.50 is reported and remitted on the next § 152.045(a)
report after the car stops being used for rental; nothing is due under (a)
before then. -/
theorem floor_short_vs_long :
    s026c_shortfall { totalConsideration := 40_000_00 } [(25_000_00, 7)] = 0 ∧
    s026c_shortfall { totalConsideration := 40_000_00 } [(25_000_00, 60)] = flat 937_50 ∧
    s046a true { totalConsideration := 40_000_00 } [(25_000_00, 60)] = flat 937_50 ∧
    s046a false { totalConsideration := 40_000_00 } [(25_000_00, 60)] = 0 := by
  refine ⟨rfl, rfl, rfl, rfl⟩

/-- § 152.046(c): rental tax paid to another state counts toward the § 152.026(c)
minimum. The same car, with $937.50 of rental tax paid in another state, has
met the floor. -/
example :
    s026c_shortfall { totalConsideration := 40_000_00, otherStateRentalTaxPaid := 937_50 }
      [(25_000_00, 60)] = 0 := rfl

/-- § 152.046(c): more rental tax paid elsewhere never raises the shortfall. -/
theorem other_state_credit_antitone (f : FleetVehicle) (rs : List (Cents × Nat))
    (a b : Cents) (h : a ≤ b) :
    s026c_shortfall { f with otherStateRentalTaxPaid := b } rs ≤
      s026c_shortfall { f with otherStateRentalTaxPaid := a } rs := by
  have hf : s026c_floor { f with otherStateRentalTaxPaid := b } =
      s026c_floor { f with otherStateRentalTaxPaid := a } := rfl
  simp only [s026c_shortfall, s046c, s085b, flat, hf]
  dsimp only [Cents, Exact] at *
  have : a * 10_000 ≤ b * 10_000 := Nat.mul_le_mul_right _ h
  omega

/-- § 152.001(5)–(6): an owner's agreement is a rental through day 180. A longer
one is a lease, taxed nothing under § 152.026, unless (5)(B) or (C) applies. A
(5)(C) agreement is a rental, but § 152.085(a) exempts it at any length. -/
example :
    baseTax (.rental 6_000_00 180) = flat 375_00 ∧
    baseTax (.rental 6_000_00 181) = 0 ∧
    baseTax (.rental 6_000_00 365) = 0 ∧
    baseTax (.rental 6_000_00 365 true) = flat 375_00 ∧
    s001_5 365 false true = true ∧
    baseTax (.rental 6_000_00 365 false true) = 0 ∧
    baseTax (.rental 600_00 7 false true) = 0 := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Lease receipts do not count toward the § 152.026(c) minimum: a $40,000 car
leased for a year is still $2,500 short, while the manufacturer's own year-long
agreement is a rental and meets it. -/
example :
    s026c_shortfall { totalConsideration := 40_000_00 } [(40_000_00, 365)] = flat 2_500_00 ∧
    s026c_shortfall { totalConsideration := 40_000_00, originalManufacturer := true }
      [(40_000_00, 365)] = 0 := by
  refine ⟨rfl, rfl⟩

/-- § 152.085: renting to a re-renter pays no receipts tax, so the same car is
still $2,500 short until tax paid on the re-rental is credited. -/
example :
    s026c_shortfall { totalConsideration := 40_000_00, forReRental := true }
      [(20_000_00, 365)] = flat 2_500_00 ∧
    s026c_shortfall
      { totalConsideration := 40_000_00, forReRental := true, reRentalTaxPaid := 2_500_00 }
      [(20_000_00, 365)] = 0 := by
  refine ⟨rfl, rfl⟩

/-- § 152.026(c): a destroyed or unrecovered stolen vehicle has no floor. -/
example : s026c_shortfall { totalConsideration := 40_000_00, destroyed := true } [] = 0 := rfl

/-- § 152.025(b): a qualifying gift, not exempt under § 152.094(b), pays $10
whatever the vehicle is worth. -/
theorem gift_tax_ignores_value (t : Transfer) (h : s025a t = true) (hx : s094b t = false)
    (w : Cents) :
    baseTax (.transfer t) = s025b ∧ baseTax (.transfer { t with taxableAmount := w }) = s025b := by
  have h' : s025a { t with taxableAmount := w } = true := by
    simpa [s025a, s025a2, s025a3] using h
  have hx' : s094b { t with taxableAmount := w } = false := by
    simpa [s094b] using hx
  simp [baseTax, h, h', hx, hx']

/-- The § 152.025(a) list is closed: a car worth $20,000 from an aunt, to a
person who is neither a trust nor a § 501(c)(3), and not passing from an estate
or under a survivorship agreement, is not a gift under § 152.025; by
§ 152.001(1)(D) it is a "sale", taxed $1,250, not $10. -/
theorem aunt_is_not_on_the_list :
    s025a { donor := .auntOrUncle } = false ∧
    baseTax (.transfer { donor := .auntOrUncle, taxableAmount := 20_000_00 }) = flat 1_250_00 ∧
    baseTax (.transfer { donor := .parent, taxableAmount := 20_000_00 }) = flat 10_00 := by
  refine ⟨rfl, rfl, rfl⟩

/-- § 152.094(b) is not limited to the § 152.025 list. The same $20,000 car
left by the aunt's will to her niece, from the estate, owes nothing; and a
car passing to a surviving spouse under a survivorship agreement owes nothing,
though as a gift from a spouse it would otherwise owe $10. -/
theorem estate_and_survivorship_exempt :
    baseTax (.transfer
      { donor := .auntOrUncle, estateToDistributee := true, taxableAmount := 20_000_00 }) = 0 ∧
    s025a { donor := .spouse, survivorship := true } = true ∧
    baseTax (.transfer { donor := .spouse, survivorship := true, taxableAmount := 20_000_00 }) = 0 ∧
    baseTax (.transfer { donor := .spouse, taxableAmount := 20_000_00 }) = flat 10_00 := by
  refine ⟨rfl, rfl, rfl, rfl⟩

/-- The converse relation, for persons. -/
def converse : Donor → Donor
  | .parent => .child | .child => .parent
  | .stepparent => .stepchild | .stepchild => .stepparent
  | .grandparent => .grandchild | .grandchild => .grandparent
  | .guardian => .ward | .ward => .guardian
  | .parentInLaw => .childInLaw | .childInLaw => .parentInLaw
  | .auntOrUncle => .nieceOrNephew | .nieceOrNephew => .auntOrUncle
  | d => d

/-- **The list is not closed under its converse.** Every relation in
§ 152.025(a)(1)(A) has its converse on the list except one: a guardian's gift to
a ward qualifies, a ward's gift to a guardian does not. -/
theorem gift_list_not_symmetric (d : Donor) (h : s025a1A d = true) :
    s025a1A (converse d) = true ↔ d ≠ .guardian := by
  cases d <;> simp_all [s025a1A, converse]

/-- § 152.025(a)(3) needs both conditions: a § 501(c)(3) recipient that will not
use the vehicle for its purposes does not qualify (from an unrelated donor). -/
example : s025a { recipient501c3 := true } = false ∧
    s025a { recipient501c3 := true, usedForPurposes := true } = true := by decide

/-- § 152.024: an even exchange of two 1995 diesel tractors of 33,000 pounds
raises $10 in all, $5 from each party, and no surcharge. The zero surcharge
base is the choice recorded in `surchargeBase` (§ 152.002(b)(5)). -/
example :
    total { onRoadDiesel := true, weightLb := 33_000, modelYear := 1995 } .evenExchange
      = flat 10_00 := rfl

/-- § 152.024(b) against § 152.021(b): each party's $5 is less than the 6-1/4
percent sales tax on any price above $80 (6-1/4 percent of $80 is $5). -/
theorem even_exchange_cheaper (tc : Cents) (h : 80_00 < tc) : s024b < s021b tc := by
  simp only [s024b, s021b, flat, r625]
  dsimp only [Cents, Exact] at *
  omega

/-- § 152.024(c), as read in `s024c`: one party's payment alone does not let
title pass. -/
example : s024c true false = false ∧ s024c false true = false ∧ s024c true true = true := by
  decide

/-- More total consideration never means less tax on a retail sale, surcharge included. -/
theorem retail_monotone (v : Vehicle) (r : Bool) (a b : Cents) (h : a ≤ b) :
    total v (.retailSale a r) ≤ total v (.retailSale b r) := by
  simp only [total, baseTax, surchargeBase, surcharge, s021b]
  apply Nat.add_le_add
  · split
    · exact Nat.le_refl _
    · exact Nat.mul_le_mul_right _ h
  · split
    · exact Nat.mul_le_mul_right _ h
    · exact Nat.le_refl _

/-! ### Worked cases -/

-- A $35,000 car bought from a dealer: $2,187.50.
example : total {} (.retailSale 35_000_00) = flat 2_187_50 := rfl
-- A 1995 diesel tractor of 33,000 lb bought for $40,000: $2,500 tax + $1,000 surcharge.
example : total { onRoadDiesel := true, weightLb := 33_000, modelYear := 1995 }
    (.retailSale 40_000_00) = flat 3_500_00 := rfl
-- The same tractor, model year 1997: $2,500 + $400.
example : total { onRoadDiesel := true, weightLb := 33_000, modelYear := 1997 }
    (.retailSale 40_000_00) = flat 2_900_00 := rfl
-- A $1,000 antique brought in by a new resident: $62.50, not $90.
example : baseTax (.newResident
    { registeredInOwnName := true, exhibitionEligible := true, totalConsideration := 1_000_00 })
    = flat 62_50 := rfl
-- A $600 weekly rental: $60.  A $3,000 two-month rental: $187.50.
example : baseTax (.rental 600_00 7) = flat 60_00 := rfl
example : baseTax (.rental 3_000_00 60) = flat 187_50 := rfl

namespace CaseLaw

/-- `Vehicle.weightLb` and `s0215a`: the weight is taken as given. -/
def whichWeight : OpenQuestion where
  sections := [(.TX, "152.0215")]
  question := "§ 152.0215(a) reaches an on-road diesel motor vehicle \"over 14,000 pounds\" \
    without saying which weight (empty, gross, or rated). Which weight is meant?"
  assumed := "A single figure supplied as a fact (`Vehicle.weightLb`), compared strictly \
    against 14,000 in `s0215a`; no particular weight is chosen."

/-- `s024c` and its worked example. -/
def evenExchangeWhichTaxes : OpenQuestion where
  sections := [(.TX, "152.024")]
  question := "§ 152.024(c): \"no transfer of title in an even exchange shall be accomplished \
    until the taxes have been paid.\" Must both parties' $5 taxes be paid before either \
    title passes, or may each party's title pass once that party's own tax is paid?"
  assumed := "Both parties' taxes must be paid before either title passes (`s024c`)."

/-- `s026b_short`, `s026b_long`, `s026b`, `rental_bands_partition`, `rental_cliff`. -/
def rentalPartDays : OpenQuestion where
  sections := [(.TX, "152.026")]
  question := "§ 152.026(b) taxes a rental \"for 30 days or less\" at 10 percent and one \
    \"for longer than 30 days\" at 6-1/4 percent. How is a part day counted in the length \
    of the rental?"
  assumed := "The rental's term is counted in whole days, supplied as a fact \
    (`s026b_short`, `s026b_long`)."

/-- `s046a`, built on `s026c_shortfall`. -/
def unpaidPortion : OpenQuestion where
  sections := [(.TX, "152.046"), (.TX, "152.026")]
  question := "§ 152.046(a) requires an owner who ceases to use a vehicle for rental to \
    remit \"any unpaid portion of gross rental receipts tax imposed by Section 152.026\". \
    Does that mean the shortfall from the § 152.026(c) minimum, or also receipts tax \
    collected but not yet remitted?"
  assumed := "The shortfall from the § 152.026(c) minimum after the § 152.046(c) credit \
    (`s046a`, `s026c_shortfall`); nothing is due under (a) while rental use continues."

/-- `baseTax` on `.newResident` when `s023a` is false. -/
def newResidentFallback : OpenQuestion where
  sections := [(.TX, "152.023"), (.TX, "152.022")]
  question := "A new resident's vehicle that was neither registered in the resident's name \
    elsewhere nor leased elsewhere does not meet § 152.023(a). What tax applies: the \
    § 152.022 use tax if it was bought at retail outside the state, and none otherwise?"
  assumed := "§ 152.022 at 6-1/4 percent if `purchasedAtRetailOutside`, otherwise 0 \
    (`baseTax`), treating the resident as a Texas resident using the vehicle on Texas \
    public highways."

/-- `surchargeBase`, `total`, `new_resident_can_pay_more_than_90`. -/
def surchargeUseFrequency : OpenQuestion where
  sections := [(.TX, "152.0215"), (.TX, "152.026"), (.TX, "152.002")]
  question := "§ 152.0215(a) imposes the surcharge on \"every retail sale, lease, or use\". \
    Is it charged once per acquisition (sale, out-of-state purchase, a new resident's \
    entry, a § 152.001(1)(D) sale), or also on each rental and each later use of a \
    vehicle already surcharged? And is the base 0 for an even exchange and a qualifying gift?"
  assumed := "Once per acquisition; rentals and later use are not separately surcharged; \
    the base is 0 for an even exchange (§ 152.002(b)(5)) and a § 152.025 gift \
    (`surchargeBase`)."

/-- `surchargeBase` on a `.transfer` that meets `s094b`, `estate_and_survivorship_exempt`. -/
def exemptionReachesSurcharge : OpenQuestion where
  sections := [(.TX, "152.094"), (.TX, "152.0215")]
  question := "§ 152.094(b) says \"the taxes imposed by this chapter do not apply\" to an \
    estate-to-distributee or survivorship transfer. Is the § 152.0215 surcharge one of \
    those taxes, given that § 152.0215(b) speaks of the surcharge and \"the tax imposed \
    under this chapter\" as two things?"
  assumed := "Yes: the exemption reaches the surcharge, so such a transfer has surcharge \
    base 0 (`surchargeBase`)."

/-- `Exact`, `flat` and every amount in the file. -/
def rounding : OpenQuestion where
  sections := [(.TX, "152.021"), (.TX, "152.023"), (.TX, "152.026"), (.TX, "152.0215")]
  question := "§§ 152.021–152.026 and 152.0215 set percentages of amounts in cents without \
    saying how a result that is a fraction of a cent is rounded. Is it rounded, and how?"
  assumed := "Not rounded: amounts are kept exactly in ten-thousandths of a cent (`Exact`)."

theorem whichWeight_settled : Settled whichWeight := sorry
theorem evenExchangeWhichTaxes_settled : Settled evenExchangeWhichTaxes := sorry
theorem rentalPartDays_settled : Settled rentalPartDays := sorry
theorem unpaidPortion_settled : Settled unpaidPortion := sorry
theorem newResidentFallback_settled : Settled newResidentFallback := sorry
theorem surchargeUseFrequency_settled : Settled surchargeUseFrequency := sorry
theorem exemptionReachesSurcharge_settled : Settled exemptionReachesSurcharge := sorry
theorem rounding_settled : Settled rounding := sorry

end CaseLaw

end TxLaw.Rules.TX.MotorVehicleSalesTax
