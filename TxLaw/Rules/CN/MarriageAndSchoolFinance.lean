import TxLaw.Invalid

/-!
# Texas Constitution art. I § 32 (marriage) and art. VII § 1 (public free schools)

Two provisions whose words and whose legal effect have each been litigated to
the highest courts.

**Art. I § 32** (added 8 November 2005). The words are still printed. Obergefell
v. Hodges, 576 U.S. 644 (2015), decided on the laws of other States, held that
same-sex couples may exercise the right to marry in all States; Pidgeon v.
Turner, 538 S.W.3d 73 (Tex. 2017), says that neither Obergefell nor De Leon v.
Abbott, 791 F.3d 619 (5th Cir. 2015), "struck down" any Texas law, that the
Texas provisions remain in place, and that "the government may no longer
constitutionally enforce" a law held unconstitutional. It also says Obergefell
did not hold the Texas provisions unconstitutional; De Leon did (final judgment
7 July 2015, as Pidgeon reports it, permanently enjoining the Governor). So the
text (`s32_a`) and what may be enforced (`mayRefuseOn`) are two definitions.

**Art. VII § 1** (1876). The Legislature's duty is to support "an efficient
system of public free schools" for "[a] general diffusion of knowledge". The
text gives no measure. Edgewood ISD v. Kirby, 777 S.W.2d 391 (Tex. 1989),
held that there must be "a direct and close correlation between a district's
tax effort and the educational resources available to it", that is,
"substantially equal access to similar revenues per pupil at similar levels of
tax effort". Neither "close" nor "substantially" has a number, and none is
invented. What is computable is the pattern the court described, a district
that taxes more and spends less than another (`noInversion`). It is **not** the
legal test: a slight inversion, or one explained by differences in area or
student costs (which the court said the state may recognize), need not break
the holding, and a system with no inversion can still break it.

Not modelled: the Family Code provisions on marriage (§§ 2.001, 6.204); whether
a public benefit must be given to a spouse (left open in Pidgeon); how far
Obergefell reaches back before 26 June 2015; § 3 and § 19 of art. I, pleaded
in Edgewood; the later school-finance decisions; how state aid is
computed. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CN.MarriageAndSchoolFinance

/-! ## 1. Art. I § 32 -/

/-- A party to a union, as the section names them. -/
inductive Sex where
  | man | woman
  deriving DecidableEq, Repr

/-- § 32(a): "Marriage in this state shall consist only of the union of one man
and one woman." -/
def s32_a (parties : List Sex) : Bool :=
  parties.length == 2 && parties.count .man == 1

/-- A legal status that the State or a political subdivision creates or
recognizes. Both fields are findings about the status. -/
structure Status where
  /-- It is marriage itself. -/
  isMarriage : Bool := false
  /-- It is identical or similar to marriage in what it confers. The section
  gives no test for "similar". -/
  identicalOrSimilar : Bool := false
  deriving DecidableEq, Repr

/-- § 32(b) read by its words alone: "may not create or recognize any legal
status identical or similar to marriage". Marriage is identical to marriage,
so this reading reaches the marriages that (a) allows. -/
def s32_b_literal (s : Status) : Bool := s.isMarriage || s.identicalOrSimilar

/-- § 32(b) read with (a): the status that is *like* marriage and is not it. -/
def s32_b (s : Status) : Bool := !s.isMarriage && s.identicalOrSimilar

/-- A couple of two persons of the same sex. -/
def sameSexCouple (parties : List Sex) : Bool :=
  parties == [.man, .man] || parties == [.woman, .woman]

/-- Obergefell, as it bears on § 32(a). -/
def obergefell : Invalidation where
  target := (.CN, "1.32")
  provision := "(a), as it excludes two persons of the same sex"
  citation := "Obergefell v. Hodges, 576 U.S. 644 (2015)"
  court := .scotus
  decided := date 2015 6 26
  facial := true
  words := "The Court, in this decision, holds same-sex couples may exercise the fundamental right to marry in all States."
  holding := "A State may not refuse to license, or to recognize, a marriage on the ground that the two persons are of the same sex. The case was decided on the laws of Michigan, Kentucky, Ohio and Tennessee; the Texas words were held unconstitutional separately in De Leon v. Abbott (5th Cir. 2015), and they remain in the Constitution."

/-- What the **words** of (a) refuse on day `d`; `none` before § 32 was added. -/
def textRefusesOn (d : Day) (parties : List Sex) : Option Bool :=
  if date 2005 11 8 ≤ d then some (!s32_a parties) else none

/-- May the State **enforce** § 32(a) against this union for conduct on day `d`?
For a same-sex couple before 26 June 2015 the answer is `none`: whether
Obergefell reaches back was not decided in Pidgeon. -/
def mayRefuseOn (d : Day) (parties : List Sex) : Option Bool :=
  if date 2005 11 8 ≤ d then
    if s32_a parties then some false
    else if sameSexCouple parties then
      if date 2015 6 26 ≤ d then some (!barred [obergefell] (.CN, "1.32") d) else none
    else some true
  else none

/-! ## 2. Art. VII § 1 -/

/-- A school district, in the figures the finance question turns on. -/
structure District where
  /-- Taxable property wealth per student, in dollars. -/
  wealthPerStudent : Nat := 0
  /-- Tax rate in hundredths of a cent per $100 of value: $1.05 is 10500. -/
  rate : Nat
  /-- Spending per student, in dollars. -/
  spendPerStudent : Nat
  deriving DecidableEq, Repr

/-- What a rate raises on a district's own wealth, in dollars per student. -/
def localYield (wealthPerStudent rate : Nat) : Nat := wealthPerStudent * rate / 1000000

/-- `a` makes a greater tax effort than `b` and has less to spend. Spending
stands in here for the "educational resources available". -/
def inverted (a b : District) : Bool := b.rate < a.rate && a.spendPerStudent < b.spendPerStudent

/-- Among these districts, none taxes more and spends less than another: the
pattern Edgewood described as taxing "high merely to spend low" is absent.
Neither a pass nor a fail decides art. VII, § 1 (see the module doc). -/
def noInversion (ds : List District) : Bool :=
  ds.all fun a => ds.all fun b => !inverted a b

/-- § 32 has not been amended since it was added, which the dated rules test. -/
def versioned : List (Code × String) := [(.CN, "1.32")]

def cites : List (Code × String) := [(.CN, "1.32"), (.CN, "7.1")]

#guard citesExist cites

/-! ## 3. Statements and proofs -/

/-- (a) admits a man and a woman, in either order, and no other list of two. -/
theorem s32_a_pairs :
    s32_a [.man, .woman] = true ∧ s32_a [.woman, .man] = true ∧
    s32_a [.man, .man] = false ∧ s32_a [.woman, .woman] = false := by decide

/-- Whatever the number, a union of other than two is outside (a). -/
theorem s32_a_needs_two (p : List Sex) (h : s32_a p = true) : p.length = 2 := by
  simp only [s32_a, Bool.and_eq_true, beq_iff_eq] at h
  exact h.1

/-- **Read by its words alone, (b) forbids recognizing marriage itself**, which
(a) provides for. -/
theorem s32_b_readings :
    s32_b_literal { isMarriage := true } = true ∧ s32_b { isMarriage := true } = false := by decide

/-- **The words refuse a same-sex couple on 30 June 2017; they could not be
enforced to do so.** -/
theorem text_and_enforcement_part :
    textRefusesOn (date 2017 6 30) [.man, .man] = some true ∧
    mayRefuseOn (date 2017 6 30) [.man, .man] = some false := by decide

/-- The holding does not reach a union of three. -/
example : mayRefuseOn (date 2017 6 30) [.man, .woman, .woman] = some true := by decide
-- Before the holding: not decided for a same-sex couple.
example : mayRefuseOn (date 2014 1 1) [.woman, .woman] = none := by decide
-- Spending more in line with a higher rate is no inversion, though spending differs.
example : noInversion [{ rate := 4700, spendPerStudent := 5000 },
    { rate := 7450, spendPerStudent := 6000 }] = true := by decide
-- At the same rate, fourteen million dollars of wealth raises 700 times what twenty thousand does.
example : localYield 14000000 10000 = 700 * localYield 20000 10000 := by decide

namespace CaseLaw

/-- `noInversion` is a symptom, not the test. -/
def efficient : OpenQuestion where
  sections := [(.CN, "7.1")]
  question := "What does an 'efficient system of public free schools' require of the way they are \
    financed?"
  assumed := "Edgewood's direct and close correlation between tax effort and resources. It is \
    not computed; only whether some district taxes more and spends less is."

/-- `mayRefuseOn` before 26 June 2015. -/
def retroactivity : OpenQuestion where
  sections := [(.CN, "1.32")]
  question := "Does Obergefell make § 32 unenforceable as to conduct before 26 June 2015?"
  assumed := "Not answered here (`none`); Pidgeon expressed no view on it."

/-- `s32_b`, against `s32_b_literal`. -/
def similarStatus : OpenQuestion where
  sections := [(.CN, "1.32")]
  question := "What legal status is 'similar to marriage', and does § 32(b) reach marriage \
    itself?"
  assumed := "It does not reach marriage; similarity is a finding taken as given."

theorem retroactivity_settled : Settled retroactivity := sorry
theorem similarStatus_settled : Settled similarStatus := sorry

def efficient_ruling : Ruling efficient where
  citation := "Morath v. Texas Taxpayer & Student Fairness Coalition, 490 S.W.3d 826, 870 \
    (Tex. 2016)"
  opinion := 9823237
  court := .highest
  words := "Our basic framework for deciding this issue has not changed since Edgewood I, where \
    we held that “districts must have substantially equal access to similar revenues per pupil at \
    similar levels of tax effort.” ... Exact equality of funding among districts has never been \
    required ... The State’s duty to provide equal access to funding applies only to the amounts \
    necessary to provide for a general diffusion of knowledge."
  holding := "Financial efficiency: districts must have substantially equal access to similar \
    revenues per pupil at similar levels of tax effort. The equality is owed only for the money \
    needed to provide a general diffusion of knowledge; above that, districts may supplement with \
    local tax, and exact equality has never been required. The Court found the system then in \
    force financially efficient and said no single ratio or number settles the question, so the \
    definitions still compute no pass or fail: `noInversion` compares spending and is only a \
    symptom."
  changed := false
  currency := "Art. VII, § 1 has not been amended since it was adopted in 1876. The school \
    finance statutes have been rewritten since the opinion (H.B. 3 (2019) among others), which \
    changes what the standard is applied to, not the standard."

end CaseLaw

end TxLaw.Rules.CN.MarriageAndSchoolFinance
