import TxLaw.Rules.Core
import TxLaw.Rules.PR.EvictionDeficiencyAndCovenants

/-!
# Property Code §§ 5.077, 12.007, 12.0071, 13.001: accounting, lis pendens, recording

Four sections Texas courts cite often, from the official text, current through
the 2025 sessions, with the neighbouring provisions they turn on.

**Modelled.**
- § 5.077(a)-(e): the annual statement under an executory contract: its
  deadline, its contents, the two damage tiers, and conversion of title. With it,
  who the subchapter reaches (§ 5.062, including the short lease with an option),
  the insurance evidence of § 5.070(a)(2), a statement made by the seller's
  agent (§ 5.080), and Chapter 41 of the Civil Practice and Remedies Code as a
  court has applied it to the liquidated damages.
- § 12.007(a)-(d): who may file a lis pendens, where, what it states, how the
  clerk indexes it and who must be served.
- § 12.0071(a)-(g): the motion to expunge, its grounds and notice, and what a
  recorded order of expunction does.
- § 13.001(a)-(c): when an unrecorded instrument is void, and on whom it binds,
  with the county of recording (§§ 11.001(a), 13.003), record notice (§ 13.002)
  and the effect of a recorded lis pendens (§ 13.004(a)-(b)).

**Dated text.**
- § 5.077(c): H.B. 1823 (79th Leg.) § 5, effective 1 September 2005, split the
  single rule ($250 a day, no cap, any seller) into (c) and (d). The act has no
  transition clause for § 5.077 (`CaseLaw.accrualAcross2005`).
- § 5.077(e): H.B. 311 (84th Leg.) §§ 6, 9(d): contracts converted to transfer
  legal title on or after 1 September 2015.
- § 5.062(a)(2), (b)(2)(B)-(C), (e)-(g): H.B. 1823 §§ 2, 7(a): contracts entered
  into on or after 1 January 2006. For an earlier contract (b) takes out only the
  sale of state land and a sale by the Veterans' Land Board.
- §§ 12.007(d), 12.0071: H.B. 396 (81st Leg.) § 3: notices filed on or after 1
  September 2009.
- § 12.0071(f): S.B. 1955 (85th Leg.) § 2: certified copies recorded on or after
  1 September 2017. The 2009 text is modelled for earlier ones.
- § 13.004: S.B. 1187 (82nd Leg.) § 2: "and indexed" applies to notices filed on
  or after 1 September 2011.

**Not modelled.** Statements due before January 2002 (the text before Acts 2001,
ch. 693, gave a payment deduction instead). The subchapter's other duties and
remedies (disclosures, recording, cancellation, default, conversion, title
transfer). The standard of care for "reasonable attorney's
fees". The further limit of Civ. Prac. & Rem. Code § 41.008 on the liquidated
damages (see `TxLaw/Rules/CP/ExemplaryDamagesCap.lean`) and the jury unanimity of
§ 41.003(d). Whether a pleading holds a "real property claim" and whether its
probable validity is shown (findings). The manner of service. Cancellation of a
lis pendens on a deposit or undertaking (§ 12.008). The utility security
interests of § 11.001(a)'s second sentence. Chain-of-title limits on record
notice, inquiry notice and its sources, equitable estoppel, and what makes
consideration "valuable" (findings or case doctrine).

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.PR.LisPendensRecordingAndExecutoryContracts

open TxLaw.Rules.PR.EvictionDeficiencyAndCovenants (OtherDamages Proof)

/-- A county, by name. -/
abbrev County := String

/-! ## § 5.062: which transactions the subchapter reaches -/

/-- What is shown about the property's use as a home. -/
inductive UseEvidence where
  /-- "used or to be used as" the residence of the purchaser (degree 0) or of a
  person related to the purchaser in that degree "by consanguinity or affinity". -/
  | residenceOf (degree : Nat)
  /-- Shown not to be such a residence. -/
  | shownOtherwise
  | noEvidence
  deriving DecidableEq, Repr

/-- Who sells, for § 5.062(b). -/
inductive Seller where
  | private_
  /-- (b)(1) "the sale of state land". -/
  | stateLand
  /-- (b)(2)(A). -/
  | veteransLandBoard
  /-- (b)(2)(B): "this state or a political subdivision of this state". -/
  | stateOrSubdivision
  /-- (b)(2)(C): an entity "created to act on behalf of" either. -/
  | publicEntity
  deriving DecidableEq, Repr

inductive Form where
  | contractForDeed
  /-- (a)(2): an option to purchase "that includes or is combined or executed
  concurrently with a residential lease agreement". -/
  | leaseWithOption
  deriving DecidableEq, Repr

structure Contract where
  /-- "the date of the final execution of the executory contract". -/
  executed : Day
  form : Form := .contractForDeed
  use : UseEvidence := .residenceOf 0
  /-- The lot in thousandths of an acre: "one acre or less" is 1000 or less. -/
  milliAcres : Nat := 500
  seller : Seller := .private_
  /-- (c): the day by which the contract "provides for the delivery of a deed". -/
  deedDue : Option Day := none
  /-- (d)(1): the degree of the purchaser's relation to the seller, if any. -/
  kinDegree : Option Nat := none
  /-- (d)(2): waived "in a written agreement". -/
  writtenWaiver : Bool := false
  /-- (f): the day the contract's term ends. -/
  termEnds : Day := date 2100 1 1
  /-- (f): since when these parties (or the seller's or purchaser's assignee,
  agent or affiliate) have been parties to an executory contract to purchase this
  property. -/
  partiesSince : Day := executed
  /-- (f): the day they stopped being parties to any such contract, where that is
  not the day this one ran out or was closed early (they went on under a renewal
  or held over, say). -/
  partiesUntil : Option Day := none
  deriving Repr

/-- How the contract stopped running. -/
inductive Ending where
  /-- The purchaser "obtains title to the property by conversion or any other
  process". -/
  | titleObtained (on_ : Day)
  /-- Terminated without title passing. -/
  | terminated (on_ : Day)
  deriving DecidableEq, Repr

/-- The day H.B. 1823's § 5.062 reaches contracts from (§ 7(a)): the lease with an
option, subsections (e)-(g), and the exclusions in (b)(2)(B) and (C). -/
def leaseOptionRuleFrom : Day := date 2006 1 1

/-- § 5.062(a)(1): "a lot measuring one acre or less is presumed to be
residential property". The presumption gives way to evidence. -/
def s5062_residential (c : Contract) : Bool :=
  match c.use with
  | .residenceOf d => d ≤ 2
  | .shownOtherwise => false
  | .noEvidence => c.milliAcres ≤ 1000

/-- § 5.062(b): "the sale of state land" or a sale by the Veterans' Land Board,
under either text; a sale by "this state or a political subdivision", or by an
entity created to act for one, only for a contract entered into on or after 1
January 2006, when H.B. 1823 added (b)(2)(B) and (C). -/
def s5062_b (c : Contract) : Bool :=
  match c.seller with
  | .private_ => false
  | .stateLand | .veteransLandBoard => true
  | .stateOrSubdivision | .publicEntity => decide (leaseOptionRuleFrom ≤ c.executed)

/-- § 5.062(c): delivery of a deed "within 180 days of the date of the final
execution". -/
def s5062_c (c : Contract) : Bool :=
  match c.deedDue with
  | some d => d ≤ c.executed.plus 180
  | none => false

/-- § 5.062(d): related "within the second degree" and "has waived". Both. -/
def s5062_d (c : Contract) : Bool :=
  (match c.kinDegree with | some d => d ≤ 2 | none => false) && c.writtenWaiver

/-- (f): the day the parties stopped, or are to stop, being parties: the day shown,
otherwise the end of the term, or the day the contract was closed early by title
or termination. -/
def partiesEnd (c : Contract) (ending : Option Ending) : Day :=
  c.partiesUntil.getD <|
    match ending with
    | some (.titleObtained d) | some (.terminated d) => c.termEnds.earlier d
    | none => c.termEnds

/-- § 5.062(f): a lease with option "if the term of the contract is three years or
less and" the parties "have not been parties" to one "for longer than three
years", looked at on the day `asOf`. How long they have been parties runs from
`partiesSince` to `asOf`, or to the day they stopped being parties if that came
first: time passing after that adds nothing. Section 5.077 is not among the
sections (f) lists, so where this is true § 5.077 does not apply. -/
def s5062_f (c : Contract) (asOf : Day) (ending : Option Ending := none) : Bool :=
  c.form == .leaseWithOption && decide (c.termEnds ≤ plusYears c.executed 3) &&
    decide (asOf.earlier (partiesEnd c ending) ≤ plusYears c.partiesSince 3)

/-- Does § 5.077 reach the contract on the day `asOf`? Under § 5.062(a)(2) a
lease with an option is an executory contract only if entered into on or after 1
January 2006; this file does not ask whether an earlier one was otherwise
executory. -/
def s5077_applies (c : Contract) (asOf : Day) (ending : Option Ending := none) : Bool :=
  s5062_residential c && !s5062_b c && !s5062_c c && !s5062_d c &&
    (c.form == .contractForDeed ||
      (decide (leaseOptionRuleFrom ≤ c.executed) && !s5062_f c asOf ending))

/-! ## § 5.077(a)-(b): the annual statement -/

/-- The deadline for the January statement of `year`: "postmarked not later than
January 31", extended past a weekend or legal holiday (Gov't Code § 311.014(b),
through Property Code § 1.002). **A choice:** the extension applies to this
deadline and to hand delivery "in January" alike; see `CaseLaw.weekendJanuary31`. -/
def s5077_a_deadline (holiday : Holidays) (year : Nat) : Day :=
  (date year 1 31).rollPast fun d => isWeekend d || holiday d

inductive Method where
  | handed
  /-- "If the seller mails the statement": the day is the postmark. -/
  | mailed
  deriving DecidableEq, Repr

inductive Maker where
  | seller
  /-- § 5.080: a disclosure "made by a seller's agent is a disclosure made by the
  seller". -/
  | sellersAgent
  | other
  deriving DecidableEq, Repr

/-- § 5.070(a)(2): what the insurance evidence "indicates". -/
structure PolicyEvidence where
  /-- (b)(7): "a legible copy". -/
  legible : Bool
  insurerAndInsured : Bool
  propertyDescribed : Bool
  amountInsured : Bool
  deriving DecidableEq, Repr

def s5070_a2 (p : PolicyEvidence) : Bool :=
  p.insurerAndInsured && p.propertyDescribed && p.amountInsured

/-- The items of (b), by subdivision. -/
inductive Item where
  | b1 | b2 | b3 | b4 | b5 | b6 | b7
  deriving DecidableEq, Repr

/-- The facts that switch (b)(4)-(7) on. -/
structure Circumstances where
  /-- (b)(4): taxes "collected by the seller". -/
  sellerCollectsTaxes : Bool := false
  /-- (b)(5): insurance money "collected by the seller". -/
  sellerCollectsInsurance : Bool := false
  damaged : Bool := false
  sellerReceivedProceeds : Bool := false
  changedCoverage : Bool := false
  deriving DecidableEq, Repr

/-- § 5.077(b): the items the statement "must include". -/
def s5077_b_required (c : Circumstances) : List Item :=
  [.b1, .b2, .b3] ++
    (if c.sellerCollectsTaxes then [.b4] else []) ++
    (if c.sellerCollectsInsurance then [.b5] else []) ++
    (if c.damaged && c.sellerReceivedProceeds then [.b6] else []) ++
    (if c.changedCoverage then [.b7] else [])

structure Statement where
  maker : Maker := .seller
  method : Method := .mailed
  /-- The day it was handed over or postmarked. -/
  day : Day
  /-- Items of (b)(1)-(6) the statement contains. -/
  items : List Item := [.b1, .b2, .b3]
  /-- (b)(7): the insurance copy enclosed, if any. -/
  policy : Option PolicyEvidence := none
  /-- *Flores*: "a good faith attempt by the seller to inform the purchaser of the
  current status of their contractual relationship". -/
  goodFaithAttempt : Bool := true
  deriving Repr

def includes (s : Statement) : Item → Bool
  | .b7 => match s.policy with | some p => p.legible && s5070_a2 p | none => false
  | i => s.items.contains i

/-- § 5.077(b): what is required and left out. -/
def s5077_b_missing (c : Circumstances) (s : Statement) : List Item :=
  (s5077_b_required c).filter fun i => !includes s i

/-- Is this document the "annual statement" for damages purposes, whenever it was
given? A complete one from the seller or an agent is; an incomplete one is unless
it is not even a good faith attempt (`CaseLaw.omittedInformation_ruling`). -/
def isStatement (c : Circumstances) (s : Statement) : Bool :=
  s.maker != .other && ((s5077_b_missing c s).isEmpty || s.goodFaithAttempt)

/-- § 5.077(a): provided "in January" of `year`, or mailed with a postmark "not
later than January 31". **A choice:** a statement given before 1 January of that
year is not that January's statement (`CaseLaw.earlyStatement`). -/
def s5077_a (holiday : Holidays) (c : Circumstances) (year : Nat) (s : Statement) : Bool :=
  isStatement c s && decide (date year 1 1 ≤ s.day) && decide (s.day ≤ s5077_a_deadline holiday year)

/-! ## § 5.077(a), (e): which Januaries -/

/-- The day from which (e) applies to a conversion. -/
def afterTitleRuleFrom : Day := date 2015 9 1

/-- § 5.077(a), (e): is a statement due in January of `year`? "for the term of the
executory contract", and under (e) "after a purchaser obtains title", for a
conversion on or after 1 September 2015. The transition clause speaks of a
contract "converted to transfer legal title"; **choices:** it takes in title
obtained any way (`CaseLaw.titleByOtherProcess`), a January counts if the
contract is in being on 1 January (`CaseLaw.firstAndLastJanuary`), and (e) names no
end, so none is applied (`CaseLaw.howLongAfterTitle`). -/
def s5077_e_due (executed : Day) (ending : Option Ending) (year : Nat) : Bool :=
  decide (executed ≤ date year 1 1) &&
    match ending with
    | none => true
    | some (.titleObtained d) => decide (date year 1 1 ≤ d) || decide (afterTitleRuleFrom ≤ d)
    | some (.terminated d) => decide (date year 1 1 ≤ d)

/-! ## § 5.077(c)-(d): liability -/

/-- The day H.B. 1823 split the damages rule. -/
def twoTierFrom : Day := date 2005 9 1

inductive Tier where
  /-- Before H.B. 1823: any seller, $250 a day, no cap. -/
  | formerC
  /-- (c): "less than two transactions in a 12-month period". -/
  | c
  /-- (d): "two or more transactions in a 12-month period". -/
  | d
  deriving DecidableEq, Repr

/-- § 5.077(c)-(d): which rule governs the statement of `year`. **A choice:** the
text in force on January 31 of that year governs it. -/
def s5077_tier (transactions year : Nat) : Tier :=
  if date year 1 31 < twoTierFrom then .formerC
  else if transactions < 2 then .c else .d

/-- One year's statement, or none. -/
structure YearRecord where
  year : Nat
  statement : Option Statement := none
  deriving Repr

/-- The seller "fails to comply with Subsection (a)": no timely statement and the
deadline has passed by `asOf`. -/
def failed (holiday : Holidays) (c : Circumstances) (asOf : Day) (r : YearRecord) : Bool :=
  !(r.statement.any (s5077_a holiday c r.year)) && decide (s5077_a_deadline holiday r.year < asOf)

/-- (d)(1): the days "after January 31 that the seller fails to provide the
purchaser with the statement": from February 1 to the day before a late statement,
or through `asOf` if none has been given. Zero if the seller has not failed. **A
choice:** the days are counted from January 31 itself, as (d)(1) says, even when a
weekend or holiday moved the deadline: a late seller is then charged for days
inside the extension (`CaseLaw.daysInsideExtension`). -/
def daysFailed (holiday : Holidays) (c : Circumstances) (asOf : Day) (r : YearRecord) : Nat :=
  if !failed holiday c asOf r then 0
  else
    let untilAsOf := daysBetween (date r.year 1 31) asOf
    match r.statement with
    | some s =>
      if isStatement c s && decide (date r.year 1 1 ≤ s.day) && decide (s.day ≤ asOf) then
        daysBetween (date r.year 1 31) s.day - 1
      else untilAsOf
    | none => untilAsOf

structure Claim where
  contract : Contract
  /-- Transactions the seller "conducts" "in a 12-month period under this
  section". Which period is not said (`CaseLaw.whichTwelveMonths`). -/
  transactions : Nat
  circumstances : Circumstances := {}
  ending : Option Ending := none
  years : List YearRecord
  /-- (d)(1): "the fair market value of the property". -/
  fairMarketValue : Cents
  deriving Repr

/-- The years in `k` for which a statement was due, the contract covered, and the
seller failed. -/
def failedYears (holiday : Holidays) (asOf : Day) (k : Claim) : List YearRecord :=
  k.years.filter fun r =>
    decide (2002 ≤ r.year) && s5077_applies k.contract (date r.year 1 31) k.ending &&
      s5077_e_due k.contract.executed k.ending r.year && failed holiday k.circumstances asOf r

def countTier (holiday : Holidays) (asOf : Day) (k : Claim) (t : Tier) : Nat :=
  ((failedYears holiday asOf k).filter fun r => s5077_tier k.transactions r.year == t).length

def daysTier (holiday : Holidays) (asOf : Day) (k : Claim) (t : Tier) : Nat :=
  (((failedYears holiday asOf k).filter fun r => s5077_tier k.transactions r.year == t).map
    (daysFailed holiday k.circumstances asOf)).sum

/-- (c)(1): "$100 for each annual statement the seller fails to provide to the
purchaser within the time required". A late statement still counts. -/
def s5077_c1 (holiday : Holidays) (asOf : Day) (k : Claim) : Cents :=
  100_00 * countTier holiday asOf k .c

/-- (d)(1): "$250 a day ... but not to exceed the fair market value of the
property". **Choices:** each year's failure accrues its own days, and the ceiling
is on the total (`CaseLaw.fairMarketValueCeiling`). -/
def s5077_d1 (holiday : Holidays) (asOf : Day) (k : Claim) : Cents :=
  min (250_00 * daysTier holiday asOf k .d) k.fairMarketValue

/-- The former (c)(1), before H.B. 1823: "$250 a day for each day after January
31", with no ceiling. -/
def s5077_formerC1 (holiday : Holidays) (asOf : Day) (k : Claim) : Cents :=
  250_00 * daysTier holiday asOf k .formerC

/-- The liquidated damages the words of § 5.077 give. -/
def s5077_liquidated (holiday : Holidays) (asOf : Day) (k : Claim) : Cents :=
  s5077_formerC1 holiday asOf k + s5077_c1 holiday asOf k + s5077_d1 holiday asOf k

/-- (c)(2), (d)(2): "reasonable attorney's fees" go with any failure. -/
def s5077_fees (holiday : Holidays) (asOf : Day) (k : Claim) : Bool :=
  !(failedYears holiday asOf k).isEmpty

/-- What can be awarded as liquidated damages: Chapter 41 applies, so more than
nominal other damages must be proved (`CaseLaw.chapter41Applies_ruling`; Civ. Prac.
& Rem. Code § 41.004(a)), and, that chapter applying, the failure itself by clear
and convincing evidence (§ 41.003(c)). **A choice:** the opinion recited § 41.003(c)
but decided only the § 41.004(a) point (`CaseLaw.clearAndConvincingFailure`). -/
def s5077_recoverable (holiday : Holidays) (asOf : Day) (k : Claim) (proof : Proof)
    (other : OtherDamages) : Cents :=
  if proof == .clearAndConvincing && other == .moreThanNominal then
    s5077_liquidated holiday asOf k
  else 0

/-! ### Examples for § 5.077 -/

def house : Contract := { executed := date 2018 6 1 }

#guard s5077_applies house (date 2020 1 31)
#guard s5062_residential { house with use := .noEvidence, milliAcres := 1000 }
#guard !s5062_residential { house with use := .noEvidence, milliAcres := 1001 }
#guard s5062_residential { house with use := .residenceOf 2 } &&
  !s5062_residential { house with use := .residenceOf 3 }
#guard s5062_b { house with seller := .veteransLandBoard } && !s5062_b house
#guard s5062_c { house with deedDue := some ((date 2018 6 1).plus 180) } &&
  !s5062_c { house with deedDue := some ((date 2018 6 1).plus 181) }
#guard s5062_d { house with kinDegree := some 2, writtenWaiver := true } &&
  !s5062_d { house with kinDegree := some 2 }

def shortLease : Contract :=
  { executed := date 2018 6 1, form := .leaseWithOption, termEnds := date 2021 6 1 }

#guard !s5077_applies shortLease (date 2020 1 31)
#guard s5077_applies { shortLease with termEnds := date 2021 6 2 } (date 2020 1 31)
-- The same parties under contract for longer than three years.
#guard s5077_applies { shortLease with partiesSince := date 2016 1 1 } (date 2020 1 31)
#guard !s5077_applies { shortLease with executed := date 2005 12 31, termEnds := date 2015 1 1 }
  (date 2007 1 31)
-- The term ran out, or the option was exercised, inside three years: later Januaries add nothing.
#guard !s5077_applies shortLease (date 2022 1 31)
#guard !s5077_applies shortLease (date 2022 1 31) (some (.titleObtained (date 2019 6 1)))
-- The same parties went on past the term, and by then for longer than three years.
#guard s5077_applies { shortLease with partiesUntil := some (date 2023 1 1) } (date 2022 1 31)
#guard partiesEnd shortLease (some (.terminated (date 2019 6 1))) = date 2019 6 1
-- A political subdivision's sale: outside only for a contract of 2006 or later.
#guard s5077_applies { executed := date 2003 6 1, seller := .stateOrSubdivision } (date 2010 1 31)
#guard s5077_applies { executed := date 2005 12 31, seller := .publicEntity } (date 2010 1 31)
#guard !s5077_applies { executed := date 2006 1 1, seller := .stateOrSubdivision } (date 2010 1 31)
#guard !s5077_applies { executed := date 2003 6 1, seller := .veteransLandBoard } (date 2010 1 31)

-- 31 January 2027 is a Sunday.
#guard s5077_a_deadline noHolidays 2027 = date 2027 2 1
#guard s5077_a_deadline noHolidays 2025 = date 2025 1 31
#guard s5077_a noHolidays {} 2025 { day := date 2025 1 31 }
#guard !s5077_a noHolidays {} 2025 { day := date 2025 2 1 }
#guard !s5077_a noHolidays {} 2025 { day := date 2024 12 31 }
#guard !s5077_a noHolidays {} 2025 { day := date 2025 1 15, maker := .other }
#guard s5077_b_required {} = [.b1, .b2, .b3]
#guard s5077_b_required { damaged := true } = [.b1, .b2, .b3]
#guard s5077_b_required { damaged := true, sellerReceivedProceeds := true, changedCoverage := true } =
  [.b1, .b2, .b3, .b6, .b7]
#guard s5077_b_missing { changedCoverage := true }
  { day := date 2025 1 2, policy := some ⟨false, true, true, true⟩ } = [.b7]
#guard isStatement {} { day := date 2025 1 2, items := [.b2] }
#guard !isStatement {} { day := date 2025 1 2, items := [.b2], goodFaithAttempt := false }
#guard s5077_e_due (date 2018 6 1) none 2019 && !s5077_e_due (date 2018 6 1) none 2018
#guard s5077_e_due (date 2010 1 1) (some (.titleObtained (date 2015 9 1))) 2020
#guard !s5077_e_due (date 2010 1 1) (some (.titleObtained (date 2015 8 31))) 2020
#guard !s5077_e_due (date 2018 6 1) (some (.terminated (date 2020 3 1))) 2021
#guard s5077_tier 1 2024 = .c && s5077_tier 2 2024 = .d && s5077_tier 1 2005 = .formerC &&
  s5077_tier 1 2006 = .c

/-- One statement missed for 2025, looked at on 10 February 2025. -/
def missed (transactions : Nat) (fmv : Cents := 90_000_00) : Claim :=
  { contract := house, transactions, years := [{ year := 2025 }], fairMarketValue := fmv }

#guard s5077_liquidated noHolidays (date 2025 2 10) (missed 1) = 100_00
#guard s5077_liquidated noHolidays (date 2025 2 10) (missed 2) = 2_500_00
#guard s5077_liquidated noHolidays (date 2025 2 10) (missed 2 1_000_00) = 1_000_00
#guard s5077_liquidated noHolidays (date 2025 1 31) (missed 2) = 0
#guard s5077_fees noHolidays (date 2025 2 10) (missed 1)
-- Mailed on 3 February: $100 under (c), and two days (February 1 and 2) under (d).
#guard s5077_liquidated noHolidays (date 2025 3 1)
  { missed 1 with years := [{ year := 2025, statement := some { day := date 2025 2 3 } }] } = 100_00
#guard s5077_liquidated noHolidays (date 2025 3 1)
  { missed 2 with years := [{ year := 2025, statement := some { day := date 2025 2 3 } }] } = 500_00
-- Handed over on 2 February 2027, the deadline having rolled to the 1st: one day.
#guard daysFailed noHolidays {} (date 2027 3 1) ⟨2027, some { day := date 2027 2 2 }⟩ = 1
-- A short lease whose option was exercised in 2019 owes nothing for 2022.
#guard s5077_liquidated noHolidays (date 2022 3 1)
  { contract := shortLease, transactions := 2, ending := some (.titleObtained (date 2019 6 1)),
    years := [{ year := 2022 }], fairMarketValue := 90_000_00 } = 0
#guard s5077_recoverable noHolidays (date 2025 2 10) (missed 2) .clearAndConvincing .nominalOnly = 0
#guard s5077_recoverable noHolidays (date 2025 2 10) (missed 2) .clearAndConvincing
  .moreThanNominal = 2_500_00

/-! ## § 12.007: lis pendens -/

/-- What the action involves, among the kinds (a) names. -/
inductive Involves where
  /-- "an action involving title to real property". -/
  | title
  /-- "the establishment of an interest in real property". -/
  | interest
  /-- "the enforcement of an encumbrance against real property". -/
  | encumbrance
  deriving DecidableEq, Repr

structure Proceeding where
  /-- "the plaintiff's statement in an eminent domain proceeding is filed". -/
  eminentStatementFiled : Bool := false
  pending : Bool := true
  involves : List Involves := []
  deriving DecidableEq, Repr

structure Filer where
  partyToAction : Bool
  seekingAffirmativeRelief : Bool
  deriving DecidableEq, Repr

/-- § 12.007(a): "a party to the action who is seeking affirmative relief may file". -/
def s12007_a (p : Proceeding) (f : Filer) : Bool :=
  (p.eminentStatementFiled || (p.pending && !p.involves.isEmpty)) &&
    f.partyToAction && f.seekingAffirmativeRelief

/-- § 12.007(a): "with the county clerk of each county where a part of the property
is located". -/
def s12007_a_county (propertyCounties : List County) (c : County) : Bool :=
  propertyCounties.contains c

inductive Signer where
  | party | agent | attorney | other
  deriving DecidableEq, Repr

structure Contents where
  signer : Option Signer
  statesStyle : Bool
  /-- "number, if any". -/
  proceedingHasNumber : Bool := true
  statesNumber : Bool
  statesCourt : Bool
  statesParties : Bool
  statesKind : Bool
  describesProperty : Bool
  deriving DecidableEq, Repr

/-- § 12.007(b): signature and the five things the notice "must state". -/
def s12007_b (n : Contents) : Bool :=
  (n.signer == some .party || n.signer == some .agent || n.signer == some .attorney) &&
    n.statesStyle && (!n.proceedingHasNumber || n.statesNumber) && n.statesCourt &&
    n.statesParties && n.statesKind && n.describesProperty

/-- The clerk's record. -/
structure ClerkIndex where
  inLisPendensRecord : Bool
  direct : List String
  reverse : List String
  deriving Repr

/-- § 12.007(c): recorded, and indexed "in a direct and reverse index under the
name of each party to the proceeding". -/
def s12007_c (parties : List String) (i : ClerkIndex) : Bool :=
  i.inLisPendensRecord && parties.all fun n => i.direct.contains n && i.reverse.contains n

/-- The day H.B. 396 applies from, by the day the notice was filed. -/
def expunctionActFrom : Day := date 2009 9 1

structure OtherParty where
  /-- "who has an interest in the real property affected by the notice". -/
  hasInterest : Bool
  /-- The day a copy of the notice was served, if it was. -/
  served : Option Day
  deriving DecidableEq, Repr

/-- § 12.007(d): "Not later than the third day after the date a person files a
notice", past a weekend or holiday (Gov't Code § 311.014(b)). -/
def s12007_d_deadline (holiday : Holidays) (filed : Day) : Day :=
  (filed.plus 3).rollPast fun d => isWeekend d || holiday d

/-- § 12.007(d): every party with an interest served in time. Asks nothing of a
notice filed before 1 September 2009. -/
def s12007_d (holiday : Holidays) (filed : Day) (parties : List OtherParty) : Bool :=
  decide (filed < expunctionActFrom) ||
    parties.all fun p =>
      !p.hasInterest || p.served.any fun d => decide (d ≤ s12007_d_deadline holiday filed)

#guard s12007_a { involves := [.title] } ⟨true, true⟩
#guard !s12007_a { involves := [] } ⟨true, true⟩
#guard !s12007_a { involves := [.title], pending := false } ⟨true, true⟩
#guard s12007_a { eminentStatementFiled := true } ⟨true, true⟩
#guard !s12007_a { involves := [.title] } ⟨true, false⟩
#guard s12007_a_county ["Travis", "Hays"] "Hays" && !s12007_a_county ["Travis"] "Hays"
#guard s12007_b ⟨some .attorney, true, false, false, true, true, true, true⟩
#guard !s12007_b ⟨some .attorney, true, true, false, true, true, true, true⟩
#guard !s12007_b ⟨none, true, true, true, true, true, true, true⟩
#guard s12007_c ["A", "B"] ⟨true, ["A", "B"], ["B", "A"]⟩ && !s12007_c ["A", "B"] ⟨true, ["A", "B"], ["A"]⟩
-- Filed Tuesday 7 January 2025: the third day is Friday the 10th.
#guard s12007_d noHolidays (date 2025 1 7) [⟨true, some (date 2025 1 10)⟩, ⟨false, none⟩]
#guard !s12007_d noHolidays (date 2025 1 7) [⟨true, some (date 2025 1 11)⟩]
-- Filed Wednesday the 8th: the third day is a Saturday, so Monday the 13th.
#guard s12007_d_deadline noHolidays (date 2025 1 8) = date 2025 1 13

/-! ## § 12.0071(a)-(e), (g): the motion to expunge -/

/-- § 12.0071(a): "A party to an action in connection with which a notice of lis
pendens has been filed may" apply and file evidence. A person who is not a party
has no motion under this section. Notices filed on or after 1 September 2009. -/
def s120071_a (partyToAction : Bool) (noticeFiled : Option Day) : Bool :=
  partyToAction && noticeFiled.any fun d => decide (expunctionActFrom ≤ d)

inductive EvidenceKind where
  | affidavit | counteraffidavit
  /-- (a)(2): "evidence, including declarations". -/
  | declaration
  /-- (b)(1). -/
  | oralTestimony
  | otherProof
  deriving DecidableEq, Repr

/-- § 12.0071(b)(1), (e): the court rules "based on the affidavits and
counteraffidavits on file and on any other proof the court allows". **A choice:**
a declaration is "other proof" (`CaseLaw.declarationsWithoutLeave`). -/
def s120071_e (onFile courtAllows : Bool) : EvidenceKind → Bool
  | .affidavit | .counteraffidavit => onFile || courtAllows
  | .declaration | .oralTestimony | .otherProof => courtAllows

/-- § 12.0071(b)(2): an order for discovery "by a party affected by the motion" that
"the court considers just". The court may; it need not. -/
def s120071_b2 (partyAffected courtConsidersJust : Bool) : Bool :=
  partyAffected && courtConsidersJust

structure Motion where
  /-- (c)(1): "the pleading on which the notice is based" contains "a real property
  claim". -/
  pleadsRealPropertyClaim : Bool
  /-- (c)(2): the claimant has established "by a preponderance of the evidence the
  probable validity of the real property claim". The burden is the claimant's. -/
  claimantShowsProbableValidity : Bool
  /-- (c)(3): the parties to the action, and when each was served. -/
  parties : List OtherParty
  deriving Repr

/-- (c)(3): a copy served "on each party entitled to a copy under Section
12.007(d)". **A choice:** (c)(3) asks whether a copy was served, not whether it was
served within the three days, so a late copy defeats this ground
(`CaseLaw.lateServiceExpunges`). -/
def servedEach (parties : List OtherParty) (asOf : Day) : Bool :=
  parties.all fun p => !p.hasInterest || p.served.any fun d => decide (d ≤ asOf)

/-- § 12.0071(c): when the court "shall order the notice of lis pendens expunged",
deciding on `ruling`. Any one ground is enough. -/
def s120071_c (m : Motion) (ruling : Day) : Bool :=
  !m.pleadsRealPropertyClaim || !m.claimantShowsProbableValidity || !servedEach m.parties ruling

/-- § 12.0071(d): notice of the motion served "on or before the 20th day before the
date of the hearing". **A choice:** no weekend extension of a day counted back
(`CaseLaw.countBackWeekend`). -/
def s120071_d (hearing : Day) (served : Day) : Bool := decide (served.plus 20 ≤ hearing)

inductive Side where
  | movant | claimant
  deriving DecidableEq, Repr

/-- § 12.0071(g): the court "may require that the party prevailing in the
expunction hearing submit an undertaking". Who that can be. -/
def s120071_g (expunged : Bool) : Side := if expunged then .movant else .claimant

#guard s120071_a true (some (date 2009 9 1)) && !s120071_a true (some (date 2009 8 31))
#guard !s120071_a false (some (date 2020 1 1)) && !s120071_a true none
#guard s120071_e true false .affidavit && !s120071_e true false .declaration
#guard s120071_e false true .oralTestimony
#guard s120071_b2 true true && !s120071_b2 true false
#guard !s120071_c ⟨true, true, [⟨true, some (date 2025 1 20)⟩]⟩ (date 2025 3 1)
#guard s120071_c ⟨true, true, [⟨true, none⟩]⟩ (date 2025 3 1)
#guard s120071_c ⟨false, true, []⟩ (date 2025 3 1)
#guard s120071_c ⟨true, false, []⟩ (date 2025 3 1)
#guard s120071_d (date 2025 3 21) (date 2025 3 1) && !s120071_d (date 2025 3 21) (date 2025 3 2)
#guard s120071_g true = .movant && s120071_g false = .claimant

/-! ## § 13.004 and § 12.0071(f): what the notice does, and what expunction undoes -/

/-- The day S.B. 1187 applies from, by the day the notice was filed. -/
def indexingRuleFrom : Day := date 2011 9 1

/-- A notice filed in one county. -/
structure Filing where
  county : County
  filed : Day
  /-- The day it was indexed as § 12.007(c) provides, if it was. -/
  indexed : Option Day
  /-- The parties under whose names it is recorded. -/
  names : List String
  deriving Repr

/-- § 13.004(a): "The notice is effective from the time it is filed for record and
indexed as provided by Section 12.007(c), regardless of whether service has been
made". Before S.B. 1187: from filing. **A choice:** a notice effective on the day of
a transfer counts. -/
def s13004_a (f : Filing) (on_ : Day) : Bool :=
  decide (f.filed ≤ on_) &&
    (decide (f.filed < indexingRuleFrom) || f.indexed.any fun d => decide (d ≤ on_))

/-- (b): "recorded and indexed under that party's name ... in each county in which
the property is located". -/
def recordedInEach (propertyCounties : List County) (filings : List Filing) (party : String)
    (on_ : Day) : Bool :=
  propertyCounties.all fun c =>
    filings.any fun f => f.county == c && f.names.contains party && s13004_a f on_

structure Transfer where
  day : Day
  /-- The transferor or encumbrancer, "a party to the proceeding". -/
  by_ : String
  byParty : Bool := true
  paidValue : Bool := true
  /-- "actual ... notice of the proceeding". -/
  actualNotice : Bool := false
  /-- "constructive notice of the proceeding" from something other than the lis
  pendens. -/
  otherConstructiveNotice : Bool := false
  deriving Repr

/-- The day a certified copy of the order expunging the notice was recorded, if one
was, and whether that has happened by `on_`. -/
def expungedBy (copyRecorded : Option Day) (on_ : Day) : Bool :=
  copyRecorded.any fun d => decide (d ≤ on_)

/-- § 13.004(b): is the transfer "effective, even though the judgment is against the
party transferring"? False means (b) does not make it so. A notice expunged by then
no longer counts (§ 12.0071(f)). **A choice:** a lis pendens recorded in some but
not all of the property's counties does not defeat (b)
(`CaseLaw.partialCountyLisPendens`). -/
def s13004_b (propertyCounties : List County) (filings : List Filing) (copyRecorded : Option Day)
    (t : Transfer) : Bool :=
  t.byParty && t.paidValue && !t.actualNotice && !t.otherConstructiveNotice &&
    (expungedBy copyRecorded t.day || !recordedInEach propertyCounties filings t.by_ t.day)

/-- The day S.B. 1955 applies from, by the day the certified copy was recorded. -/
def freeOfMattersRuleFrom : Day := date 2017 9 1

inductive Taker where
  /-- "a purchaser for value". -/
  | purchaserForValue
  /-- "a mortgage to a lender for value". -/
  | lenderForValue
  /-- A donee or other transferee or encumbrancer. -/
  | other
  deriving DecidableEq, Repr

structure Later where
  who : Taker
  day : Day
  /-- Knowledge of the claim from a source that owes nothing to the notice. -/
  independentKnowledge : Bool := false
  deriving DecidableEq, Repr

/-- § 12.0071(f)(1)(A)(i)-(ii): after the certified copy "has been recorded", the
notice and information "derived or that could be derived from the notice" do not give
notice or "create any duty of inquiry". True means the notice still does. -/
def s120071_f1 (copyRecorded : Option Day) (on_ : Day) : Bool := !expungedBy copyRecorded on_

/-- § 12.0071(f): may the claims in the action be asserted against this later taker?
Without a recorded expunction, yes, so far as the lis pendens and other law carry
them. With one recorded on or after 1 September 2017, (f)(2): the interest passes
"free of all matters asserted or disclosed". Before that the text took away only
what came from the notice (what is now (f)(1); there was no free-transfer
clause). **Choices:** a transfer made
before the copy was recorded gets nothing from it
(`CaseLaw.conveyanceBeforeExpunction`); under the 2009 text knowledge from elsewhere
survives (`CaseLaw.independentNoticeBeforeAmendment`). -/
def s120071_f (copyRecorded : Option Day) (l : Later) : Bool :=
  match copyRecorded with
  | none => true
  | some d =>
    if l.day < d then true
    else if freeOfMattersRuleFrom ≤ d then false
    else l.independentKnowledge || l.who == .other

def travisFiling : Filing :=
  { county := "Travis", filed := date 2024 3 1, indexed := some (date 2024 3 5), names := ["Ann"] }

#guard !s13004_a travisFiling (date 2024 3 4) && s13004_a travisFiling (date 2024 3 5)
#guard s13004_a { travisFiling with filed := date 2011 8 31, indexed := none } (date 2011 8 31)
#guard !s13004_a { travisFiling with indexed := none } (date 2025 1 1)
#guard !s13004_b ["Travis"] [travisFiling] none { day := date 2024 4 1, by_ := "Ann" }
#guard s13004_b ["Travis"] [travisFiling] none { day := date 2024 3 2, by_ := "Ann" }
#guard s13004_b ["Travis", "Hays"] [travisFiling] none { day := date 2024 4 1, by_ := "Ann" }
#guard !s13004_b ["Travis"] [travisFiling] none
  { day := date 2024 3 2, by_ := "Ann", actualNotice := true }
#guard s13004_b ["Travis"] [travisFiling] (some (date 2024 4 1))
  { day := date 2024 4 1, by_ := "Ann" }
#guard s120071_f1 (some (date 2024 4 1)) (date 2024 3 31) &&
  !s120071_f1 (some (date 2024 4 1)) (date 2024 4 1)
#guard !s120071_f (some (date 2017 9 1)) ⟨.other, date 2018 1 1, true⟩
#guard s120071_f (some (date 2017 8 31)) ⟨.purchaserForValue, date 2018 1 1, true⟩
#guard !s120071_f (some (date 2017 8 31)) ⟨.purchaserForValue, date 2018 1 1, false⟩
#guard s120071_f (some (date 2024 4 1)) ⟨.purchaserForValue, date 2024 3 31, false⟩

/-! ## § 13.001: unrecorded instruments -/

inductive Kind where
  /-- "A conveyance of real property or an interest in real property". -/
  | conveyance
  | mortgage
  | deedOfTrust
  /-- (c). -/
  | financingStatement
  /-- (c): "a security agreement filed as a financing statement". -/
  | securityAgreementAsFinancingStatement
  /-- (c). -/
  | continuationStatement
  /-- Any other instrument. -/
  | other
  deriving DecidableEq, Repr

/-- "acknowledged, sworn to, or proved". -/
inductive Authentication where
  | acknowledged | swornTo | proved
  deriving DecidableEq, Repr

structure Instrument where
  kind : Kind := .conveyance
  authentication : Option Authentication := some .acknowledged
  /-- The counties where it was filed for record, and when. -/
  filings : List (County × Day) := []
  deriving Repr

/-- § 13.001(c): the instruments the section "does not apply to". -/
def s13001_c (k : Kind) : Bool :=
  k == .financingStatement || k == .securityAgreementAsFinancingStatement ||
    k == .continuationStatement

/-- The instruments (a) names. -/
def covered (k : Kind) : Bool := k == .conveyance || k == .mortgage || k == .deedOfTrust

/-- (a): "acknowledged, sworn to, or proved and filed for record as required by
law", by the day `on_`. "As required by law" takes a county "in which a part of the
property is located" (§ 11.001(a)); a filing elsewhere counts only once repeated
there (§ 13.003). **A choice:** a filing on the day the claimant takes is in time. -/
def recordedAsRequired (i : Instrument) (propertyCounties : List County) (on_ : Day) : Bool :=
  i.authentication.isSome &&
    i.filings.any fun f => propertyCounties.contains f.1 && decide (f.2 ≤ on_)

/-- § 13.002(1): "An instrument that is properly recorded in the proper county is:
notice to all persons of the existence of the instrument". -/
def s13002 (i : Instrument) (propertyCounties : List County) (on_ : Day) : Bool :=
  recordedAsRequired i propertyCounties on_

inductive Role where
  /-- (b): "a party to the instrument". -/
  | party
  /-- (b): "the party's heirs". -/
  | heir
  /-- (a): "a creditor". -/
  | creditor
  /-- A "subsequent purchaser". -/
  | subsequentPurchaser
  /-- A stranger to all of these. -/
  | stranger
  deriving DecidableEq, Repr

structure Claimant where
  role : Role
  /-- The day he took his interest, or his lien attached. -/
  took : Day
  /-- "a valuable consideration". -/
  paidValue : Bool := true
  /-- Actual notice of the instrument when he took. -/
  actualNotice : Bool := false
  /-- Notice other than actual knowledge and other than from the instrument's own
  record. -/
  otherNotice : Bool := false
  /-- His chain of title depends on a void instrument. -/
  underVoidTitle : Bool := false
  deriving DecidableEq, Repr

/-- "notice", when he took: actual, or from the record (§ 13.002), or otherwise. -/
def hasNotice (i : Instrument) (counties : List County) (c : Claimant) : Bool :=
  c.actualNotice || c.otherNotice || s13002 i counties c.took

/-- § 13.001(a): is the instrument "void as to" this claimant? **A choice:** "without
notice" qualifies the creditor as well as the purchaser, and "for a valuable
consideration" only the purchaser (`CaseLaw.creditorWithNotice`). A purchaser under
a void title gets no protection (`CaseLaw.voidChain_ruling`). -/
def s13001_a (i : Instrument) (counties : List County) (c : Claimant) : Bool :=
  covered i.kind && !recordedAsRequired i counties c.took && !hasNotice i counties c &&
    (c.role == .creditor ||
      (c.role == .subsequentPurchaser && c.paidValue && !c.underVoidTitle))

/-- § 13.001(b): "The unrecorded instrument is binding on a party to the instrument,
on the party's heirs, and on a subsequent purchaser who does not pay a valuable
consideration or who has notice". -/
def s13001_b (i : Instrument) (counties : List County) (c : Claimant) : Bool :=
  covered i.kind && !recordedAsRequired i counties c.took &&
    (c.role == .party || c.role == .heir ||
      (c.role == .subsequentPurchaser && (!c.paidValue || hasNotice i counties c)))

def deed : Instrument := {}
def buyer : Claimant := { role := .subsequentPurchaser, took := date 2025 5 1 }

#guard s13001_c .continuationStatement && !s13001_c .deedOfTrust
#guard s13001_a deed ["Travis"] buyer && !s13001_b deed ["Travis"] buyer
#guard !s13001_a { deed with filings := [("Travis", date 2025 5 1)] } ["Travis"] buyer
#guard s13001_a { deed with filings := [("Travis", date 2025 5 2)] } ["Travis"] buyer
#guard s13001_a { deed with filings := [("Hays", date 2025 1 1)] } ["Travis"] buyer
#guard s13001_a { deed with authentication := none, filings := [("Travis", date 2025 1 1)] }
  ["Travis"] buyer
-- One of the property's counties is enough for the instrument.
#guard !s13001_a { deed with filings := [("Hays", date 2025 1 1)] } ["Travis", "Hays"] buyer
#guard !s13001_a deed ["Travis"] { buyer with actualNotice := true } &&
  s13001_b deed ["Travis"] { buyer with actualNotice := true }
#guard !s13001_a deed ["Travis"] { buyer with paidValue := false }
#guard !s13001_a deed ["Travis"] { buyer with underVoidTitle := true }
#guard s13001_a deed ["Travis"] { buyer with role := .creditor, paidValue := false }
#guard s13001_b deed ["Travis"] { buyer with role := .heir }
#guard !s13001_a { deed with kind := .financingStatement } ["Travis"] buyer

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.PR, "1.002"), (.PR, "5.062"), (.PR, "5.070"), (.PR, "5.077"), (.PR, "5.080"),
   (.PR, "11.001"), (.PR, "12.007"), (.PR, "12.0071"), (.PR, "13.001"), (.PR, "13.002"),
   (.PR, "13.003"), (.PR, "13.004"), (.CP, "41.002"), (.CP, "41.003"), (.CP, "41.004"),
   (.GV, "311.014")]

#guard citesExist cites

/-- **(c) and (d) leave no seller out**: from 2006 on, every count of transactions
falls in exactly one. -/
theorem tier_split (n year : Nat) (h : ¬ date year 1 31 < twoTierFrom) :
    s5077_tier n year = (if n < 2 then .c else .d) := by
  simp [s5077_tier, h]

/-- **The (d) damages never exceed the property's value.** -/
theorem d1_le_value (holiday : Holidays) (asOf : Day) (k : Claim) :
    s5077_d1 holiday asOf k ≤ k.fairMarketValue := Nat.min_le_right _ _

/-- **A timely statement is no failure**, whenever one asks. -/
theorem timely_no_failure (holiday : Holidays) (c : Circumstances) (asOf : Day) (y : Nat)
    (s : Statement) (h : s5077_a holiday c y s = true) :
    failed holiday c asOf ⟨y, some s⟩ = false := by
  simp [failed, h]

/-- **Without more than nominal other damages, no liquidated damages.** -/
theorem nominal_gets_nothing (holiday : Holidays) (asOf : Day) (k : Claim) (p : Proof)
    (o : OtherDamages) (h : o ≠ .moreThanNominal) : s5077_recoverable holiday asOf k p o = 0 := by
  simp [s5077_recoverable, h]

/-- **A short lease with an option owes no annual statement** while the parties have
not been under contract longer than three years. -/
theorem short_lease_option_out (c : Contract) (asOf : Day) (ending : Option Ending)
    (h : s5062_f c asOf ending = true) : s5077_applies c asOf ending = false := by
  have hf : c.form = .leaseWithOption := by
    simp only [s5062_f, Bool.and_eq_true, beq_iff_eq] at h
    exact h.1.1
  simp [s5077_applies, h, hf]

/-- **A motion survives only if all three grounds fail.** -/
theorem expunction_grounds (m : Motion) (d : Day) :
    s120071_c m d = false ↔ m.pleadsRealPropertyClaim = true ∧
      m.claimantShowsProbableValidity = true ∧ servedEach m.parties d = true := by
  simp [s120071_c, and_assoc]

/-- **Late service: (d) is broken but (c)(3) is not**, on the reading here. -/
theorem late_service_two_answers :
    s12007_d noHolidays (date 2025 1 7) [⟨true, some (date 2025 2 1)⟩] = false ∧
      servedEach [⟨true, some (date 2025 2 1)⟩] (date 2025 3 1) = true := by decide

/-- **Since 2017 a recorded expunction frees every later taker**: donee or buyer,
with or without knowledge. -/
theorem expunction_frees (d : Day) (l : Later) (h : freeOfMattersRuleFrom ≤ d) (hl : d ≤ l.day) :
    s120071_f (some d) l = false := by
  have : ¬ l.day < d := Nat.not_lt.mpr hl
  simp [s120071_f, this, h]

/-- **For a later purchaser of unrecorded land, (a) and (b) divide the cases**: the
instrument is void as to him exactly when it does not bind him, unless he holds
under a void title. -/
theorem purchaser_split (i : Instrument) (cs : List County) (c : Claimant)
    (hr : c.role = .subsequentPurchaser) (hk : covered i.kind = true)
    (hu : recordedAsRequired i cs c.took = false) (hv : c.underVoidTitle = false) :
    s13001_a i cs c = !s13001_b i cs c := by
  simp only [s13001_a, s13001_b, hr, hk, hu, hv]
  cases c.paidValue <;> cases hasNotice i cs c <;> rfl

/-- **A creditor with notice is covered by neither sentence**: (a) does not void the
instrument as to him on this reading, and (b) does not list him. -/
theorem creditor_with_notice_gap (i : Instrument) (cs : List County) (c : Claimant)
    (hr : c.role = .creditor) (hn : c.actualNotice = true) :
    s13001_a i cs c = false ∧ s13001_b i cs c = false := by
  simp [s13001_a, s13001_b, hasNotice, hr, hn]

/-- **Subsection (c) instruments are outside both sentences.** -/
theorem financing_outside (i : Instrument) (cs : List County) (c : Claimant)
    (h : s13001_c i.kind = true) : s13001_a i cs c = false ∧ s13001_b i cs c = false := by
  have : covered i.kind = false := by
    revert h; cases i.kind <;> decide
  simp [s13001_a, s13001_b, this]

/-- **An instrument that was never authenticated gives no record notice**, wherever
it is filed. -/
theorem unauthenticated_no_record (i : Instrument) (cs : List County) (d : Day)
    (h : i.authentication = none) : s13002 i cs d = false := by
  simp [s13002, recordedAsRequired, h]

/-- **One county does for a deed, not for a lis pendens.** -/
theorem county_rules_differ :
    recordedAsRequired { deed with filings := [("Travis", date 2024 3 1)] } ["Travis", "Hays"]
      (date 2024 4 1) = true ∧
    recordedInEach ["Travis", "Hays"] [travisFiling] "Ann" (date 2024 4 1) = false := by decide

/-! ## What the text leaves open, and what courts have answered -/

namespace CaseLaw

/-- `isStatement`. -/
def omittedInformation : OpenQuestion where
  sections := [(.PR, "5.077")]
  question := "Is a seller who gives a timely annual statement that leaves out items \
    § 5.077(b) requires liable for the liquidated damages?"
  assumed := "Not unless the statement is so deficient as to be something other than a good \
    faith attempt to inform the purchaser (`isStatement`)."

def omittedInformation_ruling : Ruling omittedInformation where
  citation := "Flores v. Millennium Interests, Ltd., 185 S.W.3d 427, 433 (Tex. 2005)"
  opinion := 9512889
  court := .highest
  words := "Accordingly, we conclude that an annual statement under Section 5.077 that omits \
    some required information does not invoke the “liquidated damages” provision unless the \
    statement is so deficient as to be something other than a good faith attempt by the seller \
    to inform the purchaser of the current status of their contractual relationship."
  holding := "A statement that omits some of the § 5.077(b) information does not invoke \
    liquidated damages, unless it is so deficient as to be something other than a good faith \
    attempt to inform the purchaser of the current status of the contractual relationship."
  changed := false
  currency := "Decided on the 2001 text. Acts 2005, ch. 978, split the damages into (c) and \
    (d) but kept the trigger, a failure to comply with Subsection (a); Acts 2015, ch. 996, \
    only added (e)."

/-- `s5077_recoverable`. -/
def chapter41Applies : OpenQuestion where
  sections := [(.PR, "5.077"), (.CP, "41.002"), (.CP, "41.004")]
  question := "§ 5.077 asks for no proof of harm. Does Chapter 41 of the Civil Practice and \
    Remedies Code nonetheless require more than nominal damages before its liquidated damages \
    may be awarded?"
  assumed := "Yes (`s5077_recoverable`)."

def chapter41Applies_ruling : Ruling chapter41Applies where
  citation := "Smith v. Davis, 462 S.W.3d 604, 613 (Tex. App.—Tyler 2015, pet. denied) (op. on \
    reh'g)"
  opinion := 3069078
  court := .appeals
  words := "We hold that Section 5.077 is subject to Chapter 41, and that a claimant must prove \
    more than nominal damages as a predicate to recovery of liquidated damages under Section \
    5.077."
  holding := "The damages are penal, Chapter 41 applies, and more than nominal damages must be \
    proved. Flores had held that § 5.077 itself requires no actual harm and had left Chapter 41 \
    undecided."
  changed := false
  currency := "Decided on the text with (c) and (d); Acts 2015, ch. 996, only added (e). Civ. \
    Prac. & Rem. Code § 41.004(a) has not been amended since."

/-- `Claimant.underVoidTitle`. -/
def voidChain : OpenQuestion where
  sections := [(.PR, "13.001")]
  question := "§ 13.001 speaks of unrecorded instruments. Does it protect a purchaser without \
    notice whose title depends on a void instrument?"
  assumed := "No (`s13001_a`)."

def voidChain_ruling : Ruling voidChain where
  citation := "Tex. Dep't of Transp. v. A.P.I. Pipe & Supply, LLC, No. 10-1020 (Tex. Apr. 5, \
    2013)"
  opinion := 2828796
  court := .highest
  words := "we refused the writ of error in a case that explicitly held that the \
    innocent-purchaser doctrine cannot protect those who claim under a void deed"
  holding := "One claiming under a void instrument is not an innocent purchaser."
  changed := false
  currency := "§ 13.001 was last amended in 1989."

/-- `s5077_a_deadline`. -/
def weekendJanuary31 : OpenQuestion where
  sections := [(.PR, "5.077"), (.GV, "311.014")]
  question := "When January 31 is a Saturday, Sunday or legal holiday, is a statement \
    postmarked on the next working day timely?"
  assumed := "Yes (`s5077_a_deadline`)."

theorem weekendJanuary31_settled : Settled weekendJanuary31 := sorry

/-- `daysFailed`. -/
def daysInsideExtension : OpenQuestion where
  sections := [(.PR, "5.077"), (.GV, "311.014")]
  question := "When a weekend or legal holiday carries the statement's deadline past January \
    31 and the seller misses it, do the (d)(1) daily damages count the days inside the \
    extension?"
  assumed := "Yes: (d)(1) counts each day after January 31 (`daysFailed`)."

theorem daysInsideExtension_settled : Settled daysInsideExtension := sorry

/-- `s5077_a`. -/
def earlyStatement : OpenQuestion where
  sections := [(.PR, "5.077")]
  question := "Does a statement given in December, before the January in which (a) asks for \
    it, comply?"
  assumed := "No (`s5077_a`)."

theorem earlyStatement_settled : Settled earlyStatement := sorry

/-- `s5077_e_due`. -/
def firstAndLastJanuary : OpenQuestion where
  sections := [(.PR, "5.077")]
  question := "Is a statement due in the January in which the contract begins or ends partway \
    through the month?"
  assumed := "Due if the contract is in being on January 1 (`s5077_e_due`)."

theorem firstAndLastJanuary_settled : Settled firstAndLastJanuary := sorry

/-- `s5077_e_due`. -/
def howLongAfterTitle : OpenQuestion where
  sections := [(.PR, "5.077")]
  question := "(e) continues the requirements after the purchaser obtains title, while (a) \
    runs for the term of the contract. For how long are statements then due?"
  assumed := "Every January after title passes, with no end (`s5077_e_due`)."

theorem howLongAfterTitle_settled : Settled howLongAfterTitle := sorry

/-- `s5077_e_due`. -/
def titleByOtherProcess : OpenQuestion where
  sections := [(.PR, "5.077")]
  question := "Acts 2015, ch. 996, applies (e) to a contract \"converted to transfer legal \
    title\" on or after September 1, 2015, while (e) speaks of title obtained \"by conversion \
    or any other process\". Is the date of title by another process treated the same way?"
  assumed := "Yes (`s5077_e_due`)."

theorem titleByOtherProcess_settled : Settled titleByOtherProcess := sorry

/-- `s5077_recoverable`. -/
def clearAndConvincingFailure : OpenQuestion where
  sections := [(.PR, "5.077"), (.CP, "41.003")]
  question := "Chapter 41 applying, must the purchaser prove the failure to give the \
    statement by clear and convincing evidence under § 41.003(c)?"
  assumed := "Yes (`s5077_recoverable`)."

def clearAndConvincingFailure_statute : StatuteAnswer clearAndConvincingFailure where
  citation := "Tex. Civ. Prac. & Rem. Code § 41.003(c)"
  code := .CP
  sect := "41.003"
  words := "exemplary damages may be awarded only if the claimant proves by clear and convincing \
    evidence that the damages result from the specified circumstances or culpable mental state"
  holding := "Where Chapter 41 governs the liquidated damages of § 5.077 as exemplary damages, the \
    purchaser relies on a statute authorizing them in a specified circumstance, the seller's \
    failure to give the statement. Section 41.003(c) then allows the award only if the \
    claimant proves by clear and convincing evidence that the damages result from that \
    circumstance."
  changed := false

/-- `Claim.transactions`. -/
def whichTwelveMonths : OpenQuestion where
  sections := [(.PR, "5.077")]
  question := "Which 12-month period counts the seller's transactions for (c) and (d)?"
  assumed := "The claim supplies one count, used for every year (`Claim.transactions`)."

theorem whichTwelveMonths_settled : Settled whichTwelveMonths := sorry

/-- `s5077_d1`. -/
def fairMarketValueCeiling : OpenQuestion where
  sections := [(.PR, "5.077")]
  question := "When several years' statements are missing, is the fair-market-value ceiling of \
    (d)(1) on each statement or on the total, and do the days of each accrue separately?"
  assumed := "Each accrues its own days; one ceiling on the total (`s5077_d1`)."

theorem fairMarketValueCeiling_settled : Settled fairMarketValueCeiling := sorry

/-- `s5077_tier`. -/
def accrualAcross2005 : OpenQuestion where
  sections := [(.PR, "5.077")]
  question := "The 2005 amendment has no transition clause for § 5.077. Which text governs a \
    failure that began before September 1, 2005 and continued after it?"
  assumed := "The text in force on January 31 of the statement's year (`s5077_tier`)."

theorem accrualAcross2005_settled : Settled accrualAcross2005 := sorry

/-- `servedEach`. -/
def lateServiceExpunges : OpenQuestion where
  sections := [(.PR, "12.007"), (.PR, "12.0071")]
  question := "Must a lis pendens be expunged under § 12.0071(c)(3) when a copy was served, \
    but after the third day § 12.007(d) allows?"
  assumed := "No: a late copy is still a served copy (`servedEach`)."

theorem lateServiceExpunges_settled : Settled lateServiceExpunges := sorry

/-- `s120071_e`. -/
def declarationsWithoutLeave : OpenQuestion where
  sections := [(.PR, "12.0071")]
  question := "(a)(2) lets a movant file declarations, but (e) names affidavits, \
    counteraffidavits and other proof the court allows. Is a filed declaration considered \
    without leave?"
  assumed := "No: it is other proof (`s120071_e`)."

theorem declarationsWithoutLeave_settled : Settled declarationsWithoutLeave := sorry

/-- `s120071_d`. -/
def countBackWeekend : OpenQuestion where
  sections := [(.PR, "12.0071"), (.GV, "311.014")]
  question := "When the 20th day before the hearing is a Saturday, Sunday or legal holiday, \
    does the deadline for serving notice of the motion move?"
  assumed := "No (`s120071_d`)."

theorem countBackWeekend_settled : Settled countBackWeekend := sorry

/-- `s120071_f`. -/
def conveyanceBeforeExpunction : OpenQuestion where
  sections := [(.PR, "12.0071")]
  question := "Does a recorded expunction help one who bought or lent while the notice was of \
    record, before the certified copy was recorded?"
  assumed := "No (`s120071_f`)."

theorem conveyanceBeforeExpunction_settled : Settled conveyanceBeforeExpunction := sorry

/-- `s120071_f`, for certified copies recorded before September 1, 2017. -/
def independentNoticeBeforeAmendment : OpenQuestion where
  sections := [(.PR, "12.0071")]
  question := "Under the 2009 text, does a purchaser who learned of the claim from a source \
    other than the expunged notice take subject to it?"
  assumed := "Yes (`s120071_f`)."

def independentNoticeBeforeAmendment_ruling : Ruling independentNoticeBeforeAmendment where
  citation := "Sommers v. Sandcastle Homes, Inc., 521 S.W.3d 749 (Tex. 2017)"
  opinion := 9879294
  court := .highest
  words := "But that does not mean the expunction statute can be read so far as to eradicate notice \
    arising independently of the recorded instrument expunged."
  holding := "Under the pre-2017 text, expunction does not erase notice arising independently of the \
    expunged lis pendens, so a buyer does not establish bona fide purchaser status from the \
    expunction order alone; whether such knowledge defeats that status is for the fact finder. \
    Awareness obtained from the notice, or by reviewing the facts it referred to, cannot be \
    used against the buyer."
  changed := false
  currency := "Prop. Code 12.0071 was added in 2009 and amended in 2017 (S.B. 1955) for certified copies \
    recorded on or after Sept. 1, 2017. The opinion reads the earlier text, which is what the \
    question asks about."

/-- `s13004_b`. -/
def partialCountyLisPendens : OpenQuestion where
  sections := [(.PR, "13.004")]
  question := "(a) makes a recorded lis pendens notice to the world; (b) protects a transferee \
    unless it is recorded in each county where the property lies. Does a notice recorded in \
    only some of those counties defeat the protection?"
  assumed := "No (`s13004_b`)."

theorem partialCountyLisPendens_settled : Settled partialCountyLisPendens := sorry

/-- `s13001_a`. -/
def creditorWithNotice : OpenQuestion where
  sections := [(.PR, "13.001")]
  question := "Does \"without notice\" in § 13.001(a) qualify \"a creditor\", or only \"a \
    subsequent purchaser\"? (b) does not say the instrument binds a creditor with notice."
  assumed := "It qualifies both (`s13001_a`)."

def creditorWithNotice_ruling : Ruling creditorWithNotice where
  citation := "425 Soledad, Ltd. v. CRVI Riverwalk Hosp., LLC, No. 23-0344 (Tex. Dec. 31, 2024)"
  opinion := 11070285
  court := .highest
  words := "The protection is an affirmative ... defense that voids an unrecorded interest as to a \
    creditor who takes without notice of that ... interest—thus extending some bona fide \
    protections to mortgagees ... CRVI Crowne thus took the B-Note with notice of it"
  holding := "Section 13.001(a) protects a creditor only if it takes without notice. A lender that \
    acquired a note with inquiry notice of an unrecorded easement took subject to it."
  changed := false
  currency := "Prop. Code 13.001 was last amended in 1989. The opinion treats the lender as a bona fide \
    mortgagee within the creditor limb. It did not litigate the position of a judgment or \
    attaching creditor separately."

end CaseLaw

end TxLaw.Rules.PR.LisPendensRecordingAndExecutoryContracts
