import TxLaw.Rules.Core

/-!
# Water Code §§ 11.146, 11.172, 11.173: losing a surface water right by inaction or nonuse

Two ways a right to state water can be lost, written from the official text as
downloaded (current through 2025):

* **§ 11.146** (Subchapter D): a permittee who does not begin construction in the
  time set under § 11.145 forfeits the permit; one who begins but does not work
  "diligently and continuously" is subject to cancellation. Both are subject to
  30 days' notice and a hearing, (f) protects a holder who began on time and kept
  at it with reasonable diligence, and (g) takes reservoirs designed for more than
  50,000 acre-feet out of the section.
* **§§ 11.172–11.173** (Subchapter E): a permit, certified filing or certificate
  of adjudication is subject to cancellation "to the extent of the 10 years
  nonuse", unless one of the exemptions of § 11.173(b) applies. To say what is
  actually cancelled, the file also reads § 11.177(a) (the commission's two
  findings), § 11.184 (municipal certified filings) and § 11.175(a) (45 days'
  notice); § 11.002(4) for "beneficial use"; § 11.145 for the construction
  deadline; § 11.171 for the kinds of right.

Use is recorded as acre-feet put to beneficial use in each year, most recent year
first; the "10-year period immediately preceding the cancellation proceedings" is
the first ten entries. Days are whole day numbers.

What the text leaves open, stated rather than settled quietly:
* § 11.173(a) read word for word reaches a right that has not existed for ten
  years; § 11.172 and the closing words of (a) speak of "10 years nonuse"
  (`young_right_readings_differ`).
* § 11.146(b) and (f) can both be met by one set of facts
  (`b_and_f_both_met`). Whether (f), which bars "forfeiture", limits (b), which
  speaks of "cancellation", is not settled by the words; the two readings give
  different answers (`b_f_readings_differ`). The file chooses that (f) governs,
  and under that choice (b)'s "continuously" has no effect
  (`continuous_irrelevant`).
* The exemptions of § 11.173(b)(2)–(4) are read as exempting the whole right,
  though the lead-in also allows "a portion" (a choice in `S173.wholeExempt`).
* § 11.177(a)(2) is met by a lack of reasonable diligence "or" by nonuse that is
  "otherwise unjustified". The file reads either as enough, so a justification
  does not answer a lack of diligence (a choice in `s177a2`).

Not modelled: what is a beneficial use or a "significant portion" (taken as found
facts); § 11.145's two-year cap and extension fees (the deadline is taken as
given); § 11.146(d)'s order and recording; § 11.174 (initiation on the
commission's records); § 11.175(b) publication; § 11.176 hearing and waiver;
§ 11.177(b)'s factors (the two parts of the (a)(2) finding are taken as
given); § 11.183
(retaining a reservoir impoundment); § 11.186 (five-year bar on new proceedings);
term permits under § 11.1381 beyond (e). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.WA.WaterRightNonuseCancellation

/-! ## 1. Types -/

/-- The three kinds of right Subchapter E reaches. § 11.172; defined in § 11.171(2)–(4). -/
inductive Kind where
  | permit | certifiedFiling | certificateOfAdjudication
  deriving DecidableEq, Repr

/-- What Subchapter E asks about one right, as of the start of cancellation
proceedings. Amounts are acre-feet a year. -/
structure Right where
  /-- § 11.172: permit, certified filing, or certificate of adjudication. -/
  kind : Kind := .permit
  /-- § 11.173(a): "the water authorized to be appropriated", acre-feet a year. -/
  authorized : Nat
  /-- § 11.173(a): acre-feet "put to beneficial use" (which by § 11.002(4)
  includes conserved water) in each year the right has been held, most recent
  year first. A list shorter than ten means the right is younger than ten years. -/
  useByYear : List Nat := []
  /-- § 11.173(b)(1): acre-feet covered by the owner's participation in the
  Conservation Reserve Program "or a similar governmental program". -/
  conservationReserve : Nat := 0
  /-- § 11.173(b)(2): "a significant portion" of the water has been used in
  accordance with a specific recommendation of an approved regional water plan. -/
  regionalPlanUse : Bool := false
  /-- § 11.173(b)(3)(A): obtained to meet demonstrated long-term public water
  supply or electric generation needs, as evidenced by the holder's water
  management plan. -/
  longTermNeedsPlan : Bool := false
  /-- § 11.173(b)(3)(B): consistent with the state water plan's projections. -/
  consistentWithStatePlan : Bool := false
  /-- § 11.173(b)(4): obtained as the result of a reservoir funded in whole or in
  part by the holder as part of its long-term water planning. -/
  holderFundedReservoir : Bool := false
  /-- § 11.173(b)(5)(A): acre-feet of nonuse resulting from conservation measures
  under the holder's plan, as evidenced by implementation reports. -/
  conservationNonuse : Nat := 0
  /-- § 11.173(b)(5)(B): acre-feet of nonuse resulting from a suspension,
  adjustment or other restriction ordered by the executive director. -/
  orderNonuse : Nat := 0
  /-- § 11.173(b)(5)(C): acre-feet of nonuse resulting from inability to
  appropriate the water due to drought conditions. -/
  droughtNonuse : Nat := 0
  /-- § 11.177(a)(2): the holder has used "reasonable diligence in applying the
  water or the unused portion of the water to an authorized beneficial use". -/
  reasonableDiligence : Bool := false
  /-- § 11.177(a)(2): the holder is not "otherwise unjustified in the nonuse". -/
  justifiedNonuse : Bool := false
  /-- § 11.184: held by "a city, town, village, or municipal water district". -/
  municipalHolder : Bool := false
  /-- § 11.184: the filing authorizes use of water for municipal purposes. -/
  authorizesMunicipal : Bool := false
  /-- § 11.184: acre-feet put to use for municipal purposes in each year, most
  recent first. -/
  municipalUseByYear : List Nat := []
  deriving DecidableEq, Repr

/-- What § 11.146 asks about a permit. Days are whole day numbers. -/
structure Permit where
  /-- § 11.146(a), (f): the last day construction may begin, under the time
  fixed by the commission under § 11.145 and any extension. -/
  beginBy : Nat
  /-- § 11.146(a), (b), (f): the day construction began, if it has. -/
  began : Option Nat := none
  /-- § 11.146(a): the day the question is asked, when construction has not begun. -/
  asOf : Nat := 0
  /-- § 11.146(b) "diligently"; (f) "with all reasonable diligence". **A choice:**
  one fact for both words, since nothing in the section distinguishes them. -/
  diligent : Bool := true
  /-- § 11.146(b): worked "continuously" to the completion of the work. -/
  continuous : Bool := true
  /-- § 11.146(g): if the permit is for construction of a reservoir, the storage
  it is designed for, in acre-feet. -/
  reservoirAcreFeet : Option Nat := none
  deriving DecidableEq, Repr

/-- The largest entry of a list, 0 if empty. -/
def peak : List Nat → Nat
  | [] => 0
  | x :: xs => max x (peak xs)

/-! ## 2. The text, clause by clause -/

namespace S146

/-- (a): "If a permittee fails to begin construction within the time specified
in Section 11.145 ... he forfeits all rights to the permit". Late if begun after
the deadline, or not begun and the deadline has passed. **A choice:** a start
on the last day itself is "within the time" (`deadline_day_is_in_time`). -/
def a (p : Permit) : Bool :=
  match p.began with
  | some d => p.beginBy < d
  | none => p.beginBy < p.asOf

/-- (b): "After beginning construction if the appropriator fails to work
diligently and continuously to the completion of the work, the appropriation is
subject to cancellation in whole or part". -/
def b (p : Permit) : Bool := p.began.isSome && !(p.diligent && p.continuous)

/-- (c): the commission "should give ... 30 days notice and provide him with an
opportunity to be heard". **A choice:** "should" is treated as mandatory, and
the notice is read as at least 30 days between notice and hearing. -/
def c (noticeDay hearingDay : Nat) : Bool := noticeDay + 30 ≤ hearingDay

/-- (e): water under a permit "is not subject to a new appropriation until the
permit has been cancelled in whole or part", "except as provided by Section
11.1381" (term permits). `true` means the permit's water is open to a new
appropriation: the permit has been cancelled in whole or part, or the new
permit is a § 11.1381 term permit. -/
def e (cancelled termPermit : Bool) : Bool := cancelled || termPermit

/-- (f): no forfeiture if the holder "has begun ... the work ... within the time
provided" and "has prosecuted or continues to prosecute it with all reasonable
diligence toward completion". -/
def f (p : Permit) : Bool :=
  (match p.began with
   | some d => d ≤ p.beginBy
   | none => false) && p.diligent

/-- (g): "This section does not apply to a permit for construction of a
reservoir designed for the storage of more than 50,000 acre-feet of water." -/
def g (p : Permit) : Bool :=
  match p.reservoirAcreFeet with
  | some af => 50_000 < af
  | none => false

/-- The permit is open to forfeiture or cancellation under § 11.146.
**A choice:** where (b) and (f) are both met (`b_and_f_both_met`), (f) governs,
because (f) is written as a rule on how every provision of the code is to be
construed ("none of the provisions of this code may be construed ...").

The text does not settle this. (f) bars construing the code to authorize "the
forfeiture of any rights"; (a) says the permittee "forfeits", but (b) says the
appropriation is "subject to cancellation". (c)'s "declared forfeited under this
section" supports reading (b)'s cancellation as a forfeiture, which is what
lets (f) reach (b). The other reading, that (f) limits only (a)-type
forfeiture so a (b) cancellation stands, is `subjectAlt`; the two differ
(`b_f_readings_differ`). Under the chosen reading (b)'s word "continuously" has
no effect: a timely diligent start is protected by (f), a late start is caught
by (a), and a non-diligent start is caught by (b) however continuous
(`continuous_irrelevant`). The canon against surplusage favours `subjectAlt`. -/
def subject (p : Permit) : Bool := !g p && (a p || (b p && !f p))

/-- The other reading of (b) and (f): (f) limits only forfeiture under (a), and
a (b) cancellation stands. Kept to state `b_f_readings_differ`. -/
def subjectAlt (p : Permit) : Bool := !g p && (a p || b p)

/-- What the commission may do after notice and hearing: (a)–(c) together. -/
def mayForfeit (p : Permit) (noticeDay hearingDay : Nat) : Bool :=
  subject p && c noticeDay hearingDay

end S146

namespace S173

/-- "the 10-year period immediately preceding the cancellation proceedings". -/
def window (r : Right) : List Nat := r.useByYear.take 10

/-- Whether the right has existed for the whole ten years. -/
def fullWindow (r : Right) : Bool := 10 ≤ r.useByYear.length

/-- The part of the authorized water that "has not been put to beneficial use at
any time during the 10-year period". **A choice:** with yearly records, the
part used "at any time" is the largest amount used in any one year of the
window; the rest was never used. -/
def nonuse (r : Right) : Nat := r.authorized - peak (window r)

/-- (a), word for word: subject to cancellation "to the extent of the 10 years
nonuse", whatever the right's age. -/
def aLiteral (r : Right) : Nat := nonuse r

/-- (a): the extent subject to cancellation. **A choice:** only a right held for
the whole ten years, since § 11.172 speaks of "10 years nonuse" and (a) ends
"to the extent of the 10 years nonuse" (`young_right_readings_differ`). -/
def a (r : Right) : Nat := if fullWindow r then nonuse r else 0

/-- (b)(1): exempt "to the extent of the owner's participation in the
Conservation Reserve Program ... or a similar governmental program". -/
def b1 (r : Right) : Nat := r.conservationReserve

/-- (b)(2): exempt "if a significant portion of the water ... has been used in
accordance with a specific recommendation ... in the regional water plan". -/
def b2 (r : Right) : Bool := r.regionalPlanUse

/-- (b)(3): exempt if obtained for long-term public supply or electric
generation needs under a water management plan "and" consistent with the state
water plan. -/
def b3 (r : Right) : Bool := r.longTermNeedsPlan && r.consistentWithStatePlan

/-- (b)(4): exempt if obtained "as the result of the construction of a reservoir
funded, in whole or in part, by the holder". -/
def b4 (r : Right) : Bool := r.holderFundedReservoir

/-- (b)(5): exempt "to the extent the nonuse resulted from" (A) conservation
measures, (B) an executive director's order, or (C) drought. -/
def b5 (r : Right) : Nat := r.conservationNonuse + r.orderNonuse + r.droughtNonuse

/-- (b)(2)–(4) ("if ...") exempt the whole right. **A choice:** (b)'s lead-in
reads "A permit ... or a portion of a permit ... is exempt", which leaves open
whether, say, (b)(2) exempts only the portion used under the regional-plan
recommendation. The whole right is chosen because a portion-only reading would
make (b)(2) pointless: the used portion cannot be cancelled under (a) anyway
(`regional_plan_exempts_unused_part`). -/
def wholeExempt (r : Right) : Bool := b2 r || b3 r || b4 r

/-- (b)(1) and (b)(5) exempt a part ("to the extent ..."): any acre-foot
covered by any of these clauses is exempt, so the exempt part is the union of
the covered portions. **Input convention:** each field must count only
acre-feet of nonuse not counted in another field, so that the sum equals the
union the text exempts. -/
def partialExempt (r : Right) : Nat := b1 r + b5 r

/-- (a) with (b): the extent subject to cancellation. -/
def cancellable (r : Right) : Nat := if wholeExempt r then 0 else a r - partialExempt r

end S173

/-- § 11.177(a)(2): "the holder has not used reasonable diligence in applying
the water or the unused portion of the water to an authorized beneficial use or
is otherwise unjustified in the nonuse". **A choice:** either part is enough, so
a holder defeats the finding only with both diligence and a justification. The
word "otherwise" could instead make a lack of diligence one kind of unjustified
nonuse, which a justification would then answer
(`CaseLaw.justificationWithoutDiligence`). Both parts, including the § 11.177(b)
factors that inform them, are taken as given facts. -/
def s177a2 (r : Right) : Bool := !r.reasonableDiligence || !r.justifiedNonuse

/-- § 11.177(a): the commission "shall cancel ... to the extent that it finds"
(1) nonuse during the 10-year period and (2) `s177a2`. **A choice:** the
exemptions of § 11.173(b) carry into § 11.177, which does not repeat them, since
§ 11.173(a) makes a right subject to cancellation "as provided by this
subchapter" and (b) exempts it "from cancellation under Subsection (a)". -/
def s177a (r : Right) : Nat := if s177a2 r then S173.cancellable r else 0

/-- § 11.184: "no portion of a certified filing held by a city, town, village,
or municipal water district, authorizing the use of water for municipal
purposes, shall be cancelled if water has been put to use ... for municipal
purposes at any time during the 10-year period". -/
def s184 (r : Right) : Bool :=
  r.kind == .certifiedFiling && r.municipalHolder && r.authorizesMunicipal
    && (r.municipalUseByYear.take 10).any (0 < ·)

/-- What is cancelled: § 11.184 "regardless of other provisions", then § 11.177. -/
def cancelled (r : Right) : Nat := if s184 r then 0 else s177a r

/-- § 11.175(a): notice "at least 45 days before the date of the hearing". -/
def s175a (noticeDay hearingDay : Nat) : Bool := noticeDay + 45 ≤ hearingDay

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.WA, "11.146"), (.WA, "11.172"), (.WA, "11.173"), (.WA, "11.002"), (.WA, "11.145"),
   (.WA, "11.1381"), (.WA, "11.171"), (.WA, "11.174"), (.WA, "11.175"), (.WA, "11.176"),
   (.WA, "11.177"), (.WA, "11.183"), (.WA, "11.184"), (.WA, "11.185"), (.WA, "11.186")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

theorem le_peak : ∀ {l : List Nat} {x : Nat}, x ∈ l → x ≤ peak l
  | y :: ys, x, h => by
    simp only [peak]
    cases h with
    | head => exact Nat.le_max_left _ _
    | tail _ h' => exact Nat.le_trans (le_peak h') (Nat.le_max_right _ _)

/-! ### Subchapter E -/

/-- **Any use within the window shields that much.** If `x` acre-feet were used
in any one year of the ten, no more than `authorized - x` can be cancelled. -/
theorem use_in_window_limits (r : Right) (x : Nat) (hx : x ∈ S173.window r) :
    cancelled r ≤ r.authorized - x := by
  have := le_peak hx
  simp only [cancelled, s177a, S173.cancellable, S173.a, S173.nonuse]
  repeat' split
  all_goals omega

/-- Using the full authorized amount in any one year of the ten blocks
cancellation altogether. -/
theorem full_use_once_blocks (r : Right) (x : Nat) (hx : x ∈ S173.window r)
    (h : r.authorized ≤ x) : cancelled r = 0 := by
  have := use_in_window_limits r x hx
  omega

/-- Use outside the window does not count: full use eleven years ago, none
since, leaves the whole right subject to cancellation. -/
theorem old_use_does_not_count :
    cancelled { authorized := 1_000, useByYear := [0,0,0,0,0,0,0,0,0,0,1_000] } = 1_000 := by
  decide

/-- **Nothing beyond the literal reach of (a) is ever cancelled.** The young-right
choice in `S173.a`, the (b) exemptions, § 11.177(a)(2) and § 11.184 can each
only take away from what § 11.173(a) word for word makes subject to
cancellation. -/
theorem cancelled_le_aLiteral (r : Right) : cancelled r ≤ S173.aLiteral r := by
  simp only [cancelled, s177a, S173.cancellable, S173.a, S173.aLiteral]
  repeat' split
  all_goals omega

/-- More acre-feet under the "to the extent" exemptions, with the use record and
the whole-right exemptions unchanged, never increases what is cancellable. -/
theorem more_partial_less_cancellable (r r' : Right) (ha : S173.a r' = S173.a r)
    (hw : S173.wholeExempt r' = S173.wholeExempt r)
    (hp : S173.partialExempt r ≤ S173.partialExempt r') :
    S173.cancellable r' ≤ S173.cancellable r := by
  simp only [S173.cancellable, ha, hw]
  split <;> omega

/-- **Exemptions only shrink what can be cancelled**, field by field: raising
any of the (b)(1) Conservation Reserve, (b)(5)(A) conservation, (b)(5)(B) order
or (b)(5)(C) drought amounts never increases what is cancellable. -/
theorem exemptions_monotone (r : Right) (c n o d : Nat)
    (hc : r.conservationReserve ≤ c) (hn : r.conservationNonuse ≤ n)
    (ho : r.orderNonuse ≤ o) (hd : r.droughtNonuse ≤ d) :
    S173.cancellable { r with conservationReserve := c, conservationNonuse := n,
                              orderNonuse := o, droughtNonuse := d }
      ≤ S173.cancellable r :=
  more_partial_less_cancellable _ _ rfl rfl
    (by simp only [S173.partialExempt, S173.b1, S173.b5]; omega)

/-- Any of (b)(2), (b)(3) or (b)(4) leaves nothing to cancel, whatever the use
record (under the whole-right choice in `S173.wholeExempt`). -/
theorem whole_exemption_cancels_nothing (r : Right) (h : S173.wholeExempt r = true) :
    cancelled r = 0 := by
  simp [cancelled, s177a, S173.cancellable, h]

/-- A whole exemption is broader than the use that earns it. A right of 1,000
acre-feet with 300 used under a regional plan recommendation: under (b)(2) none
is cancelled; without (b)(2) the 700 never used is. This rests on the
whole-right choice in `S173.wholeExempt`; on a portion-only reading of (b)'s
"or a portion of a permit", (b)(2) would exempt only the 300 used, which (a)
already leaves alone. -/
theorem regional_plan_exempts_unused_part :
    cancelled { authorized := 1_000, useByYear := List.replicate 10 300,
                regionalPlanUse := true } = 0 ∧
    cancelled { authorized := 1_000, useByYear := List.replicate 10 300 } = 700 := by
  decide

/-- (b)(3) needs both of its parts: a long-term needs plan inconsistent with the
state water plan does not exempt. -/
theorem b3_needs_both :
    cancelled { authorized := 500, useByYear := List.replicate 10 0,
                longTermNeedsPlan := true } = 500 := by
  decide

/-- **§ 11.173(a)'s "at any time during the 10-year period" and its own closing
words (with § 11.172) part ways on a young right.** A right held five years and
never used is not used "at any time during the 10-year period" (literal (a):
1,000 acre-feet subject to cancellation), but it has not had "10 years nonuse"
(`S173.a`: none). -/
theorem young_right_readings_differ :
    ∃ r : Right, S173.aLiteral r = 1_000 ∧ S173.a r = 0 :=
  ⟨{ authorized := 1_000, useByYear := List.replicate 5 0 }, by decide⟩

/-- § 11.184 is stronger than § 11.173 for a city's certified filing: one
acre-foot of municipal use in the window protects the whole filing, where
§ 11.173 alone would leave 999 acre-feet subject to cancellation. -/
theorem municipal_use_protects_whole_filing :
    let r : Right :=
      { kind := .certifiedFiling, authorized := 1_000,
        useByYear := List.replicate 10 1, municipalHolder := true,
        authorizesMunicipal := true, municipalUseByYear := List.replicate 10 1 }
    S173.cancellable r = 999 ∧ cancelled r = 0 := by
  decide

/-- § 11.184 reaches only certified filings: the same facts under a permit
leave 999 acre-feet to cancel. -/
theorem municipal_rule_is_for_certified_filings :
    cancelled { kind := .permit, authorized := 1_000, useByYear := List.replicate 10 1,
                municipalHolder := true, authorizesMunicipal := true,
                municipalUseByYear := List.replicate 10 1 } = 999 := by
  decide

/-- § 11.177(a)(2): a holder who used reasonable diligence and is justified in
the nonuse loses nothing, whatever the use record. -/
theorem diligent_justified_cancels_nothing (r : Right)
    (hd : r.reasonableDiligence = true) (hj : r.justifiedNonuse = true) :
    cancelled r = 0 := by
  simp [cancelled, s177a, s177a2, hd, hj]

/-- Neither part alone is enough: with ten years of no use and no § 11.173(b)
exemption, diligence without a justification, or a justification without
diligence, still leaves the whole right to be cancelled. -/
theorem diligence_and_justification_both_needed :
    cancelled { authorized := 1_000, useByYear := List.replicate 10 0,
                reasonableDiligence := true, justifiedNonuse := true } = 0 ∧
    cancelled { authorized := 1_000, useByYear := List.replicate 10 0,
                reasonableDiligence := true } = 1_000 ∧
    cancelled { authorized := 1_000, useByYear := List.replicate 10 0,
                justifiedNonuse := true } = 1_000 := by
  decide

/-- A worked case of the "to the extent" exemptions, under the input convention
of `S173.partialExempt` (the 200 and the 500 are different acre-feet): 600
acre-feet of nonuse, 200 covered by the Conservation Reserve Program and 300
by drought, leaves 100; the Conservation Reserve alone leaves 400. -/
theorem partial_exemptions_worked :
    cancelled { authorized := 1_000, useByYear := List.replicate 10 400,
                conservationReserve := 200, droughtNonuse := 300 } = 100 ∧
    cancelled { authorized := 1_000, useByYear := List.replicate 10 400,
                conservationReserve := 200 } = 400 := by
  decide

/-! ### Section 11.146 -/

/-- (a) and (f) never meet: (a) is a late start, (f) needs a timely one. -/
theorem a_f_disjoint (p : Permit) : (S146.a p && S146.f p) = false := by
  unfold S146.a S146.f
  cases h : p.began <;> simp
  omega

/-- A timely, diligent start is never open to forfeiture under § 11.146,
continuous or not. -/
theorem f_protects (p : Permit) (h : S146.f p = true) : S146.subject p = false := by
  have := a_f_disjoint p
  simp_all [S146.subject]

/-- **(b) and (f) can both be met.** Construction begun on time and pursued
with reasonable diligence, but with a pause, fails (b)'s "diligently and
continuously" and meets (f)'s "all reasonable diligence". -/
theorem b_and_f_both_met :
    ∃ p : Permit, S146.b p = true ∧ S146.f p = true :=
  ⟨{ beginBy := 700, began := some 600, continuous := false }, by decide⟩

/-- **The two readings of (b) and (f) give different answers** on the same
facts: if (f) reaches (b)'s cancellation the permit is safe; if (f) limits only
forfeiture under (a), it is subject to cancellation. -/
theorem b_f_readings_differ :
    ∃ p : Permit, S146.subject p = false ∧ S146.subjectAlt p = true :=
  ⟨{ beginBy := 700, began := some 600, continuous := false }, by decide⟩

/-- Under the chosen reading (`S146.subject`), (b)'s "continuously" never
changes the result. -/
theorem continuous_irrelevant (p : Permit) (c : Bool) :
    S146.subject { p with continuous := c } = S146.subject p := by
  simp only [S146.subject, S146.a, S146.b, S146.f, S146.g]
  cases p.began <;> cases p.diligent <;> cases c <;> cases p.continuous <;>
    simp [← decide_not, Nat.not_le]

/-- Under the other reading (`S146.subjectAlt`), it does: a timely, diligent
start with a pause is subject to cancellation; without the pause it is not. -/
theorem continuous_matters_on_alt :
    S146.subjectAlt { beginBy := 700, began := some 600, continuous := false } = true ∧
    S146.subjectAlt { beginBy := 700, began := some 600, continuous := true } = false := by
  decide

/-- (g): a reservoir designed for more than 50,000 acre-feet is outside
§ 11.146, even if construction never began. -/
theorem big_reservoir_outside_146 (p : Permit) (af : Nat) (h : p.reservoirAcreFeet = some af)
    (hb : 50_000 < af) (n h' : Nat) : S146.mayForfeit p n h' = false := by
  simp [S146.mayForfeit, S146.subject, S146.g, h, hb]

/-- "More than 50,000": a reservoir of exactly 50,000 acre-feet stays inside
§ 11.146, and a permit whose deadline has passed unbuilt is open to forfeiture. -/
theorem exactly_50000_inside :
    S146.subject { beginBy := 730, asOf := 731, reservoirAcreFeet := some 50_000 } = true ∧
    S146.subject { beginBy := 730, asOf := 731, reservoirAcreFeet := some 50_001 } = false := by
  decide

/-- The deadline day itself is "within the time": beginning on day 730 of a
730-day deadline is not a late start; day 731 is. -/
theorem deadline_day_is_in_time :
    S146.a { beginBy := 730, began := some 730 } = false ∧
    S146.a { beginBy := 730, began := some 731 } = true := by
  decide

/-- Notice given for a Subchapter E hearing under § 11.175(a) (45 days) also
meets § 11.146(c)'s 30 days, so whether (c) reaches Subchapter E ("forfeited
under this section or any other sections") does not change the result. -/
theorem notice_175_meets_146c (n h : Nat) (hn : s175a n h = true) : S146.c n h = true := by
  simp only [s175a, S146.c, decide_eq_true_eq] at *
  omega

/-- The converse fails: 30 days satisfies § 11.146(c) but not § 11.175(a). -/
theorem notice_146c_short_of_175 : S146.c 0 30 = true ∧ s175a 0 30 = false := by decide

namespace CaseLaw

/-- `S146.a`, `deadline_day_is_in_time`. -/
def startOnDeadlineDay : OpenQuestion where
  sections := [(.WA, "11.146"), (.WA, "11.145")]
  question := "Under § 11.146(a), is construction begun on the last day of the time \
    specified in § 11.145 begun \"within the time\"?"
  assumed := "Yes: only a start after the last day is late (`S146.a`, `S146.f`)."

/-- `Permit.diligent`, `S146.b`, `S146.f`. -/
def diligenceStandards : OpenQuestion where
  sections := [(.WA, "11.146")]
  question := "Do § 11.146(b) \"work diligently\" and § 11.146(f) \"prosecuted ... with all \
    reasonable diligence\" set the same standard of diligence?"
  assumed := "Yes: one fact, `Permit.diligent`, serves both (`S146.b`, `S146.f`)."

/-- `S146.c`, `S146.mayForfeit`, `notice_175_meets_146c`. -/
def noticeShould : OpenQuestion where
  sections := [(.WA, "11.146")]
  question := "Is § 11.146(c)'s \"should give ... 30 days notice\" a requirement for a valid \
    forfeiture, and does it mean at least 30 days between notice and hearing?"
  assumed := "Yes to both: `S146.c` requires notice at least 30 days before the hearing, \
    and `S146.mayForfeit` requires `S146.c`."

/-- `S146.subject`, `b_f_readings_differ`, `continuous_irrelevant`. -/
def fLimitsCancellationUnderB : OpenQuestion where
  sections := [(.WA, "11.146")]
  question := "Does § 11.146(f)'s bar on construing the code to authorize \"the forfeiture of \
    any rights\" protect a permittee who began in time and prosecutes with reasonable \
    diligence from cancellation under § 11.146(b) for failing to work continuously?"
  assumed := "Yes: (b) cancellation is a forfeiture, so (f) governs where both apply \
    (`S146.subject`), not `S146.subjectAlt`."

/-- `S173.nonuse`, `S173.a`, `S173.cancellable`. -/
def nonuseMeasure : OpenQuestion where
  sections := [(.WA, "11.173")]
  question := "Under § 11.173(a), is the part of the water \"not ... put to beneficial use at \
    any time during the 10-year period\" the authorized amount less the most used in any \
    one year of the period?"
  assumed := "Yes: `S173.nonuse` is the authorized amount less the peak yearly use in the window."

/-- `S173.a`, `young_right_readings_differ`. -/
def youngRight : OpenQuestion where
  sections := [(.WA, "11.172"), (.WA, "11.173")]
  question := "Can a right held for less than ten years before the proceedings be cancelled \
    under § 11.173(a) for nonuse since it was granted, or does \"10 years nonuse\" \
    (§ 11.172, § 11.173(a)) require a full ten years?"
  assumed := "A full ten years is required (`S173.a`), not `S173.aLiteral`."

/-- `S173.wholeExempt`, `regional_plan_exempts_unused_part`. -/
def wholeRightExemptions : OpenQuestion where
  sections := [(.WA, "11.173")]
  question := "Do § 11.173(b)(2), (b)(3) and (b)(4) exempt the whole permit, certified filing \
    or certificate, or only a portion of it (for (b)(2), the portion used under the \
    regional-plan recommendation)?"
  assumed := "The whole right (`S173.wholeExempt`)."

/-- `s177a`, `cancelled`. -/
def exemptionsReach177 : OpenQuestion where
  sections := [(.WA, "11.173"), (.WA, "11.177")]
  question := "Do the § 11.173(b) exemptions limit the commission's duty under § 11.177(a) to \
    \"cancel ... to the extent that it finds\" the matters listed in § 11.177(a)(1) and (2)?"
  assumed := "Yes: `s177a` cancels only `S173.cancellable`, which applies § 11.173(b)."

/-- `s177a2`, `diligence_and_justification_both_needed`. -/
def justificationWithoutDiligence : OpenQuestion where
  sections := [(.WA, "11.177")]
  question := "Under § 11.177(a)(2), must the commission cancel for nonuse when the holder \
    \"has not used reasonable diligence\" but the nonuse is justified, given the words \
    \"or is otherwise unjustified in the nonuse\"?"
  assumed := "Yes: either part meets the finding (`s177a2`), so only a holder who was both \
    diligent and justified is safe."

def startOnDeadlineDay_statute : StatuteAnswer startOnDeadlineDay where
  citation := "Tex. Gov't Code § 311.014(a)"
  code := .GV
  sect := "311.014"
  words := "In computing a period of days, the first day is excluded and the last day is included."
  holding := "Yes. The last day of a period is included in it (Gov't Code § 311.014(a), applied by Water \
    Code § 1.002(a)), so construction begun on the last day of the time the commission fixes \
    under § 11.145 is begun within that time, and only a later start is late."
  changed := false

theorem diligenceStandards_settled : Settled diligenceStandards := sorry
theorem noticeShould_settled : Settled noticeShould := sorry
theorem fLimitsCancellationUnderB_settled : Settled fLimitsCancellationUnderB := sorry
theorem nonuseMeasure_settled : Settled nonuseMeasure := sorry

def youngRight_statute : StatuteAnswer youngRight where
  citation := "Tex. Water Code § 11.172; see § 11.173(a)"
  code := .WA
  sect := "11.172"
  words := "is subject to cancellation in whole or part for 10 years nonuse as provided by this \
    subchapter."
  holding := "A full ten years is required. Section 11.172 subjects a right to cancellation \"for 10 \
    years nonuse\", and § 11.173(a) limits cancellation to \"the extent of the 10 years \
    nonuse\". A right that has not existed for ten years cannot have had ten years of nonuse, \
    although the opening condition of § 11.173(a), read alone, would be met by a younger one."
  changed := false

theorem wholeRightExemptions_settled : Settled wholeRightExemptions := sorry

def exemptionsReach177_statute : StatuteAnswer exemptionsReach177 where
  citation := "Tex. Water Code § 11.173(b)"
  code := .WA
  sect := "11.173"
  words := "A permit, certified filing, or certificate of adjudication or a portion of a permit, \
    certified filing, or certificate of adjudication is exempt from cancellation under \
    Subsection (a):"
  holding := "Yes. Section 11.177 carries out, after hearing, the cancellation for nonuse that § \
    11.173(a) allows \"as provided by this subchapter\", and § 11.173(b) exempts the right, or \
    the portion, \"from cancellation under Subsection (a)\". The mention of \
    conservation-program participation as a factor in § 11.177(b)(2) does not withdraw the \
    exemption."
  changed := false

theorem justificationWithoutDiligence_settled : Settled justificationWithoutDiligence := sorry

end CaseLaw

end TxLaw.Rules.WA.WaterRightNonuseCancellation
