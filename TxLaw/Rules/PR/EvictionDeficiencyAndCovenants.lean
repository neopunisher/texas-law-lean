import TxLaw.Rules.Core
import TxLaw.Rules.PR.EvictionNotice

/-!
# Property Code §§ 24.002, 24.007, 51.003 and 202.004: eviction, deficiency, covenants

From the official text, current through the 89th Legislature (2025). § 24.002
was last amended in 1989, § 24.007 in 2016, § 51.003 was added effective April 1,
1991, and § 202.004 effective June 18, 1987.

**Modelled.**
- § 24.002: the three kinds of occupant who commit a forcible detainer by
  refusing to surrender possession on demand, and the demand of (b). The notice
  requirements of § 24.005 are those of `TxLaw.Rules.PR.EvictionNotice`, which
  states the text in force from 1 January 2026. The last sentence of § 24.005(a),
  that a suit for holding over must also comply with § 91.001, is asked here as a
  finding; § 91.001 itself is `TxLaw.Rules.PR.TenancyTermination`.
- § 24.007: when possession may be appealed from a county court, the supersedeas
  bond that a stay needs and its 10 days, and what the court considers in
  setting it.
- § 51.003: the two years to sue for a deficiency after a sale under § 51.002,
  the fair-market-value determination, the offset, and the credit for mortgage
  guaranty insurance.
- § 202.004: the presumption that an association's discretionary act is
  reasonable, its standing, and civil damages of up to $200 a day, with the clear
  and convincing proof that Civ. Prac. & Rem. Code § 41.003(c) asks.

Three court answers are followed (`CaseLaw`): a guarantor may waive the
§ 51.003 offset (*Kelly*), indigence does not excuse the supersedeas bond
(*Herrera*), and § 202.004(c) damages are exemplary damages that need more than
nominal other damages (*KBG*).

**Not modelled.**
- Eviction: jurisdiction and title disputes (§ 24.004), attorney's fees
  (§ 24.006), appeals from the justice court and rent paid into the registry
  (§§ 24.0052–24.0054), the writ of possession (§ 24.0061), whether an appeal
  has become moot, and the Rules of Civil Procedure.
- Deficiency: judicial foreclosure (§ 51.004), a guarantor's own suit after a
  judgment (§ 51.005), sales before April 1, 1991, and a contractual waiver of
  the two-year period. The Supreme Court of Texas has held part of such a waiver
  enforceable (*Godoy v. Wells Fargo Bank, N.A.*, No. 18-0071 (Tex. May 10,
  2019)); `timelySuit` is the statutory period only.
- Covenants: construction of covenants (§ 202.003), the notice and hearing rules
  of ch. 209, and the rest of Civ. Prac. & Rem. Code ch. 41 as it may bear on an
  award under (c), such as the jury's unanimity (§ 41.003(d)) and the limit of
  § 41.008.

Words the text leaves undefined ("wilfully", "competent evidence", "arbitrary,
capricious, or discriminatory") are findings the caller supplies. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Rules.PR.EvictionDeficiencyAndCovenants

open TxLaw.Rules

/-- A day on which a period cannot end: "a Saturday, Sunday, or legal holiday"
(Gov't Code § 311.014(b); Civ. Prac. & Rem. Code § 16.072). -/
def closedDay (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

-- Saturday 16 January 2027 is closed; Thursday the 14th is not.
#guard closedDay noHolidays (date 2027 1 16) && !closedDay noHolidays (date 2027 1 14)

/-! ## 1. § 24.002: forcible detainer -/

/-- What (a)(1)–(3) ask about the person in possession. -/
structure Occupancy where
  /-- (a)(1): "is a tenant or a subtenant" -/
  tenantOrSubtenant : Bool := false
  /-- (a)(1): the day of "the termination of the tenant's right of possession",
  if it has ended. -/
  terminatedOn : Option Day := none
  /-- (a)(1): "wilfully" -/
  wilful : Bool := false
  /-- (a)(1): the holding over is with force; the text asks "without force". -/
  withForce : Bool := false
  /-- (a)(2): "is a tenant at will or by sufferance" -/
  atWillOrSufferance : Bool := false
  /-- (a)(2): "an occupant at the time of foreclosure of a lien superior to the
  tenant's lease" -/
  occupantAtForeclosure : Bool := false
  /-- (a)(3): "is a tenant of a person who acquired possession by forcible
  entry" (§ 24.001(b) says what a forcible entry is). -/
  tenantOfForcibleEntrant : Bool := false
  deriving DecidableEq, Repr

/-- (a)(1): "is a tenant or a subtenant wilfully and without force holding over
after the termination of the tenant's right of possession". "After": a refusal
on the day the right ends is not yet holding over. -/
def a1 (o : Occupancy) (refusedOn : Day) : Bool :=
  o.tenantOrSubtenant && o.wilful && !o.withForce && o.terminatedOn.any (fun t => decide (t < refusedOn))

/-- (a)(2): "is a tenant at will or by sufferance, including an occupant at the
time of foreclosure of a lien superior to the tenant's lease" -/
def a2 (o : Occupancy) : Bool := o.atWillOrSufferance || o.occupantAtForeclosure

/-- (a)(3): "is a tenant of a person who acquired possession by forcible entry." -/
def a3 (o : Occupancy) : Bool := o.tenantOfForcibleEntrant

/-- The demand for possession, as (b) describes it. -/
structure Demand where
  /-- (b): "must be made in writing" -/
  inWriting : Bool
  /-- (b): "by a person entitled to possession of the property" -/
  byPersonEntitled : Bool
  /-- The demand as a notice to vacate under § 24.005: its form, delivery, the
  kind of occupant and the day given. -/
  notice : EvictionNotice.Facts
  deriving DecidableEq, Repr

/-- (b): "The demand for possession must be made in writing by a person entitled
to possession of the property and must comply with the requirements for notice
to vacate under Section 24.005." **A choice:** form and delivery are tested here
and the notice period in `suitLies`; see `CaseLaw.detainerBeforeNoticeRuns`. -/
def demandComplies (d : Demand) : Bool :=
  d.inWriting && d.byPersonEntitled && EvictionNotice.formOk d.notice &&
    EvictionNotice.deliveryOk d.notice

/-- (a): "A person who refuses to surrender possession of real property on demand
commits a forcible detainer if the person" is within (1), (2) "or" (3).
`refusedOn` is the day of the refusal, `none` if possession was surrendered; a
refusal "on demand" is not before the demand. -/
def forcibleDetainer (o : Occupancy) (d : Demand) (refusedOn : Option Day) : Bool :=
  match refusedOn with
  | none => false
  | some r =>
      demandComplies d && decide (d.notice.noticeGiven ≤ r) && (a1 o r || a2 o || a3 o)

/-- The grounds of the suit, as § 24.005(a)'s last sentence divides them. -/
inductive SuitGround where
  /-- "on grounds that the tenant is holding over beyond the end of the rental
  term or renewal period". `met91001` is the finding that "the tenancy termination
  requirements of Section 91.001" were complied with; true where that section
  asks nothing. -/
  | holdingOver (met91001 : Bool)
  | otherGround
  deriving DecidableEq, Repr

/-- § 24.005(a): a landlord who sues on grounds of holding over "must also comply
with the tenancy termination requirements of Section 91.001." -/
def terminationRequirementsMet : SuitGround → Bool
  | .holdingOver met => met
  | .otherGround => true

/-- May the detainer suit be filed on `filed`? The detainer, § 24.005's notice
period run (`EvictionNotice.mayFile`), and for a holdover § 91.001 too. -/
def suitLies (holiday : Holidays) (o : Occupancy) (d : Demand) (refusedOn : Option Day)
    (filed : Day) (g : SuitGround) : Bool :=
  forcibleDetainer o d refusedOn && refusedOn.any (fun r => decide (r ≤ filed)) &&
    EvictionNotice.mayFile holiday d.notice filed && terminationRequirementsMet g

/-- A lease ended on 31 December 2026; a written demand mailed on Monday 4
January 2027; the tenant refused that week. -/
def holdover : Occupancy :=
  { tenantOrSubtenant := true, terminatedOn := some (date 2026 12 31), wilful := true }

def demand : Demand :=
  { inWriting := true, byPersonEntitled := true,
    notice := { occupant := .leaseTenant, noticeGiven := date 2027 1 4 } }

#guard a1 holdover (date 2027 1 5) && !a1 holdover (date 2026 12 31)
#guard !a1 { holdover with withForce := true } (date 2027 1 5)
#guard !a1 { holdover with wilful := false } (date 2027 1 5)
#guard !a2 holdover && a2 { occupantAtForeclosure := true } && a2 { atWillOrSufferance := true }
#guard !a3 holdover && a3 { tenantOfForcibleEntrant := true }
#guard demandComplies demand && !demandComplies { demand with inWriting := false }
#guard !demandComplies { demand with byPersonEntitled := false }
#guard forcibleDetainer holdover demand (some (date 2027 1 5))
#guard !forcibleDetainer holdover demand none
#guard !forcibleDetainer holdover demand (some (date 2027 1 3))
#guard terminationRequirementsMet (.holdingOver true) && terminationRequirementsMet .otherGround &&
  !terminationRequirementsMet (.holdingOver false)
#guard suitLies noHolidays holdover demand (some (date 2027 1 5)) (date 2027 1 8) (.holdingOver true)
#guard !suitLies noHolidays holdover demand (some (date 2027 1 5)) (date 2027 1 7) (.holdingOver true)
#guard !suitLies noHolidays holdover demand (some (date 2027 1 5)) (date 2027 1 8)
  (.holdingOver false)

/-- **A holdover suit fails without § 91.001**, however good the demand and the
notice to vacate. -/
theorem holdover_needs_91001 (holiday : Holidays) (o : Occupancy) (d : Demand) (r : Option Day)
    (filed : Day) : suitLies holiday o d r filed (.holdingOver false) = false := by
  simp [suitLies, terminationRequirementsMet]

/-- **An oral demand never makes a forcible detainer**, whoever holds over. -/
theorem oral_demand (o : Occupancy) (d : Demand) (r : Option Day) (h : d.inWriting = false) :
    forcibleDetainer o d r = false := by
  cases r <;> simp [forcibleDetainer, demandComplies, h]

/-- **A forced holdover is outside (a)(1)**: it is reached only if (a)(2) or (3)
fits. -/
theorem force_leaves_a1 (o : Occupancy) (r : Day) (h : o.withForce = true) : a1 o r = false := by
  simp [a1, h]

/-- **(a)(1) and (a)(2) overlap**: a holdover who is also a tenant by sufferance
is within both, with the same result. -/
theorem a1_a2_overlap :
    a1 { holdover with atWillOrSufferance := true } (date 2027 1 5) = true ∧
      a2 { holdover with atWillOrSufferance := true } = true := by decide

/-! ## 2. § 24.007: appeal from the county court -/

/-- What the premises "are being used for". -/
inductive PremisesUse where
  | residentialOnly | mixed | nonresidential
  deriving DecidableEq, Repr

/-- What the appeal complains of. -/
inductive Issue where
  | possession
  /-- Damages, rent, fees or anything else. -/
  | other
  deriving DecidableEq, Repr

/-- First sentence: "A final judgment of a county court in an eviction suit may
not be appealed on the issue of possession unless the premises in question are
being used for residential purposes only." `true` means this sentence does not
bar the appeal. -/
def notBarred (use : PremisesUse) (i : Issue) : Bool :=
  i != .possession || use == .residentialOnly

/-- What the second sentence asks about a stay pending appeal. -/
structure Supersedeas where
  /-- The day the county court's judgment was signed. -/
  signed : Day
  /-- "an amount set by the county court", if it has set one. -/
  amountSet : Option Cents
  /-- The day the appellant filed a supersedeas bond, if one was filed. -/
  filedOn : Option Day := none
  /-- The amount of that bond. -/
  bondAmount : Cents := 0
  deriving Repr

/-- "within 10 days of the signing of the judgment": the tenth day is within, and
a last day on a weekend or holiday rolls forward (Gov't Code § 311.014(b)). -/
def bondDue (holiday : Holidays) (signed : Day) : Day :=
  (signed.plus 10).rollPast (closedDay holiday)

/-- "the appellant files a supersedeas bond in an amount set by the county
court", in time. A bond for more than the amount set is a bond in that amount
and more. With no amount set, no bond meets it. -/
def bondPosted (holiday : Holidays) (s : Supersedeas) : Bool :=
  match s.amountSet, s.filedOn with
  | some set, some f => decide (f ≤ bondDue holiday s.signed) && decide (set ≤ s.bondAmount)
  | _, _ => false

/-- "A judgment of a county court may not under any circumstances be stayed
pending appeal unless" the bond is posted. The converse is not said: a bond is
necessary, and this file does not compute what else a stay needs. -/
def stayForbidden (holiday : Holidays) (s : Supersedeas) : Bool := !bondPosted holiday s

/-- What the county court did in setting the bond. -/
structure BondSetting where
  /-- "protection for the appellee to the same extent as in any other appeal" -/
  sameProtectionAsOtherAppeal : Bool
  /-- "the value of rents likely to accrue during appeal" -/
  consideredRents : Bool
  /-- "damages which may occur as a result of the stay during appeal" -/
  consideredStayDamages : Bool
  /-- "other damages or amounts as the court may deem appropriate" -/
  consideredOther : Bool := false
  deriving DecidableEq, Repr

/-- Third sentence: the court "shall provide protection for the appellee ...
taking into consideration" rents and stay damages "and other damages or amounts
as the court may deem appropriate". The last is in the court's discretion. -/
def settingComplies (b : BondSetting) : Bool :=
  b.sameProtectionAsOtherAppeal && b.consideredRents && b.consideredStayDamages

#guard notBarred .residentialOnly .possession
#guard !notBarred .mixed .possession && !notBarred .nonresidential .possession
#guard notBarred .nonresidential .other
-- Signed Monday 4 January 2027: the tenth day is Thursday the 14th.
#guard bondDue noHolidays (date 2027 1 4) = date 2027 1 14
-- Signed Wednesday the 6th: the tenth day is Saturday the 16th, so Monday the 18th.
#guard bondDue noHolidays (date 2027 1 6) = date 2027 1 18

def posted : Supersedeas :=
  { signed := date 2027 1 4, amountSet := some 5_000_00, filedOn := some (date 2027 1 14),
    bondAmount := 5_000_00 }

#guard bondPosted noHolidays posted && !stayForbidden noHolidays posted
#guard stayForbidden noHolidays { posted with filedOn := some (date 2027 1 15) }
#guard stayForbidden noHolidays { posted with bondAmount := 4_999_99 }
#guard stayForbidden noHolidays { posted with amountSet := none }
#guard settingComplies ⟨true, true, true, false⟩ && !settingComplies ⟨true, false, true, true⟩

/-- **No bond, no stay**, whatever else is true. -/
theorem no_bond_no_stay (holiday : Holidays) (s : Supersedeas) (h : s.filedOn = none) :
    stayForbidden holiday s = true := by
  cases hs : s.amountSet <;> simp [stayForbidden, bondPosted, h, hs]

/-- **Possession is appealable only for purely residential premises**; other
issues are not touched by this sentence. -/
theorem possession_needs_residential (u : PremisesUse) :
    notBarred u .possession = true ↔ u = .residentialOnly := by
  cases u <;> decide

theorem other_issues_untouched (u : PremisesUse) : notBarred u .other = true := by
  cases u <;> decide

/-! ## 3. § 51.003: deficiency after a sale under § 51.002 -/

/-- How the property was sold. -/
inductive SaleKind where
  /-- "a foreclosure sale under Section 51.002" -/
  | under51002
  /-- Under a court judgment; § 51.004 applies. -/
  | judicial
  | other
  deriving DecidableEq, Repr

structure Sale where
  kind : SaleKind := .under51002
  /-- The day of the foreclosure sale. -/
  day : Day
  /-- "the price at which real property is sold" -/
  price : Cents
  /-- "the unpaid balance of the indebtedness secured by the real property" -/
  unpaidBalance : Cents
  deriving Repr

/-- (a): does the section govern an action to recover? A sale under § 51.002 at
a price "less than the unpaid balance". -/
def governs (s : Sale) : Bool := s.kind == .under51002 && decide (s.price < s.unpaidBalance)

/-- (a): "resulting in a deficiency". -/
def deficiency (s : Sale) : Cents := s.unpaidBalance - s.price

/-- (a): "must be brought within two years of the foreclosure sale": through the
second anniversary, extended past a Saturday, Sunday or holiday (Civ. Prac. &
Rem. Code § 16.072; the caller's holidays include days the county offices are
closed). The statutory period only; see the header on waiver. -/
def lastDayToSue (holiday : Holidays) (sale : Day) : Day :=
  (plusYears sale 2).rollPast (closedDay holiday)

def timelySuit (holiday : Holidays) (sale filed : Day) : Bool :=
  decide (filed ≤ lastDayToSue holiday sale)

/-- (b): the evidence the text lists. "Competent evidence of value may include,
but is not limited to". -/
inductive EvidenceKind where
  /-- (1) "expert opinion testimony" -/
  | expertOpinion
  /-- (2) "comparable sales" -/
  | comparableSales
  /-- (3) "anticipated marketing time and holding costs" -/
  | marketingTimeAndHoldingCosts
  /-- (4) "cost of sale" -/
  | costOfSale
  /-- (5) "the necessity and amount of any discount to be applied to the future
  sales price or the cashflow generated by the property" -/
  | discount
  | unlisted
  deriving DecidableEq, Repr

/-- (b)(1)–(5): is the kind one of the five named? An unlisted kind is not for
that reason incompetent; competence is a finding (`Valuation`). -/
def listedEvidence (k : EvidenceKind) : Bool := k != .unlisted

/-- How a fair-market-value determination was asked for. -/
inductive Request where
  | notRequested
  /-- (b): "by motion may request" -/
  | byMotion
  /-- Some other way, such as in an answer. -/
  | otherwise
  deriving DecidableEq, Repr

/-- What (b) and (c) ask about value. -/
structure Valuation where
  request : Request
  /-- "competent evidence of fair market value is introduced" -/
  competentEvidence : Bool := false
  /-- The finder of fact's "fair market value of the real property as of the date
  of the foreclosure sale". -/
  fairMarketValue : Cents := 0
  /-- (c): "the amount of any claim, indebtedness, or obligation of any kind that
  is secured by a lien or encumbrance on the real property that was not
  extinguished by the foreclosure" -/
  unextinguished : Cents := 0
  deriving DecidableEq, Repr

/-- Who the recovery is sought from: (b) "Any person against whom such a
recovery is sought". -/
inductive Obligor where
  | borrower | guarantor | otherPerson
  deriving DecidableEq, Repr

structure Defendant where
  obligor : Obligor := .borrower
  /-- Agreed by contract to give up the § 51.003 valuation and offset. -/
  waivedOffset : Bool := false
  deriving DecidableEq, Repr

/-- Not in the text: a guarantor may waive the valuation and offset
(`CaseLaw.guarantorMayWaiveOffset_ruling`). **A choice:** only a guarantor's
waiver is given effect; see `CaseLaw.borrowerMayWaiveOffset`. -/
def offsetWaived (x : Defendant) : Bool := x.obligor == .guarantor && x.waivedOffset

/-- (b), (c): is a determined fair market value used? It takes a request,
competent evidence, and no effective waiver. Otherwise "the sale price at the
foreclosure sale shall be used to compute the deficiency." **A choice:** only a
request "by motion" counts; see `CaseLaw.requestWithoutMotion`. -/
def determinationUsed (x : Defendant) (v : Valuation) : Bool :=
  v.request == .byMotion && v.competentEvidence && !offsetWaived x

/-- (c), for a sale under § 51.002: if "the fair market value is greater than the sale price", an offset "in
the amount by which the fair market value, less the amount of any claim ... not
extinguished by the foreclosure, exceeds the sale price". -/
def offset (s : Sale) (x : Defendant) (v : Valuation) : Cents :=
  if determinationUsed x v && decide (s.price < v.fairMarketValue) then
    v.fairMarketValue - v.unextinguished - s.price
  else 0

/-- Who brings the action, for (d). -/
inductive Claimant where
  | lender
  /-- "a private mortgage guaranty insurer of its subrogation rights" -/
  | subrogatedInsurer
  deriving DecidableEq, Repr

/-- (d): "Any money received by a lender from a private mortgage guaranty insurer
shall be credited to the account of the borrower". "the credit required by this
subsection shall not apply to the exercise by a private mortgage guaranty insurer
of its subrogation rights". -/
def insuranceCredit (c : Claimant) (received : Cents) : Cents :=
  match c with
  | .lender => received
  | .subrogatedInsurer => 0

/-- (d): the credit comes "prior to the lender bringing an action at law for any
deficiency owed by the borrower". `credited` is what was credited before suit. -/
def creditedBeforeSuit (c : Claimant) (received credited : Cents) : Bool :=
  decide (insuranceCredit c received ≤ credited)

/-- What is left to recover: the deficiency, less the offset of (c) and the
credit of (d), never below zero. `none` for a sale not "under Section 51.002":
this section says nothing about it (§ 51.004 covers a judicial sale). -/
def recoverable (s : Sale) (x : Defendant) (v : Valuation) (c : Claimant) (received : Cents) :
    Option Cents :=
  if s.kind == .under51002 then some (deficiency s - offset s x v - insuranceCredit c received)
  else none

/-- $300,000 owed, sold on Tuesday 5 January 2027 for $200,000. -/
def sale : Sale := { day := date 2027 1 5, price := 200_000_00, unpaidBalance := 300_000_00 }

def appraised : Valuation :=
  { request := .byMotion, competentEvidence := true, fairMarketValue := 260_000_00,
    unextinguished := 10_000_00 }

#guard governs sale && !governs { sale with price := 300_000_00 } && !governs { sale with kind := .judicial }
#guard deficiency sale = 100_000_00
-- Two years from 5 January 2027 is Friday 5 January 2029.
#guard timelySuit noHolidays (date 2027 1 5) (date 2029 1 5)
#guard !timelySuit noHolidays (date 2027 1 5) (date 2029 1 6)
-- The second anniversary of 6 January 2027 is a Saturday: Monday the 8th.
#guard lastDayToSue noHolidays (date 2027 1 6) = date 2029 1 8
#guard listedEvidence .comparableSales && !listedEvidence .unlisted
#guard offset sale {} appraised = 50_000_00
#guard offset sale {} { appraised with request := .notRequested } = 0
#guard offset sale {} { appraised with competentEvidence := false } = 0
#guard offset sale {} { appraised with fairMarketValue := 205_000_00 } = 0
#guard !offsetWaived { obligor := .borrower, waivedOffset := true }
#guard offset sale { obligor := .guarantor, waivedOffset := true } appraised = 0
#guard determinationUsed {} appraised && !determinationUsed {} { appraised with request := .otherwise }
#guard recoverable sale {} appraised .lender 20_000_00 = some 30_000_00
#guard recoverable sale {} appraised .subrogatedInsurer 20_000_00 = some 50_000_00
#guard recoverable { sale with kind := .judicial } {} appraised .lender 0 = none
#guard creditedBeforeSuit .lender 20_000_00 20_000_00 && !creditedBeforeSuit .lender 20_000_00 0
#guard creditedBeforeSuit .subrogatedInsurer 20_000_00 0

/-- **Without a determination the sale price is the measure** (c), second
sentence. -/
theorem no_determination (s : Sale) (x : Defendant) (v : Valuation)
    (h : determinationUsed x v = false) : offset s x v = 0 := by
  simp [offset, h]

/-- **With one, the deficiency after the offset is the balance less the greater
of the price and the net fair market value.** -/
theorem after_offset (s : Sale) (x : Defendant) (v : Valuation)
    (h : determinationUsed x v = true) :
    deficiency s - offset s x v
      = s.unpaidBalance - max s.price (v.fairMarketValue - v.unextinguished) := by
  unfold deficiency offset
  rw [h]
  simp only [Bool.true_and, decide_eq_true_eq]
  have hn : v.fairMarketValue - v.unextinguished ≤ v.fairMarketValue := Nat.sub_le _ _
  generalize v.fairMarketValue - v.unextinguished = net at *
  generalize v.fairMarketValue = fmv at *
  generalize s.unpaidBalance = balance
  generalize s.price = price
  unfold Cents at *
  split <;> omega

/-- **Nothing recovered ever exceeds the deficiency.** -/
theorem recoverable_le (s : Sale) (x : Defendant) (v : Valuation) (c : Claimant) (r n : Cents)
    (h : recoverable s x v c r = some n) : n ≤ deficiency s := by
  unfold recoverable at h
  split at h
  · cases h; exact Nat.le_trans (Nat.sub_le _ _) (Nat.sub_le _ _)
  · cases h

/-- **Asking for a determination never hurts the person sued**: without the
request the same sale leaves at least as much to recover. -/
theorem determination_never_raises (s : Sale) (x : Defendant) (v : Valuation) (c : Claimant)
    (r n m : Cents) (hn : recoverable s x v c r = some n)
    (hm : recoverable s x { v with request := .notRequested } c r = some m) : n ≤ m := by
  have h : offset s x { v with request := .notRequested } = 0 := rfl
  unfold recoverable at hn hm
  rw [h] at hm
  split at hn
  · rename_i hk
    rw [ite_eq_left hk] at hm
    cases hn; cases hm
    exact Nat.sub_le_sub_right (Nat.sub_le _ _) _
  · cases hn

/-! ## 4. § 202.004: enforcing restrictive covenants -/

/-- Who acts. -/
inductive Enforcer where
  /-- "a property owners' association" (§ 202.001(2)) -/
  | association
  /-- "other representative designated by an owner of real property" -/
  | designatedRepresentative
  /-- Anyone else, such as an owner suing in the owner's own right. -/
  | otherPerson
  deriving DecidableEq, Repr

/-- The two named in (a) and (b). -/
def named (e : Enforcer) : Bool := e != .otherPerson

#guard named .association && named .designatedRepresentative && !named .otherPerson

/-- (a): "arbitrary, capricious, or discriminatory" -/
inductive Defect where
  | arbitrary | capricious | discriminatory
  deriving DecidableEq, Repr

structure Exercise where
  actor : Enforcer
  /-- "An exercise of discretionary authority" -/
  discretionary : Bool
  /-- "concerning a restrictive covenant" (§ 202.001(4)) -/
  concernsCovenant : Bool
  /-- What "the court determines by a preponderance of the evidence" the exercise
  was. -/
  determined : List Defect := []
  deriving DecidableEq, Repr

/-- (a): is the exercise one the subsection speaks of? -/
def presumptionApplies (x : Exercise) : Bool :=
  named x.actor && x.discretionary && x.concernsCovenant

/-- (a): "is presumed reasonable unless the court determines by a preponderance
of the evidence that the exercise of discretionary authority was arbitrary,
capricious, or discriminatory." `none` where (a) says nothing; one of the three
is enough to defeat it. -/
def presumedReasonable (x : Exercise) : Option Bool :=
  if presumptionApplies x then some x.determined.isEmpty else none

/-- (b): "may initiate, defend, or intervene" -/
inductive Step where
  | initiate | defend | intervene | otherStep
  deriving DecidableEq, Repr

/-- (b): "litigation or an administrative proceeding" -/
inductive Forum where
  | litigation | administrative | otherForum
  deriving DecidableEq, Repr

/-- (b): what the proceeding affects. -/
inductive Affects where
  /-- "the enforcement of a restrictive covenant" -/
  | enforcement
  /-- "the protection, preservation, or operation of the property covered by the
  dedicatory instrument" -/
  | protection | preservation | operation
  | somethingElse
  deriving DecidableEq, Repr

/-- (b): the standing the subsection gives. `false` means (b) does not give it,
not that no other law does. -/
def mayParticipate (e : Enforcer) (s : Step) (f : Forum) (a : Affects) : Bool :=
  named e && s != .otherStep && f != .otherForum && a != .somethingElse

/-- (c): "in an amount not to exceed $200 for each day of the violation." -/
def statutoryCap (days : Nat) : Cents := 200_00 * days

/-- (c) as its words read: "A court may assess civil damages for the violation of
a restrictive covenant" up to the cap. "May": any amount up to it, or nothing. -/
def textAllows (days : Nat) (amount : Cents) : Bool := decide (amount ≤ statutoryCap days)

/-- The other damages awarded for the cause of action. -/
inductive OtherDamages where
  | noDamages | nominalOnly | moreThanNominal
  deriving DecidableEq, Repr

/-- How firmly the violation and its days were proved. -/
inductive Proof where
  | notProved | preponderance | clearAndConvincing
  deriving DecidableEq, Repr

/-- (c) as applied: the text's cap, and, because these are exemplary damages,
nothing unless more than nominal other damages are awarded (Civ. Prac. & Rem.
Code § 41.004(a); `CaseLaw.civilDamagesWithoutActual_ruling`). No fraud, malice
or gross negligence need be shown (the same opinion, reading § 41.003(c)), but
§ 41.003(c) still asks that the claimant prove "by clear and convincing evidence
that the damages result from the specified circumstances": here, the violation
and the days it went on. -/
def mayAssess (days : Nat) (proof : Proof) (other : OtherDamages) (amount : Cents) : Bool :=
  textAllows days amount &&
    (amount == 0 || (proof == .clearAndConvincing && other == .moreThanNominal))

/-- (c), several covenants violated: each has its own $200 a day. **A choice:**
"the violation of a restrictive covenant" is counted covenant by covenant; see
`CaseLaw.capPerCovenant`. The list holds each violation's days. -/
def totalCap (violations : List Nat) : Cents := (violations.map statutoryCap).sum

def board : Exercise := { actor := .association, discretionary := true, concernsCovenant := true }

#guard presumptionApplies board && !presumptionApplies { board with actor := .otherPerson }
#guard !presumptionApplies { board with discretionary := false }
#guard presumedReasonable board = some true
#guard presumedReasonable { board with determined := [.discriminatory] } = some false
#guard presumedReasonable { board with concernsCovenant := false } = none
#guard mayParticipate .association .intervene .administrative .preservation
#guard mayParticipate .designatedRepresentative .defend .litigation .enforcement
#guard !mayParticipate .otherPerson .initiate .litigation .enforcement
#guard !mayParticipate .association .initiate .litigation .somethingElse
#guard statutoryCap 52 = 10_400_00
#guard textAllows 1 200_00 && !textAllows 1 200_01
#guard mayAssess 52 .clearAndConvincing .moreThanNominal 10_400_00 &&
  !mayAssess 52 .clearAndConvincing .noDamages 10_400_00
#guard !mayAssess 52 .preponderance .moreThanNominal 10_400_00
#guard mayAssess 52 .notProved .noDamages 0
#guard totalCap [10, 10] = 4_000_00

/-- **One defect is enough.** -/
theorem presumption_falls (x : Exercise) (h : presumptionApplies x = true) :
    presumedReasonable x = some false ↔ x.determined ≠ [] := by
  cases hd : x.determined <;> simp [presumedReasonable, h, hd]

/-- **No award exceeds $200 a day.** -/
theorem award_le_cap (days : Nat) (p : Proof) (o : OtherDamages) (a : Cents)
    (h : mayAssess days p o a = true) : a ≤ statutoryCap days := by
  simp only [mayAssess, textAllows, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1

/-- **Without more than nominal other damages the award is zero.** -/
theorem needs_other_damages (days : Nat) (p : Proof) (o : OtherDamages) (a : Cents)
    (ho : o ≠ .moreThanNominal) (h : mayAssess days p o a = true) : a = 0 := by
  simp [mayAssess, ho] at h
  exact h.2

/-- **Without clear and convincing proof the award is zero** (§ 41.003(c)). -/
theorem needs_clear_proof (days : Nat) (p : Proof) (o : OtherDamages) (a : Cents)
    (hp : p ≠ .clearAndConvincing) (h : mayAssess days p o a = true) : a = 0 := by
  simp [mayAssess, hp] at h
  exact h.2

/-- **The words of (c) and the court's result differ**: the text alone allows
$200 for a day's violation with only nominal damages; Chapter 41 does not. -/
theorem text_and_court_differ :
    textAllows 1 200_00 = true ∧ mayAssess 1 .clearAndConvincing .nominalOnly 200_00 = false := by
  decide

/-! ## 5. Citations -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PR, "24.001"), (.PR, "24.002"), (.PR, "24.004"), (.PR, "24.005"), (.PR, "24.006"),
   (.PR, "91.001"),
   (.PR, "24.007"), (.PR, "24.0052"), (.PR, "24.0053"), (.PR, "24.0054"), (.PR, "24.0061"),
   (.PR, "51.002"), (.PR, "51.003"), (.PR, "51.004"), (.PR, "51.005"),
   (.PR, "202.001"), (.PR, "202.002"), (.PR, "202.003"), (.PR, "202.004"),
   (.CP, "16.072"), (.CP, "41.002"), (.CP, "41.003"), (.CP, "41.004"), (.CP, "41.008"),
   (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ## 6. What the text leaves open, and what courts have answered -/

namespace CaseLaw

/-- `offsetWaived`. -/
def guarantorMayWaiveOffset : OpenQuestion where
  sections := [(.PR, "51.003")]
  question := "§ 51.003 says nothing about waiver. May a guarantor give up by contract \
    the fair-market-value determination and offset of subsections (b) and (c)?"
  assumed := "Yes: a guarantor's waiver is given effect, and the sale price computes the \
    deficiency (`offsetWaived`)."

def guarantorMayWaiveOffset_ruling : Ruling guarantorMayWaiveOffset where
  citation := "Kelly v. First State Bank Central Texas, No. 03-10-00460-CV (Tex. \
    App.—Austin Dec. 30, 2011) (mem. op.)"
  opinion := 2953105
  court := .appeals
  words := "We agree with the analysis and conclusions in Segal and Sleutel that a guarantor \
    may contractually waive his statutory rights to a fair market valuation and offset."
  holding := "A guarantor may contractually waive the right to a fair market valuation and \
    offset, and Kelly had; the foreclosure sale prices set the deficiency."
  changed := true
  currency := "§ 51.003 has not been amended since it was added in 1991. The opinion is a \
    civil memorandum opinion. Moayedi v. Interstate 35/Chisam Road, L.P., 438 S.W.3d 1 \
    (Tex. 2014), is understood to decide the same point for guarantors; its text is not on \
    disk and was not checked."

/-- `offsetWaived`, for the borrower. -/
def borrowerMayWaiveOffset : OpenQuestion where
  sections := [(.PR, "51.003")]
  question := "May the borrower, and not only a guarantor, waive the offset of § 51.003 \
    by contract?"
  assumed := "Not given effect: the definitions apply a waiver to a guarantor only \
    (`offsetWaived`)."

theorem borrowerMayWaiveOffset_settled : Settled borrowerMayWaiveOffset := sorry

/-- `determinationUsed`. -/
def requestWithoutMotion : OpenQuestion where
  sections := [(.PR, "51.003")]
  question := "Subsection (b) says a person sued 'by motion may request' a determination; \
    subsection (c) speaks of whether any party 'requests' one. Does a request made in a \
    pleading or at trial, without a motion, count?"
  assumed := "No: only a request by motion (`determinationUsed`)."

theorem requestWithoutMotion_settled : Settled requestWithoutMotion := sorry

/-- `demandComplies`, `forcibleDetainer`. -/
def detainerBeforeNoticeRuns : OpenQuestion where
  sections := [(.PR, "24.002"), (.PR, "24.005")]
  question := "§ 24.002(b) says the demand must comply with the notice requirements of \
    § 24.005. Is a refusal made before the notice period ends already a forcible detainer?"
  assumed := "Yes, if the demand is in writing, by a person entitled, and in proper form and \
    delivery; the period governs when suit may be filed (`suitLies`)."

theorem detainerBeforeNoticeRuns_settled : Settled detainerBeforeNoticeRuns := sorry

/-- `stayForbidden`. -/
def indigenceExcusesBond : OpenQuestion where
  sections := [(.PR, "24.007")]
  question := "§ 24.007 forbids a stay 'under any circumstances' without a supersedeas \
    bond. Is an indigent appellant excused from filing one?"
  assumed := "No: nothing but the bond lifts the bar (`stayForbidden`)."

def indigenceExcusesBond_ruling : Ruling indigenceExcusesBond where
  citation := "Herrera v. Inverterra Holdings, LLC, No. 04-22-00794-CV (Tex. App.—San \
    Antonio Mar. 1, 2023) (per curiam) (mem. op.)"
  opinion := 9377259
  court := .appeals
  words := "In an appeal to this court from a county court at law’s judgment of eviction, a \
    party’s indigence does not relieve him of the obligation to file a supersedeas bond."
  holding := "Indigence does not excuse the supersedeas bond for a stay of a county court's \
    eviction judgment."
  changed := false
  currency := "§ 24.007 was last amended effective January 1, 2016, before the opinion."

/-- `mayAssess`. -/
def civilDamagesWithoutActual : OpenQuestion where
  sections := [(.PR, "202.004"), (.CP, "41.004")]
  question := "§ 202.004(c) asks for no proof of actual damages. May a court assess its \
    civil damages when the claimant is awarded no damages other than nominal ones?"
  assumed := "No: they are exemplary damages under Civ. Prac. & Rem. Code ch. 41, so more \
    than nominal other damages must be awarded (`mayAssess`)."

def civilDamagesWithoutActual_ruling : Ruling civilDamagesWithoutActual where
  citation := "KBG Investments, LLC v. Greenspoint Property Owners' Ass'n, Inc., 478 S.W.3d \
    111 (Tex. App.—Houston [14th Dist.] 2015)"
  opinion := 4052178
  court := .appeals
  words := "we hold that the statutory damages awarded constitute exemplary damages, which are \
    available only if the claimant also is awarded more than a nominal amount of other damages \
    for the cause of action."
  holding := "Civil damages under § 202.004(c) are exemplary damages, unavailable to a \
    claimant who is awarded no more than nominal other damages."
  changed := true
  currency := "§ 202.004 and § 41.004(a) have not been amended since the opinion. The opinion \
    says Uptegraph v. Sandalwood Civic Club, 312 S.W.3d 918, 938 (Tex. App.—Houston [1st \
    Dist.] 2010, no pet.), held actual damages unnecessary without being asked about ch. 41. \
    Later decisions of other courts of appeals were not searched beyond the opinions on disk, \
    and subsequent history was not checked."

/-- `totalCap`. -/
def capPerCovenant : OpenQuestion where
  sections := [(.PR, "202.004")]
  question := "§ 202.004(c) allows $200 'for each day of the violation' of a restrictive \
    covenant. When two covenants are violated on the same day, is the limit $200 or $400?"
  assumed := "$400: each covenant's violation has its own limit (`totalCap`)."

theorem capPerCovenant_settled : Settled capPerCovenant := sorry

end CaseLaw

end TxLaw.Rules.PR.EvictionDeficiencyAndCovenants
