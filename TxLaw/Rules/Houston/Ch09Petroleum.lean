import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 9, Article IV: petroleum operations at IAH

Written from the printed code (Supplement No. 92; Chapter 9, Article IV as set
out by Ord. No. 02-1184), in three passes:

1. **Types** – an oil or gas operation on or near the IAH tract: what it does,
   distance to the nearest runway or structure on the tract, height, permits and
   approvals.
2. **The text, clause by clause** – the § 9-201 ban, the § 9-202 2,000-foot
   setback, the § 9-203 30-foot height limit, the § 9-204 lessee exception, the
   § 9-221 permit, the § 9-223 director-and-FAA approval, § 9-225 issuance and
   the separate hazard-zoning permit, and the § 9-226 ten-day appeal and
   thirty-day hearing.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **The permit sections point to reserved sections.** § 9-221 requires a
  permit for "the lands described in section 9-261", § 9-223 speaks of "the
  property described in section 9-261", and § 9-225(a) bars permits "contrary
  to the provisions of section 9-262". Sections 9-227 to 9-314 are reserved; the
  lands are described in § 9-201 and the setback is in § 9-202, sixty numbers
  lower (`permitRefsAreReserved`, checked against the parsed code; probably
  left over from an earlier numbering). Read as §§ 9-201 and 9-202. Read
  literally, § 9-221 requires a permit for no land at all
  (`literal_221_reaches_nothing`); the tract is not thereby opened, since
  § 9-201 still bars every listed activity on it "except as provided in this
  article", so the literal reading turns the permit scheme into a flat ban.
* **The lessee exception overrides the setback.** No structure of any kind
  may be within 2,000 feet of "any runway or other structure" on the tract
  (§ 9-202), but § 9-204 lets the city authorize its lessees to build or store
  "contrary to the provisions of this article" if there is no hazard
  (`lessee_exception_overrides_setback`). An express exception, limited to
  authorized lessees, to no hazard, and to constructing structures and storing:
  a lessee's drilling, producing, refining or processing is under the article
  like anyone's (`lessee_exception_only_builds_and_stores`). Not a defect.

The § 9-202 setback is measured from runways and structures on the tract, so it
reaches an operation just off the tract too. The city's own exemption is for
"constructions within such area" only.

Choices, each marked "**A choice:**" where made: "within 2,000 feet" includes
2,000 feet; "within ten days after receipt ... and not thereafter" counts the
tenth day; the setback reaches every activity, exploring included, and putting up
a structure on the tract needs the permit (`unlawful`).

Not modelled: the metes and bounds of § 9-201 (an input: on the tract or not);
the Chapter 31 rules and fees that §§ 9-205 and 9-224 adopt; the application
form (§ 9-222). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch09Petroleum

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Article IV cites no state statute; the state authority for enforcing a
municipal ordinance. -/
def cites : List (Code × String) := [(.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["9-201", "9-202", "9-203", "9-204", "9-221", "9-223", "9-225", "9-226"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-- §§ 9-261 and 9-262, which §§ 9-221, 9-223 and 9-225 cite, are not live
sections of the parsed code; §§ 9-201 and 9-202 are. -/
def permitRefsAreReserved : Bool :=
  let live (l : String) := TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l
  !live "9-261" && !live "9-262" && live "9-201" && live "9-202"

#guard permitRefsAreReserved

/-! ## 1. Types -/

/-- What is done: the § 9-201 acts ("explore for, drill for, mine, produce,
store, refine or process"), and putting up a structure, machinery or plant
(§§ 9-202, 9-204). -/
inductive Activity where
  | explore | drill | mine | produce | store | refine | process | construct
  deriving DecidableEq, Repr

/-- A proposed oil, gas or petroleum activity. -/
structure Operation where
  /-- on the § 9-201 tract -/
  onTract : Bool
  /-- by the city itself: "The provisions of this article shall not apply to
  constructions within such area by the city." -/
  byCity : Bool
  /-- feet to the nearest existing or platted runway or other structure on the
  tract -/
  feetToRunwayOrStructure : Nat
  /-- feet above existing ground level -/
  heightFeet : Nat
  hasPermit : Bool
  /-- § 9-204: a city lessee authorized by the city, without hazard -/
  authorizedLesseeNoHazard : Bool
  activity : Activity
  deriving DecidableEq, Repr

/-! ## 2. The text -/

/-- § 9-202: nothing "shall be located or carried on within 2,000 feet of any
runway or other structure ... nor within 2,000 feet of the proposed location".
**A choice:** "within" includes 2,000 feet. -/
def setbackOk (feet : Nat) : Bool := 2_000 < feet

/-- § 9-203: no permitted structure "of a height above the existing ground level
in excess of 30 feet". -/
def heightOk (feet : Nat) : Bool := feet ≤ 30

/-- § 9-201, last sentence: "The provisions of this article shall not apply to
constructions within such area by the city." Its drilling, storing or refining is
not a construction. -/
def cityExempt (o : Operation) : Bool := o.onTract && o.byCity && o.activity == .construct

/-- § 9-204: nothing prevents the city from authorizing its lessees of property
in the area "to construct structures or store petroleum products contrary to the
provisions of this article", without hazard. No other activity. -/
def lesseeExempt (o : Operation) : Bool :=
  o.onTract && o.authorizedLesseeNoHazard &&
    (o.activity == .construct || o.activity == .store)

/-- §§ 9-201, 9-202, 9-203, 9-221, read with §§ 9-261, 9-262 as §§ 9-201, 9-202:
an operation on the tract without a permit or above 30 feet, or one anywhere
within 2,000 feet of a runway or structure on the tract (§ 9-202), is unlawful,
unless the city's construction or a § 9-204 lessee's building or storing.
**A choice:** every `Activity` is reached, though § 9-202 lists "drilling
operations, structures, refineries, processing plants, machinery or storage tanks
or facilities" and not exploring as such, and § 9-221 lists the § 9-201 acts and
not constructing (§§ 9-203 and 9-225(a) do speak of permitted structures). -/
def unlawful (o : Operation) : Bool :=
  !cityExempt o && !lesseeExempt o &&
    ((o.onTract && (!o.hasPermit || !heightOk o.heightFeet)) ||
      !setbackOk o.feetToRunwayOrStructure)

/-- § 9-221 as printed: a permit for "the lands described in section 9-261",
which describes no land; so no operation is on those lands. -/
def onLands9261 (_o : Operation) : Bool := false

def unlawfulLiteral221 (o : Operation) : Bool := onLands9261 o && !o.hasPermit

/-- § 9-223: the director approves, after the FAA approves; on FAA approval the
director "shall issue the permit unless he finds that the proposed activity will
not be conducted in compliance with chapter 31 ... or that such activity would
interfere with or pose a potential hazard". § 9-225(a): never contrary to the
setback. -/
def mustIssue (faaApproved ch31Compliant hazard : Bool) (feet height : Nat) : Bool :=
  faaApproved && ch31Compliant && !hazard && setbackOk feet && heightOk height

/-- § 9-225(b): where a use is governed by both this article and the IAH hazard
zoning ordinance, "permits shall be required under both". -/
def permitsNeeded (underArticle underHazardZoning : Bool) : Nat :=
  (if underArticle then 1 else 0) + (if underHazardZoning then 1 else 0)

/-- § 9-226: the applicant "may, within ten days after receipt of such written
refusal, and not thereafter, file in writing his appeal"; the hearing date is
"not later than 30 days after receipt of such appeal by the city secretary". -/
def appealTimely (daysAfterRefusal : Nat) : Bool := daysAfterRefusal ≤ 10
def hearingTimely (daysAfterAppeal : Nat) : Bool := daysAfterAppeal ≤ 30

/-! ## 3. Statements and proofs -/

/-- Read literally, § 9-221 requires a permit for nothing. -/
theorem literal_221_reaches_nothing (o : Operation) : unlawfulLiteral221 o = false := rfl

/-- A permitted well 2,500 feet from any runway, 25 feet tall, is lawful; the
same well 2,000 feet away is not. -/
example : unlawful ⟨true, false, 2_500, 25, true, false, .drill⟩ = false := by decide
example : unlawful ⟨true, false, 2_000, 25, true, false, .drill⟩ = true := by decide

/-- A permit does not cure a 31-foot structure. -/
example : unlawful ⟨true, false, 3_000, 31, true, false, .construct⟩ = true := by decide

/-- § 9-202: a well just off the tract, 500 feet from a runway on it, is
unlawful; 2,500 feet away it needs no permit under this article. -/
example : unlawful ⟨false, false, 500, 25, false, false, .drill⟩ = true ∧
    unlawful ⟨false, false, 2_500, 25, false, false, .drill⟩ = false := by decide

/-- The city producing oil without a permit is not making a construction. -/
example : unlawful ⟨true, true, 1_000, 0, false, false, .produce⟩ = true := by decide

/-- § 9-204: an authorized city lessee may build inside the setback and above
30 feet without a permit. -/
theorem lessee_exception_overrides_setback :
    unlawful ⟨true, false, 100, 100, false, true, .construct⟩ = false := by decide

/-- For anything but constructing and storing, the authorization changes
nothing. -/
theorem lessee_exception_only_builds_and_stores (o : Operation)
    (hc : o.activity ≠ .construct) (hs : o.activity ≠ .store) :
    unlawful o = unlawful { o with authorizedLesseeNoHazard := false } := by
  have h : ∀ a, lesseeExempt { o with authorizedLesseeNoHazard := a } = false := by
    intro a; simp [lesseeExempt, hc, hs]
  have h' : lesseeExempt o = false := h o.authorizedLesseeNoHazard
  simp [unlawful, h', h false, cityExempt]

/-- So an authorized lessee drilling 100 feet from a runway without a permit is
unlawful. -/
example : unlawful ⟨true, false, 100, 0, false, true, .drill⟩ = true := by decide

/-- The city's own construction within the area is outside the article. -/
theorem city_construction_exempt (f h : Nat) (p l : Bool) :
    unlawful ⟨true, true, f, h, p, l, .construct⟩ = false := by simp [unlawful, cityExempt]

/-- Without FAA approval the director may not issue, whatever else is true. -/
theorem faa_approval_required (c h : Bool) (f ht : Nat) : mustIssue false c h f ht = false := by
  simp [mustIssue]

/-- An operation governed by both this article and the hazard zoning ordinance
needs two permits. -/
example : permitsNeeded true true = 2 := by decide

/-- An appeal filed on day 10 is timely; on day 11 it is not. -/
example : appealTimely 10 = true ∧ appealTimely 11 = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def renumberedReferences : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 9-221, 9-223, 9-225(a): are the references to §§ 9-261 and \
    9-262 (reserved) read as §§ 9-201 and 9-202, so that the permit requirement reaches the \
    IAH tract and the 2,000-foot setback binds the director?"
  assumed := "Yes (`unlawful`); the literal reading is stated in `literal_221_reaches_nothing`."

def activitiesReached : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 9-202, 9-221: does the 2,000-foot setback reach exploring, \
    which § 9-202 does not list, and does putting up a structure on the tract need the \
    permit, though § 9-221 does not name constructing?"
  assumed := "Yes to both (`unlawful`)."

theorem renumberedReferences_settled : Settled renumberedReferences := sorry
theorem activitiesReached_settled : Settled activitiesReached := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch09Petroleum
