import TxLaw.Rules.Core

/-!
# Government Code §§ 552.221, 552.301, 552.308: Public Information Act deadlines

The clocks that run once a governmental body has a request for public
information. Written from the official text as downloaded (current through the
89th Legislature, 2025), in three passes:

1. **Types** – a body's business-day calendar, and the facts the sections
   ask about a request's arrival, a mailing and a requestor's follow-up.
2. **The text, clause by clause** – business-day counting (§ 552.0031), then
   § 552.221(d)–(g), § 552.301(a-1)–(g) ((c) is repealed) and § 552.308(a)–(b),
   each subdivision under its own name inside `S221`, `S301`, `S308`.
3. **Statements and proofs** – what follows from the text as written.

What the text leaves open is stated rather than settled quietly. § 552.301(a-1)
and § 552.308 are each confined to "this subchapter" (G), while § 552.221(f)
and (g) sit in Subchapter E: those run from actual receipt
(`subchapter_E_has_no_deemed_receipt`), and whether their notice is given when
sent or when it arrives is not said (`notice_readings_differ`). § 552.301(f)
forbids what (g) allows (`f_and_g_both_speak`), resolved here by § 311.026.
§ 552.225(a) is a second, shorter withdrawal clock beside § 552.221(e)
(`inspection_has_two_withdrawal_clocks`). The 60-day periods of § 552.221(e)
are extended off weekends and legal holidays by § 311.014(b), which applies to
this code by § 311.002 (`sixtieth_day_moves_off_a_weekend`). § 552.221(f) and
(g), added by H.B. 4219 (2025), reach only requests received on or after
1 September 2025 (`S221.hb4219Applies`).

Not modelled: "promptly" in § 552.221(a) and "within a reasonable time" in
(c), (d) and § 552.301(b), (d), (e), so every test here is the outer limit only;
when the duty to ask arises (§ 552.301(a)) and what the notices and submissions
must contain; § 552.302 (the presumption after a missed deadline); when
§ 552.3031 requires electronic filing (an input here); § 552.2325, § 552.263(e)
and § 552.371, which move the date of receipt or the deadlines;
§ 552.328(c)(3); Code of Criminal Procedure arts. 2B.0113–2B.0114; when
§ 552.221(d)'s certification is due; which days are holidays (an input). This
is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.PublicInformationDeadlines

/-! ## 1. Types -/

/-- Which days are business days **of one governmental body**. § 552.0031(a)
takes out Saturdays, Sundays and the holidays of § 662.003(a)–(b); (c)–(f) take
out more, body by body (an optional holiday its officer observes, up to 10
designated nonbusiness days a year, and so on). So the calendar is an input. A
type of its own, so that it is never taken for a list of `Holidays`. -/
structure Calendar where
  isBusinessDay : Day → Bool

instance : CoeFun Calendar (fun _ => Day → Bool) := ⟨Calendar.isBusinessDay⟩

/-- § 552.0031(a)(1) alone: every day but Saturday and Sunday. -/
def weekdays : Calendar := ⟨isBusinessDay noHolidays⟩

/-- `base` with one more day closed, e.g. a day designated under § 552.0031(f). -/
def closing (base : Calendar) (closed : Day) : Calendar :=
  ⟨fun d => base d && d != closed⟩

/-- How a written request reached the governmental body. § 552.301(a-1) -/
structure Arrival where
  /-- "the actual date on which the governmental body received the request" (a-1);
  Monday, 6 July 2026 unless given. -/
  actual : Day := date 2026 7 6
  /-- Whether the body can "adequately establish" that date (a-1); cf. the
  "signed statement ... or evidence sufficient to establish that date" of (e)(1)(C). -/
  provable : Bool := true
  /-- "receives a written request by United States mail" (a-1) -/
  byUSMail : Bool := false
  /-- "the date of the postmark" (a-1) -/
  postmark : Option Day := none
  /-- "on a properly addressed request" (a-1) -/
  properlyAddressed : Bool := false
  deriving DecidableEq, Repr

/-- What the requestor did after the body answered. § 552.221(e) -/
structure FollowUp where
  /-- "the date the information is made available" (e) -/
  madeAvailable : Option Day := none
  /-- The day the requestor did "inspect or duplicate the public information in
  the offices of the governmental body"; `none` if never. (e) -/
  inspected : Option Day := none
  /-- "the date the requestor is informed of the charges" (e) -/
  informedOfCharges : Option Day := none
  /-- The day the requestor paid the postage and other charges; `none` if never. (e) -/
  paid : Option Day := none
  deriving DecidableEq, Repr

/-- A written notice to the requestor under § 552.221(f) or (g). -/
structure Notice where
  /-- The day it was sent. -/
  sent : Day
  /-- The day it reached the requestor. -/
  arrived : Day
  deriving DecidableEq, Repr

/-- What has been decided about "the precise information at issue". § 552.301(f), (g) -/
structure Prior where
  /-- The body "has previously requested and received a determination from the
  attorney general", (f)(1); "a prior decision made by the attorney general
  under this subchapter", (g). -/
  agDecision : Bool := false
  /-- (f)(1): that determination concerns "the precise information at issue in
  a pending request" -/
  pendingRequest : Bool := false
  /-- (f)(2): "the attorney general or a court determined that the information
  is public information under this chapter that is not excepted" -/
  determinedPublic : Bool := false
  /-- (g)(1): a suit challenging the prior decision "was timely filed" -/
  suitTimelyFiled : Bool := false
  /-- (g)(2): the attorney general determines the requestor "has voluntarily
  withdrawn the request for the information in writing or has abandoned the request" -/
  requestorWithdrewOrAbandoned : Bool := false
  /-- (g)(3): "the parties agree to dismiss the lawsuit" -/
  partiesAgreeToDismiss : Bool := false
  deriving DecidableEq, Repr

/-- How one document that Subchapter G requires "within a specified period"
was sent. § 552.308 -/
structure Sending where
  /-- The day the document reached the person it had to be given to (for the
  attorney general, including by electronic filing, § 552.309(a)); `none` if never. -/
  delivered : Option Day := none
  /-- (a): "sent ... by first class United States mail or common or contract carrier" -/
  mailOrCarrier : Bool := false
  /-- (a): "properly addressed" -/
  properlyAddressed : Bool := false
  /-- (a): "with postage or handling charges prepaid" -/
  prepaid : Bool := false
  /-- (a)(1): the time shown by "a post office cancellation mark or a receipt
  mark of a common or contract carrier" -/
  mark : Option Day := none
  /-- (a)(2): the day of deposit of which the sender "furnishes satisfactory proof" -/
  provenDeposit : Option Day := none
  /-- (b): from "an agency of this state" to the attorney general, "by interagency mail" -/
  interagencyMail : Bool := false
  /-- (b)(2): the day of deposit that the agency's evidence is "sufficient to establish" -/
  interagencyDeposit : Option Day := none
  /-- (a), (b), "Except as provided by Section 552.3031": that section requires
  this document to go through the attorney general's electronic filing system. -/
  mustEfile : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

Business-day counting first (§ 552.0031); then `S221.d` is § 552.221(d),
`S301.e_1` is § 552.301(e-1), and so on. -/

/-- How many of the `span` days after `r` are business days. -/
def bizBetween (biz : Calendar) (r : Day) : (span : Nat) → Nat
  | 0 => 0
  | k + 1 => bizBetween biz r k + (if biz (r.plus (k + 1)) then 1 else 0)

/-- "not later than the `n`th business day after the date" `r`: fewer than `n`
business days lie strictly between `r` and the day `x` of the act. -/
def notLaterThan (biz : Calendar) (r : Day) (n : Nat) (x : Day) : Bool :=
  decide (bizBetween biz r (daysBetween r x - 1) < n)

/-- The next business day after `d`, looking at the `within` days after it. -/
def nextBiz (biz : Calendar) (d : Day) : (within : Nat) → Option Day
  | 0 => none
  | w + 1 => if biz (d.plus 1) then some (d.plus 1) else nextBiz biz (d.plus 1) w

/-- "the `n`th business day after the date" `r`, as a day. **A choice:** each
step looks 60 days ahead for the next business day, so that the search stops;
`none` means it found none. `nthAfter_agrees` ties this to `notLaterThan`. -/
def nthAfter (biz : Calendar) (r : Day) : (n : Nat) → Option Day
  | 0 => some r
  | n + 1 => (nextBiz biz r 60).bind fun e => nthAfter biz e n

/-- Did the thing happen, and on a day inside the period `P`? -/
def within (P : Day → Bool) : Option Day → Bool
  | some x => P x
  | none => false

namespace S221

/-- (d): the officer "cannot produce public information ... within 10 business
days after the date the information is requested under Subsection (a)", and so
must certify that in writing and set a date and hour. `earliest` is the first
day production is possible. `requested` is the day the request reaches the
officer, since (a) speaks of "application by any person to the officer"; not
the day it was written or sent. So held in Olibas v. Gomez, 242 S.W.3d 527
(Tex. App.—El Paso 2007) (`CaseLaw.dateRequested_ruling`). **A choice:** "within 10 business
days after" is read as "not later than the 10th business day after", the words
of (f) and (g). -/
def d (biz : Calendar) (requested earliest : Day) : Bool := !notLaterThan biz requested 10 earliest

/-- The last day of "the 60th day after the date" `s`: the 60th day after it
(§ 311.014(a), first day excluded, last included), extended by § 311.014(b): "If
the last day of any period is a Saturday, Sunday, or legal holiday, the period is
extended to include the next day that is not". Chapter 311 applies to this code
(§ 311.002). Which days are legal holidays (`hol`) is an input: § 311.014 does
not define the term; § 662.021 lists the national holidays of § 662.003(a) and the
state holidays of § 662.003(b)(1)–(6). It is not the body's business-day calendar.
**A choice:** the search for an open day looks at most 30 days ahead. -/
def last60 (hol : Holidays) (s : Day) : Day :=
  (s.plus 60).rollPast (fun d => isWeekend d || hol d) 30

/-- Was `done` left undone through the last day of the 60-day period from
`start`? Calendar days, judged once that day has passed. -/
def missed60 (hol : Holidays) : (start done : Option Day) → Bool
  | none, _ => false
  | some _, none => true
  | some s, some x => decide (last60 hol s < x)

/-- (e), first limb: "fails to inspect or duplicate the public information in
the offices of the governmental body on or before the 60th day after the date
the information is made available" -/
def eInspect (hol : Holidays) (u : FollowUp) : Bool := missed60 hol u.madeAvailable u.inspected

/-- (e), second limb: "fails to pay the postage and any other applicable
charges ... on or before the 60th day after the date the requestor is informed" -/
def ePay (hol : Holidays) (u : FollowUp) : Bool := missed60 hol u.informedOfCharges u.paid

/-- (e): "A request is considered to have been withdrawn if" either failure occurs. -/
def e (hol : Holidays) (u : FollowUp) : Bool := eInspect hol u || ePay hol u

/-- H.B. 4219 (89th Leg., R.S., ch. 452), which added (f) and (g). SECTION 5:
"The changes in law made by this Act apply only to a request for information
that is received by a governmental body or an officer for public information on
or after the effective date of this Act." SECTION 6: September 1, 2025. -/
def hb4219Applies (received : Day) : Bool := decide (date 2025 9 1 ≤ received)

/-- (f): no responsive information: "notify the requestor in writing not later
than the 10th business day after the date the request is received". The day
`notified` is left uninterpreted: the text does not say whether notice is given
when sent or when it arrives (`fSent`, `fArrived`). `true` for a request
received before 1 September 2025, which has no (f) deadline to miss
(`hb4219Applies`). -/
def f (biz : Calendar) (received notified : Day) : Bool :=
  !hb4219Applies received || notLaterThan biz received 10 notified

/-- (g): withholding under a previous determination: notify the requestor "not
later than the 10th business day after the date the request is received".
`notified` is uninterpreted as in `f`, with the same two readings, and as in `f`
a request received before 1 September 2025 has no (g) deadline. -/
def g (biz : Calendar) (received notified : Day) : Bool :=
  !hb4219Applies received || notLaterThan biz received 10 notified

/-- (f), reading "notify" as sending the notice. -/
def fSent (biz : Calendar) (received : Day) (n : Notice) : Bool := f biz received n.sent

/-- (f), reading "notify" as the notice reaching the requestor. -/
def fArrived (biz : Calendar) (received : Day) (n : Notice) : Bool := f biz received n.arrived

/-- "the date the request is received" for (f) and (g): the actual date.
Subchapter E has no deemed-receipt rule; proving the date is a matter of evidence. -/
def received (m : Arrival) : Day := m.actual

end S221

/-- § 552.225(a), read for comparison with § 552.221(e): a requestor who "does
not complete the examination ... within 10 business days after the date the
custodian of the information makes the information available and does not file
a request for additional time ... is considered to have withdrawn the request." -/
def s225a (biz : Calendar) (madeAvailable : Day) (completed : Option Day)
    (askedMoreTime : Bool := false) : Bool :=
  !askedMoreTime && !within (notLaterThan biz madeAvailable 10) completed

namespace S301

/-- (a-1): by mail, actual date not adequately established: "considered to have
been received ... on the third business day after the date of the postmark on
a properly addressed request". `none` where (a-1) does not apply. -/
def a1 (biz : Calendar) (m : Arrival) : Option Day :=
  if !m.provable && m.byUSMail && m.properlyAddressed
  then m.postmark.bind (nthAfter biz · 3) else none

/-- The date of receipt "for the purposes of this subchapter": the deemed date
where (a-1) supplies one, otherwise the actual date, which the body must prove
under (e)(1)(C). -/
def received (biz : Calendar) (m : Arrival) : Day := (a1 biz m).getD m.actual

/-- (b): ask for the decision and state the exceptions "not later than the
10th business day after the date of receiving the written request" -/
def b (biz : Calendar) (received asked : Day) : Bool := notLaterThan biz received 10 asked

/-- (d): the statement and copy to the requestor, "not later than the 10th
business day after the date of receiving the requestor's written request" -/
def d (biz : Calendar) (received provided : Day) : Bool := notLaterThan biz received 10 provided

/-- (e): comments, the request, its date and the labelled information or samples,
to the attorney general "not later than the 15th business day after the date of
receiving the written request" -/
def e (biz : Calendar) (received submitted : Day) : Bool := notLaterThan biz received 15 submitted

/-- (e-1): "shall send a copy of those comments to the person who requested
the information ... not later than the 15th business day" -/
def e_1 (biz : Calendar) (received sent : Day) : Bool := notLaterThan biz received 15 sent

/-- (f): "must release the requested information and is prohibited from asking
for a decision" if (1) and (2). -/
def f (w : Prior) : Bool := w.agDecision && w.pendingRequest && w.determinedPublic

/-- (g): "may ask for another decision ... concerning the precise information
that was at issue in a prior decision" if (1), (2) and (3). -/
def g (w : Prior) : Bool :=
  w.agDecision && w.suitTimelyFiled && w.requestorWithdrewOrAbandoned && w.partiesAgreeToDismiss

/-- May the body ask at all? **A choice:** where (f) and (g) both apply, (g)
governs, as the more specific provision (§ 311.026(b)); it can equally be read
as a carve-out from (f), which gives effect to both (§ 311.026(a))
(`CaseLaw.fVersusG_statute`). **A choice:** the same result where (f)(2) is met
because a **court** judgment has held the information public:
`Prior.determinedPublic` does not say who determined it, so `mayAsk` is `true`
there too when `g` holds. (g) speaks of a prior decision of the attorney general
and says nothing about such a judgment (`CaseLaw.fVersusGCourtJudgment`). See
`f_and_g_both_speak`. -/
def mayAsk (w : Prior) : Bool := !f w || g w

end S301

namespace S308

/-- (a)(1): the mark indicates "a time within that period" -/
def a1 (P : Day → Bool) (s : Sending) : Bool := within P s.mark

/-- (a)(2): "satisfactory proof that it was deposited ... within that period" -/
def a2 (P : Day → Bool) (s : Sending) : Bool := within P s.provenDeposit

/-- (a): "the requirement is met in a timely fashion if the document is sent
... properly addressed with postage or handling charges prepaid and" (1) or
(2). **A choice:** "Except as provided by Section 552.3031" is read as: no mail
rule for a document that section requires to be filed electronically. -/
def a (P : Day → Bool) (s : Sending) : Bool :=
  !s.mustEfile && s.mailOrCarrier && s.properlyAddressed && s.prepaid && (a1 P s || a2 P s)

/-- (b): a state agency, to the attorney general, by interagency mail, with
evidence that the writing "was deposited in the interagency mail within that period". -/
def b (P : Day → Bool) (s : Sending) : Bool :=
  !s.mustEfile && s.interagencyMail && within P s.interagencyDeposit

/-- Was a Subchapter G requirement to give a document within the period `P`
met? It arrived within the period, or (a) or (b) treats it as timely. -/
def timely (P : Day → Bool) (s : Sending) : Bool := within P s.delivered || a P s || b P s

end S308

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. §§ 552.221, 552.301, 552.308 and one clause of
§ 552.225 are formalized; the rest were read for context. -/
def cites : List (Code × String) :=
  [(.GV, "552.221"), (.GV, "552.301"), (.GV, "552.308"), (.GV, "552.0031"), (.GV, "552.3031"),
   (.GV, "552.309"), (.GV, "552.302"), (.GV, "552.303"), (.GV, "552.225"), (.GV, "552.222"),
   (.GV, "552.2211"), (.GV, "552.2325"), (.GV, "552.234"), (.GV, "552.2615"), (.GV, "552.263"),
   (.GV, "552.306"), (.GV, "552.324"), (.GV, "552.328"), (.GV, "552.371"), (.GV, "311.002"),
   (.GV, "311.014"), (.GV, "311.026"), (.GV, "662.003"), (.GV, "662.011"), (.GV, "662.021"), (.CR, "2B.0113"), (.CR, "2B.0114")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Counting -/

/-- Days from their numbers. -/
theorem plus_eq {r e : Day} {k : Nat} (h : r.n + k = e.n) : r.plus k = e :=
  congrArg LawCore.Day.mk h

theorem bizBetween_add (biz : Calendar) (r : Day) (j k : Nat) :
    bizBetween biz r (j + k) = bizBetween biz r j + bizBetween biz (r.plus j) k := by
  induction k with
  | zero => simp [bizBetween]
  | succ k ih =>
    have he : (r.plus j).plus (k + 1) = r.plus (j + k + 1) :=
      plus_eq (by simp only [Day.plus]; omega)
    show bizBetween biz r (j + k + 1) = _
    simp only [bizBetween]; rw [ih, he]; simp only [Nat.add_assoc]

theorem bizBetween_mono (biz : Calendar) (r : Day) {j k : Nat} (h : j ≤ k) :
    bizBetween biz r j ≤ bizBetween biz r k := by
  have := bizBetween_add biz r j (k - j)
  rw [Nat.add_sub_cancel' h] at this
  omega

theorem nextBiz_spec (biz : Calendar) (w : Nat) : ∀ (d e : Day), nextBiz biz d w = some e →
    d < e ∧ biz e = true ∧ bizBetween biz d (daysBetween d e - 1) = 0 := by
  induction w with
  | zero => intro d e h; simp [nextBiz] at h
  | succ w ih =>
    intro d e h
    simp only [nextBiz] at h
    split at h
    · next hb =>
      injection h with h; subst h
      have : daysBetween d (d.plus 1) - 1 = 0 := by simp only [daysBetween, Day.plus]; omega
      exact ⟨Nat.lt_succ_self _, hb, by rw [this]; rfl⟩
    · next hb =>
      have ⟨h₁, h₂, h₃⟩ := ih (d.plus 1) e h
      have hlt : d.n + 1 < e.n := h₁
      have hs : daysBetween d e - 1 = 1 + (daysBetween (d.plus 1) e - 1) := by
        simp only [daysBetween, Day.plus]; omega
      refine ⟨Nat.lt_of_succ_lt hlt, h₂, ?_⟩
      rw [hs, bizBetween_add, h₃]; simp [bizBetween, hb]

/-- What `nthAfter` returns: a business day after `r`, with exactly `n`
business days between `r` and it. -/
theorem nthAfter_spec (biz : Calendar) (n : Nat) : ∀ (r D : Day),
    nthAfter biz r (n + 1) = some D →
    r < D ∧ biz D = true ∧ bizBetween biz r (daysBetween r D - 1) = n := by
  induction n with
  | zero =>
    intro r D h
    cases hn : nextBiz biz r 60 with
    | none => simp [nthAfter, hn] at h
    | some e => simp [nthAfter, hn] at h; subst h; exact nextBiz_spec biz 60 r e hn
  | succ n ih =>
    intro r D h
    cases hn : nextBiz biz r 60 with
    | none => simp [nthAfter, hn] at h
    | some e =>
      rw [nthAfter, hn] at h
      have ⟨h₁, h₂, h₃⟩ := ih e D h
      have ⟨g₁, g₂, g₃⟩ := nextBiz_spec biz 60 r e hn
      have hre : r.n < e.n := g₁
      have heD : e.n < D.n := h₁
      have hs : daysBetween r D - 1 = (daysBetween r e - 1 + 1) + (daysBetween e D - 1) := by
        simp only [daysBetween]; omega
      have he : r.plus (daysBetween r e - 1 + 1) = e :=
        plus_eq (by simp only [daysBetween]; omega)
      refine ⟨Nat.lt_trans g₁ h₁, h₂, ?_⟩
      rw [hs, bizBetween_add, he, h₃]
      simp only [bizBetween]; rw [g₃, he, g₂]; simp; omega

/-- **The two ways of counting agree.** If the `n`th business day after `r`
is `D`, an act is "not later than the `n`th business day" exactly when it is
on or before `D`. -/
theorem nthAfter_agrees (biz : Calendar) (r D x : Day) (n : Nat)
    (h : nthAfter biz r (n + 1) = some D) : notLaterThan biz r (n + 1) x = true ↔ x ≤ D := by
  have ⟨h₁, h₂, h₃⟩ := nthAfter_spec biz n r D h
  have hlt : r.n < D.n := h₁
  have hD : bizBetween biz r (daysBetween r D - 1 + 1) = n + 1 := by
    have he : r.plus (daysBetween r D - 1 + 1) = D :=
      plus_eq (by simp only [daysBetween]; omega)
    simp only [bizBetween]; rw [he, h₂, h₃]; simp
  simp only [notLaterThan, decide_eq_true_eq]
  constructor
  · intro hx
    cases Nat.lt_or_ge D.n x.n with
    | inr hge => exact hge
    | inl hlt =>
      have := bizBetween_mono biz r (show daysBetween r D - 1 + 1 ≤ daysBetween r x - 1 by
        simp only [daysBetween]; omega)
      omega
  · intro hx
    have hxD : x.n ≤ D.n := hx
    have := bizBetween_mono biz r (show daysBetween r x - 1 ≤ daysBetween r D - 1 by
      simp only [daysBetween]; omega)
    omega

/-- Counting `m` business days and then `n` more is counting `m + n`. -/
theorem nthAfter_add (biz : Calendar) (m n : Nat) : ∀ r : Day,
    nthAfter biz r (m + n) = (nthAfter biz r m).bind (nthAfter biz · n) := by
  induction m with
  | zero => intro r; simp [nthAfter]
  | succ m ih =>
    intro r
    have : m + 1 + n = m + n + 1 := by omega
    rw [this]; simp only [nthAfter]
    cases nextBiz biz r 60 <;> simp [ih]

/-- **Business days belong to the body.** A request received on the same
Monday, 6 July 2026, is due on 20 July at a body open every weekday and on
21 July at one that has designated 15 July a nonbusiness day under § 552.0031(f). -/
theorem business_days_belong_to_the_body :
    nthAfter weekdays (date 2026 7 6) 10 = some (date 2026 7 20) ∧
    nthAfter (closing weekdays (date 2026 7 15)) (date 2026 7 6) 10 = some (date 2026 7 21) := by
  decide

/-! ### The 10th and the 15th business day -/

/-- The 15th-day limit of § 552.301(e) and (e-1) is the fifth business day
after the 10th-day limit of (b) and (d), and so always a later day. -/
theorem fifteenth_is_five_business_days_after_tenth (biz : Calendar) (r x y : Day)
    (h10 : nthAfter biz r 10 = some x) (h15 : nthAfter biz r 15 = some y) :
    nthAfter biz x 5 = some y ∧ x < y := by
  have h : nthAfter biz r 15 = (nthAfter biz r 10).bind (nthAfter biz · 5) :=
    nthAfter_add biz 10 5 r
  rw [h10, h15] at h
  have h5 : nthAfter biz x 5 = some y := h.symm
  exact ⟨h5, (nthAfter_spec biz 4 x y h5).1⟩

/-- Corollary: **whatever meets the 10th-day limit meets the 15th-day limit**, on any
calendar: an act timely under § 552.301(b) or (d) is timely under (e) and (e-1),
so the 15th-day deadline never comes before the 10th. -/
theorem tenth_day_act_meets_fifteenth (biz : Calendar) (r x : Day)
    (h : S301.b biz r x = true) : S301.e biz r x = true ∧ S301.e_1 biz r x = true := by
  simp only [S301.b, S301.e, S301.e_1, notLaterThan, decide_eq_true_eq] at *
  omega

/-! ### § 552.301(a-1): deemed receipt -/

/-- **Deemed receipt shifts every Subchapter G deadline by the same three
business days.** For a properly addressed mailed request whose date of receipt
cannot be established, the (b) and (d) limit is the 13th business day after
the postmark and the (e) and (e-1) limit is the 18th. -/
theorem deemed_receipt_is_the_13th_and_18th (biz : Calendar) (m : Arrival) (p q : Day)
    (h₁ : m.provable = false) (h₂ : m.byUSMail = true) (h₃ : m.properlyAddressed = true)
    (h₄ : m.postmark = some p) (h₅ : nthAfter biz p 3 = some q) :
    nthAfter biz (S301.received biz m) 10 = nthAfter biz p 13 ∧
    nthAfter biz (S301.received biz m) 15 = nthAfter biz p 18 := by
  have e : S301.received biz m = q := by
    simp [S301.received, S301.a1, h₁, h₂, h₃, h₄, h₅]
  rw [e, nthAfter_add biz 3 10 p, nthAfter_add biz 3 15 p, h₅]
  exact ⟨rfl, rfl⟩

/-- **Subchapter E has no deemed-receipt rule; (f) and (g) run from actual
receipt.** A properly addressed letter postmarked Monday, 6 July 2026 actually
arrives Tuesday, 14 July, a date the body cannot prove. For Subchapter G it is
received on 9 July (a-1), so the request for a decision is due by 23 July; a
§ 552.221(f) or (g) notice runs from 14 July and is due by 28 July. A body that
can prove 14 July counts from 14 July under both. -/
theorem subchapter_E_has_no_deemed_receipt :
    let m : Arrival := { actual := date 2026 7 14, provable := false, byUSMail := true,
                         postmark := some (date 2026 7 6), properlyAddressed := true }
    S301.received weekdays m = date 2026 7 9 ∧ S221.received m = date 2026 7 14 ∧
    nthAfter weekdays (S301.received weekdays m) 10 = some (date 2026 7 23) ∧
    nthAfter weekdays (S221.received m) 10 = some (date 2026 7 28) ∧
    S301.received weekdays { m with provable := true } = date 2026 7 14 := by decide

/-! ### § 552.308: mail -/

/-- **A postmark within the period is timely, whenever the document arrives.**
Mailed first class or by carrier, properly addressed, prepaid, not required to
be filed electronically, and marked on or before the last day. -/
theorem postmark_within_the_period_is_timely (biz : Calendar) (r D x : Day) (n : Nat)
    (s : Sending) (hD : nthAfter biz r (n + 1) = some D) (hx : x ≤ D)
    (h₁ : s.mailOrCarrier = true) (h₂ : s.properlyAddressed = true) (h₃ : s.prepaid = true)
    (h₄ : s.mustEfile = false) (h₅ : s.mark = some x) :
    S308.timely (notLaterThan biz r (n + 1)) s = true := by
  have : notLaterThan biz r (n + 1) x = true := (nthAfter_agrees biz r D x n hD).mpr hx
  simp [S308.timely, S308.a, S308.a1, within, h₁, h₂, h₃, h₄, h₅, this]

/-! ### § 552.221(d)–(g) and § 552.301(f), (g) -/

/-- Under (f) the arrival reading is the stricter one: a notice that arrives in
time was sent in time. -/
theorem arrival_reading_is_stricter (biz : Calendar) (r : Day) (n : Notice)
    (hn : n.sent ≤ n.arrived) (h : S221.fArrived biz r n = true) : S221.fSent biz r n = true := by
  simp only [S221.fArrived, S221.fSent, S221.f, Bool.or_eq_true, notLaterThan,
    decide_eq_true_eq] at *
  refine h.imp_right fun h => ?_
  have hn' : n.sent.n ≤ n.arrived.n := hn
  have := bizBetween_mono biz r (show daysBetween r n.sent - 1 ≤ daysBetween r n.arrived - 1 by
    simp only [daysBetween]; omega)
  omega

/-- **(f) and (g) do not say whether notice is given when sent or when it
arrives, and § 552.308 does not reach them.** A letter mailed on the 10th
business day (20 July 2026, postmarked) that arrives on 22 July is a timely
§ 552.301(d) statement by § 552.308(a)(1), which covers only what "this
subchapter" (G) requires. The same letter as a § 552.221(f) notice is timely if
"notify" means send and late if it means reach. -/
theorem notice_readings_differ :
    S308.timely (S301.d weekdays (date 2026 7 6))
      { delivered := some (date 2026 7 22), mailOrCarrier := true, properlyAddressed := true,
        prepaid := true, mark := some (date 2026 7 20) } = true ∧
    S221.fSent weekdays (date 2026 7 6) ⟨date 2026 7 20, date 2026 7 22⟩ = true ∧
    S221.fArrived weekdays (date 2026 7 6) ⟨date 2026 7 20, date 2026 7 22⟩ = false := by decide

/-- **Nothing done on or before the 60th day is a withdrawal**, whatever the holidays. -/
theorem acting_by_the_60th_day_is_never_withdrawal (hol : Holidays) (s x : Day)
    (h : x ≤ s.plus 60) : S221.missed60 hol (some s) (some x) = false :=
  -- § 311.014(b) only ever lengthens the period.
  decide_eq_false (Nat.not_lt.mpr (Nat.le_trans h (Day.le_rollPast _ _ _)))

/-- **The 60th day moves off a weekend (§ 311.014(b)).** Information made
available Tuesday, 24 March 2026: the 60th day is 23 May, a Saturday, so the period
runs through Monday, 25 May. Inspection on 25 May is in time, on 26 May late;
if 25 May is a legal holiday (it is Memorial Day), 26 May is in time too. -/
theorem sixtieth_day_moves_off_a_weekend :
    S221.eInspect noHolidays { madeAvailable := some (date 2026 3 24),
                               inspected := some (date 2026 5 25) } = false ∧
    S221.eInspect noHolidays { madeAvailable := some (date 2026 3 24),
                               inspected := some (date 2026 5 26) } = true ∧
    S221.eInspect (· == date 2026 5 25) { madeAvailable := some (date 2026 3 24),
                                          inspected := some (date 2026 5 26) } = false := by decide

/-- **Inspection has two withdrawal clocks.** Information made available on
6 July 2026; the requestor first comes in, and finishes, on 5 August. § 552.221(e)'s
condition is not met; § 552.225(a)'s is. Not a contradiction, since (e) says
when a request is withdrawn and not that it lasts 60 days, but (e) alone is
not the whole answer. -/
theorem inspection_has_two_withdrawal_clocks :
    S221.eInspect noHolidays { madeAvailable := some (date 2026 7 6),
                               inspected := some (date 2026 8 5) } = false ∧
    s225a weekdays (date 2026 7 6) (some (date 2026 8 5)) = true := by decide

/-- **(f) and (g) both speak to one set of facts.** A prior decision held the
information public; a suit against it was timely filed; the first requestor
abandoned the request; the parties agree to dismiss; and a request for the
same information is pending. (f) says the body "is prohibited from asking";
(g) says it "may ask for another decision". (f) carries no exception for (g).
§ 311.026 resolves it: (g), the more specific provision, prevails, or is read
as a carve-out from (f); `S301.mayAsk` records that choice. Without a pending request only (g) speaks. -/
theorem f_and_g_both_speak :
    ∃ w : Prior, S301.f w = true ∧ S301.g w = true ∧ S301.mayAsk w = true ∧
      S301.f { w with pendingRequest := false } = false :=
  ⟨{ agDecision := true, pendingRequest := true, determinedPublic := true,
     suitTimelyFiled := true, requestorWithdrewOrAbandoned := true,
     partiesAgreeToDismiss := true }, by decide⟩

/-! ### Worked cases -/

-- A request received Friday, 1 August 2025, has no (f) or (g) deadline, however late the
-- notice; one received on 1 September 2025, the effective date, does.
example : S221.f weekdays (date 2025 8 1) (date 2025 8 29) = true ∧
    S221.g weekdays (date 2025 8 1) (date 2025 8 29) = true ∧
    S221.hb4219Applies (date 2025 8 31) = false ∧
    S221.f weekdays (date 2025 9 1) (date 2025 9 30) = false ∧
    S221.g weekdays (date 2025 9 1) (date 2025 9 30) = false := by decide
-- Received Friday, 10 July 2026: asking the attorney general on 24 July is in time, on 27 July late.
example : S301.b weekdays (date 2026 7 10) (date 2026 7 24) = true ∧
    S301.b weekdays (date 2026 7 10) (date 2026 7 27) = false := by decide
-- The comments and samples for that request are due by 31 July.
example : S301.e weekdays (date 2026 7 10) (date 2026 7 31) = true ∧
    S301.e weekdays (date 2026 7 10) (date 2026 8 3) = false := by decide
-- Postmarked Friday, 10 July, date of receipt unprovable: deemed received Wednesday, 15 July,
-- so the request for a decision is due by 29 July, the 13th business day after the postmark.
example : S301.received weekdays
      { actual := date 2026 7 17, provable := false, byUSMail := true,
        postmark := some (date 2026 7 10), properlyAddressed := true } = date 2026 7 15 ∧
    nthAfter weekdays (date 2026 7 15) 10 = some (date 2026 7 29) ∧
    nthAfter weekdays (date 2026 7 10) 13 = some (date 2026 7 29) := by decide
-- Not properly addressed: (a-1) does not apply, and the actual date (17 July) governs.
example : S301.received weekdays
    { actual := date 2026 7 17, provable := false, byUSMail := true,
      postmark := some (date 2026 7 10) } = date 2026 7 17 := by decide
-- (e) joins its limbs with "or": charges paid at once, but no visit until the 61st day, is a
-- withdrawal.
example : S221.e noHolidays
    { madeAvailable := some (date 2026 7 6), inspected := some (date 2026 9 5),
      informedOfCharges := some (date 2026 7 6), paid := some (date 2026 7 6) } = true := by decide
-- Proof of deposit on the last day saves a letter postmarked the day after: (a)(2) beside (a)(1).
example : S308.timely (S301.e weekdays (date 2026 7 6))
    { mailOrCarrier := true, properlyAddressed := true, prepaid := true,
      mark := some (date 2026 7 28), provenDeposit := some (date 2026 7 27) } = true := by decide
-- Without prepaid postage the postmark does nothing; the letter is judged by its arrival.
example : S308.timely (S301.b weekdays (date 2026 7 6))
    { delivered := some (date 2026 7 22), mailOrCarrier := true, properlyAddressed := true,
      mark := some (date 2026 7 20) } = false := by decide
-- The same where § 552.3031 requires the request for a decision to be filed electronically.
example : S308.timely (S301.b weekdays (date 2026 7 6))
    { delivered := some (date 2026 7 22), mailOrCarrier := true, properlyAddressed := true,
      prepaid := true, mark := some (date 2026 7 20), mustEfile := true } = false := by decide

namespace CaseLaw

/-- `S221.d` depends on this. -/
def withinTenBusinessDays : OpenQuestion where
  sections := [(.GV, "552.221")]
  question := "In § 552.221(d), does \"within 10 business days after the date the information \
    is requested\" mean the same as \"not later than the 10th business day after\", the words \
    of § 552.221(f) and (g)?"
  assumed := "Yes: `S221.d` uses `notLaterThan` with 10, so production on the 10th business \
    day after is within the period."

/-- `S221.d` depends on this. -/
def dateRequested : OpenQuestion where
  sections := [(.GV, "552.221")]
  question := "In § 552.221(d), is \"the date the information is requested under Subsection \
    (a)\" the day the application reaches the officer, or the day it was written or sent?"
  assumed := "The day it reaches the officer, per (a)'s \"application by any person to the \
    officer\" (the `requested` argument of `S221.d`)."

/-- `S221.last60`, `S221.e` and `sixtieth_day_moves_off_a_weekend` depend on this. -/
def sixtyDayExtension : OpenQuestion where
  sections := [(.GV, "552.221"), (.GV, "311.014"), (.GV, "311.002"), (.GV, "662.021")]
  question := "Is the 60-day period of § 552.221(e) extended under § 311.014(b) when its last \
    day is a Saturday, Sunday or legal holiday, and which days count as legal holidays?"
  assumed := "Yes, by § 311.002 (`S221.last60` rolls the 60th day past closed days); the legal holidays are an \
    input (`Holidays`), guided by § 662.021."

/-- `S301.a1` and `S301.received` depend on this. -/
def deemedReceiptConditions : OpenQuestion where
  sections := [(.GV, "552.301")]
  question := "Under § 552.301(a-1), when the request came by mail but was not properly \
    addressed or bears no postmark, is there any deemed date of receipt?"
  assumed := "No: (a-1) applies only when the date is not provable, the request came by US \
    mail, was properly addressed and has a postmark (`S301.a1`); otherwise the actual date \
    governs (`S301.received`)."

/-- `S301.mayAsk` and `f_and_g_both_speak` depend on this. -/
def fVersusG : OpenQuestion where
  sections := [(.GV, "552.301"), (.GV, "311.026")]
  question := "When both § 552.301(f) (must release, may not ask) and (g) (may ask for another \
    decision) apply to the same information, may the body ask for a decision?"
  assumed := "Yes: (g) governs, as the more specific provision (§ 311.026(b)) or as a \
    carve-out from (f) (§ 311.026(a)) (`S301.mayAsk`)."

/-- `S301.mayAsk` depends on this. TCEQ v. Paxton, No. 23-0244 (Tex. Apr. 17,
2026) (opinion 11311901), likens (f) to collateral estoppel and says that once
disclosure "has been decreed" on a previous request the body cannot ask for a
second decision; it does not discuss (g). -/
def fVersusGCourtJudgment : OpenQuestion where
  sections := [(.GV, "552.301")]
  question := "When a court judgment has held the precise information at issue public and the \
    three conditions of § 552.301(g) are also met for a prior attorney general decision on it, \
    may the governmental body still ask the attorney general for another decision?"
  assumed := "Yes: `S301.mayAsk` is `true` whenever (g)'s conditions are met, since \
    `Prior.determinedPublic` does not record whether the attorney general or a court \
    determined that the information is public."

/-- `S308.a`, `S308.b` and `S308.timely` depend on this. -/
def efileExcludesMailRule : OpenQuestion where
  sections := [(.GV, "552.308"), (.GV, "552.3031")]
  question := "What does \"Except as provided by Section 552.3031\" in § 552.308(a) and (b) \
    take out of the mail and interagency-mail rules?"
  assumed := "The whole of (a) and (b) for any document § 552.3031 requires to be filed \
    electronically (`mustEfile` in `S308.a`, `S308.b`)."

/-- Olibas counted the § 552.221(d) period from the day the sheriff's office
received the request, not from the day it was dated and sent. -/
def dateRequested_ruling : Ruling dateRequested where
  citation := "Olibas v. Gomez, 242 S.W.3d 527, 533 (Tex. App.—El Paso 2007)"
  opinion := 1404284
  court := .appeals
  words := "Olibas contends that since his request was dated January 19, Sheriff Gomez’ \
    response would have been due no later than February 2. However, when a governmental body \
    cannot produce requested information within ten business days of receipt of the request \
    for the information, the public information officer must certify that fact in writing to \
    the requester ... Ten business days from the date the request was received was February 4, \
    2005."
  holding := "The 10 business days of § 552.221(d) run from the date the governmental body \
    received the request (January 21), not the date the requestor dated and sent it \
    (January 19); so a suit filed February 3 was premature and groundless, the response not \
    yet being past due."
  changed := false
  currency := "§ 552.221 was amended after the 2007 opinion in 2015 (H.B. 685), 2017 (S.B. 79, \
    H.B. 3107) and 2025 (H.B. 4219). Subsections (a) and (d) still read as the court quoted \
    them (production \"on application by any person to the officer\"; \"within 10 business \
    days after the date the information is requested under Subsection (a)\"); the amendments \
    added the URL methods of (b-1) and (b-2) and the notices of (f) and (g), which themselves \
    run from \"the date the request is received\". § 552.0031 (2023) defines business days \
    and does not move the starting date. The answer still applies."

def withinTenBusinessDays_statute : StatuteAnswer withinTenBusinessDays where
  citation := "Tex. Gov't Code §§ 311.014(a), 552.221(d)"
  code := .GV
  sect := "311.014"
  words := "In computing a period of days, the first day is excluded and the last day is included."
  holding := "Yes. 'Within 10 business days after the date' is a period of days: the request date is \
    excluded and the 10th business day after it is included. That is the same set of days as \
    'not later than the 10th business day after'."
  changed := false

theorem sixtyDayExtension_settled : Settled sixtyDayExtension := sorry

theorem fVersusGCourtJudgment_settled : Settled fVersusGCourtJudgment := sorry

def deemedReceiptConditions_statute : StatuteAnswer deemedReceiptConditions where
  citation := "Tex. Gov't Code § 552.301(a-1)"
  code := .GV
  sect := "552.301"
  words := "the written request is considered to have been received by the governmental body on the \
    third business day after the date of the postmark on a properly addressed request."
  holding := "No. Subsection (a-1) counts its deemed date from \"the date of the postmark on a properly \
    addressed request\", so without a postmark there is nothing to count from, and a request \
    that was not properly addressed is outside the rule. Subsection (a-1) then does not move \
    the date of receipt, though other provisions may, such as Sections 552.263(e) (deposit or \
    bond) and 552.2325(i) (catastrophe suspension)."
  changed := false

def fVersusG_statute : StatuteAnswer fVersusG where
  citation := "Tex. Gov't Code § 552.301(g)"
  code := .GV
  sect := "552.301"
  words := "A governmental body may ask for another decision from the attorney general concerning the \
    precise information that was at issue in a prior decision"
  holding := "Yes. Subsection (g) expressly lets the governmental body ask for another attorney general \
    decision on the same precise information when its three conditions are met (timely suit \
    against the attorney general, request withdrawn or abandoned, agreed dismissal). It is the \
    narrower rule and would be largely idle if (f) overrode it, so it operates as the \
    exception (§§ 311.021(2), 311.026). This does not decide the effect of a court judgment \
    that has itself held the information public."
  changed := false

def efileExcludesMailRule_statute : StatuteAnswer efileExcludesMailRule where
  citation := "Tex. Gov't Code §§ 552.308(a)-(b), 552.3031(b)"
  code := .GV
  sect := "552.308"
  words := "Except as provided by Section 552.3031, when this subchapter requires a request, notice, \
    or other document to be submitted"
  holding := "The exception opens both (a) and (b), and what § 552.3031 provides is that a covered \
    request for decision must be submitted through the electronic filing system. So for a \
    document that section requires to be e-filed, neither the mail rule nor the interagency \
    mail rule makes it timely. Which documents § 552.3031 covers, and its own exemptions, are \
    a separate matter."
  changed := false

end CaseLaw

end TxLaw.Rules.GV.PublicInformationDeadlines
