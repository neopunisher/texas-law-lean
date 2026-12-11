import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 15, Subchapter 15E: Minimum Wage Policy for Contract Workers

A rules block for the "Contractor Minimum Wage Policy" (Order of 03-27-2025),
written from the county code text as downloaded
(`data/derived/harris/text.jsonl`). Three passes, as in `TxLaw.Rules.Theft`:
1. types, 2. the text clause by clause, 3. statements and proofs, with worked
cases.

What is modelled: § 2 scope; § 3 the wage floor ($21.65 an hour, adjusted
yearly by the MIT Living Wage Calculator); § 4 the definitions (Contractor
Staff, Directly Assigned, Emergency Contracts, Goods, Services, Subcontractor);
§ 5 which contracts the Policy reaches, its eleven exemptions, the start date,
the initial-term rate and the higher-rate rule; § 6 administration, the yearly
adjustment calendar, self-certification, recordkeeping and the remedies;
§ 7 the savings clauses.

Units: money in cents (`$21.65` is `2165`), dates as `yyyymmdd` numbers.
The MIT figure for a year is not in the text: it is a parameter (`mit`).

Findings, each stated as a theorem or named in a comment:

* § 3 says "no less than $21.65 per hour, adjusted annually" by the MIT
  figure. Whether $21.65 stays a floor if the MIT figure falls below it is
  open; the two readings differ (`adjustment_readings_differ`).
* § 5 reaches contracts "solicited on or after July 1, 2025" and excludes
  contracts "executed prior to adoption" (March 27, 2025). A contract
  solicited in April 2025 and executed in August 2025 is neither: the Policy
  does not reach it, and the second rule does no work for it (`gap_window`).
* § 4 "Services" already leaves out professional and consulting services under
  Gov't Code ch. 2254, and § 5 exempts them again (`professional_twice`).
* § 2 says the Policy "applies to all work solicited to be performed on County
  property or County projects"; § 5 exempts eleven kinds of contract, so "all"
  is not all (`purpose_overstates`).
* § 5's $50,000 threshold is "per year" and its footnote ties it to "the formal
  procurement threshold"; a multi-year contract of $40,000 a year is exempt
  whatever its total (`per_year_threshold`).
* § 5: the rate as of the solicitation date "will apply to the initial
  contract term", but § 6 updates renewal contracts "per their renewal cycle".
  Read together: initial term fixed, each renewal takes the then-current rate.

Not modelled: the reporting hotline and the County's other policies on
probation, suspension and debarment. This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.ProcurementMinimumWage

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The § 5 exemptions, (1)–(11), plus a non-exempt contract. -/
inductive Kind where
  | interlocal | cooperativePurchasing | soleSource | emergency
  /-- (5) goods, and services ancillary to goods; a "Supplier". -/
  | goodsOrAncillary
  | saleOfCountyProperty
  /-- (8) funds whose conditions prohibit the Policy (federal funds alone do not). -/
  | fundsProhibit
  | professionalServices2254
  | discretionaryExemption262_024
  | waivedByCommissionersCourt
  | services
  deriving DecidableEq, Repr

/-- A County contract as § 5 asks about it. -/
structure Contract where
  kind : Kind
  /-- Total value per year, in cents (§ 5(7)). -/
  valuePerYear : Nat
  /-- Date solicited, `yyyymmdd`. -/
  solicited : Nat
  /-- Date executed, `yyyymmdd`. -/
  executed : Nat
  /-- An extension, renewal or option exercise of a contract executed before
  adoption. -/
  continuesPreAdoptionContract : Bool := false
  deriving DecidableEq, Repr

/-- A worker, for § 4 "Contractor Staff" and "Directly Assigned". -/
structure Worker where
  /-- Personnel of the Prime Contractor or of a Subcontractor at any tier
  (full-time, part-time, temporary or seasonal). -/
  ofPrimeOrSub : Bool
  /-- Provides services to the County under the contract. -/
  directlyAssigned : Bool
  deriving DecidableEq, Repr

/-- § 6: what a Contractor found in violation may face. -/
inductive Remedy where
  | contractRemedies -- up to withholding payment or termination
  | negativeImpactOnFutureSolicitations
  | probationSuspensionDebarment
  | backWages
  | otherLegalOptions
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 7: adopted March 27, 2025. -/
def adoptionDate : Nat := 20250327

/-- § 5: "all applicable contracts solicited on or after July 1, 2025". -/
def startDate : Nat := 20250701

/-- § 3: "no less than $21.65 per hour", in cents. -/
def baseRate : Nat := 2165

/-- § 3 and § 6, reading A: each fiscal year's rate is the MIT figure, with
$21.65 a floor throughout ("no less than"). -/
def rateFloored (mit : Nat) : Nat := max baseRate mit

/-- § 3 and § 6, reading B: each year's rate is simply the MIT figure (the
$21.65 was the first year's figure). -/
def rateTracking (mit : Nat) : Nat := mit

/-- § 4, "Contractor Staff" who are "Directly Assigned": the workers covered
(§ 5: "contractor staff of the prime contractor and all tiers of
subcontracting"). -/
def covered (w : Worker) : Bool := w.ofPrimeOrSub && w.directlyAssigned

/-- § 4, "Services": labor or professional work, "but does not include
professional service or consulting services subject to Chapter 2254". -/
def isServices : Kind → Bool
  | .services => true
  | _ => false

/-- § 5(1)–(11): the exempt kinds. -/
def exemptKind : Kind → Bool
  | .services => false
  | _ => true

/-- § 5(7): "Contracts with a total value of less than $50,000 per year". -/
def thresholdPerYear : Nat := 50_000_00

/-- § 5: does the Policy reach the contract? Solicited on or after July 1,
2025; not a pre-adoption contract or a continuation of one; not exempt. -/
def applies (c : Contract) : Bool :=
  startDate ≤ c.solicited && !(c.executed < adoptionDate) && !c.continuesPreAdoptionContract
    && !exemptKind c.kind && thresholdPerYear ≤ c.valuePerYear

/-- § 5: "If any law, rule, regulation, or policy requires a higher minimum
wage rate ... the higher minimum wage rate applies." -/
def effectiveRate (policyRate otherRequired : Nat) : Nat := max policyRate otherRequired

/-- § 3, § 5: the wage paid complies. Only "work under the contract with
Harris County" is reached; bidders may pay more. -/
def complies (paid policyRate otherRequired : Nat) : Bool :=
  effectiveRate policyRate otherRequired ≤ paid

/-- § 5 and § 6: the rate a contract carries: the solicitation-date rate for
the initial term, the then-current rate at each renewal. -/
def contractRate (rateAtSolicitation rateAtRenewal : Nat) (inRenewal : Bool) : Nat :=
  if inRenewal then rateAtRenewal else rateAtSolicitation

/-- § 6: the fiscal year starts October 1; OMB tells the Purchasing Agent the
new wage "by May 31st of each year". Dates `yyyymmdd` within one year. -/
def ombNoticeTimely (year notified : Nat) : Bool := notified ≤ year * 10_000 + 531

def fiscalYearStart (year : Nat) : Nat := year * 10_000 + 1001

/-- § 6, Compliance: "To be considered responsive, Contractors submitting an
offer must self-certify". -/
def responsive (selfCertified : Bool) : Bool := selfCertified

/-- § 6, Recordkeeping: "Prime Contractors (not subcontractors) shall maintain
all records". -/
def mustKeepRecords (isPrime : Bool) : Bool := isPrime

/-- § 6: wage documentation "should not include personally identifiable
information" but shows roles, worker counts and wage rates. -/
structure WageRecord where
  roles : List String
  workers : Nat
  rates : List Nat
  hasPII : Bool := false
  deriving DecidableEq, Repr

def recordProper (r : WageRecord) : Bool := !r.hasPII

/-- § 6: the remedies. -/
def remedies : List Remedy :=
  [.contractRemedies, .negativeImpactOnFutureSolicitations, .probationSuspensionDebarment,
   .backWages, .otherLegalOptions]

/-- § 6: compliance reviews "before the award ... or whenever it deems it
necessary after"; the Auditor may audit any eligible contract. -/
def mayReview (_beforeAward : Bool) : Bool := true

/-- § 7: the Policy "is not intended to, and does not, create any right or
benefit ... enforceable at law or in equity by any party against the County",
and is "subject to the availability of appropriations". -/
def privateRightAgainstCounty : Bool := false

def implementedIf (appropriationsAvailable : Bool) : Bool := appropriationsAvailable

/-- § 2: the purpose clause's scope, "all work solicited to be performed on
County property or County projects". -/
def purposeScope (onCountyPropertyOrProject : Bool) : Bool := onCountyPropertyOrProject

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(15, "Sec_2_Purpose"),
   (15, "Sec_3_Policy"),
   (15, "Sec_4_Definitions,_Minimum_Wage_Policy_For_Contract_Workers"),
   (15, "Sec_5_Scope_And_Applicability"),
   (15, "Sec_6_Administration_And_Compliance"),
   (15, "Sec_7_Miscellaneous")
  ]

#guard countyCitesExist countyCites

def cites : List (Code × String) := [(.GV, "2254.002"), (.LG, "262.024")]

#guard citesExist cites

/-! ## 3. Statements and proofs -/

/-- The floor holds on reading A whatever the MIT figure. -/
theorem floored_at_least_base (mit : Nat) : baseRate ≤ rateFloored mit := Nat.le_max_left _ _

/-- The readings differ when the MIT figure falls below $21.65. -/
theorem adjustment_readings_differ : rateFloored 2000 ≠ rateTracking 2000 := by decide

/-- They agree when it does not. -/
theorem readings_agree_above (mit : Nat) (h : baseRate ≤ mit) : rateFloored mit = rateTracking mit := by
  simp [rateFloored, rateTracking]; exact Nat.max_eq_right h

/-- A higher legal rate always wins, and the Policy rate is never undercut. -/
theorem higher_rate_wins (p o : Nat) : p ≤ effectiveRate p o ∧ o ≤ effectiveRate p o :=
  ⟨Nat.le_max_left _ _, Nat.le_max_right _ _⟩

/-- Solicited April 2025, executed August 2025: neither reached (§ 5 first
rule) nor excluded as pre-adoption (§ 5 second rule); the Policy does not
reach it. -/
theorem gap_window :
    let c : Contract := { kind := .services, valuePerYear := 100_000_00,
                          solicited := 20250415, executed := 20250815 }
    applies c = false ∧ c.executed < adoptionDate = false := by decide

/-- Professional services under ch. 2254 are both outside "Services" and
exempt: the exemption repeats the definition. -/
theorem professional_twice :
    isServices .professionalServices2254 = false ∧ exemptKind .professionalServices2254 = true :=
  ⟨rfl, rfl⟩

/-- § 2's "all work" is overstated: a contract for work on County property can
be exempt. -/
theorem purpose_overstates :
    purposeScope true = true ∧
    applies { kind := .emergency, valuePerYear := 1_000_000_00, solicited := 20260101,
              executed := 20260201 } = false := by decide

/-- A $40,000-a-year five-year contract ($200,000 in all) is exempt. -/
theorem per_year_threshold :
    applies { kind := .services, valuePerYear := 40_000_00, solicited := 20260101,
              executed := 20260201 } = false := by decide

/-- $50,000 a year exactly is not "less than $50,000" and is reached. -/
example : applies { kind := .services, valuePerYear := 50_000_00, solicited := 20260101,
                    executed := 20260201 } = true := by decide

/-- Every exempt kind is outside the Policy, whatever its value or date. -/
theorem exempt_never_applies (c : Contract) (h : exemptKind c.kind = true) : applies c = false := by
  simp [applies, h]

/-- Renewals of contracts in place before adoption are never reached. -/
theorem preadoption_renewals (c : Contract) (h : c.continuesPreAdoptionContract = true) :
    applies c = false := by simp [applies, h]

/-- Paying $21.64 when the rate is $21.65 does not comply. -/
example : complies 2164 baseRate 0 = false := by decide
example : complies 2165 baseRate 725 = true := by decide

/-- A full-time year (2,080 hours) at $21.65 is $45,032. -/
example : 2080 * baseRate = 45_032_00 := by decide

/-- The notice comes four months before the fiscal year it sets. -/
example : ombNoticeTimely 2025 20250531 = true ∧ fiscalYearStart 2025 = 20251001 := by decide

/-- Subcontractors keep no records under § 6; only Primes do. -/
theorem subs_keep_no_records : mustKeepRecords false = false := rfl

/-- Only directly assigned staff are covered: a supplier's driver is not. -/
example : covered { ofPrimeOrSub := true, directlyAssigned := false } = false := rfl

end TxLaw.Harris.Rules.ProcurementMinimumWage
