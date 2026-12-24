import TxLaw.Rules.Core

/-!
# Education Code § 29.153: free prekindergarten, who is eligible and when a district must offer it

Written from the official text as downloaded (current through the 89th
Legislature, 2025), in three passes:

1. **Types** – the facts the section asks about.
2. **The text, clause by clause** – one definition per subdivision, named after
   it: `b1`…`b8` for (b)(1)–(8), `a_1Shall` for (a-1), `e_1` for (e-1), `d_2`
   for (d-2), and so on.
3. **Statements and proofs** – what follows from the text as written.

Ages are whole years, taken as given: § 29.153 names no date on which age is
measured. Exemption periods are whole school years. Money is in cents.
By (a)(1)–(2) "child" includes a stepchild and "parent" a stepparent: every
field below that speaks of a parent counts a stepparent too.

Things the text leaves open are stated, not settled quietly:

* (a-1) requires a class when 15 children "eligible under Subsection (b)" and
  at least four are identified; its next sentence counts "eligible children".
  Whether children eligible only by (e-1) or (f) count toward the first 15 is
  open (`continued_children_can_decide_the_duty`); `a_1Shall` counts only (b).
* (b)(5) "a member of the armed forces ... who was injured or killed": whether
  an injured parent must still be a member is open (`b5_readings_differ`);
  `b5` does not require it. On that reading (f)'s mention of (b)(5) adds
  nothing (`f_adds_nothing_for_b5`), which is the main textual argument the
  other way.
* (b)(7) "a person eligible for the Star of Texas Award as a peace officer":
  under Gov't Code §§ 3106.002–.004 a responder killed in the line of duty is
  not eligible; the next of kin is. `b7` follows those words
  (`b7_readings_differ`).
* (c) lets a class for children under four run half day; whether it may
  also run full day under § 29.153 is open (`c_readings_differ`):
  § 29.1531(a)(1) suggests the second half-day falls under that section instead. `c` permits it.
* (d-2) caps a grant at three school years and allows one renewal; whether
  the renewal is capped at three years too, uncapped, or counted against one
  three-year total is open (`d_2_three_readings`); `d_2` caps each term.

Not modelled: the Subchapter E-1 standards themselves ((c-1)); transportation
and funding ((c)); what the commissioner's determinations under (d)(1)–(2)
rest on; whether the conditions of (d) and (d-1) apply again on renewal, and
whether a district may apply anew after an exemption and its renewal end (the
text does not say); the content of the notice in (e) beyond its two languages;
the tuition bar in (a-1); the facility preconditions of (g), (g-1) and (h);
the waiver procedure of § 7.056 under (i); the Peace Officers' award to
federal officers (Gov't Code § 3106.002(a)(3)–(4)); how a class mixing three- and four-year-olds is run (each child is tested by
its own age). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.ED.PrekindergartenEligibility

/-! ## 1. Types -/

/-- The first responders named in (b)(7)(A)–(C). -/
inductive Responder where
  | peaceOfficer | firefighter | emsFirstResponder
  deriving DecidableEq, Repr

/-- What (b) asks about a child, at one moment. -/
structure Child where
  /-- Age in whole years. (b) "at least three years of age"; (a-1), (c). -/
  age : Nat
  /-- (b)(1): "unable to speak and comprehend the English language". -/
  noEnglish : Bool := false
  /-- (b)(2): "educationally disadvantaged". -/
  educationallyDisadvantaged : Bool := false
  /-- (b)(3): "homeless", wherever the child or a parent or guardian resides. -/
  homeless : Bool := false
  /-- (b)(4): a parent is an active duty member of the armed forces (state
  forces and reserves included) "ordered to active duty by proper authority". -/
  parentOrderedToActiveDuty : Bool := false
  /-- (b)(5): a parent who was a member was injured while serving on active duty. -/
  parentInjuredOnActiveDuty : Bool := false
  /-- (b)(5): a parent who was a member was killed while serving on active duty. -/
  parentKilledOnActiveDuty : Bool := false
  /-- (b)(5), only for the reading `b5Current`: the injured parent is still a member. -/
  parentStillMember : Bool := true
  /-- (b)(6)(A): "is or ever has been" in DFPS conservatorship following an
  adversary hearing under Family Code § 262.201. -/
  everDFPSConservatorship : Bool := false
  /-- (b)(6)(B): "is or ever has been" in foster care in another state or territory. -/
  everOutOfStateFosterCare : Bool := false
  /-- (b)(6)(B): "if the child resides in this state". -/
  residesInTexas : Bool := true
  /-- (b)(7): a parent's line of duty as a first responder, if any. -/
  parentResponder : Option Responder := none
  /-- (b)(7), with Gov't Code §§ 3106.002(a)(1), .003(a), .004(a): the parent
  was "seriously injured in the line of duty". -/
  parentResponderSeriouslyInjured : Bool := false
  /-- (b)(7), with §§ 3106.002(a)(2), .003(a), .004(a): the parent was
  "killed or sustain[ed] a fatal injury in the line of duty". -/
  parentResponderKilled : Bool := false
  /-- (b)(8): a parent is "employed as a classroom teacher at a public primary
  or secondary school in the school district that offers" the class. -/
  parentTeacherInDistrict : Bool := false
  deriving DecidableEq, Repr

/-- What (e-1) and (f) ask about the child's past. -/
structure History where
  /-- (e-1): the child as it was in the previous school year, if known. -/
  priorYear : Option Child := none
  /-- (e-1): the child "enrolls in a prekindergarten class" in that previous year. -/
  enrolledPriorYear : Bool := false
  /-- (f): the child as it was when it began a prekindergarten class; `none`
  if it has not begun one. -/
  atStart : Option Child := none
  /-- (f): the parent "leaves the armed forces, or is no longer on active
  duty, after the child begins a prekindergarten class". -/
  parentLeftAfterStart : Bool := false
  deriving DecidableEq, Repr

/-- The children a district identifies, each with its history. (a-1) -/
abbrev Roster := List (Child × History)

/-- How a class is operated. (c) -/
inductive Basis where
  | halfDay | fullDay
  deriving DecidableEq, Repr

/-- An application for an exemption under (d) and (d-1). -/
structure Application where
  /-- (d)(1): the commissioner determines the district "would be required to
  construct classroom facilities". -/
  wouldConstruct : Bool := false
  /-- (d)(2): implementing the section "would result in fewer eligible children being enrolled". -/
  fewerEnrolled : Bool := false
  /-- (d-1): partnership proposals solicited "in accordance with guidance provided by the agency". -/
  solicitedPartnerships : Bool := false
  /-- (d-1): submitted proposals "considered ... at a public meeting". -/
  consideredAtPublicMeeting : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (b)(1) -/
def b1 (c : Child) : Bool := c.noEnglish
/-- (b)(2) -/
def b2 (c : Child) : Bool := c.educationallyDisadvantaged
/-- (b)(3): "homeless, regardless of the residence of the child" or a parent or guardian -/
def b3 (c : Child) : Bool := c.homeless
/-- (b)(4): "the child of an active duty member ... who is ordered to active duty" -/
def b4 (c : Child) : Bool := c.parentOrderedToActiveDuty

/-- (b)(5): "the child of a member of the armed forces ... who was injured or
killed while serving on active duty". **A choice:** membership is read as of
the injury, so an injured parent who has since left still qualifies. A killed
parent cannot be a present member, which favours reading the phrase as past.
Against it: (f) says a (b)(5) child "remains eligible ... if the child's parent
leaves the armed forces", which presupposes that leaving would otherwise end
(b)(5) eligibility; on this reading (f)'s "or (5)" is surplusage
(`f_adds_nothing_for_b5`), which the canon against surplusage disfavours. See
`b5Current` and `CaseLaw.injuredParentMustStillServe`. -/
def b5 (c : Child) : Bool := c.parentInjuredOnActiveDuty || c.parentKilledOnActiveDuty

/-- The other reading of (b)(5): an injured parent must still be "a member". -/
def b5Current (c : Child) : Bool :=
  c.parentKilledOnActiveDuty || (c.parentInjuredOnActiveDuty && c.parentStillMember)

/-- (b)(6)(A): "is or ever has been in" DFPS conservatorship after a § 262.201 hearing -/
def b6A (c : Child) : Bool := c.everDFPSConservatorship
/-- (b)(6)(B): foster care in another state or territory, "if the child resides in this state" -/
def b6B (c : Child) : Bool := c.everOutOfStateFosterCare && c.residesInTexas
/-- (b)(6) -/
def b6 (c : Child) : Bool := b6A c || b6B c

/-- (b)(7)(A)–(C): "the child of a person eligible for the Star of Texas Award
as" a peace officer, firefighter or emergency medical first responder.
**A choice:** Gov't Code §§ 3106.002(a)(1), .003(a) and .004(a) make the
responder eligible only when "seriously injured"; when the responder is killed
the award goes to "the surviving next of kin", who is not eligible "as" a
responder. So this counts only an injured parent. See `b7Broad`. -/
def b7 (c : Child) : Bool := c.parentResponder.isSome && c.parentResponderSeriouslyInjured

/-- The broader reading of (b)(7): a parent killed in the line of duty counts too. -/
def b7Broad (c : Child) : Bool :=
  c.parentResponder.isSome && (c.parentResponderSeriouslyInjured || c.parentResponderKilled)

/-- (b)(8) -/
def b8 (c : Child) : Bool := c.parentTeacherInDistrict

/-- (b): "at least three years of age and" one of (1)–(8). No upper age is stated. -/
def b (c : Child) : Bool :=
  3 ≤ c.age && (b1 c || b2 c || b3 c || b4 c || b5 c || b6 c || b7 c || b8 c)

/-- (e-1): "eligible ... under Subsection (b) at the age of three and enrolls
in a prekindergarten class at the age of three" — the child "remains eligible
... for the following school year", which is the current one here. -/
def e_1 (h : History) : Bool :=
  match h.priorYear with
  | some p => p.age == 3 && b p && h.enrolledPriorYear
  | none => false

/-- (f): eligible under (b)(4) or (5) when the class began, and the parent left
"after the child begins a prekindergarten class". -/
def f (h : History) : Bool :=
  match h.atStart with
  | some s => 3 ≤ s.age && (b4 s || b5 s) && h.parentLeftAfterStart
  | none => false

/-- Eligible for enrollment now: under (b), or still eligible by (e-1) or (f). -/
def eligible (c : Child) (h : History) : Bool := b c || e_1 h || f h

/-- Children "eligible under Subsection (b) and ... at least four years of age". (a-1) -/
def countFourUnderB (r : Roster) : Nat := r.countP fun p => 4 ≤ p.1.age && b p.1

/-- "Eligible children who are at least three years of age", on any ground. (a-1) -/
def countThreeEligible (r : Roster) : Nat := r.countP fun p => 3 ≤ p.1.age && eligible p.1 p.2

/-- (a-1), first sentence: "A district shall offer prekindergarten classes if
the district identifies 15 or more children who are eligible under Subsection
(b) and are at least four". **A choice:** only (b) counts; children eligible
only by (e-1) or (f) do not. The words do not settle it: (e-1) and (f) speak
of a child eligible "under Subsection (b)" who "remains eligible", which can be
read as remaining eligible under (b). See `a_1ShallBroad`,
`continued_children_can_decide_the_duty`, `CaseLaw.continuedChildrenCount`.
`exemptFromA1`: the district holds an exemption under (d), still running, "from
the application of all or any part of this section" that covers this duty. -/
def a_1Shall (r : Roster) (exemptFromA1 : Bool := false) : Bool :=
  !exemptFromA1 && 15 ≤ countFourUnderB r

/-- The other reading of (a-1)'s first sentence: (e-1) and (f) children count. -/
def a_1ShallBroad (r : Roster) (exemptFromA1 : Bool := false) : Bool :=
  !exemptFromA1 && 15 ≤ r.countP fun p => 4 ≤ p.1.age && eligible p.1 p.2

/-- (a-1), second sentence: a district "may offer" classes if it "identifies 15
or more eligible children who are at least three". **A choice:** "eligible" is
unqualified here, and (e-1) and (f) say their children "remain[s] eligible for
enrollment", so they are counted. See `CaseLaw.continuedChildrenCount`. -/
def a_1May (r : Roster) : Bool := 15 ≤ countThreeEligible r

/-- (c): a class "may be operated on a half-day basis for children under four
... and shall be operated on a full-day basis for children who are at least
four", unless the district is exempt from that part under (d). **A choice:**
"may" is read as permission only, so a § 29.153 class for children under four
may run half day or full day. § 29.1531(a)(1) points the other way: it lets a
district offer, by tuition or district funds, "an additional half-day" to
children eligible under § 29.153 and under four, which suggests the § 29.153
class itself is a half day and any second half-day falls under § 29.1531,
outside (a-1)'s tuition bar. See `cHalfDayOnly`, `c_readings_differ`,
`CaseLaw.fullDayUnderFour`. -/
def c (age : Nat) (basis : Basis) (exemptFromC : Bool) : Bool :=
  if 4 ≤ age then basis == .fullDay || exemptFromC else true

/-- The other reading of (c), with § 29.1531(a)(1): a § 29.153 class for
children under four is a half-day class. -/
def cHalfDayOnly (age : Nat) (basis : Basis) (exemptFromC : Bool) : Bool :=
  if 4 ≤ age then basis == .fullDay || exemptFromC else basis == .halfDay || exemptFromC

/-- (c-1): a class for children at least four "must comply with" the Subchapter
E-1 standards, unless exempt under (d). -/
def c_1 (age : Nat) (meetsE1 exemptFromE1 : Bool) : Bool :=
  !(4 ≤ age) || meetsE1 || exemptFromE1

/-- (d)(1) -/
def d1 (x : Application) : Bool := x.wouldConstruct
/-- (d)(2) -/
def d2 (x : Application) : Bool := x.fewerEnrolled
/-- (d-1): "may not receive an exemption ... unless" it solicited partnership
proposals and "considered submitted proposals at a public meeting". -/
def d_1 (x : Application) : Bool := x.solicitedPartnerships && x.consideredAtPublicMeeting

/-- (d-2): "may not be granted for a period longer than three school years and
may be renewed only once". `terms` lists the school years of the grant and
each renewal, first grant first; it must be nonempty and each term at least one
school year, since a grant of no years is no grant. **A choice:** a renewal is
itself held to three school years. The text is open to two other readings: the
three-year limit governs only the original grant (`d_2FirstOnly`), or "an
exemption ... may not be granted for a period longer than three school years"
caps the whole exemption, renewal included (`d_2Total`). See
`d_2_three_readings` and `CaseLaw.renewalTermCapped`. -/
def d_2 (terms : List Nat) : Bool :=
  terms != [] && terms.length ≤ 2 && terms.all (fun t => 1 ≤ t && t ≤ 3)

/-- (d-2) read as capping only the original grant; the renewal is unlimited. -/
def d_2FirstOnly (terms : List Nat) : Bool :=
  terms.length ≤ 2 && terms.all (1 ≤ ·) &&
    match terms with
    | t :: _ => t ≤ 3
    | [] => false

/-- (d-2) read as capping the whole exemption, renewal included, at three. -/
def d_2Total (terms : List Nat) : Bool :=
  terms != [] && terms.length ≤ 2 && terms.all (1 ≤ ·) && terms.sum ≤ 3

/-- (d): "the commissioner shall exempt" on application if (d)(1) or (d)(2) is
determined, "Subject to Subsections (d-1) and (d-2)". -/
def d (x : Application) (terms : List Nat) : Bool := (d1 x || d2 x) && d_1 x && d_2 terms

/-- (e): a notice system that "must include public notices issued in English and Spanish". -/
def e (hasSystem english spanish : Bool) : Bool := hasSystem && english && spanish

/-- (i): the private partner receives "not less than 85 percent" of the funding
the district receives for the student, unless the commissioner waives it. -/
def i (providerCents districtCents : Cents) (waived : Bool) : Bool :=
  waived || 85 * districtCents ≤ 100 * providerCents

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.ED, "29.153"), (.ED, "29.1531"), (.ED, "29.1532"), (.ED, "7.056"), (.ED, "25.001"),
   (.FA, "262.201"), (.GV, "3106.002"), (.GV, "3106.003"), (.GV, "3106.004")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- Under three, no child is eligible under (b), whatever the categories. -/
theorem b_needs_three (ch : Child) (h : ch.age < 3) : b ch = false := by
  simp only [b]
  have : ¬ 3 ≤ ch.age := by omega
  simp [this]

/-- Eligibility under (b) never ends by growing older: the only age test is a floor. -/
theorem b_monotone_in_age (ch : Child) (a : Nat) (hb : b ch = true) (ha : ch.age ≤ a) :
    b { ch with age := a } = true := by
  simp only [b, Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨by omega, hb.2⟩

/-- **(b) states no upper age.** An eight-year-old who is educationally
disadvantaged meets its words; any limit must come from elsewhere. -/
theorem b_sets_no_upper_age : b { age := 8, educationallyDisadvantaged := true } = true := by
  decide

/-- Each category of (b) suffices alone for a three-year-old. -/
example : b { age := 3, noEnglish := true } ∧ b { age := 3, homeless := true } ∧
    b { age := 3, parentOrderedToActiveDuty := true } ∧
    b { age := 3, everOutOfStateFosterCare := true } ∧
    b { age := 3, parentTeacherInDistrict := true } := by decide

/-- (b)(6)(B) reaches out-of-state foster care only if the child lives here. -/
example : b { age := 3, everOutOfStateFosterCare := true, residesInTexas := false } = false := by
  decide

/-- A duty to offer is always a permission: every child counted under the
first sentence of (a-1) is counted under the second. -/
theorem shall_implies_may (r : Roster) (h : a_1Shall r = true) : a_1May r = true := by
  simp only [a_1Shall, a_1May, Bool.not_false, Bool.true_and, decide_eq_true_eq] at *
  have : countFourUnderB r ≤ countThreeEligible r := by
    apply List.countP_mono_left
    intro x _ hx
    simp only [eligible, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at *
    exact ⟨by omega, Or.inl (Or.inl hx.2)⟩
  omega

/-- Identifying another child never removes the duty. -/
theorem shall_monotone (r : Roster) (x : Child × History) (h : a_1Shall r = true) :
    a_1Shall (r ++ [x]) = true := by
  simp only [a_1Shall, Bool.not_false, Bool.true_and, decide_eq_true_eq] at *
  have : countFourUnderB r ≤ countFourUnderB (r ++ [x]) := by
    simp [countFourUnderB, List.countP_append]
  omega

/-- A four-year-old who is educationally disadvantaged, with no history. -/
def disadvantagedFour : Child × History := ({ age := 4, educationallyDisadvantaged := true }, {})

/-- The 15-child line: 14 such children oblige nothing, 15 oblige a class. -/
theorem fifteen_is_the_line :
    a_1Shall (List.replicate 14 disadvantagedFour) = false ∧
    a_1Shall (List.replicate 15 disadvantagedFour) = true := by decide

/-- (d): a district exempt from (a-1) has no duty, however many children it
identifies. -/
theorem exempt_district_no_duty (r : Roster) :
    a_1Shall r true = false ∧ a_1ShallBroad r true = false := ⟨rfl, rfl⟩

-- Fifteen eligible four-year-olds, and a district holding an exemption from (a-1): no duty.
#guard d { wouldConstruct := true, solicitedPartnerships := true,
           consideredAtPublicMeeting := true } [3] &&
  !a_1Shall (List.replicate 15 disadvantagedFour) (exemptFromA1 := true)

/-- Permission without duty: 14 eligible four-year-olds and one eligible
three-year-old let a district offer classes but do not require it. -/
theorem may_without_shall :
    let r : Roster := List.replicate 14 disadvantagedFour ++ [({ age := 3, homeless := true }, ({} : History))]
    a_1May r = true ∧ a_1Shall r = false := by decide

/-- A four-year-old who now speaks English, eligible last year at three under
(b)(1) and enrolled then: eligible this year only by (e-1). -/
def continuedFour : Child × History :=
  ({ age := 4 }, { priorYear := some { age := 3, noEnglish := true }, enrolledPriorYear := true })

/-- (e-1) does work (b) cannot: `continuedFour` is eligible, though not under (b). -/
theorem e_1_carries_over :
    b continuedFour.1 = false ∧ eligible continuedFour.1 continuedFour.2 = true := by decide

/-- (e-1) needs enrollment at three: without it, the same child is not eligible. -/
theorem e_1_needs_enrollment :
    eligible { age := 4 } { priorYear := some { age := 3, noEnglish := true } } = false := by
  decide

/-- **Whether (e-1) and (f) children count toward the duty decides it.** With
14 (b)-eligible four-year-olds and `continuedFour`, the words "eligible under
Subsection (b)" impose no duty; counting every eligible child does. -/
theorem continued_children_can_decide_the_duty :
    let r := List.replicate 14 disadvantagedFour ++ [continuedFour]
    a_1Shall r = false ∧ a_1ShallBroad r = true ∧ a_1May r = true := by decide

/-- (f) turns on timing. A child (b)(4)-eligible at three keeps eligibility at
four if the parent left after the class began; not if the parent left before
the child's first class (begun at four, with no active duty by then), even
though the child was (b)(4)-eligible the year before. -/
theorem f_turns_on_timing :
    eligible { age := 4 }
      { atStart := (some { age := 3, parentOrderedToActiveDuty := true }),
        parentLeftAfterStart := true } = true ∧
    eligible { age := 4 }
      { priorYear := some { age := 3, parentOrderedToActiveDuty := true },
        enrolledPriorYear := false, atStart := some { age := 4 },
        parentLeftAfterStart := false } = false := by decide

/-- **(b)(5) read two ways.** A parent injured on active duty and since
discharged qualifies on the past reading and not on the present one. -/
theorem b5_readings_differ :
    let ch : Child := { age := 3, parentInjuredOnActiveDuty := true, parentStillMember := false }
    b5 ch = true ∧ b5Current ch = false := by decide

/-- On the past reading (`b5`), (f) adds nothing for (b)(5): whenever (f)
keeps a child eligible who was not (b)(4)-eligible when the class began, the
child is eligible under (b) now anyway, so (f) never decides eligibility. An
injury or death on active duty does not undo itself; that the facts carry over
to `now` is not in the structure and is assumed here, as is that the child
has not grown younger. -/
theorem f_adds_nothing_for_b5 (now : Child) (h : History) (s : Child)
    (hstart : h.atStart = some s) (h4 : b4 s = false) (hf : f h = true)
    (hage : s.age ≤ now.age)
    (hinj : s.parentInjuredOnActiveDuty = true → now.parentInjuredOnActiveDuty = true)
    (hkill : s.parentKilledOnActiveDuty = true → now.parentKilledOnActiveDuty = true) :
    b now = true ∧ eligible now h = b now := by
  simp only [f, hstart, h4, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq] at hf
  obtain ⟨⟨h3, h5⟩, _⟩ := hf
  simp only [b5, Bool.or_eq_true] at h5
  have hb : b now = true := by
    simp only [b, b5, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]
    refine ⟨by omega, ?_⟩
    rcases h5 with h | h
    · simp [hinj h]
    · simp [hkill h]
  exact ⟨hb, by simp [eligible, hb]⟩

/-- **(b)(7) read two ways.** The child of a firefighter killed in the line of
duty is outside the words "a person eligible ... as a firefighter" and inside
the broader reading. -/
theorem b7_readings_differ :
    let ch : Child := { age := 3, parentResponder := some .firefighter, parentResponderKilled := true }
    b ch = false ∧ b7Broad ch = true := by decide

/-- (c): half day is allowed exactly for children under four, absent an exemption. -/
theorem half_day_only_under_four (age : Nat) : c age .halfDay false = true ↔ age < 4 := by
  unfold c
  split <;> simp <;> omega

/-- **(c) read two ways.** A full-day class for a three-year-old, with no
exemption, is allowed by `c` and not by `cHalfDayOnly`; the two agree at four. -/
theorem c_readings_differ :
    c 3 .fullDay false = true ∧ cHalfDayOnly 3 .fullDay false = false ∧
    ∀ basis ex, c 4 basis ex = cHalfDayOnly 4 basis ex := by
  refine ⟨by decide, by decide, ?_⟩
  intro basis ex
  simp [c, cHalfDayOnly]

/-- **Six school years at most.** A grant and its one renewal, each held to
three school years, cover no more than six. -/
theorem six_year_cap (terms : List Nat) (h : d_2 terms = true) : terms.sum ≤ 6 := by
  match terms, h with
  | [], h => simp [d_2] at h
  | [_], h => simp_all [d_2] <;> omega
  | [_, _], h => simp_all [d_2] <;> omega
  | _ :: _ :: _ :: _, h => simp_all [d_2] <;> omega

/-- The cap is reached by three years renewed for three. -/
example : d_2 [3, 3] = true ∧ [3, 3].sum = 6 := by decide

/-- No four-year grant, no second renewal, and no empty or zero-year grant. -/
example : d_2 [4] = false ∧ d_2 [1, 1, 1] = false ∧ d_2 [] = false ∧ d_2 [0] = false := by
  decide

/-- **(d-2) read three ways.** Three years renewed for three passes `d_2` and
fails the total cap; three renewed for four passes only the first-grant-only
reading. -/
theorem d_2_three_readings :
    (d_2 [3, 3] = true ∧ d_2Total [3, 3] = false) ∧
    (d_2 [3, 4] = false ∧ d_2FirstOnly [3, 4] = true) ∧
    (d_2Total [2, 1] = true ∧ d_2 [2, 1] = true) := by decide

/-- (d-1) is a real limit on (d): grounds under (d)(1) without the partnership
solicitation earn no exemption. -/
example : d { wouldConstruct := true } [3] = false ∧
    d { wouldConstruct := true, solicitedPartnerships := true,
        consideredAtPublicMeeting := true } [3] = true := by decide

/-- (i), worked: where the district receives $10,000 for a student, $8,500 to
the provider complies and $8,499.99 does not. -/
example : i 8_500_00 10_000_00 false = true ∧ i 8_499_99 10_000_00 false = false := by decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `a_1Shall` (against `a_1ShallBroad`); `continued_children_can_decide_the_duty`. -/
def continuedChildrenCount : OpenQuestion where
  sections := [(.ED, "29.153")]
  question := "Do children eligible only because of § 29.153(e-1) or (f) count toward the \
    15 children 'eligible under Subsection (b)' that require a district to offer \
    prekindergarten under (a-1)?"
  assumed := "No: only children meeting (b) count toward the duty (`a_1Shall`); every \
    eligible child, (e-1) and (f) children included, counts toward the permission \
    (`a_1May`)."

/-- `b5` (against `b5Current`); `b5_readings_differ`, `f_adds_nothing_for_b5`. -/
def injuredParentMustStillServe : OpenQuestion where
  sections := [(.ED, "29.153")]
  question := "Under § 29.153(b)(5), must a parent injured while serving on active duty \
    still be a member of the armed forces for the child to be eligible?"
  assumed := "No: membership is read as of the injury (`b5`). This makes (f)'s reference \
    to (b)(5) surplusage (`f_adds_nothing_for_b5`), the main textual argument for \
    requiring present membership (`b5Current`)."

/-- `b7` (against `b7Broad`); `b7_readings_differ`. -/
def killedResponderCounts : OpenQuestion where
  sections := [(.ED, "29.153"), (.GV, "3106.002"), (.GV, "3106.003"), (.GV, "3106.004")]
  question := "Is the child of a peace officer, firefighter or emergency medical first \
    responder killed in the line of duty 'the child of a person eligible for the Star of \
    Texas Award as' such a responder under § 29.153(b)(7), when Gov't Code ch. 3106 makes \
    the next of kin, not the responder, eligible in that case?"
  assumed := "No: only a seriously injured responder parent counts (`b7`)."

/-- `d_2`, `six_year_cap`. -/
def renewalTermCapped : OpenQuestion where
  sections := [(.ED, "29.153")]
  question := "Under § 29.153(d-2), is the one renewal also limited to three school \
    years, does the three-year limit govern only the original grant, or does it cap \
    the whole exemption, renewal included, at three school years?"
  assumed := "Each of the grant and the renewal is limited to three school years (`d_2`), \
    so six in all (`six_year_cap`); not `d_2FirstOnly` or `d_2Total`."

/-- `c` (against `cHalfDayOnly`); `c_readings_differ`. -/
def fullDayUnderFour : OpenQuestion where
  sections := [(.ED, "29.153"), (.ED, "29.1531")]
  question := "May a free § 29.153 prekindergarten class for children under four run on a \
    full-day basis, given (c)'s 'may be operated on a half-day basis' and § 29.1531(a)(1)'s \
    'additional half-day' for those children on tuition or district funds?"
  assumed := "Yes: (c)'s 'may' is permissive, so half day or full day is allowed (`c`)."

theorem continuedChildrenCount_settled : Settled continuedChildrenCount := sorry
theorem injuredParentMustStillServe_settled : Settled injuredParentMustStillServe := sorry
theorem killedResponderCounts_settled : Settled killedResponderCounts := sorry
theorem renewalTermCapped_settled : Settled renewalTermCapped := sorry
theorem fullDayUnderFour_settled : Settled fullDayUnderFour := sorry

end CaseLaw

end TxLaw.Rules.ED.PrekindergartenEligibility
