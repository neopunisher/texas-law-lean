import TxLaw.Rules.Core

/-!
# Health and Safety Code §§ 481.115–481.117: possession, weight to grade

Written from the official text as downloaded (current through 2025; all three
sections were last amended in 2023).

**Modelled.** The weight ladders: § 481.115(b)–(f) (Penalty Group 1 or 1-B),
§ 481.116(b)–(e) (Penalty Group 2) and § 481.117(b)–(e) (Penalty Group 3), each
keyed to the amount "by aggregate weight, including adulterants or dilutants".
The punishment each subdivision carries, from Penal Code ch. 12 through
`TxLaw.Rules.Core` except where the subdivision states its own. The
emergency-assistance defense, § 481.115(g) and §§ 481.116(f), 481.117(f), and
the bars to it, § 481.115(h) and §§ 481.116(g), 481.117(g), including the
18-month lookback of (h)(4)/(g)(4). The defense only for an offense committed on
or after 1 September 2021, when H.B. 1694 (87th Leg.), which added it, took
effect (§§ 13, 14; `defenseEnacted`).

**Shown.** Each ladder is a partition: for every weight exactly one subdivision
applies (`S115.exactly_one`, `S116.exactly_one`, `S117.exactly_one`). More weight
never means a lower grade or fine. At every weight Group 1 is graded at least as
high as Group 2, and Group 2 at least as high as Group 3. Groups 1 and 2 are
graded differently exactly from 200 to 400 grams; Groups 2 and 3 are graded
alike exactly from 200 grams up. The defense reaches only
the lowest band of each ladder, which is a state jail felony under 1 gram for
Groups 1, 1-B and 2 but a Class A misdemeanor under 28 grams for Group 3.

**Stated as theorems rather than settled quietly.** Under § 481.115 "a felony of
the first degree" names two punishments ((e) and (f)). §§ 481.116(e) and
481.117(e) change only the fine. Each section's list of excepted "other
offenses" omits that section's own lowest band (`own_band_not_excepted`).
"18-month period" is counted under Government Code § 311.014(c) (made
applicable by Health and Safety Code § 1.002); against a roll-over reading of
"18 months back" it decides a request made near the end of February
(`month_end_clamp_matters`), and the window is not a fixed number of days
(`lookback_is_not_a_fixed_day_count`). The model leaves the request on which the
instant defense rests out of the (h)(4) lookback, which the text does not say;
read literally, that request bars the defense when it falls on a day before the
offense date (`literal_h4_reaches_the_instant_request`).

**Weights.** In milligrams. Every threshold is a whole number of grams and every
test is "less than" or "or more", so only whole grams matter
(`only_whole_grams_matter`); nothing is lost by the unit.

**Not modelled.** Subsection (a) of each section, that is, whether an offense
was committed (knowing possession, prescription, "Except as authorized by this
chapter"); what substances are in each penalty group (§§ 481.102–481.104);
§§ 481.1151, 481.1161 and 481.118 (Groups 1-A, 2-A and 4); § 481.115(i) and
§§ 481.116(h), 481.117(h) (evidence); the drug-free zone increases of § 481.134;
Penal Code §§ 12.35(c), 12.42 and 12.44; what a "date of the commission" is for
a continuing possession under (h)(4)/(g)(4); earlier versions of the weight
ladders (they take no date; only the defense asks when the offense was
committed). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.HS.ControlledSubstancePossession

/-! ## 1. Types -/

/-- The penalty groups these sections reach. § 481.115(a): "Penalty Group 1 or
1-B"; § 481.116(a): "Penalty Group 2"; § 481.117(a): "Penalty Group 3". -/
inductive Group where
  | pg1 | pg1B | pg2 | pg3
  deriving DecidableEq, Repr

/-- `n` grams, in milligrams. Weights are "by aggregate weight, including
adulterants or dilutants" (each (b)–(f)); see § 481.002(5), (49). -/
abbrev grams (n : Nat) : Nat := n * 1000

/-- A subsection of a ladder. § 481.115 uses (b)–(f); §§ 481.116 and 481.117
use (b)–(e), their (f) being the defense. -/
inductive Sub where
  | b | c | d | e | f
  deriving DecidableEq, Repr

/-- Position on the ladder. -/
def Sub.idx : Sub → Nat
  | .b => 0 | .c => 1 | .d => 2 | .e => 3 | .f => 4

/-- A punishment: confinement from `min` to `max` and a fine up to `fine`
dollars (dollars, as `maxFine` in Core). "Life or for a term of not more than
99 years" is `Term.life`, as Core records Penal Code § 12.32(a). -/
structure Range where
  /-- Shortest confinement. -/
  min : Term
  /-- Longest confinement. -/
  max : Term
  /-- Highest fine, in dollars. -/
  fine : Nat
  deriving DecidableEq, Repr

/-- The punishment Penal Code ch. 12 attaches to a grade. §§ 12.21, 12.32–12.35 -/
def ordinary (g : Grade) : Range := ⟨minConfinement g, maxConfinement g, maxFine g⟩

/-- What "a peace officer was in the process of" when the request was made.
(h)(1)(A) -/
inductive OfficerAct where
  /-- "arresting the actor" -/
  | arrestingActor
  /-- "executing a search warrant describing the actor" -/
  | warrantDescribingActor
  /-- "executing a search warrant describing ... the place from which the
  request for medical assistance was made" -/
  | warrantDescribingPlace
  deriving DecidableEq, Repr

/-- How an earlier prosecution of the actor ended. (h)(2) -/
inductive Disposition where
  /-- "previously convicted of" -/
  | convicted
  /-- "placed on deferred adjudication community supervision for" -/
  | deferredAdjudication
  deriving DecidableEq, Repr

/-- Where the earlier offense is defined. (h)(2) reaches "an offense under this
chapter or Chapter 483 or 485" of the Health and Safety Code. -/
inductive OffenseChapter where
  | hs481 | hs483 | hs485 | other
  deriving DecidableEq, Repr

/-- An earlier conviction or deferred adjudication of the actor. (h)(2) -/
structure Prior where
  disposition : Disposition := .convicted
  chapter : OffenseChapter
  deriving DecidableEq, Repr

/-- A pinpoint reference, section and subdivision, as printed: `("481.116", "(b)")`. -/
abbrev Ref := String × String

/-- What the defense and its bars ask. Field names follow § 481.115(g)–(h); the
words are the same in §§ 481.116(f)–(g) and 481.117(f)–(g). -/
structure Emergency where
  /-- "the first person to request emergency medical assistance in response to
  the possible overdose of another person". (g)(1) -/
  firstToRequestForAnother : Bool := false
  /-- The request was made "during an ongoing medical emergency". (g)(1)(A), (g)(2) -/
  duringOngoingEmergency : Bool := false
  /-- "remained on the scene until the medical assistance arrived". (g)(1)(B) -/
  remainedOnScene : Bool := false
  /-- "cooperated with medical assistance and law enforcement personnel". (g)(1)(C) -/
  cooperated : Bool := false
  /-- "the victim of a possible overdose for which emergency medical assistance
  was requested, by the actor or by another person". (g)(2) -/
  victimForWhomHelpRequested : Bool := false
  /-- What a peace officer was in the process of "at the time the request for
  emergency medical assistance was made", if any of the three. (h)(1)(A) -/
  officerAct : Option OfficerAct := none
  /-- The other offenses the actor "is committing" when the request is made,
  by pinpoint. An offense outside chapters 481, 483, 485 may be given by any
  reference the lists do not contain. (h)(1)(B) -/
  otherOffenses : List Ref := []
  /-- The actor's earlier convictions and deferred adjudications; (h)(2) asks
  whether one is for an offense "under this chapter or Chapter 483 or 485". -/
  priors : List Prior := []
  /-- Defenses the actor "successfully established" in a previous proceeding
  ending in acquittal, by pinpoint. (h)(3) -/
  priorAcquittals : List Ref := []
  /-- "the date of the commission of the instant offense". (h)(4) Also the date
  H.B. 1694 § 13 turns on (`defenseEnacted`): if any element of the offense
  occurred before 1 September 2021, give the day of that element.
  **A choice:** the default 1 January 2025 is a placeholder so that literals stay
  short; it stands only for "after H.B. 1694 took effect". Set it explicitly for
  an earlier offense or whenever `priorRequests` is not empty. -/
  offenseDate : Day := date 2025 1 1
  /-- Dates of the actor's other requests for "emergency medical assistance in
  response to the possible overdose of the actor or another person". (h)(4)
  **A choice:** the request on which the instant defense rests is left out of
  this list and so never bars the defense, though (h)(4) does not except it;
  every other request goes in, whatever its date. `inLookback` then decides
  which fall "during the 18-month period preceding" the offense date. See
  `literal_h4_reaches_the_instant_request` for what the literal reading does. -/
  priorRequests : List Day := []
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Counting 18 months (for (h)(4) and (g)(4))

Core's `minusMonths` counts back. Government Code § 311.014(c): "the period ends
on the same numerical day in the concluding month ... unless there are not that
many days in the concluding month, in which case the period ends on the last day
of that month." -/

/-- A competing reading, not the law: when the concluding month is too short,
roll the surplus days over into the next month (as many date libraries do), so
"31 February" becomes 2 or 3 March. Used only to show what the last clause of
§ 311.014(c) decides. -/
def monthsBackRollover (n : Nat) (o : Day) : Day :=
  let (y, m, d) := o.ymd
  let i := y * 12 + (m - 1) - n
  (date (i / 12) (i % 12 + 1) 1).plus (d - 1)

/-- A request on day `r` falls "during the 18-month period preceding the date
of the commission of the instant offense" `o`. **A choice:** the period runs
from the day § 311.014(c) gives (included, since the period "ends on" it) up to
but not including the offense date ("preceding the date"). -/
def inLookback (o r : Day) : Bool := minusMonths o 18 ≤ r && r < o

/-! ### When the defense exists -/

/-- H.B. 1694 (87th Leg.) § 14: "This Act takes effect September 1, 2021." Its
§§ 2, 4 and 6 added the defense and its bars to §§ 481.115, 481.116 and 481.117. -/
def defenseSince : Day := date 2021 9 1

/-- H.B. 1694 § 13: the Act "applies only to an offense committed on or after the
effective date of this Act. An offense committed before the effective date of
this Act is governed by the law in effect on the date the offense was
committed", which had no such defense. -/
def defenseEnacted (em : Emergency) : Bool := defenseSince ≤ em.offenseDate

/-! ### § 481.115, Penalty Group 1 or 1-B -/

namespace S115

/-- (b): "less than one gram" — state jail felony. -/
def b (w : Nat) : Bool := w < grams 1
/-- (c): "one gram or more but less than four grams" — third degree. -/
def c (w : Nat) : Bool := grams 1 ≤ w && w < grams 4
/-- (d): "four grams or more but less than 200 grams" — second degree. -/
def d (w : Nat) : Bool := grams 4 ≤ w && w < grams 200
/-- (e): "200 grams or more but less than 400 grams" — first degree. -/
def e (w : Nat) : Bool := grams 200 ≤ w && w < grams 400
/-- (f): "400 grams or more" — first degree, with its own range. -/
def f (w : Nat) : Bool := grams 400 ≤ w

/-- Which subsections' conditions are met, read literally. -/
def applies (w : Nat) : Sub → Bool
  | .b => b w | .c => c w | .d => d w | .e => e w | .f => f w

/-- The subsection, found by walking up the thresholds. `exactly_one` shows it
is the only one that applies, so nothing is chosen here. -/
def sub (w : Nat) : Sub :=
  if w < grams 1 then .b else if w < grams 4 then .c
  else if w < grams 200 then .d else if w < grams 400 then .e else .f

/-- The grade each subsection names. (e) and (f) both say "a felony of the first degree". -/
def grade : Sub → Grade
  | .b => .stateJail | .c => .third | .d => .second | .e => .first | .f => .first

/-- (f): "life or for a term of not more than 99 years or less than 10 years,
and a fine not to exceed $100,000". The others state nothing of their own. -/
def punishment : Sub → Range
  | .f => ⟨.years 10, .life, 100_000⟩
  | s => ordinary (grade s)

/-- (g), opening words: a defense "for an offense punishable under Subsection (b)". -/
def gReach (s : Sub) : Bool := s == .b

/-- (g)(1): first to request help for another's possible overdose, and (A) during
an ongoing emergency, (B) remained on the scene, (C) cooperated. -/
def g1 (em : Emergency) : Bool :=
  em.firstToRequestForAnother && em.duringOngoingEmergency && em.remainedOnScene && em.cooperated

/-- (g)(2): "the victim of a possible overdose for which emergency medical
assistance was requested ... during an ongoing medical emergency" -/
def g2 (em : Emergency) : Bool := em.victimForWhomHelpRequested && em.duringOngoingEmergency

/-- (h)(1)(A): "a peace officer was in the process of arresting the actor or
executing a search warrant describing the actor or the place from which the
request for medical assistance was made". -/
def h1A (em : Emergency) : Bool := em.officerAct.isSome

/-- The offenses (h)(1)(B) excepts, as printed: "481.1151(b)(1), 481.116(b),
481.1161(b)(1) or (2), 481.117(b), 481.118(b), or 481.121(b)(1) or (2), or ...
481.119(b), 481.125(a), 483.041(a), or 485.031(a)". -/
def h1BExcepted : List Ref :=
  [("481.1151", "(b)(1)"), ("481.116", "(b)"), ("481.1161", "(b)(1)"), ("481.1161", "(b)(2)"),
   ("481.117", "(b)"), ("481.118", "(b)"), ("481.121", "(b)(1)"), ("481.121", "(b)(2)"),
   ("481.119", "(b)"), ("481.125", "(a)"), ("483.041", "(a)"), ("485.031", "(a)")]

/-- (h)(1)(B): "the actor is committing another offense, other than" those excepted. -/
def h1B (em : Emergency) : Bool := em.otherOffenses.any fun r => !h1BExcepted.contains r

/-- (h)(2): "previously convicted of or placed on deferred adjudication
community supervision for an offense under this chapter or Chapter 483 or 485". -/
def h2 (em : Emergency) : Bool := em.priors.any (·.chapter != .other)

/-- The defenses (h)(3) names: "that subsection", and "481.1151(c), 481.116(f),
481.1161(c), 481.117(f), 481.118(f), 481.119(c), 481.121(c), 481.125(g),
483.041(e), or 485.031(c)". **A choice:** "that subsection" is read as
Subsection (g), the subsection named in the opening words of (h); it is the
natural antecedent, but the text does not name it. -/
def h3Refs : List Ref :=
  [("481.115", "(g)"), ("481.1151", "(c)"), ("481.116", "(f)"), ("481.1161", "(c)"),
   ("481.117", "(f)"), ("481.118", "(f)"), ("481.119", "(c)"), ("481.121", "(c)"),
   ("481.125", "(g)"), ("483.041", "(e)"), ("485.031", "(c)")]

/-- (h)(3): acquitted before, having established one of those defenses. -/
def h3 (em : Emergency) : Bool := em.priorAcquittals.any h3Refs.contains

/-- (h)(4): a request "at any time during the 18-month period preceding the date
of the commission of the instant offense". -/
def h4 (em : Emergency) : Bool := em.priorRequests.any (inLookback em.offenseDate)

/-- (h): "The defense ... is not available if" any of (1)–(4). -/
def h (em : Emergency) : Bool := h1A em || h1B em || h2 em || h3 em || h4 em

/-- The defense of (g) as limited by (h), for an offense late enough to have it
(`defenseEnacted`). -/
def defense (s : Sub) (em : Emergency) : Bool :=
  gReach s && (g1 em || g2 em) && !h em && defenseEnacted em

/-- (h) with another section's two lists in place of `h1BExcepted` and
`h3Refs`: the bars of §§ 481.116(g) and 481.117(g), whose other words are these. -/
def barsWith (excepted defenses : List Ref) (em : Emergency) : Bool :=
  h1A em || em.otherOffenses.any (fun r => !excepted.contains r) || h2 em
    || em.priorAcquittals.any defenses.contains || h4 em

end S115

/-! ### §§ 481.116 and 481.117, Penalty Groups 2 and 3

Their defense and bars use the words of § 481.115(g)–(h) except for the two
lists, so only the lists are written again. -/

namespace S116

/-- (b): "less than one gram" — state jail felony. -/
def b (w : Nat) : Bool := w < grams 1
/-- (c): "one gram or more but less than four grams" — third degree. -/
def c (w : Nat) : Bool := grams 1 ≤ w && w < grams 4
/-- (d): "four grams or more but less than 400 grams" — second degree. -/
def d (w : Nat) : Bool := grams 4 ≤ w && w < grams 400
/-- (e): "400 grams or more" — first degree, with its own range. -/
def e (w : Nat) : Bool := grams 400 ≤ w

/-- Which subsections' conditions are met. (f) is the defense, not a band. -/
def applies (w : Nat) : Sub → Bool
  | .b => b w | .c => c w | .d => d w | .e => e w | .f => false

/-- The subsection, by walking up the thresholds. -/
def sub (w : Nat) : Sub :=
  if w < grams 1 then .b else if w < grams 4 then .c else if w < grams 400 then .d else .e

/-- The grade each subsection names. The `.f` case is unreachable filler, not a
statement of law: (f) is the defense, and `sub` never returns it
(`S116.exactly_one` with `s := .f`). -/
def grade : Sub → Grade
  | .b => .stateJail | .c => .third | .d => .second | .e | .f => .first

/-- (e): "life or for a term of not more than 99 years or less than five years,
and a fine not to exceed $50,000". -/
def punishment : Sub → Range
  | .e => ⟨.years 5, .life, 50_000⟩
  | s => ordinary (grade s)

/-- (g)(1)(B)'s list: as § 481.115(h)(1)(B)'s, but "481.115(b)" where that has "481.116(b)". -/
def g1BExcepted : List Ref :=
  [("481.115", "(b)"), ("481.1151", "(b)(1)"), ("481.1161", "(b)(1)"), ("481.1161", "(b)(2)"),
   ("481.117", "(b)"), ("481.118", "(b)"), ("481.121", "(b)(1)"), ("481.121", "(b)(2)"),
   ("481.119", "(b)"), ("481.125", "(a)"), ("483.041", "(a)"), ("485.031", "(a)")]

/-- (g)(3)'s list: "that subsection", and "481.115(g), 481.1151(c), 481.1161(c),
481.117(f), 481.118(f), 481.119(c), 481.121(c), 481.125(g), 483.041(e), or 485.031(c)".
**A choice:** "that subsection" is read as Subsection (f), the one named in the
opening words of (g). -/
def g3Refs : List Ref :=
  [("481.116", "(f)"), ("481.115", "(g)"), ("481.1151", "(c)"), ("481.1161", "(c)"),
   ("481.117", "(f)"), ("481.118", "(f)"), ("481.119", "(c)"), ("481.121", "(c)"),
   ("481.125", "(g)"), ("483.041", "(e)"), ("485.031", "(c)")]

/-- (g): the bars, (1)(A), (2) and (4) in the words of § 481.115(h). -/
def g (em : Emergency) : Bool := S115.barsWith g1BExcepted g3Refs em

/-- (f), limited by (g): a defense "for an offense punishable under Subsection (b)",
for an offense late enough to have it (`defenseEnacted`). -/
def defense (s : Sub) (em : Emergency) : Bool :=
  s == .b && (S115.g1 em || S115.g2 em) && !g em && defenseEnacted em

end S116

namespace S117

/-- (b): "less than 28 grams" — Class A misdemeanor. -/
def b (w : Nat) : Bool := w < grams 28
/-- (c): "28 grams or more but less than 200 grams" — third degree. -/
def c (w : Nat) : Bool := grams 28 ≤ w && w < grams 200
/-- (d): "200 grams or more but less than 400 grams" — second degree. -/
def d (w : Nat) : Bool := grams 200 ≤ w && w < grams 400
/-- (e): "400 grams or more" — first degree, with its own range. -/
def e (w : Nat) : Bool := grams 400 ≤ w

/-- Which subsections' conditions are met. (f) is the defense, not a band. -/
def applies (w : Nat) : Sub → Bool
  | .b => b w | .c => c w | .d => d w | .e => e w | .f => false

/-- The subsection, by walking up the thresholds. -/
def sub (w : Nat) : Sub :=
  if w < grams 28 then .b else if w < grams 200 then .c else if w < grams 400 then .d else .e

/-- The grade each subsection names. The `.f` case is unreachable filler, not a
statement of law: (f) is the defense, and `sub` never returns it
(`S117.exactly_one` with `s := .f`). -/
def grade : Sub → Grade
  | .b => .classA | .c => .third | .d => .second | .e | .f => .first

/-- (e): "life or for a term of not more than 99 years or less than five years,
and a fine not to exceed $50,000". -/
def punishment : Sub → Range
  | .e => ⟨.years 5, .life, 50_000⟩
  | s => ordinary (grade s)

/-- (g)(1)(B)'s list: "481.115(b), 481.1151(b)(1), 481.116(b), 481.1161(b)(1) or
(2), 481.118(b), or 481.121(b)(1) or (2)", and the four "offense under" sections. -/
def g1BExcepted : List Ref :=
  [("481.115", "(b)"), ("481.1151", "(b)(1)"), ("481.116", "(b)"), ("481.1161", "(b)(1)"),
   ("481.1161", "(b)(2)"), ("481.118", "(b)"), ("481.121", "(b)(1)"), ("481.121", "(b)(2)"),
   ("481.119", "(b)"), ("481.125", "(a)"), ("483.041", "(a)"), ("485.031", "(a)")]

/-- (g)(3)'s list: "that subsection", and "481.115(g), 481.1151(c), 481.116(f),
481.1161(c), 481.118(f), 481.119(c), 481.121(c), 481.125(g), 483.041(e), or 485.031(c)".
**A choice:** "that subsection" is read as Subsection (f), the one named in the
opening words of (g). -/
def g3Refs : List Ref :=
  [("481.117", "(f)"), ("481.115", "(g)"), ("481.1151", "(c)"), ("481.116", "(f)"),
   ("481.1161", "(c)"), ("481.118", "(f)"), ("481.119", "(c)"), ("481.121", "(c)"),
   ("481.125", "(g)"), ("483.041", "(e)"), ("485.031", "(c)")]

/-- (g): the bars. -/
def g (em : Emergency) : Bool := S115.barsWith g1BExcepted g3Refs em

/-- (f), limited by (g), for an offense late enough to have it (`defenseEnacted`). -/
def defense (s : Sub) (em : Emergency) : Bool :=
  s == .b && (S115.g1 em || S115.g2 em) && !g em && defenseEnacted em

end S117

/-! ### By group -/

/-- The subsection for a group and a weight in milligrams. -/
def sub : Group → Nat → Sub
  | .pg1, w | .pg1B, w => S115.sub w
  | .pg2, w => S116.sub w
  | .pg3, w => S117.sub w

/-- The grade. -/
def grade : Group → Nat → Grade
  | .pg1, w | .pg1B, w => S115.grade (S115.sub w)
  | .pg2, w => S116.grade (S116.sub w)
  | .pg3, w => S117.grade (S117.sub w)

/-- The punishment. -/
def punishment : Group → Nat → Range
  | .pg1, w | .pg1B, w => S115.punishment (S115.sub w)
  | .pg2, w => S116.punishment (S116.sub w)
  | .pg3, w => S117.punishment (S117.sub w)

/-- Whether the emergency-assistance defense is available. -/
def defense : Group → Nat → Emergency → Bool
  | .pg1, w, em | .pg1B, w, em => S115.defense (S115.sub w) em
  | .pg2, w, em => S116.defense (S116.sub w) em
  | .pg3, w, em => S117.defense (S117.sub w) em

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.HS, "481.115"), (.HS, "481.116"), (.HS, "481.117"), (.HS, "481.002"), (.HS, "481.101"),
   (.HS, "481.134"), (.HS, "1.002"), (.GV, "311.014"), (.PE, "12.21"), (.PE, "12.32"),
   (.PE, "12.33"), (.PE, "12.34"), (.PE, "12.35")]

/-- Sections the (h)(1)(B) and (h)(3) lists point to by pinpoint. Listed only so
their existence is checked; they were not read for content. -/
def crossRefs : List (Code × String) := S115.h1BExcepted.map (fun r => (.HS, r.1))

-- Executable checks, not kernel proofs. Every section cited or pointed to is in
-- the corpus.
#guard citesExist cites
#guard citesExist crossRefs
-- The three (h)(3)/(g)(3) lists, each with "that subsection", name the same
-- eleven defenses: an acquittal on any one bars the defense in all three.
#guard S115.h3Refs.length == 11 && S116.g3Refs.length == 11 && S117.g3Refs.length == 11
#guard S115.h3Refs.all S116.g3Refs.contains && S115.h3Refs.all S117.g3Refs.contains
-- The (h)(1)(B)/(g)(1)(B) lists are one list of thirteen less each section's own (b).
#guard (S115.h1BExcepted ++ [("481.115", "(b)")]).all
  (fun r => S116.g1BExcepted.contains r || r == ("481.116", "(b)"))
#guard (S115.h1BExcepted ++ [("481.115", "(b)")]).all
  (fun r => S117.g1BExcepted.contains r || r == ("481.117", "(b)"))

/-! ### Each ladder is a partition -/

/-- **§ 481.115(b)–(f) leave no gap and do not overlap.** -/
theorem S115.exactly_one (w : Nat) (s : Sub) : applies w s = true ↔ s = sub w := by
  cases s <;> simp [applies, sub, b, c, d, e, f, grams] <;> (repeat' split) <;> simp_all <;> omega

/-- **§ 481.116(b)–(e) leave no gap and do not overlap.** -/
theorem S116.exactly_one (w : Nat) (s : Sub) : applies w s = true ↔ s = sub w := by
  cases s <;> simp [applies, sub, b, c, d, e, grams] <;> (repeat' split) <;> simp_all <;> omega

/-- **§ 481.117(b)–(e) leave no gap and do not overlap.** -/
theorem S117.exactly_one (w : Nat) (s : Sub) : applies w s = true ↔ s = sub w := by
  cases s <;> simp [applies, sub, b, c, d, e, grams] <;> (repeat' split) <;> simp_all <;> omega

/-- Only whole grams matter: every weight is graded as its whole-gram part. -/
theorem only_whole_grams_matter (grp : Group) (w : Nat) : sub grp w = sub grp (w / 1000 * 1000) := by
  cases grp <;> simp only [sub, S115.sub, S116.sub, S117.sub, grams] <;> (repeat' split) <;>
    first | rfl | omega

/-! ### More weight, never less punishment -/

/-- **More weight never means a lower grade or a lower maximum fine.** -/
theorem grade_and_fine_monotone (grp : Group) {v w : Nat} (h : v ≤ w) :
    grade grp v ≤ grade grp w ∧ (punishment grp v).fine ≤ (punishment grp w).fine := by
  show (grade grp v).rank ≤ (grade grp w).rank ∧ _
  cases grp <;> simp only [grade, punishment, S115.sub, S116.sub, S117.sub] <;> (repeat' split) <;>
    simp [S115.grade, S116.grade, S117.grade, S115.punishment, S116.punishment, S117.punishment,
      ordinary, maxFine, Grade.rank] <;> omega

/-! ### The ladders against each other -/

/-- **Groups 1 and 2 are graded differently exactly from 200 to 400 grams**,
where § 481.115(e) says first degree and § 481.116(d) second. -/
theorem pg1_pg2_grade_differ_iff (w : Nat) :
    grade .pg1 w ≠ grade .pg2 w ↔ grams 200 ≤ w ∧ w < grams 400 := by
  simp only [grade, S115.sub, S116.sub, grams]
  (repeat' split) <;> simp [S115.grade, S116.grade] <;> omega

/-- Their punishments differ from 200 grams up: at 400 grams the grades agree
but § 481.115(f) sets 10 years and $100,000 where § 481.116(e) sets 5 and $50,000. -/
theorem pg1_pg2_punishment_differ_iff (w : Nat) :
    punishment .pg1 w ≠ punishment .pg2 w ↔ grams 200 ≤ w := by
  simp only [punishment, S115.sub, S116.sub, grams]
  (repeat' split) <;> simp [S115.punishment, S116.punishment, ordinary, S115.grade, S116.grade,
    minConfinement, maxConfinement, maxFine] <;> omega

/-- **Groups 2 and 3 are graded alike exactly from 200 grams up.** Below that,
Group 3's bands are wider: everything under 28 grams is Class A under
§ 481.117(b), where Group 2 runs state jail, third and second degree. -/
theorem pg2_pg3_same_grade_iff (w : Nat) : grade .pg2 w = grade .pg3 w ↔ grams 200 ≤ w := by
  simp only [grade, S116.sub, S117.sub, grams]
  (repeat' split) <;> simp [S116.grade, S117.grade] <;> omega

/-- At every weight, Group 1 is graded at least as high as Group 2, and Group 2
at least as high as Group 3. -/
theorem group_order (w : Nat) : grade .pg3 w ≤ grade .pg2 w ∧ grade .pg2 w ≤ grade .pg1 w := by
  show (grade .pg3 w).rank ≤ (grade .pg2 w).rank ∧ (grade .pg2 w).rank ≤ (grade .pg1 w).rank
  simp only [grade, S115.sub, S116.sub, S117.sub, grams]
  (repeat' split) <;> simp [S115.grade, S116.grade, S117.grade, Grade.rank] <;> omega

/-! ### The top band -/

/-- §§ 481.116(e) and 481.117(e) change only the fine: their confinement words
are the range Penal Code § 12.32(a) already gives; the fine is five times § 12.32(b). -/
theorem s116e_s117e_change_only_the_fine :
    S116.punishment .e = S117.punishment .e ∧
    (S116.punishment .e).min = minConfinement .first ∧
    (S116.punishment .e).max = maxConfinement .first ∧
    (S116.punishment .e).fine = 5 * maxFine .first := by decide

/-- § 481.115(f) changes the minimum too (10 years, not 5) and sets ten times
the ordinary fine. So under § 481.115 "a felony of the first degree" names two
punishments: (e) and (f) give the same grade and different ranges. -/
theorem s115_first_degree_has_two_ranges :
    S115.grade .e = S115.grade .f ∧ S115.punishment .e ≠ S115.punishment .f ∧
    (S115.punishment .f).min ≠ minConfinement .first ∧
    (S115.punishment .f).fine = 10 * maxFine .first := by decide

/-! ### The defense reaches only the lowest band -/

/-- **The defense reaches only subsection (b) of each ladder**, whatever the emergency. -/
theorem defense_only_lowest_band (grp : Group) (w : Nat) (em : Emergency)
    (h : defense grp w em = true) : sub grp w = .b := by
  cases grp <;> simp [defense, sub, S115.defense, S115.gReach, S116.defense, S117.defense] at * <;>
    exact h.1.1.1

/-- So it stops at 1 gram for Groups 1, 1-B and 2, and at 28 grams for Group 3. -/
theorem defense_weight_limit (grp : Group) (w : Nat) (em : Emergency)
    (h : defense grp w em = true) : w < grams (if grp = .pg3 then 28 else 1) := by
  have hs := defense_only_lowest_band grp w em h
  cases grp <;> simp only [sub, S115.sub, S116.sub, S117.sub] at hs <;> simp only [grams] at * <;>
    (repeat' split at hs) <;> simp_all <;> omega

/-- A caller who was first to ask for help for another's overdose, asked during
the emergency, stayed and cooperated: (g)(1)(A)–(C), with no bar of (h). -/
def caller : Emergency :=
  { firstToRequestForAnother := true, duringOngoingEmergency := true,
    remainedOnScene := true, cooperated := true }

/-- The limit is reached: just under it, `caller` has the defense. -/
theorem defense_reaches_its_limit :
    defense .pg1 999 caller = true ∧ defense .pg2 999 caller = true ∧
    defense .pg3 27_999 caller = true := by
  decide

/-- For Group 3 the defense reaches only a misdemeanor; for Groups 1, 1-B and 2
it reaches only a state jail felony. -/
theorem defense_grade (grp : Group) (w : Nat) (em : Emergency) (h : defense grp w em = true) :
    grade grp w = (if grp = .pg3 then .classA else .stateJail) := by
  have hs := defense_only_lowest_band grp w em h
  cases grp <;> simp_all [sub, grade, S115.grade, S116.grade, S117.grade]

/-- **Each section's list of excepted "other offenses" omits its own lowest band.**
Read literally, a second offense under a section's own (b) committed alongside
bars that section's defense, while one under either of the other two sections'
(b) does not. Whether two possessions under one subsection
can be separate offenses the text does not say. -/
theorem own_band_not_excepted :
    S115.h { otherOffenses := [("481.115", "(b)")] } = true ∧
    S116.g { otherOffenses := [("481.115", "(b)")] } = false ∧
    S117.g { otherOffenses := [("481.115", "(b)")] } = false ∧
    S115.h { otherOffenses := [("481.116", "(b)")] } = false ∧
    S116.g { otherOffenses := [("481.116", "(b)")] } = true ∧
    S117.g { otherOffenses := [("481.116", "(b)")] } = false ∧
    S115.h { otherOffenses := [("481.117", "(b)")] } = false ∧
    S116.g { otherOffenses := [("481.117", "(b)")] } = false ∧
    S117.g { otherOffenses := [("481.117", "(b)")] } = true := by
  decide

/-- Each alternative of (h)(1)(A) bars the defense; under (h)(2) a deferred
adjudication under chapter 483 bars it and a conviction under another chapter
does not. -/
example : defense .pg1 500 { caller with officerAct := some .warrantDescribingPlace } = false ∧
    defense .pg1 500 { caller with officerAct := some .arrestingActor } = false ∧
    defense .pg1 500 { caller with priors := [⟨.deferredAdjudication, .hs483⟩] } = false ∧
    defense .pg1 500 { caller with priors := [⟨.convicted, .other⟩] } = true := by decide

/-! ### When the defense began -/

-- H.B. 1694 §§ 13, 14: the same caller has no defense for an offense committed on
-- 31 August 2021 and has it for one committed on 1 September 2021.
example : defense .pg1 500 { caller with offenseDate := date 2021 8 31 } = false ∧
    defense .pg2 500 { caller with offenseDate := date 2021 8 31 } = false ∧
    defense .pg3 500 { caller with offenseDate := date 2021 8 31 } = false ∧
    defense .pg1 500 { caller with offenseDate := date 2021 9 1 } = true ∧
    defense .pg2 500 { caller with offenseDate := date 2021 9 1 } = true ∧
    defense .pg3 500 { caller with offenseDate := date 2021 9 1 } = true := by decide

/-! ### The 18-month lookback -/

/-- **What § 311.014(c)'s month-end clause decides.** For an offense on
31 August 2025, § 311.014(c) starts the period on 29 February 2024, "the last
day of that month", and a request that day is inside it. Rolling the missing
days over instead starts it on 2 March 2024, and the same request falls
outside. -/
theorem month_end_clamp_matters :
    minusMonths (date 2025 8 31) 18 = date 2024 2 29 ∧
    monthsBackRollover 18 (date 2025 8 31) = date 2024 3 2 ∧
    inLookback (date 2025 8 31) (date 2024 2 29) = true ∧
    date 2024 2 29 < monthsBackRollover 18 (date 2025 8 31) := by decide

/-- **Read literally, (h)(4) can reach the request the defense rests on.** A
request on the offense date itself never "precedes" it; but a request late on
10 June 2025 for a possession charged as of 11 June falls in the 18 months. Put
in `priorRequests`, as the literal words would, it bars the defense the caller
otherwise has. The model's choice is to leave it out. -/
theorem literal_h4_reaches_the_instant_request :
    inLookback (date 2025 6 11) (date 2025 6 11) = false ∧
    defense .pg1 500 { caller with offenseDate := date 2025 6 11 } = true ∧
    defense .pg1 500
      { caller with offenseDate := date 2025 6 11, priorRequests := [date 2025 6 10] } = false := by
  decide

/-- **"18-month period" is not a fixed number of days.** For an offense on
1 March 2025 it covers 547 days; for one on 31 August 2025, 549. -/
theorem lookback_is_not_a_fixed_day_count :
    daysBetween (minusMonths (date 2025 3 1) 18) (date 2025 3 1) = 547 ∧
    daysBetween (minusMonths (date 2025 8 31) 18) (date 2025 8 31) = 549 := by decide

/-! ### Worked cases -/

-- 0.999 g of a Group 1 substance is a state jail felony; 1 g is third degree.
example : grade .pg1 999 = .stateJail ∧ grade .pg1 (grams 1) = .third := by decide
-- 250 g: first degree in Group 1, second degree in Group 2, second in Group 3.
example : grade .pg1 (grams 250) = .first ∧ grade .pg2 (grams 250) = .second ∧
    grade .pg3 (grams 250) = .second := by decide
-- 27 g of a Group 3 substance is a Class A misdemeanor; 28 g is third degree.
example : grade .pg3 (grams 27) = .classA ∧ grade .pg3 (grams 28) = .third := by decide
-- 400 g of Group 1-B: 10 years to life and up to $100,000.
example : punishment .pg1B (grams 400) = ⟨.years 10, .life, 100_000⟩ := by decide
-- 0.5 g of Group 1, offense on 10 June 2025, the caller stayed and cooperated.
-- An earlier request on 10 December 2023 is inside the 18 months and bars the
-- defense; one on 9 December 2023 is not.
example : defense .pg1 500
    { caller with offenseDate := date 2025 6 10, priorRequests := [date 2023 12 10] } = false := by
  decide
example : defense .pg1 500
    { caller with offenseDate := date 2025 6 10, priorRequests := [date 2023 12 9] } = true := by
  decide
-- (g)(2) asks less than (g)(1): an overdose victim has the defense without staying or cooperating.
example : defense .pg2 300
    { victimForWhomHelpRequested := true, duringOngoingEmergency := true } = true := by decide

namespace CaseLaw

/-- `inLookback`, and through it `S115.h4` and the (g)(4) bars of `S116.g`, `S117.g`. -/
def lookbackEndpoints : OpenQuestion where
  sections := [(.HS, "481.115"), (.HS, "481.116"), (.HS, "481.117"), (.GV, "311.014")]
  question := "Under § 481.115(h)(4) (and §§ 481.116(g)(4), 481.117(g)(4)), does \"the \
    18-month period preceding the date of the commission of the instant offense\" include \
    the day 18 months back (as fixed by Gov't Code § 311.014(c)) and exclude the offense \
    date itself?"
  assumed := "Yes: `inLookback` counts a request from the § 311.014(c) day (`minusMonths`) \
    inclusive up to but not including the offense date."

/-- `Emergency.priorRequests`, hence `S115.h4` and `literal_h4_reaches_the_instant_request`. -/
def instantRequestExcluded : OpenQuestion where
  sections := [(.HS, "481.115"), (.HS, "481.116"), (.HS, "481.117")]
  question := "Does the request for emergency medical assistance on which the instant \
    § 481.115(g) (or § 481.116(f), § 481.117(f)) defense rests count as a request \"during the \
    18-month period preceding\" the offense under (h)(4)/(g)(4) when it was made on a day \
    before the offense date?"
  assumed := "No: the instant request is left out of `Emergency.priorRequests` and never \
    bars the defense; every other request is counted by `S115.h4`."

/-- `S115.h3Refs`, `S116.g3Refs`, `S117.g3Refs`. -/
def thatSubsection : OpenQuestion where
  sections := [(.HS, "481.115"), (.HS, "481.116"), (.HS, "481.117")]
  question := "In § 481.115(h)(3) and §§ 481.116(g)(3), 481.117(g)(3), which subsection is \
    \"the defense under that subsection\"?"
  assumed := "The defense subsection named in the opening words of the bar subsection: \
    § 481.115(g), § 481.116(f), § 481.117(f) respectively (`S115.h3Refs`, `S116.g3Refs`, \
    `S117.g3Refs`)."

/-- `S115.h1B` and the (g)(1)(B) bars of `S116.g`, `S117.g`; see `own_band_not_excepted`. -/
def ownBandIsAnotherOffense : OpenQuestion where
  sections := [(.HS, "481.115"), (.HS, "481.116"), (.HS, "481.117")]
  question := "Under § 481.115(h)(1)(B) (and §§ 481.116(g)(1)(B), 481.117(g)(1)(B)), does a \
    separate offense punishable under the section's own Subsection (b), which its list of \
    exceptions omits, count as \"another offense\" that bars the defense?"
  assumed := "Yes, read literally: `S115.h1B` (and the lists `S116.g1BExcepted`, \
    `S117.g1BExcepted`) treat any reference not on the printed list, including the \
    section's own (b), as barring."

theorem lookbackEndpoints_settled : Settled lookbackEndpoints := sorry
theorem instantRequestExcluded_settled : Settled instantRequestExcluded := sorry
theorem thatSubsection_settled : Settled thatSubsection := sorry
theorem ownBandIsAnotherOffense_settled : Settled ownBandIsAnotherOffense := sorry

end CaseLaw

end TxLaw.Rules.HS.ControlledSubstancePossession
