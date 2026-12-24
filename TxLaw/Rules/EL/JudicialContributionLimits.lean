import TxLaw.Rules.Core

/-!
# Election Code §§ 253.153, 253.155, 253.157: judicial contribution windows and limits

Part of the Judicial Campaign Fairness Act (Election Code ch. 253, subch. F),
written from the official text as downloaded (current through the 89th
Legislature, 2025): types, then the text clause by clause, then what follows.

What is modelled:
* § 253.153: the period in which a judicial candidate or officeholder may
  accept contributions (from the 210th day before the filing deadline, or the
  vacancy if later, to the 120th day after the election), the (b) exception for
  contributions that defray election expenses, and the treble penalty of (d);
  with § 253.1541, the 60-day window of an appointee to a vacancy.
* § 253.155: the per-contributor limit by office and district population
  ($5,000 statewide; $1,000 / $2,500 / $5,000 by population otherwise), the
  exemption of general-purpose committees (c) and of close relatives
  (§ 253.159), the law-firm-group cap of six times the limit (d-1), the return
  deadline (e) and the treble penalty (f).
* § 1.006(a): a return is timely on the next regular business day when the
  last day under § 253.155(e) or § 253.157(b) is a weekend or holiday
  (`S155.eDue`).
* § 253.171: a political party's get-out-the-vote campaign or written list of
  candidates that meets (1)–(3) is not a contribution and is outside the limits
  of §§ 253.155 and 253.157 (`S171.exempt`).
* § 253.157: the per-committee limit on general-purpose committees (a-1), the
  aggregate cap on all of them (a-2), the return deadline (b) and penalty (c).
* "Statewide judicial office" and "law firm group" as § 253.152 defines them,
  including the Fifteenth Court of Appeals added to (7) in 2025.

Construction: EL 1.003(a) applies the Code Construction Act (Government Code
ch. 311) to every provision of the Election Code, and this file uses it where
it answers a question. GV 311.005(13) makes "including" in § 253.153(b) a term
of enlargement, so the (b) exception reaches every contribution to defray
election expenses (`S153.b`; the narrower alternative is `S153.bNarrow`,
`narrow_alternative_bars_more`). The civil penalty of §§ 253.153(d),
253.155(f) and 253.157(c) is measured by the whole contribution accepted in
violation: (e) and (b) speak of returning "the contribution", and § 253.162(d)
shows the words used when only an excess is meant.

Stated rather than settled, with the file's choice: the Fifteenth Court of
Appeals falls under both § 253.157(a-2)(1) and (a-2)(2)
(`fifteenth_coa_gets_two_caps`; GV 311.025(a) and 311.026 support (1)); and
"the election in which the candidate last appeared on the ballot", read at the
moment of acceptance, shuts an incumbent out until the next election is held
(`past_election_closes_window`; GV 311.021(3) supports the per-cycle reading).

Not modelled: knowledge ("knowingly accept"); what is "in connection with an
election" (§ 253.152(2)) and the separate-election rule of § 253.1621 (the
`prior…` fields are amounts already accepted in connection with the same
election, as an input); who is a "member of a law firm" (§ 253.152(5)–(6));
contributions by a spouse or child (§ 253.158) and to specific-purpose
committees (§ 253.1601), which go into the inputs; the reimbursement limits of
§ 253.162 (only whether a debt is "subject to" them is an input); population
certification (§ 253.167; population is an input); the hearing and factors of
§ 253.176; write-in candidates (§ 253.154); which days are holidays
(§ 1.006(f), an input); how "by name and office sought, office held, or
photograph" groups (§ 253.171(1), one finding). Expenditures § 253.171 takes
out are to be left out of the `prior…` totals, and `S153.allowed`, which speaks
of contributions, is not to be asked about them. Money is in cents; the window
of § 253.153 counts in whole day numbers. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.EL.JudicialContributionLimits

/-! ## 1. Types -/

/-- The offices the subchapter covers. § 253.151(1)–(6). The Fifteenth Court
of Appeals is listed apart because § 253.152(7) makes it statewide. -/
inductive Office where
  /-- § 253.151(1): chief justice or justice, supreme court. -/
  | supremeCourt
  /-- § 253.151(2): presiding judge or judge, court of criminal appeals. -/
  | criminalAppeals
  /-- § 253.151(3), named in § 253.152(7): the Fifteenth Court of Appeals. -/
  | fifteenthCourtOfAppeals
  /-- § 253.151(3): any other court of appeals. -/
  | courtOfAppeals
  /-- § 253.151(4) -/
  | district
  /-- § 253.151(5) -/
  | statutoryCounty
  /-- § 253.151(6) -/
  | statutoryProbate
  deriving DecidableEq, Repr

/-- § 253.152(7): "Statewide judicial office" — supreme court, court of
criminal appeals, or "Court of Appeals for the Fifteenth Court of Appeals District". -/
def Office.statewide : Office → Bool
  | .supremeCourt | .criminalAppeals | .fifteenthCourtOfAppeals => true
  | _ => false

/-- § 253.157(a-2)(2): "the office of chief justice or justice, court of
appeals". The words reach every court of appeals, the Fifteenth included. -/
def Office.isCourtOfAppeals : Office → Bool
  | .fifteenthCourtOfAppeals | .courtOfAppeals => true
  | _ => false

/-- The race a contribution is for. -/
structure Race where
  /-- The office sought or held. -/
  office : Office
  /-- Population of the judicial district, "the territory from which a judicial
  candidate is elected" (§ 253.152(3)), as certified under § 253.167. Used by
  § 253.155(b)(2) and § 253.157(a-2)(2)–(3). -/
  population : Nat := 0
  deriving DecidableEq, Repr

/-- What a party's political expenditure is for. § 253.171. -/
inductive PartyActivity where
  /-- "a generic get-out-the-vote campaign". -/
  | getOutTheVote
  /-- "to create and distribute a written list of" candidates, with the number
  on the list. -/
  | writtenList (candidates : Nat)
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- What § 253.171 asks about a political party's expenditure. -/
structure PartyExpenditure where
  /-- "made by the principal political committee of the state executive
  committee or a county executive committee of a political party" (§ 257.001). -/
  byPrincipalCommittee : Bool
  activity : PartyActivity
  /-- (1): it "identifies the party's candidates by name and office sought,
  office held, or photograph". -/
  identifiesCandidates : Bool
  /-- (2): it includes a "reference to the judicial philosophy or positions on
  issues of the party's judicial candidates". -/
  refersToPhilosophyOrIssues : Bool := false
  /-- (3): whether it is "broadcast, cablecast, published in a newspaper or
  magazine, or placed on a billboard"; (3) requires that it is not. -/
  inMassMedia : Bool := false
  deriving DecidableEq, Repr

/-- One political contribution, and what has already been accepted in
connection with the same election. -/
structure Contribution where
  /-- The contribution, in cents. -/
  amount : Cents
  /-- Already accepted from the same contributor. § 253.155(a), § 253.157(a-1). -/
  priorFromContributor : Cents := 0
  /-- Made by a general-purpose committee (§ 251.001(14)). § 253.155(c), § 253.157. -/
  byGPC : Bool := false
  /-- An individual related to the candidate within the second degree by
  consanguinity. § 253.159. -/
  relative : Bool := false
  /-- The contributor "is part of a law firm group" (§ 253.152(5)). § 253.155(d-1)(1). -/
  lawFirmGroup : Bool := false
  /-- Already accepted "from the same law firm group". § 253.155(d-1)(2).
  **A choice:** this total includes contributions from a general-purpose
  committee in the group, although § 253.155(c) says the section "does not
  apply" to them. § 253.152(5)(B) puts such a committee in the "law firm
  group", and (d-1) is the only use of that term in § 253.155; if the
  committee's contributions were left out of the total too, (5)(B) would do no
  work there, and GV 311.021(2) presumes "the entire statute is intended to be
  effective". The committee's own contribution is still never barred by
  § 253.155 (`law_firm_gpc_reaches_157_not_155`). -/
  priorFromLawFirmGroup : Cents := 0
  /-- Already accepted "from all general-purpose committees". § 253.157(a-2). -/
  priorFromAllGPCs : Cents := 0
  /-- Set when what benefits the candidate is a political party's expenditure,
  which § 253.171 may take out of the limits; `amount` is then its value. -/
  party : Option PartyExpenditure := none
  deriving DecidableEq, Repr

/-- The dates § 253.153 and § 253.1541 count from, as day numbers. -/
structure Calendar where
  /-- "the date an application for a place on the ballot or for nomination by
  convention for the office is required to be filed". § 253.153(a)(1). -/
  filingDeadline : Nat
  /-- "if the election is for an unexpired term". § 253.153(a)(1)(B). -/
  unexpiredTerm : Bool := false
  /-- "the date a vacancy in the office occurs". § 253.153(a)(1)(B). -/
  vacancy : Nat := 0
  /-- "the date of the election in which the candidate or officeholder last
  appeared on the ballot". § 253.153(a)(2). **A choice:** read per election
  cycle, as the last election of the cycle the filing deadline belongs to (the
  general, or the primary or runoff if the candidate went no further). Read at
  the moment of acceptance, the words would shut an incumbent out of the whole
  campaign (`past_election_closes_window`); GV 311.021(3), applied by EL
  1.003(a), presumes "a just and reasonable result is intended". -/
  lastBallotElection : Nat
  /-- § 253.1541: the date an appointee to a vacancy "assumes the duties of
  office"; `none` unless § 253.1541(a) applies (appointed to fill a vacancy,
  holding no other office covered by the subchapter). -/
  appointeeAssumedDuties : Option Nat := none
  deriving DecidableEq, Repr

/-- What a contribution accepted after the § 253.153(a)(2) end is for. -/
structure Purpose where
  /-- "with the intent that it be used to defray expenses incurred in
  connection with an election". § 253.153(b). -/
  defraysElectionExpenses : Bool := false
  /-- It goes to "the repayment of any debt". § 253.153(b). -/
  debtRepayment : Bool := false
  /-- The debt was incurred by a campaign expenditure between the filing
  deadline and the election. § 253.153(b)(1). -/
  debtInFilingToElection : Bool := false
  /-- The debt is "subject to the restrictions prescribed by Sections 253.162
  and 253.1621". § 253.153(b)(2). -/
  debtSubjectTo162 : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

namespace S153

/-- (a)(1)(A): "beginning on ... the 210th day before the date an application
... is required to be filed, if the election is for a full term". -/
def a1A (c : Calendar) : Nat := c.filingDeadline - 210

/-- (a)(1)(B): "the later of the 210th day before" the filing date "or the date
a vacancy in the office occurs, if the election is for an unexpired term". -/
def a1B (c : Calendar) : Nat := max (c.filingDeadline - 210) c.vacancy

/-- (a)(1): the first day of the period. -/
def a1 (c : Calendar) : Nat := if c.unexpiredTerm then a1B c else a1A c

/-- (a)(2): "ending on the 120th day after the date of the election in which
the candidate or officeholder last appeared on the ballot". -/
def a2 (c : Calendar) : Nat := c.lastBallotElection + 120

/-- (b): "Subsection (a)(2) does not apply to a political contribution that
was made and accepted with the intent that it be used to defray expenses
incurred in connection with an election, including the repayment of any debt
that is" (1) incurred between filing and election and (2) subject to
§§ 253.162 and 253.1621.

EL 1.003(a) applies the Code Construction Act, and GV 311.005(13) says
"including" is a term "of enlargement and not of limitation", creating no
presumption "that components not expressed are excluded". So the debts of
(1)–(2) are an example, and every contribution to defray election expenses
escapes (a)(2). The debt fields of `Purpose` do not affect this test. -/
def b (u : Purpose) : Bool := u.defraysElectionExpenses

/-- An alternative to `b`, not the file's reading: a debt repayment qualifies
only if (1) and (2) are met. It rests on giving (1)–(2) work to do, which
GV 311.005 allows only where "context ... requires a different definition";
nothing in § 253.153 says so. Kept to show what the alternative would bar
(`narrow_alternative_bars_more`). -/
def bNarrow (u : Purpose) : Bool :=
  u.defraysElectionExpenses
    && (!u.debtRepayment || (u.debtInFilingToElection && u.debtSubjectTo162))

/-- § 253.1541(b): "Notwithstanding Section 253.153", an appointee "may accept
political contributions beginning on the date the person assumes the duties of
office and ending on the 60th day after that date". -/
def s1541 (c : Calendar) (d : Nat) : Bool :=
  match c.appointeeAssumedDuties with
  | some t => t ≤ d && d ≤ t + 60
  | none => false

/-- (a), with (b) and § 253.1541: may a contribution be accepted on day `d`? -/
def allowed (c : Calendar) (u : Purpose) (d : Nat) : Bool :=
  (a1 c ≤ d && (d ≤ a2 c || b u)) || s1541 c d

/-- (d): "a civil penalty not to exceed three times the amount of the
political contributions accepted in violation". -/
def d (accepted : Cents) : Cents := 3 * accepted

end S153

namespace S171

/-- "for a generic get-out-the-vote campaign or to create and distribute a
written list of two or more candidates". -/
def activity : PartyActivity → Bool
  | .getOutTheVote => true
  | .writtenList n => 2 ≤ n
  | .other => false

/-- § 253.171: the expenditure "is not considered a contribution to a judicial
candidate" who benefits from it "and is not subject to the limits of Section
253.155 or 253.157" if the campaign or list (1) identifies the candidates,
(2) refers to no judicial philosophy or position on issues and (3) is not
broadcast, cablecast, published in a newspaper or magazine, or placed on a
billboard. -/
def exempt (k : Contribution) : Bool :=
  match k.party with
  | some p =>
    p.byPrincipalCommittee && activity p.activity && p.identifiesCandidates
      && !p.refersToPhilosophyOrIssues && !p.inMassMedia
  | none => false

end S171

namespace S155

/-- (b)(1): "for a statewide judicial office". -/
def b1 (r : Race) : Bool := r.office.statewide

/-- (b)(2)(A): "if the population of the judicial district is less than 250,000". -/
def b2A (pop : Nat) : Bool := pop < 250_000

/-- (b)(2)(B): "if the population of the judicial district is 250,000 to one
million", both ends included. -/
def b2B (pop : Nat) : Bool := 250_000 ≤ pop && pop ≤ 1_000_000

/-- (b)(2)(C): "if the population of the judicial district is more than one million". -/
def b2C (pop : Nat) : Bool := 1_000_000 < pop

/-- (b): the limit on contributions from one person. $5,000 under (b)(1);
under (b)(2) "for any other judicial office", $1,000, $2,500 or $5,000. -/
def limit (r : Race) : Cents :=
  if b1 r then 5_000_00
  else if b2A r.population then 1_000_00
  else if b2B r.population then 2_500_00
  else 5_000_00

/-- (c): "This section does not apply to a political contribution made by a
general-purpose committee"; and § 253.159: it "does not apply to an individual
who is related to the candidate ... within the second degree by consanguinity".
Nor does it reach what § 253.171 takes out. -/
def applies (k : Contribution) : Bool := !k.byGPC && !k.relative && !S171.exempt k

/-- (a): contributions "from a person that, in the aggregate, exceed the
contribution limits prescribed by Subsection (b)". -/
def a (r : Race) (k : Contribution) : Bool := limit r < k.priorFromContributor + k.amount

/-- (d-1): "a political contribution in excess of $50 from a person" in a law
firm group, if with all contributions "from the same law firm group" it
"would exceed six times the applicable contribution limit". -/
def d1 (r : Race) (k : Contribution) : Bool :=
  50_00 < k.amount && k.lawFirmGroup && 6 * limit r < k.priorFromLawFirmGroup + k.amount

/-- Accepting `k` violates § 253.155. -/
def violates (r : Race) (k : Contribution) : Bool := applies k && (a r k || d1 r k)

/-- (e): return "not later than the later of" (1) "the last day of the
reporting period in which the contribution is received" or (2) "the fifth day
after the date the contribution is received". § 253.157(b) is word for word the
same. This is the day (e) itself names; the last day a return is timely is
`eDue`. -/
def e (periodEnd received : Nat) : Nat := max periodEnd (received + 5)

/-- (e), and § 253.157(b), with § 1.006(a): "If the last day for performance of
an act is a Saturday, Sunday, or legal state or national holiday, the act is
timely if performed on the next regular business day". `holidays` marks the
holidays of § 1.006(f). -/
def eDue (holidays : Holidays) (periodEnd received : Day) : Day :=
  (periodEnd.later (received.plus 5)).rollPast fun d => isWeekend d || holidays d

/-- (f): "three times the amount of the political contributions accepted in
violation of this section". The unit is the contribution: (e) speaks of "a
political contribution that violates this section" and has "the contribution"
returned whole, and § 253.162(d), two sections on, says "the amount by which
the reimbursement ... exceeds the applicable limit" when it means only an
excess. -/
def f (k : Contribution) : Cents := 3 * k.amount

/-- Not the text's measure, for comparison only: three times the excess over
the (b) limit. (e) and § 253.162(d) point to `f` instead. -/
def fExcess (r : Race) (k : Contribution) : Cents :=
  3 * (k.priorFromContributor + k.amount - limit r)

end S155

namespace S157

/-- (a-1)(1)–(2): from one general-purpose committee, "$25,000" for a
statewide judicial office, "$5,000" for any other. -/
def a1Limit (r : Race) : Cents := if r.office.statewide then 25_000_00 else 5_000_00

/-- (a-1): contributions from a general-purpose committee "that, in the
aggregate, exceed" the (a-1) limit. -/
def a1 (r : Race) (k : Contribution) : Bool :=
  k.byGPC && a1Limit r < k.priorFromContributor + k.amount

/-- (a-2)(1): "for a statewide judicial office, $300,000". -/
def a2_1 (r : Race) : Bool := r.office.statewide

/-- (a-2)(2)(A): court of appeals, "$75,000, if the population of the judicial
district is more than one million". -/
def a2_2A (r : Race) : Bool := r.office.isCourtOfAppeals && 1_000_000 < r.population

/-- (a-2)(2)(B): court of appeals, "$52,500, if the population of the judicial
district is one million or less". -/
def a2_2B (r : Race) : Bool := r.office.isCourtOfAppeals && r.population ≤ 1_000_000

/-- (a-2)(3): "an office other than an office included under Subdivision (1) or (2)". -/
def a2_3 (r : Race) : Bool := !r.office.statewide && !r.office.isCourtOfAppeals

/-- (a-2)(3)(A): "$52,500, if the population ... is more than one million". -/
def a2_3A (r : Race) : Bool := a2_3 r && 1_000_000 < r.population

/-- (a-2)(3)(B): "$30,000, if the population ... is 250,000 to one million". -/
def a2_3B (r : Race) : Bool := a2_3 r && 250_000 ≤ r.population && r.population ≤ 1_000_000

/-- (a-2)(3)(C): "$15,000, if the population ... is less than 250,000". -/
def a2_3C (r : Race) : Bool := a2_3 r && r.population < 250_000

/-- Every aggregate cap (a-2) gives for the race, in the order of its subdivisions. -/
def a2Caps (r : Race) : List Cents :=
  (if a2_1 r then [300_000_00] else []) ++ (if a2_2A r then [75_000_00] else [])
    ++ (if a2_2B r then [52_500_00] else []) ++ (if a2_3A r then [52_500_00] else [])
    ++ (if a2_3B r then [30_000_00] else []) ++ (if a2_3C r then [15_000_00] else [])

/-- The aggregate cap under (a-2). **A choice:** where (1) and (2) both apply
(the Fifteenth Court of Appeals, `fifteenth_coa_gets_two_caps`), (1) governs.
§ 253.157 does not rank them. The Code Construction Act, applied by EL
1.003(a), points to (1): under GV 311.025(a) "the statute latest in date of
enactment prevails", and § 253.152(7) was amended to add the Fifteenth Court
in 2025 (H.B. 16), after (a-2) was enacted in 2019; under GV 311.026(b) the
special provision, the one naming that court, prevails over the general one
for all courts of appeals. Both rules apply only to an irreconcilable conflict,
which is why the point is still recorded. -/
def a2Cap (r : Race) : Cents :=
  if a2_1 r then 300_000_00
  else if a2_2A r then 75_000_00
  else if a2_2B r then 52_500_00
  else if a2_3A r then 52_500_00
  else if a2_3B r then 30_000_00
  else 15_000_00

/-- (a-2): "a political contribution in excess of $50 from a general-purpose
committee" that with "all political contributions from all general-purpose
committees" would exceed the (a-2) cap. -/
def a2 (r : Race) (k : Contribution) : Bool :=
  k.byGPC && 50_00 < k.amount && a2Cap r < k.priorFromAllGPCs + k.amount

/-- Accepting `k` violates § 253.157: (a-1) or (a-2), for what § 253.171 does
not take out. -/
def violates (r : Race) (k : Contribution) : Bool := !S171.exempt k && (a1 r k || a2 r k)

/-- (c): "a civil penalty not to exceed three times the amount of the
political contributions accepted in violation of this section"; the whole
contribution, as under § 253.155(f). -/
def c (k : Contribution) : Cents := 3 * k.amount

end S157

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.EL, "253.153"), (.EL, "253.155"), (.EL, "253.157"), (.EL, "253.151"),
   (.EL, "253.152"), (.EL, "253.1541"), (.EL, "253.158"), (.EL, "253.159"),
   (.EL, "253.1601"), (.EL, "253.162"), (.EL, "253.1621"), (.EL, "253.167"),
   (.EL, "253.176"), (.EL, "251.001"), (.EL, "1.003"), (.EL, "253.171"), (.EL, "257.001"),
   (.EL, "1.006"), (.GV, "311.005"),
   (.GV, "311.021"), (.GV, "311.025"), (.GV, "311.026")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

open S155

/-! ### Population bands -/

/-- The three bands of § 253.155(b)(2) leave no gap and do not overlap: every
population is in exactly one. -/
theorem s155_bands_partition (pop : Nat) :
    [b2A pop, b2B pop, b2C pop].count true = 1 := by
  simp only [b2A, b2B, b2C]
  by_cases h1 : pop < 250_000 <;> by_cases h2 : pop ≤ 1_000_000 <;>
    simp [h1, h2, List.count_cons] <;> omega

/-- Exactly one million is in the middle band, not the top: "250,000 to one
million" includes its upper end, and "more than one million" excludes it. -/
theorem one_million_is_middle : b2B 1_000_000 = true ∧ b2C 1_000_000 = false := by decide

/-- § 253.157(a-2)(3) draws its bands where § 253.155(b)(2) does: for an office
under (a-2)(3), each band of one is the same band of the other. -/
theorem s157_bands_match_s155 (r : Race) (h : S157.a2_3 r = true) :
    S157.a2_3A r = b2C r.population ∧ S157.a2_3B r = b2B r.population
      ∧ S157.a2_3C r = b2A r.population := by
  simp [S157.a2_3A, S157.a2_3B, S157.a2_3C, b2A, b2B, b2C, h]

/-- § 253.157(a-2) gives every race at least one cap. -/
theorem a2_never_silent (r : Race) : S157.a2Caps r ≠ [] := by
  rcases r with ⟨o, p⟩
  simp only [S157.a2Caps, S157.a2_1, S157.a2_2A, S157.a2_2B, S157.a2_3A, S157.a2_3B,
    S157.a2_3C, S157.a2_3]
  cases o <;> simp [Office.statewide, Office.isCourtOfAppeals] <;>
    by_cases h1 : 1_000_000 < p <;> by_cases h2 : 250_000 ≤ p <;>
    by_cases h3 : p ≤ 1_000_000 <;> by_cases h4 : p < 250_000 <;>
    simp [h1, h2, h3, h4] <;> omega

/-- **Two caps for one office.** A justice of the Fifteenth Court of Appeals
holds a "statewide judicial office" (§ 253.152(7)), so (a-2)(1) gives $300,000;
the office is also "chief justice or justice, court of appeals", so (a-2)(2)(A)
gives $75,000 for a district over one million. (a-2)(3) excludes offices under
(1) or (2), but nothing ranks (1) against (2). `a2Cap` takes (1). -/
theorem fifteenth_coa_gets_two_caps :
    S157.a2Caps { office := .fifteenthCourtOfAppeals, population := 30_000_000 }
      = [300_000_00, 75_000_00] := by
  simp [S157.a2Caps, S157.a2_1, S157.a2_2A, S157.a2_2B, S157.a2_3A, S157.a2_3B,
    S157.a2_3C, S157.a2_3, Office.statewide, Office.isCourtOfAppeals]

/-- Off the Fifteenth Court of Appeals, (a-2) gives exactly one cap. -/
theorem one_cap_elsewhere (r : Race) (h : r.office ≠ .fifteenthCourtOfAppeals) :
    (S157.a2Caps r).length = 1 := by
  rcases r with ⟨o, p⟩
  simp only [S157.a2Caps, S157.a2_1, S157.a2_2A, S157.a2_2B, S157.a2_3A, S157.a2_3B,
    S157.a2_3C, S157.a2_3]
  cases o <;> simp at h <;> simp [Office.statewide, Office.isCourtOfAppeals] <;>
    by_cases h1 : 1_000_000 < p <;> by_cases h2 : 250_000 ≤ p <;>
    by_cases h3 : p ≤ 1_000_000 <;> by_cases h4 : p < 250_000 <;>
    simp [h1, h2, h3, h4] <;> omega

/-! ### Limits -/

/-- Outside statewide office, a larger district never has a lower
per-contributor limit under § 253.155(b)(2). -/
theorem s155_limit_monotone (o : Office) (h : o.statewide = false) (p q : Nat) (hpq : p ≤ q) :
    limit { office := o, population := p } ≤ limit { office := o, population := q } := by
  simp only [limit, b1, b2A, b2B, h]
  by_cases h1 : p < 250_000 <;> by_cases h2 : p ≤ 1_000_000 <;> by_cases h5 : 250_000 ≤ p <;>
    by_cases h3 : q < 250_000 <;> by_cases h4 : q ≤ 1_000_000 <;> by_cases h6 : 250_000 ≤ q <;>
    simp [h1, h2, h3, h4, h5, h6] <;> omega

/-- The aggregate caps of § 253.157(a-2) are ordered by office: for one
population, a district court is capped below a court of appeals, and a court of
appeals below a statewide court. -/
theorem s157_caps_ordered (pop : Nat) :
    S157.a2Cap { office := .district, population := pop }
        < S157.a2Cap { office := .courtOfAppeals, population := pop } ∧
      S157.a2Cap { office := .courtOfAppeals, population := pop }
        < S157.a2Cap { office := .supremeCourt, population := pop } := by
  simp only [S157.a2Cap, S157.a2_1, S157.a2_2A, S157.a2_2B, S157.a2_3A, S157.a2_3B,
    S157.a2_3, Office.statewide, Office.isCourtOfAppeals]
  by_cases h1 : 1_000_000 < pop <;> by_cases h2 : 250_000 ≤ pop <;>
    by_cases h3 : pop ≤ 1_000_000 <;> simp [h1, h2, h3] <;> omega

/-- One general-purpose committee at its (a-1) limit never reaches the (a-2)
aggregate cap on its own: the aggregate cap is at least three times the
per-committee limit. -/
theorem one_gpc_below_aggregate (r : Race) : 3 * S157.a1Limit r ≤ S157.a2Cap r := by
  unfold S157.a1Limit S157.a2Cap S157.a2_1
  by_cases h : r.office.statewide = true <;> simp only [h, ite_true, ite_false, Bool.false_eq_true]
  · decide
  · repeat' split
    all_goals decide

/-- A contribution of $50 or less is never barred by the law-firm-group cap of
§ 253.155(d-1), however much the group has already given. -/
theorem fifty_dollars_escapes_d1 (r : Race) (k : Contribution) (h : k.amount ≤ 50_00) :
    d1 r k = false := by
  have : ¬ (50_00 < k.amount) := by simp only [Cents] at *; omega
  simp [d1, this]

/-- (d-1) is "in addition to" (a), and reaches what (a) allows: a lawyer's
first $1,000 in a district of 500,000 is under the $2,500 limit, but the
firm's group has given $15,000, six times that limit. -/
theorem d1_bars_what_a_allows :
    let r : Race := { office := .district, population := 500_000 }
    let k : Contribution := { amount := 1_000_00, lawFirmGroup := true,
                              priorFromLawFirmGroup := 15_000_00 }
    a r k = false ∧ d1 r k = true ∧ S155.violates r k = true := by
  simp [a, d1, S155.violates, applies, S171.exempt, limit, b1, b2A, b2B, Office.statewide]

/-- A law firm's general-purpose committee (§ 253.152(5)(B)) gives $6,000 to a
district judge in a district of 500,000, after the group has given $10,000.
The (d-1) words are met ($16,000 is over six times $2,500), but § 253.155(c)
takes the committee's contribution out of the section; it is § 253.157(a-1)
($5,000 from one committee) that bars it. -/
theorem law_firm_gpc_reaches_157_not_155 :
    let r : Race := { office := .district, population := 500_000 }
    let k : Contribution := { amount := 6_000_00, byGPC := true, lawFirmGroup := true,
                              priorFromLawFirmGroup := 10_000_00 }
    d1 r k = true ∧ S155.violates r k = false ∧ S157.violates r k = true := by
  simp [d1, S155.violates, applies, S171.exempt, limit, b1, b2A, b2B, Office.statewide,
    S157.violates, S157.a1, S157.a1Limit]

/-- § 253.159 decides the case: $6,000 from one individual to a district judge
in a district of 4,700,000 violates § 253.155 ($5,000), and the same
contribution from the judge's parent or sibling does not. -/
theorem relative_exception_decides :
    let r : Race := { office := .district, population := 4_700_000 }
    S155.violates r { amount := 6_000_00 } = true
      ∧ S155.violates r { amount := 6_000_00, relative := true } = false := by
  simp [S155.violates, applies, S171.exempt, a, limit, b1, b2A, b2B, Office.statewide]

/-- What § 253.171 takes out violates neither § 253.155 nor § 253.157, whatever
its value and whatever the race. -/
theorem party_exempt_escapes_limits (r : Race) (k : Contribution) (h : S171.exempt k = true) :
    S155.violates r k = false ∧ S157.violates r k = false := by
  simp [S155.violates, applies, S157.violates, h]

/-! ### The return deadline -/

/-- § 253.155(e), § 253.157(b): the day (e) names is never earlier than the
fifth day after receipt. -/
theorem return_at_least_day_five (periodEnd received : Nat) :
    received + 5 ≤ e periodEnd received := Nat.le_max_right _ _

/-- … nor earlier than the end of the reporting period. -/
theorem return_at_least_period_end (periodEnd received : Nat) :
    periodEnd ≤ e periodEnd received := Nat.le_max_left _ _

/-- § 1.006(a) only moves the deadline later than the day (e) names. -/
theorem return_due_not_before_e (holidays : Holidays) (periodEnd received : Day) :
    e periodEnd.n received.n ≤ (eDue holidays periodEnd received).n := by
  have h : (periodEnd.later (received.plus 5)).n = e periodEnd.n received.n := by
    rw [Day.later_n]; rfl
  rw [← h]
  exact LawCore.Day.le_rollPast _ _ _

/-! ### Penalties -/

/-- $800 then $500 from one person, limit $1,000: the $500 is "the
contribution" that violates § 253.155 and must be returned under (e), so the
(f) penalty runs to three times $500. Measured by the $300 excess, as the
comparison `fExcess` does, it would stop at $900. -/
theorem penalty_on_whole_contribution :
    let r : Race := { office := .district, population := 100_000 }
    let k : Contribution := { amount := 500_00, priorFromContributor := 800_00 }
    S155.violates r k = true ∧ f k = 1_500_00 ∧ fExcess r k = 900_00 := by
  simp [S155.violates, applies, S171.exempt, a, f, fExcess, limit, b1, b2A, Office.statewide]

/-- If what was accepted before was within the limit, the excess measure never
exceeds the text's measure. -/
theorem excess_reading_smaller (r : Race) (k : Contribution)
    (h : k.priorFromContributor ≤ limit r) : fExcess r k ≤ f k := by
  unfold fExcess f
  simp only [Cents] at *
  omega

/-! ### The window of § 253.153 -/

/-- "The 210th day before" the filing date, computed two ways: subtracting from
the deadline, or adding to the day. They agree on every day, even near day 0. -/
theorem a1A_two_ways (c : Calendar) (d : Nat) :
    S153.a1A c ≤ d ↔ c.filingDeadline ≤ d + 210 := by
  unfold S153.a1A; omega

/-- (a)(1)(B) only narrows: an unexpired term never opens earlier than a full term would. -/
theorem unexpired_starts_no_earlier (c : Calendar) : S153.a1A c ≤ S153.a1B c := by
  unfold S153.a1A S153.a1B; omega

/-- (b) only widens the window: what (a) allows, (b) does not take away. -/
theorem b_only_widens (c : Calendar) (u : Purpose) (d : Nat)
    (h : S153.allowed c {} d = true) : S153.allowed c u d = true := by
  simp only [S153.allowed, S153.b, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at *
  rcases h with ⟨h1, h2 | h2⟩ | h
  · exact Or.inl ⟨h1, Or.inl h2⟩
  · simp at h2
  · exact Or.inr h

/-- (b) does not reach back before (a)(1): a debt contribution is still barred
before the 210th day before the filing deadline. -/
theorem b_does_not_open_early (c : Calendar) (u : Purpose) (d : Nat)
    (hd : d < S153.a1 c) (hn : c.appointeeAssumedDuties = none) :
    S153.allowed c u d = false := by
  have : ¬ (S153.a1 c ≤ d) := by omega
  simp [S153.allowed, S153.s1541, hn, this]

/-- The narrow alternative to (b) never lets in what `b` keeps out. -/
theorem narrow_alternative_within_b (u : Purpose) (h : S153.bNarrow u = true) :
    S153.b u = true := by
  simp only [S153.bNarrow, Bool.and_eq_true] at h
  exact h.1

/-- What the narrow alternative would bar and GV 311.005(13) does not: a
contribution accepted 200 days after the election to repay a debt incurred
before the filing deadline. (b)(1) is not met, but under § 311.005(13) the
listed debts do not exclude other election expenses, so (a)(2) does not apply
to it. Under `bNarrow` the same contribution would fall outside the window. -/
theorem narrow_alternative_bars_more :
    let c : Calendar := { filingDeadline := 1000, lastBallotElection := 1300 }
    let u : Purpose := { defraysElectionExpenses := true, debtRepayment := true,
                         debtSubjectTo162 := true }
    S153.allowed c u 1500 = true
      ∧ (decide (S153.a1 c ≤ 1500) && (decide (1500 ≤ S153.a2 c) || S153.bNarrow u)) = false := by
  decide

/-- **"Last appeared", read at the moment of acceptance.** Until the next
election is held, the election in which an incumbent "last appeared on the
ballot" is the previous one. If the field held it, an incumbent whose last
election was more than 330 days before the next filing deadline could accept
nothing (absent the (b) exception and § 253.1541) on any day before the next
election: (a)(2) would end before (a)(1) begins. Only from the new election day
would a window reopen, after the campaign. The theorem fixes the field, so it
speaks only of the days while the previous election is still the last; it is
why `lastBallotElection` is read per cycle, on GV 311.021(3) ("a just and
reasonable result is intended"). -/
theorem past_election_closes_window (c : Calendar) (d : Nat)
    (h : c.lastBallotElection + 120 + 210 < c.filingDeadline) (hfull : c.unexpiredTerm = false)
    (hn : c.appointeeAssumedDuties = none) : S153.allowed c {} d = false := by
  unfold S153.allowed S153.a1 S153.a1A S153.a2 S153.s1541
  rw [hfull, hn]
  have key : c.filingDeadline - 210 ≤ d → ¬ (d ≤ c.lastBallotElection + 120) := by omega
  generalize c.filingDeadline - 210 = s at key ⊢
  generalize c.lastBallotElection + 120 = t at key ⊢
  by_cases h1 : s ≤ d
  · simp [h1, key h1, S153.b]
  · simp [h1]

/-- § 253.1541 opens a window § 253.153 does not: an appointee who assumes
office on day 1000, 400 days before the next filing deadline, may accept on day
1030, which is before the (a)(1) start. -/
theorem appointee_window_reaches_further :
    let c : Calendar := { filingDeadline := 1400, unexpiredTerm := true, vacancy := 990,
                          lastBallotElection := 1600, appointeeAssumedDuties := some 1000 }
    1030 < S153.a1 c ∧ S153.allowed c {} 1030 = true := by
  decide

/-! ### Worked cases -/

-- A district judge in a district of 4,700,000: $5,000 per person; a cent more violates.
example : limit { office := .district, population := 4_700_000 } = 5_000_00 := by
  simp [limit, b1, b2A, b2B, Office.statewide]
example : S155.violates { office := .district, population := 4_700_000 }
    { amount := 5_000_01 } = true := by
  simp [S155.violates, applies, S171.exempt, a, limit, b1, b2A, b2B, Office.statewide]
-- A supreme court justice: $5,000, whatever the population input says.
example : limit { office := .supremeCourt, population := 0 } = 5_000_00 := by
  simp [limit, b1, Office.statewide]
-- A general-purpose committee may give a supreme court candidate $25,000, not more.
example : S157.violates { office := .supremeCourt } { amount := 25_000_00, byGPC := true }
    = false := by
  simp [S157.violates, S171.exempt, S157.a1, S157.a2, S157.a1Limit, S157.a2Cap, S157.a2_1,
    Office.statewide]
example : S157.violates { office := .supremeCourt } { amount := 25_000_01, byGPC := true }
    = true := by
  simp [S157.violates, S171.exempt, S157.a1, S157.a1Limit, Office.statewide]
-- A $40 committee contribution escapes the (a-2) aggregate cap even after $15,000 from committees.
example : S157.violates { office := .district, population := 100_000 }
    { amount := 40_00, byGPC := true, priorFromAllGPCs := 15_000_00 } = false := by
  simp [S157.violates, S171.exempt, S157.a1, S157.a2, S157.a1Limit, Office.statewide]
-- A county party's principal committee spends $10,000 on a written list of its
-- judicial candidates by name and office: outside the $5,000 limit of (a-1)(2).
-- The same list saying what the candidates think about an issue is inside it.
#guard S157.violates { office := .district, population := 500_000 }
    { amount := 10_000_00, byGPC := true,
      party := some { byPrincipalCommittee := true, activity := .writtenList 5,
                      identifiesCandidates := true } } = false
#guard S157.violates { office := .district, population := 500_000 }
    { amount := 10_000_00, byGPC := true,
      party := some { byPrincipalCommittee := true, activity := .writtenList 5,
                      identifiesCandidates := true, refersToPhilosophyOrIssues := true } } = true
-- A "list" of one candidate is not a list of two or more.
#guard S157.violates { office := .district, population := 500_000 }
    { amount := 10_000_00, byGPC := true,
      party := some { byPrincipalCommittee := true, activity := .writtenList 1,
                      identifiesCandidates := true } } = true
-- Window: filing deadline day 1000, general election day 1300 (full term): days 790 to 1420.
example : S153.allowed { filingDeadline := 1000, lastBallotElection := 1300 } {} 789 = false := by
  decide
example : S153.allowed { filingDeadline := 1000, lastBallotElection := 1300 } {} 790 = true := by
  decide
example : S153.allowed { filingDeadline := 1000, lastBallotElection := 1300 } {} 1420 = true := by
  decide
example : S153.allowed { filingDeadline := 1000, lastBallotElection := 1300 } {} 1421 = false := by
  decide
-- Received day 10 in a reporting period ending day 12: (e) names day 15.
example : e 12 10 = 15 := by decide
-- Received 1 November 2022 in a period ending Saturday 31 December 2022, with
-- Monday 2 January the holiday for New Year's Day: Tuesday 3 January is timely.
#guard S155.eDue (· == date 2023 1 2) (date 2022 12 31) (date 2022 11 1) = date 2023 1 3
-- A last day that is a business day stays.
#guard S155.eDue noHolidays (date 2022 6 30) (date 2022 6 1) = date 2022 6 30
-- Treble penalty on $2,000 accepted outside the § 253.153 window: up to $6,000.
example : S153.d 2_000_00 = 6_000_00 := by simp [S153.d]
-- Treble penalty under § 253.157(c) on a $6,000 committee contribution: up to $18,000.
example : S157.c { amount := 6_000_00, byGPC := true } = 18_000_00 := by simp [S157.c]

/-! ### Questions for case law

Written down, not decided. Each `Settled` stub below is a placeholder for a
citation; nothing proved in this file depends on one. -/

namespace CaseLaw

/-- `fifteenth_coa_gets_two_caps`. -/
def fifteenthCoaCap : OpenQuestion where
  sections := [(.EL, "253.157"), (.EL, "253.152")]
  question := "Is the § 253.157(a-2) aggregate cap for the Fifteenth Court of Appeals \
    $300,000 under (a-2)(1) or the court-of-appeals figure under (a-2)(2)?"
  assumed := "(a-2)(1), $300,000 (`a2Cap`), on GV 311.025(a) and 311.026(b)."

/-- `past_election_closes_window`. -/
def lastAppeared : OpenQuestion where
  sections := [(.EL, "253.153"), (.GV, "311.021")]
  question := "Is 'the election in which the candidate last appeared on the ballot' in \
    § 253.153(a)(2) fixed at the time of acceptance, or the last election of the cycle?"
  assumed := "The last election of the cycle (`Calendar.lastBallotElection`), on \
    GV 311.021(3)."

/-- `S153.b`, `S153.allowed`, `narrow_alternative_bars_more`. -/
def includingDebts : OpenQuestion where
  sections := [(.EL, "253.153"), (.GV, "311.005")]
  question := "In § 253.153(b), does every contribution made to defray election expenses \
    escape (a)(2), with the debts of (b)(1)-(2) only an example ('including'), or must a \
    contribution that repays a debt meet (b)(1) and (b)(2)?"
  assumed := "Every such contribution escapes (a)(2) (`S153.b`), on GV 311.005(13); \
    the narrow reading is `S153.bNarrow`."

/-- `S153.d`, `S155.f`, `S157.c` and the penalty theorems beside `fExcess`. -/
def penaltyMeasure : OpenQuestion where
  sections := [(.EL, "253.153"), (.EL, "253.155"), (.EL, "253.157"), (.EL, "253.162")]
  question := "Is 'the amount of the political contributions accepted in violation' in \
    §§ 253.153(d), 253.155(f) and 253.157(c) the whole contribution that crosses a limit, \
    or only the part of it over the limit?"
  assumed := "The whole contribution (`S155.f`, `S157.c`), as (e) and § 253.157(b) return \
    'the contribution' and § 253.162(d) names an excess when it means one; `fExcess` is \
    for comparison only."

/-- `Contribution.priorFromLawFirmGroup`, `S155.d1`. -/
def lawFirmGroupGpc : OpenQuestion where
  sections := [(.EL, "253.155"), (.EL, "253.152"), (.GV, "311.021")]
  question := "Under § 253.155(d-1)(2), do contributions from a general-purpose committee in \
    the law firm group (§ 253.152(5)(B)) count toward the group's six-times total, although \
    § 253.155(c) says the section does not apply to that committee's contributions?"
  assumed := "They count toward the total (`priorFromLawFirmGroup`), on GV 311.021(2); the \
    committee's own contribution is never barred by § 253.155 (`S155.applies`)."

theorem fifteenthCoaCap_settled : Settled fifteenthCoaCap := sorry
theorem lastAppeared_settled : Settled lastAppeared := sorry
theorem includingDebts_settled : Settled includingDebts := sorry
theorem penaltyMeasure_settled : Settled penaltyMeasure := sorry
theorem lawFirmGroupGpc_settled : Settled lawFirmGroupGpc := sorry

end CaseLaw

end TxLaw.Rules.EL.JudicialContributionLimits
