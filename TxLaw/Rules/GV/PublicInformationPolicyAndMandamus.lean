import TxLaw.Rules.Core

/-!
# Public information: the policy, confidential information, and suit for mandamus

Government Code §§ 552.001, 552.101 and 552.321, from the official text as
downloaded (current through the 89th Legislature, 2025), with the neighbours
they turn on. The transition clauses are read from the enrolled bill of S.B. 943
(86th Legislature, 2019).

**Modelled.**
* § 552.001: the entitlement to information about government, "unless otherwise
  expressly provided by law", and the two rules of liberal construction.
* § 552.101: the exception for information confidential by law, by the kind of
  law that makes it so. With it §§ 552.006 and 552.007 (the chapter authorizes
  no other withholding; what a body may release on its own).
* § 552.321: who may sue for mandamus, against whom, on what refusal, in which
  county, and the requestor's suit under Subchapter J. With it § 552.326 (the
  exceptions a governmental body may still raise in the suit), the second
  sentence of § 552.324(b) (the body that did not sue in 30 days "shall comply"
  with the attorney general's decision), as it bears on what the writ may compel,
  and § 552.323(a) (costs and attorney fees).

**Transition.** § 552.321(c) and Subchapter J were added by S.B. 943, effective
January 1, 2020. The Act's changes "apply only to a request for public
information that is received ... on or after" that day (SECTION 10), and
Subchapter J "applies only to a contract described by that subchapter that is
executed on or after" it (SECTION 11). `S321.c` asks for both days.

**Not modelled.**
* What is "public information" (§ 552.002, including (d), protected health
  information) and what is a "governmental body" (the list in § 552.003(1)(A)):
  findings. Only the exclusion of the judiciary shows, as a defendant.
* The other exceptions of Subchapter C, and what any constitution, statute or
  decision actually makes confidential (`PersonalInformationExceptions` reads
  §§ 552.117, 552.1175 and 552.137).
* The request for an attorney general decision and its deadlines
  (`PublicInformationDeadlines`), and the presumption of § 552.302.
* § 552.3215 (declaratory and injunctive relief brought by the State), a
  separate remedy with its own complaint procedure, except that fees in such an
  action are reached by § 552.323(a); § 552.322 (a protective order, which the
  court "may" enter) and § 552.3221 (inspection in camera: the information "may"
  be filed, but once it is, (b)–(d) say how the court and the clerk "shall" seal
  and keep it); suits to withhold (§§ 552.324(a), the deadline clause for the
  offense defense in § 552.324(b), 552.325, 552.327 and § 552.323(b)).
* The offenses of §§ 552.352 and 552.353.
* What Subchapter J requires (§§ 552.371–552.376), including which contracts it
  describes: a finding that there is an unmet requirement.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.PublicInformationPolicyAndMandamus

/-- A Texas county, by name. -/
abbrev County := String

/-! ## § 552.001: policy and construction -/

/-- What a piece of information is about. § 552.001(a) -/
inductive Subject where
  /-- "the affairs of government" -/
  | affairsOfGovernment
  /-- "the official acts of public officials and employees" -/
  | officialActs
  /-- Neither. -/
  | neither
  deriving DecidableEq, Repr

/-- The two results a reading of a provision can give a request. -/
inductive Answer where
  | grant | withhold
  deriving DecidableEq, Repr

namespace S001

/-- (a): "it is the policy of this state that each person is entitled, unless
otherwise expressly provided by law, at all times to complete information about
the affairs of government and the official acts of public officials and
employees." This states the policy; the suit that enforces it is § 552.321.
`false` for a matter that is neither means only that (a) says nothing of it. -/
def a (subject : Subject) (expresslyProvidedOtherwise : Bool) : Bool :=
  subject != .neither && !expresslyProvidedOtherwise

/-- (b): "This chapter shall be liberally construed in favor of granting a
request for information." ((a) adds: "liberally construed to implement this
policy.") The inputs are findings: which results the provision being read, taken
in its context, reasonably bears. The canon does not supply a reading the text
and context do not bear (Greater Houston Partnership v. Paxton,
`CaseLaw.liberalConstructionAndText_ruling`). **A choice:** where both results
remain reasonable, the granting one is taken. The words say "in favor of
granting", not that every such tie is decided whatever other canons show
(`CaseLaw.liberalConstructionTie`). `none`: the provision bears neither. -/
def b (grantingReasonable withholdingReasonable : Bool) : Option Answer :=
  if grantingReasonable then some .grant
  else if withholdingReasonable then some .withhold
  else none

end S001

#guard S001.a .affairsOfGovernment false
#guard S001.a .officialActs false
#guard !S001.a .officialActs true
#guard !S001.a .neither false
#guard S001.b true true = some .grant
#guard S001.b false true = some .withhold
#guard S001.b true false = some .grant
#guard S001.b false false = none

/-! ## §§ 552.006 and 552.007: withholding and voluntary disclosure -/

/-- § 552.006: "This chapter does not authorize the withholding of public
information or limit the availability of public information to the public,
except as expressly provided by this chapter." `true`: the chapter allows the
withholding. -/
def s006 (expresslyProvidedByChapter : Bool) : Bool := expresslyProvidedByChapter

#guard s006 true && !s006 false

/-- Whom a voluntary release is open to. § 552.007(b) -/
inductive Audience where
  | anyPerson | chosenPersonsOnly
  deriving DecidableEq, Repr

namespace S007

/-- (a): "This chapter does not prohibit a governmental body or its officer for
public information from voluntarily making part or all of its information
available to the public, unless the disclosure is expressly prohibited by law or
the information is confidential under law." `true`: the chapter does not stand
in the way. -/
def a (expresslyProhibitedByLaw confidentialUnderLaw : Bool) : Bool :=
  !(expresslyProhibitedByLaw || confidentialUnderLaw)

/-- (b): "Public information made available under Subsection (a) must be made
available to any person." `true`: (b) is satisfied. -/
def b (releasedUnderA : Bool) (openTo : Audience) : Bool :=
  !releasedUnderA || openTo == .anyPerson

end S007

#guard S007.a false false
#guard !S007.a true false
#guard !S007.a false true
#guard S007.b true .anyPerson
#guard !S007.b true .chosenPersonsOnly
#guard S007.b false .chosenPersonsOnly

/-! ## § 552.101: information confidential by law -/

/-- What is said to make information confidential. § 552.101 names the first
three. -/
inductive Source where
  /-- "constitutional": state or federal. -/
  | constitution
  /-- "statutory": state or federal; the section does not say "of this state". -/
  | statute
  /-- "by judicial decision" -/
  | judicialDecision
  /-- A rule of court, such as a rule of evidence or procedure. -/
  | courtRule
  /-- An agency's rule or a local ordinance, with no statute behind the
  confidentiality. -/
  | ruleOrOrdinance
  /-- A promise or a contract. -/
  | promiseOrContract
  deriving DecidableEq, Repr

/-- "confidential by law, either constitutional, statutory, or by judicial
decision". **A choice:** "either ... or" is read as the whole list, so a court
rule or an ordinance standing alone is not one of the three
(`CaseLaw.confidentialByRule`). A promise is not law at all. Where a statute
gives a rule or ordinance its confidentiality, list `statute`. -/
def Source.named : Source → Bool
  | .constitution | .statute | .judicialDecision => true
  | .courtRule | .ruleOrOrdinance | .promiseOrContract => false

/-- § 552.101: "Information is excepted from the requirements of Section 552.021
if it is information considered to be confidential by law, either
constitutional, statutory, or by judicial decision." The list holds everything
said to make the information confidential; one named source is enough. `false`
leaves the other exceptions of Subchapter C open. -/
def s101 (confidentialUnder : List Source) : Bool := confidentialUnder.any Source.named

#guard s101 [.constitution]
#guard s101 [.statute]
#guard s101 [.judicialDecision]
#guard s101 [.courtRule, .judicialDecision]
#guard !s101 [.courtRule]
#guard !s101 [.ruleOrOrdinance]
#guard !s101 [.promiseOrContract]
#guard !s101 []

/-! ## § 552.326: exceptions that may still be raised in the suit -/

/-- One exception to disclosure that the information falls within. -/
structure Claimed where
  /-- It is an exception "within Subchapter C" (§ 552.101 is one). -/
  inSubchapterC : Bool := true
  /-- The body "properly raised" it "before the attorney general in connection
  with its request for a decision regarding the matter under Subchapter G". (a) -/
  raisedBeforeAG : Bool := false
  /-- "based on a requirement of federal law" (b)(1) -/
  federalLaw : Bool := false
  /-- "involving the property or privacy interests of another person" (b)(2) -/
  anothersInterest : Bool := false
  deriving DecidableEq, Repr

namespace S326

/-- (b)(1) -/
def b1 (x : Claimed) : Bool := x.federalLaw

/-- (b)(2) -/
def b2 (x : Claimed) : Bool := x.anothersInterest

/-- (a): "Except as provided by Subsection (b), the only exceptions to required
disclosure within Subchapter C that a governmental body may raise in a suit
filed under this chapter are exceptions that the governmental body properly
raised before the attorney general". An exception outside Subchapter C is not
limited. -/
def a (x : Claimed) : Bool := !x.inSubchapterC || x.raisedBeforeAG || b1 x || b2 x

end S326

#guard S326.a { raisedBeforeAG := true }
#guard !S326.a {}
#guard S326.b1 { federalLaw := true } && S326.a { federalLaw := true }
#guard S326.b2 { anothersInterest := true } && S326.a { anothersInterest := true }
#guard S326.a { inSubchapterC := false }

/-! ## § 552.321: suit for writ of mandamus -/

/-- Who files. -/
inductive Plaintiff where
  /-- § 552.003(6): "a person who submits a request to a governmental body for
  inspection or copies of public information". -/
  | requestor
  | attorneyGeneral
  | someoneElse
  deriving DecidableEq, Repr

/-- Whom the writ is sought against. -/
inductive Defendant where
  | governmentalBody
  /-- The body's officer for public information. -/
  | officerForPublicInformation
  /-- "an entity" that is not a governmental body, under Subchapter J. -/
  | contractingEntity
  /-- Not a governmental body: § 552.003(1)(B)(i). -/
  | judiciary
  | other
  deriving DecidableEq, Repr

/-- What the defendant refuses, and what the information is. § 552.321(a) -/
structure Refusal where
  /-- "refuses to request an attorney general's decision as provided by
  Subchapter G" -/
  refusesToRequestDecision : Bool := false
  /-- "refuses to supply" -/
  refusesToSupply : Bool := false
  /-- The information is "public information" (§ 552.002). -/
  publicInformation : Bool := true
  /-- It is "information that the attorney general has determined is public
  information that is not excepted from disclosure under Subchapter C". -/
  agDeterminedPublic : Bool := false
  deriving DecidableEq, Repr

/-- The offices and size of the governmental body, for venue. § 552.321(b) -/
structure Body where
  /-- "the county in which the main offices of the governmental body are
  located" -/
  mainOfficeCounty : County
  municipality : Bool := false
  /-- The population "shown by the most recent federal decennial census"
  (§ 311.005(3)). -/
  population : Nat := 0
  deriving DecidableEq, Repr

namespace S321

/-- (a), the ground: "the governmental body refuses to request an attorney
general's decision as provided by Subchapter G or refuses to supply public
information or information that the attorney general has determined is public
information that is not excepted from disclosure under Subchapter C."

**A choice:** "that is not excepted" is read with the words next to it, the
attorney general's determination, not with "public information" as well. So a
refusal to supply public information is a ground to file, and an exception is an
answer to the writ (`writMayCompel`), not a bar to the suit
(`CaseLaw.notExceptedQualifies`). A request for an attorney general decision
that is still pending is no bar, so nothing here asks about one (Kallinen v.
City of Houston, `CaseLaw.suitWhileRulingPending_ruling`). -/
def aGround (r : Refusal) : Bool :=
  r.refusesToRequestDecision ||
    (r.refusesToSupply && (r.publicInformation || r.agDeterminedPublic))

/-- (a): "A requestor or the attorney general may file suit". -/
def aPlaintiff (p : Plaintiff) : Bool := p == .requestor || p == .attorneyGeneral

/-- (a): "a writ of mandamus compelling a governmental body". The officer for
public information may be named instead (City of Houston v. Houston Municipal
Employees Pension System, `CaseLaw.properRespondent_ruling`). -/
def aDefendant (d : Defendant) : Bool :=
  d == .governmentalBody || d == .officerForPublicInformation

/-- (a) -/
def a (p : Plaintiff) (d : Defendant) (r : Refusal) : Bool :=
  aPlaintiff p && aDefendant d && aGround r

/-- (b): "A suit filed by a requestor under this section must be filed in a
district court for the county in which the main offices of the governmental body
are located. A suit filed by the attorney general under this section must be
filed in a district court of Travis County, except that a suit against a
municipality with a population of 100,000 or less must be filed in a district
court for the county in which the main offices of the municipality are located."
The county whose district court takes the suit; `none` for a plaintiff the
section does not give one. In a requestor's suit against a contracting entity
under (c), `body` is the governmental body party to the contract. **A choice:**
(b) speaks of "the governmental body" even then
(`CaseLaw.venueAgainstEntity`). -/
def b (p : Plaintiff) (body : Body) : Option County :=
  match p with
  | .requestor => some body.mainOfficeCounty
  | .attorneyGeneral =>
    if body.municipality && decide (body.population ≤ 100000) then some body.mainOfficeCounty
    else some "Travis"
  | .someoneElse => none

/-- S.B. 943, SECTIONS 10–12: the day (c) and Subchapter J took effect. -/
def sb943Effective : Day := date 2020 1 1

/-- (c): "A requestor may file suit for a writ of mandamus compelling a
governmental body or an entity to comply with the requirements of Subchapter J."
`requestReceived`: the day the governmental body or officer received the request
(S.B. 943, SECTION 10). `contractExecuted`: the day the contract described by
Subchapter J was executed (SECTION 11). Both must be on or after
`sb943Effective`. `failsSubchapterJ`: there is a requirement of that subchapter
it has not met. **A choice:** the body's officer for public information may be
named for it, as under (a), though (c) names only "a governmental body or an
entity" (`CaseLaw.officerUnderC`). -/
def c (p : Plaintiff) (d : Defendant) (requestReceived contractExecuted : Day)
    (failsSubchapterJ : Bool) : Bool :=
  p == .requestor && (aDefendant d || d == .contractingEntity) &&
    decide (sb943Effective ≤ requestReceived) && decide (sb943Effective ≤ contractExecuted) &&
    failsSubchapterJ

end S321

/-! ## § 552.324(b): the decision the body did not challenge -/

/-- A decision of the attorney general "determining that the requested
information must be disclosed to the requestor", and what the body did about it. -/
structure AGDecision where
  /-- "the date the governmental body receives the decision" -/
  received : Day
  /-- The day the body brought its suit under § 552.324, if it did. -/
  bodyFiled : Option Day := none
  /-- The day as of which the question is asked. -/
  asOf : Day
  deriving Repr

namespace S324

/-- (b): "not later than the 30th calendar day after the date the governmental
body receives the decision". A last day that is a Saturday, Sunday or legal
holiday is extended to the next day that is not (§ 311.014(b), applied to this
code by § 311.002). Which days are legal holidays is an input. -/
def bLastDay (holiday : Holidays) (received : Day) : Day :=
  (received.plus 30).rollPast fun d => isWeekend d || holiday d

/-- (b): "If the governmental body does not bring suit within that period, the
governmental body shall comply with the decision of the attorney general." `true`:
the period has run out with no suit brought within it. -/
def bMustComply (holiday : Holidays) (x : AGDecision) : Bool :=
  decide (bLastDay holiday x.received < x.asOf) &&
    !(x.bodyFiled.any fun f => decide (f ≤ bLastDay holiday x.received))

end S324

-- Received Monday 3 March 2025: the 30th day is Wednesday 2 April.
#guard S324.bLastDay noHolidays (date 2025 3 3) = date 2025 4 2
#guard !S324.bMustComply noHolidays { received := date 2025 3 3, asOf := date 2025 4 2 }
#guard S324.bMustComply noHolidays { received := date 2025 3 3, asOf := date 2025 4 3 }
-- Received Thursday 6 March 2025: the 30th day is a Saturday, so Monday 7 April.
#guard S324.bLastDay noHolidays (date 2025 3 6) = date 2025 4 7
#guard !S324.bMustComply noHolidays
    { received := date 2025 3 6, bodyFiled := some (date 2025 4 7), asOf := date 2025 6 2 }
#guard S324.bMustComply noHolidays
    { received := date 2025 3 6, bodyFiled := some (date 2025 4 8), asOf := date 2025 6 2 }

/-- A suit under § 552.321(a) with the exceptions the information falls within. -/
structure Suit where
  plaintiff : Plaintiff := .requestor
  defendant : Defendant := .governmentalBody
  refusal : Refusal
  exceptions : List Claimed := []
  /-- The attorney general's decision requiring disclosure, if the body has
  received one. -/
  decision : Option AGDecision := none
  deriving Repr

/-- Is the information excepted by an exception that may be raised (§ 552.326)? -/
def excepted (s : Suit) : Bool := s.exceptions.any S326.a

/-- The body is bound by § 552.324(b) to comply with a decision that the
information must be disclosed. -/
def boundByDecision (holiday : Holidays) (s : Suit) : Bool :=
  s.refusal.agDeterminedPublic && s.decision.any (S324.bMustComply holiday)

/-- May the writ compel disclosure? The suit must lie under § 552.321(a); the
information must be public (or determined so by the attorney general), since
(a) compels it to be made "available for public inspection" and refusing to ask
for a decision does not make other information public; and no exception the
defendant may raise may apply, since excepted information is outside the
requirement of § 552.021. **A choice:** once the body "shall comply with the
decision" (§ 552.324(b)), no exception answers the writ, not even one properly
raised before the attorney general or one § 552.326(b) preserves
(`CaseLaw.unchallengedDecision`). -/
def writMayCompel (holiday : Holidays) (s : Suit) : Bool :=
  S321.a s.plaintiff s.defendant s.refusal &&
    (s.refusal.publicInformation || s.refusal.agDeterminedPublic) &&
    (!excepted s || boundByDecision holiday s)

/-- A requestor refused a record, with no attorney general decision asked. -/
def stonewalled : Refusal := { refusesToRequestDecision := true, refusesToSupply := true }

#guard S321.aGround stonewalled
#guard S321.aGround { refusesToSupply := true }
#guard S321.aGround { refusesToSupply := true, publicInformation := false, agDeterminedPublic := true }
#guard !S321.aGround { refusesToSupply := true, publicInformation := false }
#guard !S321.aGround {}
#guard S321.aPlaintiff .attorneyGeneral && !S321.aPlaintiff .someoneElse
#guard S321.aDefendant .officerForPublicInformation && !S321.aDefendant .judiciary
#guard S321.a .requestor .governmentalBody stonewalled
#guard !S321.a .requestor .contractingEntity stonewalled
#guard S321.b .requestor { mainOfficeCounty := "Bexar" } = some "Bexar"
#guard S321.b .attorneyGeneral { mainOfficeCounty := "Bexar" } = some "Travis"
#guard S321.b .attorneyGeneral
    { mainOfficeCounty := "Hays", municipality := true, population := 100000 } = some "Hays"
#guard S321.b .attorneyGeneral
    { mainOfficeCounty := "Bexar", municipality := true, population := 100001 } = some "Travis"
-- A county, however small, is not a "municipality".
#guard S321.b .attorneyGeneral { mainOfficeCounty := "Loving", population := 60 } = some "Travis"
#guard S321.b .someoneElse { mainOfficeCounty := "Bexar" } = none
#guard S321.c .requestor .contractingEntity (date 2020 1 1) (date 2020 1 1) true
#guard !S321.c .requestor .contractingEntity (date 2019 12 31) (date 2020 1 1) true
#guard !S321.c .requestor .contractingEntity (date 2025 3 3) (date 2018 3 1) true
#guard !S321.c .attorneyGeneral .governmentalBody (date 2025 3 3) (date 2021 1 4) true
#guard !S321.c .requestor .governmentalBody (date 2025 3 3) (date 2021 1 4) false
#guard excepted { refusal := stonewalled, exceptions := [{ raisedBeforeAG := true }] }
#guard writMayCompel noHolidays { refusal := stonewalled }
#guard !writMayCompel noHolidays { refusal := { stonewalled with publicInformation := false } }
#guard !writMayCompel noHolidays { refusal := { refusesToSupply := true },
                                   exceptions := [{ raisedBeforeAG := true }] }

/-- The attorney general ruled the record public, the exception had been raised,
and the body brought no suit. -/
def unchallenged (asOf : Day) : Suit :=
  { refusal := { refusesToSupply := true, agDeterminedPublic := true },
    exceptions := [{ raisedBeforeAG := true }],
    decision := some { received := date 2025 3 3, asOf := asOf } }

#guard !writMayCompel noHolidays (unchallenged (date 2025 4 2))
#guard writMayCompel noHolidays (unchallenged (date 2025 4 3))

/-! ## § 552.323(a): costs and attorney fees -/

/-- The action the fees are sought in. -/
inductive Action where
  | mandamus321
  | declaratory3215
  | other
  deriving DecidableEq, Repr

/-- What the court finds the governmental body "acted in reasonable reliance
on". § 552.323(a)(1)–(3) -/
inductive Reliance where
  /-- (1) "a judgment or an order of a court applicable to the governmental body" -/
  | judgmentOrOrder
  /-- (2) "the published opinion of an appellate court" -/
  | publishedAppellateOpinion
  /-- (3) "a written decision of the attorney general, including a decision
  issued under Subchapter G or an opinion issued under Section 402.042" -/
  | attorneyGeneralDecision
  deriving DecidableEq, Repr

namespace S323

/-- (a): "In an action brought under Section 552.321 or 552.3215". Whether such an
action is one that lies against this defendant: under § 552.321, a governmental
body or its officer for public information ((a)) or a contracting entity ((c));
under § 552.3215(b), "against a governmental body". -/
def aLies (action : Action) (against : Defendant) : Bool :=
  match action with
  | .mandamus321 => S321.aDefendant against || against == .contractingEntity
  | .declaratory3215 => against == .governmentalBody
  | .other => false

/-- (a): "the court shall assess costs of litigation and reasonable attorney fees
incurred by a plaintiff who substantially prevails, except that the court may not
assess those costs and fees against a governmental body if the court finds that
the governmental body acted in reasonable reliance on" (1), (2) or (3). `true`:
the court must assess them against this defendant. The plaintiff is whoever may
bring the action: under § 552.3215 it is the State, not a requestor. `found`
lists the reliance the court finds reasonable. **A choice:** an officer for
public information named for the body shares its protection
(`CaseLaw.officerReliance`). -/
def a (action : Action) (substantiallyPrevails : Bool) (against : Defendant)
    (found : List Reliance) : Bool :=
  aLies action against && substantiallyPrevails &&
    !(S321.aDefendant against && !found.isEmpty)

end S323

#guard S323.a .mandamus321 true .governmentalBody []
#guard S323.a .declaratory3215 true .governmentalBody []
#guard !S323.a .other true .governmentalBody []
#guard !S323.a .mandamus321 false .governmentalBody []
#guard !S323.a .mandamus321 true .judiciary []
#guard !S323.a .mandamus321 true .other []
#guard !S323.a .declaratory3215 true .contractingEntity []
#guard !S323.a .mandamus321 true .governmentalBody [.judgmentOrOrder]
#guard !S323.a .mandamus321 true .governmentalBody [.publishedAppellateOpinion]
#guard !S323.a .mandamus321 true .officerForPublicInformation [.attorneyGeneralDecision]
#guard S323.a .mandamus321 true .contractingEntity [.publishedAppellateOpinion]

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.GV, "552.001"), (.GV, "552.002"), (.GV, "552.003"), (.GV, "552.006"), (.GV, "552.007"),
   (.GV, "552.021"), (.GV, "552.022"), (.GV, "552.101"), (.GV, "552.301"), (.GV, "552.302"),
   (.GV, "552.303"), (.GV, "552.305"), (.GV, "552.321"), (.GV, "552.3215"), (.GV, "552.322"),
   (.GV, "552.3221"), (.GV, "552.323"), (.GV, "552.324"), (.GV, "552.325"), (.GV, "552.326"),
   (.GV, "552.327"), (.GV, "552.352"), (.GV, "552.353"), (.GV, "552.371"), (.GV, "552.372"),
   (.GV, "552.373"), (.GV, "552.374"), (.GV, "552.375"), (.GV, "552.376"), (.GV, "311.002"),
   (.GV, "311.005"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- **Express law always overrides the entitlement.** -/
theorem express_law_controls (s : Subject) : S001.a s true = false := by simp [S001.a]

/-- **Liberal construction never adds a reading.** Whatever it returns, the text
could bear. -/
theorem construction_stays_in_the_text (g w : Bool) :
    (S001.b g w = some .grant → g = true) ∧ (S001.b g w = some .withhold → w = true) := by
  cases g <;> cases w <;> simp [S001.b]

/-- **Where both results stay reasonable, the request wins** on the reading chosen
here (`CaseLaw.liberalConstructionTie`); the clause does not say so in those
words. -/
theorem tie_goes_to_requestor : S001.b true true = some .grant := rfl

/-- **One named source is enough**, whatever else is listed with it. -/
theorem named_source_suffices (l : List Source) (x : Source) (hx : x ∈ l)
    (h : x.named = true) : s101 l = true :=
  List.any_eq_true.mpr ⟨x, hx, h⟩

/-- **No number of unnamed sources adds up to one.** -/
theorem unnamed_sources_do_not (l : List Source) (h : ∀ x ∈ l, x.named = false) :
    s101 l = false := by
  simp only [s101, List.any_eq_false]
  intro x hx
  simp [h x hx]

/-- **A body may not volunteer what § 552.101 calls confidential.** Reading
§ 552.007(a)'s "confidential under law" to include it. -/
theorem no_voluntary_release (p : Bool) (l : List Source) (h : s101 l = true) :
    S007.a p (s101 l) = false := by simp [S007.a, h]

/-- **Refusing to ask is a ground by itself**, whatever the information is. -/
theorem refusing_to_ask_suffices (r : Refusal) (h : r.refusesToRequestDecision = true) :
    S321.aGround r = true := by simp [S321.aGround, h]

/-- **An exception answers the writ but does not stop the filing**, unless the
body is already bound by an unchallenged decision. -/
theorem exception_is_an_answer (holiday : Holidays) (s : Suit) (h : excepted s = true)
    (hd : boundByDecision holiday s = false) :
    writMayCompel holiday s = false := by simp [writMayCompel, h, hd]

/-- **Two provisions, one record.** The exception was properly raised, so
§ 552.326(a) lets the body raise it; the body did not sue within 30 days, so
§ 552.324(b) says it "shall comply". The block follows § 552.324(b)
(`CaseLaw.unchallengedDecision`). -/
theorem raised_but_unchallenged :
    excepted (unchallenged (date 2025 4 3)) = true ∧
    writMayCompel noHolidays (unchallenged (date 2025 4 3)) = true := by decide

/-- **A body that asked for no decision keeps only two kinds of Subchapter C
exception**: federal law and another person's property or privacy. -/
theorem unasked_leaves_two_doors (x : Claimed) (hc : x.inSubchapterC = true)
    (hr : x.raisedBeforeAG = false) :
    S326.a x = (x.federalLaw || x.anothersInterest) := by
  simp [S326.a, S326.b1, S326.b2, hc, hr]

/-- **Two answers for one record.** A state statute makes it confidential, no
other person's interest is involved, and the body did not raise it before the
attorney general: § 552.007(a) leaves no room to release it, while § 552.326(a)
keeps the body from raising it, so the writ may compel it
(`CaseLaw.unraisedConfidentiality`). -/
theorem confidential_but_unraisable :
    S007.a false (s101 [.statute]) = false ∧
    writMayCompel noHolidays { refusal := stonewalled, exceptions := [{}] } = true := by decide

/-- **Only a requestor enforces Subchapter J by this writ.** -/
theorem subchapter_J_is_the_requestors (p : Plaintiff) (d : Defendant) (r x : Day)
    (f : Bool) (h : S321.c p d r x f = true) : p = .requestor := by
  cases p <;> simp_all [S321.c]

/-- **A contracting entity is reached only by (c).** -/
theorem entity_only_under_c (p : Plaintiff) (r : Refusal) :
    S321.a p .contractingEntity r = false := by
  have : S321.aDefendant .contractingEntity = false := rfl
  simp [S321.a, this]

/-- **Venue is always one county**, for either plaintiff the section names. -/
theorem venue_exists (p : Plaintiff) (body : Body) (h : S321.aPlaintiff p = true) :
    (S321.b p body).isSome = true := by
  cases p
  · rfl
  · simp only [S321.b]; split <;> rfl
  · simp [S321.aPlaintiff] at h

/-- **Subchapter J reaches no earlier contract**, whenever the request came in. -/
theorem no_subchapter_J_for_earlier_contract (p : Plaintiff) (d : Defendant) (r x : Day)
    (f : Bool) (h : x < S321.sb943Effective) : S321.c p d r x f = false := by
  have hx : ¬ S321.sb943Effective ≤ x := by
    simp only [Day.le_def, Day.lt_def] at *; omega
  simp [S321.c, hx]

/-- **Fees are mandatory for a plaintiff who substantially prevails** in an action
that lies against the defendant, where the court finds no reasonable reliance. -/
theorem fees_without_reliance (action : Action) (d : Defendant)
    (h : S323.aLies action d = true) : S323.a action true d [] = true := by
  simp [S323.a, h]

/-- **Reliance never shields a contracting entity**: the exception names only "a
governmental body". -/
theorem reliance_does_not_shield_entity (found : List Reliance) :
    S323.a .mandamus321 true .contractingEntity found = true := by
  have h₁ : S323.aLies .mandamus321 .contractingEntity = true := rfl
  have h₂ : S321.aDefendant .contractingEntity = false := rfl
  simp [S323.a, h₁, h₂]

namespace CaseLaw

/-- `S001.b`. -/
def liberalConstructionAndText : OpenQuestion where
  sections := [(.GV, "552.001")]
  question := "§ 552.001(b) says the chapter is to be liberally construed in favor of granting a \
    request. Does that call for a reading that grants the request when the statute's language and \
    context do not bear it?"
  assumed := "No: the canon chooses among readings the text, in context, can bear (`S001.b`)."

def liberalConstructionAndText_ruling : Ruling liberalConstructionAndText where
  citation := "Greater Houston Partnership v. Paxton, 468 S.W.3d 51, 59 (Tex. 2015)"
  opinion := 9808749
  court := .highest
  words := "But liberal-construction objectives do not permit a construction of the Act \
    untethered from its statutory moorings."
  holding := "No. A liberal construction must stay grounded in the statute's language and cannot \
    overwhelm contextual indicators. The court found one of two remotely possible dictionary \
    meanings of \"supported\" (§ 552.003) reasonable when the statute is read as a whole, took \
    that narrower one, and held it faithful to § 552.001(b)."
  changed := false
  currency := "§ 552.001 is unchanged since its enactment in 1993 (source note)."

/-- `S001.b`. -/
def liberalConstructionTie : OpenQuestion where
  sections := [(.GV, "552.001")]
  question := "Where a provision, read in context, still reasonably bears both granting and \
    withholding, does § 552.001(b) require the granting reading, or may other canons of \
    construction still point to withholding?"
  assumed := "It requires the granting reading (`S001.b`). Greater Houston Partnership v. Paxton \
    (Tex. 2015) held its text unambiguous, so it did not have such a tie before it."

theorem liberalConstructionTie_settled : Settled liberalConstructionTie := sorry

/-- `writMayCompel`, `raised_but_unchallenged`. -/
def unchallengedDecision : OpenQuestion where
  sections := [(.GV, "552.324"), (.GV, "552.321"), (.GV, "552.326")]
  question := "A governmental body did not sue within 30 days of an attorney general decision \
    requiring disclosure, so § 552.324(b) says it \"shall comply with the decision\". In a suit \
    for mandamus, may it still raise an exception it properly raised before the attorney general, \
    or one § 552.326(b) preserves?"
  assumed := "No exception answers the writ (`writMayCompel`, `boundByDecision`)."

theorem unchallengedDecision_settled : Settled unchallengedDecision := sorry

/-- `S321.aDefendant`. -/
def properRespondent : OpenQuestion where
  sections := [(.GV, "552.321")]
  question := "§ 552.321(a) speaks of a writ \"compelling a governmental body\", while the duty to \
    produce information is put on the officer for public information. Against which of the two \
    does the writ lie?"
  assumed := "Either may be named (`S321.aDefendant`)."

def properRespondent_ruling : Ruling properRespondent where
  citation := "City of Houston v. Houston Mun. Emps. Pension Sys., 549 S.W.3d 566, 584 (Tex. 2018)"
  opinion := 6108934
  court := .highest
  words := "The Pension System may seek mandamus under the TPIA against either the City or its \
    public information officer."
  holding := "Either. The requestor may seek the writ against the governmental body (there, the \
    city itself) or against its officer for public information."
  changed := false
  currency := "§ 552.321 was amended effective January 1, 2020, after the opinion (source note); \
    subsection (a) still names \"a governmental body\", the words the court read."

/-- `S321.c`. -/
def officerUnderC : OpenQuestion where
  sections := [(.GV, "552.321")]
  question := "§ 552.321(c) names \"a governmental body or an entity\". Does the writ to comply \
    with Subchapter J also lie against the body's officer for public information?"
  assumed := "Yes, as under (a) (`S321.c`). City of Houston v. Houston Municipal Employees Pension \
    System (Tex. 2018) allowed either under the Act, before subsection (c) took effect."

theorem officerUnderC_settled : Settled officerUnderC := sorry

/-- `Source.named`. -/
def confidentialByRule : OpenQuestion where
  sections := [(.GV, "552.101")]
  question := "Is information that only a court rule (such as a rule of evidence stating a \
    privilege), an agency rule or an ordinance makes confidential \"confidential by law, either \
    constitutional, statutory, or by judicial decision\"?"
  assumed := "No: a rule or ordinance standing alone is none of the three (`Source.named`). \
    Paxton v. City of Dallas (Tex. 2017) said it need not decide whether attorney-client \
    communications are also protected by § 552.101. In re City of Georgetown (Tex. 2001) held \
    court rules to be \"other law\" under § 552.022, which is other words in another section."

theorem confidentialByRule_settled : Settled confidentialByRule := sorry

/-- `S321.aGround`. -/
def notExceptedQualifies : OpenQuestion where
  sections := [(.GV, "552.321")]
  question := "In § 552.321(a), does \"that is not excepted from disclosure under Subchapter C\" \
    qualify \"public information\" as well as the attorney general's determination, so that no \
    suit lies at all for a refusal to supply excepted information?"
  assumed := "It qualifies the determination. The refusal of any public information is a ground, \
    and an exception answers the writ (`S321.aGround`, `writMayCompel`). Kallinen v. City of \
    Houston (Tex. 2015) set the text out that way, with \"public information\" as a limb of its \
    own, but decided only that no attorney general decision is needed first."

theorem notExceptedQualifies_settled : Settled notExceptedQualifies := sorry

/-- `S321.aGround`. -/
def suitWhileRulingPending : OpenQuestion where
  sections := [(.GV, "552.321")]
  question := "May a requestor file for mandamus while the governmental body's request for an \
    attorney general decision is still pending?"
  assumed := "Yes: § 552.321(a) turns on a refusal to supply, not on a decision having been \
    issued (`S321.aGround` does not ask)."

def suitWhileRulingPending_ruling : Ruling suitWhileRulingPending where
  citation := "Kallinen v. City of Houston, 462 S.W.3d 25 (Tex. 2015) (per curiam)"
  opinion := 2831472
  court := .highest
  words := "a requestor is not required to defer a suit for mandamus."
  holding := "Yes. A trial court has jurisdiction over the suit before the attorney general \
    rules; the requestor has no remedy there to exhaust. The court may, in its discretion, \
    abate the suit to await a decision."
  changed := false
  currency := "§ 552.321(a) is quoted in the opinion in the words it still has; the amendment \
    effective January 1, 2020 (source note) came later and concerns Subchapter J."

/-- `confidential_but_unraisable`. -/
def unraisedConfidentiality : OpenQuestion where
  sections := [(.GV, "552.326"), (.GV, "552.101"), (.GV, "552.007")]
  question := "A governmental body did not raise before the attorney general that information is \
    confidential by state statute, and no other person's property or privacy interest is involved. \
    Does § 552.326(a) let a court compel its release?"
  assumed := "Yes, as far as the body's own defences go: it may not raise the exception \
    (`S326.a`, `writMayCompel`)."

theorem unraisedConfidentiality_settled : Settled unraisedConfidentiality := sorry

/-- `S321.b`. -/
def venueAgainstEntity : OpenQuestion where
  sections := [(.GV, "552.321")]
  question := "In which county does a requestor file against a contracting entity alone under \
    § 552.321(c), when (b) speaks of the main offices of \"the governmental body\"?"
  assumed := "The county of the main offices of the governmental body party to the contract \
    (`S321.b`)."

theorem venueAgainstEntity_settled : Settled venueAgainstEntity := sorry

/-- `S323.a`. -/
def officerReliance : OpenQuestion where
  sections := [(.GV, "552.323")]
  question := "§ 552.323(a) bars fees \"against a governmental body\" that reasonably relied on \
    a ruling. Does the bar cover an officer for public information named in its place?"
  assumed := "Yes (`S323.a`)."

theorem officerReliance_settled : Settled officerReliance := sorry

end CaseLaw

end TxLaw.Rules.GV.PublicInformationPolicyAndMandamus
