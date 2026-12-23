import TxLaw.Rules.Core

/-!
# Property Code § 24.005: notice to vacate before an eviction suit

Written from the official text as downloaded (current through the 89th
Legislature, 2025; the version in force from 1 January 2026, as amended by
S.B. 38): the facts asked about, the text subsection by subsection, what follows.

Before a landlord files a forcible detainer suit, the landlord gives written
notice to vacate: at least three days unless the lease sets a shorter or longer
period, and at least 30 days for a residential tenant of a building bought at a
tax or trustee's foreclosure sale who paid on time and whom the purchaser will not
keep. The form depends on why: nonpayment alone, for a tenant never late before
the month of the notice, needs a notice to pay rent or vacate. The notice is
delivered by one of the (f-3) methods, or actually received.

Modelled: the length of notice ((a), (b), (c)); the form of notice ((a)); the
delivery methods ((f-3), (f-4)); the earliest day suit may be filed.

Not modelled: the tenancy termination requirements of § 91.001 for a holdover; a
forcible entry notice under (d) (oral or written, immediate or by a deadline, so no
period is computed); federal notice periods and the writ-of-possession wait
((c-1)); concurrent response periods ((e)); the text in force before 1 January
2026, which had different delivery rules in the repealed (f), (f-1), (f-2), (g),
(h), (i); the content of a "notice to pay rent or vacate". This is a reading aid,
not legal advice.
-/

namespace TxLaw.Rules.PR.EvictionNotice

open TxLaw.Rules

/-! ## 1. Types -/

/-- Who the occupant is. -/
inductive Occupant where
  /-- (a): "a tenant under a written lease or oral rental agreement" who defaults or
  holds over -/
  | leaseTenant
  /-- (b): "a tenant at will or by sufferance" -/
  | atWillOrSufferance
  /-- (c): "a tenant of a person who acquired possession by forcible entry" -/
  | tenantOfForcibleEntrant
  /-- (d): the occupant's own entry "was a forcible entry under Section 24.001" -/
  | forcibleEntrant
  deriving DecidableEq, Repr

/-- Why the landlord ends the right of possession, for the form of notice in (a). -/
inductive Ground where
  /-- "terminated based solely on nonpayment of rent" -/
  | nonpaymentOnly
  /-- Any other ground, or nonpayment with another ground. -/
  | other
  deriving DecidableEq, Repr

/-- How a notice reached the tenant, for (f-3). -/
inductive Delivery where
  /-- (f-3)(1) "mail, including first class mail, registered mail, certified mail,
  or a delivery service" -/
  | mail
  /-- (f-3)(2) "delivery to the inside of the premises, in a conspicuous place" -/
  | insidePremises
  /-- (f-3)(3) "hand delivery to any tenant of the premises who is 16 years of age
  or older" (the age of the tenant who received it) -/
  | hand (recipientAge : Nat)
  /-- (f-3)(4) "if the parties have agreed in writing, electronic communication" -/
  | electronic (agreedInWriting : Bool)
  /-- Anything else, such as posting on the outside of the door. -/
  | other
  deriving DecidableEq, Repr

/-- The form the notice took. -/
inductive Form where
  | payOrVacate | vacate
  deriving DecidableEq, Repr

/-- What § 24.005 asks about a notice. -/
structure Facts where
  occupant : Occupant
  ground : Ground := .other
  /-- (a): "was not late or delinquent in paying rent to the landlord before the
  month in which the notice is given" -/
  notLateBeforeNoticeMonth : Bool := false
  /-- "unless the parties have contracted for a shorter or longer notice period in a
  written lease or agreement", in days. (a), (b) -/
  contractedDays : Option Nat := none
  /-- (b): the building "is purchased at a tax foreclosure sale or a trustee's
  foreclosure sale under a lien superior to the tenant's lease". -/
  boughtAtForeclosure : Bool := false
  /-- The tenant is a residential tenant. (b) -/
  residential : Bool := false
  /-- "the tenant timely pays rent and is not otherwise in default". (b) -/
  timelyAndNotInDefault : Bool := false
  /-- "the purchaser chooses not to continue the lease". (b) -/
  purchaserEndsLease : Bool := false
  /-- The form of the notice given. -/
  form : Form := .vacate
  /-- How the notice was delivered. -/
  delivery : Delivery := .mail
  /-- The tenant "actually receives the notice". (f-4) -/
  actuallyReceived : Bool := false
  /-- The day the notice was given. -/
  noticeGiven : Day
  deriving DecidableEq, Repr

/-! ## 2. The text, subsection by subsection -/

/-- (b), second sentence: the 30-day foreclosure-purchaser rule applies. -/
def foreclosurePurchaser (f : Facts) : Bool :=
  f.occupant == .atWillOrSufferance && f.boughtAtForeclosure && f.residential &&
    f.timelyAndNotInDefault && f.purchaserEndsLease

/-- Days of written notice required. (a)–(c): three, "unless the parties have
contracted for a shorter or longer notice period"; (b): 30 for the foreclosure
purchaser. **A choice:** the 30-day rule is a minimum a lease cannot shorten (the
contracting exception is in the first sentence of (b), and the 30 days is a separate
sentence). See `CaseLaw.leaseShortensForeclosure30`. Nothing is computed for (d),
where the notice may be oral and immediate. -/
def requiredDays (f : Facts) : Option Nat :=
  match f.occupant with
  | .forcibleEntrant => none
  | _ => if foreclosurePurchaser f then some 30 else some (f.contractedDays.getD 3)

/-- (a): the form of notice. "shall be given in the form of a notice to pay rent or
vacate" for a tenant whose right ends "solely on nonpayment of rent" and who was not
late before the month of the notice; otherwise either form "may" be used. -/
def formOk (f : Facts) : Bool :=
  match f.occupant with
  | .leaseTenant =>
      if f.ground == .nonpaymentOnly && f.notLateBeforeNoticeMonth then f.form == .payOrVacate
      else true
  | _ => true

/-- (f-3), (f-4): the notice was delivered by a listed method, or actually received. -/
def deliveryOk (f : Facts) : Bool :=
  f.actuallyReceived ||
    match f.delivery with
    | .mail | .insidePremises => true
    | .hand age => 16 ≤ age
    | .electronic agreed => agreed
    | .other => false

/-- The earliest day a suit may be filed. **A choice:** "at least three days' written
notice ... before the landlord files" means suit on or after the day the notice was
given plus the days; day one is the day after delivery (Gov't Code § 311.014(a)). See
`CaseLaw.dayOfDeliveryCounts`. `none` for (d), where no period is computed. -/
def earliestFiling (f : Facts) : Option Day := (requiredDays f).map fun n => f.noticeGiven.plus n

/-- May the landlord file on `d`? Notice period run, form and delivery right. -/
def mayFile (f : Facts) (d : Day) : Bool :=
  match earliestFiling f with
  | some e => e ≤ d && formOk f && deliveryOk f
  | none => false

/-! ## 3. Citations -/

/-- The sections this file reads. -/
def cites : List (Code × String) := [(.PR, "24.005"), (.PR, "24.001"), (.PR, "91.001")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ## 4. Statements and proofs -/

/-- A month-to-month tenant, notice mailed on Monday 4 January 2027. -/
def basic : Facts := { occupant := .leaseTenant, noticeGiven := date 2027 1 4 }

/-- Three days by default: suit on the 7th, not the 6th. -/
example : mayFile basic (date 2027 1 7) = true ∧ mayFile basic (date 2027 1 6) = false := by decide

/-- A lease that sets one day shortens it; one that sets ten lengthens it. -/
example : earliestFiling { basic with contractedDays := some 1 } = some (date 2027 1 5) ∧
    earliestFiling { basic with contractedDays := some 10 } = some (date 2027 1 14) := by decide

/-- The foreclosure purchaser needs 30 days, whatever the lease says. -/
def foreclosure : Facts :=
  { occupant := .atWillOrSufferance, boughtAtForeclosure := true, residential := true,
    timelyAndNotInDefault := true, purchaserEndsLease := true, contractedDays := some 3,
    noticeGiven := date 2027 1 4 }

example : requiredDays foreclosure = some 30 := by decide

/-- Without any one of the foreclosure conditions it is the ordinary three days. -/
example : requiredDays { foreclosure with timelyAndNotInDefault := false } = some 3 := by decide

/-- Nonpayment alone, tenant never late before the month: only a pay-or-vacate notice. -/
def paying : Facts :=
  { basic with ground := .nonpaymentOnly, notLateBeforeNoticeMonth := true }

example : formOk paying = false ∧ formOk { paying with form := .payOrVacate } = true := by decide

/-- A tenant who was late before may get either form. -/
example : formOk { paying with notLateBeforeNoticeMonth := false } = true := by decide

/-- Delivery: mail and inside-the-premises work, posting outside does not, unless the
tenant actually received it. -/
example : deliveryOk basic = true ∧ deliveryOk { basic with delivery := .other } = false ∧
    deliveryOk { basic with delivery := .other, actuallyReceived := true } = true := by decide

/-- Hand delivery needs a tenant who is 16 or older; electronic delivery needs a
written agreement. -/
example : deliveryOk { basic with delivery := .hand 15 } = false ∧
    deliveryOk { basic with delivery := .hand 16 } = true ∧
    deliveryOk { basic with delivery := .electronic false } = false ∧
    deliveryOk { basic with delivery := .electronic true } = true := by decide

/-- Suit is never allowed before the notice is given. -/
theorem no_suit_before_notice (f : Facts) (d : Day) (h : mayFile f d = true) :
    f.noticeGiven ≤ d := by
  unfold mayFile at h
  cases he : earliestFiling f with
  | none => simp [he] at h
  | some e =>
    simp only [he, Bool.and_eq_true, decide_eq_true_eq] at h
    unfold earliestFiling at he
    cases hr : requiredDays f with
    | none => simp [hr] at he
    | some n =>
      simp only [hr, Option.map_some, Option.some.injEq] at he
      have h1 := h.1.1
      subst he
      simp only [Day.le_def, LawCore.Day.plus] at h1 ⊢
      omega

/-- A forcible entrant gets no computed period: (d) asks for oral or written notice, by
an immediate or later deadline, so no day count is modelled. -/
theorem forcible_entrant_has_no_period (f : Facts) (h : f.occupant = .forcibleEntrant) :
    requiredDays f = none := by
  simp [requiredDays, h]

/-- The foreclosure purchaser's period is 30 days, whatever the lease says. -/
theorem foreclosure_is_30 (f : Facts) (h : foreclosurePurchaser f = true) :
    requiredDays f = some 30 := by
  have : f.occupant ≠ .forcibleEntrant := by
    intro e; simp [foreclosurePurchaser, e] at h
  simp [requiredDays, h]

/-! ## 5. What the text leaves open -/

namespace CaseLaw

/-- `requiredDays`. -/
def leaseShortensForeclosure30 : OpenQuestion where
  sections := [(.PR, "24.005")]
  question := "Subsection (b) lets the parties contract for a shorter or longer notice \
    period, then gives a foreclosure purchaser 'at least 30 days'. Can a lease signed \
    before the foreclosure shorten the 30 days?"
  assumed := "No: the 30 days is a floor for that purchaser (`requiredDays` returns 30 \
    for `foreclosurePurchaser` whatever `contractedDays` says)."

theorem leaseShortensForeclosure30_settled : Settled leaseShortensForeclosure30 := sorry

/-- `earliestFiling`. -/
def dayOfDeliveryCounts : OpenQuestion where
  sections := [(.PR, "24.005")]
  question := "A landlord must give 'at least three days' written notice ... before the \
    landlord files'. If the notice is delivered on the 4th, is suit on the 7th allowed, \
    or only on the 8th?"
  assumed := "On the 7th: the day of delivery is excluded and the last day is included \
    (`noticeGiven.plus n`), as Gov't Code § 311.014(a) counts."

theorem dayOfDeliveryCounts_settled : Settled dayOfDeliveryCounts := sorry

end CaseLaw

end TxLaw.Rules.PR.EvictionNotice
