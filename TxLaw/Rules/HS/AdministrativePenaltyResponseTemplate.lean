import TxLaw.Rules.Core

/-!
# Health and Safety Code: answering a penalty notice, and paying or appealing the order

Two templates that follow `TxLaw.Rules.HS.AdministrativePenaltyAmountTemplate`.

**The 20-day answer.** §§ 248.104, 485.104 and 501.104 are word for word the
same except for the section they cite (§ X.103, the notice); the same two
subsections sit inside §§ 243.015(g)–(h) and 254.205(g)–(h), and inside
§ 244.015(g)–(h) with one difference: under § 244.015(h) the department by order
"shall approve the determination and impose the recommended penalty", so the
order there does both (`Outcome.imposeByOrder` records the imposition).
Within 20 days after receiving the notice the person "in writing may" accept
((a)(1)) or request a hearing ((a)(2)); under (b), on acceptance "or if the
person fails to respond to the notice, the department by order shall impose the
recommended penalty". A hearing request sends the matter to the State Office of
Administrative Hearings (§ X.105(a), § 243.015(i)).

**The 30-day chain.** §§ 243.016, 244.016 and 254.206 are word for word the
same except for the section they cite. Within 30 days after an order under
§ 243.015(k) (the order after a hearing) becomes final, the person shall pay or
petition for judicial review (a); a petitioner may stay enforcement by escrow
or supersedeas bond, or ask for a stay by affidavit of inability to pay (b);
the department may contest the affidavit within five days after receiving its
copy, and the court shall hear the affidavit and stay enforcement on finding
the facts true (c); an unpaid, unstayed penalty may be collected (d); the court
upholds, reduces or sets aside the penalty (e)–(f); money paid comes back with
interest within 30 days after the judgment is final (g); a bond is released (h).

Days are day numbers on one calendar. "Within N days after" day `s` ends on day
`s + N` (Government Code § 311.014(a): the first day is excluded, the last
included), and if that is a Saturday, Sunday or legal holiday the period is
extended to the next day that is none of these (§ 311.014(b)). A bare number has
no weekday, so each test of a period takes `last`, which maps `s + N` to the
period's last day. Its default, `id`, is the day the statute names, right only
when that day is a business day. `extended holiday` applies (b), reading day
numbers as `Day` numbers (`(date 2026 11 23).n`); `X104.outcomeOn` and
`X016.statusOn` use it. Whether an act on day `s` itself is in time the text
does not say; each test that counts it is marked as a choice.

Stated as theorems rather than settled quietly:
* a late or oral hearing request: a "failure to respond" or not (`late_request_two_readings`);
* acceptance and a hearing request both in time: (b) and § X.105(a) both command
  (`accept_and_request_both`);
* § 243.016(d) has no time condition (`d_readings_differ`);
* a payment into court escrow: "pay the penalty" under (d) or not, which decides
  a default order (`escrow_payment_two_readings`) and a late deposit after a
  hearing (`escrow_after_hearing_two_readings`);
* a pending affidavit stays nothing until the court finds the facts true
  (`pending_affidavit_collectible`);
* § 243.016(h) is silent when the penalty is upheld in full (`bond_upheld_in_full_silent`).

Not modelled: the content of the notice (§ X.103); the hearing and the
department's decision (§ X.105, § 243.015(i)–(k)); §§ X.106–X.112 of chapters
248, 485 and 501, which are outside this block; which days are legal holidays
(a case supplies them); the interest rate of § 243.016(g) and any day-count
convention for it; partial payments (every payment and escrow deposit is taken to
be the full penalty); the day a bond is approved; Government Code chapter 2001;
who may be penalized and the amounts. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.HS.AdministrativePenaltyResponseTemplate

/-! ## 1. Types -/

/-- What a response to the notice does. -/
inductive Answer where
  /-- X.104(a)(1): "accept the determination and recommended penalty of the department". -/
  | accept
  /-- X.104(a)(2): "make a request for a hearing". -/
  | hearing
  /-- A response that does neither, e.g. a letter disputing the facts that asks for no hearing. -/
  | other
  deriving DecidableEq, Repr

/-- One response by the person to the notice. -/
structure Response where
  /-- What it does. X.104(a)(1)–(2) -/
  answer : Answer
  /-- The day it is made. X.104(a): "Within 20 days after the date the person receives the notice". -/
  day : Nat
  /-- X.104(a): "the person in writing may". -/
  inWriting : Bool := true
  deriving DecidableEq, Repr

/-- The notice stage under § X.104 (and § 243.015(g)–(h) and its copies). -/
structure Notice where
  /-- The day "the person receives the notice sent under Section X.103". X.104(a) -/
  receivedDay : Nat := 0
  /-- Every response the person makes. X.104(a)–(b) -/
  responses : List Response := []
  deriving DecidableEq, Repr

/-- What the text commands the department to do after the notice stage. -/
inductive Outcome where
  /-- X.104(b): "the department by order shall impose the recommended penalty".
  Under § 244.015(h) the order must "approve the determination" as well. -/
  | imposeByOrder
  /-- § X.105(a), § 243.015(i): "the department shall refer the matter". -/
  | referForHearing
  /-- Both commands are triggered at once. -/
  | both
  deriving DecidableEq, Repr

/-- Which order imposes the penalty, in chapters 243, 244 and 254. -/
inductive OrderKind where
  /-- An order "under Section 243.015(k)", made after a hearing. § 243.016(a) -/
  | afterHearing
  /-- An order under § 243.015(h), on acceptance or failure to respond. -/
  | onDefault
  deriving DecidableEq, Repr

/-- The pay-or-appeal stage under § 243.016 and its copies. A day field is
`none` when the act never happens. -/
structure Case where
  /-- Which order imposed the penalty. § 243.016(a) -/
  kind : OrderKind := .afterHearing
  /-- The day the order "becomes final". § 243.016(a) -/
  finalDay : Nat := 0
  /-- The penalty ordered, in cents. -/
  penalty : Cents := 0
  /-- The day the person pays the full penalty to the department. (a)(1), (d), (g) -/
  paidDay : Option Nat := none
  /-- The day the person files a petition for judicial review. (a)(2), (b) -/
  petitionDay : Option Nat := none
  /-- The day the person pays the full penalty "to the court for placement in an
  escrow account". (b)(1)(A) -/
  escrowDay : Option Nat := none
  /-- The day the person gives the court a supersedeas bond. (b)(1)(B) -/
  bondDay : Option Nat := none
  /-- The bond is "approved by the court" (on what day is not modelled). (b)(1)(B) -/
  bondApproved : Bool := false
  /-- The amount of the bond, in cents. (b)(1)(B)(i) -/
  bondAmount : Cents := 0
  /-- The bond "is effective until all judicial review ... is final". (b)(1)(B)(ii) -/
  bondUntilReviewFinal : Bool := false
  /-- The day the person files the sworn affidavit of inability to pay. (b)(2)(A) -/
  affidavitDay : Option Nat := none
  /-- The day a copy of the affidavit is sent to the department by certified mail. (b)(2)(B) -/
  copyMailedDay : Option Nat := none
  /-- The day the department receives the copy. (c) -/
  copyReceivedDay : Option Nat := none
  /-- The day the department files a contest to the affidavit. (c) -/
  contestDay : Option Nat := none
  /-- The day the court finds the facts alleged in the affidavit true. (c) -/
  findingDay : Option Nat := none
  deriving DecidableEq, Repr

/-- The court's judgment on review. § 243.016(e)–(h) -/
structure Judgment where
  /-- "the court sustains the finding that a violation occurred". (e), (f) -/
  sustained : Bool := true
  /-- The "full or reduced amount" the court orders paid, in cents. (e) -/
  amount : Cents := 0
  /-- The day "the judgment of the court becomes final". (g), (h) -/
  finalDay : Nat := 0
  deriving DecidableEq, Repr

/-- What § 243.016(h) says happens to a bond. -/
inductive BondFate where
  | noBond
  /-- "the penalty is not upheld": release "when the court's judgment becomes final". -/
  | releaseAtFinal
  /-- "the amount of the penalty is reduced": release "after the person pays the reduced amount". -/
  | releaseAfterPayingReduced
  /-- (h) does not speak to the case. -/
  | notAddressed
  deriving DecidableEq, Repr

/-- Did an event happen on or before day `t`? -/
def upTo (t : Nat) : Option Nat → Bool
  | some d => d ≤ t
  | none => false

/-! ## 2. The text, clause by clause

### Government Code § 311.014(b) -/

/-- The last day of a period whose unextended last day is `d`: "If the last day
of any period is a Saturday, Sunday, or legal holiday, the period is extended to
include the next day that is not a Saturday, Sunday, or legal holiday." `d` is
read as a `Day` number, which fixes its weekday. -/
def extended (holiday : Holidays) (d : Nat) : Nat :=
  ((⟨d⟩ : Day).rollPast fun x => isWeekend x || holiday x).n

/-- § 311.014(b) never shortens a period. -/
theorem le_extended (holiday : Holidays) (d : Nat) : d ≤ extended holiday d :=
  LawCore.Day.le_rollPast _ _ _

/-- `extended` looks at most 31 days ahead. -/
theorem extended_le (holiday : Holidays) (d : Nat) : extended holiday d ≤ d + 31 :=
  LawCore.Day.rollPast_le _ _ _

/-! ### §§ 248.104, 485.104, 501.104 (and § 243.015(g)–(h) and copies) -/

namespace X104

/-- (a): "Within 20 days after the date the person receives the notice ...,
the person in writing may". **A choice:** an act on the receipt day counts; a
writing dated before receipt does not (the text runs the period from receipt).
`last` carries the 20th day past a weekend or holiday (`extended`). -/
def timely (n : Notice) (r : Response) (last : Nat → Nat := id) : Bool :=
  r.inWriting && n.receivedDay ≤ r.day && r.day ≤ last (n.receivedDay + 20)

/-- (a)(1): "accept the determination and recommended penalty", in writing, in time. -/
def a1 (n : Notice) (last : Nat → Nat := id) : Bool :=
  n.responses.any fun r => r.answer == .accept && timely n r last

/-- (a)(2): "make a request for a hearing", in writing, in time. -/
def a2 (n : Notice) (last : Nat → Nat := id) : Bool :=
  n.responses.any fun r => r.answer == .hearing && timely n r last

/-- (b): "if the person fails to respond to the notice". **A choice:** the
person "fails to respond" unless a response does what (a) allows, in writing
and within the 20 days. (b) itself states no deadline and no form; the literal
alternative is `failsToRespondLiteral` (see `late_request_two_readings`). -/
def failsToRespond (n : Notice) (last : Nat → Nat := id) : Bool := !(a1 n last || a2 n last)

/-- The other reading of (b), NOT the one used for `outcome`: any response at
all, on any day and in any form, is a response. -/
def failsToRespondLiteral (n : Notice) : Bool := n.responses.isEmpty

/-- (b): "If the person accepts the determination and recommended penalty or
if the person fails to respond to the notice, the department by order shall
impose the recommended penalty." -/
def b (n : Notice) (last : Nat → Nat := id) : Bool := a1 n last || failsToRespond n last

/-- § X.105(a) / § 243.015(i): "If the person requests a hearing, the
department shall refer the matter". -/
def referral (n : Notice) (last : Nat → Nat := id) : Bool := a2 n last

/-- What the department is commanded to do. Both commands are reported when
both are triggered; the text does not say which yields. -/
def outcome (n : Notice) (last : Nat → Nat := id) : Outcome :=
  match b n last, referral n last with
  | true, true => .both
  | true, false => .imposeByOrder
  | false, _ => .referForHearing

/-- `outcome` with § 311.014(b); the day numbers in `n` are `Day` numbers. -/
def outcomeOn (holiday : Holidays) (n : Notice) : Outcome := outcome n (extended holiday)

end X104

/-! ### §§ 243.016, 244.016, 254.206 -/

namespace X016

/-- (a): "Within 30 days after the date an order of the department under
Section 243.015(k) that imposes an administrative penalty becomes final".
Only an order after a hearing has this period. **A choice:** an act on the
day the order becomes final counts; an act before it does not. `last` carries
the 30th day past a weekend or holiday (`extended`), here and in (b). -/
def within30 (c : Case) (d : Nat) (last : Nat → Nat := id) : Bool :=
  c.kind == .afterHearing && c.finalDay ≤ d && d ≤ last (c.finalDay + 30)

/-- An act that happens within the (a) period. -/
def inTime (c : Case) (act : Option Nat) (last : Nat → Nat := id) : Bool :=
  match act with
  | some d => within30 c d last
  | none => false

/-- (a)(2): "file a petition for judicial review". -/
def a2 (c : Case) (last : Nat → Nat := id) : Bool := inTime c c.petitionDay last

/-- (b)(1)(A): within the period, "a person who files a petition" may stay
enforcement by "paying the penalty to the court for placement in an escrow account". -/
def b1A (c : Case) (last : Nat → Nat := id) : Bool := a2 c last && inTime c c.escrowDay last

/-- (b)(1)(B)(i): the bond "is for the amount of the penalty". **A choice:**
a bond for more also qualifies. -/
def b1Bi (c : Case) : Bool := c.penalty ≤ c.bondAmount

/-- (b)(1)(B): "giving the court a supersedeas bond approved by the court" that
(i) is for the amount of the penalty and (ii) "is effective until all judicial
review of the department's order is final". -/
def b1B (c : Case) (last : Nat → Nat := id) : Bool :=
  a2 c last && inTime c c.bondDay last && c.bondApproved && b1Bi c && c.bondUntilReviewFinal

/-- (b)(2): "request the court to stay enforcement" by (A) filing the sworn
affidavit and (B) sending a copy by certified mail, both within the period. -/
def b2 (c : Case) (last : Nat → Nat := id) : Bool :=
  a2 c last && inTime c c.affidavitDay last && inTime c c.copyMailedDay last

/-- (c): the department "may file with the court, within five days after the
date the copy is received, a contest to the affidavit". **A choice:** a
contest filed on the day of receipt counts. `last` carries the 5th day past a
weekend or holiday. -/
def cContestTimely (c : Case) (last : Nat → Nat := id) : Bool :=
  match c.copyReceivedDay, c.contestDay with
  | some r, some k => r ≤ k && k ≤ last (r + 5)
  | _, _ => false

/-- (c): the court "shall stay the enforcement of the penalty on finding that
the alleged facts are true". The stay begins on the finding, which must be on
or after the day the affidavit was filed (a finding on facts "alleged in the
affidavit" cannot precede it). -/
def cStay (c : Case) (last : Nat → Nat := id) : Bool :=
  b2 c last && match c.findingDay, c.affidavitDay with
    | some f, some a => a ≤ f
    | _, _ => false

/-- Enforcement is stayed on day `t`, under (b)(1) or (c). -/
def stayedBy (c : Case) (t : Nat) (last : Nat → Nat := id) : Bool :=
  (b1A c last && upTo t c.escrowDay) || (b1B c last && upTo t c.bondDay)
    || (cStay c last && upTo t c.findingDay)

/-- (d): "If the person does not pay the penalty". **A choice:** paying the
penalty into court escrow is paying it, here as in (g) (`paidPenalty`): (b)(1)(A)
itself calls it "paying the penalty to the court". The other reading, payment to
the department only, gives a different answer for a default order
(`escrow_payment_two_readings`) and for a late deposit, or one with no petition,
after a hearing (`escrow_after_hearing_two_readings`). Payment counts on whatever day it is made. -/
def paidBy (c : Case) (t : Nat) : Bool := upTo t c.paidDay || upTo t c.escrowDay

/-- (d), as written: "If the person does not pay the penalty and the
enforcement of the penalty is not stayed, the penalty may be collected." It
has no time condition. -/
def dLiteral (c : Case) (t : Nat) (last : Nat → Nat := id) : Bool :=
  !paidBy c t && !stayedBy c t last

/-- (d), read with (a): collection only after the 30-day period has run. -/
def dAfterPeriod (c : Case) (t : Nat) (last : Nat → Nat := id) : Bool :=
  last (c.finalDay + 30) < t && dLiteral c t last

/-- May the penalty be collected on day `t`? **A choice:** for an order after
a hearing, (d) is read with (a), so the 30 days to pay or petition are not cut
short (the reading under which (a) and (b) have effect); for an order on
default, which (a) does not reach, (d) is read as written (`d_readings_differ`). -/
def collectible (c : Case) (t : Nat) (last : Nat → Nat := id) : Bool :=
  match c.kind with
  | .afterHearing => dAfterPeriod c t last
  | .onDefault => dLiteral c t last

/-- Where the penalty stands on day `t`. -/
inductive Status where
  | paid | stayed | collectible | stayRequested | open
  deriving DecidableEq, Repr

/-- The state of the case on day `t`. -/
def status (c : Case) (t : Nat) (last : Nat → Nat := id) : Status :=
  if paidBy c t then .paid
  else if stayedBy c t last then .stayed
  else if collectible c t last then .collectible
  else if b2 c last && upTo t c.affidavitDay && upTo t c.copyMailedDay then .stayRequested
  else .open

/-- `status` with § 311.014(b); `t` and the day fields of `c` are `Day` numbers. -/
def statusOn (holiday : Holidays) (c : Case) (t : Nat) : Status := status c t (extended holiday)

/-- (e)–(f): what is owed after review. (e) "the court may uphold or reduce
the amount"; (f) "If the court does not sustain the finding that a violation
occurred, the court shall order that a penalty is not owed." -/
def owed (j : Judgment) : Cents := if j.sustained then j.amount else 0

/-- (g): "If the person paid the penalty". **A choice:** paying the penalty to
the court for escrow under (b)(1)(A) counts as paying it (the same reading as
`paidBy` for (d)). -/
def paidPenalty (c : Case) : Bool := c.paidDay.isSome || c.escrowDay.isSome

/-- (g): remittance is ordered if the person paid and "the amount of the
penalty is reduced or the penalty is not upheld". -/
def g (c : Case) (j : Judgment) : Bool := paidPenalty c && owed j < c.penalty

/-- (g): "the appropriate amount". **A choice:** the text does not define it;
taken as the penalty less what the judgment leaves owed. -/
def gAmount (c : Case) (j : Judgment) : Cents := c.penalty - owed j

/-- (g): remitted "within 30 days after the date that the judgment of the
court becomes final". **A choice:** a remittance on the day the judgment
becomes final counts. `last` carries the 30th day past a weekend or holiday. -/
def gTimely (j : Judgment) (d : Nat) (last : Nat → Nat := id) : Bool :=
  j.finalDay ≤ d && d ≤ last (j.finalDay + 30)

/-- (g): interest "for the period beginning on the date the penalty is paid
and ending on the date the penalty is remitted", in days. -/
def gInterestDays (paidDay remitDay : Nat) : Nat := remitDay - paidDay

/-- (h). **A choice:** "the penalty is not upheld" is taken as the court not
sustaining the violation, and "reduced" as sustaining it for less. -/
def h (c : Case) (j : Judgment) : BondFate :=
  if c.bondDay.isNone then .noBond
  else if !j.sustained then .releaseAtFinal
  else if j.amount < c.penalty then .releaseAfterPayingReduced
  else .notAddressed

end X016

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.HS, "248.103"), (.HS, "248.104"), (.HS, "248.105"), (.HS, "485.103"), (.HS, "485.104"),
   (.HS, "485.105"), (.HS, "501.103"), (.HS, "501.104"), (.HS, "501.105"), (.HS, "243.015"),
   (.HS, "243.016"), (.HS, "244.015"), (.HS, "244.016"), (.HS, "254.205"), (.HS, "254.206"),
   (.HS, "248.106"), (.HS, "248.107"), (.HS, "248.108"), (.HS, "248.109"),
   (.GV, "311.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- Heading and number of subdivisions of a section, as the corpus records them. -/
def shape (c : Code) (l : String) : Option (String × Nat) :=
  (corpus c).findSome? fun ch =>
    (ch.sections.find? fun s => s.label == l).map fun s => (s.heading, s.subdivisions)

-- The copies agree in heading and in shape (the corpus does not hold the text,
-- so the word-for-word comparison was made by reading the printed sections).
#guard shape .HS "248.104" == shape .HS "485.104" && shape .HS "485.104" == shape .HS "501.104"
  && (shape .HS "248.104").isSome
#guard shape .HS "243.016" == shape .HS "244.016" && shape .HS "244.016" == shape .HS "254.206"
  && (shape .HS "243.016").isSome

/-! ### The 20-day answer -/

open X104 in
/-- **Silence ends in imposition, under either reading.** No response at all,
whenever the notice arrives: (b) commands an order. -/
theorem silence_imposes (d : Nat) :
    outcome { receivedDay := d } = .imposeByOrder ∧
      failsToRespondLiteral { receivedDay := d } = true := by
  simp [outcome, b, failsToRespond, failsToRespondLiteral, referral, a1, a2]

open X104 in
/-- **Without a timely written hearing request, an order — under this file's
reading of "fails to respond"** (`failsToRespond`, a choice; see
`late_request_two_readings`). On that reading a late or oral request, an
acceptance, or a letter that does neither all lead to an order. Under the
literal reading, a late or oral request or a letter that does neither is a
response, and (b) commands nothing. -/
theorem no_timely_request_imposes (n : Notice) (last : Nat → Nat) (h : a2 n last = false) :
    outcome n last = .imposeByOrder := by
  simp [outcome, b, failsToRespond, referral, h]

open X104 in
/-- A referral, with no order, happens exactly when a timely written hearing
request is made and no timely acceptance. -/
theorem referral_iff (n : Notice) (last : Nat → Nat) :
    outcome n last = .referForHearing ↔ a2 n last = true ∧ a1 n last = false := by
  unfold outcome b failsToRespond referral
  cases h1 : a1 n last <;> cases h2 : a2 n last <;> simp

/-- The 20th day after receipt is the last day and the 21st is too late, when the
20th is not a weekend or holiday (the default `last`). -/
example : X104.outcome { receivedDay := 10, responses := [{ answer := .hearing, day := 30 }] }
      = .referForHearing ∧
    X104.outcome { receivedDay := 10, responses := [{ answer := .hearing, day := 31 }] }
      = .imposeByOrder := by decide

/-- Notice received Monday 23 November 2026: day 20 is Sunday 13 December, so a
written request on Monday the 14th is in time (§ 311.014(b)) and one on Tuesday
the 15th is not. If the 14th is a legal holiday, the 15th is in time. -/
example :
    let n (d : Day) : Notice :=
      { receivedDay := (date 2026 11 23).n, responses := [{ answer := .hearing, day := d.n }] }
    X104.outcomeOn noHolidays (n (date 2026 12 14)) = .referForHearing ∧
    X104.outcomeOn noHolidays (n (date 2026 12 15)) = .imposeByOrder ∧
    X104.outcomeOn (· == date 2026 12 14) (n (date 2026 12 15)) = .referForHearing := by decide

/-- **A late hearing request: is it a "failure to respond"?** (a) gives 20
days; (b) speaks of a person who "fails to respond to the notice" with no
deadline of its own. A written request on the 21st day (when the 20th is a
business day) is no response under
this file's reading, and a response under the literal one, which would leave
neither (a)(1) nor "fails to respond" met and so no command in (b). -/
theorem late_request_two_readings :
    ∃ n : Notice, X104.failsToRespond n = true ∧ X104.failsToRespondLiteral n = false ∧
      X104.a1 n = false ∧ X104.a2 n = false :=
  ⟨{ receivedDay := 0, responses := [{ answer := .hearing, day := 21 }] }, by decide⟩

/-- **An acceptance and a hearing request, both in time.** The person accepts
on day 2 and asks for a hearing on day 10. (b) says the department "shall
impose" by order; § X.105(a) says that if the person requests a hearing the
department "shall refer the matter". Neither section says which yields, or
whether either writing withdraws the other. -/
theorem accept_and_request_both :
    X104.outcome
      { receivedDay := 0,
        responses := [{ answer := .accept, day := 2 }, { answer := .hearing, day := 10 }] }
      = .both := by
  decide

/-! ### The 30-day chain -/

open X016 in
/-- A stay of any kind needs a petition for judicial review filed in the
30-day period. -/
theorem stay_needs_petition (c : Case) (t : Nat) (last : Nat → Nat)
    (h : stayedBy c t last = true) : a2 c last = true := by
  cases ha : a2 c last <;> simp_all [stayedBy, cStay, b1A, b1B, b2]

open X016 in
/-- **Doing nothing ends in collection.** If the person neither pays (to the
department or into escrow) nor petitions, then once the 30-day period, as
extended by `last`, has run, the penalty may be collected, for either kind of
order. -/
theorem nothing_done_collectible (c : Case) (t : Nat) (last : Nat → Nat) (hp : c.paidDay = none)
    (he : c.escrowDay = none) (hq : c.petitionDay = none) (ht : last (c.finalDay + 30) < t) :
    status c t last = .collectible := by
  have hs : stayedBy c t last = false := by
    cases h : stayedBy c t last
    · rfl
    · have := stay_needs_petition c t last h
      simp [a2, inTime, hq] at this
  have hpaid : paidBy c t = false := by simp [paidBy, upTo, hp, he]
  cases hk : c.kind <;>
    simp [status, hpaid, hs, collectible, dAfterPeriod, dLiteral, hk, ht]

open X016 in
/-- **The deadlines chain.** If the affidavit copy is mailed in the 30-day
period, takes at most `k` days in the mail, and the department contests within
five days of receipt, the contest is filed by day 35 + `k` after the order
became final, plus what § 311.014(b) adds to each of the two periods (at most
`x` days each; `x = 0` when neither ends on a weekend or holiday). The receipt
day is not fixed by the text, so the bound on the mail time is a hypothesis. -/
theorem contest_by_day_35_plus_mail (c : Case) (m r q k x : Nat) (last : Nat → Nat)
    (hx : last (c.finalDay + 30) ≤ c.finalDay + 30 + x) (hy : last (r + 5) ≤ r + 5 + x)
    (hb : b2 c last = true) (hm : c.copyMailedDay = some m) (hr : c.copyReceivedDay = some r)
    (hq : c.contestDay = some q) (hmail : r ≤ m + k) (hc : cContestTimely c last = true) :
    q ≤ c.finalDay + 35 + k + 2 * x := by
  simp only [b2, inTime, hm, within30, Bool.and_eq_true, decide_eq_true_eq] at hb
  simp only [cContestTimely, hr, hq, Bool.and_eq_true, decide_eq_true_eq] at hc
  omega

/-- **(d) has no time condition.** On day 10 of the 30, a person who has done
nothing has not paid and is not stayed, so (d) as written lets the penalty be
collected, though (a) still gives the person 20 more days to petition and (b)
to obtain a stay. Reading the section as a whole, collection waits for the
period; this file chooses that reading for orders after a hearing
(`collectible`). -/
theorem d_readings_differ :
    ∃ c : Case, X016.dLiteral c 110 = true ∧ X016.dAfterPeriod c 110 = false ∧
      X016.status c 110 = .open :=
  ⟨{ finalDay := 100, penalty := 1_000_00 }, by decide⟩

/-- **A pending affidavit stays nothing.** The person petitions, files the
affidavit and mails the copy in time; the department does not contest; the
court has not yet ruled. (b)(2) is only a request "to stay"; (c) commands the
court to hold a hearing on the affidavit "as soon as practicable", contest or
not, but stays enforcement only "on finding that the alleged facts are true";
and (d) lets an unpaid, unstayed penalty be collected. Nothing in the text stays
enforcement while the request is pending. Once the court finds the facts true
(here on day 150), enforcement is stayed. -/
theorem pending_affidavit_collectible :
    ∃ c : Case, X016.b2 c = true ∧ X016.status c 120 = .stayRequested ∧
      X016.status c 140 = .collectible ∧
      X016.status { c with findingDay := some 150 } 160 = .stayed :=
  ⟨{ finalDay := 100, penalty := 1_000_00, petitionDay := some 110, affidavitDay := some 110,
     copyMailedDay := some 110, copyReceivedDay := some 113 }, by decide⟩

open X016 in
/-- **An order on default has no stay under (b).** § 243.016(a) speaks of "an
order of the department under Section 243.015(k)", the order after a hearing,
and (b) runs "within the 30-day period prescribed by Subsection (a)". This
theorem restates that encoding (`within30` requires `.afterHearing`): the order
§ 243.015(h) requires on acceptance or silence is not a (k) order, so nothing
the person does stays it under (b). The same holds in chapters 244 and 254. -/
theorem default_order_no_stay (c : Case) (t : Nat) (last : Nat → Nat) (h : c.kind = .onDefault) :
    stayedBy c t last = false := by
  have ha : a2 c last = false := by
    cases hp : c.petitionDay <;> simp [a2, inTime, within30, hp, h]
  simp [stayedBy, b1A, b1B, cStay, b2, ha]

/-- **Payment into court escrow: is it "pay the penalty" under (d)?** A default
order is final on day 100; on day 101 the person petitions and pays the full
penalty to the court for escrow. That is no (b)(1)(A) stay, since (b) does not
reach a default order (`default_order_no_stay`). If escrow is payment (this
file's reading, the same as for (g)), (d) is not met and the penalty may not be
collected; if only payment to the department counts, the penalty is unpaid and
unstayed and may be collected at once. After a hearing, a deposit made in the
period with a timely petition is a stay, so the two readings agree on collection;
a late deposit, or one with no petition, is no (b)(1)(A) stay, and once the
period has run they differ unless something else stays enforcement
(`escrow_after_hearing_two_readings`). -/
theorem escrow_payment_two_readings :
    ∃ c : Case, c.kind = .onDefault ∧ X016.status c 102 = .paid ∧
      X016.collectible c 102 = false ∧
      (!upTo 102 c.paidDay && !X016.stayedBy c 102) = true :=
  ⟨{ kind := .onDefault, finalDay := 100, penalty := 1_000_00, petitionDay := some 101,
     escrowDay := some 101 }, by decide⟩

/-- **The same question after a hearing.** The petition is in time (day 105) but
the deposit is a day late (day 131), so it is no (b)(1)(A) stay. Counted as
payment, the penalty is paid; if it is not payment, the penalty is unpaid and
unstayed after the period and may be collected. The same holds for a deposit
made in time with no petition (the last two conjuncts). -/
theorem escrow_after_hearing_two_readings :
    ∃ c : Case, c.kind = .afterHearing ∧ X016.status c 140 = .paid ∧
      X016.collectible c 140 = false ∧
      (!upTo 140 c.paidDay && !X016.stayedBy c 140 && c.finalDay + 30 < 140) = true ∧
      X016.status { c with petitionDay := none, escrowDay := some 110 } 140 = .paid ∧
      X016.stayedBy { c with petitionDay := none, escrowDay := some 110 } 140 = false :=
  ⟨{ finalDay := 100, penalty := 1_000_00, petitionDay := some 105, escrowDay := some 131 },
    by decide⟩

/-- A bond for the penalty, approved, effective until review is final, given
in time: stayed. The same bond not approved by the court stays nothing, and
the penalty may be collected after the period. -/
example :
    let c : Case :=
      { finalDay := 100, penalty := 1_000_00, petitionDay := some 105, bondDay := some 106,
        bondApproved := true, bondAmount := 1_000_00, bondUntilReviewFinal := true }
    X016.status c 140 = .stayed ∧ X016.status { c with bondApproved := false } 140 = .collectible :=
  by decide

/-- An order final on Thursday 12 November 2026: day 30 is Saturday 12 December.
A petition and bond on Monday the 14th are in time (§ 311.014(b)) and stay
enforcement; with nothing done, collection waits until Tuesday the 15th. -/
example :
    let day (d : Nat) : Nat := (date 2026 12 d).n
    let c : Case :=
      { finalDay := (date 2026 11 12).n, penalty := 1_000_00, petitionDay := some (day 14),
        bondDay := some (day 14), bondApproved := true, bondAmount := 1_000_00,
        bondUntilReviewFinal := true }
    let idle : Case := { c with petitionDay := none, bondDay := none }
    X016.statusOn noHolidays c (day 20) = .stayed ∧
    X016.statusOn noHolidays idle (day 14) = .open ∧
    X016.statusOn noHolidays idle (day 15) = .collectible := by decide

/-- A copy received Monday 7 December 2026: the 5th day is Saturday the 12th, so
a contest on Monday the 14th is in time. A remittance on Monday the 14th is
likewise in time for a judgment final on 12 November. -/
example :
    X016.cContestTimely
      { copyReceivedDay := some (date 2026 12 7).n, contestDay := some (date 2026 12 14).n }
      (extended noHolidays) = true ∧
    X016.gTimely { finalDay := (date 2026 11 12).n } (date 2026 12 14).n (extended noHolidays)
      = true := by decide

/-! ### Judgment, refund and bond -/

open X016 in
/-- **The person ends up out exactly what the court says is owed.** When
remittance is ordered under (g), the amount remitted plus the amount owed
under (e)–(f) is the penalty paid. -/
theorem refund_plus_owed (c : Case) (j : Judgment) (hg : g c j = true) :
    gAmount c j + owed j = c.penalty := by
  simp only [g, Bool.and_eq_true, decide_eq_true_eq] at hg
  obtain ⟨_, h2⟩ := hg
  exact Nat.sub_add_cancel (Nat.le_of_lt h2)

open X016 in
/-- **The interest period is bounded by the chain.** If the penalty was paid
on day `p` and is remitted in time under (g), interest runs for at most
`judgment final + 30 + x − p` days, where `x` is the most § 311.014(b) adds to
the period (`x = 0` when day 30 is not a weekend or holiday). -/
theorem interest_days_bound (j : Judgment) (p d x : Nat) (last : Nat → Nat)
    (hx : last (j.finalDay + 30) ≤ j.finalDay + 30 + x) (hd : gTimely j d last = true) :
    gInterestDays p d ≤ j.finalDay + 30 + x - p := by
  simp only [gTimely, Bool.and_eq_true, decide_eq_true_eq] at hd
  simp only [gInterestDays]
  omega

/-- A $1,000 penalty paid into escrow on day 110, reduced to $400 by a judgment
final on day 400, remitted on day 425: $600 comes back, with 315 days of
interest. -/
example :
    let c : Case :=
      { finalDay := 100, penalty := 1_000_00, petitionDay := some 105, escrowDay := some 110 }
    let j : Judgment := { amount := 400_00, finalDay := 400 }
    X016.g c j = true ∧ X016.gAmount c j = 600_00 ∧ X016.gTimely j 425 = true ∧
      X016.gInterestDays 110 425 = 315 := by
  simp [X016.g, X016.gAmount, X016.owed, X016.paidPenalty, X016.gTimely, X016.gInterestDays]

/-- **(h) is silent when the penalty is upheld in full.** It releases the bond
when the penalty is not upheld, and after payment when it is reduced, and says
nothing else. (The bond's own terms, given "for the amount of the penalty",
presumably answer the case; the section does not.) -/
theorem bond_upheld_in_full_silent :
    X016.h { penalty := 1_000_00, bondDay := some 5 } { amount := 1_000_00 } = .notAddressed := by
  decide

/-! ### Questions only case law can settle -/

namespace CaseLaw

/-- `X104.failsToRespond`, `X104.outcome`, `no_timely_request_imposes` (see `late_request_two_readings`). -/
def lateOrOralResponse : OpenQuestion where
  sections := [(.HS, "248.104"), (.HS, "485.104"), (.HS, "501.104"), (.HS, "243.015"),
    (.HS, "244.015"), (.HS, "254.205")]
  question := "Under § 248.104(b) (and its copies), does a person who answers the notice late, \
    orally, or without accepting or requesting a hearing \"fail to respond to the notice\", so \
    that the department shall impose the recommended penalty by order?"
  assumed := "Yes: only a written acceptance or hearing request within the 20 days of (a) is a \
    response (`X104.failsToRespond`), not any response at all (`X104.failsToRespondLiteral`)."

/-- `X104.timely`, `X016.within30`, `X016.cContestTimely`, `X016.gTimely`. -/
def actOnStartDay : OpenQuestion where
  sections := [(.HS, "248.104"), (.HS, "243.016"), (.GV, "311.014")]
  question := "Is an act done on the very day a period \"within N days after\" starts (the day the \
    notice is received, § 248.104(a); the day the order or judgment becomes final, § 243.016(a), \
    (g); the day the affidavit copy is received, § 243.016(c)) done within the period, and is an \
    act before that day not?"
  assumed := "An act on the starting day counts and an act before it does not (`X104.timely`, \
    `X016.within30`, `X016.cContestTimely`, `X016.gTimely`)."

/-- `X016.b1Bi`, `X016.b1B`, `X016.stayedBy`. -/
def bondAboveThePenalty : OpenQuestion where
  sections := [(.HS, "243.016"), (.HS, "244.016"), (.HS, "254.206")]
  question := "Does a supersedeas bond for more than the penalty satisfy § 243.016(b)(1)(B)(i), \
    \"is for the amount of the penalty\"?"
  assumed := "Yes: any bond at least the penalty qualifies (`X016.b1Bi`)."

/-- `X016.paidBy`, `X016.paidPenalty`, `X016.status`, `X016.g` (see `escrow_payment_two_readings`). -/
def escrowIsPayment : OpenQuestion where
  sections := [(.HS, "243.016"), (.HS, "244.016"), (.HS, "254.206")]
  question := "Is paying the penalty to the court for escrow (§ 243.016(b)(1)(A)) \"pay[ing] the \
    penalty\" under (d), so that it bars collection even where (b) gives no stay (an order on \
    default, or a deposit made late or without a petition), and under (g), so that it entitles the \
    person to remittance with interest?"
  assumed := "Yes, under both (d) and (g) (`X016.paidBy`, `X016.paidPenalty`)."

/-- `X016.collectible`, `X016.status`, `nothing_done_collectible` (see `d_readings_differ`). -/
def collectionDuringPeriod : OpenQuestion where
  sections := [(.HS, "243.016"), (.HS, "244.016"), (.HS, "254.206")]
  question := "May an unpaid, unstayed penalty imposed by an order after a hearing be collected \
    under § 243.016(d) before the 30 days of (a) have run, and is an order on default under \
    § 243.015(h) collectible under (d) at once?"
  assumed := "After a hearing, not until the 30 days have run (`X016.dAfterPeriod`); on default, \
    as soon as it is unpaid and unstayed (`X016.dLiteral`); combined in `X016.collectible`."

/-- `X016.gAmount`, `refund_plus_owed`. -/
def appropriateAmount : OpenQuestion where
  sections := [(.HS, "243.016"), (.HS, "244.016"), (.HS, "254.206")]
  question := "What is \"the appropriate amount\" to be remitted under § 243.016(g) when the \
    penalty is reduced or not upheld?"
  assumed := "The penalty paid less what the judgment under (e)-(f) leaves owed (`X016.gAmount`)."

/-- `X016.h`, `bond_upheld_in_full_silent`. -/
def notUpheldVersusReduced : OpenQuestion where
  sections := [(.HS, "243.016"), (.HS, "244.016"), (.HS, "254.206")]
  question := "In § 243.016(h), does \"the penalty is not upheld\" mean only that the court does \
    not sustain the violation (f), with \"reduced\" covering a sustained violation at a lower \
    amount (e), or does a reduced penalty also count as \"not upheld\"?"
  assumed := "\"Not upheld\" is a finding of no violation (bond released when the judgment is \
    final) and \"reduced\" a sustained violation for less (bond released after the reduced \
    amount is paid) (`X016.h`)."

theorem lateOrOralResponse_settled : Settled lateOrOralResponse := sorry
theorem actOnStartDay_settled : Settled actOnStartDay := sorry
theorem bondAboveThePenalty_settled : Settled bondAboveThePenalty := sorry
theorem escrowIsPayment_settled : Settled escrowIsPayment := sorry
theorem collectionDuringPeriod_settled : Settled collectionDuringPeriod := sorry
theorem appropriateAmount_settled : Settled appropriateAmount := sorry
theorem notUpheldVersusReduced_settled : Settled notUpheldVersusReduced := sorry

end CaseLaw

end TxLaw.Rules.HS.AdministrativePenaltyResponseTemplate
