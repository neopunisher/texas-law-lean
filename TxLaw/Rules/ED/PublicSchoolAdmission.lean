import TxLaw.Invalid

/-!
# Education Code § 25.001, and former § 21.031: who must be admitted to public school

Two texts.

* **Former § 21.031** (1975), as quoted in footnote 1 of Plyler v. Doe, 457 U.S.
  202 (1982): state funds, attendance and free admission only for children who
  are "citizens of the United States or legally admitted aliens". Plyler held
  that this limitation violates the Equal Protection Clause. The quoted words
  are read only for days between July 1977, when the Tyler district's policy
  under them began, and the decision; what the section said before and after is
  not on hand here.
* **§ 25.001** as it reads today (1995 recodification, amended many times):
  no condition of citizenship or immigration status at all
  (`today_ignores_status`).

Stated rather than settled quietly:
* former (a) reached children "under the age of 21", former (b) and (c)
  children "not over the age of 21" / "not over 21": a 21-year-old was to be
  admitted without the funding entitlement (`former_a_and_c_part_at_21`);
* § 25.001(a) says "at least five years of age", (b) "over five": whether a
  child who has just turned five is "over five" (`CaseLaw.overFive`);
* former § 21.031 did not define "legally admitted alien"; Tyler supplied its
  own definition (`tylerLegallyAdmitted`);
* § 25.001 has two subsections labelled (c-3).

Ages are whole years completed on 1 September of the school year. On that
count "over five" is read as "has completed five years" and "not over 21" as
"has completed no more than 21", which are not quite consistent: a child of five
and three months is "over five", but a person of 21 and three months is treated
as "not over 21" (`CaseLaw.overFive`). Not modelled:
§ 25.001(a)'s last sentence on prekindergarten, (b-1), (b-2), (c)–(c-3),
(e)–(j), proof of residency, and what "reside" means (§ 25.001(d) leaves it to
the board). Of (d), the three grounds on which the board need not admit are
modelled (`s25_001d_excepted`); that presence is not primarily for
extracurricular activities is part of the finding `separateResidence`. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Rules.ED.PublicSchoolAdmission

/-! ## 1. Types -/

/-- A person seeking admission: facts about them and their household. -/
structure Applicant where
  /-- Whole years completed on the first day of September. -/
  age : Nat
  /-- "a citizen of the United States". Former § 21.031 -/
  citizen : Bool := false
  /-- Holds documentation that they are lawfully in the United States. Read by
  former § 21.031 only. -/
  hasDocumentation : Bool := false
  /-- Is securing documentation from the Immigration Service, and the Service
  will state that they will be admitted. Tyler's definition only. -/
  inProcess : Bool := false
  /-- The child resides in the district. -/
  resides : Bool := true
  /-- A parent resides in the district. -/
  parentResides : Bool := true
  /-- The guardian or other person having lawful control resides in the district. -/
  guardianResides : Bool := false
  /-- That parent is a joint or sole managing or possessory conservator. § 25.001(b)(2) -/
  parentIsConservator : Bool := false
  /-- Has established a separate residence under (d). § 25.001(b)(4) -/
  separateResidence : Bool := false
  /-- "the person is homeless". § 25.001(b)(5) -/
  homeless : Bool := false
  /-- A foreign exchange student placed with a resident host family, no waiver. (b)(6) -/
  exchangeStudent : Bool := false
  /-- "resides at a residential facility located in the district". (b)(7) -/
  residentialFacility : Bool := false
  /-- Disabilities of minority removed. (b)(8) -/
  emancipated : Bool := false
  /-- A grandparent resides in the district and gives substantial after-school care. (b)(9) -/
  grandparentCare : Bool := false
  /-- Seeks admission "for the purpose of completing the requirements for a high
  school diploma". § 25.001(b), ages 21 to 25. -/
  seeksDiploma : Bool := false
  /-- Lives with a parent in a residence homestead partly in the district. (b)(10) -/
  homesteadStraddles : Bool := false
  /-- Conduct or misbehavior "within the preceding year" that resulted in removal
  to a disciplinary alternative education program or in expulsion. (d)(1) -/
  removedOrExpelledPastYear : Bool := false
  /-- "has engaged in delinquent conduct or conduct in need of supervision and is
  on probation or other conditional release for that conduct". (d)(2) -/
  delinquentOnProbation : Bool := false
  /-- "has been convicted of a criminal offense and is on probation or other
  conditional release". (d)(3) -/
  convictedOnProbation : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. Former § 21.031, clause by clause -/

/-- "citizens of the United States or legally admitted aliens". `legallyAdmitted`
is read as holding documentation; see `tylerLegallyAdmitted` for the district's
wider definition. -/
def citizenOrAdmitted (a : Applicant) : Bool := a.citizen || a.hasDocumentation

/-- The Tyler district's definition, not the statute's: documentation, "or a
person who is in the process of securing documentation" whom the Service states
will be admitted. -/
def tylerLegallyAdmitted (a : Applicant) : Bool := a.hasDocumentation || a.inProcess

/-- "over the age of five years and under the age of 21 years". Former (a) -/
def ageFormerA (n : Nat) : Bool := 5 ≤ n && n < 21

/-- "over the age of five years and not over the age of 21 years". Former (b), (c) -/
def ageFormerBC (n : Nat) : Bool := 5 ≤ n && n ≤ 21

/-- Former (b), (c): residence of the child, "his parent, guardian, or the person
having lawful control of him". -/
def residenceFormer (a : Applicant) : Bool := a.resides || a.parentResides || a.guardianResides

/-- Former § 21.031(a): "All children who are citizens of the United States or
legally admitted aliens and who are over the age of five years and under the age
of 21 years ... shall be entitled to the benefits of the Available School Fund". -/
def s21031a (a : Applicant) : Bool := citizenOrAdmitted a && ageFormerA a.age

/-- Former § 21.031(b): such a child "shall be permitted to attend the public
free schools of the district". -/
def s21031b (a : Applicant) : Bool := citizenOrAdmitted a && ageFormerBC a.age && residenceFormer a

/-- Former § 21.031(c): the board "shall admit into the public free schools of
the district free of tuition all persons who are either citizens ... or legally
admitted aliens" of age, with the residence. The text is silent on everyone
else: it neither requires nor forbids their exclusion or a fee. -/
def s21031c (a : Applicant) : Bool := citizenOrAdmitted a && ageFormerBC a.age && residenceFormer a

/-! ## 3. The holding -/

/-- Plyler v. Doe struck the limitation to citizens and legally admitted aliens
as it excludes children; the residence requirement was left (footnote 22). The
words were not carried into § 25.001 when Title 2 was recodified (effective
30 May 1995); whether an earlier act had already changed them was not checked,
so `repairedOn` is the latest day they can have stood. The target label carries "(former)" because today's § 21.031 is an
unrelated section (State Board for Educator Certification). -/
def plyler : Invalidation where
  target := (.ED, "21.031 (former)")
  provision := ", the limitation to \"citizens of the United States or legally admitted aliens\""
  citation := "Plyler v. Doe, 457 U.S. 202 (1982)"
  court := .scotus
  decided := date 1982 6 15
  facial := true
  words := "If the State is to deny a discrete group of innocent children the free public education that it offers to other children residing within its borders, that denial must be justified by a showing that it furthers some substantial state interest. No such showing was made here."
  holding := "Texas may not withhold funds for, or deny free enrollment to, children residing in the state because they were not legally admitted to the United States."
  repairedOn := some (date 1995 5 30)

/-- The days for which the quoted text of former § 21.031 is read. -/
def formerInForce (d : Day) : Bool := date 1977 7 1 ≤ d && d ≤ date 1982 6 15

/-- What the **words** required on day `d`: free admission under former (c). -/
def textMustAdmitOn (d : Day) (a : Applicant) : Option Bool :=
  if formerInForce d then some (s21031c a) else none

/-- What could be **enforced**: where the limitation is barred, free admission
turns on age and residence alone. -/
def mustAdmitOn (d : Day) (a : Applicant) : Option Bool :=
  if formerInForce d then
    some (if barred [plyler] (.ED, "21.031 (former)") d then ageFormerBC a.age && residenceFormer a
          else s21031c a)
  else none

/-- Funding under former (a), by its words. -/
def textFundedOn (d : Day) (a : Applicant) : Option Bool :=
  if formerInForce d then some (s21031a a) else none

/-- Funding under former (a), as it could be applied after Plyler. -/
def fundedOn (d : Day) (a : Applicant) : Option Bool :=
  if formerInForce d then
    some (if barred [plyler] (.ED, "21.031 (former)") d then ageFormerA a.age else s21031a a)
  else none

/-! ## 4. § 25.001 today -/

/-- § 25.001(a): "at least five years of age and under 21 years of age, or is at
least 21 years of age and under 26 years of age and is admitted by a school
district to complete the requirements for a high school diploma". -/
def s25_001a (age : Nat) (admittedForDiploma : Bool := false) : Bool :=
  (5 ≤ age && age < 21) || (21 ≤ age && age < 26 && admittedForDiploma)

/-- § 25.001(b)(1)–(10): the ten residence bases. -/
def s25_001b_residence (a : Applicant) : Bool :=
  (a.resides && a.parentResides) ||                                  -- (1)
  (!a.resides && a.parentResides && a.parentIsConservator) ||        -- (2)
  (a.resides && a.guardianResides) ||                                -- (3)
  a.separateResidence ||                                             -- (4)
  a.homeless ||                                                      -- (5)
  a.exchangeStudent ||                                               -- (6)
  a.residentialFacility ||                                           -- (7)
  (a.resides && (18 ≤ a.age || a.emancipated)) ||                    -- (8)
  (!a.resides && a.grandparentCare) ||                               -- (9)
  a.homesteadStraddles                                               -- (10)

/-- § 25.001(d): for "a person under the age of 18 years" establishing a
separate residence, "The board of trustees is not required to admit a person
under this subsection if the person" comes within (1), (2) or (3). -/
def s25_001d_excepted (a : Applicant) : Bool :=
  a.age < 18 && (a.removedOrExpelledPastYear || a.delinquentOnProbation || a.convictedOnProbation)

/-- § 25.001(b): the board "shall admit ... free of tuition a person who is over
five and younger than 21", on one of those bases. "Over five" is read as having
reached the fifth birthday. A person excepted by (d) cannot compel admission on
basis (4); the exception speaks of admission "under this subsection", so the
other nine bases still bind the board. It leaves the board free to admit. -/
def s25_001b_shall (a : Applicant) : Bool :=
  5 ≤ a.age && a.age < 21 &&
    s25_001b_residence { a with separateResidence := a.separateResidence && !s25_001d_excepted a }

/-- § 25.001(b): the board "may admit a person who is at least 21 years of age
and under 26 ... for the purpose of completing the requirements for a high
school diploma", if one of (1)–(10) is met. -/
def s25_001b_may (a : Applicant) : Bool :=
  21 ≤ a.age && a.age < 26 && a.seeksDiploma && s25_001b_residence a

/-- The dated rules account for § 25.001: they answer for former law and do not
read today's text. -/
def versioned : List (Code × String) := [(.ED, "25.001")]

def cites : List (Code × String) := [(.ED, "25.001"), (.ED, "25.002"), (.ED, "25.085")]

#guard citesExist cites

/-! ## 5. Statements and proofs -/

/-- A resident child of school age with a resident parent, neither a citizen nor
documented. -/
def undocumentedChild (age : Nat) : Applicant := { age }

/-- The same child, a citizen. -/
def citizenChild (age : Nat) : Applicant := { age, citizen := true }

/-- **The words and what could be enforced part for every school age**, five
through twenty. -/
theorem text_and_holding_part :
    (List.range 16).all (fun i =>
      textMustAdmitOn (date 1977 9 1) (undocumentedChild (i + 5)) == some false &&
      mustAdmitOn (date 1977 9 1) (undocumentedChild (i + 5)) == some true) = true := by decide

/-- The holding changes nothing for a child the words already admit. -/
theorem holding_changes_nothing_for_citizens :
    (List.range 17).all (fun i =>
      textMustAdmitOn (date 1977 9 1) (citizenChild (i + 5)) ==
      mustAdmitOn (date 1977 9 1) (citizenChild (i + 5))) = true := by decide

/-- **Residence still counts** (footnote 22). -/
theorem nonresident_is_not_admitted :
    mustAdmitOn (date 1977 9 1) { age := 10, resides := false, parentResides := false } =
      some false := by decide

/-- **A 21-year-old citizen is admitted under former (c) and not funded under (a).** -/
theorem former_a_and_c_part_at_21 :
    s21031c (citizenChild 21) = true ∧ s21031a (citizenChild 21) = false := by decide

/-- **§ 25.001 asks nothing about citizenship or status.** -/
theorem today_ignores_status (a : Applicant) (c d p : Bool) :
    s25_001b_shall { a with citizen := c, hasDocumentation := d, inProcess := p } =
      s25_001b_shall a := rfl

-- Tyler's definition admits a child in process whom the bare documentation reading would not.
example : tylerLegallyAdmitted { age := 8, inProcess := true } = true ∧
    citizenOrAdmitted { age := 8, inProcess := true } = false := by decide
-- Today: a resident 20-year-old must be admitted, a 22-year-old may be.
example : s25_001b_shall { age := 20 } = true ∧ s25_001b_shall { age := 22 } = false ∧
    s25_001b_may { age := 22, seeksDiploma := true } = true ∧ s25_001b_may { age := 22 } = false ∧
    s25_001b_may { age := 26, seeksDiploma := true } = false := by decide
-- (d): a 16-year-old relying on a separate residence need not be admitted if expelled within the
-- preceding year or on probation; a homeless child, on basis (5), still must be.
#guard
  let child : Applicant := { age := 16, parentResides := false, separateResidence := true }
  s25_001b_shall child &&
    !s25_001b_shall { child with removedOrExpelledPastYear := true } &&
    !s25_001b_shall { child with delinquentOnProbation := true } &&
    !s25_001b_shall { child with convictedOnProbation := true } &&
    s25_001b_shall { child with removedOrExpelledPastYear := true, homeless := true }
-- Outside the days the old text is on hand, no answer.
example : mustAdmitOn (date 1990 9 1) (undocumentedChild 8) = none := by decide

namespace CaseLaw

/-- `s25_001b_shall`, `ageFormerA`, `ageFormerBC`, and the upper limit "not
over 21" in former (b) and (c). -/
def overFive : OpenQuestion where
  sections := [(.ED, "25.001")]
  question := "Is a child who reached the fifth birthday on or just before 1 September 'over \
    five' for § 25.001(b), as (a)'s 'at least five' would suggest, or must the child be older? \
    And under former § 21.031(b), (c), was a person past the twenty-first birthday 'not over' 21?"
  assumed := "Five whole years completed is enough; 21 whole years completed is not over 21."

theorem overFive_settled : Settled overFive := sorry

end CaseLaw

end TxLaw.Rules.ED.PublicSchoolAdmission
