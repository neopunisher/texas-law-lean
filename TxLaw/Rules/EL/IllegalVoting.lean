import TxLaw.Rules.Core
import TxLaw.Rules.EL.VoterEligibility

/-!
# Election Code § 64.012: illegal voting

The current text, and the texts in force from 1 January 2012 (`Version`), read
from the enrolled bills under `data/raw/session-laws`:

| Version | In force from | Act | What changed |
|---|---|---|---|
| `v2012` | 2012-01-01 | S.B. 14 (82nd R.S.) § 16 | (b) second degree; attempt state jail felony |
| `v2017` | 2017-12-01 | S.B. 5 (85th 1st C.S.) § 1 | (a)(3), (a)(4) widened |
| `v2021` | 2021-12-02 | S.B. 1 (87th 2nd C.S.) § 9.03 | "knowingly or intentionally"; (a)(5); (b) Class A, attempt clause struck; (c); (d) |
| `v2023` | 2023-09-01 | H.B. 1243 (88th R.S.) § 1 | (b) second degree; attempt state jail felony |

Each of S.B. 14, S.B. 5 and H.B. 1243 reaches only offenses committed on or
after its effective date, and so does S.B. 1 (§ 10.03) **except (c)**, which
"applies to an offense committed before, on, or after the effective date of this
Act, except that a final conviction ... that exists on the effective date of
this Act remains unaffected" (§ 9.04). Offenses before 2012 are not modelled.

**Eligibility** is computed from § 11.001(a), with "qualified voter" taken
from `VoterEligibility.s11_002`. § 11.001(a) opens "Except as otherwise
provided by law": where another law makes the person eligible to vote the
ballot without meeting all of (1)–(3), that is the input
`Facts.eligibleByOtherLaw`. Examples are a former resident's presidential
ballot (§ 113.002), the federal ballot of a citizen abroad (§ 114.002), a
limited ballot after a move to another county (§ 112.002) and voting in the
precinct of former residence (§ 11.004).

**Knowledge.** (a)(1) asks whether "the person knows the person is not eligible
to vote". *Mason v. State*, 663 S.W.3d 621 (Tex. Crim. App. 2022), held that
knowing the circumstances that make one ineligible is not enough: the person
must know that they make her ineligible. `Facts.knewIneligible` is that finding
of fact; `s64012a1_circumstancesReading` is the reading the court rejected.

**Voting.** The same decision held that casting a provisional ballot that is
never counted is voting (`voted`); a concurring and dissenting opinion would
have treated it as at most an attempt (`votedIfCounted`).

**Not modelled.** Sufficiency of the evidence; party liability (Penal Code
ch. 7); the conditions of the other laws that make a person eligible (one
input, `Facts.eligibleByOtherLaw`); the defenses and excuses of Penal Code
Titles 2 and 4 that § 1.018 applies; federal law (the Help America Vote Act question, decided against
preemption); punishment above the grade; § 64.012(d). This is a reading aid,
not legal advice.
-/

namespace TxLaw.Rules.EL.IllegalVoting

open TxLaw.Rules.EL

/-! ## 1. Types -/

/-- What § 64.012 asks about one person and one election. -/
structure Facts where
  /-- The person on the day of the election: age, citizenship, capacity, felony
  matters, residence in the state, registration (§ 11.001(a)(1), § 11.002). -/
  voter : VoterEligibility.Person
  /-- § 11.001(a)(2): "a resident of the territory covered by the election". -/
  residentOfTerritory : Bool := true
  /-- § 11.001(a)(3): satisfies "all other requirements for voting prescribed by
  law for the particular election". -/
  meetsOtherRequirements : Bool := true
  /-- § 11.001(a), "Except as otherwise provided by law": a law outside
  (a)(1)–(3) makes the person eligible to vote the ballot in question, its own
  conditions met (for example §§ 11.004, 112.002, 113.002, 114.002). -/
  eligibleByOtherLaw : Bool := false
  /-- The person cast a ballot: marked it and handed it in or deposited it. -/
  castBallot : Bool := false
  /-- The ballot was a provisional ballot (§ 63.011). -/
  provisional : Bool := false
  /-- The ballot was counted. -/
  counted : Bool := false
  /-- The person set out to cast a ballot and did not (turned away, stopped). -/
  triedToCast : Bool := false
  /-- The person knew the facts that in law make them ineligible (for example,
  that they were on supervised release after a felony conviction). -/
  knewFactsOfIneligibility : Bool := false
  /-- **A finding of fact:** the person knew they were not eligible to vote. -/
  knewIneligible : Bool := false
  /-- **A finding of fact:** the person acted "knowingly or intentionally" as to
  the conduct in (a)(2)–(5) (before 2 December 2021 each of (a)(2)–(4) says
  "knowingly" for itself). -/
  actedKnowingly : Bool := true
  /-- How many ballots the person had already cast in this election. -/
  ballotsCastBefore : Nat := 0
  /-- The ballot voted or attempted belonged to another person. -/
  ballotOfAnother : Bool := false
  /-- The person posed as another person. -/
  impersonated : Bool := false
  /-- The person marked, or attempted to mark, a portion of another's ballot. -/
  markedAnothersBallot : Bool := false
  /-- That other person consented to the marking. -/
  hadConsent : Bool := false
  /-- That other person gave specific direction how to mark it. -/
  hadDirection : Bool := false
  /-- The person had voted in another state in an election with a federal office
  on the ballot, held the same day. -/
  votedInOtherStateSameDayFederal : Bool := false
  /-- The person signed a provisional ballot affidavit under § 63.011. -/
  signedProvisionalAffidavit : Bool := false
  /-- The record holds evidence other than that signature that the person knew
  they were committing the offense (testimony, earlier warnings, admissions). -/
  evidenceBesidesAffidavit : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- The versions of § 64.012, oldest first. -/
inductive Version where
  | v2012 | v2017 | v2021 | v2023
  deriving DecidableEq, Repr

def Version.rank : Version → Nat
  | .v2012 => 0 | .v2017 => 1 | .v2021 => 2 | .v2023 => 3

/-- The day each version took effect. -/
def Version.since : Version → Day
  | .v2012 => date 2012 1 1 | .v2017 => date 2017 12 1
  | .v2021 => date 2021 12 2 | .v2023 => date 2023 9 1

def Version.all : List Version := [.v2012, .v2017, .v2021, .v2023]

/-- The version in force on day `d`: the latest that took effect on or before it. -/
def versionOn (d : Day) : Option Version := inForceOn Version.since Version.all d

/-- § 11.001(a): "Except as otherwise provided by law, to be eligible ... a
person must" (1) be a qualified voter on the day, (2) be a resident of the
territory and (3) satisfy all other requirements. -/
def eligible (f : Facts) : Bool :=
  f.eligibleByOtherLaw ||
    (VoterEligibility.s11_002.a f.voter && f.residentOfTerritory && f.meetsOtherRequirements)

/-- "votes": casts a ballot, counted or not (*Mason*: the
statute requires no count, and provides no defense if the ineligibility is found
before counting). -/
def voted (f : Facts) : Bool := f.castBallot

/-- The reading of the concurring and dissenting opinion in *Mason*: a
provisional ballot that is never counted is not a vote. -/
def votedIfCounted (f : Facts) : Bool := f.castBallot && (!f.provisional || f.counted)

/-- "or attempts to vote". -/
def attempted (f : Facts) : Bool := f.triedToCast && !f.castBallot

/-- "votes or attempts to vote". -/
def votesOrAttempts (f : Facts) : Bool := voted f || attempted f

/-- (a)(1): "votes or attempts to vote in an election in which the person knows
the person is not eligible to vote". Knowing it requires that it be so.
From 2 December 2021 the lead-in adds "knowingly or intentionally". -/
def s64012a1 (v : Version) (f : Facts) : Bool :=
  votesOrAttempts f && !eligible f && f.knewIneligible &&
    (v.rank < Version.v2021.rank || f.actedKnowingly)

/-- The reading the Court of Criminal Appeals rejected in *Mason*: it is enough
that the person knew the circumstances that made them ineligible. -/
def s64012a1_circumstancesReading (f : Facts) : Bool :=
  votesOrAttempts f && !eligible f && f.knewFactsOfIneligibility

/-- (a)(2): "votes or attempts to vote more than once in an election". -/
def s64012a2 (f : Facts) : Bool :=
  votesOrAttempts f && 1 ≤ f.ballotsCastBefore && f.actedKnowingly

/-- (a)(3). Until 1 December 2017: "knowingly impersonates another person and
votes or attempts to vote as the impersonated person". Since: "votes or
attempts to vote a ballot belonging to another person, or by impersonating
another person". -/
def s64012a3 (v : Version) (f : Facts) : Bool :=
  votesOrAttempts f && f.actedKnowingly &&
    (f.impersonated || (v != .v2012 && f.ballotOfAnother))

/-- (a)(4). Until 1 December 2017: "marks or attempts to mark another person's
ballot without the consent of that person". Since: "any portion of another
person's ballot without the consent of that person, or without specific
direction from that person how to mark the ballot". -/
def s64012a4 (v : Version) (f : Facts) : Bool :=
  f.markedAnothersBallot && f.actedKnowingly &&
    (!f.hadConsent || (v != .v2012 && !f.hadDirection))

/-- (a)(5), added 2 December 2021: "votes or attempts to vote in an election in
this state after voting in another state in an election in which a federal
office appears on the ballot and the election day for both states is the same
day". -/
def s64012a5 (v : Version) (f : Facts) : Bool :=
  2 ≤ v.rank && votesOrAttempts f && f.votedInOtherStateSameDayFederal && f.actedKnowingly

/-- (a): does the conduct fall within any subdivision? -/
def offenseIn (v : Version) (f : Facts) : Bool :=
  s64012a1 v f || s64012a2 f || s64012a3 v f || s64012a4 v f || s64012a5 v f

/-- (b). `ofAttempt`: the person "is convicted of an attempt". Before 2 December
2021 and again from 1 September 2023, "a felony of the second degree unless the
person is convicted of an attempt", then a state jail felony. In between, (b)
said only "a Class A misdemeanor", with no attempt clause, so a conviction of an
attempt then falls to Penal Code § 15.01(d), which § 1.018 applies to Election
Code offenses: "one category lower than the offense attempted", a Class B
misdemeanor. -/
def s64012b (v : Version) (ofAttempt : Bool) : Grade :=
  match v with
  | .v2021 => if ofAttempt then .classB else .classA
  | _ => if ofAttempt then .stateJail else .second

/-- The grade of an offense committed on `committed`, under the text then in
force. `none`: no offense, or before 2012 (not modelled). -/
def gradeOn (committed : Day) (f : Facts) (ofAttempt : Bool := false) : Option Grade :=
  (versionOn committed).bind fun v =>
    if offenseIn v f then some (s64012b v ofAttempt) else none

/-- (c) (from 2 December 2021): "A person may not be convicted solely upon the
fact that the person signed a provisional ballot affidavit under Section 63.011
unless corroborated by other evidence that the person knowingly committed the
offense." `true`: (c) bars a conviction on this record. -/
def s64012c (f : Facts) : Bool := f.signedProvisionalAffidavit && !f.evidenceBesidesAffidavit

/-- S.B. 1 § 9.04: does (c) reach this case? It applies whenever the offense was
committed, except to a conviction already final when the Act took effect.
`finalOn` is the day the conviction became final, if it has. -/
def cApplies (finalOn : Option Day) : Bool :=
  match finalOn with
  | none => true
  | some d => decide (date 2021 12 2 < d)

/-- May the person be convicted: an offense under the text of the day it was
committed, not barred by the retroactive (c). -/
def convictable (committed : Day) (f : Facts) (finalOn : Option Day := none) : Bool :=
  (gradeOn committed f).isSome && !(cApplies finalOn && s64012c f)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.EL, "64.012"), (.EL, "11.001"), (.EL, "11.002"), (.EL, "63.011"), (.EL, "1.018"),
   (.EL, "11.004"), (.EL, "112.002"), (.EL, "113.002"), (.EL, "114.002"),
   (.PE, "15.01"), (.PE, "6.03"), (.CN, "1.16")]

#guard citesExist cites

/-- The sections whose amendments since 2012 the dated rules account for. -/
def versioned : List (Code × String) := [(.EL, "64.012"), (.EL, "11.001"), (.EL, "11.002")]

/-- Every version's effective date selects that version, and the day before the
first selects none. -/
theorem versionOn_since :
    ([.v2012, .v2017, .v2021, .v2023] : List Version).all (fun v => versionOn v.since == some v)
      = true ∧ versionOn ⟨Version.v2012.since.n - 1⟩ = none := by decide

/-- An eligible person commits no offense under (a)(1), whatever they believed. -/
theorem eligible_no_a1 (v : Version) (f : Facts) (h : eligible f = true) :
    s64012a1 v f = false := by simp [s64012a1, h]

/-- A former resident who may vote a presidential ballot under § 113.002 is
eligible although not a resident or a registered voter here, so casting it is
not an (a)(1) offense even if she believed she was not eligible. Without that
law the same facts are one. -/
theorem other_law_makes_eligible :
    let f : Facts := { voter := { ageMonths := 480, residentOfState := false },
                       residentOfTerritory := false,
                       castBallot := true, knewIneligible := true,
                       eligibleByOtherLaw := true }
    eligible f = true ∧ gradeOn (date 2024 11 5) f = none ∧
      gradeOn (date 2024 11 5) { f with eligibleByOtherLaw := false } = some .second := by
  decide

/-- The knowledge element matters exactly in this way: without it (a)(1) reaches
no one, even a person the rejected reading would reach. -/
theorem no_knowledge_no_a1 (v : Version) (f : Facts) (h : f.knewIneligible = false) :
    s64012a1 v f = false := by simp [s64012a1, h]

/-- The statute's own "attempts to vote" is inside (a), so a person who is turned
away can commit the offense without casting anything. -/
theorem attempt_is_inside_a (f : Facts) (ht : f.triedToCast = true)
    (hc : f.castBallot = false) : votesOrAttempts f = true := by
  simp [votesOrAttempts, voted, attempted, ht, hc]

/-- (c) never bars a conviction supported by other evidence, and never helps a
person who signed no affidavit. -/
theorem c_needs_affidavit_alone (f : Facts)
    (h : f.evidenceBesidesAffidavit = true ∨ f.signedProvisionalAffidavit = false) :
    s64012c f = false := by
  rcases h with h | h <;> simp [s64012c, h]

/-- While (b) had no attempt clause (2 December 2021 to 31 August 2023), a
conviction of an attempt is one category below the Class A misdemeanor. -/
theorem attempt_grade_without_a_clause :
    s64012b .v2021 false = .classA ∧ s64012b .v2021 true = .classB := by decide

/-- For an attempt conviction before 2021 or after 2023, § 64.012(b) gives a state
jail felony, two categories below the second degree felony: not the one category
of Penal Code § 15.01(d). The specific section states its own grade. -/
theorem attempt_grade_is_not_one_category_lower :
    s64012b .v2012 true = .stateJail ∧ s64012b .v2023 true = .stateJail ∧
      Grade.stateJail ≠ Grade.third := by decide

/-! ### Worked cases -/

/-- A registered adult citizen on supervised release for a final felony who knew
she was ineligible and cast a ballot. -/
def onSupervision : Facts :=
  { voter := { ageMonths := 480, registeredVoter := true,
               felonies := [{ outcome := .convictedFinal }] },
    castBallot := true, knewFactsOfIneligibility := true, knewIneligible := true }

/-- **The grade turns on the date of the offense**: second degree for one committed
in 2016, Class A for one committed in 2022, second degree again in 2024. -/
theorem grade_turns_on_date :
    gradeOn (date 2016 11 8) onSupervision = some .second ∧
    gradeOn (date 2022 11 8) onSupervision = some .classA ∧
    gradeOn (date 2024 11 5) onSupervision = some .second := by decide

/-- The same person who did not know she was ineligible: no offense under the text,
an offense under the reading *Mason* rejected. -/
theorem readings_of_knowledge_differ :
    let f := { onSupervision with knewIneligible := false }
    gradeOn (date 2016 11 8) f = none ∧ s64012a1_circumstancesReading f = true := by decide

/-- A provisional ballot never counted is a vote on the majority's reading and not
on the concurring and dissenting one. -/
theorem uncounted_readings_differ :
    let f := { onSupervision with provisional := true }
    voted f = true ∧ votedIfCounted f = false := by decide

/-- Marking another's ballot with consent but no direction: an offense only since
1 December 2017. -/
theorem consent_without_direction :
    let f : Facts := { voter := { ageMonths := 480, registeredVoter := true },
                       markedAnothersBallot := true, hadConsent := true }
    gradeOn (date 2016 11 8) f = none ∧ gradeOn (date 2018 11 6) f = some .second := by decide

/-- Voting a ballot that belongs to another without posing as anyone: reached only
since 1 December 2017. -/
theorem anothers_ballot_without_impersonation :
    let f : Facts := { voter := { ageMonths := 480, registeredVoter := true },
                       castBallot := true, ballotOfAnother := true }
    gradeOn (date 2016 11 8) f = none ∧ gradeOn (date 2018 11 6) f = some .second := by decide

/-- (c) reaches a 2016 offense still on appeal in December 2021, but not one whose
conviction was already final. -/
theorem c_is_retroactive_to_nonfinal_convictions :
    let f := { onSupervision with signedProvisionalAffidavit := true }
    convictable (date 2016 11 8) f none = false ∧
    convictable (date 2016 11 8) f (some (date 2019 6 1)) = true := by decide

-- A person turned away who knew she was ineligible: still an offense under (a)(1).
example : gradeOn (date 2024 11 5) { onSupervision with castBallot := false, triedToCast := true }
    = some .second := by decide
-- Convicted of an attempt: state jail felony.
example : gradeOn (date 2024 11 5) onSupervision true = some .stateJail := by decide
-- Sentence discharged: eligible, so no offense under (a)(1) whatever she believed.
example : gradeOn (date 2024 11 5) { onSupervision with voter :=
    { ageMonths := 480, registeredVoter := true,
      felonies := [{ outcome := .convictedFinal, sentenceDischarged := true }] } } = none := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `s64012b`, `gradeOn`'s `ofAttempt`. -/
def whatIsAConvictionOfAnAttempt : OpenQuestion where
  sections := [(.EL, "64.012"), (.PE, "15.01"), (.EL, "1.018")]
  question := "Section 64.012(a) itself reaches 'attempts to vote', and (b) lowers the \
    grade when 'the person is convicted of an attempt'. Is a conviction on the 'attempts \
    to vote' words of (a) a conviction of an attempt, or only a conviction of criminal \
    attempt under Penal Code § 15.01?"
  assumed := "Whether the judgment is one of an attempt is an input (`ofAttempt`); \
    conduct charged as 'attempts to vote' is not lowered by that alone."

/-- `cApplies`, `convictable`. -/
def retroactiveCorroboration : OpenQuestion where
  sections := [(.EL, "64.012"), (.CN, "1.16")]
  question := "May § 64.012(c) be applied to an offense committed before 2 December 2021, \
    as S.B. 1 § 9.04 directs, consistently with the retroactive-law clause of Texas \
    Constitution art. I, § 16? (A concurring and dissenting opinion in Mason raised the \
    question; the Court applied (c) without deciding it.)"
  assumed := "Yes: (c) applies to every conviction not final on 2 December 2021 (`cApplies`)."

theorem whatIsAConvictionOfAnAttempt_settled : Settled whatIsAConvictionOfAnAttempt := sorry
theorem retroactiveCorroboration_settled : Settled retroactiveCorroboration := sorry

end CaseLaw

end TxLaw.Rules.EL.IllegalVoting
