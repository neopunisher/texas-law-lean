import TxLaw.Rules.Core

/-!
# Utilities Code §§ 15.023 and 15.028: PUC administrative and civil penalty caps

Written from the official text as downloaded (current through 2025). Sections
read: §§ 15.023 and 15.028, and the sections they lean on: § 11.003(2) and (14)
("affiliate", "person"), § 11.004 ("public utility"), § 15.024 (procedure),
§ 15.032 (penalties cumulative), § 15.035 ("person" for administrative
penalties), §§ 35.0021 and 38.075 (weather emergency preparedness),
§ 39.157 (market power), § 39.360 (foreign-owned companies), § 39.151
(independent organizations), § 55.171 ("provider") and § 55.178 (pay
telephones); Utilities Code § 1.002 and Gov't Code § 311.014 (computation of
time).

Modelled:
* who may be assessed an administrative penalty (§ 15.023(a), with § 11.003(14)
  and § 15.035);
* the caps of § 15.023(b), (b-1) and (b-2), the classification limit of (d),
  and the "each day is a separate violation" rule, giving the largest
  administrative penalty for a violation lasting `n` days;
* disgorgement of excess revenue: mandatory for § 39.157, discretionary for
  other wholesale-market violations (§ 15.023(e), (g));
* the review deadline of a voluntary mitigation plan (§ 15.023(f));
* the civil penalty of § 15.028: who is subject, the $1,000–$5,000 range, and
  the per-day rule of (c); the 14-day cure of § 55.178(c), with § 55.171;
* Gov't Code § 311.014(b), which carries the last day of a period past a weekend
  or legal holiday, for that cure and for the review deadline of (f) (which days
  are holidays is a fact a case supplies);
* § 15.032: the two kinds of penalty are cumulative.

Four places where the text can be read two ways are stated as theorems with a
witness rather than settled quietly: whether (b-2)'s $1 million counts per day
(`b2_days_two_answers`); whether (b-1) reaches violations of *rules* adopted
under §§ 35.0021 and 38.075 (`b1_weather_two_answers`); whether "knowingly" in
§ 15.028(a) governs all three kinds of conduct (`knowingly_two_answers`); and
whether § 55.178(c) is its own ground of civil liability, without knowledge
(`pay_phone_two_answers`). § 15.028(c) does not name pay telephone providers
(`c_silent_on_pay_phones`). Choices needed to compute are marked "**A choice:**".

Not modelled: the classification system itself and the factors of (c)(1)–(6)
(the class is taken as given); what the commission's rules require; whether a
violation occurred; the approval of a mitigation plan, what follows a review,
and the weight of adherence to it ((f), all but the review deadline); the
procedure of § 15.024, including the remedy bar of § 15.024(c) and its
exceptions; the suit by the attorney general (§ 15.028(d)); § 15.029; who is a
public utility, affiliate or provider (taken as given).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.UT.UtilityPenaltyCaps

/-! ## 1. Types -/

/-- The kinds of entity § 15.023(a) and § 15.035 distinguish. -/
inductive Entity where
  /-- An individual, partnership, mutual or cooperative association, or
  corporation: named in § 11.003(14). -/
  | listed
  /-- Excluded by § 11.003(14); included by § 15.035(3). -/
  | electricCooperative
  /-- § 15.035(2). -/
  | municipallyOwnedUtility
  /-- An electric utility as defined by § 31.002. § 15.035(1). -/
  | electricUtility
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- What was violated, as far as the caps of § 15.023 care. -/
inductive Kind where
  /-- Anything not named in (b-1) or (b-2): (b) governs. -/
  | general
  /-- "a voluntary mitigation plan entered into under Subsection (f)". (b-1) -/
  | mitigationPlan
  /-- Weather emergency preparedness, § 35.0021. (b-1) -/
  | weather35_0021
  /-- Weather emergency preparedness, § 38.075. (b-1) -/
  | weather38_075
  /-- § 39.360, where a business entity "fails to submit all required
  information to or knowingly submits false information to" an independent
  organization certified under § 39.151. (b-2) -/
  | info39_360
  deriving DecidableEq, Repr

/-- Two readings of (b-1)'s "a violation of ... a provision of Section 35.0021
or 38.075". -/
inductive WeatherReading where
  /-- Only a violation of the section's own words. -/
  | provisionOnly
  /-- Also a violation of a rule the commission adopted under the section. -/
  | includesRules
  deriving DecidableEq, Repr

/-- Two readings of how a continuing violation is counted where the text has no
"each day ... is a separate violation" sentence of its own. -/
inductive DayReading where
  /-- Each day is a separate violation. -/
  | perDay
  /-- A continuing violation is one violation. -/
  | once
  deriving DecidableEq, Repr

/-- One violation considered for an administrative penalty. -/
structure Violation where
  /-- What the violator is. § 15.023(a) "a person", § 11.003(14), § 15.035 -/
  entity : Entity := .listed
  /-- "regulated under this title". § 15.023(a) -/
  regulated : Bool := true
  /-- Which cap provision it falls under. § 15.023(b), (b-1), (b-2) -/
  kind : Kind := .general
  /-- For the weather kinds: the thing violated is a commission rule adopted
  under § 35.0021 or § 38.075, not a provision of the section itself. (b-1) -/
  ofRuleOnly : Bool := false
  /-- The commission's classification puts it in "the highest class of
  violations". § 15.023(d) -/
  highestClass : Bool := false
  /-- Days on which the violation "continues or occurs". § 15.023(b), (b-1) -/
  days : Nat := 1
  deriving DecidableEq, Repr

/-- The violations § 15.023(e) tells apart. -/
inductive MarketViolation where
  /-- "a violation of Section 39.157". (e), first sentence -/
  | s39_157
  /-- "any other violation of the statutes, rules, or protocols relating to
  wholesale electric markets". (e), second sentence -/
  | otherWholesale
  /-- A violation of neither kind. -/
  | notWholesale
  deriving DecidableEq, Repr

/-- Facts for disgorgement. § 15.023(e), (g) -/
structure Market where
  /-- (e) -/
  violation : MarketViolation := .notWholesale
  /-- Revenue actually received, in cents. (g) -/
  revenue : Nat := 0
  /-- Revenue "that would have occurred absent a violation", in cents. (g) -/
  revenueAbsentViolation : Nat := 0
  deriving DecidableEq, Repr

/-- Who § 15.028(a) names, and everyone else. -/
inductive CivilActor where
  | publicUtility
  /-- "customer-owned pay telephone service provider under Section 55.178" -/
  | payPhoneProvider
  /-- § 11.003(2) -/
  | affiliate
  | other
  deriving DecidableEq, Repr

/-- Two readings of "knowingly" in § 15.028(a). -/
inductive KnowinglyReading where
  /-- "knowingly" modifies only "violates this title". -/
  | firstVerbOnly
  /-- "knowingly" modifies all three kinds of conduct. -/
  | wholeSeries
  deriving DecidableEq, Repr

/-- Two readings of § 55.178(c): "A provider that violates this section ... is
subject to a civil penalty as provided by Section 15.028 unless" it cures. -/
inductive PayPhoneReading where
  /-- (c) only adds the 14-day cure; liability still comes from § 15.028(a),
  "knowingly" and all. -/
  | cureOnly
  /-- (c) is also its own ground of liability, with no knowledge element;
  "as provided by Section 15.028" brings in only the amounts. -/
  | ownGround
  deriving DecidableEq, Repr

/-- Conduct considered for a civil penalty. § 15.028 -/
structure Civil where
  /-- (a) -/
  actor : CivilActor := .publicUtility
  /-- "violates this title". (a) -/
  violatesTitle : Bool := false
  /-- The violation (or other conduct) was knowing. (a) -/
  knowing : Bool := false
  /-- "fails to perform a duty imposed on it". (a) -/
  failsDuty : Bool := false
  /-- "fails or refuses to obey an order, rule, direction, or requirement of the
  commission or a decree or judgment of a court". (a) -/
  failsToObey : Bool := false
  /-- The actor is a "provider": "an entity that provides pay telephone service".
  § 55.171. Only a provider is bound by § 55.178(a), (b), and only "the provider"
  gets the cure of (c). -/
  provider : Bool := false
  /-- The conduct is a violation of § 55.178 or a rule or order under it. § 55.178(c) -/
  under55_178 : Bool := false
  /-- "the date the provider receives written notice of the violation";
  `none` if it has received none. § 55.178(c) -/
  noticeReceived : Option Day := none
  /-- The day "the provider takes corrective action to comply with this section
  or the rule or order"; `none` if it has not. § 55.178(c). The record has no
  "as of" day, so where notice has come, `none` is read as nothing done by the
  last day for it. -/
  corrected : Option Day := none
  /-- Legal holidays near the last day to cure. Gov't Code § 311.014(b) -/
  holidays : List Day := []
  /-- Days the conduct continues. § 15.028(c) -/
  days : Nat := 1
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

Money in cents: `25_000_00` is $25,000. -/

/-- § 11.003(14): "'Person' includes an individual, a partnership ..., a mutual
or cooperative association, and a corporation, but does not include an electric
cooperative." `none` where the non-exhaustive list neither names nor excludes. -/
def person11_003 : Entity → Option Bool
  | .listed => some true
  | .electricCooperative => some false
  | _ => none

/-- § 15.035: for administrative penalties "'person' includes" an electric
utility, a municipally owned utility, and an electric cooperative. -/
def s15_035 : Entity → Bool
  | .electricUtility | .municipallyOwnedUtility | .electricCooperative => true
  | _ => false

/-- A "person" for § 15.023. **A choice:** § 15.035 is read to prevail over the
exclusion in § 11.003(14) for electric cooperatives (the specific, later
provision for "the purposes of imposing an administrative penalty"), and an
entity that neither section names is treated as not shown to be a person. -/
def isPerson (e : Entity) : Bool := s15_035 e || person11_003 e == some true

/-- § 15.023(a): "may impose an administrative penalty against a person
regulated under this title who violates this title or a rule or order". The
violation itself is taken as given. -/
def a (v : Violation) : Bool := isPerson v.entity && v.regulated

/-- § 15.023(b): "an amount not to exceed $25,000". -/
def b : Cents := 25_000_00

/-- § 15.023(b-1): "a violation of a voluntary mitigation plan ... or of a
provision of Section 35.0021 or 38.075" — up to $1,000,000. Under
`.provisionOnly` a weather violation counts only if it is of the section itself. -/
def b1 (r : WeatherReading) (v : Violation) : Bool :=
  match v.kind with
  | .mitigationPlan => true
  | .weather35_0021 | .weather38_075 =>
    match r with
    | .includesRules => true
    | .provisionOnly => !v.ofRuleOnly
  | _ => false

/-- § 15.023(b-2): a § 39.360 information failure — "not to exceed $1 million
for each violation". -/
def b2 (v : Violation) : Bool := v.kind == .info39_360

/-- The cap per violation: $1,000,000 under (b-1) or (b-2), "Notwithstanding
Subsection (b)"; otherwise $25,000 under (b). -/
def cap (r : WeatherReading) (v : Violation) : Cents :=
  if b2 v || b1 r v then 1_000_000_00 else b

/-- § 15.023(d): "a penalty in an amount that exceeds $5,000 may be assessed
only if the violation is included in the highest class". (b-1) and (b-2) are
"notwithstanding Subsection (b)" only, so (d) binds them too. **A choice:** the
$5,000 is per violation, each day being a separate violation where the text so
provides. -/
def d (v : Violation) (amount : Cents) : Cents :=
  if v.highestClass then amount else min amount 5_000_00

/-- The largest penalty for one violation. -/
def perViolationMax (r : WeatherReading) (v : Violation) : Cents := d v (cap r v)

/-- How many violations `v.days` days make. (b) and (b-1) each say "Each day a
violation continues or occurs is a separate violation"; (b-2) does not repeat
the sentence, so for (b-2) the count depends on the `DayReading`. -/
def violations (dr : DayReading) (v : Violation) : Nat :=
  if b2 v then
    match dr with
    | .perDay => v.days
    | .once => min v.days 1
  else v.days

/-- The largest administrative penalty for `v` over `v.days` days. -/
def maxAdmin (r : WeatherReading) (dr : DayReading) (v : Violation) : Cents :=
  if a v then violations dr v * perViolationMax r v else 0

/-- **A choice:** the default readings. (b-1) is read to reach rule violations
(§§ 35.0021(g) and 38.075(d) penalize violating "a rule adopted under this
section", and those sections impose the generators' and utilities' duties
"by rule"); (b-2) is read per day, the larger reading. So `exposure` is an upper
bound over every `WeatherReading` and `DayReading` (`exposure_upper_bound`). It
is not one over the choice that (d) binds (b-1) and (b-2)
(`CaseLaw.dLimitScope`), or the choice in `isPerson`. -/
def exposure (v : Violation) : Cents := maxAdmin .includesRules .perDay v

/-- §§ 35.0021(g), 38.075(d): the commission "shall impose an administrative
penalty" on an entity that violates a rule adopted under the section "and does
not remedy that violation within a reasonable period of time". -/
def mustImpose (v : Violation) (remediedInReasonableTime : Bool) : Bool :=
  (v.kind == .weather35_0021 || v.kind == .weather38_075) && v.ofRuleOnly
    && !remediedInReasonableTime

/-- What (e) allows by way of disgorgement. -/
inductive Disgorgement where
  | required | permitted | notUnderE
  deriving DecidableEq, Repr

/-- § 15.023(e): for § 39.157 the commission "shall ... order disgorgement";
for "any other violation" relating to wholesale electric markets it "may".
**A choice:** the duty is read to attach whenever a § 39.157 violation is
found; § 15.024(f) lets the commission "impose a penalty or disgorgement order",
so it is not read as conditional on a penalty also being assessed. -/
def e (m : Market) : Disgorgement :=
  match m.violation with
  | .s39_157 => .required
  | .otherWholesale => .permitted
  | .notWholesale => .notUnderE

/-- § 15.023(g): "revenue in excess of revenue that would have occurred absent
a violation". Zero if there is none. -/
def g (m : Market) : Cents := m.revenue - m.revenueAbsentViolation

/-- The least disgorgement the commission must order: "all excess revenue" when
required, otherwise nothing. -/
def minDisgorgement (m : Market) : Cents :=
  match e m with
  | .required => g m
  | _ => 0

/-- § 15.023(f): the plan "must be reviewed at least once every two years and
not later than the 90th day after the implementation date of a wholesale market
design change". The last day for the next review, given the last one: the same
date two years on (`plusYears`), or the 90th day after the change if that comes
first, each carried past a weekend or a `holiday` (Gov't Code § 311.014(b),
applied by Util. Code § 1.002). **A choice:** the two years are a "period" whose
last day § 311.014(b) extends, as the 90 days are; see
`CaseLaw.reviewDueOnAWeekend`. **A choice:** a design change implemented on or
before the last review is taken as answered by that review. -/
def fReviewDue (lastReview : Day) (change : Option Day)
    (holiday : Holidays := noHolidays) : Day :=
  let closed := fun d => isWeekend d || holiday d
  let twoYears := (plusYears lastReview 2).rollPast closed
  match change with
  | some c => if lastReview < c then twoYears.earlier ((c.plus 90).rollPast closed) else twoYears
  | none => twoYears

/-- § 55.178(c): the provider took corrective action "not later than the 14th
day after the date the provider receives written notice of the violation". The
day of notice is not counted, so the 14th day is `notice.plus 14` (Gov't Code
§ 311.014(a)); if that is a weekend or a legal holiday, the period runs to the
next day that is neither (§ 311.014(b), applied by Util. Code § 1.002). Action
taken before any notice has come is not later than that day either. -/
def curedWithin14 (c : Civil) : Bool :=
  match c.corrected, c.noticeReceived with
  | some x, some n =>
    x ≤ (n.plus 14).rollPast fun d => isWeekend d || c.holidays.contains d
  | some _, none => true
  | none, _ => false

/-- § 55.178(c): the 14 days run from "the date the provider receives written
notice". A provider that has had none and has not yet corrected can still do so
in time. **A choice:** until then no penalty is due; see
`CaseLaw.noNoticeNoPenalty`. -/
def cureOpen (c : Civil) : Bool := c.noticeReceived.isNone && c.corrected.isNone

/-- § 55.178(c): "unless the provider takes corrective action ... not later
than the 14th day after the date the provider receives written notice". True
when that "unless" bars a penalty now: the provider cured in time, or the time
to cure has not begun. Only a § 55.171 provider's violation of § 55.178 can be
cured this way. -/
def cured55 (c : Civil) : Bool := c.provider && c.under55_178 && (curedWithin14 c || cureOpen c)

/-- § 15.028(a): a public utility, pay telephone provider or affiliate "is
subject to a civil penalty if [it] knowingly violates this title, fails to
perform a duty imposed on it, or fails or refuses to obey" an order, rule, etc.,
less what the "unless" of § 55.178(c) bars (`cured55`). -/
def a28 (k : KnowinglyReading) (c : Civil) : Bool :=
  c.actor != .other
    && (match k with
        | .firstVerbOnly => (c.knowing && c.violatesTitle) || c.failsDuty || c.failsToObey
        | .wholeSeries => c.knowing && (c.violatesTitle || c.failsDuty || c.failsToObey))
    && !cured55 c

/-- § 55.178(c) as a ground of liability: "A provider that violates this section
... is subject to a civil penalty ... unless" it cures. Whether "as provided by
Section 15.028" imports § 15.028(a)'s "knowingly" is not settled here but left
open as `PayPhoneReading` (`pay_phone_two_answers`); under `.cureOnly` this adds
nothing to `a28`. -/
def c55 (p : PayPhoneReading) (c : Civil) : Bool :=
  match p with
  | .cureOnly => false
  | .ownGround => c.provider && c.under55_178 && !cured55 c

/-- Subject to a civil penalty under § 15.028(a) or § 55.178(c). -/
def subject (p : PayPhoneReading) (k : KnowinglyReading) (c : Civil) : Bool :=
  a28 k c || c55 p c

/-- § 15.028(b): "not less than $1,000 and not more than $5,000 for each violation". -/
def b28 (amount : Cents) : Bool := 1_000_00 ≤ amount && amount ≤ 5_000_00

/-- § 15.028(c): "A public utility or affiliate commits a separate violation
each day it continues to violate Subsection (a)." -/
def c28 (c : Civil) : Bool := c.actor == .publicUtility || c.actor == .affiliate

/-- Number of civil violations over `c.days` days. (c) names only public
utilities and affiliates; for a pay telephone provider the count depends on the
`DayReading`. -/
def civilViolations (dr : DayReading) (c : Civil) : Nat :=
  if c28 c then c.days
  else match dr with
    | .perDay => c.days
    | .once => min c.days 1

/-- The largest civil penalty. -/
def civilMax (p : PayPhoneReading) (k : KnowinglyReading) (dr : DayReading)
    (c : Civil) : Cents :=
  if subject p k c then civilViolations dr c * 5_000_00 else 0

/-- § 15.032(a): "A penalty that accrues under this title is cumulative of any
other penalty." The largest combined exposure on this file's choices. **A
choice:** at each point kept as a reading type it takes the larger reading
(`exposure`'s two; "knowingly" modifying only "violates"; § 55.178(c) as its
own ground; each day of a pay telephone provider's conduct counted), so it is
an upper bound over those types (`combinedMax_upper_bound`). It is not a bound
over the other open points, where it can take the narrower answer: (d) is read
to bind the (b-1) and (b-2) caps (`CaseLaw.dLimitScope`); an entity neither
§ 11.003(14) nor § 15.035 names is not a person; and no civil penalty is due on
a § 55.178 violation before written notice (`CaseLaw.noNoticeNoPenalty`). -/
def combinedMax (v : Violation) (c : Civil) : Cents :=
  exposure v + civilMax .ownGround .firstVerbOnly .perDay c

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.UT, "15.023"), (.UT, "15.028"), (.UT, "15.024"), (.UT, "15.032"), (.UT, "15.035"),
   (.UT, "11.003"), (.UT, "11.004"), (.UT, "35.0021"), (.UT, "38.075"), (.UT, "39.157"),
   (.UT, "39.360"), (.UT, "39.151"), (.UT, "55.171"), (.UT, "55.178"), (.UT, "31.002"),
   (.UT, "1.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Administrative penalties -/

/-- `isPerson` agrees with § 11.003(14) wherever that definition speaks, except
for the electric cooperative, which § 15.035(3) brings back. -/
theorem isPerson_agrees_11_003 (e : Entity) (x : Bool) (h : person11_003 e = some x)
    (hne : e ≠ .electricCooperative) : isPerson e = x := by
  cases e <;> simp_all [person11_003, isPerson, s15_035]

-- The electric cooperative: excluded by § 11.003(14), a person under § 15.035.
example : person11_003 .electricCooperative = some false ∧
    isPerson .electricCooperative = true := by decide

/-- (b-1) and (b-2) only ever raise the cap: it is never below $25,000. -/
theorem cap_at_least_b (r : WeatherReading) (v : Violation) : b ≤ cap r v := by
  unfold cap; split <;> simp [b]

/-- **The class rule caps every penalty outside the highest class at $5,000 a
violation**, including violations under (b-1) and (b-2); and the $5,000 is the
binding limit there, since every cap is at least $25,000. -/
theorem not_top_class_is_5000 (r : WeatherReading) (v : Violation)
    (h : v.highestClass = false) : perViolationMax r v = 5_000_00 := by
  have := cap_at_least_b r v
  simp only [perViolationMax, d, h, b] at *
  simp only [Bool.false_eq_true, ite_false]
  exact Nat.min_eq_right (Nat.le_trans (by decide) this)

theorem violations_le (dr : DayReading) (v : Violation) :
    violations dr v ≤ violations .perDay v := by
  unfold violations; split <;> cases dr <;> simp <;> omega

/-- Over any number of days, outside the highest class, the exposure is at most
$5,000 a day. -/
theorem not_top_class_exposure (r : WeatherReading) (dr : DayReading) (v : Violation)
    (h : v.highestClass = false) : maxAdmin r dr v ≤ v.days * 5_000_00 := by
  have hp := not_top_class_is_5000 r v h
  have hv : violations dr v ≤ v.days := by
    have := violations_le dr v; unfold violations at this ⊢; split at this <;> simp_all
  unfold maxAdmin; split
  · rw [hp]; exact Nat.mul_le_mul_right _ hv
  · exact Nat.zero_le _

/-- **Exposure is monotone in days**, under every reading. -/
theorem exposure_monotone_days (r : WeatherReading) (dr : DayReading) (v : Violation)
    (m n : Nat) (h : m ≤ n) :
    maxAdmin r dr { v with days := m } ≤ maxAdmin r dr { v with days := n } := by
  have hv : violations dr { v with days := m } ≤ violations dr { v with days := n } := by
    unfold violations
    have hb : b2 { v with days := m } = b2 { v with days := n } := rfl
    rw [hb]; split
    · cases dr <;> simp <;> omega
    · exact h
  have ha : a { v with days := m } = a { v with days := n } := rfl
  have hp : perViolationMax r { v with days := m } = perViolationMax r { v with days := n } := rfl
  unfold maxAdmin; rw [ha, hp]
  split
  · exact Nat.mul_le_mul_right _ hv
  · exact Nat.le_refl _

/-- **(b-2) gives two answers for a continuing failure.** (b) and (b-1) each
say "Each day a violation continues or occurs is a separate violation"; (b-2),
also "Notwithstanding Subsection (b)", does not. A top-class failure to submit
required information that continues for 10 days is exposed to $10 million if
each day counts, $1 million if it is one violation. -/
theorem b2_days_two_answers :
    ∃ v : Violation,
      maxAdmin .includesRules .perDay v = 10_000_000_00 ∧
      maxAdmin .includesRules .once v = 1_000_000_00 :=
  ⟨{ kind := .info39_360, highestClass := true, days := 10 }, rfl, rfl⟩

/-- **(b-1) gives two answers for a weather rule violation.** A generator that
violates a weatherization rule adopted under § 35.0021 and does not remedy it,
so that § 35.0021(g) says the commission "shall impose" a penalty, faces a
$1,000,000 cap if a rule violation is "a violation of ... a provision of
Section 35.0021", and the $25,000 cap of (b) if it is not. -/
theorem b1_weather_two_answers :
    ∃ v : Violation, mustImpose v false = true ∧
      perViolationMax .includesRules v = 1_000_000_00 ∧
      perViolationMax .provisionOnly v = 25_000_00 :=
  ⟨{ kind := .weather35_0021, ofRuleOnly := true, highestClass := true }, rfl, rfl, rfl⟩

/-- The narrow reading of (b-1) is contained in the broad one. -/
theorem b1_provision_within_rules (v : Violation) (h : b1 .provisionOnly v = true) :
    b1 .includesRules v = true := by
  revert h; unfold b1; cases v.kind <;> simp

/-- **`exposure` is an upper bound** on the administrative penalty under every
`WeatherReading` of (b-1) and `DayReading` of (b-2). -/
theorem exposure_upper_bound (r : WeatherReading) (dr : DayReading) (v : Violation) :
    maxAdmin r dr v ≤ exposure v := by
  have hc : cap r v ≤ cap .includesRules v := by
    cases r
    · have := b1_provision_within_rules v
      unfold cap
      cases h2 : b2 v <;> cases h1 : b1 .provisionOnly v <;>
        cases h3 : b1 .includesRules v <;> simp_all [b]
    · exact Nat.le_refl _
  have hp : perViolationMax r v ≤ perViolationMax .includesRules v := by
    unfold perViolationMax d
    cases v.highestClass <;> simp only [Bool.false_eq_true, ite_false, ite_true]
    · exact Nat.le_min.mpr ⟨Nat.le_trans (Nat.min_le_left _ _) hc, Nat.min_le_right _ _⟩
    · exact hc
  unfold exposure maxAdmin
  cases a v
  · exact Nat.le_refl _
  · exact Nat.mul_le_mul (violations_le dr v) hp

/-! ### Disgorgement -/

/-- **Disgorgement is not limited by the penalty caps.** One day of a § 39.157
violation outside the highest class: the penalty is at most $5,000, but the
commission must also order disgorgement of all excess revenue, here $2 million.
The penalty facts `v` and the market facts `m` are separate records; that they
describe one violation is a hypothesis of the example, not enforced. -/
theorem disgorgement_beyond_cap :
    ∃ (v : Violation) (m : Market),
      exposure v ≤ 5_000_00 ∧ minDisgorgement m = 2_000_000_00 :=
  ⟨{}, { violation := .s39_157, revenue := 3_000_000_00,
         revenueAbsentViolation := 1_000_000_00 }, by decide, rfl⟩

/-- For a wholesale-market violation other than § 39.157 nothing must be
disgorged, however large the excess revenue: (e) says only "may". -/
theorem other_wholesale_discretionary (m : Market) (h : m.violation ≠ .s39_157) :
    minDisgorgement m = 0 := by
  unfold minDisgorgement e
  cases hv : m.violation <;> simp_all

/-! ### Voluntary mitigation plans -/

/-- A design change can only bring the review date forward, never past the last
day of the two years as § 311.014(b) extends it. -/
theorem review_never_later_than_two_years (l : Day) (ch : Option Day) (h : Holidays) :
    fReviewDue l ch h ≤ (plusYears l 2).rollPast fun d => isWeekend d || h d := by
  unfold fReviewDue; simp only; split
  · split
    · simp only [Day.le_def, Day.earlier_n]; omega
    · exact Nat.le_refl _
  · exact Nat.le_refl _

/-- **The deadline computed two ways agrees.** A review on day `r` is timely by
`fReviewDue` exactly when it meets both limits of (f) separately: within two
years, and within 90 days of a design change implemented after the last review,
each limit extended past a weekend or holiday. -/
theorem review_timely_iff (l r : Day) (ch : Option Day) (h : Holidays) :
    r ≤ fReviewDue l ch h ↔
      (r ≤ ((plusYears l 2).rollPast fun d => isWeekend d || h d) ∧
        ∀ c, ch = some c → l < c → r ≤ (c.plus 90).rollPast fun d => isWeekend d || h d) := by
  unfold fReviewDue
  cases ch with
  | none => simp
  | some c =>
    simp only [Option.some.injEq]
    split
    · next hl =>
      constructor
      · intro hr
        simp only [Day.le_def, Day.earlier_n] at hr
        refine ⟨?_, fun c' hc _ => ?_⟩
        · simp only [Day.le_def]; omega
        · cases hc; simp only [Day.le_def]; omega
      · intro ⟨h1, h2⟩
        have h3 := h2 c rfl hl
        simp only [Day.le_def, Day.earlier_n] at *; omega
    · next hl =>
      constructor
      · intro hr; refine ⟨hr, fun c' hc hl' => ?_⟩; cases hc; exact absurd hl' hl
      · intro ⟨h1, _⟩; exact h1

/-! ### Civil penalties -/

/-- **"Knowingly" gives two answers.** A public utility that unknowingly fails
to obey a commission order is subject to a civil penalty if "knowingly" modifies
only "violates this title", and is not if it modifies the whole series. -/
theorem knowingly_two_answers :
    ∃ c : Civil, a28 .firstVerbOnly c = true ∧ a28 .wholeSeries c = false :=
  ⟨{ failsToObey := true }, by decide⟩

/-- **§ 55.178(c) gives two answers.** A pay telephone provider unknowingly
leaves a phone that cannot receive calls without the notice of § 55.178(b), gets
written notice of the violation and does not cure within 14 days. If
"knowingly" governs the whole series and § 55.178(c) only adds a cure, it is
not subject to a civil penalty; if § 55.178(c) is its own ground ("is subject
to a civil penalty ... unless"), it is. (Under `.firstVerbOnly` the failure is a failure to "perform a duty imposed
on it", and both readings agree.) -/
theorem pay_phone_two_answers :
    ∃ c : Civil, c.actor = .payPhoneProvider ∧ c.knowing = false ∧
      subject .cureOnly .wholeSeries c = false ∧ subject .ownGround .wholeSeries c = true :=
  ⟨{ actor := .payPhoneProvider, failsDuty := true, provider := true, under55_178 := true,
     noticeReceived := some (date 2025 3 3) }, by decide⟩

/-- § 55.178(c): a provider's pay telephone violation cured within 14 days of
notice carries no civil penalty, however knowing, under every reading. -/
theorem cured_pay_phone_no_penalty (p : PayPhoneReading) (k : KnowinglyReading)
    (dr : DayReading) (c : Civil) (h0 : c.provider = true) (h1 : c.under55_178 = true)
    (h2 : curedWithin14 c = true) : civilMax p k dr c = 0 := by
  cases p <;> simp [civilMax, subject, a28, c55, cured55, h0, h1, h2]

/-- § 55.178(c), on the choice in `cureOpen`: before any written notice, and with
no corrective action yet, a provider's pay telephone violation carries no civil
penalty, under every reading. -/
theorem no_notice_no_penalty (p : PayPhoneReading) (k : KnowinglyReading)
    (dr : DayReading) (c : Civil) (h0 : c.provider = true) (h1 : c.under55_178 = true)
    (h2 : c.noticeReceived = none) (h3 : c.corrected = none) : civilMax p k dr c = 0 := by
  cases p <;> simp [civilMax, subject, a28, c55, cured55, cureOpen, h0, h1, h2, h3]

/-- **(c) is silent on pay telephone providers.** (a) and (b) reach them, but
(c) makes each day a separate violation only for "a public utility or
affiliate": for a provider whose conduct continues 10 days, the count is 10 or
1 depending on what "violation" means. -/
theorem c_silent_on_pay_phones :
    ∃ c : Civil, c.actor = .payPhoneProvider ∧
      civilMax .cureOnly .firstVerbOnly .perDay c = 50_000_00 ∧
      civilMax .cureOnly .firstVerbOnly .once c = 5_000_00 :=
  ⟨{ actor := .payPhoneProvider, failsToObey := true, days := 10 }, rfl, rfl, rfl⟩

/-- The narrow reading of "knowingly" never exempts what the broad one reaches. -/
theorem wholeSeries_within_firstVerb (c : Civil) (h : a28 .wholeSeries c = true) :
    a28 .firstVerbOnly c = true := by
  revert h; unfold a28
  cases c.actor <;> cases c.knowing <;> cases c.violatesTitle <;> cases c.failsDuty <;>
    cases c.failsToObey <;> simp

/-- **`combinedMax` is an upper bound** on administrative plus civil penalties
under every reading this file encodes. -/
theorem combinedMax_upper_bound (r : WeatherReading) (dr : DayReading) (p : PayPhoneReading)
    (k : KnowinglyReading) (dr' : DayReading) (v : Violation) (c : Civil) :
    maxAdmin r dr v + civilMax p k dr' c ≤ combinedMax v c := by
  have hs : subject p k c = true → subject .ownGround .firstVerbOnly c = true := by
    intro h
    simp only [subject, Bool.or_eq_true] at h ⊢
    rcases h with h | h
    · left; cases k
      · exact h
      · exact wholeSeries_within_firstVerb c h
    · right; cases p
      · simp [c55] at h
      · exact h
  have hv : civilViolations dr' c ≤ civilViolations .perDay c := by
    unfold civilViolations; split
    · exact Nat.le_refl _
    · cases dr' <;> simp <;> omega
  have hc : civilMax p k dr' c ≤ civilMax .ownGround .firstVerbOnly .perDay c := by
    unfold civilMax
    cases h : subject p k c
    · exact Nat.zero_le _
    · simp only [hs h, ite_true]; exact Nat.mul_le_mul_right _ hv
  exact Nat.add_le_add (exposure_upper_bound r dr v) hc

/-! ### Both kinds of penalty -/

/-- **The civil and administrative ranges overlap.** Every amount § 15.028(b)
allows for a violation is also an amount § 15.023 allows for a violation,
whatever its class and kind. Neither section says it displaces the other;
§ 15.032 makes penalties cumulative. -/
theorem civil_range_within_admin (r : WeatherReading) (v : Violation) (amount : Nat)
    (h : b28 amount = true) : amount ≤ perViolationMax r v := by
  have hc : (25_000_00 : Nat) ≤ (cap r v : Nat) := cap_at_least_b r v
  simp only [b28, Bool.and_eq_true, decide_eq_true_eq] at h
  have h1 : amount ≤ 5_000_00 := h.2
  unfold perViolationMax d
  split
  · omega
  · omega

/-- Both may apply to the same conduct: an electric utility (a "public utility"
by § 11.004(1), and a "person" by § 15.035(1)) knowingly violates the title for
one day; it may be assessed an administrative penalty, is subject to a civil
penalty, and $3,000 is within both ranges. `v` and `c` are separate records;
the conjuncts on `entity`, `actor` and `days` state the link, which the types do
not enforce. -/
theorem both_may_apply :
    ∃ (v : Violation) (c : Civil),
      v.entity = .electricUtility ∧ c.actor = .publicUtility ∧ v.days = c.days ∧
      a v = true ∧ subject .cureOnly .wholeSeries c = true ∧
      b28 3_000_00 = true ∧ 3_000_00 ≤ perViolationMax .includesRules v :=
  ⟨{ entity := .electricUtility }, { violatesTitle := true, knowing := true },
    rfl, rfl, rfl, rfl, rfl, rfl, by decide⟩

/-! ### Worked cases -/

-- A general violation, top class, 30 days: $750,000; outside the top class, $150,000.
example : exposure { highestClass := true, days := 30 } = 750_000_00 ∧
    exposure { days := 30 } = 150_000_00 := ⟨rfl, rfl⟩
-- A mitigation plan violated for 3 days, top class: $3,000,000.
example : exposure { kind := .mitigationPlan, highestClass := true, days := 3 } =
    3_000_000_00 := rfl
-- A public utility's knowing violation for 30 days, top class: $750,000
-- administrative plus $150,000 civil, cumulative under § 15.032.
example : combinedMax { highestClass := true, days := 30 }
    { violatesTitle := true, knowing := true, days := 30 } = 900_000_00 := rfl
-- `combinedMax` does not bound the other side of `CaseLaw.dLimitScope`: a plan
-- violation outside the highest class counts as $5,000, against a (b-1) cap of $1 million.
example : combinedMax { kind := .mitigationPlan } {} = 5_000_00 ∧
    cap .includesRules { kind := .mitigationPlan } = 1_000_000_00 := ⟨rfl, rfl⟩
-- A plan last reviewed on 1 January 2025 is due for review by 1 January 2027; a
-- design change implemented on 5 February 2026 pulls that forward to 6 May 2026,
-- its 90th day. A change implemented within the last 90 days of the two years
-- moves nothing, and neither does one implemented before the last review.
example : fReviewDue (date 2025 1 1) none = date 2027 1 1 ∧
    fReviewDue (date 2025 1 1) (some (date 2026 2 5)) = date 2026 5 6 ∧
    fReviewDue (date 2025 1 1) (some (date 2026 11 1)) = date 2027 1 1 ∧
    fReviewDue (date 2025 1 1) (some (date 2024 12 1)) = date 2027 1 1 := by decide
-- § 311.014(b): the 90th day after 8 February 2026 is Saturday 9 May, so Monday the
-- 11th. With New Year's Day supplied as a holiday, the two years from 1 January 2025
-- run to Monday 4 January 2027.
example : fReviewDue (date 2025 1 1) (some (date 2026 2 8)) = date 2026 5 11 ∧
    fReviewDue (date 2025 1 1) none (· == date 2027 1 1) = date 2027 1 4 := by decide
-- § 55.178(c): written notice on 3 March 2025. Corrective action on the 17th,
-- the 14th day after, cures; on the 18th it does not.
example :
    let c : Civil := { actor := .payPhoneProvider, failsDuty := true, provider := true
                       under55_178 := true, noticeReceived := some (date 2025 3 3) }
    civilMax .ownGround .firstVerbOnly .perDay { c with corrected := some (date 2025 3 17) } = 0 ∧
    civilMax .ownGround .firstVerbOnly .perDay { c with corrected := some (date 2025 3 18) }
      = 5_000_00 := by decide
-- Notice on Saturday 1 March 2025: day 14 is Saturday the 15th, so correction on
-- Monday the 17th is in time and on Tuesday the 18th is not. With the 17th supplied
-- as a holiday, the 18th is in time.
example :
    let c : Civil := { actor := .payPhoneProvider, failsDuty := true, provider := true
                       under55_178 := true, noticeReceived := some (date 2025 3 1) }
    civilMax .ownGround .firstVerbOnly .perDay { c with corrected := some (date 2025 3 17) } = 0 ∧
    civilMax .ownGround .firstVerbOnly .perDay { c with corrected := some (date 2025 3 18) }
      = 5_000_00 ∧
    civilMax .ownGround .firstVerbOnly .perDay
      { c with corrected := some (date 2025 3 18), holidays := [date 2025 3 17] } = 0 := by decide
-- No written notice yet and nothing corrected: the 14 days have not begun.
example : civilMax .ownGround .firstVerbOnly .perDay
    { actor := .payPhoneProvider, failsDuty := true, provider := true, under55_178 := true }
      = 0 := by decide

namespace CaseLaw

/-- `isPerson`, `a`, and everything built on them. -/
def electricCooperativeIsPerson : OpenQuestion where
  sections := [(.UT, "15.035"), (.UT, "11.003"), (.UT, "15.023")]
  question := "Section 11.003(14) says a 'person' does not include an electric cooperative; \
    § 15.035(3) says that for administrative penalties 'person' includes one. Is an electric \
    cooperative a 'person' who may be penalized under § 15.023(a)?"
  assumed := "Yes: § 15.035, the specific and later provision, prevails (`isPerson`); an entity \
    neither section names is treated as not shown to be a person."

/-- `d`, `perViolationMax`, `maxAdmin`, `exposure`, `not_top_class_is_5000`. -/
def dLimitScope : OpenQuestion where
  sections := [(.UT, "15.023")]
  question := "Does the $5,000 limit for violations outside the highest class in § 15.023(d) \
    also bind the $1,000,000 caps of (b-1) and (b-2), which are 'notwithstanding Subsection (b)' \
    only, and is the $5,000 measured per violation (each day where the text makes each day a \
    separate violation)?"
  assumed := "Yes to both: (d) applies to (b), (b-1) and (b-2), per violation (`d`, `perViolationMax`)."

/-- `exposure`, `combinedMax` (the `.includesRules` reading); see `b1_weather_two_answers`. -/
def b1ReachesRules : OpenQuestion where
  sections := [(.UT, "15.023"), (.UT, "35.0021"), (.UT, "38.075")]
  question := "Is a violation of a commission rule adopted under § 35.0021 or § 38.075 'a violation \
    of ... a provision of Section 35.0021 or 38.075' under § 15.023(b-1), so that the $1,000,000 \
    cap applies rather than the $25,000 cap of (b)?"
  assumed := "Yes: `exposure` uses `WeatherReading.includesRules`."

/-- `exposure`, `combinedMax` (the `.perDay` reading); see `b2_days_two_answers`. -/
def b2PerDay : OpenQuestion where
  sections := [(.UT, "15.023")]
  question := "Section 15.023(b-2) omits the sentence in (b) and (b-1) that each day a violation \
    continues or occurs is a separate violation. Is each day of a continuing § 39.360 failure a \
    separate violation for the $1 million cap?"
  assumed := "Yes: `exposure` counts (b-2) violations per day (`DayReading.perDay`)."

/-- `e`, `minDisgorgement`. -/
def disgorgementWithoutPenalty : OpenQuestion where
  sections := [(.UT, "15.023"), (.UT, "15.024")]
  question := "Section 15.023(e) requires disgorgement for a § 39.157 violation 'in addition to the \
    assessment of a penalty'. Must the commission order disgorgement when it finds a § 39.157 \
    violation but assesses no penalty?"
  assumed := "Yes: the duty attaches whenever a § 39.157 violation is found (`e`, `minDisgorgement`), \
    since § 15.024(f) speaks of 'a penalty or disgorgement order'."

/-- `fReviewDue`, `review_timely_iff`. -/
def designChangeBeforeReview : OpenQuestion where
  sections := [(.UT, "15.023")]
  question := "Under § 15.023(f) a voluntary mitigation plan must be reviewed 'not later than the \
    90th day after the implementation date of a wholesale market design change'. Does a review \
    held on or after a design change's implementation date but within those 90 days satisfy that \
    requirement for the change?"
  assumed := "Yes: a change implemented on or before the last review is answered by that review \
    (`fReviewDue`)."

/-- `combinedMax` (the `.firstVerbOnly` reading); see `knowingly_two_answers`. -/
def knowinglyScope : OpenQuestion where
  sections := [(.UT, "15.028")]
  question := "In § 15.028(a), does 'knowingly' modify only 'violates this title', or also 'fails \
    to perform a duty imposed on it' and 'fails or refuses to obey an order ...'?"
  assumed := "Only 'violates this title' (`KnowinglyReading.firstVerbOnly`, used by `combinedMax`)."

/-- `combinedMax` (the `.ownGround` reading); see `pay_phone_two_answers`. -/
def payPhoneOwnGround : OpenQuestion where
  sections := [(.UT, "55.178"), (.UT, "15.028")]
  question := "Is § 55.178(c) ('A provider that violates this section ... is subject to a civil \
    penalty as provided by Section 15.028 unless' it cures within 14 days) its own ground of civil \
    liability without the knowledge element of § 15.028(a), or does it only add a cure to \
    § 15.028(a)?"
  assumed := "Its own ground, with no knowledge element (`PayPhoneReading.ownGround`, used by \
    `combinedMax`)."

/-- `combinedMax` (the `.perDay` count for providers); see `c_silent_on_pay_phones`. -/
def payPhonePerDay : OpenQuestion where
  sections := [(.UT, "15.028")]
  question := "Section 15.028(c) makes each day a separate violation only for 'a public utility or \
    affiliate'. Is each day of a customer-owned pay telephone service provider's continuing \
    conduct also a separate violation under § 15.028(b)?"
  assumed := "Yes: `combinedMax` counts a provider's violations per day (`civilViolations .perDay`)."

/-- `fReviewDue`, `review_never_later_than_two_years`, `review_timely_iff`. -/
def reviewDueOnAWeekend : OpenQuestion where
  sections := [(.UT, "15.023"), (.UT, "1.002"), (.GV, "311.014")]
  question := "Section 15.023(f) requires a voluntary mitigation plan to be reviewed 'at least once \
    every two years' and by the 90th day after a design change. If the last day is a weekend or \
    holiday, does Gov't Code § 311.014(b) allow the review on the next business day?"
  assumed := "Yes for both limits (`fReviewDue`)."

/-- `cureOpen`, `cured55`, `c55`, `a28`, `no_notice_no_penalty`. -/
def noNoticeNoPenalty : OpenQuestion where
  sections := [(.UT, "55.178"), (.UT, "15.028")]
  question := "Under § 55.178(c) a provider may avoid the civil penalty by correcting not later than \
    the 14th day after it receives written notice of the violation. Is a provider that has received \
    no written notice, and has not yet corrected, subject to a penalty?"
  assumed := "No: the time to cure has not begun (`cureOpen`). The other reading is that it is \
    subject at once, defeasibly, until it corrects in time."

theorem reviewDueOnAWeekend_settled : Settled reviewDueOnAWeekend := sorry
theorem noNoticeNoPenalty_settled : Settled noNoticeNoPenalty := sorry

def electricCooperativeIsPerson_statute : StatuteAnswer electricCooperativeIsPerson where
  citation := "Tex. Util. Code § 15.035(3)"
  code := .UT
  sect := "15.035"
  words := "For the purposes of imposing an administrative penalty under this subchapter, \"person\" \
    includes: (1) an electric utility as defined by Section 31.002; (2) a municipally owned \
    utility; and (3) an electric cooperative."
  holding := "Yes. § 15.035(3), effective September 1, 2025, provides that for imposing administrative \
    penalties under the subchapter that contains § 15.023, 'person' includes an electric \
    cooperative, so the general exclusion in § 11.003(14) gives way. The cooperative must \
    still be regulated under the title, as § 15.023(a) requires."
  changed := false

theorem dLimitScope_settled : Settled dLimitScope := sorry
theorem b1ReachesRules_settled : Settled b1ReachesRules := sorry
theorem b2PerDay_settled : Settled b2PerDay := sorry
theorem disgorgementWithoutPenalty_settled : Settled disgorgementWithoutPenalty := sorry
theorem designChangeBeforeReview_settled : Settled designChangeBeforeReview := sorry
theorem knowinglyScope_settled : Settled knowinglyScope := sorry
theorem payPhoneOwnGround_settled : Settled payPhoneOwnGround := sorry
theorem payPhonePerDay_settled : Settled payPhonePerDay := sorry

end CaseLaw

end TxLaw.Rules.UT.UtilityPenaltyCaps
