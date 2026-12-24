import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 13: emergency management

Written from the printed code (Supplement No. 92; Chapter 13 as amended in
full by Ord. No. 07-490, § 13-7 by Ord. No. 2011-792). Written out: the
volunteer rules (§ 13-5), the five offenses of § 13-6 and their § 1-6
penalty, and the mayor's executive orders under a disaster proclamation
(§ 13-7): how long they last, the $200–$2,000 per-day fine, and who may cite.

Days are numbered from the proclamation (day `0`).

What the text leaves open, each stated as a theorem:

* **The executive-order fine may never apply.** § 13-7(d) fines a violator
  $200 to $2,000 "Unless a different penalty is provided elsewhere in this
  Code". Disobeying an executive order during a declared disaster is also
  "Failure to comply with lawful orders issued by authority of the city during
  a declared state of disaster" under § 13-6(a)(1), which § 13-6(b) punishes
  "as provided by section 1-6" – up to $500. Read literally, a different
  penalty is always provided and § 13-7(d) never applies
  (`exception_swallows_fine`); read as reaching only orders other than § 13-7
  orders, it does (`narrow_reading_keeps_fine`). § 13-7 is the later (2011)
  and more specific provision, and a reading that leaves (d) no work is
  disfavoured, so the narrow reading is the likelier one.
* **$2,000 may be above a state cap.** Local Government Code § 54.001 allows
  $2,000 only for rules that govern "fire safety, zoning, or public health and
  sanitation", $500 otherwise. § 13-7(a) limits orders to those protecting
  "public health and safety", which may place every order in the $2,000 class
  (`public_health_order_within_cap`); if an order on, say, a curfew is not in
  it, § 13-7(d)'s top exceeds the cap (`fine_exceeds_state_caps`). Government
  Code § 418.173's $1,000 cap reaches orders "adopted under" an emergency
  management plan; a § 13-7 order is issued under the proclamation and this
  ordinance, so that cap binds only if such orders count as adopted under the
  plan.
* **"Emergency" or "disaster".** § 13-7(a) speaks of "a proclamation of a
  local state of emergency issued ... pursuant to Chapter 418", which provides
  for a "local state of disaster" (§ 418.108); the heading says disaster. Read
  here as the same thing.
* **Orders lapse at seven days unless the council consents.** § 13-7(b)(1)
  ends an order when the proclamation "expires by operation of law", which
  under § 418.108(b) is seven days without the council's consent
  (`order_lapses_after_day_seven`). Not a defect: the state statute sets the
  limit and § 13-7(b)(1) follows it.

Not modelled: whether an act "endangers", "obstructs", "hinders or delays" or
"adversely contributes" (§ 13-6(a)(2)–(3)), or whether an order is one the
mayor "reasonably deems necessary" (§ 13-7(a), (c)): Bool inputs; how far the
"constitutional freedom of the press" reaches (§ 13-6(b)): a Bool input; the
office and its duties (§§ 13-2 to 13-4). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch13EmergencyManagement

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Government Code chapter 418, which § 13-7 names: § 418.108 (declaration
of local disaster) and § 418.173 (penalty for violating an emergency
management plan); Local Government Code § 54.001 (the cap on ordinance fines). -/
def cites : List (Code × String) := [(.GV, "418.108"), (.GV, "418.173"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String := ["13-1", "13-5", "13-6", "13-7"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## § 13-5: volunteers -/

/-- The facts of a volunteer, § 13-5. -/
structure Volunteer where
  meetsQualifications : Bool
  tookRequiredOaths : Bool
  deriving DecidableEq, Repr

/-- § 13-5: the coordinator "shall ensure that each volunteer meets all
qualifications required by state or federal law and takes the oaths required
by state and federal law, if any, before entering upon his duties". -/
def mayEnterDuties (v : Volunteer) : Bool :=
  v.meetsQualifications && v.tookRequiredOaths

/-- § 13-5: volunteers "shall receive no salary, wage, or other compensation
whatsoever"; a rule of its own, not a condition of entering on duty. -/
def compensationAllowed (_v : Volunteer) : Bool := false

/-- § 13-5: never an employee. -/
def deemedEmployee (_v : Volunteer) : Bool := false

example : mayEnterDuties ⟨true, false⟩ = false := rfl

/-! ## § 13-6: offenses -/

/-- The acts § 13-6(a) makes unlawful. -/
inductive Act where
  /-- (1) failing to comply with a lawful order during a declared state of disaster -/
  | disobeyOrder (duringDeclaredDisaster lawful : Bool)
  /-- (2) endangering or obstructing emergency personnel (judgment: a Bool) -/
  | obstruct (endangersOrObstructs : Bool)
  /-- (3) adversely contributing to the disaster (judgment: a Bool) -/
  | worsen (adverselyContributes : Bool)
  /-- (4) wearing the office's insignia without the coordinator's grant -/
  | insignia (authorized : Bool)
  /-- (5) simulating a warning, or its end, by siren "without express written
  authorization" -/
  | siren (writtenAuthorization : Bool)
  deriving DecidableEq, Repr

/-- § 13-6(a). § 13-1 "Disaster" (widespread or severe damage, injury or loss
"from any natural or human cause") is taken as declared or not. § 13-6(b):
"Subsection (a) is not to be construed so as to infringe upon the constitutional
freedom of the press"; `wouldInfringePress` is the finding that reaching this
act would. -/
def unlawful (a : Act) (wouldInfringePress : Bool := false) : Bool :=
  !wouldInfringePress &&
  match a with
  | .disobeyOrder d l => d && l
  | .obstruct b => b
  | .worsen b => b
  | .insignia a => !a
  | .siren w => !w

/- § 13-6(b): "punished as provided by section 1-6": up to $500, each day a
separate offense: Common's `generalMaxFine`. -/

/-- A siren sounded with only spoken permission is still unlawful. -/
example : unlawful (.siren false) = true := rfl

/-- Protected newsgathering found to hinder emergency personnel is not reached. -/
example : unlawful (.obstruct true) true = false ∧ unlawful (.obstruct true) = true := by decide

/-! ## § 13-7: executive orders -/

/-- The state of an executive order on a given day. -/
structure OrderState where
  /-- days since the proclamation -/
  day : Nat
  /-- the council consented to continue the declaration (§ 418.108(b)) -/
  councilConsent : Bool
  /-- (b)(1) the proclamation was rescinded or terminated -/
  proclamationEnded : Bool
  /-- (b)(2) the mayor rescinded the order -/
  mayorRescinded : Bool
  /-- (b)(3) the council ended it by ordinance -/
  councilOrdinance : Bool
  deriving DecidableEq, Repr

/-- § 13-7(b): the order lasts until "(1) The proclamation is rescinded,
terminated, or expires by operation of law; (2) ... rescinded by the mayor; or
(3) ... terminated by an ordinance"; § 418.108(b): a declaration "may not be
continued or renewed for a period of more than seven days except with the
consent of the governing body". **A choice:** the seven days are counted
leaving out the day of the proclamation (day `0`), so the declaration runs
through day 7 and lapses on day 8. -/
def inForce (o : OrderState) : Bool :=
  (decide (o.day ≤ 7) || o.councilConsent) && !o.proclamationEnded && !o.mayorRescinded &&
  !o.councilOrdinance

theorem order_lapses_after_day_seven :
    inForce ⟨7, false, false, false, false⟩ = true ∧
    inForce ⟨8, false, false, false, false⟩ = false ∧
    inForce ⟨8, true, false, false, false⟩ = true := by decide

/-- § 13-7(d): "fined not less than $200.00 nor more than $2,000.00. Each day a
violation continues shall constitute a separate offense." In cents over `days`. -/
def orderFineRange (days : Nat) : Cents × Cents := (perDay (dollars 200) days, perDay (dollars 2_000) days)

/-- Which penalty governs a violation of a § 13-7 order. -/
inductive Governs where
  /-- § 13-7(d)'s $200–$2,000 -/
  | sec13_7
  /-- § 13-6(b) through § 1-6: up to $500 -/
  | sec1_6
  deriving DecidableEq, Repr

/-- § 13-7(d) applies "Unless a different penalty is provided elsewhere in this
Code". Literal reading: § 13-6(a)(1) reaches every lawful order disobeyed
during a declared disaster, so § 13-6(b) provides a different penalty whenever
the order is lawful and the disaster declared. -/
def governsLiteral (duringDeclaredDisaster lawful : Bool) : Governs :=
  if unlawful (.disobeyOrder duringDeclaredDisaster lawful) then .sec1_6 else .sec13_7

/-- Narrow reading: § 13-6(a)(1) covers orders other than § 13-7 executive
orders, so for these § 13-7(d) governs. -/
def governsNarrow (_duringDeclaredDisaster _lawful : Bool) : Governs := .sec13_7

/-- Every § 13-7 order is issued under a proclamation (a declared disaster) and,
if enforceable at all, lawful; on the literal reading its own fine never applies. -/
theorem exception_swallows_fine : governsLiteral true true = .sec1_6 := rfl

theorem narrow_reading_keeps_fine : governsNarrow true true = .sec13_7 := rfl

/-- The two readings give different highest fines for one day's violation. -/
theorem readings_differ_in_fine :
    (match governsLiteral true true with | .sec1_6 => generalMaxFine 1 | .sec13_7 => (orderFineRange 1).2)
      = dollars 500 ∧
    (match governsNarrow true true with | .sec1_6 => generalMaxFine 1 | .sec13_7 => (orderFineRange 1).2)
      = dollars 2_000 := by decide

/- What an order governs, and the Local Government Code § 54.001(b) caps
($500; $2,000 for fire safety, zoning, public health and sanitation; $4,000 for
dumping refuse): Common's `PenaltySubject` and `stateCap`. -/

/-- § 418.173(b): a plan "may not prescribe a fine that exceeds $1,000" for
failing to comply "with a rule, order, or ordinance adopted under the plan".
Whether a § 13-7 order is one is left open. -/
def planCap : Cents := dollars 1_000

/-- If an order governs something other than fire safety, zoning or public
health, § 13-7(d)'s top fine is above § 54.001's $500; it is above § 418.173's
$1,000 if that section reaches § 13-7 orders. -/
theorem fine_exceeds_state_caps :
    stateCap .ordinary < (orderFineRange 1).2 ∧ planCap < (orderFineRange 1).2 := by decide

/-- An order that governs public health is within § 54.001's cap even at the
top of § 13-7(d)'s range. -/
theorem public_health_order_within_cap :
    (orderFineRange 1).2 ≤ stateCap .publicHealthSanitation := by decide

/-- The floor is within every cap. -/
theorem floor_within_caps (s : PenaltySubject) : (orderFineRange 1).1 ≤ stateCap s ∧ (orderFineRange 1).1 ≤ planCap := by
  cases s <;> decide

/-- § 1-6(b): a fine "exceeding $500.00" with no culpable mental state needs
knowledge. § 13-7(d) states none. -/
def knowingRequired : Bool := knowledgeRequired (orderFineRange 1).2 false

example : knowingRequired = true := rfl

/-- § 13-7(e): who may authorize, in writing, a city employee to issue a citation. -/
inductive Authorizer where
  | policeChief | fireChief | publicHealthDirector | neighborhoodsDirector | parksDirector
  | publicWorksDirector | other
  deriving DecidableEq, Repr

/-- § 13-7(e): "The citation may be issued by any employee of the city so
authorized in writing by" one of the six officials named. -/
def mayCite (by_ : Authorizer) (inWriting : Bool) : Bool := by_ != .other && inWriting

example : mayCite .parksDirector true = true := rfl
example : mayCite .other true = false := rfl
example : mayCite .policeChief false = false := rfl

/-! ### Questions for case law -/

namespace CaseLaw

def whichPenalty : OpenQuestion where
  sections := [(.GV, "418.173"), (.LG, "54.001")]
  question := "Houston Code §§ 13-6(a)(1), 13-7(d): is violating a mayoral executive \
    order during a declared disaster punished under § 13-7(d) ($200–$2,000) or, because \
    § 13-6 provides 'a different penalty', under § 1-6 (up to $500)?"
  assumed := "Both readings modelled (`governsLiteral`, `governsNarrow`)."

def capOnOrders : OpenQuestion where
  sections := [(.GV, "418.173"), (.LG, "54.001")]
  question := "Houston Code § 13-7(d): does every order under § 13-7(a), limited to \
    protecting 'public health and safety', govern 'public health' within Local Government \
    Code § 54.001(b)(1); and is a § 13-7 order 'adopted under' an emergency management \
    plan, so that Government Code § 418.173's $1,000 cap applies?"
  assumed := "The caps are stated beside the fine (`fine_exceeds_state_caps`, \
    `public_health_order_within_cap`); none is applied."

theorem whichPenalty_settled : Settled whichPenalty := sorry
theorem capOnOrders_settled : Settled capOnOrders := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch13EmergencyManagement
