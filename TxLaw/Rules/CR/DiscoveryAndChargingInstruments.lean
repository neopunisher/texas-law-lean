import TxLaw.Rules.Core
import TxLaw.Rules.CR.CriminalLimitations

/-!
# Code of Criminal Procedure arts. 39.14, 21.02, 28.10: discovery and charging instruments

Written from the official text as downloaded (current through the 89th
Legislature, 2025), with arts. 39.15, 38.45, 21.06, 21.07, 21.19, 21.21, 27.08,
27.09, 28.09, 28.11, 1.14 and 12.05, Family Code § 264.408, Penal Code § 1.07 and
Gov't Code §§ 311.002, 311.005 and 311.014 read where a rule turns on them.

**Modelled.**
* art. 39.14(a)–(n) and (h-1): what a defendant may inspect, copy and
  duplicate, with the limits of art. 39.15(b)–(d) and Family Code § 264.408(d-1);
  the exchange of expert names; withholding and redaction; what the defense may
  pass on and show; the State's duty to disclose favorable and cellmate
  information; records, acknowledgments, later discoveries, costs, conflicts and
  agreements;
* art. 21.02(1)–(9): the requisites of an indictment. Whether the time mentioned
  is barred is computed by `CR.CriminalLimitations` from what the indictment
  shows. Art. 27.09(2) (exception to form) and art. 21.19 (defects of form) are
  set beside it;
* art. 28.10(a)–(c): amending an indictment or information, with the leave of
  court art. 28.11 asks and the days to respond.

**Which offenses the text of art. 39.14 governs** is computed from the amending
acts' own application sections: (a) as amended and (c)–(n) (S.B. 1611, 2013,
the Michael Morton Act) an offense committed on or after January 1, 2014; (b) as
amended (H.B. 510, 2015) on or after September 1, 2015; (h-1) (H.B. 34, 2017) on
or after September 1, 2017. In each, an offense is committed before the date
"if any element of the offense occurs before" it. **The earlier texts are not
modelled.** Arts. 21.02 (unchanged since 1966) and 28.10 (as amended effective
December 1, 1985; the earlier law is not modelled) are read as they stand.

**Not modelled.**
* art. 39.14: what is "material", "privileged", "work product", "timely", "as
  soon as practicable" or "promptly" (findings; the Court of Criminal Appeals
  read "material" as relevant in Watkins v. State (2021), which was seen only as
  quoted in an unpublished opinion); discovery owed under the constitution
  (Brady v. Maryland) apart from (h); sanctions and remedies for a violation,
  including exclusion of evidence and harm on appeal; the charges of Gov't Code
  ch. 552, subch. F ((l) takes them as a figure); art. 39.151 (images of a
  child, which art. 39.14 does not name); the other provisions of Family Code
  § 264.408; depositions (arts. 39.01–39.13);
* art. 21.02: arts. 21.03–21.18 on how the offense, property, ownership and
  venue are pleaded (art. 21.07 on names is included); art. 21.21's requisites
  of an information; art. 21.24 joinder; whether a paper is an indictment at all
  and forfeiture of a defect not objected to (`CR.PleasAndWaivers`, art.
  1.14(b));
* art. 28.10: harm analysis of a wrong amendment; the right to indictment by a
  grand jury (arts. 1.05, 1.141); how an amendment is physically made; art.
  28.09 adds nothing of its own (it sends the reader to art. 28.10).

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.DiscoveryAndChargingInstruments

def cites : List (Code × String) :=
  [(.CR, "39.14"), (.CR, "39.15"), (.CR, "38.45"), (.CR, "21.02"), (.CR, "21.06"),
   (.CR, "21.07"), (.CR, "21.19"), (.CR, "21.21"), (.CR, "27.08"), (.CR, "27.09"), (.CR, "28.09"),
   (.CR, "28.10"), (.CR, "28.11"), (.CR, "1.14"), (.CR, "12.01"), (.CR, "12.02"),
   (.CR, "12.05"), (.FA, "264.408"), (.PE, "1.07"), (.GV, "311.002"), (.GV, "311.005"),
   (.GV, "311.014")]

#guard citesExist cites

/-- Gov't Code § 311.014(b): the days a period may not end on. -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-! ## 1. Which offenses art. 39.14's current words govern -/

/-- "For purposes of this section, an offense is committed before the effective
date of this Act if any element of the offense occurs before the effective
date." (S.B. 1611 § 3, H.B. 510 § 2, H.B. 34 § 14.) `elements` are the days
on which the elements occurred. -/
def committedOnOrAfter (effective : Day) (elements : List Day) : Bool :=
  elements.all fun d => decide (effective ≤ d)

/-- S.B. 1611 §§ 3–4: (a) as amended, and (c)–(n). -/
def mortonActApplies (elements : List Day) : Bool := committedOnOrAfter (date 2014 1 1) elements

/-- H.B. 510 §§ 2–3: (b) as it reads now. -/
def expertTextApplies (elements : List Day) : Bool := committedOnOrAfter (date 2015 9 1) elements

/-- H.B. 34 §§ 14–15: (h-1). -/
def h1TextApplies (elements : List Day) : Bool := committedOnOrAfter (date 2017 9 1) elements

#guard mortonActApplies [date 2014 1 1] && !mortonActApplies [date 2013 12 31, date 2014 2 1]
#guard expertTextApplies [date 2015 9 1] && !expertTextApplies [date 2015 8 31]
#guard h1TextApplies [date 2017 9 1] && !h1TextApplies [date 2017 8 31]

/-! ## 2. Art. 39.14(a), (d): what the defendant may inspect and copy -/

/-- What an item is, as (a)'s list sorts it. -/
inductive ItemKind where
  /-- "any offense reports" -/
  | offenseReport
  /-- "any designated documents, papers" -/
  | documentOrPaper
  /-- "written or recorded statements of the defendant or a witness, including
  witness statements of law enforcement officers" -/
  | recordedStatement
  /-- "any designated books, accounts, letters, photographs, or objects or other
  tangible things" -/
  | thing
  /-- none of these, such as a statement neither written nor recorded -/
  | unlisted
  deriving DecidableEq, Repr

/-- Who has "possession, custody, or control" of an item. -/
inductive Holder where
  | state
  /-- "any person under contract with the state", the State not having it -/
  | personUnderContract
  | neither
  deriving DecidableEq, Repr

/-- The restrictions (a) is "subject to" that stop a copy being made. -/
inductive Restriction where
  | none
  /-- art. 39.15(a): child pornography, material whose promotion or possession
  Penal Code § 43.261 prohibits, or material described by § 2 or 5 of art.
  38.071 -/
  | art3915
  /-- Family Code § 264.408(d), (d-1): an electronic recording of an interview
  with a child or person with a disability made by a children's advocacy center -/
  | advocacyCenterRecording
  deriving DecidableEq, Repr

structure Item where
  kind : ItemKind
  /-- the request designates it -/
  designated : Bool := true
  holder : Holder := .state
  /-- "the work product of counsel for the state in the case and their
  investigators and their notes or report" -/
  workProduct : Bool := false
  /-- it is among the "written communications between the state and an agent,
  representative, or employee of the state" -/
  stateCommunication : Bool := false
  /-- "otherwise privileged" -/
  privileged : Bool := false
  /-- among those that "constitute or contain evidence material to any matter
  involved in the action" -/
  material : Bool := true
  restriction : Restriction := .none
  deriving DecidableEq, Repr

/-- "any offense reports, any designated ..., or any designated ...": an offense
report need not be designated; everything else must be. -/
def a_asked (x : Item) : Bool :=
  x.kind != .unlisted && (x.kind == .offenseReport || x.designated)

/-- "that are in the possession, custody, or control of the state or any person
under contract with the state". -/
def a_held (x : Item) : Bool := x.holder != .neither

/-- "The rights granted to the defendant under this article do not extend to
written communications between the state and an agent, representative, or
employee of the state."
A choice: offense reports and recorded statements, which the first sentence
names, are not taken out by this one, though an officer's report to the
prosecutor is also such a communication (`CaseLaw.reportsAreCommunications`). -/
def a_excludedCommunication (x : Item) : Bool :=
  x.stateCommunication && x.kind != .offenseReport && x.kind != .recordedStatement

/-- (a): does the defendant's right reach the item?
A choice: "not otherwise privileged" and "that constitute or contain evidence
material to any matter" reach every kind listed, not only the last series they
follow (`CaseLaw.materialityReach`). -/
def a_reaches (x : Item) : Bool :=
  a_asked x && a_held x && !x.workProduct && !x.privileged && x.material &&
  !a_excludedCommunication x

/-- The other reading: "material" qualifies only the series of books, objects and
other things it follows. -/
def a_reachesNarrow (x : Item) : Bool :=
  a_asked x && a_held x && !x.workProduct && !a_excludedCommunication x &&
  (x.kind != .thing || (!x.privileged && x.material))

/-- Art. 39.15(d): "considered to be reasonably available to the defendant if, at
a facility under the control of the state, the state provides ample opportunity
for the inspection, viewing, and examination of the property or material by the
defendant, the defendant's attorney, and any individual the defendant seeks to
qualify to provide expert testimony". -/
structure Availability where
  atStateFacility : Bool := true
  ampleForDefendant : Bool := true
  ampleForAttorney : Bool := true
  ampleForExperts : Bool := true
  deriving DecidableEq, Repr

def d3915_reasonablyAvailable (v : Availability) : Bool :=
  v.atStateFacility && v.ampleForDefendant && v.ampleForAttorney && v.ampleForExperts

/-- Art. 39.15(c) and Family Code § 264.408(d-1): "A court shall deny any request
by a defendant to copy, photograph, duplicate, or otherwise reproduce" it,
"provided that" it is made reasonably available. -/
def c3915_copyDenied (x : Item) (v : Availability) : Bool :=
  x.restriction != .none && d3915_reasonablyAvailable v

/-- Art. 39.15(b): "Property or material described by Subsection (a) must remain
in the care, custody, or control of the court or the state as provided by Article
38.45."
A choice: so no duplicate or copy of it is handed to the defendant even when it is
not made reasonably available, though (c)'s proviso then no longer requires the
court to deny a request (`CaseLaw.copyWhenUnavailable`). Family Code
§ 264.408(d-1) has no like sentence for a center's recording. -/
def b3915_mustStay (x : Item) : Bool := x.restriction == .art3915

/-- The defendant's request, as (a) and (d) ask about it, and any order under (d). -/
structure Request where
  /-- the State has received it from the defendant -/
  received : Bool := true
  /-- it is "timely" -/
  timely : Bool := true
  /-- the defendant represents himself -/
  proSe : Bool := false
  /-- (d): "the court orders the state to produce and permit the inspection of" the
  item -/
  courtOrdered : Bool := false
  deriving DecidableEq, Repr

/-- (a): "produce and permit the inspection and the electronic duplication,
copying, and photographing". -/
structure Access where
  inspect : Bool := false
  electronicDuplication : Bool := false
  copyAndPhotograph : Bool := false
  deriving DecidableEq, Repr

/-- (d): "In the case of a pro se defendant, if the court orders the state to
produce and permit the inspection of a document, item, or information under this
subsection, the state shall permit the pro se defendant to inspect and review" it.
No request is asked.
A choice: the order reaches no further than (a) does, so not work product, say
(`CaseLaw.orderBeyondA`). -/
def d_ordered (r : Request) (x : Item) : Bool := r.proSe && r.courtOrdered && a_reaches x

/-- (a) and (d). On a timely request, what (a) gives, within arts. 39.15(b)–(c)
and Family Code § 264.408(d-1); for a pro se defendant the State "is not required
to allow electronic duplication". On an order under (d) without such a request,
inspection only: (d) speaks of "inspect and review".
A choice: a pro se defendant's request under (a) is enough, without the court
order (d) speaks of (`CaseLaw.proSeNeedsOrder`).
A choice: (d) says nothing of copying and photographing, which a pro se defendant
who made a request keeps as (a) gives them (`CaseLaw.proSeCopies`). -/
def a_access (r : Request) (x : Item) (v : Availability := {}) : Access :=
  if r.received && r.timely && a_reaches x then
    { inspect := true
      electronicDuplication := !r.proSe && !b3915_mustStay x && !c3915_copyDenied x v
      copyAndPhotograph := !b3915_mustStay x && !c3915_copyDenied x v }
  else if d_ordered r x then { inspect := true }
  else {}

/-- (a), last sentence: no "removal ... from the possession of the state, and any
inspection shall be in the presence of a representative of the state". -/
def a_inspectionProper (representativePresent removedFromState : Bool) : Bool :=
  representativePresent && !removedFromState

/-- The police report of a pro se defendant's arrest: he may see and copy it but
is owed no electronic duplicate. -/
private def report : Item := { kind := .offenseReport, designated := false }
#guard a_access {} report ==
  { inspect := true, electronicDuplication := true, copyAndPhotograph := true }
#guard a_access { proSe := true } report == { inspect := true, copyAndPhotograph := true }
#guard a_access { timely := false } report == {}
#guard !a_reaches { kind := .thing, designated := false } && !a_reaches { kind := .unlisted }
#guard !a_reaches { kind := .documentOrPaper, workProduct := true }
#guard !a_reaches { kind := .documentOrPaper, stateCommunication := true }
#guard a_reaches { kind := .recordedStatement, holder := .personUnderContract }
#guard !a_reaches { kind := .thing, holder := .neither }
#guard a_access { proSe := true, timely := false, courtOrdered := true } report ==
  { inspect := true }
#guard a_access { proSe := true, received := false, courtOrdered := true } report ==
  { inspect := true }
#guard a_access { timely := false, courtOrdered := true } report == {}  -- not pro se
#guard a_access {} { kind := .thing, restriction := .art3915 } == { inspect := true }
#guard a_access {} { kind := .thing, restriction := .art3915 } { ampleForExperts := false } ==
  { inspect := true }
#guard a_access {} { kind := .recordedStatement, restriction := .advocacyCenterRecording } ==
  { inspect := true }
#guard (a_access {} { kind := .recordedStatement, restriction := .advocacyCenterRecording }
  { ampleForExperts := false }).copyAndPhotograph
#guard a_inspectionProper true false && !a_inspectionProper false false

/-! ## 3. Art. 39.14(b): the names of experts -/

/-- The day (b) counts back from: "the date that jury selection in the trial is
scheduled to begin or, in a trial without a jury, the presentation of evidence is
scheduled to begin". -/
def b_countedFrom (juryTrial : Bool) (jurySelection evidence : Day) : Day :=
  if juryTrial then jurySelection else evidence

/-- "On a party's request made not later than the 30th day before".
A choice, here and in `b_dueDay`: a day counted back from trial stays where it
falls, on a weekend or holiday too (`CaseLaw.expertDeadlineWeekend`). -/
def b_requestTimely (requested start : Day) : Bool := decide (requested ≤ start.minus 30)

/-- "On motion of a party and on notice to the other parties, the court may order
an earlier time". -/
structure EarlierOrder where
  /-- the day the court names -/
  day : Day
  onMotion : Bool := true
  onNotice : Bool := true
  deriving DecidableEq, Repr

/-- The last day to disclose: "not later than the 20th day before", unless a
proper order names an earlier one ("Except as otherwise provided by this
subsection"). An order naming a later day is not one for "an earlier time". -/
def b_dueDay (start : Day) (order : Option EarlierOrder := none) : Day :=
  match order with
  | some o =>
    if o.onMotion && o.onNotice && decide (o.day < start.minus 20) then o.day else start.minus 20
  | none => start.minus 20

inductive DisclosureForm where
  | writtenHardCopy | electronic | oral
  deriving DecidableEq, Repr

structure ExpertDisclosure where
  day : Day
  form : DisclosureForm := .writtenHardCopy
  /-- it gives "the name and address of each person the disclosing party may use
  at trial to present evidence under Rules 702, 703, and 705" -/
  everyNameAndAddress : Bool := true
  deriving DecidableEq, Repr

/-- (b), for whichever party received the request. A request that is not timely
calls for nothing. -/
def b_complies (requested start : Day) (order : Option EarlierOrder)
    (d : Option ExpertDisclosure) : Bool :=
  !b_requestTimely requested start ||
  d.any fun n => decide (n.day ≤ b_dueDay start order) && n.form != .oral && n.everyNameAndAddress

/-- Jury selection set for Friday 27 March 2026: a request is timely on 25
February, not on the 26th. The disclosure day is Saturday 7 March. -/
private def selection : Day := date 2026 3 27
#guard b_countedFrom true selection (date 2026 3 30) == selection
#guard b_requestTimely (date 2026 2 25) selection && !b_requestTimely (date 2026 2 26) selection
#guard b_dueDay selection == date 2026 3 7
#guard b_dueDay selection (some { day := date 2026 3 2 }) == date 2026 3 2
#guard b_dueDay selection (some { day := date 2026 3 12 }) == date 2026 3 7
#guard b_dueDay selection (some { day := date 2026 3 2, onNotice := false }) == date 2026 3 7
#guard b_complies (date 2026 2 25) selection none
  (some { day := date 2026 3 7, form := .electronic })
#guard !b_complies (date 2026 2 25) selection none (some { day := date 2026 3 8 })
#guard !b_complies (date 2026 2 25) selection none (some { day := date 2026 3 2, form := .oral })
#guard b_complies (date 2026 2 26) selection none none

/-! ## 4. Art. 39.14(c): withholding and redaction -/

structure Withholding where
  /-- part of the item was withheld or redacted -/
  withheld : Bool := true
  /-- that part "is not subject to discovery" -/
  partNotSubject : Bool := true
  /-- the State informed the defendant that it did so -/
  informed : Bool := true
  hearingRequested : Bool := false
  hearingHeld : Bool := false
  deriving DecidableEq, Repr

/-- "may withhold or redact that portion. The state shall inform the defendant
... On request of the defendant, the court shall conduct a hearing". -/
def c_proper (w : Withholding) : Bool :=
  !w.withheld || (w.partNotSubject && w.informed && (!w.hearingRequested || w.hearingHeld))

#guard c_proper {} && !c_proper { informed := false } && !c_proper { partNotSubject := false }
#guard !c_proper { hearingRequested := true }
#guard c_proper { hearingRequested := true, hearingHeld := true }

/-! ## 5. Art. 39.14(e)–(g): what the defense may pass on -/

/-- Those (e) binds. "the defendant may not be the agent for the attorney". -/
inductive Discloser where
  | defendant
  | attorney
  /-- "an investigator, expert, consulting legal counsel, or other agent" of the
  attorney representing the defendant -/
  | defenseAgent
  deriving DecidableEq, Repr

inductive Recipient where
  /-- the defendant's attorney or the attorney's agents: not a third party -/
  | defenseTeam
  | defendant
  /-- "witness, or prospective witness" -/
  | witness
  | otherPerson
  deriving DecidableEq, Repr

inductive Manner where
  | view | copy
  deriving DecidableEq, Repr

/-- What is passed on, as (f) divides it. -/
inductive Content where
  | document
  | recipientsOwnStatement
  | statementOfAnother
  /-- other evidence or materials -/
  | otherMaterial
  deriving DecidableEq, Repr

/-- (e)(1): "a court orders the disclosure upon a showing of good cause after
notice and hearing after considering the security and privacy interests of any
victim or witness". -/
structure GoodCauseOrder where
  goodCause : Bool := true
  notice : Bool := true
  hearing : Bool := true
  interestsConsidered : Bool := true
  deriving DecidableEq, Repr

/-- A disclosure of something "received from the state under this article". -/
structure Disclosure where
  discloser : Discloser
  recipient : Recipient
  manner : Manner := .view
  content : Content := .document
  /-- the address, telephone, driver's license and social security numbers, date
  of birth and account or other identifying numbers have been redacted -/
  redacted : Bool := false
  order : Option GoodCauseOrder := none
  /-- "have already been publicly disclosed" -/
  alreadyPublic : Bool := false
  deriving DecidableEq, Repr

def e1 (d : Disclosure) : Bool :=
  d.order.any fun o => o.goodCause && o.notice && o.hearing && o.interestsConsidered

def e2 (d : Disclosure) : Bool := d.alreadyPublic

/-- (f): "Before allowing that person to view a document or the witness statement
of another".
A choice: "of another" goes with the witness statement only, so every document is
redacted and the viewer's own statement is not
(`CaseLaw.redactViewersDocument`). -/
def f_needsRedaction (c : Content) : Bool := c == .document || c == .statementOfAnother

/-- (f): the attorney or an agent "may allow a defendant, witness, or prospective
witness to view the information ..., but may not allow that person to have copies
..., other than a copy of the witness's own statement".
A choice: the exception is the witness's, so a defendant gets no copy even of his
own statement; (a) speaks of "the defendant or a witness" as two
(`CaseLaw.defendantOwnStatement`). -/
def f_allows (d : Disclosure) : Bool :=
  d.discloser != .defendant && (d.recipient == .defendant || d.recipient == .witness) &&
  match d.manner with
  | .view => !f_needsRedaction d.content || d.redacted
  | .copy => d.recipient == .witness && d.content == .recipientsOwnStatement

/-- (e) with (f): may it be done?
A choice: a court order or earlier publication ((e)(1)–(2)) also lifts (f)'s bar
on giving a defendant or witness a copy, though (f) states no exception for
them (`CaseLaw.exceptionsLiftCopyBar`). -/
def e_permits (d : Disclosure) : Bool :=
  d.recipient == .defenseTeam || e1 d || e2 d || f_allows d

/-- Identifying information about a victim or witness that (g) lists. -/
inductive Identifier where
  | name | address | telephone | driversLicense | socialSecurity | dateOfBirth | bankAccount
  /-- "any information that by reference would make it possible to identify" one -/
  | byReference
  deriving DecidableEq, Repr

structure Communication where
  /-- "within the Texas Disciplinary Rules of Professional Conduct" -/
  withinRules : Bool := true
  identifiers : List Identifier := []
  /-- (e) or (f) allows it -/
  allowedByEorF : Bool := false
  /-- to "an administrative, law enforcement, regulatory, or licensing agency for
  the purposes of making a good faith complaint" -/
  goodFaithComplaint : Bool := false
  deriving DecidableEq, Repr

/-- (g), first sentence: nothing in the article limits the attorney's
communication.
A choice: "except as provided in Subsections (e) and (f)", set after "name",
applies to every kind of identifying information listed (`CaseLaw.gExceptionReach`). -/
def g_unlimited (c : Communication) : Bool :=
  c.withinRules && (c.identifiers.isEmpty || c.allowedByEorF)

/-- The other reading: the exception set after "name" belongs to the name alone. -/
def g_unlimitedNarrow (c : Communication) : Bool :=
  c.withinRules && c.identifiers.all fun i => i == .name && c.allowedByEorF

/-- (g), second sentence: "Nothing in this subsection shall prohibit" the
disclosure of identifying information in a good faith complaint. It speaks of
"this subsection" only. -/
def g_complaintNotProhibited (c : Communication) : Bool := c.goodFaithComplaint

private def toWitness : Disclosure := { discloser := .attorney, recipient := .witness }
#guard !e_permits toWitness && e_permits { toWitness with redacted := true }
#guard e_permits { toWitness with content := .recipientsOwnStatement, manner := .copy }
#guard !e_permits { toWitness with redacted := true, manner := .copy }
#guard !e_permits ⟨.attorney, .defendant, .copy, .recipientsOwnStatement, false, none, false⟩
#guard !e_permits { discloser := .defendant, recipient := .otherPerson }
#guard e_permits { discloser := .defendant, recipient := .otherPerson, order := some {} }
private def noHearing : GoodCauseOrder := { hearing := false }
#guard !e_permits { discloser := .defendant, recipient := .otherPerson, order := some noHearing }
#guard e_permits { discloser := .defendant, recipient := .otherPerson, alreadyPublic := true }
#guard e_permits { discloser := .defenseAgent, recipient := .defenseTeam, manner := .copy }
#guard g_unlimited {} && !g_unlimited { identifiers := [.name] }
#guard g_unlimited { identifiers := [.address], allowedByEorF := true }
#guard g_unlimitedNarrow { identifiers := [.name], allowedByEorF := true }
#guard !g_unlimited { withinRules := false }
#guard g_complaintNotProhibited { identifiers := [.name], goodFaithComplaint := true }

/-! ## 6. Art. 39.14(h), (h-1), (k): what the State must disclose unasked -/

inductive Favor where
  | exculpatory | impeachment | mitigating
  deriving DecidableEq, Repr

structure Favorable where
  /-- which of the three it is; `none` if it is none of them -/
  favor : Option Favor
  holder : Holder := .state
  tendsToNegateGuilt : Bool := false
  tendsToReducePunishment : Bool := false
  deriving DecidableEq, Repr

/-- (h): "Notwithstanding any other provision of this article, the state shall
disclose ... any exculpatory, impeachment, or mitigating document, item, or
information in the possession, custody, or control of the state that tends to
negate the guilt of the defendant or would tend to reduce the punishment". No
request, designation or materiality is asked, and work product is no answer.
A choice: "that tends to negate ... or ... reduce" qualifies impeachment
information as it does the others (`CaseLaw.impeachmentMustTend`).
A choice: (h) does not name a "person under contract with the state", as (a)
does, so what only such a person has is not reached (`CaseLaw.hContractors`). -/
def h_mustDisclose (x : Favorable) : Bool :=
  x.favor.isSome && x.holder == .state && (x.tendsToNegateGuilt || x.tendsToReducePunishment)

/-- The witness of (h-1). -/
structure Informant where
  /-- the State "intends to use at a defendant's trial" the person's testimony -/
  stateIntendsToUse : Bool := true
  /-- the defendant made the person "a statement against the defendant's
  interest" -/
  statementAgainstInterest : Bool := true
  /-- "while the person was imprisoned or confined" -/
  confinedThen : Bool := true
  /-- "in the same correctional facility as the defendant", as Penal Code § 1.07
  defines one -/
  sameCorrectionalFacility : Bool := true
  deriving DecidableEq, Repr

def h1_applies (w : Informant) : Bool :=
  w.stateIntendsToUse && w.statementAgainstInterest && w.confinedThen && w.sameCorrectionalFacility

/-- Information the State has about the witness. -/
inductive CredibilityInfo where
  /-- (1): "complete criminal history, including any charges that were dismissed
  or reduced as part of a plea bargain" -/
  | criminalHistory
  /-- a "grant, promise, or offer of immunity ..., reduction of sentence, or other
  leniency or special treatment"; (2) names one "given by the state in exchange for
  the person's testimony", and any other may still be relevant to credibility -/
  | leniency (givenByState inExchange relevantToCredibility : Bool)
  /-- (3): another case in which the person testified or offered to testify
  against one confined with him -/
  | otherCellmateCase
  /-- anything else -/
  | other (relevantToCredibility : Bool)
  deriving DecidableEq, Repr

/-- "any information ... that is relevant to the person's credibility,
including" (1)–(3). "including" enlarges and does not limit (Gov't Code
§ 311.005(13)), so what (2) does not describe is owed if it is relevant. -/
def h1_reaches : CredibilityInfo → Bool
  | .criminalHistory | .otherCellmateCase => true
  | .leniency s e r => (s && e) || r
  | .other r => r

/-- Must the State give this information about this witness? It is owed if "in the
possession, custody, or control of the state".
A choice, as for (h): what only a person under contract with the state has is not
reached (`CaseLaw.hContractors`). -/
def h1_mustDisclose (w : Informant) (i : CredibilityInfo) (holder : Holder := .state) : Bool :=
  h1_applies w && holder == .state && h1_reaches i

/-- Something "discovered" later. -/
structure LaterFind where
  /-- it is "required to be disclosed under Subsection (h)" -/
  underH : Bool := true
  toldDefendant : Bool := false
  toldCourt : Bool := false
  promptly : Bool := true
  deriving DecidableEq, Repr

/-- (k): "at any time before, during, or after trial ... the state shall promptly
disclose the existence of the document, item, or information to the defendant or
the court". -/
def k_complies (f : LaterFind) : Bool :=
  !f.underH || (f.promptly && (f.toldDefendant || f.toldCourt))

#guard h_mustDisclose { favor := some .mitigating, tendsToReducePunishment := true }
#guard !h_mustDisclose { favor := some .impeachment }
#guard !h_mustDisclose { favor := none, tendsToNegateGuilt := true }
#guard h1_mustDisclose {} .criminalHistory && h1_mustDisclose {} (.leniency true true false)
#guard h1_mustDisclose {} (.leniency false true true)
#guard h1_mustDisclose {} (.leniency true false true)
#guard !h1_mustDisclose {} (.leniency true false false) && !h1_mustDisclose {} (.other false)
#guard !h1_mustDisclose {} .criminalHistory .neither
#guard !h1_mustDisclose {} .otherCellmateCase .personUnderContract
#guard !h1_mustDisclose { sameCorrectionalFacility := false } .criminalHistory
#guard h1_mustDisclose {} .otherCellmateCase && h1_mustDisclose {} (.other true)
#guard k_complies { toldCourt := true } && !k_complies {} && k_complies { underH := false }

/-! ## 7. Art. 39.14(i), (j), (l)–(n) -/

/-- (i): the State "shall electronically record or otherwise document any
document, item, or other information provided". -/
def i_complies (provided documented : List String) : Bool := provided.all documented.contains

structure Acknowledgment where
  /-- "in writing or on the record in open court" -/
  inWriting : Bool := true
  onRecordInOpenCourt : Bool := false
  /-- it covers "the disclosure, receipt, and list of all documents, items, and
  information provided" -/
  disclosureReceiptAndList : Bool := true
  /-- when it was made: any increasing count, so that "before" shows within a day -/
  moment : Nat
  deriving DecidableEq, Repr

def j_party (event : Nat) (a : Option Acknowledgment) : Bool :=
  a.any fun k => (k.inWriting || k.onRecordInOpenCourt) && k.disclosureReceiptAndList &&
    decide (k.moment < event)

/-- (j): "Before accepting a plea of guilty or nolo contendere, or before trial,
each party shall acknowledge". `event` is when the plea is accepted, or the
trial begins. -/
def j_complies (event : Nat) (state defense : Option Acknowledgment) : Bool :=
  j_party event state && j_party event defense

/-- (l): "costs may not exceed the charges prescribed by Subchapter F, Chapter
552, Government Code". -/
def l_lawful (ordered prescribed : Cents) : Bool := decide (ordered ≤ prescribed)

/-- (m): "To the extent of any conflict, this article prevails over Chapter 552,
Government Code." Each argument is what that law answers, `none` where it is
silent: the article's answer is taken where it gives one. -/
def m_governs {α : Type} (article chapter552 : Option α) : Option α := article.or chapter552

/-- (n): the article "does not prohibit the parties from agreeing to discovery and
documentation requirements equal to or greater than those required". `false` says
only that (n) does not protect the agreement; it forbids nothing. -/
def n_protects (required agreed : List String) : Bool := required.all agreed.contains

#guard i_complies ["report"] ["report", "video"] && !i_complies ["report"] []
#guard j_complies 10 (some { moment := 9 }) (some { moment := 9 })
#guard !j_complies 10 (some { moment := 9 }) none
#guard !j_complies 10 (some { moment := 10 }) (some { moment := 9 })
#guard !j_complies 10 (some { moment := 9, inWriting := false }) (some { moment := 9 })
#guard l_lawful 10_00 10_00 && !l_lawful 10_01 10_00
#guard m_governs (some "no charge") (some "charge") == some "no charge"
#guard m_governs none (some "charge") == some "charge"
#guard n_protects ["report"] ["report", "lab notes"] && !n_protects ["report"] []

/-! ## 8. Art. 21.02: requisites of an indictment -/

/-- The nine numbered requisites. -/
inductive Requisite where
  | commencement | presentment | grandJury | accused | place | time | offense
  | conclusion | signature
  deriving DecidableEq, Repr

def requisites : List Requisite :=
  [.commencement, .presentment, .grandJury, .accused, .place, .time, .offense, .conclusion,
   .signature]

#guard requisites.length == 9

/-- What the instrument says of who is accused, art. 21.02(4) with art. 21.07. -/
inductive AccusedName where
  /-- it states a name. Art. 21.07: "one or more of the initials of the given name
  and the surname" is sufficient, and either of two names by which a person is
  known -/
  | named (surname givenNameOrInitial : Bool)
  /-- it states another name, or a sole name: an alias, a nickname, a one-word
  name, not merely one part of a fuller name -/
  | knownAs (accusedIsKnownByIt : Bool)
  | unknown (statesNameUnknown reasonablyAccurateDescription : Bool)
  | silent
  deriving DecidableEq, Repr

structure Indictment where
  /-- (1): it commences "In the name and by authority of The State of Texas" -/
  commencesWithFormula : Bool := true
  /-- (2): the county whose district court it appears to have been presented in;
  `none` if it does not appear presented in a district court -/
  presentedInDistrictCourtOf : Option String
  /-- (2): the county "where the grand jury is in session" -/
  grandJuryCounty : String
  /-- (3): it appears "to be the act of a grand jury of the proper county" -/
  actOfProperGrandJury : Bool := true
  /-- (4) -/
  accused : AccusedName := .named true true
  /-- (5): it shows "that the place where the offense was committed is within the
  jurisdiction of the court". Where two or more counties have venue, art. 21.06
  lets it allege the county of prosecution or one where the offense was
  committed. -/
  showsPlaceWithinJurisdiction : Bool := true
  /-- (6): a time is mentioned -/
  mentionsTime : Bool := true
  /-- The offense charged, as arts. 12.01–12.03 sort it. -/
  charged : CriminalLimitations.Facts
  /-- (6): the dates the indictment shows. `committed` is the time mentioned,
  `presented` the presentment, and the tolled days are those the indictment
  itself pleads (`CaseLaw.tollingMustAppear_ruling`). -/
  face : CriminalLimitations.Dates
  /-- (7): the offense is "set forth in plain and intelligible words" -/
  plainAndIntelligible : Bool := true
  /-- (8): it concludes "Against the peace and dignity of the State" -/
  concludesWithFormula : Bool := true
  /-- (9): "signed officially by the foreman of the grand jury" -/
  signedByForeman : Bool := true
  deriving DecidableEq, Repr

/-- (4): "the name of the accused, or state that his name is unknown and give a
reasonably accurate description of him". Art. 21.07 makes sufficient "one or more
of the initials of the given name and the surname", and "either name" of a person
"known by two or more names".
A choice: art. 21.07 says what suffices, not what is required; a surname or a
given name alone that is not a name the accused is known by is still computed not
to be "the name of the accused" (`CaseLaw.partialName`). -/
def namesOrDescribes : AccusedName → Bool
  | .named surname given => surname && given
  | .knownAs known => known
  | .unknown says describes => says && describes
  | .silent => false

/-- (6): "some date anterior to the presentment of the indictment, and not so
remote that the prosecution of the offense is barred by limitation". -/
def timeSufficient (x : Indictment) (holiday : Holidays := noHolidays) : Bool :=
  x.mentionsTime && decide (x.face.committed < x.face.presented) &&
  CriminalLimitations.timelyOn holiday (CriminalLimitations.periodOf x.charged) x.face

def meets (x : Indictment) (holiday : Holidays) : Requisite → Bool
  | .commencement => x.commencesWithFormula
  | .presentment => x.presentedInDistrictCourtOf == some x.grandJuryCounty
  | .grandJury => x.actOfProperGrandJury
  | .accused => namesOrDescribes x.accused
  | .place => x.showsPlaceWithinJurisdiction
  | .time => timeSufficient x holiday
  | .offense => x.plainAndIntelligible
  | .conclusion => x.concludesWithFormula
  | .signature => x.signedByForeman

def missing (x : Indictment) (holiday : Holidays := noHolidays) : List Requisite :=
  requisites.filter fun r => !meets x holiday r

/-- "An indictment shall be deemed sufficient if it has the following
requisites". The words make having them enough; they do not say that lacking
one is fatal. -/
def deemedSufficient (x : Indictment) (holiday : Holidays := noHolidays) : Bool :=
  (missing x holiday).isEmpty

/-- Art. 27.09(2): an exception to form lies for "The want of any requisite
prescribed by Articles 21.02 and 21.21". -/
def formExceptionLies (x : Indictment) (holiday : Holidays := noHolidays) : Bool :=
  !(missing x holiday).isEmpty

/-- Art. 21.19: "An indictment shall not be held insufficient ... by reason of any
defect of form which does not prejudice the substantial rights of the
defendant." -/
def a2119_saves (ofForm prejudicesSubstantialRights : Bool) : Bool :=
  ofForm && !prejudicesSubstantialRights

/-- Is the indictment held insufficient for a requisite it lacks? Which defects
are of form and which prejudice are findings (art. 27.08 lists the exceptions of
substance, among them a bar by lapse of time apparent on the face).
A choice: art. 21.19 limits art. 27.09(2), so a defect of form that prejudices
nothing is not enough (`CaseLaw.formExceptionNeedsPrejudice`). -/
def heldInsufficient (x : Indictment) (ofForm prejudices : Requisite → Bool)
    (holiday : Holidays := noHolidays) : Bool :=
  (missing x holiday).any fun r => !a2119_saves (ofForm r) (prejudices r)

/-- A third degree theft of 1 June 2023, indicted in Travis County. -/
private def theftCharge : Indictment :=
  { presentedInDistrictCourtOf := some "Travis", grandJuryCounty := "Travis",
    charged := { kind := .theft },
    face := { committed := date 2023 6 1, presented := date 2024 2 1 } }
#guard deemedSufficient theftCharge && !formExceptionLies theftCharge
#guard missing { theftCharge with presentedInDistrictCourtOf := some "Hays" } == [.presentment]
#guard missing { theftCharge with accused := .unknown true false } == [.accused]
#guard namesOrDescribes (.unknown true true) && !namesOrDescribes .silent &&
  !namesOrDescribes (.named true false)
#guard namesOrDescribes (.knownAs true) && !namesOrDescribes (.knownAs false)
/-- The same day as presentment is not "anterior"; eight years on, theft's five
have run, unless the indictment pleads enough tolled days. -/
private def sameDay : CriminalLimitations.Dates :=
  { committed := date 2024 2 1, presented := date 2024 2 1 }
private def stale : CriminalLimitations.Dates :=
  { committed := date 2016 6 1, presented := date 2024 2 1 }
#guard missing { theftCharge with face := sameDay } == [.time]
#guard missing { theftCharge with face := stale } == [.time]
#guard deemedSufficient { theftCharge with face := { stale with pendingDays := 1200 } }
#guard missing { theftCharge with mentionsTime := false, signedByForeman := false }
  == [.time, .signature]
#guard !heldInsufficient { theftCharge with concludesWithFormula := false }
  (fun _ => true) (fun _ => false)
#guard heldInsufficient { theftCharge with face := stale } (fun r => r != .time) (fun _ => false)

/-! ## 9. Art. 28.10: amending an indictment or information -/

/-- What the change does to the instrument. -/
inductive Change where
  /-- it alters "a matter of form or substance" -/
  | alters
  /-- it abandons one alleged way of committing the offense, or abandons an
  allegation so as to try a lesser included offense -/
  | abandons
  /-- it deletes surplusage -/
  | deletesSurplusage
  deriving DecidableEq, Repr

/-- A choice: abandonment and deleting surplusage are not amendments, as courts
have held (`CaseLaw.abandonmentIsAmendment`). -/
def isAmendment (c : Change) : Bool := c == .alters

structure Amendment where
  change : Change := .alters
  /-- the day it is made -/
  made : Day
  /-- "the date the trial on the merits commences" -/
  trialDate : Day
  /-- on that date, whether the trial had commenced when it was made -/
  commenced : Bool := false
  /-- "After notice to the defendant" -/
  noticed : Bool := true
  objects : Bool := false
  /-- art. 28.11: "made with the leave of the court and under its direction" -/
  leaveOfCourt : Bool := true
  /-- the statutory offense of each count before the change, one entry a count -/
  countsBefore : List String
  /-- and after it -/
  countsAfter : List String := countsBefore
  /-- it charges "a different occurrence or incident" -/
  differentIncident : Bool := false
  /-- "the substantial rights of the defendant are prejudiced" otherwise -/
  prejudicesSubstantialRights : Bool := false
  deriving DecidableEq, Repr

/-- Where the amendment falls against "the date the trial on the merits
commences". -/
inductive Timing where
  | beforeTrialDate
  /-- on that date, before the trial commenced -/
  | trialDateBeforeCommencement
  | afterCommencement
  deriving DecidableEq, Repr

def timing (a : Amendment) : Timing :=
  if a.made < a.trialDate then .beforeTrialDate
  else if a.made == a.trialDate && !a.commenced then .trialDateBeforeCommencement
  else .afterCommencement

/-- (a): "After notice to the defendant, a matter of form or substance ... may be
amended at any time before the date the trial on the merits commences." -/
def a_permits (a : Amendment) : Bool := timing a == .beforeTrialDate && a.noticed

/-- (b): "may also be amended after the trial on the merits commences if the
defendant does not object." -/
def b_permits (a : Amendment) : Bool := timing a == .afterCommencement && !a.objects

/-- Neither (a) nor (b) speaks of the trial date before the trial commences.
A choice: then an amendment may not be made over objection, and stands if there
is none, following Sodipo v. State, 815 S.W.2d 551 (Tex. Crim. App. 1990, on
rehearing), and State v. Murk, 815 S.W.2d 556 (Tex. Crim. App. 1991)
(`CaseLaw.amendOnTrialDate`). -/
def trialDate_permits (a : Amendment) : Bool :=
  timing a == .trialDateBeforeCommencement && !a.objects

/-- "charges the defendant with an additional or different offense": after the
change some statutory offense is charged in more counts than before. A different
element of the same statutory offense is not one
(`CaseLaw.differentOffense_ruling`). -/
def c_additionalOrDifferent (a : Amendment) : Bool :=
  a.countsAfter.any fun o => decide (a.countsBefore.count o < a.countsAfter.count o)

/-- "or if the substantial rights of the defendant are prejudiced". Charging a
different incident prejudices them, Flowers v. State said. -/
def c_prejudiced (a : Amendment) : Bool := a.prejudicesSubstantialRights || a.differentIncident

/-- (c): "may not be amended over the defendant's objection as to form or
substance" in either case. Without an objection (c) forbids nothing. -/
def c_forbids (a : Amendment) : Bool :=
  a.objects && (c_additionalOrDifferent a || c_prejudiced a)

/-- May the change be made? -/
def mayAmend (a : Amendment) : Bool :=
  !isAmendment a.change ||
  (a.leaveOfCourt && (a_permits a || b_permits a || trialDate_permits a) && !c_forbids a)

/-- What the defendant asked about time to respond. -/
inductive ResponseRequest where
  | noRequest
  | requested
  /-- "a shorter period if requested by the defendant" -/
  | requestedShorter (days : Nat)
  deriving DecidableEq, Repr

/-- (a): "the court shall allow the defendant not less than 10 days, or a shorter
period if requested by the defendant, to respond". `none`: nothing was asked. -/
def a_minimumDays : ResponseRequest → Option Nat
  | .noRequest => none
  | .requested => some 10
  | .requestedShorter n => some (min n 10)

/-- The earliest day the time to respond may end: the day of the amendment is not
counted (Gov't Code § 311.014(a)), and a last day on a weekend or holiday is
carried forward (§ 311.014(b)). The right is (a)'s, for an amendment before the
trial date. -/
def a_responseDue (a : Amendment) (r : ResponseRequest) (holiday : Holidays := noHolidays) :
    Option Day :=
  if timing a == .beforeTrialDate then
    (a_minimumDays r).map fun n => (a.made.plus n).rollPast (closed holiday)
  else none

/-- Did the court's time, ending on `until_`, give what (a) requires? -/
def a_timeAllowed (a : Amendment) (r : ResponseRequest) (until_ : Day)
    (holiday : Holidays := noHolidays) : Bool :=
  (a_responseDue a r holiday).all fun due => decide (due ≤ until_)

/-- Trial set for Monday 2 March 2026. -/
private def early : Amendment :=
  { made := date 2026 2 2, trialDate := date 2026 3 2, countsBefore := ["PE 31.03"] }
#guard mayAmend early && mayAmend { early with objects := true }
#guard !mayAmend { early with noticed := false } && !mayAmend { early with leaveOfCourt := false }
#guard !mayAmend { early with objects := true, countsAfter := ["PE 30.02"] }
#guard !mayAmend { early with objects := true, countsAfter := ["PE 31.03", "PE 31.03"] }
#guard mayAmend { early with countsAfter := ["PE 30.02"] }
#guard !mayAmend { early with objects := true, differentIncident := true }
#guard mayAmend { early with made := date 2026 3 2 }
#guard !mayAmend { early with made := date 2026 3 2, objects := true }
#guard mayAmend { early with made := date 2026 3 3 }
#guard !mayAmend { early with made := date 2026 3 3, objects := true }
#guard mayAmend { early with made := date 2026 3 3, objects := true, change := .deletesSurplusage }
#guard timing { early with made := date 2026 3 2, commenced := true } == .afterCommencement
#guard a_minimumDays .requested == some 10 && a_minimumDays (.requestedShorter 3) == some 3 &&
  a_minimumDays (.requestedShorter 30) == some 10 && a_minimumDays .noRequest == none
-- Ten days from 2 February end on Thursday the 12th; from 4 February on
-- Saturday the 14th, carried to Monday the 16th.
#guard a_responseDue early .requested == some (date 2026 2 12)
#guard a_responseDue { early with made := date 2026 2 4 } .requested == some (date 2026 2 16)
#guard a_timeAllowed early .requested (date 2026 2 12)
#guard !a_timeAllowed early .requested (date 2026 2 11)
#guard a_timeAllowed early .noRequest (date 2026 2 2)

/-! ## 10. Statements and proofs -/

/-- **A request never reaches work product or a privileged item**, whoever makes
it. -/
theorem work_product_never_under_a (r : Request) (x : Item) (v : Availability)
    (h : x.workProduct = true ∨ x.privileged = true) : a_access r x v = {} := by
  rcases h with h | h <;> simp [a_access, d_ordered, a_reaches, h]

/-- **A pro se defendant is never owed an electronic duplicate.** -/
theorem pro_se_no_duplicate (r : Request) (x : Item) (v : Availability) (h : r.proSe = true) :
    (a_access r x v).electronicDuplication = false := by
  unfold a_access
  split
  · simp [h]
  · split <;> rfl

/-- **An order under (d) gives a pro se defendant inspection, request or no
request.** -/
theorem order_gives_inspection (r : Request) (x : Item) (v : Availability)
    (hp : r.proSe = true) (ho : r.courtOrdered = true) (hx : a_reaches x = true) :
    (a_access r x v).inspect = true := by
  unfold a_access
  split
  · rfl
  · simp [d_ordered, hp, ho, hx]

/-- **Restricted material made reasonably available is seen, not copied.** -/
theorem restricted_never_copied (r : Request) (x : Item) (v : Availability)
    (h : x.restriction ≠ .none) (ha : d3915_reasonablyAvailable v = true) :
    (a_access r x v).copyAndPhotograph = false ∧
    (a_access r x v).electronicDuplication = false := by
  have hd : c3915_copyDenied x v = true := by simp [c3915_copyDenied, h, ha]
  unfold a_access
  split
  · simp [hd]
  · split <;> exact ⟨rfl, rfl⟩

/-- **Child pornography and the like, not made reasonably available**: (c) no longer
requires a denial, and (b) still keeps the material with the court or the State. It
is computed as not copied. -/
theorem unavailable_still_not_copied :
    let x : Item := { kind := .thing, restriction := .art3915 }
    let v : Availability := { ampleForExperts := false }
    c3915_copyDenied x v = false ∧ b3915_mustStay x = true ∧
    (a_access {} x v).copyAndPhotograph = false := by decide

/-- **A pro se defendant's own request keeps copying**, though (d) speaks only of
inspecting and reviewing. -/
theorem pro_se_request_keeps_copying :
    (a_access { proSe := true } { kind := .offenseReport }).copyAndPhotograph = true ∧
    (a_access { proSe := true, received := false, courtOrdered := true }
      { kind := .offenseReport }).copyAndPhotograph = false := by decide

/-- **A witness may have his own statement and the defendant may not**, on (f) as
read here. -/
theorem own_statement_copy :
    f_allows ⟨.attorney, .witness, .copy, .recipientsOwnStatement, false, none, false⟩ = true ∧
    f_allows ⟨.attorney, .defendant, .copy, .recipientsOwnStatement, false, none, false⟩
      = false := by decide

/-- **Where (g)'s exception sits decides a case**: an address that (e) or (f) allows
to be passed on. -/
theorem g_two_readings :
    let c : Communication := { identifiers := [.address], allowedByEorF := true }
    g_unlimited c = true ∧ g_unlimitedNarrow c = false := by decide

/-- **Two readings of the materiality clause differ** on an immaterial offense
report. -/
theorem materiality_two_readings :
    let x : Item := { kind := .offenseReport, material := false }
    a_reaches x = false ∧ a_reachesNarrow x = true := by decide

/-- **Two sentences of (a) speak to an officer's written report**: it is an
"offense report", which the first names, and a written communication with an
employee of the State, which the third leaves out. It is computed as reached. -/
theorem report_named_and_left_out :
    let x : Item := { kind := .offenseReport, stateCommunication := true }
    a_asked x = true ∧ x.stateCommunication = true ∧ a_reaches x = true := by decide

/-- **(a) and (h) part on a contractor's item**: favorable evidence only a
contractor holds is within a request under (a) and outside (h)'s words. -/
theorem contractor_held_a_not_h :
    a_reaches { kind := .thing, holder := .personUnderContract } = true ∧
    h_mustDisclose ⟨some .exculpatory, .personUnderContract, true, false⟩ = false := by decide

/-- **Publication lifts the bar for everyone (e) binds**, in whatever form. -/
theorem publication_lifts_the_bar (d : Disclosure) :
    e_permits { d with alreadyPublic := true } = true := by
  simp [e_permits, e2]

/-- **The defendant may pass nothing outside the defense** without an order or
earlier publication. -/
theorem defendant_needs_exception (d : Disclosure) (h : d.discloser = .defendant)
    (hr : d.recipient ≠ .defenseTeam) : e_permits d = (e1 d || e2 d) := by
  have ht : (d.recipient == .defenseTeam) = false := beq_eq_false_iff_ne.mpr hr
  simp [e_permits, f_allows, h, ht]

/-- **Without an order or publication the defendant gets no copy from counsel.** -/
theorem no_copy_to_defendant (d : Disclosure) (h : d.recipient = .defendant)
    (hm : d.manner = .copy) (h1 : e1 d = false) (h2 : e2 d = false) : e_permits d = false := by
  simp [e_permits, f_allows, h, hm, h1, h2]

/-- **A copy under a court order gets two answers**: (e)(1) permits the
disclosure, and (f) still says the defendant may not have copies. -/
theorem ordered_copy_two_answers :
    let d : Disclosure := ⟨.attorney, .defendant, .copy, .document, true, some {}, false⟩
    e1 d = true ∧ f_allows d = false ∧ e_permits d = true := by decide

/-- **A good faith complaint is saved only from (g).** Subsection (g) does not
prohibit naming the witness to a licensing agency; (e) still bars handing the
agency the witness's statement. -/
theorem complaint_saved_from_g_only :
    g_complaintNotProhibited { identifiers := [.name], goodFaithComplaint := true } = true ∧
    e_permits ⟨.attorney, .otherPerson, .view, .statementOfAnother, true, none, false⟩ = false := by
  decide

/-- **A timely expert request leaves at least ten days** before the statutory
disclosure day. -/
theorem timely_request_leaves_ten_days (requested start : Day) (hs : 30 ≤ start.n)
    (h : b_requestTimely requested start = true) : requested.plus 10 ≤ b_dueDay start := by
  simp only [b_requestTimely, decide_eq_true_eq, Day.le_def, Day.minus] at h
  simp only [b_dueDay, Day.le_def, Day.plus, Day.minus]; omega

/-- **An order never pushes the disclosure day later.** -/
theorem order_never_later (start : Day) (o : Option EarlierOrder) :
    b_dueDay start o ≤ start.minus 20 := by
  cases o with
  | none => exact Nat.le_refl _
  | some o =>
    simp only [b_dueDay]
    split
    · rename_i h
      simp only [Bool.and_eq_true, decide_eq_true_eq, Day.lt_def] at h
      exact Nat.le_of_lt h.2
    · exact Nat.le_refl _

/-- **Whether a weekend moves the disclosure day decides a case.** Disclosure on
Monday 9 March is late on the words, and in time if § 311.014(b) carries the
20th day before a 27 March jury selection, a Saturday, forward. -/
theorem expert_weekend_two_readings :
    b_complies (date 2026 2 25) (date 2026 3 27) none (some { day := date 2026 3 9 }) = false ∧
    date 2026 3 9 ≤ (b_dueDay (date 2026 3 27)).rollPast (closed noHolidays) := by decide

/-- **Having all nine requisites is the same as being deemed sufficient.** -/
theorem sufficient_iff (x : Indictment) (holiday : Holidays) :
    deemedSufficient x holiday = true ↔ ∀ r ∈ requisites, meets x holiday r = true := by
  simp [deemedSufficient, missing]

/-- **An indictment with all nine is neither open to the form exception nor held
insufficient**, whatever is found about form and prejudice. -/
theorem sufficient_never_insufficient (x : Indictment) (f p : Requisite → Bool)
    (holiday : Holidays) (h : deemedSufficient x holiday = true) :
    formExceptionLies x holiday = false ∧ heldInsufficient x f p holiday = false := by
  simp only [deemedSufficient, List.isEmpty_iff] at h
  simp [formExceptionLies, heldInsufficient, h]

/-- **A time on or after the day of presentment never satisfies (6).** -/
theorem time_must_be_earlier (x : Indictment) (holiday : Holidays)
    (h : x.face.presented ≤ x.face.committed) : timeSufficient x holiday = false := by
  have : ¬ x.face.committed < x.face.presented := Nat.not_lt.mpr h
  simp [timeSufficient, this]

/-- **A defect of form that harms nothing gets two answers**: art. 27.09(2) says
an exception to form lies for the want of any requisite, art. 21.19 that the
indictment shall not be held insufficient for it. Here every want is found to be of
form and to prejudice nothing; art. 27.08 makes some, such as a bar by lapse of
time on the face, matters of substance, of which that cannot be found. -/
theorem formal_defect_two_answers (x : Indictment) (holiday : Holidays) (r : Requisite)
    (h : r ∈ missing x holiday) :
    formExceptionLies x holiday = true ∧
    heldInsufficient x (fun _ => true) (fun _ => false) holiday = false := by
  constructor
  · simp only [formExceptionLies]
    cases hm : missing x holiday with
    | nil => rw [hm] at h; simp at h
    | cons _ _ => rfl
  · simp [heldInsufficient, a2119_saves]

/-- **The trial date before commencement is in neither (a) nor (b).** -/
theorem trial_date_gap (a : Amendment) (h : timing a = .trialDateBeforeCommencement) :
    a_permits a = false ∧ b_permits a = false := by
  simp [a_permits, b_permits, h]

/-- **Over an objection, only an amendment before the trial date is possible.** -/
theorem objection_after_trial_date (a : Amendment) (hc : a.change = .alters)
    (ho : a.objects = true) (h : a.trialDate ≤ a.made) : mayAmend a = false := by
  have hn : ¬ a.made < a.trialDate := Nat.not_lt.mpr h
  have ht : timing a ≠ .beforeTrialDate := by
    unfold timing; rw [ite_eq_right hn]; split <;> simp
  have ha : a_permits a = false := by simp [a_permits, ht]
  have hb : b_permits a = false := by simp [b_permits, ho]
  have htd : trialDate_permits a = false := by simp [trialDate_permits, ho]
  simp [mayAmend, isAmendment, hc, ha, hb, htd]

/-- **Before the trial date, with notice and leave, (c) is the only bar.** -/
theorem before_trial_date (a : Amendment) (hc : a.change = .alters) (h : a.made < a.trialDate)
    (hn : a.noticed = true) (hl : a.leaveOfCourt = true) : mayAmend a = !c_forbids a := by
  have ht : timing a = .beforeTrialDate := by simp [timing, h]
  simp [mayAmend, isAmendment, a_permits, hc, ht, hn, hl]

/-- **A defendant who does not object loses the protection of (c).** -/
theorem no_objection_c_silent (a : Amendment) (h : a.objects = false) : c_forbids a = false := by
  simp [c_forbids, h]

/-- **The court never has to allow more than ten days** (before a weekend or
holiday carries the last one forward). -/
theorem response_at_most_ten (r : ResponseRequest) (n : Nat) (h : a_minimumDays r = some n) :
    n ≤ 10 := by
  cases r with
  | noRequest => simp [a_minimumDays] at h
  | requested => simp [a_minimumDays] at h; omega
  | requestedShorter k => simp [a_minimumDays] at h; omega

/-! ## 11. Questions for case law -/

namespace CaseLaw

def materialityReach : OpenQuestion where
  sections := [(.CR, "39.14")]
  question := "Do art. 39.14(a)'s 'not otherwise privileged' and 'material to any matter \
    involved in the action' qualify offense reports, documents and statements, or only the \
    books, objects and other things they follow?"
  assumed := "Every kind listed (`a_reaches`; `a_reachesNarrow` is the other reading)."
theorem materialityReach_settled : Settled materialityReach := sorry

def reportsAreCommunications : OpenQuestion where
  sections := [(.CR, "39.14")]
  question := "Do the 'written communications between the state and an agent, representative, \
    or employee of the state' that art. 39.14(a) leaves out include an officer's offense \
    report or recorded statement, which the same subsection names?"
  assumed := "No: what is named is reached (`a_excludedCommunication`)."

def reportsAreCommunications_statute : StatuteAnswer reportsAreCommunications where
  citation := "Tex. Code Crim. Proc. art. 39.14(a)"
  code := .CR
  sect := "39.14"
  words := "any offense reports, any designated documents, papers, written or recorded statements of \
    the defendant or a witness, including witness statements of law enforcement officers"
  holding := "No. The same subsection expressly orders production of offense reports and of witness \
    statements, including those of officers. The later exclusion of written communications \
    between the state and its own agents cannot be read to remove the items named, which would \
    leave those words with no effect."
  changed := false

def proSeNeedsOrder : OpenQuestion where
  sections := [(.CR, "39.14")]
  question := "Does a pro se defendant have discovery on request under art. 39.14(a), or only \
    when the court orders it under (d)?"
  assumed := "On request; (d) only excuses electronic duplication (`a_access`)."
theorem proSeNeedsOrder_settled : Settled proSeNeedsOrder := sorry

def orderBeyondA : OpenQuestion where
  sections := [(.CR, "39.14")]
  question := "May an order under art. 39.14(d) give a pro se defendant inspection of what (a) \
    does not reach, such as work product or an immaterial or privileged item?"
  assumed := "No: the order reaches what (a) reaches (`d_ordered`)."
theorem orderBeyondA_settled : Settled orderBeyondA := sorry

def proSeCopies : OpenQuestion where
  sections := [(.CR, "39.14")]
  question := "Art. 39.14(d) says a pro se defendant may 'inspect and review' and excuses \
    electronic duplication. May a pro se defendant still copy and photograph, as (a) provides?"
  assumed := "Yes, on a timely request under (a) (`a_access`, `pro_se_request_keeps_copying`)."
theorem proSeCopies_settled : Settled proSeCopies := sorry

def copyWhenUnavailable : OpenQuestion where
  sections := [(.CR, "39.15"), (.CR, "38.45"), (.CR, "39.14")]
  question := "When the state does not make property or material of art. 39.15(a) reasonably \
    available, may the defendant have a copy or electronic duplicate of it, although (b) says \
    it must remain in the care, custody, or control of the court or the state?"
  assumed := "No (`b3915_mustStay`, `unavailable_still_not_copied`)."
theorem copyWhenUnavailable_settled : Settled copyWhenUnavailable := sorry

def expertDeadlineWeekend : OpenQuestion where
  sections := [(.CR, "39.14"), (.GV, "311.014")]
  question := "When the 30th or 20th day before trial under art. 39.14(b) is a weekend or \
    legal holiday, does Gov't Code § 311.014(b) move it?"
  assumed := "No: a day counted back stays where it falls (`b_requestTimely`, `b_dueDay`)."
theorem expertDeadlineWeekend_settled : Settled expertDeadlineWeekend := sorry

def redactViewersDocument : OpenQuestion where
  sections := [(.CR, "39.14")]
  question := "In art. 39.14(f), 'a document or the witness statement of another': must a \
    document be redacted before anyone views it, or only one of another's?"
  assumed := "Every document (`f_needsRedaction`)."
theorem redactViewersDocument_settled : Settled redactViewersDocument := sorry

def defendantOwnStatement : OpenQuestion where
  sections := [(.CR, "39.14")]
  question := "Is a defendant's own statement 'a copy of the witness's own statement' that art. \
    39.14(f) lets defense counsel give him?"
  assumed := "No: the exception is a witness's (`f_allows`, `own_statement_copy`)."
theorem defendantOwnStatement_settled : Settled defendantOwnStatement := sorry

def gExceptionReach : OpenQuestion where
  sections := [(.CR, "39.14")]
  question := "Does art. 39.14(g)'s 'except as provided in Subsections (e) and (f)', set after \
    'name', cover every kind of identifying information listed, or only the name?"
  assumed := "Every kind (`g_unlimited`; `g_unlimitedNarrow` is the other reading)."
theorem gExceptionReach_settled : Settled gExceptionReach := sorry

def exceptionsLiftCopyBar : OpenQuestion where
  sections := [(.CR, "39.14")]
  question := "After a good cause order or public disclosure under art. 39.14(e)(1)-(2), may \
    defense counsel give the defendant or a witness a copy, which (f) forbids without \
    stating an exception?"
  assumed := "Yes (`e_permits`)."
theorem exceptionsLiftCopyBar_settled : Settled exceptionsLiftCopyBar := sorry

def impeachmentMustTend : OpenQuestion where
  sections := [(.CR, "39.14")]
  question := "Under art. 39.14(h), must impeachment information also tend to negate guilt or \
    reduce punishment?"
  assumed := "Yes (`h_mustDisclose`)."
theorem impeachmentMustTend_settled : Settled impeachmentMustTend := sorry

def hContractors : OpenQuestion where
  sections := [(.CR, "39.14")]
  question := "Do art. 39.14(h) and (h-1), which speak of the state's possession, custody or \
    control, reach what only a person under contract with the state holds, as (a) does?"
  assumed := "No (`h_mustDisclose`, `h1_mustDisclose`)."
theorem hContractors_settled : Settled hContractors := sorry

def formExceptionNeedsPrejudice : OpenQuestion where
  sections := [(.CR, "21.02"), (.CR, "21.19"), (.CR, "27.09")]
  question := "Is an exception to form sustained for the want of a requisite of art. 21.02 \
    when the defect prejudices no substantial right of the defendant?"
  assumed := "No: art. 21.19 limits art. 27.09(2) (`heldInsufficient`)."

def formExceptionNeedsPrejudice_statute : StatuteAnswer formExceptionNeedsPrejudice where
  citation := "Tex. Code Crim. Proc. art. 21.19"
  code := .CR
  sect := "21.19"
  words := "An indictment shall not be held insufficient, nor shall the trial, judgment or other \
    proceedings thereon be affected, by reason of any defect of form which does not prejudice \
    the substantial rights of the defendant."
  holding := "No. Art. 27.09 exceptions are exceptions to form, and art. 21.19 forbids holding an \
    indictment insufficient for any form defect that prejudices no substantial right. \
    Sustaining the exception would be holding it insufficient. Tex. Const. art. V, § 12(b) \
    leaves requisites and sufficiency to law, so no constitutional requisite displaces this. \
    Which defects are of form and which prejudice remain findings."
  changed := false

def partialName : OpenQuestion where
  sections := [(.CR, "21.02"), (.CR, "21.07")]
  question := "Does an indictment that states only a surname or only a given name, which is not a \
    name the accused is otherwise known by, contain 'the name of the accused' of art. 21.02(4)?"
  assumed := "No (`namesOrDescribes`)."
theorem partialName_settled : Settled partialName := sorry

def amendOnTrialDate : OpenQuestion where
  sections := [(.CR, "28.10")]
  question := "May an indictment or information be amended on the date of trial before the \
    trial on the merits commences, which neither art. 28.10(a) nor (b) mentions?"
  assumed := "Not over objection; it stands if the defendant does not object \
    (`trialDate_permits`), as in Sodipo v. State (1990, on rehearing) and State v. Murk \
    (1991), whose texts are not among the checked opinions."

def amendOnTrialDate_ruling : Ruling amendOnTrialDate where
  citation := "Sodipo v. State, 815 S.W.2d 551, 555-56 (Tex. Crim. App. 1990) (op. on reh'g, 1991)"
  opinion := 2461353
  court := .highest
  words := "We therefore hold that the State was not permitted to amend the instant indictment on the \
    date of trial prior to trial on the merits commencing"
  holding := "Over objection, no amendment on the trial date before trial begins. Without objection the \
    error is waived and the amendment stands: State v. Murk, 815 S.W.2d 556, 558 (Tex. Crim. \
    App. 1991) (opinion 2461417): 'Even though the appellant acquiesced, error is error. If \
    one is inclined to complain of error on appeal, the rule is to raise it at trial or it is \
    waived on appeal'."
  changed := false
  currency := "Art. 28.10 was last amended in 1985. Wright v. State, 28 S.W.3d 526 (Tex. Crim. App. \
    2000), later made art. 28.10 violations subject to harm analysis, displacing Sodipo's \
    no-harm-analysis point but not the prohibition."

def abandonmentIsAmendment : OpenQuestion where
  sections := [(.CR, "28.10")]
  question := "Is abandoning a way of committing the offense, or deleting surplusage, an \
    amendment of 'a matter of form or substance' that art. 28.10 governs?"
  assumed := "No (`isAmendment`)."
theorem abandonmentIsAmendment_settled : Settled abandonmentIsAmendment := sorry

def differentOffense : OpenQuestion where
  sections := [(.CR, "28.10")]
  question := "Does an amendment that changes an element of the offense, under the same \
    statute, charge 'an additional or different offense' under art. 28.10(c)?"
  assumed := "No: a different offense is a different statutory offense \
    (`c_additionalOrDifferent`)."

def differentOffense_ruling : Ruling differentOffense where
  citation := "Flowers v. State, 815 S.W.2d 724, 728 (Tex. Crim. App. 1991)"
  opinion := 2461314
  court := .highest
  words := "Therefore, a different offense means a different statutory offense. ... A change \
    in an element of an offense changes the evidence required to prove that offense, but it \
    is still the same offense."
  holding := "No. Changing the alleged owner in a theft indictment charged the same statutory \
    offense; the amendment is then tested for prejudice to substantial rights, and one that \
    charged a different incident would prejudice them."
  changed := false
  currency := "Art. 28.10 has not been amended since December 1, 1985, before the opinion."

def tollingMustAppear : OpenQuestion where
  sections := [(.CR, "21.02"), (.CR, "12.05")]
  question := "When the date an indictment alleges is outside the limitation period, does it \
    have art. 21.02(6)'s requisite because the State can show tolling that it did not plead?"
  assumed := "No: the tolling must be pleaded in the indictment (`Indictment.face`)."

def tollingMustAppear_ruling : Ruling tollingMustAppear where
  citation := "Tita v. State, 267 S.W.3d 33, 37-38 (Tex. Crim. App. 2008)"
  opinion := 1793523
  court := .highest
  words := "Thus, Article 21.02(6) requires that an indictment indicate on its face that a \
    prosecution thereunder is not barred by the applicable statute of limitations ... \
    If, as in the instant case, the State wishes to rely upon Article 12.05(b), then Article \
    21.02(6) requires that the ... State plead such tolling facts in the indictment itself"
  holding := "No. An indictment must show on its face that it is not barred; a State that \
    relies on tolling by earlier indictments must plead it, and the motion to dismiss should \
    not have been denied although the State relied on those indictments at the hearing. The \
    case was remanded for a harm analysis."
  changed := false
  currency := "Arts. 21.02 (1966) and 12.05(b) (1974) have not been amended since the \
    opinion. State v. West (Tex. Crim. App. 2021) repeats that the indictment must show on \
    its face that it is not barred."

end CaseLaw

end TxLaw.Rules.CR.DiscoveryAndChargingInstruments
