import TxLaw.Rules.Core

/-!
# Business Organizations Code §§ 11.356, 11.358, 11.359: claims against a terminated entity

Written from the official text as downloaded (current through 2025; § 11.356
and § 11.359 as amended effective September 1, 2023).

* § 11.356: a terminated filing entity survives "until the third anniversary"
  of its termination, only for the five purposes of (a)(1)–(5), never to carry
  on its business (b); an action brought within the three years keeps it alive
  for that action (c).
* § 11.359(a): an existing claim is extinguished unless an action is brought
  "not later than the third anniversary".
* § 11.358 and § 11.359(b): the accelerated route. The entity mails a notice
  whose presentation date is at least 120 days out (§ 11.358(b)(3)); a claim not
  properly presented is extinguished (§ 11.359(b)(1)); a presented claim that is
  rejected must be sued on within 180 days of the rejection and within the three
  years (§ 11.358(f)(3), § 11.359(b)(2)).
* § 11.359(c): retroactive revocation or reinstatement nullifies extinguishment.

Also read: § 11.001 (definitions of "claim", "existing claim", "terminated
filing entity"), § 11.053 (cited by § 11.356(a)(4), (c)(2)), § 1.051 (the Code
Construction Act applies to this code), Government Code § 311.014 (computing
periods of days) and § 311.016 ("must" is a condition precedent).

Time is a day number (for the functions ending in `On`, which look at the day of
the week, the number is Core's `Day.n`). The third anniversary of termination is a fact supplied
with the case (`Facts.thirdAnniversary`), because whether it falls 1,095 or
1,096 days later depends on the calendar. "The 180th day after" a mailing is the
mailing day plus 180 (Gov't Code § 311.014(a): first day excluded).

Recorded rather than settled quietly:
* § 11.359(b)(2) says the action must come "before" the 180th day and "before"
  the anniversary, while the notice § 11.358(f)(3) requires says "not later
  than" each. The two differ on exactly one day (`before_cuts_one_day`), and the
  literal "before" always cuts at least the anniversary day itself from the
  period (a) allows (`b2_never_matches_a`).
* "before (A) ... and (B)" is read as before the earlier of the two
  (`s359b2Timely`); the other reading would give (A) no effect
  (`later_reading_never_cuts_before_anniversary`, `and_reading_matters`).
* "until the third anniversary" (§ 11.356(a)) and "before the expiration of the
  three-year period" (§ 11.356(c)) are read to include the anniversary day, so
  they line up with § 11.359(a) (`s356c_tracks_extinguishment`). For an action
  brought on the anniversary the reading of (c) is what matters: (c) read
  inclusively covers it whatever "until" means in (a); only if both are read
  exclusively is there a day with a timely action and no surviving entity
  (`anniversary_action_needs_c`).
* "may be extinguished" in § 11.359(b) is read as "is extinguished", the
  reading § 11.358(b)(3) and (f)(3) ("will be extinguished") point to.
* "notified under Section 11.358(a)" requires a notice that also meets
  § 11.358(b) (`notified`, `notified_needs_b`), mailed by the entity once it is
  a terminated one (`notifiedBy`).
* § 11.359(b)(1) is applied as written, with no exception for a claim already in
  suit when the notice is mailed.
* § 11.359(b) extinguishes "before the period prescribed by Subsection (a)", so
  (b)(1) is applied only to a notice whose presentation date falls before the
  third anniversary (`s359bBefore`).

Proved: the accelerated route never runs past three years
(`accelerated_never_extends`); the deadline the rejection notice states shortens
the period exactly when the 180th day comes before the anniversary
(`notice_shortens_only_when_earlier`); a notice the entity never follows with a
rejection shortens nothing beyond (b)(1) (`no_rejection_no_shortening`).

Gov't Code § 311.014(b), which carries the last day of "any period" past a
weekend or holiday, is applied by `s359aOn`, `s358f3TimelyOn`, `extinguishedOn`
and `s356cOn`; the functions without `On` keep the day the statute or notice
names.

Not modelled: whether a claim is an "existing claim" (§ 11.001(3), including
limitations); what counts
as "properly" mailed beyond the Bool facts; § 11.356(c)'s "until all judgments
... have been fully executed"; the reinstatement sections § 11.359(c) cites
(§§ 11.153, 11.206, 11.253(d), 11.254, 11.255), reduced to one Bool; whether
the entity's property is applied as § 11.053 requires.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.BO.TerminatedEntityClaims

/-! ## 1. Types -/

/-- What a terminated filing entity might continue to exist for. § 11.356(a)(1)–(5), (b). -/
inductive Purpose where
  /-- (a)(1): prosecuting or defending an action in its name -/
  | prosecuteOrDefend
  /-- (a)(2): permitting the survival of an existing claim -/
  | survivalOfClaim
  /-- (a)(3): holding title to and liquidating property -/
  | holdAndLiquidate
  /-- (a)(4): applying or distributing property under § 11.053 -/
  | applyOrDistribute
  /-- (a)(5): settling affairs not completed before termination -/
  | settleAffairs
  /-- (b): "continuing the business or affairs for which [it] was formed" -/
  | continueBusiness
  deriving DecidableEq, Repr

/-- The notice that starts the accelerated procedure. § 11.358(a)–(b). -/
structure Notice where
  /-- Day the notice was mailed. (b)(3) -/
  mailed : Nat
  /-- "registered or certified mail, return receipt requested". (a) -/
  registeredOrCertified : Bool := true
  /-- Sent "to the claimant at the claimant's last known address". (a) -/
  toLastKnownAddress : Bool := true
  /-- Says "the claim must be resolved under this section". (a) -/
  saysMustBeResolved : Bool := true
  /-- States the requirements of (c) and (d). (b)(1) -/
  statesRequirements : Bool := true
  /-- Gives the mailing address for claims. (b)(2) -/
  givesAddress : Bool := true
  /-- The day "specified in the notice" by which the claim must be received. (b)(3) -/
  deadline : Nat
  /-- States that the claim will be extinguished if not received by that day. (b)(3) -/
  statesExtinguishment : Bool := true
  /-- "accompanied by a copy of this section". (b)(4) -/
  copyOfSection : Bool := true
  deriving DecidableEq, Repr

/-- The claimant's written presentation. § 11.358(c)–(d). -/
structure Presentation where
  /-- "present the claim in writing". (c) -/
  inWriting : Bool := true
  /-- Sent "at the address given by the entity in the notice". (c) -/
  toNoticeAddress : Bool := true
  /-- Contains the "identity of the claimant". (d)(1)(A) -/
  identity : Bool := true
  /-- Contains the "nature and amount of the claim". (d)(1)(B) -/
  natureAndAmount : Bool := true
  /-- Day the entity received it. (d)(2) -/
  received : Nat
  deriving DecidableEq, Repr

/-- The entity's notice rejecting a presented claim. § 11.358(e)–(f). -/
structure Rejection where
  /-- Day the rejection was mailed. (f)(3)(A), (f)(4); § 11.359(b)(2)(A) -/
  mailed : Nat
  /-- "registered or certified mail, return receipt requested". (f)(1) -/
  registeredOrCertified : Bool := true
  /-- Addressed to "the last known address of the person presenting the claim". (f)(1) -/
  toLastKnownAddress : Bool := true
  /-- States "the claim has been rejected". (f)(2) -/
  statesRejected : Bool := true
  /-- States the two deadlines of (f)(3)(A)–(B). -/
  statesActionDeadlines : Bool := true
  /-- States the mailing date and the effective date of termination. (f)(4) -/
  statesDates : Bool := true
  deriving DecidableEq, Repr

/-- One existing claim and what happened to it. -/
structure Facts where
  /-- Effective date of the entity's termination. § 11.356(a) -/
  terminated : Nat
  /-- The third anniversary of `terminated`, from the calendar. § 11.356(a),
  § 11.358(f)(3)(B), § 11.359(a), (b)(2)(B). Expected to be later than `terminated`. -/
  thirdAnniversary : Nat
  /-- The claim is against the entity, not by it; § 11.359(b) reaches only
  "a person's claim against" the entity. -/
  againstEntity : Bool := true
  /-- The § 11.358 notice, if one was mailed. § 11.359(b) -/
  notice : Option Notice := none
  /-- The claimant's presentation, if any. § 11.359(b)(1) -/
  presentation : Option Presentation := none
  /-- The entity's rejection, if any. § 11.359(b)(2) -/
  rejection : Option Rejection := none
  /-- Day an action or proceeding on the claim was brought, if any. § 11.359(a), (b)(2) -/
  actionBrought : Option Nat := none
  /-- Termination revoked, or the entity reinstated, with retroactive effect
  under a section listed in § 11.359(c)(1)–(6). -/
  retroactiveRevival : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 11.356(a)(1)–(5): the five purposes; (b): not "continuing the business". -/
def Purpose.listed : Purpose → Bool
  | .continueBusiness => false
  | _ => true

/-- § 11.356(a): the entity "continues in existence until the third anniversary
of the effective date of the entity's termination only for purposes of" (1)–(5).
**A choice:** "until" includes the anniversary day, so that an action brought on
that day, timely under § 11.359(a), is brought by an entity still in existence. -/
def s356a (f : Facts) (p : Purpose) (day : Nat) : Bool :=
  p.listed && f.terminated ≤ day && day ≤ f.thirdAnniversary

/-- § 11.359(a), the timing test: brought "not later than the third anniversary". -/
def s359aTimely (anniv d : Nat) : Bool := d ≤ anniv

/-- § 11.359(a): extinguished "unless an action or proceeding is brought on the
claim not later than the third anniversary of the date of termination".
**A choice:** "date of termination" here is the "effective date" of § 11.356(a).
The anniversary is taken as it falls; `s359aOn` carries it past a weekend or
holiday. -/
def s359a (f : Facts) : Bool :=
  match f.actionBrought with
  | some d => !s359aTimely f.thirdAnniversary d
  | none => true

/-- § 11.358(a): notice "by registered or certified mail, return receipt
requested, ... at the claimant's last known address that the claim must be
resolved under this section". -/
def s358a (n : Notice) : Bool :=
  n.registeredOrCertified && n.toLastKnownAddress && n.saysMustBeResolved

/-- § 11.358(b)(3): the date specified "may not be earlier than the 120th day
after the date the notice is mailed". -/
def s358b3 (n : Notice) : Bool :=
  n.statesExtinguishment && n.mailed + 120 ≤ n.deadline

/-- § 11.358(b): the notice "must" do (1)–(4). -/
def s358b (n : Notice) : Bool :=
  n.statesRequirements && n.givesAddress && s358b3 n && n.copyOfSection

/-- "notified under Section 11.358(a)" (§ 11.359(b)): a notice meeting (a) and
(b). **A choice (well grounded):** § 11.359(b) cross-refers only to (a), but
(b) says "The notice required under Subsection (a) must", and Gov't Code
§ 311.016(3) (applied by § 1.051) makes "must" a condition precedent "unless the
context ... necessarily requires a different construction". Requiring (a) alone
would change results (`notified_needs_b`). -/
def notified (n : Notice) : Bool := s358a n && s358b n

/-- § 11.358(a): the notice is one "A terminated filing entity" gives ((b)(3): "by
the terminated filing entity"), so it is mailed on or after the termination takes
effect; one mailed earlier, during winding up, shortens nothing. Day numbers do
not order events within the effective date, which is taken to count. -/
def notifiedBy (f : Facts) (n : Notice) : Bool := f.terminated ≤ n.mailed && notified n

/-- § 11.358(c): "present the claim in writing ... at the address given by the
entity in the notice". -/
def s358c (p : Presentation) : Bool := p.inWriting && p.toNoticeAddress

/-- § 11.358(d): contains identity, nature and amount, and is "received ... not
later than the date specified in the notice". -/
def s358d (n : Notice) (p : Presentation) : Bool :=
  p.identity && p.natureAndAmount && p.received ≤ n.deadline

/-- § 11.358(f)(1)–(4): what the rejection notice "must" be and say. -/
def s358f (r : Rejection) : Bool :=
  r.registeredOrCertified && r.toLastKnownAddress && r.statesRejected
    && r.statesActionDeadlines && r.statesDates

/-- § 11.358(f)(3): the deadline the rejection notice must state: an action
brought "not later than the 180th day after" the rejection was mailed "and not
later than the third anniversary". -/
def s358f3Timely (rej anniv d : Nat) : Bool := d ≤ rej + 180 && d ≤ anniv

/-- § 11.359(b), opening words: a claim may be extinguished "before the period
prescribed by Subsection (a)". **A choice:** a failure to present by a date on or
after the third anniversary does not come before that period ends, so such a
notice extinguishes nothing under (b)(1); (a) alone governs. (b)(2) is already
held inside the three years by (b)(2)(B). -/
def s359bBefore (anniv deadline : Nat) : Bool := deadline < anniv

/-- § 11.359(b)(1): notified, and "fails to properly present the claim in
writing under Sections 11.358(c) and (d)". -/
def s359b1 (f : Facts) : Bool :=
  match f.notice with
  | some n => notifiedBy f n && s359bBefore f.thirdAnniversary n.deadline &&
      (match f.presentation with
       | some p => !(s358c p && s358d n p)
       | none => true)
  | none => false

/-- § 11.359(b)(2), the timing test: brought "before (A) the 180th day after the
date the notice rejecting the claim was mailed ...; and (B) the third
anniversary". Read literally, "before", not "not later than"
(see `before_cuts_one_day`). **A choice:** "before (A) and (B)" means before
each, so before the earlier of them (see `and_reading_matters`). -/
def s359b2Timely (rej anniv d : Nat) : Bool := d < rej + 180 && d < anniv

/-- § 11.359(b)(2): notified, the claim properly presented and "rejected under
Section 11.358(e)" by a notice meeting (f), and the action not brought in time. -/
def s359b2 (f : Facts) : Bool :=
  match f.notice, f.presentation, f.rejection with
  | some n, some p, some r =>
      notifiedBy f n && s358c p && s358d n p && s358f r &&
        (match f.actionBrought with
         | some d => !s359b2Timely r.mailed f.thirdAnniversary d
         | none => true)
  | _, _, _ => false

/-- § 11.359(b): "A person's claim against a terminated filing entity may be
extinguished" under (1) or (2). **A choice (grounded in the text):** "may be
extinguished" is read as "is extinguished". The notices § 11.358 requires must
tell the claimant the claim "will be extinguished" (§ 11.358(b)(3), (f)(3)), and
the option the text gives is the entity's, in § 11.358(a) ("may shorten the
period"), exercised by mailing the notice; "may" in § 11.359(b) tracks that
option. Gov't Code § 311.016(1) ("'May' creates discretionary authority") names
no holder of any further discretion here. -/
def s359b (f : Facts) : Bool := f.againstEntity && (s359b1 f || s359b2 f)

/-- § 11.359(c): extinguishment "is nullified" by retroactive revocation or reinstatement. -/
def s359c (f : Facts) : Bool := f.retroactiveRevival

/-- § 11.359 as a whole. -/
def extinguished (f : Facts) : Bool := (s359a f || s359b f) && !s359c f

/-- § 11.356(c): an action "brought before the expiration of the three-year
period" on a claim "not extinguished under Section 11.359" keeps the entity
alive for the action. **A choice:** the three-year period expires at the end of
the third anniversary, matching § 11.359(a)'s "not later than". -/
def s356c (f : Facts) : Bool :=
  match f.actionBrought with
  | some d => d ≤ f.thirdAnniversary && !extinguished f
  | none => false

/-! ### Weekends and holidays (Gov't Code § 311.014(b))

**A choice:** each period here is one § 311.014(b) extends: the three years, the
180 days, and the time to present a claim that ends on the date the notice
specifies. Where the text says "before" a day, the period's last day is the day
before it. The 120-day floor of § 11.358(b)(3) limits the date a notice may
specify and is not moved. See `CaseLaw.periodsEndingOnAWeekend`. -/

/-- The last day of a period, carried past a weekend or holiday. -/
def extended (holiday : Holidays) (d : Nat) : Nat :=
  ((⟨d⟩ : Day).rollPast fun x => isWeekend x || holiday x).n

/-- `s359a` with § 311.014(b). -/
def s359aOn (holiday : Holidays) (f : Facts) : Bool :=
  s359a { f with thirdAnniversary := extended holiday f.thirdAnniversary }

/-- `s358f3Timely` with § 311.014(b). -/
def s358f3TimelyOn (holiday : Holidays) (rej anniv d : Nat) : Bool :=
  d ≤ extended holiday (rej + 180) && d ≤ extended holiday anniv

/-- `s358d` with § 311.014(b). -/
def s358dOn (holiday : Holidays) (n : Notice) (p : Presentation) : Bool :=
  s358d { n with deadline := extended holiday n.deadline } p

/-- `s359b1` with § 311.014(b). -/
def s359b1On (holiday : Holidays) (f : Facts) : Bool :=
  match f.notice with
  | some n => notifiedBy f n &&
      s359bBefore (extended holiday f.thirdAnniversary) (extended holiday n.deadline) &&
      (match f.presentation with
       | some p => !(s358c p && s358dOn holiday n p)
       | none => true)
  | none => false

/-- `s359b2Timely` with § 311.014(b): "before" a day is "not later than" the day
before it, and that last day is the one carried forward. -/
def s359b2TimelyOn (holiday : Holidays) (rej anniv d : Nat) : Bool :=
  d ≤ extended holiday (rej + 179) && d ≤ extended holiday (anniv - 1)

/-- `s359b2` with § 311.014(b). -/
def s359b2On (holiday : Holidays) (f : Facts) : Bool :=
  match f.notice, f.presentation, f.rejection with
  | some n, some p, some r =>
      notifiedBy f n && s358c p && s358dOn holiday n p && s358f r &&
        (match f.actionBrought with
         | some d => !s359b2TimelyOn holiday r.mailed f.thirdAnniversary d
         | none => true)
  | _, _, _ => false

/-- `extinguished` with § 311.014(b). -/
def extinguishedOn (holiday : Holidays) (f : Facts) : Bool :=
  (s359aOn holiday f || f.againstEntity && (s359b1On holiday f || s359b2On holiday f)) && !s359c f

/-- `s356c` with § 311.014(b). -/
def s356cOn (holiday : Holidays) (f : Facts) : Bool :=
  match f.actionBrought with
  | some d => d ≤ extended holiday f.thirdAnniversary && !extinguishedOn holiday f
  | none => false

/-- The other reading of "before (A) ... and (B)": the failure happens only once
both dates have passed, so the action is timely before the later of them. -/
def s359b2TimelyLater (rej anniv d : Nat) : Bool := d < max (rej + 180) anniv

/-- The other reading of "until the third anniversary" in § 11.356(a): the
anniversary day itself is excluded. -/
def s356aExclusive (f : Facts) (p : Purpose) (day : Nat) : Bool :=
  p.listed && f.terminated ≤ day && day < f.thirdAnniversary

/-- The other reading of "before the expiration of the three-year period" in
§ 11.356(c): the period expires as the anniversary begins, so an action brought
on the anniversary is not "before the expiration". -/
def s356cExclusive (f : Facts) : Bool :=
  match f.actionBrought with
  | some d => d < f.thirdAnniversary && !extinguished f
  | none => false

/-! ## 3. Statements and proofs -/

/-- The accelerated route never runs past three years: whatever is timely under
§ 11.359(b)(2), or under the deadline § 11.358(f)(3) tells the claimant, is
timely under § 11.359(a). -/
theorem accelerated_never_extends (rej anniv d : Nat) :
    (s359b2Timely rej anniv d = true ∨ s358f3Timely rej anniv d = true) →
      s359aTimely anniv d = true := by
  simp only [s359b2Timely, s358f3Timely, s359aTimely, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- The deadline in the rejection notice (§ 11.358(f)(3)) is the same as the
three years of § 11.359(a) exactly when the 180th day does not come before the
anniversary: it shortens only when its own date is earlier. -/
theorem notice_shortens_only_when_earlier (rej anniv : Nat) :
    (∀ d, s358f3Timely rej anniv d = s359aTimely anniv d) ↔ anniv ≤ rej + 180 := by
  constructor
  · intro h
    have := h (rej + 181)
    simp only [s358f3Timely, s359aTimely] at this
    by_cases hc : rej + 181 ≤ anniv
    · simp [hc] at this
    · omega
  · intro h d
    simp only [s358f3Timely, s359aTimely]
    by_cases hd : d ≤ anniv
    · have : d ≤ rej + 180 := by omega
      simp [hd, this]
    · simp [hd]

/-- **Two answers.** § 11.358(f)(3) makes the notice tell the claimant to sue
"not later than" the 180th day and the anniversary; § 11.359(b)(2) extinguishes
a claim not sued on "before" them. They disagree on exactly one day: the earlier
of the two dates itself. Gov't Code § 311.014(a) ("the last day is included")
may be read to resolve this in favor of "not later than"; the text of § 11.359
does not say so, hence the open question `CaseLaw.beforeOrNotLaterThan`. -/
theorem before_cuts_one_day (rej anniv d : Nat) :
    (s358f3Timely rej anniv d = true ∧ s359b2Timely rej anniv d = false)
      ↔ d = min (rej + 180) anniv := by
  simp only [s358f3Timely, s359b2Timely, Bool.and_eq_true, decide_eq_true_eq,
    Bool.and_eq_false_iff, decide_eq_false_iff_not]
  omega

/-- Read literally, § 11.359(b)(2) is never the same as § 11.359(a), however
late the rejection: an action brought on the third anniversary itself is timely
under (a) ("not later than") and not under (b)(2)(B) ("before"). -/
theorem b2_never_matches_a (rej anniv : Nat) :
    ¬ ∀ d, s359b2Timely rej anniv d = s359aTimely anniv d := by
  intro h
  have := h anniv
  simp [s359b2Timely, s359aTimely] at this

/-- The two readings of "before (A) ... and (B)" give different answers. -/
theorem and_reading_matters :
    ∃ rej anniv d, s359b2Timely rej anniv d = false ∧ s359b2TimelyLater rej anniv d = true :=
  ⟨0, 1096, 200, by decide⟩

/-- Why `s359b2Timely` takes the earlier date: under the other reading, (b)(2)
could never cut off an action brought before the anniversary, so the 180 days of
(b)(2)(A) would do nothing that (a) does not already do. -/
theorem later_reading_never_cuts_before_anniversary (rej anniv d : Nat) (h : d < anniv) :
    s359b2TimelyLater rej anniv d = true := by
  simp only [s359b2TimelyLater, decide_eq_true_eq]
  omega

/-- A notice the entity never follows with a rejection shortens nothing beyond
(b)(1): once the claim is properly presented and no rejection is mailed, the
claim lives or dies by the three years of (a) alone. -/
theorem no_rejection_no_shortening (f : Facts) (n : Notice) (p : Presentation)
    (hn : f.notice = some n) (hp : f.presentation = some p)
    (hc : s358c p = true) (hd : s358d n p = true) (hr : f.rejection = none) :
    extinguished f = (s359a f && !f.retroactiveRevival) := by
  simp only [extinguished, s359b, s359b1, s359b2, s359c, hn, hp, hr, hc, hd]
  cases s359a f <;> simp

/-- Under the choices in `s356a`/`s356c`, § 11.356(c) and § 11.359 line up: when
there is no retroactive revival, an action keeps the entity alive past three
years exactly when the claim it is brought on is not extinguished. -/
theorem s356c_tracks_extinguishment (f : Facts) (d : Nat)
    (hd : f.actionBrought = some d) (hrev : f.retroactiveRevival = false) :
    s356c f = !extinguished f := by
  simp only [s356c, hd]
  cases he : extinguished f
  · have : d ≤ f.thirdAnniversary := by
      simp only [extinguished, s359a, s359c, hd, hrev, s359aTimely] at he
      simp at he
      omega
    simp [this]
  · simp

/-- An action brought on the third anniversary on a claim not extinguished:
timely under § 11.359(a). Under the inclusive reading of § 11.356(c) (`s356c`)
the entity survives for that action even if "until" in (a) is read to exclude
the anniversary (`s356aExclusive`); so the reading of "until" matters only for
the other purposes of (a). Only if (c) is also read exclusively
(`s356cExclusive`) is there a timely action with no entity to prosecute or
defend it. -/
theorem anniversary_action_needs_c (f : Facts)
    (hd : f.actionBrought = some f.thirdAnniversary) (hx : extinguished f = false) :
    s359a f = false ∧ s356c f = true
      ∧ s356aExclusive f .prosecuteOrDefend f.thirdAnniversary = false
      ∧ s356cExclusive f = false := by
  simp [s359a, s356c, s356cExclusive, s356aExclusive, s359aTimely, hd, hx]

/-! ### Worked cases

Termination on day 0, third anniversary on day 1096. A notice mailed on day 100
must give a presentation date no earlier than day 220. -/

/-- The notice used below: mailed day 100, presentation date day 220. -/
def notice₀ : Notice := { mailed := 100, deadline := 220 }

/-- A notice whose presentation date is only 119 days out, short of § 11.358(b)(3). -/
def notice₁ : Notice := { mailed := 100, deadline := 219 }

/-- Claim presented day 200, rejected by a notice mailed day 300. -/
def base : Facts :=
  { terminated := 0, thirdAnniversary := 1096, notice := some notice₀,
    presentation := some { received := 200 }, rejection := some { mailed := 300 } }

-- Sued on day 479, the 179th day after rejection: alive.
example : extinguished { base with actionBrought := some 479 } = false := by decide
-- Sued on day 480, the 180th day: the notice said "not later than" that day,
-- but § 11.359(b)(2) says "before" it.
example : s358f3Timely 300 1096 480 = true := by decide
example : extinguished { base with actionBrought := some 480 } = true := by decide
-- Sued on day 600 with no rejection ever mailed: (a) alone governs, alive.
example : extinguished { base with rejection := none, actionBrought := some 600 } = false := by decide
-- Never presented: extinguished under (b)(1), though sued on day 300, well within (a).
example : extinguished { base with presentation := none, actionBrought := some 300 } = true := by decide
-- The anniversary case of `anniversary_action_needs_c` happens: sued on day 1096, no rejection.
example : extinguished { base with rejection := none, actionBrought := some 1096 } = false ∧
    s356c { base with rejection := none, actionBrought := some 1096 } = true := by decide
-- `notified` matters: notice₁ meets § 11.358(a) but not (b)(3).
theorem notified_needs_b : s358a notice₁ = true ∧ notified notice₁ = false := by decide
-- A presentation date only 119 days out makes the notice ineffective: (b)(1) does not apply.
example : extinguished
    { base with notice := some notice₁, presentation := none, actionBrought := some 1000 } = false := by
  decide
-- A claim by the entity is outside (b); only (a) applies.
example : extinguished { base with againstEntity := false, actionBrought := some 900 } = false := by decide
-- Retroactive reinstatement nullifies extinguishment. § 11.359(c)
example : extinguished { base with retroactiveRevival := true } = false := by decide
-- Sued on day 1097: too late under (a), and § 11.356(c) does not keep the entity alive.
example : s356c { base with rejection := none, actionBrought := some 1097 } = false := by decide
-- The entity never survives to carry on its business. § 11.356(b)
example : s356a base .continueBusiness 10 = false := by decide
-- A notice mailed on day 100 by an entity that terminated only on day 200 is not
-- a § 11.358 notice: suit on day 300 is within the three years.
example : extinguished
    { terminated := 200, thirdAnniversary := 1296, notice := some notice₀,
      actionBrought := some 300 } = false := by decide
-- A notice mailed on day 1090 with a presentation date of day 1210, past the
-- third anniversary, extinguishes nothing "before" (a)'s period: suit on day 500
-- stands, though the claim was never presented.
example : extinguished
    { base with notice := some { mailed := 1090, deadline := 1210 }, presentation := none,
                actionBrought := some 500 } = false := by decide

/-- Terminated 12 December 2023; the third anniversary is Saturday 12 December
2026, so suit on Monday the 14th is in time and the 15th is not. -/
def saturdayAnniversary (sued : Day) : Facts :=
  { terminated := (date 2023 12 12).n, thirdAnniversary := (date 2026 12 12).n,
    actionBrought := some sued.n }

example : extinguished (saturdayAnniversary (date 2026 12 14)) = true ∧
    extinguishedOn noHolidays (saturdayAnniversary (date 2026 12 14)) = false ∧
    s356cOn noHolidays (saturdayAnniversary (date 2026 12 14)) = true ∧
    extinguishedOn noHolidays (saturdayAnniversary (date 2026 12 15)) = true := by decide

-- A rejection mailed 15 June 2026: the 180th day is Saturday 12 December. The
-- notice's "not later than" runs to Monday the 14th; § 11.359(b)(2)'s "before"
-- ends Friday the 11th, a business day, and does not move.
example : s358f3Timely (date 2026 6 15).n (date 2027 12 12).n (date 2026 12 14).n = false ∧
    s358f3TimelyOn noHolidays (date 2026 6 15).n (date 2027 12 12).n (date 2026 12 14).n = true ∧
    s359b2TimelyOn noHolidays (date 2026 6 15).n (date 2027 12 12).n (date 2026 12 14).n = false ∧
    s359b2TimelyOn noHolidays (date 2026 6 15).n (date 2027 12 12).n (date 2026 12 11).n = true := by
  decide

/-- The notice's date is Saturday 12 December 2026 and the claim arrives on Monday
the 14th. It is rejected on 15 December; the 179th day after is Saturday 12 June
2027. -/
def saturdayDeadline (sued : Day) : Facts :=
  { terminated := (date 2025 1 6).n, thirdAnniversary := (date 2028 1 6).n,
    notice := some { mailed := (date 2026 6 1).n, deadline := (date 2026 12 12).n },
    presentation := some { received := (date 2026 12 14).n },
    rejection := some { mailed := (date 2026 12 15).n },
    actionBrought := some sued.n }

example : s359b1 (saturdayDeadline (date 2027 6 14)) = true ∧
    s359b1On noHolidays (saturdayDeadline (date 2027 6 14)) = false ∧
    s359b2On noHolidays (saturdayDeadline (date 2027 6 14)) = false ∧
    s359b2On noHolidays (saturdayDeadline (date 2027 6 15)) = true := by decide

def cites : List (Code × String) :=
  [(.BO, "11.356"), (.BO, "11.358"), (.BO, "11.359"), (.BO, "11.001"), (.BO, "11.053"),
   (.BO, "1.051"), (.GV, "311.014"), (.GV, "311.016")]

#guard citesExist cites

namespace CaseLaw

/-- `s359b2Timely`, `extinguished`; see `before_cuts_one_day`, `b2_never_matches_a`. -/
def beforeOrNotLaterThan : OpenQuestion where
  sections := [(.BO, "11.359"), (.BO, "11.358")]
  question := "§ 11.359(b)(2) extinguishes a rejected claim unless suit is brought 'before' the \
    180th day and the third anniversary; § 11.358(f)(3) makes the rejection notice say 'not later \
    than' each. Is an action brought on the 180th day, or on the anniversary, timely?"
  assumed := "Not timely: `s359b2Timely` follows § 11.359(b)(2)'s 'before'."

/-- `s359b2Timely`; see `and_reading_matters`, `later_reading_never_cuts_before_anniversary`. -/
def beforeBothMeansEarlier : OpenQuestion where
  sections := [(.BO, "11.359")]
  question := "In § 11.359(b)(2), does 'before (A) the 180th day ... and (B) the third \
    anniversary' require the action before the earlier of the two dates, or only before the later?"
  assumed := "Before the earlier (`s359b2Timely`), as § 11.358(f)(3)(A)-(B) also states both limits."

/-- `s356a`, `s359a`, `s356c`; see `s356c_tracks_extinguishment`, `anniversary_action_needs_c`. -/
def threeYearWordsLineUp : OpenQuestion where
  sections := [(.BO, "11.356"), (.BO, "11.359")]
  question := "Do 'until the third anniversary of the effective date' (§ 11.356(a)), 'before the \
    expiration of the three-year period after the date of the entity's termination' (§ 11.356(c)) \
    and 'not later than the third anniversary of the date of termination' (§ 11.359(a)) all end \
    on the same day, with the anniversary included?"
  assumed := "Yes: one termination date, and each period includes the anniversary day \
    (`s356a`, `s356c`, `s359a`)."

/-- `s359b`, `extinguished`. -/
def mayBeExtinguished : OpenQuestion where
  sections := [(.BO, "11.359"), (.BO, "11.358"), (.GV, "311.016")]
  question := "§ 11.359(b) says a claim 'may be extinguished' if (1) or (2) is met, and Gov't Code \
    § 311.016(1) reads 'may' as discretionary. Is the claim then extinguished, the only discretion \
    being the entity's choice under § 11.358(a) to use the procedure at all? The text points that \
    way: § 11.358(b)(3) and (f)(3) make the notices say the claim 'will be extinguished'."
  assumed := "Extinguished, with no further discretion (`s359b`), relying on § 11.358(a), (b)(3), \
    (f)(3)."

/-- `notified`, `s359b1`, `s359b2`; see `notified_needs_b`. -/
def notifiedNeedsB : OpenQuestion where
  sections := [(.BO, "11.359"), (.BO, "11.358"), (.GV, "311.016")]
  question := "§ 11.359(b) applies if the person 'is notified under Section 11.358(a)'. Does a \
    notice that meets § 11.358(a) but not (b) (for example a presentation date fewer than 120 \
    days after mailing, (b)(3)) count?"
  assumed := "No: § 11.358(b) says the notice 'must' do (1)-(4), a condition precedent under \
    Gov't Code § 311.016(3) (`notified`)."

/-- `s359bBefore`, and through it `s359b1`, `s359b1On`, `extinguished`. -/
def lateNoticeDate : OpenQuestion where
  sections := [(.BO, "11.359"), (.BO, "11.358")]
  question := "If the date a § 11.358(b)(3) notice specifies falls on or after the third \
    anniversary of termination, does failing to present by it extinguish under § 11.359(b)(1) a \
    claim on which suit was brought within the three years?"
  assumed := "No: § 11.359(b) extinguishes 'before the period prescribed by Subsection (a)', and \
    § 11.358(a) lets the entity 'shorten the period' (`s359bBefore`)."

/-- `extended`, and through it `s359aOn`, `s358f3TimelyOn`, `extinguishedOn`, `s356cOn`. -/
def periodsEndingOnAWeekend : OpenQuestion where
  sections := [(.BO, "11.359"), (.BO, "11.358"), (.BO, "1.051"), (.GV, "311.014")]
  question := "Does Gov't Code § 311.014(b) extend the periods of §§ 11.358 and 11.359 when \
    their last day is a weekend or holiday: the three years, the 180 days after a rejection, and \
    the time to present a claim by the date the notice specifies?"
  assumed := "Yes for the functions ending in `On`: § 1.051 applies chapter 311, and a period \
    ending 'before' a day has the day before as its last day. The case law has not been searched \
    for this."

theorem lateNoticeDate_settled : Settled lateNoticeDate := sorry
theorem periodsEndingOnAWeekend_settled : Settled periodsEndingOnAWeekend := sorry
theorem beforeOrNotLaterThan_settled : Settled beforeOrNotLaterThan := sorry

def beforeBothMeansEarlier_statute : StatuteAnswer beforeBothMeansEarlier where
  citation := "Tex. Bus. Orgs. Code § 11.359(b)(2)"
  code := .BO
  sect := "11.359"
  words := "fails to bring an action on a claim rejected under Section 11.358(e) before: (A) the 180th \
    day after the date the notice rejecting the claim was mailed to the person; and (B) the \
    third anniversary of the effective date of the entity's termination."
  holding := "Before the earlier. The action must be before (A) and also before (B). § 11.358(f)(3) \
    states both as limits, and subsection (b) only shortens the three-year period of (a), \
    which a before-the-later reading could not do."
  changed := false

theorem threeYearWordsLineUp_settled : Settled threeYearWordsLineUp := sorry
theorem mayBeExtinguished_settled : Settled mayBeExtinguished := sorry
theorem notifiedNeedsB_settled : Settled notifiedNeedsB := sorry

end CaseLaw

end TxLaw.Rules.BO.TerminatedEntityClaims
