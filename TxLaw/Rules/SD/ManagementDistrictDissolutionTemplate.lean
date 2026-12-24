import TxLaw.Rules.Core

/-!
# Special District Local Laws Code § 3792.0901 against Local Government Code
# §§ 375.261–375.264: dissolving a municipal management district

§ 3792.0901 is a template: the same text stands in many management-district
chapters with the chapter number changed. This file reads it once, in chapter
3792 (Orchard Management District No. 1, § 3792.0101(5)), from the official
text as downloaded (current through 2025), and sets it beside the general law
it displaces: LG § 375.261 (board vote), § 375.262 (owners' petition) and
§ 375.264 (limits on a district with debt). It also reads what (d) does *not*
displace: § 375.263 (municipal ordinance) and § 375.2621 (time to consider a
petition), which reach the district through § 3792.0107 ("Except as otherwise
provided by this chapter, Chapter 375 ... applies"), and § 3792.0109 (the
chapter prevails over conflicting general law).

The usual three parts: types, the text clause by clause, statements and proofs.
Money is in cents; surface area in any one unit. A share "66 percent or more"
is tested as `100 * signed ≥ 66 * total`, and "at least two-thirds" as
`3 * signed ≥ 2 * total`, so no division is needed.

What follows from the words:

* The thresholds differ, and neither is weaker: a 66.5% petition meets
  § 3792.0901(a)(1) but not § 375.262 (`sixty_six_and_a_half_percent`); but
  § 375.262 counts property "subject to assessment **or taxation**", so it can
  be met by a petition that fails (a)(1) (`neither_threshold_is_weaker`). On
  one base, two-thirds always meets 66% (`two_thirds_meets_66`). The conflict
  is no puzzle: § 3792.0901(d) says in terms that § 375.262 does not apply, and
  § 3792.0109 and Gov't Code § 311.026(b) point the same way. Recorded as the
  rule the file follows, not as a defect and not as a question for case law.
* (a)(2) adds a surface-area route the general law lacks (`area_route_is_new`).
* The bars of (c) are wider than § 375.264(a)'s single bonded-debt bar
  (`special_bars_contain_general`, `special_bars_strictly_wider`), so the board
  can dissolve by vote in fewer cases than under § 375.261
  (`board_vote_narrower`).
* (c) bars only dissolution "by its board under Subsection (a) or (b)". LG
  § 375.263 (municipal ordinance) is not displaced by (d) and is not barred by
  (c) (`barred`, `ordinance_route_survives_bars`).
* On facts where § 375.264(b) would keep the district alive "solely for the
  purposes of winding up", both laws bar dissolution; § 3792.0901 has no
  winding-up duty to add (`general_law_adds_wind_up_on_same_facts`).

One point the text leaves open, stated rather than settled quietly:

* (c)(3)'s escape — "unless the district contracts with another person for the
  ownership, operation, or maintenance" — can be read as any one such contract,
  or a contract for each function the district performs (`c3_two_readings`).

A gap in coverage, not an ambiguity: LG § 375.2621 (consider within 60 days; no
assessment-secured bonds once the petition is confirmed) is not named in (d),
but both of its sentences are tied to "a petition for dissolution under Section
375.262" and to confirmation "under Section 375.262", and (d) makes § 375.262
inapplicable to the district. A petition under § 3792.0901(a) is not a petition
under § 375.262, so § 375.2621 does not reach it, and nothing read here sets a
time within which the board must act on an (a) petition.

Not modelled: how many votes make a "majority vote" (taken as a fact); what
property is "subject to assessment" or "exempt from assessment", and how roads
and other public areas are measured (taken as given totals); co-owned property;
the date at which "the most recent certified county property tax rolls" are
read; when bonded indebtedness is "repaid or defeased in accordance with the
order or resolution" (one flag); what happens after dissolution; the effects of
a municipal ordinance under § 375.263(b) and § 43.075. This is a reading aid,
not legal advice.
-/

namespace TxLaw.Rules.SD.ManagementDistrictDissolutionTemplate

/-! ## 1. Types -/

/-- An owners' petition for dissolution, measured on "the most recent certified
county property tax rolls". -/
structure Petition where
  /-- "written petition". § 3792.0901(a); LG § 375.262. -/
  written : Bool := true
  /-- "filed with the board". § 3792.0901(a); LG § 375.262. -/
  filed : Bool := true
  /-- Assessed value, in cents, of the petitioners' property "subject to
  assessment by the district". § 3792.0901(a)(1). -/
  signedAssessable : Nat := 0
  /-- Assessed value, in cents, of all property "subject to assessment by the
  district". § 3792.0901(a)(1). -/
  totalAssessable : Nat := 0
  /-- Assessed value, in cents, of the petitioners' property subject to
  taxation but not to assessment. Counted only by LG § 375.262 ("subject to
  assessment or taxation"). -/
  signedTaxOnly : Nat := 0
  /-- Assessed value, in cents, of all property subject to taxation but not to
  assessment. LG § 375.262. -/
  totalTaxOnly : Nat := 0
  /-- Surface area owned by the petitioners, after the exclusions of
  § 3792.0901(a)(2). -/
  signedArea : Nat := 0
  /-- Surface area of the district, "excluding roads, streets, highways,
  utility rights-of-way, other public areas, and other property exempt from
  assessment". § 3792.0901(a)(2). -/
  totalArea : Nat := 0
  deriving DecidableEq, Repr

/-- The district's position when dissolution is considered. -/
structure District where
  /-- "has any outstanding bonded indebtedness" not yet "repaid or defeased in
  accordance with the order or resolution authorizing the issuance of the
  bonds". § 3792.0901(c)(1); LG § 375.264(a). LG § 375.003(2) defines "Bond"
  as "any type of interest-bearing obligation", including a "lease, contract",
  so an interest-bearing contract may set this flag and `unpaidContract`
  together. -/
  bondsOutstanding : Bool := false
  /-- Some of that bonded indebtedness is "secured by assessments". LG
  § 375.264(b). Meaningful only when `bondsOutstanding`. -/
  bondsSecuredByAssessments : Bool := false
  /-- Some of it is "secured by a source other than assessments". LG
  § 375.264(c). Meaningful only when `bondsOutstanding`. -/
  bondsSecuredOtherwise : Bool := false
  /-- "has a contractual obligation to pay money" not yet "fully paid in
  accordance with the contract". § 3792.0901(c)(2). An interest-bearing
  contract may also be a "Bond" (LG § 375.003(2)) and set `bondsOutstanding`;
  the two flags are independent only for a contract bearing no interest. -/
  unpaidContract : Bool := false
  /-- "owns" public works, facilities, or improvements. § 3792.0901(c)(3). -/
  owns : Bool := false
  /-- "operates" them. § 3792.0901(c)(3). -/
  operates : Bool := false
  /-- "maintains" them. § 3792.0901(c)(3). -/
  maintains : Bool := false
  /-- "contracts with another person for the ownership" of them. (c)(3). -/
  contractOwnership : Bool := false
  /-- "contracts with another person for the ... operation" of them. (c)(3). -/
  contractOperation : Bool := false
  /-- "contracts with another person for the ... maintenance" of them. (c)(3). -/
  contractMaintenance : Bool := false
  deriving DecidableEq, Repr

/-- A municipality's vote under LG § 375.263(a). -/
structure Ordinance where
  /-- The district is "wholly located" in the municipality. § 375.263(a). -/
  whollyWithin : Bool := false
  /-- Members of the governing body. § 375.263(a). -/
  membership : Nat := 0
  /-- Members voting for the ordinance. § 375.263(a). -/
  ayes : Nat := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- A written petition filed with the board: common to (a) and LG § 375.262. -/
def filedPetition (p : Petition) : Bool := p.written && p.filed

/-- § 3792.0901(a)(1): owners of "66 percent or more of the assessed value of
the property subject to assessment by the district". **A choice (modelling
only):** the base must be positive, so that a petition with nothing to measure
against is not "66 percent" of zero. Applied alike to (a)(2) and `lg262`; it
decides no question a real district raises. -/
def a1 (p : Petition) : Bool :=
  filedPetition p && 0 < p.totalAssessable && 66 * p.totalAssessable ≤ 100 * p.signedAssessable

/-- § 3792.0901(a)(2): owners of "66 percent or more of the surface area of the
district", after the listed exclusions. -/
def a2 (p : Petition) : Bool :=
  filedPetition p && 0 < p.totalArea && 66 * p.totalArea ≤ 100 * p.signedArea

/-- § 3792.0901(a): "The board shall dissolve the district on written petition"
meeting (a)(1) or (a)(2). -/
def a (p : Petition) : Bool := a1 p || a2 p

/-- § 3792.0901(b): "The board by majority vote may dissolve the district at
any time." Whether the vote is a majority is taken as a fact. -/
def b (majorityVote : Bool) : Bool := majorityVote

/-- § 3792.0901(c)(1): "has any outstanding bonded indebtedness until that
bonded indebtedness has been repaid or defeased". -/
def c1 (d : District) : Bool := d.bondsOutstanding

/-- § 3792.0901(c)(2): "has a contractual obligation to pay money until that
obligation has been fully paid". -/
def c2 (d : District) : Bool := d.unpaidContract

/-- § 3792.0901(c)(3): "owns, operates, or maintains public works, facilities,
or improvements unless the district contracts with another person for the
ownership, operation, or maintenance". **A choice:** the escape needs a
contract for *each* function the district performs; a contract for one of them
does not clear the others. The parallel "owns, operates, or maintains ...
ownership, operation, or maintenance" suggests the match; the other reading is
`c3Any`, and `c3_two_readings` shows they differ. -/
def c3 (d : District) : Bool :=
  (d.owns && !d.contractOwnership) || (d.operates && !d.contractOperation)
    || (d.maintains && !d.contractMaintenance)

/-- The other reading of (c)(3): any one contract "for the ownership,
operation, or maintenance" clears the bar. -/
def c3Any (d : District) : Bool :=
  (d.owns || d.operates || d.maintains)
    && !(d.contractOwnership || d.contractOperation || d.contractMaintenance)

/-- § 3792.0901(c): "The district may not be dissolved by its board under
Subsection (a) or (b) if" any of (c)(1)–(3). -/
def c (d : District) : Bool := c1 d || c2 d || c3 d

/-- (a) read with (c): the board must dissolve on a sufficient petition unless
barred. (c) names (a) expressly, so it limits the "shall" of (a). -/
def mustDissolve (p : Petition) (d : District) : Bool := a p && !c d

/-- (b) read with (c): the board may dissolve by majority vote unless barred. -/
def boardMay (majorityVote : Bool) (d : District) : Bool := b majorityVote && !c d

/-! ### The general law, displaced by § 3792.0901(d) -/

/-- LG § 375.261: "the board of a district by majority vote may dissolve the
district at any time", "Except as limited by Section 375.264". -/
def lg261 (majorityVote : Bool) : Bool := majorityVote

/-- LG § 375.262: owners of "at least two-thirds of the assessed value of the
property subject to assessment or taxation by the district". **A choice
(modelling only):** property is split into that subject to assessment (counted
once, whether or not also taxed) and that subject only to taxation, and the
base is their sum: the plain reading of "or". Tax-only property can exist in a
district like this one, since assessments may be imposed "in all or any part of
the district" (§ 3792.0403(a)) while an operation and maintenance tax falls "on
taxable property in the district" (§ 3792.0502(a)).
`neither_threshold_is_weaker` depends on this split. -/
def lg262 (p : Petition) : Bool :=
  filedPetition p && 0 < p.totalAssessable + p.totalTaxOnly &&
    2 * (p.totalAssessable + p.totalTaxOnly) ≤ 3 * (p.signedAssessable + p.signedTaxOnly)

/-- LG § 375.264(a): no dissolution by the board under § 375.261 or after a
§ 375.262 petition "if the district has outstanding bonded indebtedness". -/
def lg264a (d : District) : Bool := d.bondsOutstanding

/-- LG § 375.264(b)–(c): after a § 375.262 petition is filed, a district with
outstanding bonded indebtedness secured by assessments "shall remain in
existence solely for the purposes of winding up", unless it also has bonded
indebtedness "secured by a source other than assessments". -/
def lg264bWindUp (petitionFiled : Bool) (d : District) : Bool :=
  petitionFiled && d.bondsOutstanding && d.bondsSecuredByAssessments
    && !d.bondsSecuredOtherwise

/-- LG §§ 375.262 and 375.264(a) together: the board must dissolve. -/
def generalMust (p : Petition) (d : District) : Bool := lg262 p && !lg264a d

/-- LG §§ 375.261 and 375.264(a) together: the board may dissolve. -/
def generalMay (majorityVote : Bool) (d : District) : Bool := lg261 majorityVote && !lg264a d

/-! ### What (d) leaves in place -/

/-- LG § 375.263(a): a municipality "in which a district is wholly located, by
a vote of not less than two-thirds of its membership, may adopt an ordinance
dissolving the district". Not named in § 3792.0901(d), and (c) bars only the
board. **A choice (modelling only):** the membership must be positive, as for
`a1`, so that no vote at all is not "two-thirds" of nothing. -/
def lg263 (o : Ordinance) : Bool :=
  o.whollyWithin && 0 < o.membership && 2 * o.membership ≤ 3 * o.ayes

/-- The three ways a district can be dissolved that this file reads. -/
inductive Route where
  /-- By its board on an owners' petition: § 3792.0901(a). -/
  | petition
  /-- By its board by majority vote: § 3792.0901(b). -/
  | boardVote
  /-- By municipal ordinance: LG § 375.263, reaching the district through
  § 3792.0107 and not named in § 3792.0901(d). -/
  | ordinance
  deriving DecidableEq, Repr

/-- § 3792.0901(c): "The district may not be dissolved **by its board under
Subsection (a) or (b)** if" any of (c)(1)–(3). The bar is applied to the two
board routes it names and to no other; § 375.263 dissolution is by the
municipality's governing body, not by the board. -/
def barred : Route → District → Bool
  | .petition, d => c d
  | .boardVote, d => c d
  | .ordinance, _ => false

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.SD, "3792.0901"), (.SD, "3792.0101"), (.SD, "3792.0107"), (.SD, "3792.0109"),
   (.LG, "375.003"), (.LG, "375.261"), (.LG, "375.262"), (.LG, "375.2621"),
   (.LG, "375.263"), (.LG, "375.264"), (.LG, "43.075"), (.GV, "311.021"), (.GV, "311.026"),
   (.SD, "3792.0102"), (.SD, "3792.0503"), (.SD, "3792.0504"), (.SD, "3792.0506"),
   (.SD, "3792.0403"), (.SD, "3792.0502")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- **66 percent is not two-thirds.** Owners of $665,000 of $1,000,000 in
assessable value (66.5%) compel dissolution under § 3792.0901(a)(1) but would
not under LG § 375.262. (d) resolves which governs: § 375.262 "do[es] not
apply to the district". -/
theorem sixty_six_and_a_half_percent :
    ∃ p : Petition, a1 p = true ∧ lg262 p = false :=
  ⟨{ signedAssessable := 665_000_00, totalAssessable := 1_000_000_00 }, by
    simp [a1, lg262, filedPetition]⟩

/-- On the same base, a petition that meets two-thirds also meets 66 percent:
on assessable value alone, the special rule is the easier one. -/
theorem two_thirds_meets_66 (p : Petition) (h₁ : p.signedTaxOnly = 0) (h₂ : p.totalTaxOnly = 0)
    (h : lg262 p = true) : a1 p = true := by
  simp [lg262, a1, h₁, h₂] at *
  exact ⟨h.1, by omega⟩

/-- **Neither threshold is weaker.** LG § 375.262 counts property "subject to
assessment or taxation"; § 3792.0901(a)(1) only property "subject to
assessment". Owners of 60% of the assessable value and all of $100 of
tax-only property make two-thirds of the general base but not 66% of the
special one. -/
theorem neither_threshold_is_weaker :
    (∃ p : Petition, a1 p = true ∧ lg262 p = false) ∧
    (∃ p : Petition, p.signedAssessable ≤ p.totalAssessable ∧ p.signedTaxOnly ≤ p.totalTaxOnly ∧
      lg262 p = true ∧ a1 p = false) :=
  ⟨sixty_six_and_a_half_percent,
   ⟨{ signedAssessable := 60_00, totalAssessable := 100_00,
      signedTaxOnly := 100_00, totalTaxOnly := 100_00 }, by
    simp [a1, lg262, filedPetition]⟩⟩

/-- **The surface-area route is new.** Owners of 70% of the net surface area
but 10% of the value compel dissolution under (a)(2); under LG § 375.262, which
counts only value, they would not. -/
theorem area_route_is_new :
    ∃ p : Petition, mustDissolve p {} = true ∧ generalMust p {} = false :=
  ⟨{ signedAssessable := 10_00, totalAssessable := 100_00, signedArea := 70, totalArea := 100 }, by
    simp [mustDissolve, a, a1, a2, c, c1, c2, c3, generalMust, lg262, lg264a, filedPetition]⟩

/-- More signatures never undo a sufficient petition: (a) is monotone in the
value and area the petitioners own. -/
theorem a_monotone (p : Petition) (v s : Nat) (h : a p = true) :
    a { p with signedAssessable := p.signedAssessable + v, signedArea := p.signedArea + s } = true := by
  simp only [a, a1, a2, filedPetition, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at *
  rcases h with ⟨⟨hf, hp⟩, hv⟩ | ⟨⟨hf, hp⟩, hv⟩
  · exact Or.inl ⟨⟨hf, hp⟩, by omega⟩
  · exact Or.inr ⟨⟨hf, hp⟩, by omega⟩

/-- Whatever LG § 375.264(a) bars, § 3792.0901(c) bars. A sanity check, true
by the shared encoding: (c)(1) repeats § 375.264(a)'s bonded-debt bar in nearly
the same words, and both read `bondsOutstanding`. One wording difference is not
modelled: § 375.264(a) bars dissolution "after a petition is filed under
Section 375.262", (c) dissolution "under Subsection (a)"; the model applies
both bars at the point the board would dissolve. -/
theorem special_bars_contain_general (d : District) (h : lg264a d = true) : c d = true := by
  simp_all [lg264a, c, c1]

/-- **The special bars are strictly wider.** A district with no bonds that
operates its own public works cannot be dissolved by its board under
§ 3792.0901(c)(3); LG § 375.264 would not have stopped it. ((c)(2) gives
another witness, an unpaid contract, provided it bears no interest: an
interest-bearing one may itself be a "Bond" under LG § 375.003(2).) -/
theorem special_bars_strictly_wider :
    ∃ d : District, c d = true ∧ lg264a d = false :=
  ⟨{ operates := true }, by decide⟩

/-- Hence the board can dissolve by vote in no more cases than under the
general law, and in some fewer. -/
theorem board_vote_narrower :
    (∀ (m : Bool) (d : District), boardMay m d = true → generalMay m d = true) ∧
    (∃ d : District, boardMay true d = false ∧ generalMay true d = true) := by
  refine ⟨fun m d h => ?_, ⟨{ operates := true }, by decide⟩⟩
  cases hb : d.bondsOutstanding <;>
    simp_all [boardMay, generalMay, b, lg261, lg264a, c, c1]

/-- A district that runs public works itself cannot be dissolved by its board,
however large the petition, until it contracts them out: (c)(3). -/
theorem unanimous_petition_barred_by_public_works :
    mustDissolve { signedAssessable := 100_00, totalAssessable := 100_00 } { operates := true }
      = false := by decide

/-- The (c)(3) escape is no escape from (c)(2): a district that contracts with
another person to operate its works, and has an unpaid contractual obligation
(for example, under that operating contract), remains barred. -/
theorem contracting_out_can_trade_one_bar_for_another :
    ∃ d : District, c3 d = false ∧ c d = true :=
  ⟨{ operates := true, contractOperation := true, unpaidContract := true }, by decide⟩

/-- **(c)(3) reads two ways.** A district that owns and maintains its works and
has contracted out only their maintenance: barred if a contract is needed for
each function (`c3`), not barred if any one contract will do (`c3Any`). -/
theorem c3_two_readings :
    ∃ d : District, c3 d = true ∧ c3Any d = false :=
  ⟨{ owns := true, maintains := true, contractMaintenance := true }, by decide⟩

/-- The readings differ even for a district that performs one function: one
that only owns its works but has contracted out their operation is barred under
`c3`, not under `c3Any`. -/
theorem c3_differs_on_one_function :
    ∃ d : District, (d.owns && !d.operates && !d.maintains) = true ∧ c3 d = true ∧ c3Any d = false :=
  ⟨{ owns := true, contractOperation := true }, by decide⟩

/-- The reading this file uses is never more lenient: whatever `c3Any` bars,
`c3` bars. -/
theorem c3Any_implies_c3 (d : District) (h : c3Any d = true) : c3 d = true := by
  cases ho : d.owns <;> cases hp : d.operates <;> cases hm : d.maintains <;>
    cases h1 : d.contractOwnership <;> cases h2 : d.contractOperation <;>
    cases h3 : d.contractMaintenance <;> simp_all [c3, c3Any]

/-- **The bars reach only the board.** A district with outstanding bonds is
barred from both board routes, yet a municipality in which it lies wholly can
still dissolve it by two-thirds of its membership under LG § 375.263, which
§ 3792.0901(d) leaves in place. The `barred .ordinance` part holds by
construction of `barred`; its substance is the textual reading recorded there
("by its board under Subsection (a) or (b)"). -/
theorem ordinance_route_survives_bars :
    ∃ (d : District) (o : Ordinance),
      barred .petition d = true ∧ barred .boardVote d = true ∧
      barred .ordinance d = false ∧ lg263 o = true :=
  ⟨{ bondsOutstanding := true }, { whollyWithin := true, membership := 9, ayes := 6 }, by decide⟩

/-- `barred` agrees with the board-route rules: on a sufficient petition the
board must dissolve exactly when the petition route is not barred. -/
theorem mustDissolve_iff_not_barred (p : Petition) (d : District) (h : a p = true) :
    mustDissolve p d = !barred .petition d := by
  simp [mustDissolve, barred, h]

/-- **Same outcome, different duties.** A sufficient petition (under both laws)
filed with a district whose only bonds are secured by assessments: both
§ 3792.0901(c)(1) and LG § 375.264(a) bar dissolution, so the two laws agree
on that outcome. They do not agree on what follows. Under the general law
§ 375.264(b) adds a duty to remain in existence "solely for the purposes of
winding up" and to use all available district money to wind up and to repay or
defease the bonds, and § 375.2621 makes the board consider the petition within
60 days and forbids assessment-secured bonds once it confirms the petition.
Observations from the printed text, not proved here: § 3792.0901 contains no
winding-up duty, (d) displaces § 375.264 entirely, and § 375.2621 reaches only a
§ 375.262 petition (see the header). -/
theorem general_law_adds_wind_up_on_same_facts :
    ∃ (p : Petition) (d : District), a p = true ∧ lg262 p = true ∧
      mustDissolve p d = false ∧ generalMust p d = false ∧ lg264bWindUp true d = true :=
  ⟨{ signedAssessable := 1, totalAssessable := 1 },
   { bondsOutstanding := true, bondsSecuredByAssessments := true }, by decide⟩

/-! ### Worked cases -/

-- Exactly 66% of assessable value suffices; one cent less of $1,000 does not.
example : a { signedAssessable := 660_00, totalAssessable := 1_000_00 } = true := by
  simp [a, a1, a2, filedPetition]
example : a { signedAssessable := 659_99, totalAssessable := 1_000_00 } = false := by
  simp [a, a1, a2, filedPetition]
-- An unwritten request is not a petition under (a), whatever its share.
example : a { written := false, signedAssessable := 1, totalAssessable := 1 } = false := by decide
-- No bonds, no unpaid contract, and the works it owns are under contract to another
-- person for their ownership: 80% of the net area compels dissolution.
example : mustDissolve { signedArea := 80, totalArea := 100 }
    { owns := true, contractOwnership := true } = true := by decide
-- A two-thirds municipal vote of a seven-member council needs five ayes.
example : lg263 { whollyWithin := true, membership := 7, ayes := 5 } = true := by decide
example : lg263 { whollyWithin := true, membership := 7, ayes := 4 } = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `c3`, `c3Any_implies_c3`, `unanimous_petition_barred_by_public_works`. -/
def contractForEachFunction : OpenQuestion where
  sections := [(.SD, "3792.0901")]
  question := "Under § 3792.0901(c)(3), when a district owns, operates, or maintains public \
    works, does a contract with another person for any one of ownership, operation, or \
    maintenance lift the bar, or must there be a contract for each function the district performs?"
  assumed := "A contract for each function the district performs (`c3`), not any one (`c3Any`)."

theorem contractForEachFunction_settled : Settled contractForEachFunction := sorry

end CaseLaw

end TxLaw.Rules.SD.ManagementDistrictDissolutionTemplate
