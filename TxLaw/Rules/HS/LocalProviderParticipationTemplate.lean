import TxLaw.Rules.Core

/-!
# Health and Safety Code ch. 291: a county local provider participation program

Chapter 291 is the first of several county "health care provider participation
program" chapters whose hearing and payment sections follow one template. This
file reads chapter 291's version:

* § 291.052: collecting a mandatory payment needs "an affirmative vote of a
  majority of the members of the commissioners court";
* § 291.101: a yearly public hearing, with newspaper notice "not later than the
  fifth day before" it, at which a paying hospital may be heard;
* § 291.151: the payment is assessed on each hospital's net patient revenue;
  it must be "uniformly proportionate" (b); all payments together may not
  exceed six percent of aggregate net patient revenue (c); revenue used for
  the county's administrative expenses may not exceed "the lesser of four
  percent of the total revenue generated from the mandatory payment or
  $20,000" (d); no surcharge to patients (e);
* § 291.153: interest, penalties and discounts follow the law on county ad
  valorem taxes (a cross-reference only; see `CaseLaw.adminCapBase`).

Read with them: § 291.001 (definitions), § 291.002 (which counties), § 291.103
(the fund, which includes "penalties and interest"), and Constitution art. V,
§ 18(b) (a commissioners court is four commissioners and the county judge).

Money is in cents (`100_00` is $100). The money fields are typed `Nat` rather
than Core's `Cents` (an abbreviation for `Nat`) so that `omega` sees them
directly in the proofs; they are still amounts in cents. Days are day numbers
on one calendar.

Choices recorded rather than settled: when payments are counted in whole
cents, reading "uniformly proportionate" (b) as exact equality of ratios can
force every payment to zero (`exact_cents_reading_can_force_zero`), which is
why `b151` is marked as a choice; the text itself does not say that amounts
are whole cents or that rounding is needed. And for the 4% administrative base
in (d), whether "revenue generated" means payments collected or payments
assessed (`admin_collected_vs_assessed_matters`), and whether it counts
penalties and interest (`admin_base_matters`), both change results.

Not modelled: the "hold harmless" bar of § 291.151(b) (it incorporates
42 U.S.C. § 1396b(w)); quarterly assessment and annual updating under
§ 291.151(a); the uses of the fund (§ 291.103(c)) beyond the administrative cap;
the Tax Code rules § 291.153 points to; collection by contract (§ 291.152);
§ 291.154; the right of a paying hospital's representative to be heard
(§ 291.101(c)); the Government Code definition of the border region (§ 291.002(2)),
taken as a fact. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.HS.LocalProviderParticipationTemplate

/-! ## 1. Types -/

/-- What § 291.002 asks about a county. -/
structure County where
  /-- § 291.002(1): "is not served by a hospital district or a public hospital". -/
  noDistrictOrPublicHospital : Bool := false
  /-- § 291.002(2): in the Texas-Louisiana border region (Gov't Code § 2056.002), taken as given. -/
  borderRegion : Bool := false
  /-- § 291.002(3): population. -/
  population : Nat := 0
  deriving DecidableEq, Repr

/-- A vote of the commissioners court. § 291.052. -/
structure Vote where
  /-- Members of the court. Art. V, § 18(b): four commissioners and the county judge. -/
  members : Nat := 5
  /-- Members voting for the order. -/
  ayes : Nat := 0
  deriving DecidableEq, Repr

/-- The yearly hearing. § 291.101. -/
structure Hearing where
  /-- (a): a public hearing was held this year. -/
  held : Bool := false
  /-- (a): it was on the amounts the court intends to require and how the revenue is to be spent. -/
  onAmountsAndUses : Bool := false
  /-- (b): notice published "in a newspaper of general circulation in the county". -/
  noticeInCountyNewspaper : Bool := false
  /-- (b): day the notice was published. -/
  noticeDay : Nat := 0
  /-- (a)–(b): day of the hearing. -/
  hearingDay : Nat := 0
  deriving DecidableEq, Repr

/-- One paying hospital in one year. § 291.151. -/
structure Hospital where
  /-- (a)–(c): net patient revenue, in cents. -/
  revenue : Nat := 0
  /-- (b)–(c): the mandatory payment required of it, in cents. -/
  payment : Nat := 0
  /-- (e): the hospital added the payment to a patient's bill as a surcharge. -/
  surcharged : Bool := false
  deriving DecidableEq, Repr

/-- Where the first year's net patient revenue comes from. § 291.151(a). -/
structure FirstYearData where
  /-- Data reported to the Department of State Health Services under §§ 311.032
  and 311.033 "in the fiscal year ending in 2013". `some v`: the provider reported
  data from which its net patient revenue `v` is determined (§ 311.033(a)(1)–(2)
  require gross revenue and deductions from it, not net revenue as such);
  `none`: it "did not report any data" in that year. -/
  dshs2013 : Option Nat := none
  /-- Medicare cost reports the provider submitted: (fiscal year, net patient revenue). -/
  medicareReports : List (Nat × Nat) := []
  deriving DecidableEq, Repr

/-- A year's money in the program. § 291.151(d). -/
structure Year where
  /-- Mandatory payments assessed for the year (what (d) sets payments to
  "generate"), in cents. -/
  assessed : Nat := 0
  /-- Mandatory payments actually collected, in cents. -/
  collected : Nat := 0
  /-- Penalties and interest on delinquent payments (§§ 291.103(b)(1), 291.153). -/
  penaltiesInterest : Nat := 0
  /-- Revenue from payments used for the county's administrative expenses. -/
  admin : Nat := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 291.002: "applies only to a county that" (1) has no hospital district or
public hospital, (2) is in the border region, and (3) "has a population of more
than 51,000 but less than 65,000". -/
def s002 (c : County) : Bool :=
  c.noDistrictOrPublicHospital && c.borderRegion && 51_000 < c.population && c.population < 65_000

/-- § 291.052: no collection "without an affirmative vote of a majority of the
members of the commissioners court". The count is of members, not of those
present or voting. -/
def s052 (v : Vote) : Bool := v.members < 2 * v.ayes

/-- § 291.101(a): "Each year" a "public hearing on the amounts of any mandatory
payments ... and how the revenue derived from those payments is to be spent". -/
def a101 (h : Hearing) : Bool := h.held && h.onAmountsAndUses

/-- § 291.101(b): notice published in a county newspaper "not later than the
fifth day before the date of the hearing". -/
def b101 (h : Hearing) : Bool := h.noticeInCountyNewspaper && h.noticeDay + 5 ≤ h.hearingDay

/-- The last day (b) allows, counted back from the hearing. -/
def lastNoticeDay (h : Hearing) : Nat := h.hearingDay - 5

/-- The earliest Medicare cost report for fiscal year `y` or later. -/
def earliestFrom (y : Nat) : List (Nat × Nat) → Option (Nat × Nat)
  | [] => none
  | (fy, v) :: rest =>
    match earliestFrom y rest with
    | some (fy', v') => if y ≤ fy && fy ≤ fy' then some (fy, v) else some (fy', v')
    | none => if y ≤ fy then some (fy, v) else none

/-- § 291.151(a), first year: the base is the data reported to DSHS "in the
fiscal year ending in 2013 or, if the institutional health care provider did
not report any data", the "Medicare cost report submitted for the 2013 fiscal
year or for the closest subsequent fiscal year for which the provider submitted"
one. `none`: the text names no base. -/
def a151FirstYearBase (d : FirstYearData) : Option Nat :=
  match d.dshs2013 with
  | some v => some v
  | none => (earliestFrom 2013 d.medicareReports).map (·.2)

/-- Aggregate net patient revenue of all paying hospitals. § 291.151(c). -/
def totalRevenue (hs : List Hospital) : Nat := (hs.map (·.revenue)).foldr (· + ·) 0

/-- All mandatory payments required. § 291.151(c). -/
def totalPayments (hs : List Hospital) : Nat := (hs.map (·.payment)).foldr (· + ·) 0

/-- § 291.151(b): each payment "must be uniformly proportionate with the amount
of net patient revenue generated by each paying hospital". **A choice:** read
as exact equality of the ratios payment / revenue for every pair, compared by
cross-multiplication. The text names no rounding tolerance; see
`exact_proportion_can_forbid_any_payment`. -/
def b151 (hs : List Hospital) : Bool :=
  hs.all fun h => hs.all fun k => h.payment * k.revenue == k.payment * h.revenue

/-- Every payment is `bp` basis points of the hospital's revenue, exactly. A
way of meeting (b). -/
def atRate (bp : Nat) (hs : List Hospital) : Bool :=
  hs.all fun h => h.payment * 10_000 == bp * h.revenue

/-- § 291.151(c), as written for one hospital: its payment "may not exceed an
amount that, when added to the amount of the mandatory payments required from
all other paying hospitals in the county, equals an amount of revenue that
exceeds six percent of the aggregate net patient revenue". -/
def c151Literal (payment others aggRevenue : Nat) : Prop :=
  ∀ x, 6 * aggRevenue < 100 * (x + others) → payment ≤ x

/-- § 291.151(c), read as an aggregate cap: all payments together are at most
six percent of aggregate net patient revenue. `cap_implies_literal` and
`literal_within_a_cent` show the two readings meet to within one cent. -/
def c151 (hs : List Hospital) : Bool := 100 * totalPayments hs ≤ 6 * totalRevenue hs

/-- § 291.151(d), administrative cap: revenue used for administrative expenses
"may not exceed the lesser of four percent of the total revenue generated from
the mandatory payment or $20,000". **A choice**, in two parts: "generated" is
read as actually collected, not as assessed or required (see
`CaseLaw.adminCapCollected`); and the base leaves out penalties and interest
(see `CaseLaw.adminCapBase`). -/
def d151Admin (y : Year) : Bool := 100 * y.admin ≤ 4 * y.collected && y.admin ≤ 20_000_00

/-- The same cap as one number: the lesser of 4% (rounded down to the cent)
and $20,000. -/
def adminCap (base : Nat) : Nat := min (base * 4 / 100) 20_000_00

/-- Another reading of (d)'s base: the payments assessed, whether or not
collected. -/
def d151AdminAssessed (y : Year) : Bool :=
  100 * y.admin ≤ 4 * y.assessed && y.admin ≤ 20_000_00

/-- The other reading of (d)'s base, counting penalties and interest
(§ 291.103(b)(1) puts them in the fund as revenue "attributable to mandatory payments"). -/
def d151AdminWithPenalties (y : Year) : Bool :=
  100 * y.admin ≤ 4 * (y.collected + y.penaltiesInterest) && y.admin ≤ 20_000_00

/-- § 291.151(d), opening words: payments set "in amounts that in the aggregate
will generate sufficient revenue" for administrative expenses, the
intergovernmental transfer and indigent programs, "Subject to the maximum
amount prescribed by Subsection (c)". `need` is the sum of the three. -/
def d151Sufficient (hs : List Hospital) (need : Nat) : Bool := need ≤ totalPayments hs

/-- § 291.151(e): "A paying hospital may not add a mandatory payment ... as a
surcharge to a patient." (a) opens "Except as provided by Subsection (e)", but
(e) restricts the hospital, not the county's power to assess; it is read here
as a separate prohibition. -/
def e151 (h : Hospital) : Bool := !h.surcharged

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.HS, "291.001"), (.HS, "291.002"), (.HS, "291.003"), (.HS, "291.051"), (.HS, "291.052"),
   (.HS, "291.101"), (.HS, "291.103"), (.HS, "291.151"), (.HS, "291.152"), (.HS, "291.153"),
   (.HS, "291.154"), (.HS, "311.032"), (.HS, "311.033"), (.CN, "5.18")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### § 291.002 and § 291.052 -/

/-- Both population bounds are strict: 51,000 and 65,000 are outside the chapter. -/
example : s002 { noDistrictOrPublicHospital := true, borderRegion := true, population := 51_000 } = false ∧
    s002 { noDistrictOrPublicHospital := true, borderRegion := true, population := 51_001 } = true ∧
    s002 { noDistrictOrPublicHospital := true, borderRegion := true, population := 65_000 } = false := by
  decide

/-- The majority test computed two ways: more than half the members, or at
least half (rounded down) plus one. -/
theorem majority_two_ways (v : Vote) : s052 v = true ↔ v.members / 2 + 1 ≤ v.ayes := by
  simp [s052]; omega

/-- On a full five-member court, three votes are needed however many members
are absent: a 2–0 vote with three absent does not authorize collection. -/
theorem three_of_five (ayes : Nat) : s052 { members := 5, ayes } = true ↔ 3 ≤ ayes := by
  simp [s052]; omega

/-! ### § 291.101 -/

/-- The notice deadline computed two ways agrees: publishing at least five days
ahead is publishing no later than `lastNoticeDay`. -/
theorem notice_two_ways (h : Hearing) (hd : 5 ≤ h.hearingDay) :
    h.noticeDay + 5 ≤ h.hearingDay ↔ h.noticeDay ≤ lastNoticeDay h := by
  simp [lastNoticeDay]; omega

/-- Earlier notice never hurts. -/
theorem earlier_notice_ok (h : Hearing) (d : Nat) (hd : d ≤ h.noticeDay) (hb : b101 h = true) :
    b101 { h with noticeDay := d } = true := by
  simp only [b101, Bool.and_eq_true, decide_eq_true_eq] at hb ⊢
  exact ⟨hb.1, by omega⟩

-- Hearing on day 20: notice on day 15 (the fifth day before) is timely; day 16 is late.
example : b101 { noticeInCountyNewspaper := true, noticeDay := 15, hearingDay := 20 } = true := by decide
example : b101 { noticeInCountyNewspaper := true, noticeDay := 16, hearingDay := 20 } = false := by decide

/-! ### § 291.151(a): the first year's base -/

-- No DSHS data; cost reports for 2015 and 2014: the 2014 report is the closest subsequent one.
example : a151FirstYearBase { medicareReports := [(2015, 9_000_000_00), (2014, 8_000_000_00)] }
    = some 8_000_000_00 := by rfl
-- DSHS data for 2013 comes first, whatever cost reports exist.
example : a151FirstYearBase { dshs2013 := some 7_000_000_00, medicareReports := [(2013, 8_000_000_00)] }
    = some 7_000_000_00 := by rfl

/-- **(a) runs out of sources for a hospital that has filed nothing.** A
hospital opened after fiscal 2013, that reported no data to DSHS in the fiscal
year ending in 2013 and has not yet submitted any Medicare cost report, has no
first-year base under (a): both sources the text names are empty. Once it
submits a report for 2016, that report is "the closest subsequent fiscal year"
and supplies the base. -/
theorem first_year_base_silent :
    a151FirstYearBase { medicareReports := [] } = none ∧
    a151FirstYearBase { medicareReports := [(2016, 8_000_000_00)] } = some 8_000_000_00 :=
  ⟨rfl, rfl⟩

/-! ### § 291.151(b)–(c): proportion and the six percent cap -/

/-- (c)'s wording, per hospital, is the aggregate cap: if all payments are
within six percent, each hospital meets the literal test. -/
theorem cap_implies_literal (p o R : Nat) (h : 100 * (p + o) ≤ 6 * R) : c151Literal p o R := by
  intro x hx; omega

/-- Conversely, a nonzero payment meeting the literal test leaves the total at
most one cent over six percent; the cent is an artifact of counting in whole
cents (an "amount" in the text is not limited to whole cents). -/
theorem literal_within_a_cent (p o R : Nat) (h : c151Literal p o R) (hp : 0 < p) :
    100 * (p + o) ≤ 6 * R + 100 := by
  have := h (p - 1)
  omega

theorem totalPayments_cons (h : Hospital) (hs : List Hospital) :
    totalPayments (h :: hs) = h.payment + totalPayments hs := rfl

theorem totalRevenue_cons (h : Hospital) (hs : List Hospital) :
    totalRevenue (h :: hs) = h.revenue + totalRevenue hs := rfl

/-- A uniform rate carries over to the totals. -/
theorem atRate_totals (bp : Nat) (hs : List Hospital) (h : atRate bp hs = true) :
    totalPayments hs * 10_000 = bp * totalRevenue hs := by
  induction hs with
  | nil => rfl
  | cons k ks ih =>
    simp only [atRate, List.all_cons, Bool.and_eq_true, beq_iff_eq] at h
    rw [totalPayments_cons, totalRevenue_cons, Nat.add_mul, Nat.mul_add, h.1, ih h.2]

/-- A uniform rate is uniformly proportionate. -/
theorem atRate_proportionate (bp : Nat) (hs : List Hospital) (h : atRate bp hs = true) :
    b151 hs = true := by
  simp only [atRate, List.all_eq_true, beq_iff_eq] at h
  simp only [b151, List.all_eq_true, beq_iff_eq]
  intro a ha b hb
  have e : a.payment * b.revenue * 10_000 = b.payment * a.revenue * 10_000 := by
    calc a.payment * b.revenue * 10_000 = (a.payment * 10_000) * b.revenue := by
            rw [Nat.mul_right_comm]
      _ = bp * a.revenue * b.revenue := by rw [h a ha]
      _ = (bp * b.revenue) * a.revenue := by rw [Nat.mul_right_comm]
      _ = (b.payment * 10_000) * a.revenue := by rw [h b hb]
      _ = b.payment * a.revenue * 10_000 := by rw [Nat.mul_right_comm]
  exact Nat.eq_of_mul_eq_mul_right (by decide) e

/-- A uniform rate of at most 600 basis points (6%) keeps the county within (c). -/
theorem rate_at_most_six_percent_within_cap (bp : Nat) (hs : List Hospital)
    (h : atRate bp hs = true) (hbp : bp ≤ 600) : c151 hs = true := by
  have t := atRate_totals bp hs h
  have m : bp * totalRevenue hs ≤ 600 * totalRevenue hs := Nat.mul_le_mul_right _ hbp
  simp only [c151, decide_eq_true_eq]
  omega

/-- And 6% is the highest uniform rate (c) allows, when there is any revenue. -/
theorem cap_bounds_rate (bp : Nat) (hs : List Hospital)
    (h : atRate bp hs = true) (hc : c151 hs = true) (hR : 0 < totalRevenue hs) : bp ≤ 600 := by
  have t := atRate_totals bp hs h
  simp only [c151, decide_eq_true_eq] at hc
  have m : bp * totalRevenue hs ≤ 600 * totalRevenue hs := by omega
  exact Nat.le_of_mul_le_mul_right m hR

theorem payment_le_total (h : Hospital) (hs : List Hospital) (hm : h ∈ hs) :
    h.payment ≤ totalPayments hs := by
  induction hs with
  | nil => cases hm
  | cons k ks ih =>
    rw [totalPayments_cons]
    cases hm with
    | head => omega
    | tail _ hm' => have := ih hm'; omega

/-- Summing one hospital's cross-multiplied proportion over the county. -/
theorem prop_sum (p r : Nat) (hs : List Hospital)
    (h : ∀ k ∈ hs, p * k.revenue = k.payment * r) :
    p * totalRevenue hs = totalPayments hs * r := by
  induction hs with
  | nil => simp [totalRevenue, totalPayments]
  | cons k ks ih =>
    rw [totalRevenue_cons, totalPayments_cons, Nat.mul_add, Nat.add_mul,
      h k (List.mem_cons_self ..), ih (fun j hj => h j (List.mem_cons_of_mem _ hj))]

/-- **Each hospital stays under six percent of its own revenue.** Under (b) and
(c), no single paying hospital is required to pay more than 6% of its own net
patient revenue. -/
theorem each_within_six_percent (hs : List Hospital) (hb : b151 hs = true) (hc : c151 hs = true)
    (h : Hospital) (hm : h ∈ hs) : 100 * h.payment ≤ 6 * h.revenue := by
  simp only [b151, List.all_eq_true, beq_iff_eq] at hb
  simp only [c151, decide_eq_true_eq] at hc
  have s := prop_sum h.payment h.revenue hs (hb h hm)
  have pt := payment_le_total h hs hm
  cases Nat.eq_zero_or_pos (totalRevenue hs) with
  | inl h0 => omega
  | inr hpos =>
    have key : totalRevenue hs * (100 * h.payment) ≤ totalRevenue hs * (6 * h.revenue) := by
      calc totalRevenue hs * (100 * h.payment) = 100 * (h.payment * totalRevenue hs) := by
              rw [Nat.mul_comm, Nat.mul_assoc]
        _ = 100 * (totalPayments hs * h.revenue) := by rw [s]
        _ = (100 * totalPayments hs) * h.revenue := by rw [Nat.mul_assoc]
        _ ≤ (6 * totalRevenue hs) * h.revenue := Nat.mul_le_mul_right _ hc
        _ = totalRevenue hs * (6 * h.revenue) := by
              rw [Nat.mul_comm 6, Nat.mul_assoc]
    exact Nat.le_of_mul_le_mul_left key hpos

/-- **A limit of this file's encoding, not of the text.** When payments are
counted in whole cents and (b) is read as exact equality of ratios (`b151`),
two hospitals with net patient revenue of $1,000,000.01 and $1,000,000.00 can
only be assessed zero within the 6% cap of (c), though (c) allows about
$120,000. The statute does not limit an "amount" to whole cents (6% of
$1,000,000.01 is $60,000.0006, and `atRate` is then exact), so this shows why
`b151` is a choice (`CaseLaw.proportionRounding`), not a gap in § 291.151(b). -/
theorem exact_cents_reading_can_force_zero (p q : Nat)
    (hb : b151 [{ revenue := 1_000_000_01, payment := p }, { revenue := 1_000_000_00, payment := q }] = true)
    (hc : c151 [{ revenue := 1_000_000_01, payment := p }, { revenue := 1_000_000_00, payment := q }] = true) :
    p = 0 ∧ q = 0 := by
  simp [b151, c151, totalPayments, totalRevenue] at hb hc
  omega

-- A $10,000,000 hospital and a $5,000,000 one, both at 6%: $600,000 and $300,000 meet (b) and (c).
example : b151 [{ revenue := 10_000_000_00, payment := 600_000_00 },
    { revenue := 5_000_000_00, payment := 300_000_00 }] = true ∧
  c151 [{ revenue := 10_000_000_00, payment := 600_000_00 },
    { revenue := 5_000_000_00, payment := 300_000_00 }] = true := by
  simp [b151, c151, totalPayments, totalRevenue]

/-- "Subject to the maximum amount prescribed by Subsection (c)": when the needs
in (d) exceed 6% of aggregate revenue, no assessment meets both, and (c) governs. -/
theorem need_above_cap_cannot_be_met (hs : List Hospital) (need : Nat)
    (hn : 6 * totalRevenue hs < 100 * need) :
    ¬ (c151 hs = true ∧ d151Sufficient hs need = true) := by
  simp [c151, d151Sufficient]; omega

/-! ### § 291.151(d): the administrative cap -/

/-- The cap computed two ways agrees: within 4% and within $20,000 is within
`adminCap`. -/
theorem admin_two_ways (y : Year) : d151Admin y = true ↔ y.admin ≤ adminCap y.collected := by
  simp [d151Admin, adminCap]; omega

/-- **The lesser of the two is 4% up to $500,000 collected and $20,000 above.** -/
theorem admin_cap_bands (base : Nat) :
    (base ≤ 500_000_00 → adminCap base = base * 4 / 100) ∧
    (500_000_00 ≤ base → adminCap base = 20_000_00) := by
  simp only [adminCap, Nat.min_def]
  constructor <;> intro h <;> split <;> omega

/-- With (c): administrative spending is at most 0.24% (4% of 6%) of the
aggregate net patient revenue, when everything assessed is collected. -/
theorem admin_at_most_024_percent (hs : List Hospital) (y : Year)
    (hc : c151 hs = true) (hcol : y.collected ≤ totalPayments hs) (ha : d151Admin y = true) :
    10_000 * y.admin ≤ 24 * totalRevenue hs := by
  simp [c151, d151Admin] at hc ha; omega

/-- Whatever the rate within (c), the $20,000 limit never binds below about
$8.33 million of aggregate revenue: up to $8,333,333 the 4% limit is the lesser
(when no more is collected than assessed). -/
theorem four_percent_binds_small_counties (hs : List Hospital) (y : Year)
    (hc : c151 hs = true) (hcol : y.collected ≤ totalPayments hs)
    (hR : totalRevenue hs ≤ 8_333_333_00) : adminCap y.collected = y.collected * 4 / 100 := by
  simp [c151] at hc
  exact (admin_cap_bands y.collected).1 (by omega)

/-- **Whether penalties and interest count toward the 4% base matters.** $100,000
collected, $10,000 of penalties and interest, $4,200 spent on administration:
over the cap on the base of payments alone, under it if penalties and interest
count. -/
theorem admin_base_matters :
    ∃ y : Year, d151Admin y = false ∧ d151AdminWithPenalties y = true :=
  ⟨{ collected := 100_000_00, penaltiesInterest := 10_000_00, admin := 4_200_00 }, by
    simp [d151Admin, d151AdminWithPenalties]⟩

/-- **Whether "generated" means collected or assessed matters.** $100,000
assessed, $80,000 collected (the rest delinquent), $3,500 spent on
administration: over 4% of what was collected, within 4% of what was assessed. -/
theorem admin_collected_vs_assessed_matters :
    ∃ y : Year, d151Admin y = false ∧ d151AdminAssessed y = true :=
  ⟨{ assessed := 100_000_00, collected := 80_000_00, admin := 3_500_00 }, by
    simp [d151Admin, d151AdminAssessed]⟩

-- $300,000 collected: the cap is $12,000. $900,000 collected: $20,000.
example : adminCap 300_000_00 = 12_000_00 := by simp [adminCap]
example : adminCap 900_000_00 = 20_000_00 := by simp [adminCap]

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `b151` (exact ratios), `each_within_six_percent`; see `exact_cents_reading_can_force_zero`. -/
def proportionRounding : OpenQuestion where
  sections := [(.HS, "291.151")]
  question := "§ 291.151(b) requires payments 'uniformly proportionate' with each hospital's net \
    patient revenue. If payments are set and billed in whole cents, exact proportion is \
    sometimes possible only at zero. Does 'uniformly proportionate' allow payments rounded to \
    the cent from a uniform rate, and if so how much deviation?"
  assumed := "Exact equality of payment-to-revenue ratios (`b151`), with amounts in whole cents."

/-- `d151Admin`, `admin_two_ways`, `admin_cap_bands`; see `admin_base_matters`. -/
def adminCapBase : OpenQuestion where
  sections := [(.HS, "291.151"), (.HS, "291.103"), (.HS, "291.153")]
  question := "In § 291.151(d), does 'the total revenue generated from the mandatory payment' \
    (the base for the 4% administrative limit) include penalties and interest on delinquent \
    payments, which § 291.103(b)(1) counts as revenue attributable to mandatory payments?"
  assumed := "No: the base is the payments collected (`d151Admin`), not `d151AdminWithPenalties`."

/-- `d151Admin`, `admin_two_ways`, `admin_at_most_024_percent`; see
`admin_collected_vs_assessed_matters`. -/
def adminCapCollected : OpenQuestion where
  sections := [(.HS, "291.151")]
  question := "In § 291.151(d), is 'the total revenue generated from the mandatory payment' \
    (the base for the 4% administrative limit) the amount actually collected in the year, or \
    the amount assessed, which (d) itself says the payments are set to 'generate'?"
  assumed := "Collected: `d151Admin` uses `Year.collected`, not `d151AdminAssessed`."

theorem proportionRounding_settled : Settled proportionRounding := sorry
theorem adminCapBase_settled : Settled adminCapBase := sorry
theorem adminCapCollected_settled : Settled adminCapCollected := sorry

end CaseLaw

end TxLaw.Rules.HS.LocalProviderParticipationTemplate
