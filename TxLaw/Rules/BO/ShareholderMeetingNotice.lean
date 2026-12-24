import TxLaw.Rules.Core

/-!
# Business Organizations Code §§ 21.351–21.353, 21.357, 21.906(a), 6.051(a)(2), 6.101: shareholder meetings, notice and record dates

Written from the official text as downloaded (current through 2025).

* § 21.351(b): a court in the county of the principal executive office may order
  an annual meeting if none is held (and no written consent is executed) "within
  any 13-month period", on application of a shareholder who has first asked the
  corporation in writing, unless § 21.655 excuses the meeting.
* § 21.352: who may call a special meeting — (a)(1) the president, the board, or
  a person the certificate or bylaws authorize; (a)(2) holders of the percentage
  the certificate specifies, "not to exceed 50 percent", or by default "at least
  10 percent"; (b) the record date for a shareholder call; (c) only noticed
  business, apart from procedural matters.
* § 21.353: written notice "not later than the 10th day and not earlier than the
  60th day before the date of the meeting", except as § 21.456 provides
  (fundamental business transactions: "not later than the 21st day"); (b) the
  purpose of a special meeting; (c) list-access information for a remote meeting.
* § 6.051(a)(2), which § 21.353(a) brings in: the notice states "the date and
  time of the meeting" and its location, the form of the remote communications
  system with the means of accessing it, or both.
* § 21.906(a): when ratification of a defective corporate act goes to the
  shareholders under § 21.905, notice "of the time, place, if any, and purpose of
  the meeting" at least 20 days before it.
* § 21.357 with § 6.101(b): a record date the directors set must be "at least
  10 days before" the meeting and not earlier than the 60th day before the date
  the meeting "is originally to be taken". § 6.101(c) with § 21.355: closing the
  transfer books (at most 60 days, and through the 10 days before the meeting).
  § 6.101(d)(1): the default record date is the day notice is given.
  § 6.101(e): the record date carries over to an adjournment.

Also read: § 21.3531 and § 6.051(b) (when notice is "given"), § 21.456, § 21.655,
§ 6.102 (consent record dates, outside this block), § 3.005(b) (certificate
provisions "not inconsistent with law"), § 1.051 and Gov't Code § 311.014(a)
(the Code Construction Act counts days: first day excluded, last included) and
§ 311.026(a) (provisions construed "so that effect is given to both"). Under
§ 311.014(a) "the 10th day ... before" day `m` is day `m - 10`; see `s21357` for
"at least 10 days before".

Days are whole numbers on one calendar (day 0, 1, 2, ...). A percentage set by
the certificate is in basis points (`50_00` is 50%).

Readings recorded rather than taken silently:
* A certificate percentage over 50%: is it capped at 50% or ineffective (so the
  10% default applies)? `a2` caps; `a2Fallback` is the other reading;
  `over_fifty_readings_differ` separates them. Either way holders of half the
  voting shares can call (`half_always_suffices`).
* § 21.351(b) "not held or ... not executed": read as neither occurring
  (`b351`); `annual_or_readings_differ` shows the literal "or" gives another answer.
* Resolved by the text, not left open: for a fundamental business transaction
  § 21.456(c)(1) displaces only § 21.353(a)'s 10-day bound, so the 60-day bound
  still applies (`timely`).
* § 21.906(a) sets only a 20-day minimum and displaces nothing in § 21.353(a), so
  both apply and the 60-day bound stands (`timely`; Gov't Code § 311.026(a)).
* A meeting held partly by remote communication: § 6.051(a)(2)(A) and (B) are
  joined by "or", though both conditions are met. Read as requiring the location,
  the form of the system and the means of access (`a2_6051`); `a2_6051Either` is
  the other reading.

Not modelled: who is entitled to notice (§ 21.353(a) names each shareholder
entitled to vote; § 21.456(a) reaches every shareholder); § 21.456(b) and (c)(2)
contents; § 21.906(a)'s recipients (holders of valid and putative shares, voting
or not) and § 21.906(b) contents; any change the governing documents make to
§ 6.051(a) ("Subject to this code and the governing documents"); the manner of
notice under § 6.051(a)(1) and consent under § 21.3531; staggered notices
given on different days; § 311.014(b) weekend extension when counting
backwards; a certificate that measures its percentage against a base other than
the shares entitled to vote at the proposed meeting (one base is used for the
cap and the default); fractional basis points; the court's discretion under
§ 21.351(b) ("may order"); § 21.351(c); the day on which the governing authority
sets a record date, so § 6.101(b)'s "in advance" is not modelled. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Rules.BO.ShareholderMeetingNotice

/-! ## 1. Types -/

/-- What the certificate of formation says about shareholder calls. -/
structure Corp where
  /-- Shares entitled to vote at the proposed special meeting. § 21.352(a)(2) -/
  votingShares : Nat
  /-- Percentage the certificate specifies for a shareholder call, in basis
  points; `none` if it specifies none. § 21.352(a)(2) -/
  charterBp : Option Nat := none
  deriving DecidableEq, Repr

/-- Who calls a special meeting. § 21.352(a) -/
inductive Caller where
  /-- (a)(1) "the president" -/
  | president
  /-- (a)(1) "the board of directors" -/
  | board
  /-- (a)(1) a person, `authorized` or not, claiming authority under the certificate or bylaws -/
  | other (authorized : Bool)
  /-- (a)(2) shareholders together holding `held` voting shares -/
  | holders (held : Nat)
  deriving DecidableEq, Repr

/-- A shareholders' meeting. -/
structure Meeting where
  /-- The date the meeting is originally to be held: "the date of the meeting"
  (§ 21.353(a), § 21.357) and the date the action "is originally to be taken"
  (§ 6.101(b)). -/
  day : Nat
  /-- The day an adjourned session is held, if the meeting is adjourned.
  § 6.101(e), § 21.357 ("any adjournment of the meeting"). -/
  adjournedDay : Option Nat := none
  /-- A special meeting. § 21.353(b) -/
  special : Bool := false
  /-- A fundamental business transaction is submitted at it. § 21.456 -/
  fundamental : Bool := false
  /-- Held by means of remote communication, wholly or in part. § 21.353(c),
  § 6.051(a)(2)(B) -/
  remote : Bool := false
  /-- Held "solely by using a conference telephone or other communications
  system". § 6.051(a)(2)(A). Read only with `remote`. -/
  solelyRemote : Bool := false
  /-- The ratification of a defective corporate act is required to be submitted
  to the shareholders at it under § 21.905. § 21.906(a) -/
  ratification : Bool := false
  deriving DecidableEq, Repr

/-- A notice of the meeting. -/
structure Notice where
  /-- The day notice is given: for mail, the day deposited; for fax or e-mail,
  the day transmitted (§ 6.051(b), § 21.3531(b)). -/
  day : Nat
  /-- Purposes stated, as identifiers. § 21.353(b), § 21.352(c) -/
  purposes : List Nat := []
  /-- Says how to access the list of shareholders entitled to vote. § 21.353(c) -/
  listAccessInfo : Bool := false
  /-- States the date of the meeting. § 6.051(a)(2) -/
  statesDate : Bool := false
  /-- States the time of the meeting. § 6.051(a)(2) -/
  statesTime : Bool := false
  /-- States the location of the meeting. § 6.051(a)(2)(A) -/
  statesLocation : Bool := false
  /-- States the form of communications system to be used. § 6.051(a)(2)(B) -/
  statesSystemForm : Bool := false
  /-- States the means of accessing the communications system. § 6.051(a)(2)(B) -/
  statesSystemAccess : Bool := false
  deriving DecidableEq, Repr

/-- An item of business brought up at a special meeting. § 21.352(c) -/
structure Item where
  /-- A procedural matter. -/
  procedural : Bool := false
  /-- The purpose it falls within, if any. -/
  purpose : Option Nat := none
  deriving DecidableEq, Repr

/-- Closing of the share transfer records: closed on days `start` through
`start + len - 1`. § 6.101(c), § 21.355 -/
structure Closure where
  /-- First closed day. -/
  start : Nat
  /-- Number of days closed. -/
  len : Nat
  deriving DecidableEq, Repr

/-- The facts § 21.351(b) and § 21.655(a) ask about. -/
structure AnnualFacts where
  /-- The applicant "previously submitted a written request to the corporation
  that an annual meeting be held". § 21.351(b) -/
  priorWrittenRequest : Bool := false
  /-- The court is "in the county in which the principal executive office of the
  corporation is located". § 21.351(b) -/
  courtInPrincipalOfficeCounty : Bool := false
  /-- An annual meeting was held within the 13-month period. § 21.351(b) -/
  annualHeld : Bool := true
  /-- Written consent "instead of the annual meeting" was executed within the
  13-month period. § 21.351(b) -/
  consentExecuted : Bool := false
  /-- An investment company. § 21.655(a) -/
  investmentCompany : Bool := false
  /-- Its certificate or bylaws so provide. § 21.655(a) -/
  docsExcuseMeeting : Bool := false
  /-- An election of directors is not required that year under the Investment
  Company Act. § 21.655(a) -/
  noElectionRequired : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 21.352(a)(1): "the president, the board of directors, or any other person
authorized to call special meetings by the certificate of formation or bylaws". -/
def a1 : Caller → Bool
  | .president | .board => true
  | .other authorized => authorized
  | .holders _ => false

/-- § 21.352(a)(2), default: "if no percentage is specified, at least 10 percent
of all of the shares of the corporation entitled to vote". -/
def a2Default (c : Corp) (held : Nat) : Bool := c.votingShares * 10_00 ≤ held * 100_00

/-- § 21.352(a)(2), certificate: "the holders of the percentage of shares
specified in the certificate of formation, not to exceed 50 percent". Holders of
more than the percentage hold the percentage, as the default clause says in terms
("at least"). **A choice:** a percentage over 50% is read down to 50%; the text
does not say whether such a provision is capped or void. § 3.005(b) lets a
certificate contain provisions "not inconsistent with law", which cuts toward
treating an over-50% provision as ineffective (`a2Fallback`), but it does not say
whether such a provision is void or read down. See `CaseLaw`. -/
def a2Specified (c : Corp) (bp held : Nat) : Bool :=
  c.votingShares * min bp 50_00 ≤ held * 100_00

/-- § 21.352(a)(2), with the certificate percentage if any, else the default. -/
def a2 (c : Corp) (held : Nat) : Bool :=
  match c.charterBp with
  | none => a2Default c held
  | some bp => a2Specified c bp held

/-- The other reading of an over-50% percentage: the provision is ineffective,
so "no percentage is specified" and the 10% default governs. -/
def a2Fallback (c : Corp) (held : Nat) : Bool :=
  match c.charterBp with
  | some bp => if bp ≤ 50_00 then a2Specified c bp held else a2Default c held
  | none => a2Default c held

/-- § 21.352(a): may this caller call a special meeting? -/
def mayCall (c : Corp) : Caller → Bool
  | .holders held => a2 c held
  | k => a1 k

/-- § 21.352(b): the record date for who may call is the bylaw date if any, else
"the date the first shareholder signs the notice of that meeting". -/
def b352 (bylawDate : Option Nat) (firstSignature : Nat) : Nat := bylawDate.getD firstSignature

/-- § 21.352(c): "Other than procedural matters, the only business that may be
conducted at a special meeting ... is business that is within the purposes
described in the notice". -/
def c352 (n : Notice) (i : Item) : Bool :=
  i.procedural || match i.purpose with
    | some p => n.purposes.contains p
    | none => false

/-- § 21.353(a): "not later than the 10th day and not earlier than the 60th day
before the date of the meeting". -/
def a353 (m : Meeting) (n : Notice) : Bool := n.day + 10 ≤ m.day && m.day ≤ n.day + 60

/-- § 21.456(c)(1): "not later than the 21st day before the date of the meeting". -/
def c1_21456 (m : Meeting) (n : Notice) : Bool := n.day + 21 ≤ m.day

/-- § 21.906(a): notice of a ratification meeting "shall be given at least 20 days
before the date of the meeting", counted as in `s21357`. -/
def a21906 (m : Meeting) (n : Notice) : Bool := n.day + 20 ≤ m.day

/-- When notice is timely. A reading the text resolves: § 21.353(a) yields only
"as provided by Section 21.456", and § 21.456(c)(1) provides only a
"not later than the 21st day" bound, so for a fundamental business transaction
that bound replaces the 10-day bound and the "not earlier than the 60th day"
bound stands. Gov't Code § 311.026(a) (applied by § 1.051) points the same way:
construe the two "so that effect is given to both". For the same reason a
ratification meeting must also meet § 21.906(a)'s 20-day minimum. -/
def timely (m : Meeting) (n : Notice) : Bool :=
  (if m.fundamental then c1_21456 m n && m.day ≤ n.day + 60 else a353 m n)
    && (!m.ratification || a21906 m n)

/-- § 21.353(b): "The notice of a special meeting must contain a statement
regarding the purpose or purposes of the meeting." -/
def b353 (m : Meeting) (n : Notice) : Bool := !m.special || !n.purposes.isEmpty

/-- § 21.353(c): a remote meeting's notice "must include information on how to
access the list of shareholders entitled to vote". -/
def c353 (m : Meeting) (n : Notice) : Bool := !m.remote || n.listAccessInfo

/-- § 6.051(a)(2): notice must "state the date and time of the meeting and" (A)
"if the meeting is not held solely by using" a communications system, "the
location of the meeting; or" (B) if held "solely or in part" by one, "the form of
communications system to be used for the meeting and the means of accessing the
communications system". **A choice:** a meeting held partly by remote means meets
both conditions, and the notice must state what each asks; the "or" is not read
to let either do (`a2_6051Either`, `hybrid_readings_differ`, `CaseLaw`). -/
def a2_6051 (m : Meeting) (n : Notice) : Bool :=
  n.statesDate && n.statesTime
    && ((m.remote && m.solelyRemote) || n.statesLocation)
    && (!m.remote || (n.statesSystemForm && n.statesSystemAccess))

/-- The other reading for a meeting held partly by remote means: the location
"or" the system and its access will do. -/
def a2_6051Either (m : Meeting) (n : Notice) : Bool :=
  if m.remote && !m.solelyRemote then
    n.statesDate && n.statesTime
      && (n.statesLocation || (n.statesSystemForm && n.statesSystemAccess))
  else a2_6051 m n

/-- § 21.906(a): notice of the "purpose of the meeting", for a ratification
meeting whether or not it is a special one. Its "time" and "place, if any" are
among what `a2_6051` asks. -/
def a21906Purpose (m : Meeting) (n : Notice) : Bool := !m.ratification || !n.purposes.isEmpty

/-- The timing and content rules modelled for a notice: § 21.353, with the
§ 6.051(a)(2) contents it brings in, and § 21.906(a) for a ratification
meeting. -/
def noticeOk (m : Meeting) (n : Notice) : Bool :=
  timely m n && b353 m n && c353 m n && a2_6051 m n && a21906Purpose m n

/-- § 21.357: a record date set by the directors "must be at least 10 days
before the date of the shareholders' meeting". Counted under § 311.014(a) as a
period running from the record date (excluded) to the meeting day (included), so
`r + 10 ≤ m`, the same arithmetic as § 21.353(a)'s "the 10th day ... before". A
"clear days" reading (`r + 11 ≤ m`, ten whole days between) is not taken. -/
def s21357 (r : Nat) (m : Meeting) : Bool := r + 10 ≤ m.day

/-- § 6.101(b): the record date "may not be earlier than the 60th day before the
date the action requiring the determination ... is originally to be taken". -/
def b6101 (r : Nat) (m : Meeting) : Bool := m.day ≤ r + 60

/-- A record date the directors may set for a meeting: § 21.357 and § 6.101(b). -/
def recordDateOk (r : Nat) (m : Meeting) : Bool := s21357 r m && b6101 r m

/-- § 6.101(d)(1): absent a record date otherwise determined, it is "the date on
which ... notice of the meeting is given". -/
def d1_6101 (set : Option Nat) (n : Notice) : Nat := set.getD n.day

/-- § 6.101(c): transfer records closed "for a period of not longer than 60 days". -/
def c6101 (cl : Closure) : Bool := cl.len ≤ 60

/-- § 21.355: records closed for notice "shall remain closed for at least 10 days
immediately preceding the date of the meeting": closed on days `m - 10` to `m - 1`. -/
def s21355 (cl : Closure) (m : Meeting) : Bool := cl.start + 10 ≤ m.day && m.day ≤ cl.start + cl.len

/-- § 6.101(e): the record date "applies to any adjournment of the meeting
unless" the voters were determined by closing the records under (c) "and" that
closing period expires. -/
def e6101 (closedUnderC closureExpired : Bool) : Bool := !(closedUnderC && closureExpired)

/-- The day an adjourned session is held: `adjournedDay`, else the original day. -/
def sessionDay (m : Meeting) : Nat := m.adjournedDay.getD m.day

/-- § 6.101(e): the record date governing an adjourned session — the meeting's
record date `r` when it carries over, `none` when it does not (a new
determination is needed). -/
def adjournedRecordDate (r : Nat) (closedUnderC closureExpired : Bool) : Option Nat :=
  if e6101 closedUnderC closureExpired then some r else none

/-- § 21.655(a): an investment company whose certificate or bylaws so provide
need not hold an annual meeting in a year with no election required under the
Investment Company Act. -/
def a21655 (f : AnnualFacts) : Bool :=
  f.investmentCompany && f.docsExcuseMeeting && f.noElectionRequired

/-- § 21.351(b): "if the annual meeting is not held or written consent instead of
the annual meeting is not executed within any 13-month period". **A choice:**
read as neither occurring, because the consent is "instead of" the meeting, so
either one answers the requirement. Read literally, "(not held) or (not
executed)" would be true whenever either is missing; see
`annual_or_readings_differ` and `CaseLaw`. -/
def noAnnualAction (f : AnnualFacts) : Bool := !f.annualHeld && !f.consentExecuted

/-- The literal reading of the same words, kept only for comparison. -/
def noAnnualActionLiteral (f : AnnualFacts) : Bool := !f.annualHeld || !f.consentExecuted

/-- § 21.351(b): the court "may order a meeting to be held". -/
def b351 (f : AnnualFacts) : Bool :=
  f.priorWrittenRequest && f.courtInPrincipalOfficeCounty && noAnnualAction f
    && !a21655 f

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.BO, "21.351"), (.BO, "21.352"), (.BO, "21.353"), (.BO, "21.357"), (.BO, "6.101"),
   (.BO, "6.102"), (.BO, "6.051"), (.BO, "21.3531"), (.BO, "21.355"), (.BO, "21.456"),
   (.BO, "21.655"), (.BO, "3.005"), (.BO, "1.051"), (.BO, "21.905"), (.BO, "21.906"),
   (.GV, "311.014"), (.GV, "311.026")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Who may call a special meeting -/

/-- Whatever the certificate says, holders of half the voting shares can call a
special meeting, under either reading of an over-50% percentage. The 50% cap
means no certificate can shut out a half. -/
theorem half_always_suffices (c : Corp) (held : Nat) (h : c.votingShares ≤ 2 * held) :
    a2 c held = true ∧ a2Fallback c held = true := by
  have hd : a2Default c held = true := by simp [a2Default]; omega
  have hs : ∀ bp, a2Specified c bp held = true := by
    intro bp
    simp only [a2Specified, decide_eq_true_eq]
    calc c.votingShares * min bp 50_00 ≤ c.votingShares * 50_00 :=
          Nat.mul_le_mul_left _ (Nat.min_le_right _ _)
      _ ≤ held * 100_00 := by omega
  constructor
  · unfold a2; split <;> simp_all
  · unfold a2Fallback; split
    · split <;> simp_all
    · exact hd

/-- More shares never lose the right to call. -/
theorem a2_monotone (c : Corp) (h h' : Nat) (hh : h ≤ h') (ha : a2 c h = true) :
    a2 c h' = true := by
  have step : ∀ x : Nat, x ≤ h * 100_00 → x ≤ h' * 100_00 := fun x hx =>
    Nat.le_trans hx (Nat.mul_le_mul_right _ hh)
  unfold a2 a2Default a2Specified at *
  split <;> simp_all

/-- (a)(2) sets a ceiling, not a floor: a certificate may let holders of 5% call,
where the 10% default would not let them. -/
theorem certificate_may_go_below_default :
    a2 { votingShares := 1000, charterBp := some 5_00 } 50 = true ∧
    a2 { votingShares := 1000 } 50 = false := by decide

/-- **The text does not say what an over-50% percentage does.** With a
certificate saying 60%, holders of 20% cannot call if the percentage is read
down to 50% (`a2`), but can if the provision fails and the 10% default applies
(`a2Fallback`). -/
theorem over_fifty_readings_differ :
    ∃ (c : Corp) (held : Nat), a2 c held = false ∧ a2Fallback c held = true :=
  ⟨{ votingShares := 1000, charterBp := some 60_00 }, 200, by decide⟩

/-- With no percentage over 50%, the two readings agree. -/
theorem readings_agree_within_cap (c : Corp) (held : Nat)
    (h : ∀ bp, c.charterBp = some bp → bp ≤ 50_00) : a2 c held = a2Fallback c held := by
  unfold a2 a2Fallback
  cases hc : c.charterBp with
  | none => rfl
  | some bp => simp [h bp hc]

/-- § 21.352(c): a special meeting whose notice states no purpose (which
§ 21.353(b) forbids) can still take up procedural matters, and nothing else. -/
theorem no_purpose_only_procedure (m : Meeting) (i : Item) (hs : m.special = true) :
    (b353 m {day := 0} = false) ∧ (c352 {day := 0} i = i.procedural) := by
  constructor
  · simp [b353, hs]
  · cases i with
    | mk p q => cases q <;> simp [c352]

/-! ### The notice window -/

/-- Any ordinary meeting (no fundamental business transaction, no ratification)
at least 10 days out has a valid notice day: the window is never empty. -/
theorem notice_window_nonempty (m : Meeting) (hf : m.fundamental = false)
    (hr : m.ratification = false) (h : 10 ≤ m.day) :
    ∃ n : Notice, timely m n = true :=
  ⟨{ day := m.day - 10 }, by simp [timely, hf, hr, a353]; omega⟩

/-- For a fundamental business transaction the window opens 21 days out. -/
theorem fbt_window_nonempty (m : Meeting) (h : 21 ≤ m.day) :
    ∃ n : Notice, timely m n = true :=
  ⟨{ day := m.day - 21 }, by
    cases hf : m.fundamental <;> cases hr : m.ratification <;>
      simp [timely, hf, hr, a353, c1_21456, a21906] <;> omega⟩

/-- The window has 51 days: for a meeting on day 100, notice on days 40 through 90. -/
theorem notice_window_has_51_days :
    ((List.range 101).filter fun d => timely { day := 100 } { day := d }).length = 51 := by
  decide

/-- A fundamental-transaction window lies inside the
ordinary one, and is strictly narrower: notice 15 days before a merger vote is late. -/
theorem fbt_window_inside (m : Meeting) (n : Notice) (h : timely { m with fundamental := true } n = true) :
    a353 m n = true := by
  simp [timely, c1_21456, a353] at *; omega

/-- § 21.906(a): a timely notice of a ratification meeting is at least 20 days
ahead and still not earlier than the 60th day. -/
theorem ratification_window (m : Meeting) (n : Notice) (hr : m.ratification = true)
    (h : timely m n = true) : n.day + 20 ≤ m.day ∧ m.day ≤ n.day + 60 := by
  cases hf : m.fundamental <;> simp [timely, hf, hr, a353, c1_21456, a21906] at h <;> omega

-- Notice 15 days before a ratification vote is late; 20 days is in time; 70 is early.
#guard !timely { day := 100, ratification := true } { day := 85 }
#guard timely { day := 100, ratification := true } { day := 80 }
#guard !timely { day := 100, ratification := true } { day := 30 }

example : timely { day := 100 } { day := 85 } = true ∧
    timely { day := 100, fundamental := true } { day := 85 } = false := by decide

-- The 60-day bound survives § 21.456: notice 70 days before a merger vote is early.
example : timely { day := 100, fundamental := true } { day := 30 } = false := by decide

/-! ### Record dates and how they meet the notice window -/

/-- Computed two ways: the record-date window of § 21.357 and § 6.101(b) is the
same 10-to-60-day window as § 21.353(a) gives for notice. -/
theorem record_window_eq_notice_window (r : Nat) (m : Meeting) :
    recordDateOk r m = a353 m { day := r } := by
  simp [recordDateOk, s21357, b6101, a353]

/-- If no record date is set, § 6.101(d)(1) makes it the notice day, and a
timely notice gives a record date the directors could have set themselves. -/
theorem default_record_date_ok (m : Meeting) (n : Notice) (h : timely m n = true) :
    recordDateOk (d1_6101 none n) m = true := by
  have h' : n.day + 10 ≤ m.day ∧ m.day ≤ n.day + 60 := by
    cases hf : m.fundamental <;> cases hr : m.ratification <;>
      simp [timely, hf, hr, a353, c1_21456, a21906] at h <;> omega
  simp [d1_6101, recordDateOk, s21357, b6101, h'.1, h'.2]

/-- §§ 21.353, 21.357 and 6.101(b) do not in terms order the record date before
notice: notice 30 days out and a record date 15 days out each meet their windows.
Then the shareholders "entitled to notice" are fixed after notice went out.
§ 6.101(b)'s "in advance" is ambiguous (in advance of the record date, or of the
meeting); it is not read here as "before notice", and the day the record date is
set is not modelled. -/
theorem record_date_may_follow_notice :
    ∃ (m : Meeting) (n : Notice) (r : Nat),
      noticeOk m n = true ∧ recordDateOk r m = true ∧ n.day < r :=
  ⟨{ day := 100 }, { day := 70, statesDate := true, statesTime := true, statesLocation := true },
    85, by decide⟩

/-- A closing of the transfer records that meets both § 6.101(c) and § 21.355
begins inside the same 10-to-60-day window. -/
theorem closure_starts_in_window (cl : Closure) (m : Meeting)
    (h₁ : c6101 cl = true) (h₂ : s21355 cl m = true) : a353 m { day := cl.start } = true := by
  simp [c6101, s21355, a353] at *; omega

/-- § 6.101(e) with "originally" in (b): a record date valid against the
original meeting day still governs an adjourned session more than 60 days later,
unless a (c) closing has expired, though § 6.101(b) measured against the
adjourned day would forbid it. -/
theorem adjournment_outlasts_sixty_days (r d : Nat) (m : Meeting) (closedUnderC : Bool)
    (hok : recordDateOk r m = true) (hadj : m.adjournedDay = some d) (hlate : m.day + 60 < d) :
    adjournedRecordDate r closedUnderC false = some r ∧
      b6101 r { m with day := sessionDay m } = false := by
  simp only [recordDateOk, s21357, b6101, Bool.and_eq_true, decide_eq_true_eq] at hok
  refine ⟨by cases closedUnderC <;> rfl, ?_⟩
  simp [b6101, sessionDay, hadj]
  omega

/-- § 6.101(e): only an expired closing under (c) stops the carry-over. -/
example : e6101 true false = true ∧ e6101 true true = false := by decide

/-! ### Worked cases -/

-- A wholly remote special meeting on day 100, noticed on day 60 with a purpose,
-- list access, the date and time, and the system and how to get in.
example : noticeOk { day := 100, special := true, remote := true, solelyRemote := true }
    { day := 60, purposes := [1], listAccessInfo := true, statesDate := true, statesTime := true,
      statesSystemForm := true, statesSystemAccess := true } = true := by decide
-- The same notice without list-access information fails § 21.353(c).
example : noticeOk { day := 100, special := true, remote := true, solelyRemote := true }
    { day := 60, purposes := [1], statesDate := true, statesTime := true,
      statesSystemForm := true, statesSystemAccess := true } = false := by decide
-- § 6.051(a)(2): a timely notice that states no date, time or place is deficient.
#guard !noticeOk { day := 100 } { day := 60 }
#guard noticeOk { day := 100 }
  { day := 60, statesDate := true, statesTime := true, statesLocation := true }
-- § 21.906(a): a ratification notice states the purpose, though the meeting is not special.
#guard !noticeOk { day := 100, ratification := true }
  { day := 60, statesDate := true, statesTime := true, statesLocation := true }

/-- A meeting held partly by remote means, noticed with its location and no means
of access: deficient on the reading taken, enough if the "or" lets either do. -/
theorem hybrid_readings_differ :
    ∃ (m : Meeting) (n : Notice), a2_6051 m n = false ∧ a2_6051Either m n = true :=
  ⟨{ day := 100, remote := true },
    { day := 60, statesDate := true, statesTime := true, statesLocation := true }, by decide⟩
-- Notice on the 10th day before is timely; on the 9th, late; on the 61st, early.
example : timely { day := 100 } { day := 90 } = true ∧ timely { day := 100 } { day := 91 } = false
    ∧ timely { day := 100 } { day := 39 } = false := by decide
-- An unauthorized officer may not call; the president may.
example : mayCall { votingShares := 100 } (.other false) = false ∧
    mayCall { votingShares := 100 } .president = true := by decide
-- § 21.352(b): with no bylaw date, the call's record date is the first signature.
example : b352 none 17 = 17 ∧ b352 (some 5) 17 = 5 := by decide
-- § 21.351(b): an excused investment company cannot be ordered to meet; without
-- the no-election fact, § 21.655(a) does not excuse it.
example :
    let f : AnnualFacts :=
      { priorWrittenRequest := true, courtInPrincipalOfficeCounty := true, annualHeld := false }
    let ic := { f with investmentCompany := true, docsExcuseMeeting := true }
    b351 f = true ∧ b351 { ic with noElectionRequired := true } = false ∧ b351 ic = true := by
  decide

/-- § 21.351(b) "not held or ... not executed": with the meeting held but no
consent executed, the literal "or" lets the court order a meeting, the reading
taken (`noAnnualAction`) does not. -/
theorem annual_or_readings_differ :
    ∃ f : AnnualFacts, noAnnualAction f = false ∧ noAnnualActionLiteral f = true :=
  ⟨{ annualHeld := true, consentExecuted := false }, by decide⟩

/-! ### Questions for case law -/

namespace CaseLaw

/-- `a2`, `mayCall`, `half_always_suffices` and `over_fifty_readings_differ` depend on this. -/
def overFiftyPercent : OpenQuestion where
  sections := [(.BO, "21.352"), (.BO, "3.005")]
  question := "If a certificate of formation specifies more than 50 percent of the shares \
    for a shareholder call under § 21.352(a)(2), is the percentage capped at 50 percent, \
    or is the provision ineffective so that the 10 percent default applies? § 3.005(b) \
    allows only provisions 'not inconsistent with law' but does not say whether an \
    inconsistent provision is void or read down."
  assumed := "Capped at 50 percent (`a2Specified`, `a2`), not the default (`a2Fallback`)."

theorem overFiftyPercent_settled : Settled overFiftyPercent := sorry

/-- `noAnnualAction`, `b351` and `annual_or_readings_differ` depend on this. -/
def annualNotHeldOr : OpenQuestion where
  sections := [(.BO, "21.351")]
  question := "Under § 21.351(b), may a court order a meeting when the annual meeting \
    was held within the 13-month period but no written consent was executed (the words \
    'is not held or written consent ... is not executed'), or only when neither occurred?"
  assumed := "Only when neither occurred, since the consent is 'instead of' the meeting \
    (`noAnnualAction`), not the literal 'or' (`noAnnualActionLiteral`)."

theorem annualNotHeldOr_settled : Settled annualNotHeldOr := sorry

/-- `a2_6051`, `noticeOk` and `hybrid_readings_differ` depend on this. -/
def hybridNoticeContents : OpenQuestion where
  sections := [(.BO, "6.051"), (.BO, "21.353")]
  question := "For a meeting held partly by remote communication, must the notice under \
    § 6.051(a)(2) state both the location (A) and the form of the communications system and \
    means of access (B), or, the two being joined by 'or', is either enough?"
  assumed := "Both, since the meeting meets the condition of each (`a2_6051`), not either \
    (`a2_6051Either`)."

theorem hybridNoticeContents_settled : Settled hybridNoticeContents := sorry

end CaseLaw

end TxLaw.Rules.BO.ShareholderMeetingNotice
