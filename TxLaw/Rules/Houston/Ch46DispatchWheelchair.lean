import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 46, Articles VIII and X: mobile dispatch services and wheelchair accessible service providers

Written from the printed code (Supplement No. 92; Chapter 46, Articles VIII
and X, as amended through Ord. No. 2025-1050), in three passes:

1. **Types** – a dispatch registration, a wheelchair accessible vehicle.
2. **The text, section by section** – registration, records, terms, fares
   and penalties for mobile dispatch services (§§ 46-451 to 46-459); permits,
   fees, inspection, insurance, age, hails and rates for wheelchair accessible
   service providers (§§ 46-541 to 46-556).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **Two copies of the wheelchair vehicle age rule, one with a broken
  cross-reference.** § 46-456(b), in the article on dispatch services, repeats
  § 46-556(b) word for word: no wheelchair accessible vehicle "more than 15
  years old", "Except as provided in subsection (c) of this section". § 46-456
  has no (c); § 46-556(c) is the exception ("indefinitely beyond the age
  limitation" with yearly inspection). Read alone, § 46-456(b) would bar what
  § 46-556(c) allows (`age_rule_46_456_read_alone`). Part of the conflict remains.
  § 46-11.6 lets a permittee run a wheelchair accessible vehicle "beyond any
  applicable vehicle for hire age and mileage limitations prescribed in this
  chapter" if inspected before the permit expires and found compliant. That
  supplies only part of the missing exception. § 46-11.6 covers "A permittee",
  not the licensee § 46-456(b) also binds, and asks one inspection before the
  permit expires where § 46-556(c) asks one "each year"
  (`section_46_11_6_closes_only_for_permittee`, `section_46_11_6_differs`).
* **An appeal time that is never stated.** § 46-455(c) lets a denied applicant
  amend "within the time allowed for an appeal", but Article VIII allows no
  time for a first appeal; only the appeal after an amended denial has one, 15
  business days (`dispatch_first_appeal_unset`).
* **Half the fee after March 1, of a period never dated.** § 46-547(c): "an
  amount equal to ½ of the annual fee" (the ½ is on the printed page, PDF p.
  2281; text extraction drops it). The "annual fee period" has no stated start,
  so "after March 1" is uncertain for October to December. Recorded as an open
  question.
* **Every day a separate offense.** § 46-459(a): "a separate offense for each
  and every violation ... and for each day", each up to $500 under § 1-6
  (`dispatch_thirty_days`).
* **Fee "on or before" October 1, inspection "before" October 1** (§§ 46-547(a),
  46-548(b)) (`october_first_split`).
* **Insurance lapse ends a "license"** (§ 46-549(e)), as in § 46-238(e),
  where the parallel sections end the permit.
* **A reference to a repealed article.** § 46-542 excludes vehicles permitted
  "in compliance with articles II through IX"; Article IX was repealed in 2019.
  Harmless: nothing is permitted under it.

Not modelled: the content of records and quarterly lists (§§ 46-452(a),
46-453(b), 46-454(a)(3)); whether a vehicle is in "generally sound working
condition" (a Bool). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch46DispatchWheelchair

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 46-459(b) punishes "as provided in section 1-6", the general penalty
under the city's power to enforce ordinances (Local Government Code § 54.001). -/
def cites : List (Code × String) := [(.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["46-451", "46-452", "46-453", "46-454", "46-455", "46-456", "46-457", "46-458", "46-459",
   "46-541", "46-542", "46-543", "46-544", "46-545", "46-546", "46-547", "46-548", "46-549", "46-550",
   "46-551", "46-552", "46-553", "46-554", "46-555", "46-556"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Mobile dispatch services (Article VIII) -/

/-- The articles of Chapter 46 that permit vehicles, by number. -/
inductive Article where
  | taxicab | pedicab | sightseeingLimo | school | jitney | shuttle | wheelchair
  deriving DecidableEq, Repr

/-- § 46-451 "Qualified vehicles for hire means vehicles for hire authorized ...
pursuant to all articles of this chapter except article V" (school vehicles). -/
def qualified : Article → Bool
  | .school => false
  | _ => true

/-- § 46-452(b): operating a dispatch service "without a current and valid
certificate of registration". -/
def unregisteredOffense (operating registered : Bool) : Bool := operating && !registered

/-- § 46-453(a): every assigned driver licensed and every vehicle permitted. -/
def dispatchAssignmentOk (driverLicensed vehiclePermitted : Bool) (art : Article) : Bool :=
  driverLicensed && vehiclePermitted && qualified art

/-- § 46-454(c): changes in officers or partners notified "within ten days". -/
def dispatchChangeOnTime (days : Nat) : Bool := days ≤ 10

/-- § 46-455(c): the only appeal period Article VIII states, after an amended
application is denied: "within 15 business days". `none` for the first appeal. -/
def dispatchAppealDays (afterAmendment : Bool) : Option Nat :=
  if afterAmendment then some 15 else none

/-- § 46-456(a): "valid for five years from the date of issuance". -/
def registrationYears : Nat := 5

/-- §§ 46-456(b), 46-556(b): a wheelchair accessible vehicle "will be considered
to be 15 years old on September 30th of the 15th year following the
manufacturer's model year". -/
def wavFifteenOn (modelYear : Nat) : Day := date (modelYear + 15) 9 30

/-- "more than 15 years old": after that day. -/
def wavOverAge (modelYear : Nat) (d : Day) : Bool := decide ((wavFifteenOn modelYear).n < d.n)

/-- § 46-456(b) read alone: its "(c)" names nothing, so no exception. -/
def mayRun46_456 (modelYear : Nat) (d : Day) (_inspectedYearly : Bool) : Bool :=
  !wavOverAge modelYear d

/-- § 46-556(b)–(c): "indefinitely beyond the age limitation" if inspected
"each year ... prior to the expiration of the permit" and compliant. -/
def mayRun46_556 (modelYear : Nat) (d : Day) (inspectedYearly : Bool) : Bool :=
  !wavOverAge modelYear d || inspectedYearly

/-- § 46-456(b) read with § 46-11.6: for "A permittee", an age limit
"prescribed in this chapter" yields to an inspection "prior to the expiration of
the permit" with the vehicle found compliant. A licensee who is not the
permittee gets no exception from it. -/
def mayRun46_456With11_6 (modelYear : Nat) (d : Day) (permittee inspectedCompliant : Bool) : Bool :=
  !wavOverAge modelYear d || (permittee && inspectedCompliant)

/-- § 46-457: fares and "a fare rate estimator" shown on the platform. -/
def faresDisplayed (rates estimator : Bool) : Bool := rates && estimator

/-- § 46-458(a): "may not be transferred or otherwise assigned". -/
def registrationTransferable : Bool := false

/-- § 46-459(a): offenses for a violation that runs `days` days: "for each day
during which a violation is committed, permitted, or continued". -/
def dispatchOffenses (violations days : Nat) : Nat := violations * days

/-- § 46-459(b) with § 1-6(a): "a fine of not exceeding $500.00" per offense. -/
def dispatchMaxFine (violations days : Nat) : Cents :=
  perDay generalFineCap (dispatchOffenses violations days)

/-! ## 2. Wheelchair accessible service providers (Article X) -/

/-- § 46-541: Article X does not reach wheelchair accessible vehicles "operated
in accordance with a permit issued pursuant to another article". -/
def articleXApplies (permittedElsewhere : Bool) : Bool := !permittedElsewhere

/-- § 46-542: the articles whose vehicles are excluded, "articles II through IX"
(Article IX repealed by Ord. No. 2019-669). -/
def excludedArticles : List Nat := [2, 3, 4, 5, 6, 7, 8, 9]

/-- § 46-543: (a) no provider operates in the city without a Houston permit;
(b) one "permitted, licensed, or authorized by or in another jurisdiction"
(`authorizedElsewhere`) may still "discharge a passenger whose trip originated
outside of the city". -/
def providerOffense (houstonPermit originatedOutside : Bool)
    (authorizedElsewhere : Bool := false) : Bool :=
  !houstonPermit && !(authorizedElsewhere && originatedOutside)

/-- § 46-544(c): the provider applicant has (1) no § 1-10(c) conviction, (2)
identified each vehicle, with both its manufacturer's and its current seating,
(3) insurance, and (4) a place of business in the metropolitan area. Unlike the
pedicab, jitney and low-speed shuttle permits (§§ 46-151(b)(4), 46-331(b),
46-391(b)(5)), no age or driver's license is required of a natural person. -/
def providerQualified (clean vehiclesIdentified insured placeOfBusiness : Bool) : Bool :=
  clean && vehiclesIdentified && insured && placeOfBusiness

/-- §§ 46-545(c)–(d): appeal "within 15 business days"; decision "within 30
business days"; the same after an amended denial. -/
def wavAppealTimely (businessDays : Nat) : Bool := businessDays ≤ 15

/-- § 46-546, § 46-550: driving a wheelchair accessible vehicle for hire needs
an Article I license. -/
def wavUnlicensedOffense (licensed : Bool) : Bool := !licensed

/-- § 46-547(a): the fee "on or before October 1st of each year". The fee
for `year`, paid on `paid`. -/
def wavFeeOnTime (year : Nat) (paid : Day) : Bool := paid ≤ date year 10 1

/-- § 46-547(c): a permit issued, or an additional vehicle placed into service,
"after March 1" pays "an amount equal to ½ of the annual fee ... for the balance
of the annual fee period". `day` is that day of issue or placing in service.
**A choice:** the period runs from 1 October, when the fee is due, so "after
March 1" is 2 March to 30 September; an odd cent is dropped. -/
def wavFeeDue (annual : Cents) (day : Day) : Cents :=
  let (_, m, d) := day.ymd
  if (3 < m && m < 10) || (m == 3 && 1 < d) then annual / 2 else annual

/-- § 46-548(b): inspected "before October 1 of each year". -/
def wavInspectionOnTime (year : Nat) (inspected : Day) : Bool := inspected < date year 10 1

/-- § 46-548(b)(4): seats may be fewer than the manufacturer's "to accommodate
one or more wheelchairs, provided appropriate safety devices ... are
installed", never more. -/
def wavSeatsOk (installed manufacturer : Nat) (safetyDevices : Bool) : Bool :=
  installed == manufacturer || (installed < manufacturer && safetyDevices)

/-- § 46-548(a): "cleaned and disinfected at least once in each 24-hour period". -/
def wavCleanedInTime (hoursSince : Nat) : Bool := hoursSince ≤ 24

/-- § 46-549(b): "not less than $1,000,000.00 combined single limit per
accident"; (c) the city named as additional insured. -/
def wavInsuranceOk (limit : Cents) (cityInsured : Bool) : Bool :=
  dollars 1_000_000 ≤ limit && cityInsured

/-- § 46-549(d)–(e): an insurer is released on 30 days' notice; with no new
policy the permit is suspended, and after the tenth business day "the license
shall automatically terminate". -/
def wavTerminated (businessDays : Nat) : Bool := 10 < businessDays

/-- § 46-551: refusing a receipt on request after full payment. -/
def wavReceiptOffense (paidInFull requested gave : Bool) : Bool := paidInFull && requested && !gave

/-- § 46-552(a): a change of owners voids the permit unless an amendment is
filed "within ten days". -/
def wavSurvivesChange (days : Nat) : Bool := days ≤ 10

/-- § 46-553(a): "valid for five years". (b) amendments for "deleting or
substituting" vehicles; adding is not listed. -/
inductive Amendment where
  | add | delete | substitute
  deriving DecidableEq, Repr

/-- § 46-553(b): which amendments are made "without charge" under (b). -/
def freeAmendment : Amendment → Bool
  | .add => false
  | _ => true

/-- § 46-554: accepting or responding to "traditional street hail, including
hand gestures and verbal statements". -/
def hailOffense (respondedToHail : Bool) : Bool := respondedToHail

/-- § 46-555: rates may not "differ from rates approved for like service", and
must be "equivalent to the pricing for non-accessible service". -/
def wavRateOk (wavRate standardRate : Cents) : Bool := wavRate == standardRate

/-- § 46-556(a): ramp- or lift-equipped, or built or modified for wheelchairs. -/
def wavStandardOk (rampOrLift modified : Bool) : Bool := rampOrLift || modified

/-! ## 3. Statements and proofs -/

/-- A 2005 wheelchair van, inspected every year, on 1 October 2020: barred by
§ 46-456(b) read alone, allowed by § 46-556(c). -/
theorem age_rule_46_456_read_alone :
    mayRun46_456 2005 (date 2020 10 1) true = false ∧ mayRun46_556 2005 (date 2020 10 1) true = true := by
  decide

/-- § 46-11.6 closes the gap for a permittee whose vehicle is inspected every
year, and so also before the permit expires. -/
theorem section_46_11_6_closes_only_for_permittee (m : Nat) (d : Day) (b : Bool) :
    mayRun46_456With11_6 m d true b = mayRun46_556 m d b := rfl

/-- A 2005 van on 1 October 2020. A licensee who is not the permittee, inspected
yearly: § 46-556(c) lets him drive, § 46-11.6 does not reach him. A permittee
inspected once before the permit expires, but not yearly: the other way. -/
theorem section_46_11_6_differs :
    mayRun46_456With11_6 2005 (date 2020 10 1) false true = false ∧
    mayRun46_556 2005 (date 2020 10 1) true = true ∧
    mayRun46_456With11_6 2005 (date 2020 10 1) true true = true ∧
    mayRun46_556 2005 (date 2020 10 1) false = false := by decide

/-- The two copies agree on 30 September, and for every vehicle not yet over age. -/
theorem age_rules_agree_before (m : Nat) (d : Day) (b : Bool) (h : wavOverAge m d = false) :
    mayRun46_456 m d b = mayRun46_556 m d b := by
  simp [mayRun46_456, mayRun46_556, h]

/-- Article VIII states no time for a first appeal. -/
theorem dispatch_first_appeal_unset : dispatchAppealDays false = none ∧ dispatchAppealDays true = some 15 := by
  decide

/-- One violation continued for 30 days: 30 offenses, up to $15,000. -/
theorem dispatch_thirty_days : dispatchOffenses 1 30 = 30 ∧ dispatchMaxFine 1 30 = dollars 15_000 := by decide

/-- School vehicles are the only class a dispatch service may not send. -/
theorem only_school_unqualified (a : Article) : qualified a = false ↔ a = .school := by
  cases a <;> decide

/-- October 1: fee on time, inspection late. -/
theorem october_first_split (y : Nat) : wavFeeOnTime y (date y 10 1) = true ∧
    wavInspectionOnTime y (date y 10 1) = false := by
  simp only [wavFeeOnTime, wavInspectionOnTime, decide_eq_true_eq, decide_eq_false_iff_not]
  exact ⟨Nat.le_refl _, Nat.lt_irrefl _⟩

/-- § 46-543: a provider authorized elsewhere may bring a rider in, not pick one
up; one authorized nowhere may do neither. -/
example : providerOffense false true true = false ∧ providerOffense false false true = true ∧
    providerOffense false true = true := by decide

/-- § 46-547(c): half from 2 March; the whole fee on 1 March and in October. -/
example : wavFeeDue (dollars 100) (date 2027 3 2) = dollars 50 ∧
    wavFeeDue (dollars 100) (date 2027 3 1) = dollars 100 ∧
    wavFeeDue (dollars 100) (date 2027 10 1) = dollars 100 := by decide

/-- § 46-548(b)(4): removing a seat for a wheelchair is fine with tie-downs, not without. -/
example : wavSeatsOk 6 7 true = true ∧ wavSeatsOk 6 7 false = false ∧ wavSeatsOk 8 7 true = false := by
  decide

/-- § 46-555: a wheelchair trip priced one cent above the standard is unlawful. -/
example : wavRateOk 1501 1500 = false ∧ wavRateOk 1500 1500 = true := by decide

/-- § 46-544(c): a provider without a place of business in the metropolitan area does not qualify. -/
example : providerQualified true true true false = false ∧ providerQualified true true true true = true := by
  decide

/-- § 46-542: the exclusion still names the repealed Article IX. -/
example : 9 ∈ excludedArticles := by decide

/-- § 46-549: $1,000,000 with the city named. -/
example : wavInsuranceOk (dollars 1_000_000) true = true ∧
    wavInsuranceOk (dollars 1_000_000) false = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def wavFeePeriod : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 46-547(c): when does the 'annual fee period' begin, so \
    that a permit issued in October, November or December is or is not one issued \
    'after March 1'?"
  assumed := "1 October, the date the fee is due (`wavFeeDue`): those months pay the \
    whole fee."

def dispatchAppealTime : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 46-455(c): what is 'the time allowed for an appeal' of a first \
    denial of a dispatch registration?"
  assumed := "Unset (`dispatchAppealDays false = none`); 15 business days by analogy."

theorem wavFeePeriod_settled : Settled wavFeePeriod := sorry
theorem dispatchAppealTime_settled : Settled dispatchAppealTime := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch46DispatchWheelchair
