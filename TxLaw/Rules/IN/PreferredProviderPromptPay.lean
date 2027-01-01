import TxLaw.Rules.Core

/-!
# Insurance Code §§ 1301.103, 1301.137: preferred provider clean claims

Written from the official text as downloaded (current through 2025), in three
passes: the facts the sections ask about, the text clause by clause, and what
follows from it.

Modelled: the 45-day (nonelectronic) and 30-day (electronic) deadline of
§ 1301.103, moved by an attachment request to the treating provider that meets
§ 1301.1054(a)'s terms, under (b) (a request to anyone else, § 1301.1054(d), moves
nothing); Government Code § 311.014(b), which carries the last day of those periods
past a weekend or holiday, when the day of receipt is given (`Claim.received`); the late
payment penalties of § 1301.137(a)–(c), the underpayment penalties of (d)–(g),
the two excuses of (h), (i), the split of the penalty under (l), and the
two-percent trigger and $1,000 daily cap of (k).

Days are whole days counted from day `0`, the day the insurer receives the
clean claim; "the 45th day after" that date is day `45` (Government Code
§ 311.014(a), made applicable by Insurance Code § 30.002). Money is in cents.

What the text leaves open is stated, not settled quietly:
* "the difference between the billed charges ... and the contracted rate" is
  silent when the billed charges are below the contracted rate
  (`difference_reading_matters`);
* (l) sends only interest "computed under Subsection (c)" to the risk pool, so
  read literally a non-institutional provider keeps the interest under (f)
  (`l_literal_reading_f_interest`);
* (k) tests "more than two percent of clean claims" but has the commissioner
  compute two compliance percentages; the overall and the per-category tests
  give different answers (`k_two_answers`).
Choices are marked "**A choice:**" where they are made.

Not modelled: what makes a claim clean (§ 1301.131); when a claim is received
(§ 1301.1021); pharmacy claims (§ 1301.104), which set payment periods after
adjudication rather than a determination deadline; audited claims
(§§ 1301.105–1301.1052); the written notices of § 1301.103(1)–(3) beyond the
deadline; § 311.014(b) for the days of (h)(2) and for the edges of the windows of
§ 1301.137(b), (c), (e) and (f), which are counted from the determination date; a claim
never paid; (j) (the explanation of payment statement); the administrative
penalty process of chapter 84. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.IN.PreferredProviderPromptPay

/-! ## 1. Types -/

/-- How the clean claim reached the insurer. § 1301.103 -/
inductive Format where
  | nonelectronic | electronic
  deriving DecidableEq, Repr

/-- Who submitted the claim. § 1301.137(k), (l) -/
inductive Provider where
  | institutional | other
  deriving DecidableEq, Repr

/-- A request for an attachment. Days are counted from receipt of the clean claim. -/
structure Attachment where
  /-- § 1301.1054(a): the day the insurer requested the attachment in writing. -/
  requestedOn : Nat
  /-- § 1301.1054(b): the day the insurer received the attachment. -/
  receivedOn : Nat
  /-- § 1301.1054(a): the request went to "a treating preferred provider". If it
  went to "a person other than the preferred provider who submitted the claim",
  § 1301.1054(d) applies: "The insurer may not withhold payment pending receipt". -/
  toTreatingProvider : Bool := true
  /-- § 1301.1054(a): the attachment requested "is relevant and necessary for
  clarification of the claim". -/
  relevantAndNecessary : Bool := true
  /-- § 1301.1054(a): the request does "describe with specificity the clinical
  information requested". -/
  describesWithSpecificity : Bool := true
  /-- § 1301.1054(a): the request does "relate only to information the insurer can
  demonstrate is specific to the claim or the claim's related episode of care". -/
  claimSpecificOnly : Bool := true
  deriving DecidableEq, Repr

/-- The clean claim. -/
structure Claim where
  /-- § 1301.103: "nonelectronic format" or "electronically submitted". -/
  format : Format := .nonelectronic
  /-- § 1301.137(a)(1), (b)(1), (g): "the billed charges, as submitted on the claim". -/
  billed : Cents
  /-- § 1301.137(a), (d), (g): the contracted rate owed on the claim. -/
  contracted : Cents
  /-- § 1301.1054: an attachment request, if any. -/
  attachment : Option Attachment := none
  /-- § 1301.137(k), (l): institutional provider or not. -/
  provider : Provider := .other
  /-- Government Code § 311.014(b): the calendar day the insurer received the clean
  claim, day `0`. `none`: every period is left at its stated count of days. -/
  received : Option Day := none
  /-- § 311.014(b): the days that are a "legal holiday". -/
  holidays : List Day := []
  deriving DecidableEq, Repr

/-- When the money came. -/
structure Payment where
  /-- § 1301.137(a)–(c): the day the claim was paid; for (d)–(f), the day the
  balance of the contracted rate was paid. -/
  paidOn : Nat
  /-- § 1301.137(c), (f): the day "the claim and the penalty are paid in full",
  where interest stops. -/
  inFullOn : Nat
  deriving DecidableEq, Repr

/-- The provider's notice of an underpayment. § 1301.137(h)(2) -/
structure Notice where
  /-- (h)(2)(A): the day the provider notified the insurer. -/
  givenOn : Nat
  /-- (h)(2)(B): the day the insurer received the notice. -/
  receivedOn : Nat
  deriving DecidableEq, Repr

/-- The facts behind the two excuses of § 1301.137(h). -/
structure Excuse where
  /-- (h)(1): the failure to pay "is a result of a catastrophic event". -/
  catastrophe : Bool := false
  /-- (h)(1)(A): the commissioner published a notice allowing an extension. -/
  commissionerNotice : Bool := false
  /-- (h)(1)(B): the department approved the insurer's request for an extension. -/
  departmentApproval : Bool := false
  /-- (h)(2)(A): the day the provider received the underpayment. -/
  underpaymentReceivedOn : Nat := 0
  /-- (h)(2)(A)–(B): the provider's notice of the underpayment, if any. -/
  notice : Option Notice := none
  deriving DecidableEq, Repr

/-- Claim counts for § 1301.137(k), split as its last sentence splits them. All
counts are of "paid claims, other than claims that have been paid under Section
1301.105", the population (k)'s last sentence tells the commissioner to consider. -/
structure Tally where
  /-- (k): paid institutional provider claims processed in violation. -/
  instViolations : Nat
  /-- (k): paid institutional provider claims (not paid under § 1301.105). -/
  instClaims : Nat
  /-- (k): paid physician and other provider claims processed in violation. -/
  otherViolations : Nat
  /-- (k): paid physician and other provider claims (not paid under § 1301.105). -/
  otherClaims : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 1301.103: "not later than the 45th day after the date an insurer receives
a clean claim ... in a nonelectronic format or the 30th day after ... that is
electronically submitted". -/
def s103 : Format → Nat
  | .nonelectronic => 45
  | .electronic => 30

/-- Government Code § 311.014(b), applied by Insurance Code § 30.002: "If the last
day of any period is a Saturday, Sunday, or legal holiday, the period is extended
to include the next day that is not" one of those. The last day, counted from
receipt, of a period stated to end on day `n`; `n` itself if the day of receipt is
not given. -/
def s311014b (c : Claim) (n : Nat) : Nat :=
  match c.received with
  | none => n
  | some r =>
    daysBetween r ((r.plus n).rollPast fun d => isWeekend d || c.holidays.contains d)

/-- § 1301.1054(a): a request to "a treating preferred provider" for an attachment
"relevant and necessary for clarification of the claim", which must "describe with
specificity the clinical information requested and relate only to" claim-specific
information, made "not later than the 30th calendar day after the date the insurer
receives a clean claim" (`last` is that day, after § 311.014(b)). **A choice:**
§ 311.014(b) reaches this 30th "calendar day" too; see
`CaseLaw.determinationDateOnAWeekend`. **A choice:** a
request that does not meet these terms is not one "under Subsection (a)". A request
under (d) is not one; (d) forbids withholding payment for it. -/
def s1054a (r : Attachment) (last : Nat := 30) : Bool :=
  r.toTreatingProvider && r.relevantAndNecessary && r.describesWithSpecificity
    && r.claimSpecificOnly && r.requestedOn ≤ last

/-- § 1301.1054(b): determine payability "on or before the later of the 15th
day after the date the insurer receives the requested attachment or the latest
date ... under Section 1301.103". -/
def s1054b (f : Format) (r : Attachment) : Nat := max (r.receivedOn + 15) (s103 f)

/-- The day the insurer must determine and pay (§ 1301.103, "Except as provided
by ... 1301.1054"). **A choice:** a request made after day 30 (as § 311.014(b)
extends it) is not one made "under Subsection (a)", so it does not move the deadline. **A choice:** the day to
which § 311.014(b) extends the period is "the date the insurer is required to make
a determination", from which § 1301.137 counts; see
`CaseLaw.determinationDateOnAWeekend`. § 1301.1053 says investigation and
coordination of payment extend nothing. -/
def deadline (c : Claim) : Nat :=
  s311014b c <| match c.attachment with
    | some r => if s1054a r (s311014b c 30) then s1054b c.format r else s103 c.format
    | none => s103 c.format

/-- § 1301.137(a)(1), (b)(1): "the difference between the billed charges, as
submitted on the claim, and the contracted rate". **A choice:** billed charges
minus contracted rate, and zero if that is negative, following (g)'s "billed
charges ... minus the contracted rate". See `difference_reading_matters`. -/
def diff (c : Claim) : Cents := c.billed - c.contracted

/-- The other reading of "the difference between": its size, whichever is larger. -/
def absDiff (c : Claim) : Cents :=
  if c.billed ≤ c.contracted then c.contracted - c.billed else c.billed - c.contracted

/-- (a)(1): "50 percent of the difference". **A choice:** half a cent is dropped. -/
def a1 (c : Claim) : Cents := diff c / 2

/-- (a)(2): "$100,000". -/
def a2 : Cents := 100_000_00

/-- (a): "a penalty in the amount of the lesser of" (a)(1) and (a)(2). -/
def a (c : Claim) : Cents := min (a1 c) a2

/-- (b)(1): "100 percent of the difference". -/
def b1 (c : Claim) : Cents := diff c

/-- (b)(2): "$200,000". -/
def b2 : Cents := 200_000_00

/-- (b): the lesser of (b)(1) and (b)(2). -/
def b (c : Claim) : Cents := min (b1 c) b2

/-- "18 percent annual interest on that amount" for `days` days. **A choice:**
simple interest on a 365-day year, the fraction of a cent dropped; the text
names neither compounding nor a day count. -/
def interest18 (amount days : Nat) : Cents := amount * 18 * days / 36500

/-- (c): interest on the (b) penalty "beginning on the date the insurer was
required to pay the claim and ending on the date the claim and the penalty are
paid in full". **A choice:** the date the insurer "was required to pay" is
taken to be `deadline c`. Under § 1301.103 the two dates coincide ("shall make
a determination ... and ... pay"); § 1301.1054(b) sets only a determination
date and says nothing of payment. -/
def cInterest (c : Claim) (p : Payment) : Cents := interest18 (b c) (p.inFullOn - deadline c)

/-- (a): the insurer "does not ... pay the claim on or before the date the
insurer is required to make a determination". -/
def aLate (dl paidOn : Nat) : Bool := dl < paidOn

/-- (b): "paid on or after the 46th day and before the 91st day after the date
the insurer is required to make a determination". -/
def bWindow (dl paidOn : Nat) : Bool := dl + 46 ≤ paidOn && paidOn < dl + 91

/-- (c): "paid on or after the 91st day after" that date. -/
def cWindow (dl paidOn : Nat) : Bool := dl + 91 ≤ paidOn

/-- The shape (a)–(c) and (d)–(f) share: nothing if paid on time; the lower
amount (`lo`) if late; the higher (`hi`) from the 46th day after the deadline;
the higher plus interest (`int`) from the 91st. **A choice:** (b) and (c)
replace (a)'s amount rather than add to it, since (a) and (d) open "Except as
provided by this section", and (c) and (f) are stated as a penalty "computed
under Subsection (b)" or "(e)" plus interest. -/
def tiered (dl paidOn : Nat) (lo hi int : Cents) : Cents :=
  if cWindow dl paidOn then hi + int
  else if bWindow dl paidOn then hi
  else if aLate dl paidOn then lo
  else 0

/-- § 1301.137(a)–(c) for a claim not paid on time. -/
def latePenalty (c : Claim) (p : Payment) : Cents :=
  tiered (deadline c) p.paidOn (a c) (b c) (cInterest c p)

/-- (g): "the underpaid amount is computed on the ratio of the amount underpaid
on the contracted rate to the contracted rate as applied to an amount equal to
the billed charges ... minus the contracted rate". `paidTimely` is what was
paid on time. **A choice:** multiply first, then divide, dropping the fraction
of a cent. -/
def g (c : Claim) (paidTimely : Cents) : Cents :=
  (c.contracted - paidTimely) * diff c / c.contracted

/-- (d): the insurer "pays only a portion of the amount of the claim on or
before the date ... and pays the balance of the contracted rate owed for the
claim after that date". -/
def dApplies (c : Claim) (paidTimely : Cents) (p : Payment) : Bool :=
  0 < paidTimely && paidTimely < c.contracted && deadline c < p.paidOn

/-- (d)(1): "50 percent of the underpaid amount"; half a cent is dropped. -/
def d1 (c : Claim) (paidTimely : Cents) : Cents := g c paidTimely / 2

/-- (d)(2): "$100,000". -/
def d2 : Cents := 100_000_00

/-- (d): the lesser of (d)(1) and (d)(2). -/
def d (c : Claim) (paidTimely : Cents) : Cents := min (d1 c paidTimely) d2

/-- (e)(1): "100 percent of the underpaid amount". -/
def e1 (c : Claim) (paidTimely : Cents) : Cents := g c paidTimely

/-- (e)(2): "$200,000". -/
def e2 : Cents := 200_000_00

/-- (e): the lesser of (e)(1) and (e)(2). -/
def e (c : Claim) (paidTimely : Cents) : Cents := min (e1 c paidTimely) e2

/-- (f): "18 percent annual interest on that amount", over the period (c) uses,
whose words (f) repeats. **A choice:** the same one as `cInterest`. -/
def fInterest (c : Claim) (paidTimely : Cents) (p : Payment) : Cents :=
  interest18 (e c paidTimely) (p.inFullOn - deadline c)

/-- (d)–(f) for the balance of an underpaid claim, using the windows of
(a)–(c), whose words (e) and (f) repeat for "the balance of the claim". -/
def underPenalty (c : Claim) (paidTimely : Cents) (p : Payment) : Cents :=
  tiered (deadline c) p.paidOn (d c paidTimely) (e c paidTimely) (fInterest c paidTimely p)

/-- (h)(1): the failure is "a result of a catastrophic event" and (A) the
commissioner published a notice or (B) the department approved an extension. -/
def h1 (x : Excuse) : Bool := x.catastrophe && (x.commissionerNotice || x.departmentApproval)

/-- (h)(2): for a claim "paid ... but for less than the contracted rate", (A)
the provider notifies "after the 270th day after the date the underpayment was
received" and (B) the insurer pays the balance "on or before the 30th day after
the date the insurer receives the notice". -/
def h2 (x : Excuse) (balancePaidOn : Nat) : Bool :=
  match x.notice with
  | some n => x.underpaymentReceivedOn + 270 < n.givenOn && balancePaidOn ≤ n.receivedOn + 30
  | none => false

/-- The penalty under (a)–(c), after (h)(1). (h)(2) concerns only underpaid claims. -/
def penaltyNonpayment (c : Claim) (x : Excuse) (p : Payment) : Cents :=
  if h1 x then 0 else latePenalty c p

/-- The penalty under (d)–(f), when (d) applies, after (h)(1) and (h)(2). -/
def penaltyUnderpayment (c : Claim) (x : Excuse) (paidTimely : Cents) (p : Payment) : Cents :=
  if !dApplies c paidTimely p || h1 x || h2 x p.paidOn then 0 else underPenalty c paidTimely p

/-- (i): "Subsection (h) does not relieve the insurer of the obligation to pay
the remaining unpaid contracted rate". What is owed on the balance of an
underpaid claim: the balance, plus any penalty. -/
def i (c : Claim) (x : Excuse) (paidTimely : Cents) (p : Payment) : Cents :=
  (c.contracted - paidTimely) + penaltyUnderpayment c x paidTimely p

/-- (l) for a penalty under (a)–(c): (to the provider, to the risk pool).
Non-institutional: "the entire penalty to the preferred provider, except for
any interest computed under Subsection (c)". Institutional: "50 percent ...
including interest" to each. **A choice:** an odd cent goes to the pool. -/
def lNonpayment (k : Provider) (penalty interest : Cents) : Cents × Cents :=
  match k with
  | .other => (penalty, interest)
  | .institutional =>
    let t := penalty + interest
    (t / 2, t - t / 2)

/-- (l) for a penalty under (d)–(f). The exception for a non-institutional
provider names only "interest computed under Subsection (c)". **A choice:** the
literal reading, so interest under (f) stays with the provider; see
`l_literal_reading_f_interest` and `CaseLaw.fInterestRecipient`. -/
def lUnderpayment (k : Provider) (penalty interest : Cents) : Cents × Cents :=
  match k with
  | .other => (penalty + interest, 0)
  | .institutional =>
    let t := penalty + interest
    (t / 2, t - t / 2)

/-- (k): violations "in processing more than two percent of clean claims". -/
def kOver2 (violations claims : Nat) : Bool := 2 * claims < 100 * violations

/-- (k): the administrative penalty "may not exceed $1,000 for each claim that
remains unpaid", for each day it is imposed. -/
def kDailyCap (unpaidClaims : Nat) : Cents := unpaidClaims * 1_000_00

/-- (k), one reading: two percent of all clean claims together. -/
def kOverall (t : Tally) : Bool :=
  kOver2 (t.instViolations + t.otherViolations) (t.instClaims + t.otherClaims)

/-- (k), the other reading: two percent within either of the two "compliance
percentage[s]" the commissioner must compute. -/
def kPerCategory (t : Tally) : Bool :=
  kOver2 t.instViolations t.instClaims || kOver2 t.otherViolations t.otherClaims

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.IN, "1301.103"), (.IN, "1301.137"), (.IN, "1301.101"), (.IN, "1301.102"),
   (.IN, "1301.1021"), (.IN, "1301.104"), (.IN, "1301.105"), (.IN, "1301.1051"),
   (.IN, "1301.1053"), (.IN, "1301.1054"), (.IN, "1301.131"), (.IN, "30.002"),
   (.GV, "311.014")]

/-- `omega` does not look through the `Cents` abbreviation; this unfolds it first. -/
local macro "omega_cents" : tactic => `(tactic| ((try unfold Cents at *); omega))

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- The windows of (a), (b) and (c) leave no gap and do not overlap: a late
payment falls in exactly one of "late but before day 46" (a), (b) or (c), and
(b) and (c) only ever reach late payments. -/
theorem windows_partition (dl t : Nat) :
    (bWindow dl t = true → aLate dl t = true) ∧
    (cWindow dl t = true → aLate dl t = true) ∧
    ¬ (bWindow dl t = true ∧ cWindow dl t = true) ∧
    (aLate dl t = true → t < dl + 46 ∨ bWindow dl t = true ∨ cWindow dl t = true) := by
  simp only [aLate, bWindow, cWindow, Bool.and_eq_true, decide_eq_true_eq]
  omega_cents

/-- § 311.014(b) never shortens a period. -/
theorem le_s311014b (c : Claim) (n : Nat) : n ≤ s311014b c n := by
  unfold s311014b
  split
  · exact Nat.le_refl _
  · rename_i r _
    have := LawCore.Day.le_rollPast
      (fun d => isWeekend d || c.holidays.contains d) (r.plus n) 31
    simp only [Day.le_def, Day.plus, daysBetween] at *
    omega

/-- An attachment request never shortens the § 1301.103 deadline. -/
theorem attachment_never_shortens (c : Claim) : s103 c.format ≤ deadline c := by
  refine Nat.le_trans ?_ (le_s311014b _ _)
  unfold s1054b
  split
  · split
    · exact Nat.le_max_right _ _
    · exact Nat.le_refl _
  · exact Nat.le_refl _

/-- An electronic claim whose attachment is asked of the treating provider on
day 30 and arrives on day 31 must be decided by day 46: later than even a paper
claim's 45 days. The same request made of someone else (§ 1301.1054(d)) leaves
the 30-day deadline where it was. -/
example :
    deadline { format := .electronic, billed := 0, contracted := 0,
               attachment := some { requestedOn := 30, receivedOn := 31 } } = 46 ∧
    deadline { format := .electronic, billed := 0, contracted := 0,
               attachment := some { requestedOn := 30, receivedOn := 31,
                                    toTreatingProvider := false } } = 30 := by decide

/-- Both caps start to bind at the same point: a billed-over-contracted
difference of $200,000. Below it neither cap matters; from it on both do. -/
theorem caps_bind_at_same_difference (c : Claim) :
    (a c = a2 ↔ 200_000_00 ≤ diff c) ∧ (b c = b2 ↔ 200_000_00 ≤ diff c) := by
  simp only [a, a1, a2, b, b1, b2]
  omega_cents

/-- The (b) penalty is twice the (a) penalty, give or take the dropped half cent. -/
theorem b_is_twice_a (c : Claim) : 2 * a c ≤ b c ∧ b c ≤ 2 * a c + 1 := by
  simp only [a, a1, a2, b, b1, b2]
  omega_cents

/-- Interest grows with the days it runs. -/
theorem interest18_mono (amt s t : Nat) (h : s ≤ t) : interest18 amt s ≤ interest18 amt t :=
  Nat.div_le_div_right (Nat.mul_le_mul_left _ h)

/-- Paying later never lowers a tiered penalty, if the late amount is at most
the higher one and interest does not shrink. -/
theorem tiered_mono (dl t t' lo hi int int' : Nat) (h : t ≤ t') (hlh : lo ≤ hi)
    (hint : int ≤ int') : tiered dl t lo hi int ≤ tiered dl t' lo hi int' := by
  unfold tiered
  simp only [aLate, bWindow, cWindow, Bool.and_eq_true, decide_eq_true_eq]
  repeat' split
  all_goals omega_cents

/-- A tiered penalty with smaller amounts is smaller. -/
theorem tiered_le (dl t lo hi int lo' hi' int' : Nat) (h1 : lo' ≤ lo) (h2 : hi' ≤ hi)
    (h3 : int' ≤ int) : tiered dl t lo' hi' int' ≤ tiered dl t lo hi int := by
  unfold tiered
  repeat' split
  all_goals omega_cents

/-- **Penalties are monotone in lateness.** Paying later (claim and penalty
paid the same day) never lowers the penalty under (a)–(c). -/
theorem latePenalty_monotone (c : Claim) (t t' : Nat) (h : t ≤ t') :
    latePenalty c ⟨t, t⟩ ≤ latePenalty c ⟨t', t'⟩ := by
  have hab : a c ≤ b c := by have := b_is_twice_a c; omega_cents
  have hi := interest18_mono (b c) (t - deadline c) (t' - deadline c) (Nat.sub_le_sub_right h _)
  exact tiered_mono _ _ _ _ _ _ _ h hab hi

/-- (g) agrees with (a): with nothing paid on time, the "underpaid amount" is
the whole difference, so the (d) and (e) amounts are those of (a) and (b). -/
theorem g_nothing_paid (c : Claim) (h : 0 < c.contracted) :
    g c 0 = diff c ∧ d c 0 = a c ∧ e c 0 = b c := by
  have : g c 0 = diff c := by
    simp only [g, Nat.sub_zero]
    exact Nat.mul_div_cancel_left _ h
  refine ⟨this, ?_, ?_⟩ <;> simp [d, d1, a, a1, d2, a2, e, e1, e2, b, b1, b2, this]

/-- The underpaid amount never exceeds the whole difference. -/
theorem g_le_diff (c : Claim) (paidTimely : Cents) : g c paidTimely ≤ diff c := by
  unfold g
  apply Nat.div_le_of_le_mul
  exact Nat.mul_le_mul_right _ (Nat.sub_le _ _)

/-- **Paying part on time never costs more.** For the same day of payment, the
penalty on an underpaid balance under (d)–(f) is at most the penalty under
(a)–(c) had nothing been paid on time. -/
theorem underpayment_le_nonpayment (c : Claim) (paidTimely : Cents) (p : Payment) :
    underPenalty c paidTimely p ≤ latePenalty c p := by
  have hg := g_le_diff c paidTimely
  have hd : d c paidTimely ≤ a c := by
    simp only [d, d1, d2, a, a1, a2]; omega_cents
  have he : e c paidTimely ≤ b c := by
    simp only [e, e1, e2, b, b1, b2]; omega_cents
  have hi : fInterest c paidTimely p ≤ cInterest c p :=
    Nat.div_le_div_right (Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ he))
  exact tiered_le _ _ _ _ _ _ _ _ hd he hi

/-- **The day-91 cliff.** Interest under (c) runs from the deadline, not from
day 91, so one more day turns a $200,000 penalty into $208,975.34. -/
theorem cliff_at_91 :
    let c : Claim := { billed := 500_000_00, contracted := 100_000_00 }
    latePenalty c ⟨45 + 90, 45 + 90⟩ = 200_000_00 ∧
    latePenalty c ⟨45 + 91, 45 + 91⟩ = 208_975_34 := by
  simp [latePenalty, tiered, cInterest, interest18, deadline, s311014b, s103, bWindow, cWindow,
    b, b1, b2, diff]

/-- **The text is silent when billed charges are below the contracted rate.**
"The difference between" $50 billed and a $100 contracted rate is $50 on one
reading and nothing on the other. A payment 100 days late carries no penalty
on the reading this file takes, and $50 plus $2.46 of (c) interest on the
other: the same (a)–(c) machinery fed `absDiff` instead of `diff`. -/
theorem difference_reading_matters :
    ∃ c : Claim, diff c = 0 ∧ absDiff c = 50_00 ∧ latePenalty c ⟨145, 145⟩ = 0 ∧
      tiered (deadline c) 145 (min (absDiff c / 2) a2) (min (absDiff c) b2)
        (interest18 (min (absDiff c) b2) (145 - deadline c)) = 50_00 + 2_46 :=
  ⟨{ billed := 50_00, contracted := 100_00 }, by decide⟩

/-- **What the literal reading of (l) costs the risk pool.** This records the
consequence of the choice in `lUnderpayment`, not a property derived from the
text. For a non-institutional provider, a claim never paid on time and then paid
on day 136 sends $8,975.34 of (c) interest to the pool. A claim with half its
contracted rate paid on time and the balance paid that same day is a genuine
(d)–(f) case, and its (f) interest, which is not zero, all stays with the provider. -/
theorem l_literal_reading_f_interest :
    let c : Claim := { billed := 500_000_00, contracted := 100_000_00 }
    let p : Payment := ⟨136, 136⟩
    (lNonpayment c.provider (b c) (cInterest c p)).2 = 8_975_34 ∧
    dApplies c 50_000_00 p = true ∧
    cWindow (deadline c) p.paidOn = true ∧
    0 < fInterest c 50_000_00 p ∧
    (lUnderpayment c.provider (e c 50_000_00) (fInterest c 50_000_00 p)).2 = 0 := by
  simp [lNonpayment, lUnderpayment, cInterest, fInterest, interest18, deadline, s311014b, s103,
    b, b1, b2, e, e1, e2, g, diff, dApplies, cWindow]

/-- (l) moves money between provider and pool; it never changes what the
insurer pays in all. -/
theorem l_only_divides (k : Provider) (pen int : Cents) :
    (lNonpayment k pen int).1 + (lNonpayment k pen int).2 = pen + int ∧
    (lUnderpayment k pen int).1 + (lUnderpayment k pen int).2 = pen + int := by
  cases k <;> simp [lNonpayment, lUnderpayment] <;> omega_cents

/-- **(h)(2) draws a line at 270 days.** A provider underpaid on day 40 whose
balance is paid 30 days after its notice: notice on day 311 (the 271st day
after the underpayment) excuses the penalty; notice on day 310 does not, and
the penalty with (f) interest is owed. Either way (i) keeps the $500 balance owed. -/
theorem h2_line_at_270 :
    let c : Claim := { billed := 2_000_00, contracted := 1_000_00 }
    let late : Excuse := { underpaymentReceivedOn := 40, notice := some ⟨311, 311⟩ }
    let prompt : Excuse := { underpaymentReceivedOn := 40, notice := some ⟨310, 310⟩ }
    penaltyUnderpayment c late 500_00 ⟨341, 341⟩ = 0 ∧
    penaltyUnderpayment c prompt 500_00 ⟨340, 340⟩ = 500_00 + 72_73 ∧
    i c late 500_00 ⟨341, 341⟩ = 500_00 := by
  decide

/-- (h)(1) needs both the catastrophe and the commissioner's notice or the
department's approval; a catastrophe alone excuses nothing. -/
example : penaltyNonpayment { billed := 2_000_00, contracted := 1_000_00 }
    { catastrophe := true } ⟨50, 50⟩ = 500_00 ∧
  penaltyNonpayment { billed := 2_000_00, contracted := 1_000_00 }
    { catastrophe := true, departmentApproval := true } ⟨50, 50⟩ = 0 := by decide

/-- "More than two percent": exactly two percent is not enough. -/
example : kOver2 2 100 = false ∧ kOver2 3 100 = true := by decide

/-- The per-category reading of (k) is the wider one: an insurer over two
percent overall is over two percent in at least one category. -/
theorem k_overall_implies_per_category (t : Tally) (h : kOverall t = true) :
    kPerCategory t = true := by
  simp only [kOverall, kPerCategory, kOver2, Bool.or_eq_true, decide_eq_true_eq] at *
  omega_cents

/-- **(k) gives two answers.** Three of 100 institutional claims mishandled and
none of 900 others: three percent in one compliance percentage, 0.3 percent
overall. -/
theorem k_two_answers :
    ∃ t : Tally, kPerCategory t = true ∧ kOverall t = false :=
  ⟨⟨3, 100, 0, 900⟩, by decide⟩

/-- Worked case: a paper claim, $3,000 billed, $1,000 contracted. Paid on day 46
(one day late): 50% of $2,000. Paid on day 91 (46 days late): 100%. Half the
contracted rate paid on time and the rest on day 46: (g) gives $1,000, (d) half. -/
example :
    let c : Claim := { billed := 3_000_00, contracted := 1_000_00 }
    latePenalty c ⟨46, 46⟩ = 1_000_00 ∧ latePenalty c ⟨91, 91⟩ = 2_000_00 ∧
    underPenalty c 500_00 ⟨46, 46⟩ = 500_00 := by decide

/-- A request on day 30 that does not specify the clinical information ("all patient
records") is not one under (a): the deadline stays day 45, and payment on day 60
owes the (a) penalty. The same for one not limited to the claim, or not needed to
clarify it. -/
example :
    let r : Attachment := { requestedOn := 30, receivedOn := 60 }
    let c (r : Attachment) : Claim :=
      { billed := 3_000_00, contracted := 1_000_00, attachment := some r }
    deadline (c r) = 75 ∧
    deadline (c { r with describesWithSpecificity := false }) = 45 ∧
    deadline (c { r with claimSpecificOnly := false }) = 45 ∧
    deadline (c { r with relevantAndNecessary := false }) = 45 ∧
    latePenalty (c { r with describesWithSpecificity := false }) ⟨60, 60⟩ = 1_000_00 := by
  decide

/-- § 311.014(b): received Wednesday January 8, 2025, day 45 is Saturday February 22,
so payment on Monday the 24th (day 47) is on time and on day 48 is late. A holiday on
that Monday carries the date to day 48. -/
example :
    let c : Claim :=
      { billed := 3_000_00, contracted := 1_000_00, received := some (date 2025 1 8) }
    deadline c = 47 ∧ latePenalty c ⟨47, 47⟩ = 0 ∧ latePenalty c ⟨48, 48⟩ = 1_000_00 ∧
    deadline { c with holidays := [date 2025 2 24] } = 48 := by decide

/-- § 311.014(b) on the 30 days of § 1301.1054(a) and the 15 of (b): received
Thursday January 9, 2025, day 30 is a Saturday, so a request on Monday (day 32) is in
time; the attachment arrives on day 44 and day 59, a Sunday, moves to day 60. -/
example :
    deadline { billed := 0, contracted := 0, received := some (date 2025 1 9),
               attachment := some { requestedOn := 32, receivedOn := 44 } } = 60 := by decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle, recorded as an `OpenQuestion` (see `TxLaw.Rules.Core`). -/

namespace CaseLaw

/-- `difference_reading_matters`. -/
def negativeDifference : OpenQuestion where
  sections := [(.IN, "1301.137")]
  question := "Under § 1301.137(a)(1) and (b)(1), when the billed charges are less than the \
    contracted rate, is 'the difference' between them zero or its absolute size?"
  assumed := "Zero: billed charges minus contracted rate, floored at zero (`diff`)."

/-- `l_literal_reading_f_interest`. -/
def fInterestRecipient : OpenQuestion where
  sections := [(.IN, "1301.137")]
  question := "Under § 1301.137(l), is interest computed under Subsection (f) on a \
    non-institutional provider's claim paid to the provider or to the risk pool?"
  assumed := "To the provider: (l) excepts only interest computed under Subsection (c)."

/-- `k_two_answers`. -/
def twoPercentBase : OpenQuestion where
  sections := [(.IN, "1301.137")]
  question := "Under § 1301.137(k), is 'more than two percent of clean claims' measured over \
    all claims or within each of the two compliance percentages?"
  assumed := "Both are given (`kOverall`, `kPerCategory`); neither is chosen."

/-- `s1054a`, `deadline`, and everything computed from `deadline`. -/
def lateAttachmentRequest : OpenQuestion where
  sections := [(.IN, "1301.1054"), (.IN, "1301.103")]
  question := "Does an attachment request made after the 30th day of § 1301.1054(a), one \
    that does not meet (a)'s terms of relevance, necessity and specificity, or a request \
    under (d) to someone other than the treating provider, extend the determination date \
    under § 1301.1054(b)?"
  assumed := "No: only a timely request to the treating provider that meets (a)'s terms \
    moves the deadline (`s1054a`, `deadline`)."

/-- `s311014b`, `s1054a`, `deadline`, and everything computed from `deadline`. -/
def determinationDateOnAWeekend : OpenQuestion where
  sections := [(.IN, "1301.103"), (.IN, "1301.1054"), (.IN, "1301.137"), (.IN, "30.002"),
    (.GV, "311.014")]
  question := "When the last day under § 1301.103 or § 1301.1054 is a weekend or legal \
    holiday, is the day to which Gov't Code § 311.014(b) extends it 'the date the insurer \
    is required to make a determination', from which § 1301.137's windows and interest \
    are counted? And does § 311.014(b) likewise extend the '30th calendar day' for an \
    attachment request under § 1301.1054(a)?"
  assumed := "Yes to both (`deadline`, when `Claim.received` is given). The case law has \
    not been searched for this."

/-- `tiered`, `latePenalty`, `underPenalty`. -/
def penaltiesReplace : OpenQuestion where
  sections := [(.IN, "1301.137")]
  question := "For a claim paid in the windows of § 1301.137(b)/(c) or (e)/(f), is that \
    penalty owed in place of the (a) or (d) penalty, or in addition to it?"
  assumed := "In place of it (`tiered`)."

/-- `cInterest`, `fInterest`. -/
def interestStartDate : OpenQuestion where
  sections := [(.IN, "1301.137"), (.IN, "1301.1054")]
  question := "Under § 1301.137(c) and (f), is 'the date the insurer was required to pay the \
    claim' the determination date, including one extended by § 1301.1054(b)?"
  assumed := "Yes: interest runs from `deadline` (`cInterest`, `fInterest`)."

/-- `interest18`, hence `cInterest`, `fInterest`. -/
def interestMethod : OpenQuestion where
  sections := [(.IN, "1301.137")]
  question := "Is the '18 percent annual interest' of § 1301.137(c) and (f) simple or \
    compounded, and on what day count?"
  assumed := "Simple interest on a 365-day year, fractions of a cent dropped (`interest18`)."

theorem negativeDifference_settled : Settled negativeDifference := sorry

def fInterestRecipient_statute : StatuteAnswer fInterestRecipient where
  citation := "Tex. Ins. Code § 1301.137(l)"
  code := .IN
  sect := "1301.137"
  words := "the insurer shall pay the entire penalty to the preferred provider, except for any \
    interest computed under Subsection (c), which shall be paid to the Texas Health Insurance \
    Risk Pool."
  holding := "For a non-institutional provider the only exception is interest computed under Subsection \
    (c). Interest under Subsection (f) is not that, so it goes to the provider with the rest \
    of the penalty. Subsection (l) governs notwithstanding any other provision of the section."
  changed := false

theorem twoPercentBase_settled : Settled twoPercentBase := sorry
theorem lateAttachmentRequest_settled : Settled lateAttachmentRequest := sorry
theorem determinationDateOnAWeekend_settled : Settled determinationDateOnAWeekend := sorry

def penaltiesReplace_statute : StatuteAnswer penaltiesReplace where
  citation := "Tex. Ins. Code § 1301.137(a)-(f)"
  code := .IN
  sect := "1301.137"
  words := "Except as provided by this section, if a clean claim submitted to an insurer is payable \
    and the insurer does not determine under Subchapter C that the claim is payable and pay \
    the claim on or before the date the insurer is required to make a determination or \
    adjudication of the claim"
  holding := "In place of it. The (a) and (d) penalties apply \"[e]xcept as provided by this section\". \
    Subsections (b)-(c) and (e)-(f) provide otherwise for later payment, each stating a \
    complete penalty of its own: (b) and (e) set a higher penalty, and (c) and (f) add \
    interest to the penalty computed under (b) or (e), not (a) or (d). The later band's \
    penalty is owed instead of the earlier one, not on top of it."
  changed := false

theorem interestStartDate_settled : Settled interestStartDate := sorry
theorem interestMethod_settled : Settled interestMethod := sorry

end CaseLaw

end TxLaw.Rules.IN.PreferredProviderPromptPay
