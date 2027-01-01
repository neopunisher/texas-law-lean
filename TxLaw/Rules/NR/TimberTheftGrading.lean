import TxLaw.Rules.Core

/-!
# Natural Resources Code §§ 151.005, 151.052, 151.105: timber offenses and their value bands

Written from the official text as downloaded (current through 2025), in three passes:

1. **Types** – the facts each offense asks about, and the two kinds of penalty
   the sections name (a fine-only misdemeanor, or a felony grade).
2. **The text, clause by clause** – each subdivision under its own name, in a
   namespace per section (`S052.b1` is § 151.052(b)(1)).
3. **Statements and proofs** – what follows from the text as written.

What is modelled: the bill-of-sale, notice and documentation misdemeanors of
§ 151.005(a)–(e), each "a fine of not more than $500 for each offense"; the
felony grades (d)(1)–(4) and (e)(1)–(4) when false information was given to
conceal an offense under § 151.052 or § 151.105; unauthorized harvesting,
§ 151.052(a)–(b); the trustee's offense of § 151.105(a), intent to defraud
under (b), the 45-day presumption of (c), and the grades of (d); the
affirmative defenses of § 151.106. The 45-day and 15-day periods of
§§ 151.105(c) and 151.106(1) are counted under Gov't Code § 311.014, applied by
NR § 1.002: a last day that is a Saturday, Sunday or legal holiday carries to
the next day that is none of these (`lastDay`; the holidays are facts,
`Trust.holidays`). The four dollar bands ($500–$20,000 state
jail, $20,000–$100,000 third degree, $100,000–$200,000 second degree,
$200,000 and up first degree) are written out separately for each section and
shown to agree (`three_sections_same_bands`).

What the text leaves open is stated, not settled quietly:
* § 151.052(a) makes unauthorized harvesting an offense whatever the timber is
  worth, but (b) grades it only from $500 up; below $500 the section gives no
  grade (`harvest_under_500_has_no_grade`). This file states the silence; it
  does not read what other law may reach. (§ 151.007, "penalties cumulative",
  speaks only of "a penalty provided by this subchapter", Subchapter A, and so
  not of § 151.052 in Subchapter B; the general rule is Penal Code § 1.03(a)–(b).)
* § 151.105(a) is measured by trust money diverted ("more than $500"), its
  grades (d) by "the value of the timber sold"; the text does not tie the two
  together (`trust_offense_without_band`). When the two figures are the same,
  every offense is graded (`same_figure_always_graded`).
* § 151.005(e) does not say what the concealment offense is when the timber is
  worth less than $500 (`e_conceal_under_500_no_band`); **A choice:** the
  misdemeanor of its first sentence. § 151.005(d) answers the same point by its
  opening words "Except as otherwise provided by this section", and the two
  subsections then agree (`e_choice_matches_d`).
* The 45-day presumption of § 151.105(c) is, by Penal Code §§ 1.03(b) and
  2.05(a)(2)(B), one the factfinder "may" act on but "is not bound to"; whether
  it does is an input (`factfinderDeclinesPresumedIntent`).
* § 151.106 offers its defenses "to prosecution under this section", and
  § 151.106 creates no offense; **A choice:** read as § 151.105.

Not modelled: what a bill of sale must contain or how long it is kept
(§§ 151.001–151.003), the notice of § 151.004, the contents and 45-day
deadline of the § 151.0035 documentation; the sales § 151.006 excludes from
Subchapter A (including trees, logs or pulpwood worth less than $250; such
sales are not screened out); civil damages (§§ 151.008, 151.051); the State's
election under § 151.107; how "value" is proved; which days are legal holidays; the rest of Penal Code § 2.05
(when the presumed fact goes to the jury, and the charge); whether § 151.052(a)(2), which names no culpable mental
state, requires one (Penal Code § 6.02(b); `S052.a2` assumes not, recorded as
`CaseLaw.harvestA2MentalState`); how the § 151.005 fine-only misdemeanor is classified for
other purposes (Penal Code § 12.41 classifies such a conviction as Class C only
"for purposes of this subchapter", Subchapter D of chapter 12); § 12.35(c).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.NR.TimberTheftGrading

/-! ## 1. Types -/

/-- What a section says an offense "is". § 151.005 names a misdemeanor by its
fine alone; §§ 151.005(d)–(e), 151.052(b) and 151.105(d) name felony grades. -/
inductive Penalty where
  /-- "a misdemeanor and on conviction is subject to a fine of not more than"
  this many dollars "for each offense". § 151.005(a)–(e) -/
  | fineOnly (maxDollars : Nat)
  /-- A felony of the given grade (Penal Code ch. 12, via `Grade`). -/
  | felony (g : Grade)
  deriving DecidableEq, Repr

/-- What § 151.005(d) or (e) asks about false information in timber paperwork. -/
structure FalseInfo where
  /-- (d): a timber purchaser, or a firm, partnership or agent acting for one,
  "knowingly provides false information in documentation required by Section
  151.0035"; (e): a seller, or one acting for a seller, knowingly provides false
  information required by § 151.002 in the bill of sale. -/
  knowinglyFalse : Bool := false
  /-- (d), (e): "committed to conceal or to attempt to conceal an offense under
  Section 151.052 or 151.105". -/
  toConceal : Bool := false
  /-- (d)(1)–(4), (e)(1)–(4): "the value of the timber purchased", in cents. -/
  timberPurchased : Nat := 0
  deriving DecidableEq, Repr

/-- What § 151.052(a) asks about a harvest. -/
structure Harvest where
  /-- (a)(1): the person "harvests standing timber". -/
  harvested : Bool := false
  /-- (a)(1): "with knowledge that the harvesting is without the permission of the owner". -/
  knewNoPermission : Bool := false
  /-- (a)(2): the person "causes another person to harvest standing timber". -/
  causedAnother : Bool := false
  /-- (a)(1)–(2): the owner of the standing timber gave permission. -/
  ownerPermitted : Bool := false
  /-- (b)(1)–(4): "the value of the timber harvested", in cents. -/
  value : Nat := 0
  deriving DecidableEq, Repr

/-- What §§ 151.105 and 151.106 ask about a trustee of timber money. -/
structure Trust where
  /-- (a), § 151.103: a timber purchaser, or its officer, director, partner or agent. -/
  trustee : Bool := false
  /-- (a): acted "knowingly". -/
  knowingly : Bool := false
  /-- (b): retained, used, dispersed or diverted trust money "with the intent to
  deprive a beneficiary of trust money". -/
  intentToDeprive : Bool := false
  /-- (a): trust money the trustee "retains, uses, disperses, or otherwise
  diverts", in cents. -/
  diverted : Nat := 0
  /-- (a): the trustee first fully paid all beneficiaries the purchase price. -/
  paidFirst : Bool := false
  /-- (c): "the date the trustee collects money for the timber". -/
  collected : Day := ⟨0⟩
  /-- (c): the day the trustee paid all beneficiaries the purchase price; `none` if never. -/
  paidAll : Option Day := none
  /-- (c), read with Penal Code §§ 1.03(b) and 2.05(a)(2)(B): where a penal law
  establishes a presumption, the jury "may find that the element of the offense
  sought to be presumed exists, but it is not bound to so find". `true` when the
  factfinder, though the facts giving rise to the presumption are proved, does
  not find intent to defraud from it. **A choice:** the default `false` is the
  case where the factfinder draws the permitted inference. This is a choice of
  default for a fact the factfinder decides, not a reading of the law: § 2.05
  itself makes the finding optional. -/
  factfinderDeclinesPresumedIntent : Bool := false
  /-- (d)(1)–(4): "the value of the timber sold", in cents. -/
  timberSold : Nat := 0
  /-- § 151.106(1): the day written notice of a complaint or investigation was
  given at the trustee's most recent known address; `none` if never. -/
  noticeGiven : Option Day := none
  /-- § 151.106(1): the day the trustee paid the beneficiaries all trust money
  to which they were entitled; `none` if never. -/
  paidTrustMoney : Option Day := none
  /-- § 151.106(2): "two or more persons claim to be beneficiaries of the same trust money". -/
  rivalClaimants : Bool := false
  /-- § 151.106(2): the disputed amount was deposited into the registry of the
  district court of the county where the timber stood, by interpleader or other
  appropriate proceeding. -/
  depositedInRegistry : Bool := false
  /-- Gov't Code § 311.014(b): the days that were a "legal holiday". Saturdays and
  Sundays are computed from the date. -/
  holidays : List Day := []
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- The last day of a period of `n` days after `d`. Gov't Code § 311.014(a),
applied by NR § 1.002: "the first day is excluded and the last day is included";
(b): "If the last day of any period is a Saturday, Sunday, or legal holiday, the
period is extended to include the next day that is not a Saturday, Sunday, or
legal holiday." -/
def lastDay (n : Nat) (d : Day) (holidays : List Day := []) : Day :=
  (d.plus n).rollPast fun x => isWeekend x || holidays.contains x

namespace S005

/-- (a), (b), (c): failing to provide, obtain or retain a bill of sale, to post
the notice, or to provide the § 151.0035 documentation, is "a misdemeanor ...
subject to a fine of not more than $500 for each offense". Sales § 151.006
excludes from Subchapter A (e.g. timber worth less than $250) are not screened
out here. -/
def abc : Penalty := .fineOnly 500

/-- (d)(1): "at least $500 but less than $20,000" -/
def d1 (v : Nat) : Bool := 500_00 ≤ v && v < 20_000_00
/-- (d)(2): "at least $20,000 but less than $100,000" -/
def d2 (v : Nat) : Bool := 20_000_00 ≤ v && v < 100_000_00
/-- (d)(3): "at least $100,000 but less than $200,000" -/
def d3 (v : Nat) : Bool := 100_000_00 ≤ v && v < 200_000_00
/-- (d)(4): "at least $200,000" -/
def d4 (v : Nat) : Bool := 200_000_00 ≤ v

/-- The grade (d)(1)–(4) give, if any. -/
def dGrade (v : Nat) : Option Grade :=
  if d1 v then some .stateJail else if d2 v then some .third
  else if d3 v then some .second else if d4 v then some .first else none

/-- (e)(1): "at least $500 but less than $20,000" -/
def e1 (v : Nat) : Bool := 500_00 ≤ v && v < 20_000_00
/-- (e)(2): "at least $20,000 but less than $100,000" -/
def e2 (v : Nat) : Bool := 20_000_00 ≤ v && v < 100_000_00
/-- (e)(3): "at least $100,000 but less than $200,000" -/
def e3 (v : Nat) : Bool := 100_000_00 ≤ v && v < 200_000_00
/-- (e)(4): "at least $200,000" -/
def e4 (v : Nat) : Bool := 200_000_00 ≤ v

/-- The grade (e)(1)–(4) give, if any. -/
def eGrade (v : Nat) : Option Grade :=
  if e1 v then some .stateJail else if e2 v then some .third
  else if e3 v then some .second else if e4 v then some .first else none

/-- (d) or (e): what the false-information offense is, given the grade its
subdivisions (1)–(4) give. Without concealment, "a misdemeanor ... fine of not
more than $500". With concealment, "the offense ... is" the grade (1)–(4) give.
With concealment but timber worth less than $500, (1)–(4) give nothing, and this
falls back to the misdemeanor of the first sentence. For (d) that is what its
opening words provide: "Except as otherwise provided by this section", and here
nothing otherwise provides. **A choice:** for (e), whose first sentence has no
such clause, the same fallback is assumed; see `e_conceal_under_500_no_band` and
`CaseLaw.concealUnder500`. Sales § 151.006 excludes from Subchapter A are not
screened out here. -/
def penaltyBy (bands : Nat → Option Grade) (x : FalseInfo) : Option Penalty :=
  if !x.knowinglyFalse then none
  else if x.toConceal then
    match bands x.timberPurchased with
    | some g => some (.felony g)
    | none => some (.fineOnly 500)
  else some (.fineOnly 500)

/-- (d): the purchaser's false-documentation offense. -/
def d (x : FalseInfo) : Option Penalty := penaltyBy dGrade x
/-- (e): the seller's false-bill-of-sale offense. -/
def e (x : FalseInfo) : Option Penalty := penaltyBy eGrade x

end S005

namespace S052

/-- (a)(1): "harvests standing timber with knowledge that the harvesting is
without the permission of the owner" -/
def a1 (h : Harvest) : Bool := h.harvested && h.knewNoPermission && !h.ownerPermitted
/-- (a)(2): "causes another person to harvest standing timber without the
permission of the owner". **A choice:** (a)(2) names no culpable mental
state and none is modelled; whether Penal Code § 6.02(b) supplies one is
`CaseLaw.harvestA2MentalState`. -/
def a2 (h : Harvest) : Bool := h.causedAnother && !h.ownerPermitted
/-- (a): an offense is committed. -/
def a (h : Harvest) : Bool := a1 h || a2 h

/-- (b)(1): "at least $500 but less than $20,000" -/
def b1 (v : Nat) : Bool := 500_00 ≤ v && v < 20_000_00
/-- (b)(2): "at least $20,000 but less than $100,000" -/
def b2 (v : Nat) : Bool := 20_000_00 ≤ v && v < 100_000_00
/-- (b)(3): "at least $100,000 but less than $200,000" -/
def b3 (v : Nat) : Bool := 100_000_00 ≤ v && v < 200_000_00
/-- (b)(4): "at least $200,000" -/
def b4 (v : Nat) : Bool := 200_000_00 ≤ v

/-- (b): the grade, if any, for timber harvested worth `v`. -/
def grade (v : Nat) : Option Grade :=
  if b1 v then some .stateJail else if b2 v then some .third
  else if b3 v then some .second else if b4 v then some .first else none

end S052

namespace S105

/-- (b): "acts with intent to defraud if the trustee ... diverts trust money
with the intent to deprive a beneficiary of trust money" -/
def b (t : Trust) : Bool := t.intentToDeprive

/-- (c): "presumed to have acted with intent to defraud if the trustee does not
pay all of the beneficiaries ... not later than the 45th day after the date the
trustee collects money for the timber". A 45th day that is a Saturday, Sunday or
legal holiday carries to the next day that is none of these (`lastDay`). Never
paying counts as not paying. -/
def c (t : Trust) : Bool :=
  match t.paidAll with
  | none => true
  | some p => lastDay 45 t.collected t.holidays < p

/-- Intent to defraud found: shown under (b), or found from the (c) presumption,
which by Penal Code § 2.05(a)(2)(B) the factfinder may, but need not, do. -/
def intentToDefraud (t : Trust) : Bool := b t || (c t && !t.factfinderDeclinesPresumedIntent)

/-- (a): a trustee, "knowingly or with intent to defraud", diverts "more than
$500 of trust money without first fully paying all of the beneficiaries".
Intent to defraud is `intentToDefraud`. -/
def a (t : Trust) : Bool :=
  t.trustee && (t.knowingly || intentToDefraud t) && 500_00 < t.diverted && !t.paidFirst

/-- (d)(1): "at least $500 but less than $20,000" -/
def d1 (v : Nat) : Bool := 500_00 ≤ v && v < 20_000_00
/-- (d)(2): "at least $20,000 but less than $100,000" -/
def d2 (v : Nat) : Bool := 20_000_00 ≤ v && v < 100_000_00
/-- (d)(3): "at least $100,000 but less than $200,000" -/
def d3 (v : Nat) : Bool := 100_000_00 ≤ v && v < 200_000_00
/-- (d)(4): "at least $200,000" -/
def d4 (v : Nat) : Bool := 200_000_00 ≤ v

/-- (d): the grade, if any, for timber sold worth `v`. -/
def grade (v : Nat) : Option Grade :=
  if d1 v then some .stateJail else if d2 v then some .third
  else if d3 v then some .second else if d4 v then some .first else none

end S105

namespace S106

/-- (1): the trustee paid all trust money due "not later than the 15th day
after the date written notice was given". A 15th day that is a Saturday, Sunday
or legal holiday carries to the next day that is none of these (`lastDay`). -/
def s1 (t : Trust) : Bool :=
  match t.noticeGiven, t.paidTrustMoney with
  | some n, some p => p ≤ lastDay 15 n t.holidays
  | _, _ => false

/-- (2): rival claimants, and the disputed money deposited in the registry. -/
def s2 (t : Trust) : Bool := t.rivalClaimants && t.depositedInRegistry

/-- An affirmative defense "to prosecution under this section". **A choice:**
§ 151.106 creates no offense, so "this section" is read as § 151.105, the
offense the defenses speak to (trustee, beneficiaries, trust money). See
`CaseLaw.defensesReach105`. -/
def defense (t : Trust) : Bool := s1 t || s2 t

end S106

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.NR, "151.005"), (.NR, "151.052"), (.NR, "151.105"), (.NR, "151.0035"),
   (.NR, "151.006"), (.NR, "151.007"), (.NR, "151.051"), (.NR, "151.101"),
   (.NR, "151.102"), (.NR, "151.103"), (.NR, "151.104"), (.NR, "151.106"),
   (.NR, "151.107"), (.NR, "1.002"), (.GV, "311.014"), (.PE, "1.03"), (.PE, "2.05"), (.PE, "6.02"), (.PE, "12.03"), (.PE, "12.23"), (.PE, "12.35"), (.PE, "12.41")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- From $500 up, § 151.052(b) leaves no gap: some band applies. -/
theorem b_no_gap (v : Nat) (h : 500_00 ≤ v) :
    (S052.b1 v || S052.b2 v || S052.b3 v || S052.b4 v) = true := by
  simp only [S052.b1, S052.b2, S052.b3, S052.b4, Bool.or_eq_true, Bool.and_eq_true,
    decide_eq_true_eq]
  omega

/-- The bands of § 151.052(b) do not overlap: no two hold at once. -/
theorem b_no_overlap (v : Nat) :
    ¬ (S052.b1 v = true ∧ S052.b2 v = true) ∧ ¬ (S052.b1 v = true ∧ S052.b3 v = true) ∧
    ¬ (S052.b1 v = true ∧ S052.b4 v = true) ∧ ¬ (S052.b2 v = true ∧ S052.b3 v = true) ∧
    ¬ (S052.b2 v = true ∧ S052.b4 v = true) ∧ ¬ (S052.b3 v = true ∧ S052.b4 v = true) := by
  simp only [S052.b1, S052.b2, S052.b3, S052.b4, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- § 151.052(b) as one ladder of thresholds, read off (b)(1)–(4). -/
theorem grade_eq (v : Nat) : S052.grade v =
    if v < 500_00 then none else if v < 20_000_00 then some .stateJail
    else if v < 100_000_00 then some .third else if v < 200_000_00 then some .second
    else some .first := by
  unfold S052.grade S052.b1 S052.b2 S052.b3 S052.b4
  repeat' split
  all_goals simp_all
  all_goals omega

/-- § 151.052(b) gives a grade exactly when the timber is worth $500 or more. -/
theorem graded_iff (v : Nat) : (S052.grade v).isSome = true ↔ 500_00 ≤ v := by
  rw [grade_eq]
  repeat' split
  all_goals simp
  all_goals omega

/-- Grading is monotone: more valuable timber never gets a lower grade, and
once graded stays graded. -/
theorem grade_monotone (v w : Nat) (hvw : v ≤ w) (g : Grade) (hg : S052.grade v = some g) :
    ∃ g' : Grade, S052.grade w = some g' ∧ g ≤ g' := by
  rw [grade_eq] at hg
  rw [grade_eq]
  repeat' split at hg
  all_goals simp at hg
  all_goals subst hg
  all_goals repeat' split
  all_goals first
    | omega
    | exact ⟨_, rfl, by decide⟩
    | simp

/-- The three offenses use the same bands: for one dollar figure, § 151.005(d),
§ 151.005(e), § 151.052(b) and § 151.105(d), each transcribed separately above,
give the same grade. -/
theorem three_sections_same_bands (v : Nat) :
    S005.dGrade v = S052.grade v ∧ S005.eGrade v = S052.grade v ∧ S105.grade v = S052.grade v := by
  simp [S005.dGrade, S005.eGrade, S052.grade, S105.grade, S005.d1, S005.d2, S005.d3, S005.d4,
    S005.e1, S005.e2, S005.e3, S005.e4, S052.b1, S052.b2, S052.b3, S052.b4,
    S105.d1, S105.d2, S105.d3, S105.d4]

/-- **The text is silent below $500.** § 151.052(a) is committed whatever the
timber is worth, but (b) grades it only from $500 up. A knowing unauthorized
harvest of $499.99 of timber is an offense under (a)(1) to which (b) assigns
no grade. This is a statement about what § 151.052 says, not a claim that the
conduct goes unpunished: what other law may reach is not read here. -/
theorem harvest_under_500_has_no_grade :
    ∃ h : Harvest, S052.a h = true ∧ S052.grade h.value = none :=
  ⟨{ harvested := true, knewNoPermission := true, value := 499_99 }, by
    simp [S052.a, S052.a1, S052.grade, S052.b1, S052.b2, S052.b3, S052.b4]⟩

/-- And for every figure below $500, not just one. -/
theorem no_grade_below_500 (v : Nat) (h : v < 500_00) : S052.grade v = none := by
  have h' : ¬ 500_00 ≤ v := by omega
  rw [← graded_iff] at h'
  simpa using h'

/-- **§ 151.105 measures the offense and the grade by different things.** (a)
needs "more than $500 of trust money" diverted; (d) grades by "the value of the
timber sold"; nothing in the section ties one to the other. A trustee who
knowingly diverts $600 of trust money, where the timber sold is valued at $400,
commits the offense under (a) and (d) assigns no grade. -/
theorem trust_offense_without_band :
    ∃ t : Trust, S105.a t = true ∧ S105.grade t.timberSold = none :=
  ⟨{ trustee := true, knowingly := true, diverted := 600_00, timberSold := 400_00 }, by
    simp [S105.a, S105.intentToDefraud, S105.b, S105.c, S105.grade, S105.d1, S105.d2, S105.d3, S105.d4]⟩

/-- The gap of `trust_offense_without_band` comes only from the two different
measures. Where the timber sold is valued at the amount diverted, every offense
under (a) gets a grade under (d): (a) needs "more than $500", and (d)(1) starts
at "at least $500". -/
theorem same_figure_always_graded (t : Trust) (hsame : t.timberSold = t.diverted)
    (ha : S105.a t = true) : (S105.grade t.timberSold).isSome = true := by
  have hv : 500_00 < t.diverted := by
    simp only [S105.a, Bool.and_eq_true, decide_eq_true_eq] at ha
    exact ha.1.2
  rw [(three_sections_same_bands _).2.2, graded_iff, hsame]
  omega

/-- (c): the last day of the 45-day period (`lastDay`) is in time and the day
after it is not. The 45th day after collection is always in time; it is the last
day unless it is a Saturday, Sunday or legal holiday (`lastDay_open`). -/
theorem presumption_boundary (day : Day) (holidays : List Day) :
    S105.c { collected := day, paidAll := some (lastDay 45 day holidays),
             holidays := holidays } = false ∧
    S105.c { collected := day, paidAll := some ((lastDay 45 day holidays).plus 1),
             holidays := holidays } = true ∧
    day.plus 45 ≤ lastDay 45 day holidays := by
  refine ⟨?_, ?_, LawCore.Day.le_rollPast _ _ _⟩ <;> simp [S105.c, Day.lt_def, Day.plus]

/-- A last day that is neither a weekend nor a holiday is not carried. -/
theorem lastDay_open (n : Nat) (d : Day) (holidays : List Day)
    (h : (isWeekend (d.plus n) || holidays.contains (d.plus n)) = false) :
    lastDay n d holidays = d.plus n := by
  unfold lastDay Day.rollPast
  simp only [h, Bool.false_eq_true, ite_false]

/-- (c): paying later never removes the presumption. -/
theorem presumption_monotone (t : Trust) (p q : Day) (hpq : p ≤ q)
    (hp : S105.c { t with paidAll := some p } = true) :
    S105.c { t with paidAll := some q } = true := by
  simp only [S105.c, decide_eq_true_eq, Day.lt_def, Day.le_def] at *
  omega

/-- What the 45 days decide, for a trustee who diverted $1,000 unpaid with no
knowledge or intent otherwise shown. Paid on the 50th day after collection, the
presumption lets intent to defraud be found, so the offense may be found: it is
found if the factfinder draws the inference and not if it declines to
(Penal Code § 2.05(a)(2)(B)). Paid on the 45th day, there is no presumption and
no offense on these facts. -/
theorem presumption_permits_offense :
    S105.a { trustee := true, diverted := 1_000_00, collected := date 2026 1 10,
             paidAll := some (date 2026 3 1) } = true ∧
    S105.a { trustee := true, diverted := 1_000_00, collected := date 2026 1 10,
             paidAll := some (date 2026 3 1),
             factfinderDeclinesPresumedIntent := true } = false ∧
    S105.a { trustee := true, diverted := 1_000_00, collected := date 2026 1 10,
             paidAll := some (date 2026 2 24) } = false := by
  decide

-- Collected Thursday March 5, 2026: the 45th day is Sunday April 19, so paying
-- everyone on Monday April 20 is in time and no presumption arises; the 21st is late.
#guard !S105.c { collected := date 2026 3 5, paidAll := some (date 2026 4 20) }
#guard !S105.a { trustee := true, diverted := 1_000_00, collected := date 2026 3 5,
                 paidAll := some (date 2026 4 20) }
#guard S105.c { collected := date 2026 3 5, paidAll := some (date 2026 4 21) }
-- Were that Monday a legal holiday, Tuesday April 21 would still be in time.
#guard !S105.c { collected := date 2026 3 5, paidAll := some (date 2026 4 21),
                 holidays := [date 2026 4 20] }
-- Notice Friday March 6, 2026: the 15th day is Saturday March 21, so paying on
-- Monday March 23 keeps the § 151.106(1) defense; Tuesday March 24 does not.
#guard S106.defense { noticeGiven := some (date 2026 3 6), paidTrustMoney := some (date 2026 3 23) }
#guard !S106.defense { noticeGiven := some (date 2026 3 6), paidTrustMoney := some (date 2026 3 24) }

/-- The presumption of (c) and the defense of § 151.106(1) can both hold: a
trustee who collected on January 10, was given notice on March 11 and paid on
March 21 is presumed to have intended to defraud (so, where the factfinder draws the
inference, the offense under § 151.105(a) is found) and has the affirmative
defense. -/
theorem presumed_yet_defended :
    let t : Trust := { trustee := true, diverted := 5_000_00, collected := date 2026 1 10,
                       paidAll := some (date 2026 3 21),
                       noticeGiven := some (date 2026 3 11), paidTrustMoney := some (date 2026 3 21) }
    S105.a t = true ∧ S105.c t = true ∧ S106.defense t = true := by
  decide

/-- **§ 151.005(e) does not say what the concealment offense is below $500.**
A false bill of sale given to conceal a § 151.052 offense, where the timber
purchased is worth $300: (e)'s second sentence says "the offense is" one of
(e)(1)–(4), and none applies. Unlike (d), (e)'s first sentence does not begin
"Except as otherwise provided by this section". -/
theorem e_conceal_under_500_no_band :
    ∃ x : FalseInfo, x.knowinglyFalse ∧ x.toConceal ∧
      S005.e1 x.timberPurchased = false ∧ S005.e2 x.timberPurchased = false ∧
      S005.e3 x.timberPurchased = false ∧ S005.e4 x.timberPurchased = false :=
  ⟨{ knowinglyFalse := true, toConceal := true, timberPurchased := 300_00 }, by
    simp [S005.e1, S005.e2, S005.e3, S005.e4]⟩

/-- The choice made for (e) gives (e) the same answer (d) gives on its own
words: for any facts, the purchaser's offense under (d) and the seller's under
(e) carry the same penalty, below $500 included. -/
theorem e_choice_matches_d (x : FalseInfo) : S005.e x = S005.d x := by
  have hde : S005.eGrade = S005.dGrade := funext fun v => by
    rw [(three_sections_same_bands v).1, (three_sections_same_bands v).2.1]
  simp only [S005.d, S005.e, hde]

/-- Reading (d)'s "Except as otherwise provided" as in `S005.penaltyBy`: a
false-documentation offense under (d) is a felony exactly when it concealed a § 151.052 or § 151.105 offense and
the timber purchased is worth $500 or more. -/
theorem d_felony_iff (x : FalseInfo) (hk : x.knowinglyFalse = true) :
    (∃ g, S005.d x = some (.felony g)) ↔ (x.toConceal = true ∧ 500_00 ≤ x.timberPurchased) := by
  have hg : (S005.dGrade x.timberPurchased).isSome = true ↔ 500_00 ≤ x.timberPurchased := by
    rw [(three_sections_same_bands _).1]
    exact graded_iff _
  simp only [S005.d, S005.penaltyBy, hk]
  cases hc : x.toConceal
  · simp
  · cases hd : S005.dGrade x.timberPurchased with
    | none =>
      rw [hd] at hg
      simp at hg ⊢
      omega
    | some g =>
      rw [hd] at hg
      simp at hg ⊢
      exact hg

/-! ### Worked cases -/

-- A $250,000 unauthorized harvest is a first degree felony, up to life.
example : (S052.grade 250_000_00).map maxConfinement = some .life := by
  simp [grade_eq, maxConfinement]
-- $19,999.99 is state jail; $20,000 is third degree.
example : S052.grade 19_999_99 = some .stateJail ∧ S052.grade 20_000_00 = some .third := by
  simp [grade_eq]
-- A seller's false bill of sale, concealing a $150,000 harvest: second degree.
example : S005.e { knowinglyFalse := true, toConceal := true, timberPurchased := 150_000_00 }
    = some (.felony .second) := by
  simp [S005.e, S005.penaltyBy, S005.eGrade, S005.e1, S005.e2, S005.e3]
-- The same false bill of sale, not to conceal anything: the $500-fine misdemeanor.
example : S005.e { knowinglyFalse := true, timberPurchased := 150_000_00 }
    = some (.fineOnly 500) := by
  simp [S005.e, S005.penaltyBy]

/-! ### Questions for case law -/

namespace CaseLaw

/-- `S005.e` (through `S005.penaltyBy`) and `e_choice_matches_d` depend on this. -/
def concealUnder500 : OpenQuestion where
  sections := [(.NR, "151.005")]
  question := "When a false bill of sale under § 151.005(e) was given to conceal an offense \
    under § 151.052 or § 151.105, but the timber purchased is worth less than $500 so none of \
    (e)(1)-(4) applies, what is the offense? ((e), unlike (d), lacks the opening words \
    'Except as otherwise provided by this section'.)"
  assumed := "The misdemeanor of (e)'s first sentence, a fine of not more than $500 \
    (`S005.penaltyBy`, `S005.e`), the same answer (d) gives by its own words."

/-- `S106.defense` and `presumed_yet_defended` depend on this. -/
def defensesReach105 : OpenQuestion where
  sections := [(.NR, "151.106"), (.NR, "151.105")]
  question := "§ 151.106 makes its defenses available 'to prosecution under this section', but \
    § 151.106 creates no offense. Do the defenses apply to prosecution under § 151.105?"
  assumed := "Yes: 'this section' is read as § 151.105 (`S106.defense`)."

/-- `S052.a2` (and so `S052.a`) depends on this. -/
def harvestA2MentalState : OpenQuestion where
  sections := [(.NR, "151.052"), (.PE, "6.02"), (.PE, "1.03")]
  question := "§ 151.052(a)(2) ('causes another person to harvest standing timber without the \
    permission of the owner') prescribes no culpable mental state, unlike (a)(1). Does it \
    'plainly dispense with any mental element' under Penal Code § 6.02(b), or is intent, \
    knowledge or recklessness required under § 6.02(c)?"
  assumed := "No mental state is required: `S052.a2` tests only that the person caused \
    another to harvest and that the owner did not permit it."

def concealUnder500_statute : StatuteAnswer concealUnder500 where
  citation := "Tex. Nat. Res. Code § 151.005(e)"
  code := .NR
  sect := "151.005"
  words := "false information that is required by Section 151.002 is guilty of a misdemeanor and on \
    conviction is subject to a fine of not more than $500 for each offense."
  holding := "The first sentence of (e) creates the offense and its fine without condition. The second \
    sentence changes the grade only if one of (1)-(4) is shown, and all of them start at $500. \
    Below $500 nothing displaces the misdemeanor, even without the 'Except as otherwise \
    provided' words found in (d)."
  changed := false

theorem defensesReach105_settled : Settled defensesReach105 := sorry
theorem harvestA2MentalState_settled : Settled harvestA2MentalState := sorry

end CaseLaw

end TxLaw.Rules.NR.TimberTheftGrading
