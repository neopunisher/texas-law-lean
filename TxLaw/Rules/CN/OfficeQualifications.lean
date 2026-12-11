import TxLaw.Rules.Core

/-!
# Texas Constitution: who may be a senator, representative, governor, Supreme Court justice, or district judge

Art. III §§ 6–7, art. IV § 4 (last sentence), art. V § 2(b), art. V § 7(b);
art. VI §§ 1–2 read in for "qualified voter". Written from the official text
as downloaded (current through 2025): types, the text clause by clause, and
what follows from it.

Modelled: citizenship; "qualified voter" at the time of election (art. VI
§ 2(a): none of "the disqualifications provided by Section 1 of this article or
by a law enacted under that section", so including laws under § 1(b));
age; years of residence in
the State and in the district "next preceding" (or "immediately preceding")
the election; a Texas law license; the experience tests of art. V § 2(b)(4)–(5)
and § 7(b)(3), year by year; residence in the district during the term
(§ 7(b)(5)). Time is in whole completed years.

Stated as theorems, not settled quietly:
* the age tests of art. III §§ 6–7, art. IV § 4 and art. V § 2(b)(3) do not say
  when age is measured; election day and the day of taking office give
  different answers (`age_reading_matters`);
* art. V § 2(b)(4)(B) may or may not need some time in each role
  (`b4B_readings_differ`);
* art. V § 2(b)(5)'s "the time required by Subdivision (4)" may be any ten
  qualifying years or every year counted (`b5_readings_differ`);
* art. V § 2(b)(4)'s ten years may be any ten years, added up (the reading
  chosen), or ten years continuing to the election (`b4A_readings_differ`).
  Whether the Supreme Court test implies the district judge experience test
  turns on that: not under the choice (`supreme_experience_need_not_be_recent`),
  yes under the other reading (`recent_reading_contains_district_experience`).
  The converse fails on either reading (`district_counts_any_court`).

**A choice:** all counts end on the day of election or appointment; the inputs
do not record which. Art. V § 7(b) speaks of "appointment or election" but
measures (3) and (4) from "the judge's election", and art. V § 28 has the
Governor fill Supreme Court and district court vacancies; for an appointee the
text does not fix the measuring point.

Not modelled: what "resident", "practicing lawyer" or "state court" mean; which
persons the Legislature's exceptions in art. VI § 1(a)(2)–(3) and laws under
§ 1(b) leave disqualified (an input); art. III §§ 18–19,
art. XVI §§ 2 and 12 and other provisions that make people ineligible; the
Appendix transition notes (not in the corpus); the rest of art. IV § 4 and
art. V §§ 2(a), 2(c), 7(a), 7(c)–(e). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CN.OfficeQualifications

/-! ## 1. Types -/

/-- When to test a requirement whose time the text does not fix. -/
inductive When where
  /-- Election day. -/
  | election
  /-- The day the person takes office (when he would "be a Senator", "serve"). -/
  | office
  deriving DecidableEq, Repr

/-- The courts a judge may have sat on, as art. V §§ 2(b)(4)(B) and 7(b)(3) sort them. -/
inductive Court where
  /-- "a state court": § 2(b)(4)(B). -/
  | state
  /-- "county court established by the Legislature by statute": § 2(b)(4)(B). -/
  | statutoryCounty
  /-- Any other "Court in this State" (§ 7(b)(3)) that is neither of the above. -/
  | other
  deriving DecidableEq, Repr

/-- One year of a person's working life. -/
structure Year where
  /-- A practicing lawyer licensed in Texas that year: § 2(b)(4)(A)–(B), § 7(b)(3). -/
  practicing : Bool := false
  /-- Judge of a court in this State that year, and which kind: § 2(b)(4)(B), § 7(b)(3). -/
  judge : Option Court := none
  /-- The license to practice law was "revoked, suspended, or subject to a probated
  suspension" at some time that year: § 2(b)(5), § 7(b)(3). -/
  sanctioned : Bool := false
  deriving DecidableEq, Repr

/-- The facts about a person the five sections ask about. Residence and
experience are counted back from the election. -/
structure Person where
  /-- "a citizen of the United States": art. III §§ 6–7, art. IV § 4,
  art. V §§ 2(b)(2), 7(b)(1), art. VI § 2(a). **A choice:** one value, not
  tested at more than one date. -/
  citizen : Bool := true
  /-- Age in completed years on election day. -/
  ageAtElection : Nat
  /-- Age in completed years on the day of taking office. -/
  ageAtOffice : Nat := ageAtElection
  /-- "a resident of this State" at the time of election: art. V §§ 2(b)(2),
  7(b)(1), art. VI § 2(a). -/
  stateResident : Bool := true
  /-- Completed years of residence in this State, without a break, ending on
  election day: "next preceding" (art. III §§ 6–7), "immediately preceding" (art. IV § 4). -/
  stateYears : Nat := 0
  /-- Disqualified from voting other than by age or citizenship: within art. VI
  § 1(a)(2) or (3) (determined mentally incompetent, or convicted of a felony) as
  the Legislature's exceptions leave it, or excluded "by a law enacted under that
  section" (art. VI § 2(a)), including laws under § 1(b) (bribery, perjury,
  forgery, other high crimes). -/
  votingDisqualified : Bool := false
  /-- "licensed to practice law" in Texas: art. V §§ 2(b)(1), 7(b)(2). -/
  licensed : Bool := false
  /-- Working years, most recent first: the head is the year ending on election day. -/
  career : List Year := []
  deriving DecidableEq, Repr

/-- Facts that cannot be otherwise: one does not grow younger between election
and taking office, and a person with a year of continuous residence ending on
election day is a resident then. The structure does not enforce these;
theorems that need them say so. -/
def Person.ok (p : Person) : Bool :=
  p.ageAtElection ≤ p.ageAtOffice && (p.stateYears == 0 || p.stateResident)

/-- Age at the chosen time. -/
def Person.age (p : Person) : When → Nat
  | .election => p.ageAtElection
  | .office => p.ageAtOffice

/-! ## 2. The text, clause by clause -/

/-- Art. VI § 1(a): "persons under 18 years of age", the mentally incompetent
and felons (subject to exceptions), and "persons who are not citizens" may not
vote; § 1(b) laws exclude more. True when none applies on election day. -/
def notExcluded (p : Person) : Bool :=
  18 ≤ p.ageAtElection && !p.votingDisqualified && p.citizen

/-- Art. VI § 2(a): a person "subject to none of the disqualifications provided
by Section 1 of this article or by a law enacted under that section" (both are
in `notExcluded`, the second through `votingDisqualified`) "who is a citizen of the United States and who is a resident of this state shall be
deemed a qualified voter". Registration "shall not be considered a
qualification" for this purpose, so it is not asked. -/
def qualifiedVoter (p : Person) : Bool :=
  notExcluded p && p.citizen && p.stateResident

namespace Senate

/-- Art. III § 6: "a citizen of the United States". -/
def citizen (p : Person) : Bool := p.citizen
/-- Art. III § 6: "at the time of his election a qualified voter of this State". -/
def voter (p : Person) : Bool := qualifiedVoter p
/-- Art. III § 6: "a resident of this State five years next preceding his election". -/
def state (p : Person) : Bool := 5 ≤ p.stateYears
/-- Art. III § 6: "the last year thereof a resident of the district for which
he shall be chosen". `d` is completed years in that district ending on election day. -/
def district (d : Nat) : Bool := 1 ≤ d
/-- Art. III § 6: "shall have attained the age of twenty-six years". The text
does not say when; `w` says. -/
def age (w : When) (p : Person) : Bool := 26 ≤ p.age w

end Senate

/-- Art. III § 6, all of it, for a person who has lived `d` years in the senatorial district. -/
def senator (w : When) (p : Person) (d : Nat) : Bool :=
  Senate.citizen p && Senate.voter p && Senate.state p && Senate.district d && Senate.age w p

namespace House

/-- Art. III § 7: "a citizen of the United States". -/
def citizen (p : Person) : Bool := p.citizen
/-- Art. III § 7: "at the time of his election, a qualified voter of this State". -/
def voter (p : Person) : Bool := qualifiedVoter p
/-- Art. III § 7: "a resident of this State two years next preceding his election". -/
def state (p : Person) : Bool := 2 ≤ p.stateYears
/-- Art. III § 7: "the last year thereof a resident of the district for which he shall be chosen". -/
def district (d : Nat) : Bool := 1 ≤ d
/-- Art. III § 7: "shall have attained the age of twenty-one years"; when is not said. -/
def age (w : When) (p : Person) : Bool := 21 ≤ p.age w

end House

/-- Art. III § 7, all of it, for a person who has lived `d` years in the representative district. -/
def representative (w : When) (p : Person) (d : Nat) : Bool :=
  House.citizen p && House.voter p && House.state p && House.district d && House.age w p

namespace Gov

/-- Art. IV § 4: "at least thirty years of age"; when is not said. -/
def age (w : When) (p : Person) : Bool := 30 ≤ p.age w
/-- Art. IV § 4: "a citizen of the United States". -/
def citizen (p : Person) : Bool := p.citizen
/-- Art. IV § 4: "resided in this State at least five years immediately preceding his election". -/
def state (p : Person) : Bool := 5 ≤ p.stateYears

end Gov

/-- Art. IV § 4, last sentence. It does not ask for a qualified voter. -/
def governor (w : When) (p : Person) : Bool := Gov.age w p && Gov.citizen p && Gov.state p

namespace Supreme

/-- § 2(b)(1): "is licensed to practice law in the State of Texas". -/
def b1 (p : Person) : Bool := p.licensed
/-- § 2(b)(2): "at the time of election, a citizen of the United States and a
resident of the State of Texas". -/
def b2 (p : Person) : Bool := p.citizen && p.stateResident
/-- § 2(b)(3): "has attained the age of thirty-five years"; when is not said. -/
def b3 (w : When) (p : Person) : Bool := 35 ≤ p.age w

/-- A year that counts under (4)(A): practicing lawyer licensed in Texas. -/
def yearA (y : Year) : Bool := y.practicing
/-- A year that counts under (4)(B): practicing lawyer, or judge of a state
court or statutory county court. -/
def yearB (y : Year) : Bool :=
  y.practicing || y.judge == some .state || y.judge == some .statutoryCounty

/-- § 2(b)(4)(A): "has been ... a practicing lawyer licensed in the State of
Texas for at least ten years". **A choice:** the years need not be consecutive
or recent; they are added up. The other reading, ten years continuing to the
election, is `b4A_recent`. The reason for the choice: art. III §§ 6–7 and
art. V § 7(b)(3)–(4) say "next preceding" and § 2(b)(4) does not, and different
words in parallel provisions are usually read to mean different things. That
canon points one way; it does not settle the question. -/
def b4A (p : Person) : Bool := 10 ≤ p.career.countP yearA

/-- § 2(b)(4)(B): "a practicing lawyer ... and judge of a state court or county
court established by the Legislature by statute for a combined total of at
least ten years". **A choice:** as in (A), the years need not be consecutive or
recent (the other reading is `b4B_recent`); and the combined total may come
wholly from one role (the other reading is `b4B_both`). Under this choice (A) is
contained in (B) (`b4A_implies_b4B`), so (A) adds nothing, which the canon
against surplusage counts against it. -/
def b4B (p : Person) : Bool := 10 ≤ p.career.countP yearB

/-- The other reading of (4)(A): the ten years run without a break up to the
election, the ordinary sense of "has been ... for at least ten years". -/
def b4A_recent (p : Person) : Bool := 10 ≤ p.career.length && (p.career.take 10).all yearA

/-- The other reading of (4)(B): each of the ten years before the election
counts under (B). -/
def b4B_recent (p : Person) : Bool := 10 ≤ p.career.length && (p.career.take 10).all yearB

/-- On the recent reading, "the time required by Subdivision (4)" in (5) is the
ten years before the election, and none of them may be sanctioned. -/
def b5_recent (p : Person) : Bool := (p.career.take 10).all (fun y => !y.sanctioned)

/-- The other reading of (4)(B): at least one year in each role. -/
def b4B_both (p : Person) : Bool :=
  b4B p && p.career.any (·.practicing)
    && p.career.any (fun y => y.judge == some .state || y.judge == some .statutoryCounty)

/-- § 2(b)(4): "either (A) ... or (B)". -/
def b4 (p : Person) : Bool := b4A p || b4B p

/-- § 2(b)(5): "during the time required by Subdivision (4)" the license was not
revoked, suspended, or on probated suspension. **A choice:** the time required
is ten years, so this asks for ten qualifying years free of any sanction, under
(A) or under (B). The other reading is `b5_strict`. -/
def b5 (p : Person) : Bool :=
  10 ≤ p.career.countP (fun y => yearA y && !y.sanctioned)
    || 10 ≤ p.career.countP (fun y => yearB y && !y.sanctioned)

/-- The other reading of (5): no sanction in any year counted under the
alternative relied on. -/
def b5_strict (p : Person) : Bool :=
  (b4A p && p.career.all (fun y => !(yearA y && y.sanctioned)))
    || (b4B p && p.career.all (fun y => !(yearB y && y.sanctioned)))

end Supreme

/-- Art. V § 2(b), all of it. -/
def supremeCourt (w : When) (p : Person) : Bool :=
  Supreme.b1 p && Supreme.b2 p && Supreme.b3 w p && Supreme.b4 p && Supreme.b5 p

namespace District

/-- § 7(b)(1): "a citizen of the United States and a resident of this State". -/
def b1 (p : Person) : Bool := p.citizen && p.stateResident
/-- § 7(b)(2): "licensed to practice law in this State". -/
def b2 (p : Person) : Bool := p.licensed
/-- § 7(b)(3): "a practicing lawyer or a Judge of a Court in this State, or both
combined, for eight years next preceding the judge's election, during which
time the judge's license ... has not been revoked, suspended, or subject to a
probated suspension". Each of the last eight years must be covered and clean. -/
def b3 (p : Person) : Bool :=
  8 ≤ p.career.length
    && (p.career.take 8).all (fun y => (y.practicing || y.judge.isSome) && !y.sanctioned)
/-- § 7(b)(4): "resided in the district in which the judge was elected for two
years next preceding the election". `d` is completed years there. -/
def b4 (d : Nat) : Bool := 2 ≤ d
/-- § 7(b)(5): "reside in the district during the judge's term of office". -/
def b5 (staysInDistrict : Bool) : Bool := staysInDistrict

end District

/-- Art. V § 7(b), all of it. The text sets no age. -/
def districtJudge (p : Person) (d : Nat) (staysInDistrict : Bool) : Bool :=
  District.b1 p && District.b2 p && District.b3 p && District.b4 d && District.b5 staysInDistrict

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CN, "3.6"), (.CN, "3.7"), (.CN, "4.4"), (.CN, "5.2"), (.CN, "5.7"),
   (.CN, "5.28"), (.CN, "6.1"), (.CN, "6.2"), (.CN, "3.19"), (.CN, "4.3"), (.CN, "16.2")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- Every person who may be a senator may be a representative, for a house
district lived in as long as the senate district: art. III § 6's age (26) and
State residence (five years) are each at least art. III § 7's (21, two years),
and the other clauses are the same words. -/
theorem senator_implies_representative (w : When) (p : Person) (d : Nat)
    (h : senator w p d = true) : representative w p d = true := by
  simp only [senator, representative, Senate.citizen, Senate.voter, Senate.state,
    Senate.district, Senate.age, House.citizen, House.voter, House.state, House.district,
    House.age, Bool.and_eq_true, decide_eq_true_eq] at *
  obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := h
  exact ⟨⟨⟨⟨h1, h2⟩, by omega⟩, h4⟩, by omega⟩

/-- And the converse fails: a 21-year-old with two years in the State. -/
theorem representative_not_senator :
    ∃ p : Person, representative .election p 1 = true ∧ senator .election p 1 = false :=
  ⟨{ ageAtElection := 21, stateYears := 2 }, by decide⟩

/-- **When is age measured?** Art. III § 6 says "at the time of his election" of
the qualified-voter clause only; "shall have attained the age of twenty-six
years" has no time. A candidate who is 25 on election day and 26 when the term
begins passes one reading and fails the other. The same holds for art. III § 7
(20 and 21), art. IV § 4 (29 and 30) and art. V § 2(b)(3) (34 and 35, every
other test met). -/
theorem age_reading_matters :
    (∃ p : Person, p.ok = true ∧ senator .election p 1 = false ∧ senator .office p 1 = true) ∧
    (∃ p : Person, p.ok = true ∧
      representative .election p 1 = false ∧ representative .office p 1 = true) ∧
    (∃ p : Person, p.ok = true ∧ governor .election p = false ∧ governor .office p = true) ∧
    (∃ p : Person, p.ok = true ∧
      supremeCourt .election p = false ∧ supremeCourt .office p = true) :=
  ⟨⟨{ ageAtElection := 25, ageAtOffice := 26, stateYears := 5 }, by decide⟩,
   ⟨{ ageAtElection := 20, ageAtOffice := 21, stateYears := 2 }, by decide⟩,
   ⟨{ ageAtElection := 29, ageAtOffice := 30, stateYears := 5 }, by decide⟩,
   ⟨{ ageAtElection := 34, ageAtOffice := 35, stateYears := 10, licensed := true,
      career := List.replicate 10 { practicing := true } }, by decide⟩⟩

/-- Measuring age on election day is never easier than measuring it on taking
office, given that people do not grow younger. -/
theorem election_reading_stricter (p : Person) (d : Nat)
    (hp : p.ageAtElection ≤ p.ageAtOffice) :
    (senator .election p d = true → senator .office p d = true) ∧
    (representative .election p d = true → representative .office p d = true) ∧
    (governor .election p = true → governor .office p = true) ∧
    (supremeCourt .election p = true → supremeCourt .office p = true) := by
  have hage : p.age .election ≤ p.age .office := hp
  simp only [senator, representative, governor, supremeCourt, Senate.age, House.age, Gov.age,
    Supreme.b3, Bool.and_eq_true, decide_eq_true_eq]
  refine ⟨?_, ?_, ?_, ?_⟩
  · rintro ⟨h1, h2⟩; exact ⟨h1, by omega⟩
  · rintro ⟨h1, h2⟩; exact ⟨h1, by omega⟩
  · rintro ⟨⟨h1, h2⟩, h3⟩; exact ⟨⟨by omega, h2⟩, h3⟩
  · rintro ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩; exact ⟨⟨⟨⟨h1, h2⟩, by omega⟩, h4⟩, h5⟩

/-- Governor and senator do not nest. A 27-year-old may be a senator but not
governor (art. IV § 4 asks for 30). A 40-year-old who cannot vote under
art. VI § 1(a)(3) meets the words of art. IV § 4, which does not ask for a
qualified voter, but not art. III § 6, which does. (Other provisions, such as
laws under art. XVI § 2, may exclude such a person; they are not modelled.) -/
theorem governor_and_senator_differ :
    (∃ p : Person, senator .election p 1 = true ∧ governor .election p = false) ∧
    (∃ p : Person, governor .election p = true ∧ senator .election p 1 = false) :=
  ⟨⟨{ ageAtElection := 27, stateYears := 5 }, by decide⟩,
   ⟨{ ageAtElection := 40, stateYears := 5, votingDisqualified := true }, by decide⟩⟩

/-- Under the choice made in `Supreme.b4B`, (4)(A) is a special case of (4)(B). -/
theorem b4A_implies_b4B (p : Person) (h : Supreme.b4A p = true) : Supreme.b4B p = true := by
  simp only [Supreme.b4A, Supreme.b4B, decide_eq_true_eq] at *
  have : p.career.countP Supreme.yearA ≤ p.career.countP Supreme.yearB :=
    List.countP_mono_left (fun y _ hy => by simp_all [Supreme.yearA, Supreme.yearB])
  omega

/-- **Does (4)(B) need time in both roles?** "A practicing lawyer ... and judge
... for a combined total of at least ten years" can be read either way. Ten
years on a state court and none in practice meets the combined total but not
the both-roles reading. -/
theorem b4B_readings_differ :
    ∃ p : Person, Supreme.b4B p = true ∧ Supreme.b4B_both p = false :=
  ⟨{ ageAtElection := 50, career := List.replicate 10 { judge := some .state } }, by decide⟩

/-- The strict reading of (5) is narrower than the one chosen: no sanction in
any counted year means every counted year is clean. -/
theorem b5_strict_implies_b5 (p : Person) (h : Supreme.b5_strict p = true) :
    Supreme.b5 p = true := by
  simp only [Supreme.b5_strict, Supreme.b5, Supreme.b4A, Supreme.b4B, Bool.or_eq_true,
    Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at *
  rcases h with ⟨h10, hall⟩ | ⟨h10, hall⟩
  · left
    have : p.career.countP (fun y => Supreme.yearA y && !y.sanctioned)
        = p.career.countP Supreme.yearA :=
      List.countP_congr (fun y hy => by
        have h := hall y hy
        cases ha : Supreme.yearA y <;> cases hs : y.sanctioned <;> simp_all)
    omega
  · right
    have : p.career.countP (fun y => Supreme.yearB y && !y.sanctioned)
        = p.career.countP Supreme.yearB :=
      List.countP_congr (fun y hy => by
        have h := hall y hy
        cases ha : Supreme.yearB y <;> cases hs : y.sanctioned <;> simp_all)
    omega

/-- **Which years does (5) look at?** Thirty years of practice with a probated
suspension in one of them: ten clean years exist, but not every counted year is
clean. "The time required by Subdivision (4)" does not say which. -/
theorem b5_readings_differ :
    ∃ p : Person, Supreme.b5 p = true ∧ Supreme.b5_strict p = false :=
  ⟨{ ageAtElection := 60,
     career := List.replicate 29 { practicing := true }
       ++ [{ practicing := true, sanctioned := true }] }, by decide⟩

/-- A person eligible for the Supreme Court and meeting every district judge
test except two years' residence in the district (§ 7(b)(4)), which § 2(b)
does not ask about. -/
theorem supreme_but_not_district_residence :
    ∃ p : Person, supremeCourt .election p = true ∧
      District.b1 p = true ∧ District.b2 p = true ∧ District.b3 p = true ∧
      District.b4 1 = false ∧ districtJudge p 1 true = false :=
  ⟨{ ageAtElection := 40, stateYears := 15, licensed := true,
     career := List.replicate 12 { practicing := true } }, by decide⟩

/-- **Must the ten years of § 2(b)(4) be recent?** Ten years of practice
followed by ten years out of law: ten years added up, but not ten years
continuing to the election. The text does not say which it means. -/
theorem b4A_readings_differ :
    ∃ p : Person, Supreme.b4A p = true ∧ Supreme.b4A_recent p = false :=
  ⟨{ ageAtElection := 55,
     career := List.replicate 10 {} ++ List.replicate 10 { practicing := true } }, by decide⟩

/-- The recent reading is the narrower one: ten years running up to the election
are ten years. -/
theorem b4B_recent_implies_b4B (p : Person) (h : Supreme.b4B_recent p = true) :
    Supreme.b4B p = true := by
  simp only [Supreme.b4B_recent, Supreme.b4B, Bool.and_eq_true, decide_eq_true_eq,
    List.all_eq_true] at *
  obtain ⟨hlen, hall⟩ := h
  have h1 : (p.career.take 10).countP Supreme.yearB = (p.career.take 10).length :=
    List.countP_eq_length.mpr hall
  have h2 : (p.career.take 10).countP Supreme.yearB ≤ p.career.countP Supreme.yearB :=
    (List.take_sublist 10 p.career).countP_le
  have h3 : (p.career.take 10).length = 10 := by simp; omega
  omega

/-- **Under the chosen reading, the Supreme Court test does not contain the
district judge experience test.** § 7(b)(3) needs the eight years "next
preceding the judge's election"; `Supreme.b4A` counts ten years at any time. Ten
years of practice followed by ten years out of law meets the first and fails the
second. This rests on the choice in `Supreme.b4A`; on the other reading it fails
(`recent_reading_contains_district_experience`). -/
theorem supreme_experience_need_not_be_recent :
    ∃ p : Person, supremeCourt .election p = true ∧ District.b3 p = false :=
  ⟨{ ageAtElection := 55, stateYears := 30, licensed := true,
     career := List.replicate 10 {} ++ List.replicate 10 { practicing := true } }, by decide⟩

/-- On the other reading of § 2(b)(4)–(5) (ten clean years continuing to the
election), Supreme Court experience does contain § 7(b)(3)'s: the last eight of
those years were spent practicing or as judge of a state or statutory county
court (each a "Court in this State"), with no sanction. -/
theorem recent_reading_contains_district_experience (p : Person)
    (h4 : (Supreme.b4A_recent p || Supreme.b4B_recent p) = true)
    (h5 : Supreme.b5_recent p = true) : District.b3 p = true := by
  have hB : Supreme.b4B_recent p = true := by
    simp only [Supreme.b4A_recent, Supreme.b4B_recent, Bool.or_eq_true, Bool.and_eq_true,
      decide_eq_true_eq, List.all_eq_true] at *
    rcases h4 with ⟨hl, ha⟩ | h
    · exact ⟨hl, fun y hy => by have := ha y hy; simp_all [Supreme.yearA, Supreme.yearB]⟩
    · exact h
  simp only [Supreme.b4B_recent, Supreme.b5_recent, District.b3, Bool.and_eq_true,
    decide_eq_true_eq, List.all_eq_true] at *
  obtain ⟨hlen, hall⟩ := hB
  refine ⟨by omega, fun y hy => ?_⟩
  have hy' : y ∈ p.career.take 10 := by
    have e : p.career.take 8 = (p.career.take 10).take 8 := by simp [List.take_take]
    rw [e] at hy
    exact List.mem_of_mem_take hy
  have a := hall y hy'
  have b := h5 y hy'
  simp only [Supreme.yearB, Bool.or_eq_true, beq_iff_eq] at a
  simp only [Bool.not_eq_true'] at b
  rcases a with (a | a) | a <;> simp_all

/-- **Nor the other way, on either reading.** Eight recent years of clean
practice meet § 7(b)(3) but are short of the ten in § 2(b)(4). -/
theorem district_experience_short_of_supreme :
    ∃ p : Person, District.b3 p = true ∧ Supreme.b4 p = false ∧
      Supreme.b4A_recent p = false ∧ Supreme.b4B_recent p = false :=
  ⟨{ ageAtElection := 40, career := List.replicate 8 { practicing := true } }, by decide⟩

/-- And a second way the tests part: § 7(b)(3) counts years as "a Judge of a
Court in this State"; § 2(b)(4)(B) only "a state court or county court
established by the Legislature by statute". Twelve recent years on some other
court meet § 7(b)(3) but not § 2(b)(4). This assumes such a court exists (the
`Court.other` case); the text does not say whether any Texas court is neither. -/
theorem district_counts_any_court :
    ∃ p : Person, District.b3 p = true ∧ Supreme.b4 p = false :=
  ⟨{ ageAtElection := 45, career := List.replicate 12 { judge := some .other } }, by decide⟩

/-- § 7(b) sets no age, and § 2(b)(3) does: a 34-year-old with twelve recent
years of clean practice meets every other Supreme Court test, and every district
judge test, but is not eligible for the Supreme Court whenever age is measured. -/
theorem district_has_no_age_floor :
    ∃ p : Person, districtJudge p 2 true = true ∧
      Supreme.b1 p = true ∧ Supreme.b2 p = true ∧ Supreme.b4 p = true ∧ Supreme.b5 p = true ∧
      supremeCourt .election p = false ∧ supremeCourt .office p = false :=
  ⟨{ ageAtElection := 34, stateYears := 8, licensed := true,
     career := List.replicate 12 { practicing := true } }, by decide⟩

/-- A district judge's eight years must be clean: one suspended year among the
last eight fails § 7(b)(3), though ten clean years elsewhere satisfy § 2(b)(5)
as read in `Supreme.b5` (not as read in `Supreme.b5_strict` or
`Supreme.b5_recent`). It rests on the choices in `Supreme.b4A` and
`Supreme.b5`. -/
theorem one_recent_suspension :
    ∃ p : Person, Supreme.b5 p = true ∧ District.b3 p = false :=
  ⟨{ ageAtElection := 50,
     career := [{ practicing := true, sanctioned := true }]
       ++ List.replicate 15 { practicing := true } }, by decide⟩

/-! ### Worked cases -/

-- A 26-year-old with five years in Texas and one in the district: senator.
example : senator .election { ageAtElection := 26, stateYears := 5 } 1 = true := by decide
-- Four years and eleven months in Texas counts as four completed years: not a senator.
example : senator .election { ageAtElection := 40, stateYears := 4 } 1 = false := by decide
-- Not a registered voter, but otherwise qualified: registration is not a qualification (art. VI § 2(a)).
example : representative .election { ageAtElection := 21, stateYears := 2 } 1 = true := by decide
-- A non-citizen fails every office.
example : governor .election { ageAtElection := 50, stateYears := 20, citizen := false } = false := by
  decide
-- A 35-year-old with five years of practice and five on a statutory county court:
-- Supreme Court under (4)(B).
example : supremeCourt .election
    { ageAtElection := 35, licensed := true,
      career := List.replicate 5 { judge := some .statutoryCounty }
        ++ List.replicate 5 { practicing := true } } = true := by decide
-- A district judge who will move out of the district during the term fails § 7(b)(5).
example : districtJudge
    { ageAtElection := 40, licensed := true,
      career := List.replicate 8 { practicing := true } } 3 false = false := by decide


namespace CaseLaw

/-- `Supreme.b4A`, `Supreme.b4B` (and `b4A_readings_differ`,
`supreme_experience_need_not_be_recent`) depend on this. -/
def tenYearsNeedNotBeRecent : OpenQuestion where
  sections := [(.CN, "5.2")]
  question := "Under art. V § 2(b)(4)(A) and (B), must the ten years of practice (or practice \
    and judging) be consecutive and continue up to the election, or may years at any time be \
    added up?"
  assumed := "Years at any time are added up (`Supreme.b4A`, `Supreme.b4B`), not ten years \
    continuing to the election (`Supreme.b4A_recent`, `Supreme.b4B_recent`)."

/-- `Supreme.b4B` (and `b4A_implies_b4B`, `b4B_readings_differ`) depend on this. -/
def combinedTotalFromOneRole : OpenQuestion where
  sections := [(.CN, "5.2")]
  question := "Under art. V § 2(b)(4)(B), may the 'combined total of at least ten years' as \
    practicing lawyer and judge of a state court or statutory county court come wholly from one \
    role, or must the person have some time in each?"
  assumed := "It may come wholly from one role (`Supreme.b4B`), not some time in each \
    (`Supreme.b4B_both`)."

/-- `Supreme.b5` (and `b5_readings_differ`, `one_recent_suspension`) depend on this. -/
def whichYearsMustBeClean : OpenQuestion where
  sections := [(.CN, "5.2")]
  question := "Under art. V § 2(b)(5), is 'the time required by Subdivision (4)' any ten \
    qualifying years, so that ten unsanctioned qualifying years suffice, or every year counted \
    toward § 2(b)(4)?"
  assumed := "Any ten qualifying years free of revocation, suspension or probated suspension, \
    under (A) or (B) (`Supreme.b5`), not every counted year (`Supreme.b5_strict`) nor the ten \
    years before the election (`Supreme.b5_recent`)."

/-- `Person.stateYears`, `Person.career` and every residence and experience count depend on
this. -/
def appointeeMeasuringPoint : OpenQuestion where
  sections := [(.CN, "5.7"), (.CN, "5.2"), (.CN, "5.28")]
  question := "For a district judge or Supreme Court justice appointed under art. V § 28 rather \
    than elected, from what day are the years of art. V § 7(b)(3)-(4) ('next preceding the \
    judge's election') and § 2(b)(4) counted, given that § 7(b) speaks of 'appointment or \
    election'?"
  assumed := "From the day of appointment, as from election day for an elected judge: every \
    count ends on the day of election or appointment, and the inputs do not record which."

theorem tenYearsNeedNotBeRecent_settled : Settled tenYearsNeedNotBeRecent := sorry
theorem combinedTotalFromOneRole_settled : Settled combinedTotalFromOneRole := sorry
theorem whichYearsMustBeClean_settled : Settled whichYearsMustBeClean := sorry
theorem appointeeMeasuringPoint_settled : Settled appointeeMeasuringPoint := sorry

end CaseLaw

end TxLaw.Rules.CN.OfficeQualifications
