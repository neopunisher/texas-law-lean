import TxLaw.Rules.Core

/-!
# Special District Local Laws Code: dividing a district (a template in four chapters)

Four chapters carry nearly the same section on "DIVISION OF DISTRICT":

* § 3959.0110 (Sterrett Road Municipal Management District),
* § 7892.0307 (Grayson County Municipal Utility District No. 5),
* § 8304.107 (Waller County Municipal Utility District No. 9),
* § 7959A.0306 (Harris County Municipal Utility District No. 582).

Read from the official text as downloaded (current through 2025), with the
definitions of "commission" in §§ 7892.0101(2) and 7959A.0101(2) (the Texas
Commission on Environmental Quality, which §§ 3959.0110(f) and 8304.107(g)
name directly, so the filing office is the same in all four), and
Government Code § 311.014 (computing a period of days), which applies to this
code by § 1.002.

The three older chapters share one wording ("the general wording" below).
§ 7959A.0306 differs in substance in two places:

* the debt precondition: "has never issued any bonds" (§ 7959A.0306(e)(1))
  against "has no outstanding bonded debt" (the others' (a)(1)). A district
  that issued bonds and has paid them off may divide under the general wording
  and not under chapter 7959A (`repaid_bonds_split_the_chapters`);
* what a division produces: "one or more new districts", with "the
  continuation of the district" allowed (§ 7959A.0306(b)), against "two or more
  new districts" (the others' (a)), whose orders speak only of "each new
  district" and "the new districts". This file reads the general wording as
  not allowing the original district to continue, so a single new district
  carved out of a continuing district, or two new districts beside it, fit
  chapter 7959A's words and not the others' (`single_carve_out_split_the_chapters`,
  `continuation_split_the_chapters`). That is a reading of the general
  wording, recorded as a question for case law; without continuation the four
  chapters agree on shape (`shapes_agree_without_continuation`).

Modelled: the precondition on debt and taxes; who may start a division (the
board's own motion, or a petition by owners of a majority of assessed value);
the shape of the division; what the order must contain; and the deadline to
file the order with the commission and record it in each county, computed
under Government Code § 311.014.

Not modelled: the rule that no new district may contain land outside the area
described by Section 2 of the enacting Act (no geometry here); that each
chapter applies to the new districts; the elections new districts must hold
(confirmation and directors' elections, § 7892.0307(h), § 8304.107(h),
§ 7959A.0306(i)–(j); tax and bond elections, § 3959.0110(g), § 7892.0307(j),
§ 8304.107(j), § 7959A.0306(k)); reliance on earlier elections
(§ 7959A.0306(l)); reversion when a new district is not confirmed
(§ 7892.0307(h)); municipal consent; at what moment the debt and tax
precondition is tested (taken as one snapshot); how assessed value is fixed
(taken as given figures). The sections say nothing about what follows if the
order is filed or recorded late. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.SD.DivisionOfDistrictTemplate

/-! ## 1. Types -/

/-- The four chapters. The first three use the general wording. -/
inductive Chapter where
  | c3959 | c7892 | c8304 | c7959A
  deriving DecidableEq, Repr

/-- What the sections ask about the district being divided. -/
structure District where
  /-- Bonded debt of the district still outstanding, in cents. General wording (a)(1). -/
  outstandingBondedDebt : Cents := 0
  /-- The district has at some time issued bonds. § 7959A.0306(e)(1). -/
  everIssuedBonds : Bool := false
  /-- The district is "imposing ad valorem taxes". General wording (a)(2);
  § 7959A.0306(e)(2). -/
  imposingAdValoremTaxes : Bool := false
  /-- Assessed value of all real property in the district, in cents.
  General wording (d); § 7959A.0306(a). -/
  totalAssessedValue : Cents := 0
  /-- Assessed value of the real property owned by those who signed a petition,
  in cents (0 if there is no petition). General wording (d); § 7959A.0306(a). -/
  petitionersAssessedValue : Cents := 0
  /-- The board acts "on its own motion". General wording (d); § 7959A.0306(a). -/
  boardOwnMotion : Bool := false
  deriving DecidableEq, Repr

/-- What the division produces. -/
structure Shape where
  /-- How many new districts the order creates. General wording (a);
  § 7959A.0306(b). -/
  newDistricts : Nat := 0
  /-- The order provides for the continuation of the district. § 7959A.0306(b). -/
  continues : Bool := false
  deriving DecidableEq, Repr

/-- What the order dividing the district contains. § 3959.0110(e),
§ 7892.0307(f), § 8304.107(f), § 7959A.0306(c). -/
structure Order where
  /-- It names each new district. (e)(1) / (f)(1) / (c)(1) -/
  namesNewDistricts : Bool := false
  /-- It describes by metes and bounds the territory of each new district.
  (e)(2) / (f)(2) / (c)(2) -/
  describesNewDistricts : Bool := false
  /-- It describes by metes and bounds the territory of the continuing district.
  Only § 7959A.0306(c)(2) ("each of the districts") asks for this. -/
  describesContinuingDistrict : Bool := false
  /-- It appoints directors for each new district: "initial directors" in
  § 3959.0110(e)(3), "temporary directors" in the others. -/
  appointsDirectors : Bool := false
  /-- It provides for dividing assets and liabilities among the new districts.
  (e)(4) / (f)(4) / (c)(4) -/
  dividesAssetsAndLiabilities : Bool := false
  /-- That division of assets and liabilities also reaches the continuing
  district. Only § 7959A.0306(c)(4) ("between the districts") asks for this. -/
  allotsToContinuingDistrict : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- General wording (a)(1): "has no outstanding bonded debt". -/
def a1 (d : District) : Bool := d.outstandingBondedDebt == 0

/-- General wording (a)(2), and § 7959A.0306(e)(2), in the same words:
"is not imposing ad valorem taxes". -/
def a2 (d : District) : Bool := !d.imposingAdValoremTaxes

/-- § 7959A.0306(e)(1): "has never issued any bonds". -/
def e1_7959A (d : District) : Bool := !d.everIssuedBonds

/-- The precondition: general wording (a) ("may be divided … only if"), or
§ 7959A.0306(e) ("may be divided only if"). -/
def precondition : Chapter → District → Bool
  | .c7959A, d => e1_7959A d && a2 d
  | _, d => a1 d && a2 d

/-- "A majority of the assessed value": more than half. Tested as
`total < 2 * part` so there is no rounding. -/
def majority (part total : Nat) : Bool := total < 2 * part

/-- General wording (d), § 7959A.0306(a): the board may adopt an order "on its
own motion or on receipt of a petition signed by the owner or owners of a
majority of the assessed value of the real property in the district". -/
def motionOrPetition (d : District) : Bool :=
  d.boardOwnMotion || majority d.petitionersAssessedValue d.totalAssessedValue

/-- General wording (a): "divided into two or more new districts".
**A choice**, in two parts.
(1) The original district may not continue. The text never mentions
continuation, and the order provisions ((e) of § 3959.0110, (f) of the others)
speak only of "each new district" and of assets and liabilities "between or
among the new districts", so an order that kept the original district would
leave its territory undescribed and give it no share. Against this,
§ 7892.0307(h) has property "revert to the original district", which may imply
the original survives. So this test rejects `continues`.
(2) "Only if" in (a) literally makes the debt and tax test necessary for a
division into two or more new districts; read alone, it does not bar a division
of another shape, which (d) grants in general terms, and such a division would
then escape the precondition. This file instead reads "divided into two or more
new districts" as saying what a division under the section is, so `mayDivide`
treats the shape as a further necessary condition. -/
def a_shape (s : Shape) : Bool := 2 ≤ s.newDistricts && !s.continues

/-- § 7959A.0306(b): an order "may create one or more new districts and may
provide for the continuation of the district". Read with the plain meaning of
"dividing" (§ 7959A.0306(a), (e)) and "division of assets and liabilities
between the districts" ((c)(4)): at least two districts must result, so one new
district alone needs the original to continue. -/
def b_7959A (s : Shape) : Bool :=
  1 ≤ s.newDistricts && (s.continues || 2 ≤ s.newDistricts)

/-- The shape test for a chapter. -/
def shapeOk : Chapter → Shape → Bool
  | .c7959A, s => b_7959A s
  | _, s => a_shape s

/-- What the order must contain: § 3959.0110(e)(1)–(4), § 7892.0307(f)(1)–(4),
§ 8304.107(f)(1)–(4), § 7959A.0306(c)(1)–(4). Only chapter 7959A asks for a
description of "each of the districts" ((c)(2)) and a division of assets and
liabilities "between the districts" ((c)(4)); both phrases are read to reach a
continuing district, against "each new district" and "the new districts" in
the general wording. -/
def orderContents (c : Chapter) (s : Shape) (o : Order) : Bool :=
  o.namesNewDistricts && o.describesNewDistricts && o.appointsDirectors
    && o.dividesAssetsAndLiabilities
    && (if c == .c7959A && s.continues
        then o.describesContinuingDistrict && o.allotsToContinuingDistrict else true)

/-- The division may go ahead: the precondition, the board's authority to act,
and the shape. -/
def mayDivide (c : Chapter) (d : District) (s : Shape) : Bool :=
  precondition c d && motionOrPetition d && shapeOk c s

/-- GV § 311.014(b): a Saturday, Sunday or legal holiday. `hol` lists the legal
holidays. -/
def closed (hol : List Day) (day : Day) : Bool := isWeekend day || hol.contains day

/-- The 30 days counted under GV § 311.014(a) from the day of adoption: "the
first day is excluded and the last day is included". -/
def countedDays (adopted : Day) : List Day := (List.range' 1 30).map adopted.plus

/-- General wording (f) or (g), § 7959A.0306(g): "On or before the 30th day after
the date of adoption", extended under GV § 311.014(b) to "the next day that is
not a Saturday, Sunday, or legal holiday". The search looks 7 × (holidays + 1)
days ahead, which is always enough (`deadline_is_open`). -/
def deadline (hol : List Day) (adopted : Day) : Day :=
  (adopted.plus 30).rollPast (closed hol) (7 * (hol.length + 1))

/-- General wording (f) or (g), § 7959A.0306(g): the district "shall file the
order with the commission and record the order in the real property records of
each county in which the district is located", both by the deadline.
`recorded` has one entry for each county in which the district is located: the
day the order was recorded there, or `none` if it was not. A district lies in at
least one county, so an empty list is not compliance. -/
def onTime (hol : List Day) (adopted filed : Day) (recorded : List (Option Day)) : Bool :=
  filed ≤ deadline hol adopted && !recorded.isEmpty
    && recorded.all (·.any (· ≤ deadline hol adopted))

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.SD, "3959.0110"), (.SD, "7892.0307"), (.SD, "8304.107"), (.SD, "7959A.0306"),
   (.SD, "3959.0001"), (.SD, "7892.0101"), (.SD, "7959A.0101"), (.SD, "8304.001"),
   (.SD, "7892.0103"), (.SD, "8304.003"), (.SD, "7959A.0103"), (.SD, "1.002"),
   (.GV, "311.014"), (.GV, "311.002")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The debt precondition -/

/-- **The two wordings part ways on repaid bonds.** A district that issued
bonds, has paid them off, and imposes no ad valorem tax meets "has no
outstanding bonded debt" but not "has never issued any bonds". -/
theorem repaid_bonds_split_the_chapters :
    ∃ d : District, precondition .c7892 d = true ∧ precondition .c8304 d = true ∧
      precondition .c3959 d = true ∧ precondition .c7959A d = false :=
  ⟨{ everIssuedBonds := true, outstandingBondedDebt := 0 }, by decide⟩

/-- Chapter 7959A's precondition is the stricter one, on the assumption that a
district with outstanding bonded debt has issued bonds. The text does not state
that assumption (bonded debt might, for instance, be assumed rather than
issued); it is a hypothesis here. -/
theorem never_issued_is_stricter (c : Chapter) (d : District)
    (hInv : d.outstandingBondedDebt ≠ 0 → d.everIssuedBonds = true)
    (h : precondition .c7959A d = true) : precondition c d = true := by
  have h1 : d.everIssuedBonds = false := by
    simp [precondition, e1_7959A, a2] at h; exact h.1
  have h2 : d.imposingAdValoremTaxes = false := by
    simp [precondition, e1_7959A, a2] at h; exact h.2
  have h3 : d.outstandingBondedDebt = 0 := by
    rcases Nat.eq_zero_or_pos d.outstandingBondedDebt with h0 | hpos
    · exact h0
    · have := hInv (Nat.pos_iff_ne_zero.mp hpos)
      simp_all
  cases c <;> simp [precondition, a1, a2, e1_7959A, h1, h2, h3]

/-- Imposing an ad valorem tax bars division in every chapter, however large the
petition. -/
theorem taxing_district_cannot_divide (c : Chapter) (d : District) (s : Shape)
    (h : d.imposingAdValoremTaxes = true) : mayDivide c d s = false := by
  cases c <;> simp [mayDivide, precondition, a2, h]

/-- Under the general wording, any outstanding bonded debt, however small, bars
division, even with a petition from owners of all the assessed value. -/
theorem one_cent_of_debt_bars_division :
    ∃ d : District, d.petitionersAssessedValue = d.totalAssessedValue ∧
      motionOrPetition d = true ∧ mayDivide .c7892 d { newDistricts := 2 } = false :=
  ⟨{ outstandingBondedDebt := 1, everIssuedBonds := true, totalAssessedValue := 1_000_000_00,
     petitionersAssessedValue := 1_000_000_00 }, by decide⟩

/-! ### The majority of assessed value -/

/-- Petitioners and the owners who did not sign cannot both hold a majority. -/
theorem majority_exclusive (part total : Nat) (hle : part ≤ total)
    (h : majority part total = true) : majority (total - part) total = false := by
  unfold majority at h ⊢
  simp only [decide_eq_true_eq] at h
  simp only [decide_eq_false_iff_not, Nat.not_lt]
  omega

/-- Exactly half is not a majority, for either side: the board then cannot act
on a petition and must act, if at all, on its own motion. -/
theorem exactly_half_is_no_majority (half : Nat) :
    majority half (2 * half) = false := by
  simp [majority]

/-- More signers never lose a majority. -/
theorem majority_monotone (part more total : Nat) (h : majority part total = true) :
    majority (part + more) total = true := by
  unfold majority at h ⊢
  simp only [decide_eq_true_eq] at h ⊢
  omega

/-! ### The shape of the division -/

/-- **One new district carved out of a continuing district** fits § 7959A.0306(b)
and not "two or more new districts" in the other chapters, on the reading
recorded in `CaseLaw.continuationUnderGeneralWording`. -/
theorem single_carve_out_split_the_chapters :
    ∃ s : Shape, shapeOk .c7959A s = true ∧ shapeOk .c7892 s = false :=
  ⟨{ newDistricts := 1, continues := true }, by decide⟩

/-- **Two new districts beside a continuing district** also fit § 7959A.0306(b)
and not the general wording, on the same reading. -/
theorem continuation_split_the_chapters :
    ∃ s : Shape, shapeOk .c7959A s = true ∧ shapeOk .c3959 s = false ∧
      shapeOk .c7892 s = false ∧ shapeOk .c8304 s = false :=
  ⟨{ newDistricts := 2, continues := true }, by decide⟩

/-- When the original district does not continue, all four chapters accept the
same shapes: two or more new districts. -/
theorem shapes_agree_without_continuation (c c' : Chapter) (s : Shape)
    (h : s.continues = false) : shapeOk c s = shapeOk c' s := by
  have key : ∀ c, shapeOk c s = decide (2 ≤ s.newDistricts) := by
    intro c
    cases c <;> simp only [shapeOk, a_shape, b_7959A, h] <;>
      by_cases h2 : 2 ≤ s.newDistricts <;> simp [h2] <;> omega
  rw [key c, key c']

/-- Any division the general wording allows, chapter 7959A allows too. -/
theorem general_shape_fits_7959A (s : Shape) (h : a_shape s = true) :
    b_7959A s = true := by
  simp [a_shape, b_7959A] at *
  omega

/-- When the original district does not continue, the order must contain the
same things in all four chapters: the differences in wording ("each new
district" against "each of the districts") bite only on continuation. -/
theorem contents_agree_without_continuation (c c' : Chapter) (s : Shape) (o : Order)
    (h : s.continues = false) : orderContents c s o = orderContents c' s o := by
  cases c <;> cases c' <;> simp [orderContents, h]

/-- Under chapter 7959A, an order that keeps the original district must describe
it ((c)(2)) and give it a share of assets and liabilities ((c)(4)): an order that
would do for two new districts alone falls short, and so does one that
describes the continuing district but leaves it out of the division. -/
theorem continuing_district_must_be_described :
    ∃ o : Order, orderContents .c7959A { newDistricts := 1, continues := true } o = false ∧
      orderContents .c7959A { newDistricts := 2 } o = true ∧
      orderContents .c7959A { newDistricts := 1, continues := true }
        { o with describesContinuingDistrict := true } = false ∧
      orderContents .c7959A { newDistricts := 1, continues := true }
        { o with describesContinuingDistrict := true,
                 allotsToContinuingDistrict := true } = true :=
  ⟨{ namesNewDistricts := true, describesNewDistricts := true, appointsDirectors := true,
     dividesAssetsAndLiabilities := true }, by decide⟩

/-! ### The 30-day filing deadline -/

/-- GV § 311.014(a) and (b) meet in `deadline`: counting 30 days with "the first
day … excluded and the last day … included" never counts the day of adoption
and ends on the 30th day after it, and that last counted day is exactly where
`deadline` starts its search for a day that is not closed under (b). -/
theorem thirtieth_day_counted (hol : List Day) (adopted : Day) :
    (countedDays adopted).length = 30 ∧ adopted ∉ countedDays adopted ∧
      (countedDays adopted).getLast? = some (adopted.plus 30) ∧
      deadline hol adopted = ((countedDays adopted).getLast?.getD adopted).rollPast (closed hol)
        (7 * (hol.length + 1)) := by
  have hl : (countedDays adopted).getLast? = some (adopted.plus 30) := rfl
  refine ⟨by simp [countedDays], ?_, hl, ?_⟩
  · simp only [countedDays, List.mem_map, List.mem_range'_1]
    rintro ⟨k, hk, he⟩
    have := congrArg LawCore.Day.n he
    simp only [Day.plus] at this; omega
  · rw [hl]; rfl

/-- If some day in the search window is open, the search stops on an open day. -/
theorem rollPast_finds_open (closed : Day → Bool) : ∀ (fuel : Nat) (day x : Day),
    day ≤ x → x < day.plus fuel → closed x = false →
    closed (day.rollPast closed fuel) = false := by
  intro fuel
  induction fuel with
  | zero => intro day x h1 h2 _; exact absurd h2 (Nat.not_lt.mpr h1)
  | succ n ih =>
    intro day x h1 h2 h3
    simp only [Day.rollPast]
    split
    · rename_i hc
      rcases Nat.eq_or_lt_of_le h1 with hx | hx
      · rw [show day = x from congrArg LawCore.Day.mk hx] at hc; simp_all
      · refine ih (day.plus 1) x hx ?_ h3
        simp only [Day.lt_def, Day.plus] at *; omega
    · simp_all

/-- Any 7 × (n + 1) days in a row hold a day that is neither a weekend day nor
one of `n` or fewer holidays: each week holds a Monday, and each Monday that is
a holiday uses up one entry of the list. -/
theorem exists_open_day : ∀ (n : Nat) (H : List Day), H.length ≤ n →
    ∀ d : Day, ∃ x : Day, d ≤ x ∧ x < d.plus (7 * (n + 1)) ∧ closed H x = false := by
  have monday : ∀ d : Day, ∃ x : Day, d ≤ x ∧ x < d.plus 7 ∧ isWeekend x = false := by
    intro d
    refine ⟨d.plus ((7 - (d.n + 2) % 7) % 7), ?_, ?_, ?_⟩
    · simp only [Day.le_def, Day.plus]; omega
    · simp only [Day.lt_def, Day.plus]; omega
    · have : (d.n + (7 - (d.n + 2) % 7) % 7 + 2) % 7 = 0 := by omega
      simp [isWeekend, Day.weekday, Day.plus, this]
  intro n
  induction n with
  | zero =>
    intro H hH d
    have hH0 : H = [] := List.eq_nil_of_length_eq_zero (by omega)
    subst hH0
    obtain ⟨x, h1, h2, hm⟩ := monday d
    exact ⟨x, h1, h2, by simp [closed, hm]⟩
  | succ n ih =>
    intro H hH d
    obtain ⟨x0, h1, h2, hm⟩ := monday d
    by_cases hx : x0 ∈ H
    · have hlen : (H.erase x0).length ≤ n := by
        rw [List.length_erase_of_mem hx]; omega
      obtain ⟨y, hy1, hy2, hy3⟩ := ih (H.erase x0) hlen (d.plus 7)
      have hne : y ≠ x0 := fun h => by
        subst h; exact absurd h2 (Nat.not_lt.mpr hy1)
      simp only [Day.le_def, Day.lt_def, Day.plus] at *
      refine ⟨y, by omega, by omega, ?_⟩
      have hiff : y ∈ H.erase x0 ↔ y ∈ H := List.mem_erase_of_ne hne
      simp only [closed, Bool.or_eq_false_iff] at hy3 ⊢
      simp_all
    · refine ⟨x0, h1, ?_, by simp [closed, hm, hx]⟩
      simp only [Day.lt_def, Day.plus] at *; omega

/-- The deadline is never a Saturday, Sunday or legal holiday: the search in
`deadline` always looks far enough, whatever the holiday list. -/
theorem deadline_is_open (hol : List Day) (adopted : Day) :
    closed hol (deadline hol adopted) = false := by
  obtain ⟨x, h1, h2, h3⟩ := exists_open_day hol.length hol (Nat.le_refl _) (adopted.plus 30)
  exact rollPast_finds_open _ _ _ x h1 h2 h3

/-- The weekend-and-holiday rule only lengthens the period. -/
theorem deadline_never_early (hol : List Day) (adopted : Day) :
    adopted.plus 30 ≤ deadline hol adopted :=
  Day.le_rollPast _ _ _

/-- If the 30th day is an ordinary working day, it is the deadline. -/
theorem deadline_on_open_day (hol : List Day) (adopted : Day)
    (h : closed hol (adopted.plus 30) = false) : deadline hol adopted = adopted.plus 30 := by
  have hf : 7 * (hol.length + 1) = (7 * hol.length + 6) + 1 := by omega
  simp only [deadline, hf, Day.rollPast, h]
  rfl

/-- Every day the extension passes over is a Saturday, Sunday or legal holiday:
the extension is no longer than § 311.014(b) allows. -/
theorem extension_only_over_closed_days (hol : List Day) (adopted x : Day)
    (h1 : adopted.plus 30 ≤ x) (h2 : x < deadline hol adopted) : closed hol x = true :=
  Day.rollPast_skips_closed _ _ _ _ h1 h2

/-! ### Worked cases -/

-- Adopted on Monday, 5 January 2026: the 30th day is Wednesday, 4 February.
example : deadline [] (date 2026 1 5) = date 2026 2 4 := by decide
-- Adopted on Thursday, 8 January: the 30th day, 7 February, is a Saturday; the deadline
-- moves to Monday, 9 February.
example : deadline [] (date 2026 1 8) = date 2026 2 9 := by decide
-- The same with that Monday a legal holiday: Tuesday, 10 February.
example : deadline [date 2026 2 9] (date 2026 1 8) = date 2026 2 10 := by decide
-- Filed with the commission on time but recorded late in one of two counties.
example : onTime [] (date 2026 1 5) (date 2026 2 4)
    [some (date 2026 2 3), some (date 2026 2 5)] = false := by decide
example : onTime [] (date 2026 1 5) (date 2026 2 4)
    [some (date 2026 2 3), some (date 2026 2 4)] = true := by decide
-- Filed on time but never recorded, in any county or in one of two.
example : onTime [] (date 2026 1 5) (date 2026 1 6) [] = false := by decide
example : onTime [] (date 2026 1 5) (date 2026 1 6) [none] = false := by decide
example : onTime [] (date 2026 1 5) (date 2026 1 6) [some (date 2026 1 6), none] = false := by
  decide
-- Owners of 51% of $10,000,000 of assessed value petition a debt-free MUD that
-- does not tax; the board may divide it into two new districts.
def petitionedMud : District :=
  { totalAssessedValue := 10_000_000_00, petitionersAssessedValue := 5_100_000_00 }

example : mayDivide .c8304 petitionedMud { newDistricts := 2 } = true := by
  unfold petitionedMud
  simp [mayDivide, precondition, a1, a2, motionOrPetition, majority, shapeOk, a_shape]

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `a_shape`, `mayDivide`, `single_carve_out_split_the_chapters`,
`continuation_split_the_chapters`, `shapes_agree_without_continuation`. -/
def continuationUnderGeneralWording : OpenQuestion where
  sections := [(.SD, "3959.0110"), (.SD, "7892.0307"), (.SD, "8304.107")]
  question := "Under the general wording, \"divided into two or more new districts\" \
    (§ 3959.0110(a), § 7892.0307(a), § 8304.107(a)), may the original district continue \
    beside the new ones (so that a single new district could be carved out of it)? \
    The orders ((e)/(f)) speak only of new districts, but § 7892.0307(h) has property revert \
    to \"the original district\". And does \"only if\" in (a) make \"two or more new \
    districts\" a condition of every division under (d), or does a division of another \
    shape fall outside (a) and so escape the debt and tax precondition?"
  assumed := "The original district may not continue, and every division must produce two \
    or more new districts and meet the precondition (`a_shape`, `mayDivide`): a carve-out \
    from a continuing district is not allowed under the general wording."

theorem continuationUnderGeneralWording_settled : Settled continuationUnderGeneralWording := sorry

end CaseLaw

end TxLaw.Rules.SD.DivisionOfDistrictTemplate
