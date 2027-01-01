import TxLaw.Rules.Core

/-!
# Business Organizations Code §§ 21.358, 21.359, 21.364, 21.365: shareholder quorum and vote thresholds

Written from the official text as downloaded (current through 2025; § 21.364
and § 21.365 as amended by S.B. 29, effective May 14, 2025).

* § 21.358: quorum is "the majority of the shares entitled to vote" present or
  represented; the certificate of formation may raise it, or lower it to "not
  less than one-third"; a quorum once present is not lost by withdrawal; a
  meeting without a quorum may adjourn by a majority of the shares present.
* § 21.359: directors are elected by a plurality of the votes cast at a meeting
  with a quorum, unless the certificate or bylaws choose one of three
  "not less than the majority" rules, measured against all shares entitled to
  vote, shares represented, or votes cast.
* § 21.364(a)–(e-1): the five fundamental actions; two-thirds of the outstanding
  shares entitled to vote; with class voting, two-thirds in each voting class and
  two-thirds of the shares "otherwise entitled to vote"; the amendments that
  require a separate class vote, and the (d)(1) exception for changing the number
  of authorized shares.
* § 21.365: the certificate may change a code-required portion to any portion
  "not less than the majority", may do the same for class votes, may require that
  all classes vote as one; a provision requiring more than a majority can be
  amended only by the same vote.

Also read: § 21.363 (the residual rule for other matters, to see what § 21.365(a)
does and does not reach), § 21.366 (votes per share), § 21.155 (board-established
series, named by § 21.364(d) and (g)).

Shares are counted one vote each (§ 21.366(a)); the counts here may be read as
votes where § 21.366(b) applies. A portion is either "the majority" (more than
half) or a fraction "at least n/d".

Readings recorded rather than taken silently:
* § 21.364(d)(1): an authorized-share change "may be" made "by the affirmative
  vote of the holders of a majority of the stock". § 21.364(b)'s two-thirds yields
  to what "this code" otherwise provides, and if (d)(1) only waived the class vote
  its majority clause would add nothing (two-thirds of the shares is always a
  majority), so the words are read as naming the vote that suffices (`approved`).
  **A choice:** in that case the certificate's own (d)(1) provision is taken to
  control its general class-vote grants and raised thresholds
  (`d1_certificate_provision_controls`). The majority covers only the number of
  authorized shares: an amendment that also changes anything else (the corporate
  name, say) takes the ordinary vote (`approved`, `changesElse`).
* § 21.359(b)(1) does not itself require a quorum; § 21.358(a) supplies one
  (`b1_alone_does_not_need_quorum`, `b1_meets_default_quorum`).
* § 21.358(a): **A choice:** the "shares entitled to vote at a meeting" are those
  with a vote on the action, pooled or as a class. A share with only a certificate
  class vote counts, except in a (d)(1) case, where that class vote is not applied
  (`meetingShares`).

Not modelled: § 21.364(f) and (g) (series that need no separate vote);
a certificate or bylaw provision displacing § 21.358(c) or (d);
"directly or indirectly" in § 21.365(c)–(d); cumulative voting (§§ 21.360–21.362);
election to more than one seat at once; proxies; written consents; a quorum
within a class (§ 21.358 names none); whether a matter is "properly brought".
`approved` tests the vote alone; `approvedAtMeeting` adds the quorum of
§ 21.358(a). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.BO.ShareholderVoteThresholds

/-! ## 1. Types -/

/-- A "specified portion" of some base of shares. -/
inductive Portion where
  /-- "the majority": more than half. -/
  | majority
  /-- "a specified portion": at least `num / den`. -/
  | frac (num den : Nat)
  deriving DecidableEq, Repr

/-- The fundamental actions. § 21.364(a)(1)–(5). -/
inductive Action where
  /-- (a)(1) an amendment of the certificate of formation -/
  | amendment
  /-- (a)(2) a voluntary winding up under Chapter 11 -/
  | windingUp
  /-- (a)(3) a revocation of a voluntary decision to wind up -/
  | revocation
  /-- (a)(4) a cancellation of an event requiring winding up -/
  | cancellation
  /-- (a)(5) a reinstatement under § 11.202 -/
  | reinstatement
  deriving DecidableEq, Repr

/-- What an amendment does to a class or series. § 21.364(d)(1)–(13), in order. -/
inductive Effect where
  | authorizedCount | parValue | exchangeReclassifyCancel | exchangeInto
  | changeRights | changeShares | newEqualOrSenior | increaseEqualOrSenior
  | elevateJunior | divideIntoSeries | limitPreemptiveOrCumulative
  | cancelAccruedDividends | closeCorporationProvisions
  deriving DecidableEq, Repr

/-- A class or series of shares and its vote on a fundamental action. -/
structure ShareClass where
  /-- Outstanding shares of the class. § 21.364(b)–(c) -/
  outstanding : Nat
  /-- Shares of the class voting for the action. -/
  votesFor : Nat := 0
  /-- Entitled to vote on the action other than as a class. § 21.364(b), (e-1) -/
  entitled : Bool := true
  /-- Entitled by the certificate to vote on the action as a class or series. § 21.364(c) -/
  asClassByCert : Bool := false
  /-- "Otherwise entitled to vote on each matter submitted to the shareholders
  generally", or the certificate so provides. § 21.364(c), second sentence -/
  votesGenerally : Bool := false
  /-- Every way the amendment affects this class that (d) lists; empty if none. § 21.364(d) -/
  effects : List Effect := []
  /-- The certificate, or an amendment described in (d)(1)(B)(i)–(iii), provides
  that authorized shares may be changed by a majority of the stock. § 21.364(d)(1) -/
  d1Provision : Bool := false
  /-- Authorized shares of the class after the amendment. § 21.364(d)(1) -/
  newAuthorized : Nat := 0
  deriving DecidableEq, Repr

/-- What the certificate of formation (and, where the text allows, the bylaws) provides. -/
structure Provisions where
  /-- Quorum. § 21.358(b): the certificate of formation only. -/
  quorum : Portion := .majority
  /-- How directors are elected. § 21.359(b): certificate or bylaws. -/
  election : Option (Nat × Portion) := none
  /-- A changed portion for a code-required vote of shares entitled to vote. § 21.365(a) -/
  fundamental : Option Portion := none
  /-- A changed portion for a code-required class vote. § 21.365(b)(1) -/
  classPortion : Option Portion := none
  /-- All classes vote as a single class. § 21.365(b)(2) -/
  singleClass : Bool := false
  deriving DecidableEq, Repr

/-- Votes in the election of one director. -/
structure Election where
  /-- Shares entitled to vote in the election of directors. § 21.359(b)(1) -/
  entitled : Nat
  /-- Of those, shares represented in person or by proxy. § 21.358(a), § 21.359(b)(2) -/
  represented : Nat
  /-- Votes cast. § 21.359(a), (b)(3) -/
  cast : Nat
  /-- Votes for this candidate. -/
  forCandidate : Nat
  /-- Votes for each rival for the same seat. § 21.359(a) -/
  rivals : List Nat := []
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Holders of `v` of a base of `b` shares make up the portion. "The majority"
is more than half; a fraction is "at least". -/
def Portion.met : Portion → Nat → Nat → Bool
  | .majority, v, b => b < 2 * v
  | .frac n d, v, b => n * b ≤ d * v

/-- "a specified portion, but not less than the majority" (§§ 21.359(b),
21.365(a)–(b)). **A choice:** a fraction must exceed one half, and must not
exceed the whole, since a "portion of the shares" larger than all of them could
never be met. -/
def Portion.notLessThanMajority : Portion → Bool
  | .majority => true
  | .frac n d => 0 < d && d < 2 * n && n ≤ d

/-- "a specified portion that is greater than the majority" (§ 21.358(b)(1),
§ 21.365(c)–(d)). The majority itself is not greater than the majority. -/
def Portion.aboveMajority : Portion → Bool
  | .majority => false
  | .frac n d => 0 < d && d < 2 * n && n ≤ d

/-- § 21.358(b)(1): "greater than the majority of the shares entitled to vote". -/
def s358b1 (q : Portion) : Bool := q.aboveMajority

/-- § 21.358(b)(2): "less than the majority but not less than one-third".
**A choice:** "at least one half" counts as less than the majority, since it is
met by exactly half, which is not a majority. -/
def s358b2 : Portion → Bool
  | .majority => false
  | .frac n d => 0 < d && 2 * n ≤ d && d ≤ 3 * n

/-- A quorum provision § 21.358 permits: (a)'s majority, or (b)(1) or (b)(2). -/
def quorumPermitted (q : Portion) : Bool := q == .majority || s358b1 q || s358b2 q

/-- § 21.358(a): "the holders of the majority of the shares entitled to vote …
that are present or represented by proxy … are a quorum". (a) applies "Subject to
Subsection (b)", so a provision (b) does not permit does not displace it. -/
def s358a (pr : Provisions) (represented entitled : Nat) : Bool :=
  (if quorumPermitted pr.quorum then pr.quorum else .majority).met represented entitled

/-- § 21.358(c): "after a quorum is present … the shareholders may conduct
business"; "The subsequent withdrawal … does not negate the presence of a
quorum." `counts` is the number of shares represented at successive moments of
the meeting, and the business is conducted at moment `k`: a quorum must have
been present at or before it. Not modelled: the opening "Unless provided by the
certificate of formation or bylaws". -/
def s358c (pr : Provisions) (entitled : Nat) (counts : List Nat) (k : Nat) : Bool :=
  (counts.take (k + 1)).any fun r => s358a pr r entitled

/-- § 21.358(d): "at a meeting at which a quorum is not present", the meeting may
adjourn "by a vote of the holders of the majority of the shares who are present
or represented". Only the vote is computed: the opening "Unless provided by the
certificate of formation or bylaws" and the absence of a quorum are not modelled. -/
def s358d (votesToAdjourn represented : Nat) : Bool :=
  Portion.majority.met votesToAdjourn represented

/-- § 21.359(a): "a plurality of the votes cast … at a meeting … at which a
quorum is present". In its ordinary meaning a plurality is more votes than any
rival, so a tie elects no one; and a candidate with no votes has no plurality. -/
def s359a (quorum : Bool) (e : Election) : Bool :=
  quorum && 0 < e.forCandidate && e.rivals.all (· < e.forCandidate)

/-- § 21.359(b)(1): the portion "of the shares entitled to vote in the election
of directors". No quorum is mentioned. -/
def s359b1 (p : Portion) (e : Election) : Bool := p.met e.forCandidate e.entitled

/-- § 21.359(b)(2): the portion of those shares "represented in person or by
proxy at a meeting … at which a quorum is present". -/
def s359b2 (quorum : Bool) (p : Portion) (e : Election) : Bool :=
  quorum && p.met e.forCandidate e.represented

/-- § 21.359(b)(3): the portion "of the votes cast … at a meeting … at which a
quorum is present". -/
def s359b3 (quorum : Bool) (p : Portion) (e : Election) : Bool :=
  quorum && p.met e.forCandidate e.cast

/-- Whether the director is elected. `pr.election` is `(k, p)` for § 21.359(b)(k).
**A choice:** (b)(1) also needs the quorum of § 21.358(a), which governs "the
consideration of a matter". (a) applies "Subject to Subsection (b)", so a
provision with a portion below the majority, or naming no subdivision of (b),
does not displace it. -/
def elected (pr : Provisions) (e : Election) : Bool :=
  let q := s358a pr e.represented e.entitled
  match pr.election with
  | some (1, p) => if p.notLessThanMajority then q && s359b1 p e else s359a q e
  | some (2, p) => if p.notLessThanMajority then s359b2 q p e else s359a q e
  | some (3, p) => if p.notLessThanMajority then s359b3 q p e else s359a q e
  | _ => s359a q e

/-- Sum of `f` over the classes satisfying `keep`. -/
def sumBy (keep : ShareClass → Bool) (f : ShareClass → Nat) : List ShareClass → Nat
  | [] => 0
  | c :: cs => (if keep c then f c else 0) + sumBy keep f cs

/-- § 21.364(b): "at least two-thirds of the outstanding shares entitled to vote". -/
def twoThirds : Portion := .frac 2 3

/-- § 21.364(d)(1), exception: the number of authorized shares may be changed,
"but not below the number of shares … then outstanding", by a majority of the
stock, "as provided by" the certificate or an amendment in (d)(1)(B). It covers
the class only if the change of authorized shares is the amendment's only (d)
effect on it: another effect (say (d)(5)) still calls for the class vote. -/
def s364d1Exception (c : ShareClass) : Bool :=
  !c.effects.isEmpty && c.effects.all (· == .authorizedCount) && c.d1Provision &&
    decide (c.outstanding ≤ c.newAuthorized)

/-- § 21.364(d): "Unless an amendment … is undertaken by the board of directors
under Section 21.155, separate voting by a class or series … is required" for an
amendment with an effect (d)(1)–(13) lists. (e): required even for a class with
no other right to vote. -/
def s364d (byBoard : Bool) (c : ShareClass) : Bool :=
  !byBoard && !c.effects.isEmpty && !s364d1Exception c

/-- § 21.365(b)(2): if the certificate so provides, "notwithstanding any other
provision of this code, all classes … shall only be entitled to vote as a single
class". Otherwise a class votes as a class if the certificate says so or (d) requires it. -/
def votesAsClass (pr : Provisions) (act : Action) (byBoard : Bool) (c : ShareClass) : Bool :=
  !pr.singleClass && (c.asClassByCert || (act == .amendment && s364d byBoard c))

/-- § 21.364(c), second sentence: class-voting shares vote "only as a class or
series unless otherwise entitled to vote on each matter … generally". Under a
single-class vote, (e-1): shares with no other right to vote have no votes. -/
def inPool (isClass : ShareClass → Bool) (c : ShareClass) : Bool :=
  c.entitled && (!isClass c || c.votesGenerally)

/-- § 21.364(b): the portion of all outstanding shares entitled to vote. -/
def s364b (thr : Portion) (cs : List ShareClass) : Bool :=
  thr.met (sumBy (·.entitled) (·.votesFor) cs) (sumBy (·.entitled) (·.outstanding) cs)

/-- A portion asked of a base of shares. A base with no shares in it (no shares
"otherwise entitled to vote", or a class with none outstanding) asks for no
votes, whether the portion is "the majority" or a fraction. -/
def Portion.metOfAny (p : Portion) (v b : Nat) : Bool := b == 0 || p.met v b

/-- § 21.364(c): the portion "in each class or series … entitled to vote … as a
class or series and … of the outstanding shares otherwise entitled to vote". -/
def s364c (thr classThr : Portion) (isClass : ShareClass → Bool) (cs : List ShareClass) : Bool :=
  cs.all (fun c => !isClass c || classThr.metOfAny c.votesFor c.outstanding) &&
  thr.metOfAny (sumBy (inPool isClass) (·.votesFor) cs) (sumBy (inPool isClass) (·.outstanding) cs)

/-- § 21.365(a): the certificate may set "a specified portion, but not less than
the majority". § 21.364(b) yields only to a certificate provision "in accordance
with Section 21.365", so a lower portion leaves two-thirds in force. -/
def s365a (pr : Provisions) : Portion :=
  match pr.fundamental with
  | some p => if p.notLessThanMajority then p else twoThirds
  | none => twoThirds

/-- § 21.365(b)(1): the same for the vote within a class; a portion below the
majority is not "in accordance with Section 21.365" and two-thirds stays. -/
def s365b1 (pr : Provisions) : Portion :=
  match pr.classPortion with
  | some p => if p.notLessThanMajority then p else twoThirds
  | none => twoThirds

/-- Whether (d)(1)'s majority governs: an amendment, not made by the board under
§ 21.155, that changes nothing outside (d) and whose every (d) effect on every
class is an excepted authorized-share change. -/
def d1Majority (act : Action) (byBoard changesElse : Bool) (cs : List ShareClass) : Bool :=
  act == .amendment && !byBoard && !changesElse && cs.any s364d1Exception
    && cs.all (fun c => c.effects.isEmpty || s364d1Exception c)

/-- Whether the shareholders' vote approves a fundamental action (the quorum is
`approvedAtMeeting`'s). `changesElse`: the amendment also changes something that
(d) does not list, such as the corporate name, purpose or a director provision.
§ 21.364(b) applies "Except as otherwise provided by this code", and (d)(1)
provides that authorized shares "may be increased or decreased … by the
affirmative vote of the holders of a majority of the stock … entitled to vote";
so when an amendment changes nothing else and every (d) effect of it is an
excepted authorized-share change, a majority of all shares entitled to vote
suffices; (d)(1) speaks only of "the number of authorized shares", so any other
change leaves the whole amendment to the ordinary vote. Otherwise class votes are
taken as (c)–(e) and § 21.365(b) require, or (b)'s pooled vote.
**A choice:** in the (d)(1) case, a class vote the certificate grants under (c)
and a raised portion under § 21.365(a) are not applied: the specific (d)(1)
provision of the certificate is taken to control its general class-vote and
threshold provisions (`d1_certificate_provision_controls`). -/
def approved (pr : Provisions) (act : Action) (byBoard : Bool) (cs : List ShareClass)
    (changesElse : Bool := false) : Bool :=
  if d1Majority act byBoard changesElse cs then
    s364b .majority cs
  else if cs.any (votesAsClass pr act byBoard) then
    s364c (s365a pr) (s365b1 pr) (votesAsClass pr act byBoard) cs
  else s364b (s365a pr) cs

/-- The shares "entitled to vote at a meeting" on the action (§ 21.358(a)).
**A choice:** shares that vote only as a class count too, since they are entitled
to vote at that meeting. In a (d)(1) case (`d1Majority`) `approved` applies no
class vote, so a share with only a class vote has no vote on the action there and
is not counted. -/
def meetingShares (pr : Provisions) (act : Action) (byBoard : Bool) (cs : List ShareClass)
    (changesElse : Bool := false) : Nat :=
  sumBy (fun c => c.entitled ||
    (!d1Majority act byBoard changesElse cs && votesAsClass pr act byBoard c)) (·.outstanding) cs

/-- A fundamental action voted on at a meeting: the quorum of § 21.358(a) "for
the consideration of a matter", and the vote of `approved`. `represented` is how
many of `meetingShares` are present or represented by proxy; by § 21.358(c) a
later withdrawal does not reduce it. -/
def approvedAtMeeting (pr : Provisions) (act : Action) (byBoard : Bool) (represented : Nat)
    (cs : List ShareClass) (changesElse : Bool := false) : Bool :=
  s358a pr represented (meetingShares pr act byBoard cs changesElse) &&
    approved pr act byBoard cs changesElse

/-- § 21.365(c): a provision requiring "a specified portion that is greater than
the majority … may not be amended … without the same affirmative vote unless
otherwise provided by the certificate". A further condition, not a substitute. -/
def s365c (provision : Portion) (certOtherwise : Bool) (cs : List ShareClass) : Bool :=
  !(provision.aboveMajority && !certOtherwise) ||
    provision.met (sumBy (·.entitled) (·.votesFor) cs) (sumBy (·.entitled) (·.outstanding) cs)

/-- § 21.365(d): the same for a supermajority of the shares of a class. -/
def s365d (provision : Portion) (certOtherwise : Bool) (c : ShareClass) : Bool :=
  !(provision.aboveMajority && !certOtherwise) || provision.met c.votesFor c.outstanding

/-- Amending a provision that sets the general portion `provision`: an amendment
is a fundamental action (§ 21.364(a)(1)) and § 21.365(c) applies as well. It
changes more than a number of authorized shares, so (d)(1)'s majority is out. -/
def amendSupermajorityApproved (pr : Provisions) (provision : Portion) (certOtherwise : Bool)
    (cs : List ShareClass) : Bool :=
  approved pr .amendment false cs (changesElse := true) && s365c provision certOtherwise cs

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.BO, "21.358"), (.BO, "21.359"), (.BO, "21.364"), (.BO, "21.365"),
   (.BO, "21.363"), (.BO, "21.366"), (.BO, "21.155")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Quorum, § 21.358 -/

/-- The two kinds of lowered or raised quorum in (b) do not overlap, and between
them they cover every fraction from one-third to the whole. -/
theorem quorum_bands_partition (n d : Nat) (hd : 0 < d) (lo : d ≤ 3 * n) (hi : n ≤ d) :
    (s358b1 (.frac n d) || s358b2 (.frac n d)) = true ∧
    ¬ (s358b1 (.frac n d) = true ∧ s358b2 (.frac n d) = true) := by
  simp only [s358b1, s358b2, Portion.aboveMajority, Bool.or_eq_true, Bool.and_eq_true,
    decide_eq_true_eq]
  omega

/-- **Any permitted quorum is at least one-third.** Whatever the certificate
provides, if a quorum is present then at least a third of the shares entitled to
vote are represented. -/
theorem quorum_at_least_third (pr : Provisions) (r e : Nat) (h : s358a pr r e = true) :
    e ≤ 3 * r := by
  unfold s358a at h
  split at h
  · rename_i hq
    cases hp : pr.quorum with
    | majority => rw [hp] at h; simp [Portion.met] at h; omega
    | frac n d =>
      rw [hp] at h hq
      simp [quorumPermitted, s358b1, s358b2, Portion.aboveMajority, Portion.met] at h hq
      have hd3 : d ≤ 3 * n := by omega
      have hn : 0 < n := by omega
      have h1 : n * e ≤ n * (3 * r) := by
        calc n * e ≤ d * r := h
          _ ≤ (3 * n) * r := Nat.mul_le_mul_right r hd3
          _ = n * (3 * r) := by rw [Nat.mul_comm 3 n, Nat.mul_assoc]
      exact Nat.le_of_mul_le_mul_left h1 hn
  · simp [Portion.met] at h; omega

/-- The one-third floor is reached: a certificate quorum of one-third is
permitted, and 33 of 99 shares make it. A quarter is not permitted, so (a)'s
majority stays and 30 of 99 do not. -/
example : s358a { quorum := .frac 1 3 } 33 99 = true ∧ s358a { quorum := .frac 1 3 } 32 99 = false ∧
    s358a { quorum := .frac 1 4 } 30 99 = false := by
  decide

/-- (c): 60 of 100 shares open the meeting; 25 leave before the business. The
quorum stands. But a quorum that arrives only after the business does not count. -/
example : s358c {} 100 [60, 35] 1 = true ∧ s358a {} 35 100 = false ∧
    s358c {} 100 [35, 60] 0 = false := by decide

/-- (d): with only 10 of 100 shares present, 6 of them can adjourn the meeting. -/
example : s358d 6 10 = true := by decide

/-! ### Election of directors, § 21.359 -/

/-- A portion met against a larger base is met against a smaller one. -/
theorem met_smaller_base (p : Portion) (v b b' : Nat) (hb : b' ≤ b) (h : p.met v b = true) :
    p.met v b' = true := by
  cases p with
  | majority => simp [Portion.met] at *; omega
  | frac n d =>
    simp [Portion.met] at *
    exact Nat.le_trans (Nat.mul_le_mul_left n hb) h

/-- The (b) rules nest: a director with the portion of all shares entitled to
vote ((b)(1)) has it of the shares represented ((b)(2)), and so of the votes
cast ((b)(3)), when a quorum is present. -/
theorem b_rules_nest (p : Portion) (e : Election) (q : Bool) (hq : q = true)
    (h1 : e.represented ≤ e.entitled) (h2 : e.cast ≤ e.represented) (h : s359b1 p e = true) :
    s359b2 q p e = true ∧ s359b3 q p e = true := by
  have hr := met_smaller_base p _ _ _ h1 h
  have hc := met_smaller_base p _ _ _ h2 hr
  simp [s359b2, s359b3, hq, hr, hc]

/-- A portion "not less than the majority", when met against a non-empty base,
is more than half of it. -/
theorem met_more_than_half (p : Portion) (hp : p.notLessThanMajority = true) (v b : Nat)
    (hb : 0 < b) (h : p.met v b = true) : b < 2 * v := by
  cases p with
  | majority => simpa [Portion.met] using h
  | frac n d =>
    simp [Portion.notLessThanMajority, Portion.met] at hp h
    have hdn : d < 2 * n := hp.1.2
    have h1 : d * b < 2 * n * b := Nat.mul_lt_mul_of_pos_right hdn hb
    have h2 : 2 * n * b ≤ d * (2 * v) := by
      calc 2 * n * b = 2 * (n * b) := Nat.mul_assoc 2 n b
        _ ≤ 2 * (d * v) := Nat.mul_le_mul_left 2 h
        _ = d * (2 * v) := Nat.mul_left_comm 2 d v
    exact Nat.lt_of_mul_lt_mul_left (Nat.lt_of_lt_of_le h1 h2)

/-- A member of a list of naturals is at most its sum. -/
private theorem le_sum_of_mem (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ xs.sum := by
  induction xs with
  | nil => simp at h
  | cons y ys ih =>
    simp only [List.mem_cons] at h
    simp only [List.sum_cons]
    rcases h with rfl | h
    · omega
    · have := ih h; omega

/-- A director who wins under any permitted (b)(3) rule also wins the plurality
of (a): more than half the votes cast leaves every rival behind. -/
theorem b3_implies_plurality (p : Portion) (hp : p.notLessThanMajority = true) (e : Election)
    (hcast : e.forCandidate + e.rivals.sum ≤ e.cast) (hpos : 0 < e.cast)
    (h : s359b3 true p e = true) : s359a true e = true := by
  simp only [s359b3, Bool.true_and] at h
  have hh := met_more_than_half p hp _ _ hpos h
  simp only [s359a, Bool.true_and, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq]
  refine ⟨by omega, fun x hx => ?_⟩
  have := le_sum_of_mem _ _ hx
  omega

/-- A 50/50 tie for one seat elects neither candidate under (a); an unopposed
candidate with no votes is not elected either. -/
example :
    elected {} { entitled := 100, represented := 100, cast := 100,
                 forCandidate := 50, rivals := [50] } = false ∧
    elected {} { entitled := 100, represented := 100, cast := 0, forCandidate := 0 } = false := by
  decide

/-- **(b)(1) does not itself require a quorum.** Under a certificate quorum of
three-quarters, 60 of 100 shares attend and all vote for the director: (b)(1)'s
words are met, but no quorum is present. § 21.358(a) makes the quorum a
condition of "the consideration of a matter", which is why `elected` requires it. -/
theorem b1_alone_does_not_need_quorum :
    let pr : Provisions := { quorum := .frac 3 4, election := some (1, .majority) }
    let e : Election := { entitled := 100, represented := 60, cast := 60, forCandidate := 60 }
    s359b1 .majority e = true ∧ s358a pr e.represented e.entitled = false ∧ elected pr e = false := by
  decide

/-- Under the default quorum, the gap in (b)(1) is never felt: a director with a
majority of all shares entitled to vote has a quorum present, since those
shares are represented. -/
theorem b1_meets_default_quorum (e : Election) (hv : e.forCandidate ≤ e.represented)
    (h : s359b1 .majority e = true) : s358a {} e.represented e.entitled = true := by
  simp [s359b1, s358a, quorumPermitted, Portion.met] at *
  omega

/-! ### Fundamental actions, §§ 21.364–21.365 -/

/-- **A lowered threshold is never below a majority.** Whatever portion the
certificate sets under § 21.365(a), an approved action has the votes of more
than half of the outstanding shares entitled to vote. -/
theorem s365a_never_below_majority (pr : Provisions) (v b : Nat) (hb : 0 < b)
    (h : (s365a pr).met v b = true) : b < 2 * v := by
  have hp : (s365a pr).notLessThanMajority = true := by
    unfold s365a
    split
    · split
      · assumption
      · decide
    · decide
  exact met_more_than_half _ hp v b hb h

/-- The certificate may lower two-thirds to a majority: 60 of 100 shares carry
a winding up under the lowered rule and not under the default. -/
example : approved { fundamental := some .majority } .windingUp false [{ outstanding := 100, votesFor := 60 }] = true
    ∧ approved {} .windingUp false [{ outstanding := 100, votesFor := 60 }] = false := by decide

/-- **With class voting a measure can fail despite two-thirds overall.** Common
(900 shares, all for) and a preferred class (100 shares) whose rights the
amendment changes ((d)(5)), all against: 90% of the shares favour it, but the
preferred class's separate vote fails. -/
theorem class_vote_can_fail_despite_two_thirds :
    let cs : List ShareClass :=
      [{ outstanding := 900, votesFor := 900 },
       { outstanding := 100, votesFor := 0, effects := [.changeRights] }]
    s364b twoThirds cs = true ∧ approved {} .amendment false cs = false := by
  decide

/-- The same amendment passes if the certificate requires a single-class vote
(§ 21.365(b)(2)), or if the board makes it under § 21.155 ((d), opening words). -/
example :
    let cs : List ShareClass :=
      [{ outstanding := 900, votesFor := 900 },
       { outstanding := 100, votesFor := 0, effects := [.changeRights] }]
    approved { singleClass := true } .amendment false cs = true ∧
    approved {} .amendment true cs = true := by decide

/-- Under (e), a class with no other right to vote still votes on an amendment
that affects it, and can defeat it; under (e-1) and a single-class vote it has
no votes at all. -/
example :
    let cs : List ShareClass :=
      [{ outstanding := 900, votesFor := 900 },
       { outstanding := 100, votesFor := 0, entitled := false, effects := [.parValue] }]
    approved {} .amendment false cs = false ∧ approved { singleClass := true } .amendment false cs = true := by
  decide

/-- When every share votes only as a class there are no shares "otherwise
entitled to vote", and that limb asks nothing under a lowered threshold either
(§ 21.365(a)): 100 of 100 for, or two certificate classes, 60 of 60 and 40 of 40. -/
example :
    approved { fundamental := some .majority } .amendment false
      [{ outstanding := 100, votesFor := 100, effects := [.parValue] }] = true ∧
    approved { fundamental := some .majority } .windingUp false
      [{ outstanding := 60, votesFor := 60, asClassByCert := true },
       { outstanding := 40, votesFor := 40, asClassByCert := true }] = true := by decide

/-- A certificate quorum of three-quarters: 70 of 100 shares, all for a winding
up, carry the vote but make no quorum; with 75 represented they do. -/
example :
    let cs : List ShareClass := [{ outstanding := 100, votesFor := 70 }]
    approved { quorum := .frac 3 4 } .windingUp false cs = true ∧
    approvedAtMeeting { quorum := .frac 3 4 } .windingUp false 70 cs = false ∧
    approvedAtMeeting { quorum := .frac 3 4 } .windingUp false 75 cs = true := by decide

/-- An amendment that changes the corporate name and also doubles the authorized
preferred under a (d)(1)(A) provision needs two-thirds: 85 of 150 (57%) do not
carry it, though they would carry the share change alone. -/
example :
    let cs : List ShareClass :=
      [{ outstanding := 100, votesFor := 55 },
       { outstanding := 50, votesFor := 30, effects := [.authorizedCount],
         d1Provision := true, newAuthorized := 100 }]
    approved {} .amendment false cs = true ∧
    approved {} .amendment false cs (changesElse := true) = false := by decide

/-- In a (d)(1) case a class with only a certificate class vote has no vote on
the amendment and is outside the quorum base: all 100 voting shares attend and 60
favour it, beside 150 class-only shares. If the amendment also changes something
else, the class vote applies and the 150 count: 100 of 250 make no quorum. -/
example :
    let cs : List ShareClass :=
      [{ outstanding := 100, votesFor := 60 },
       { outstanding := 150, entitled := false, asClassByCert := true,
         effects := [.authorizedCount], d1Provision := true, newAuthorized := 200 }]
    approvedAtMeeting {} .amendment false 100 cs = true ∧
    meetingShares {} .amendment false cs = 100 ∧
    meetingShares {} .amendment false cs (changesElse := true) = 250 ∧
    s358a {} 100 (meetingShares {} .amendment false cs (changesElse := true)) = false := by decide

/-- Splitting a filtered sum by a second test. -/
private theorem sumBy_split (p q : ShareClass → Bool) (f : ShareClass → Nat) (cs : List ShareClass) :
    sumBy p f cs = sumBy (fun c => p c && q c) f cs + sumBy (fun c => p c && !q c) f cs := by
  induction cs with
  | nil => rfl
  | cons c cs ih =>
    simp only [sumBy, ih]
    by_cases hp : p c = true <;> by_cases hq : q c = true <;> simp [hp, hq] <;> omega

/-- Pooled classes are entitled classes. -/
private theorem sumBy_entitled_inPool (isClass : ShareClass → Bool) (f : ShareClass → Nat)
    (cs : List ShareClass) :
    sumBy (fun c => c.entitled && inPool isClass c) f cs = sumBy (inPool isClass) f cs := by
  induction cs with
  | nil => rfl
  | cons c cs ih =>
    simp only [sumBy, ih]
    by_cases hc : c.entitled = true <;> simp [inPool, hc]

/-- Two-thirds in each kept class gives two-thirds of the kept total. -/
private theorem sumBy_two_thirds (keep : ShareClass → Bool) (cs : List ShareClass)
    (h : ∀ c ∈ cs, keep c = true → 2 * c.outstanding ≤ 3 * c.votesFor) :
    2 * sumBy keep (·.outstanding) cs ≤ 3 * sumBy keep (·.votesFor) cs := by
  induction cs with
  | nil => simp [sumBy]
  | cons c cs ih =>
    simp only [sumBy]
    have ih' := ih (fun x hx => h x (List.mem_cons_of_mem c hx))
    cases hk : keep c
    · simp; omega
    · have := h c (List.mem_cons_self ..) hk; simp; omega

/-- A fraction of no shares is already met. -/
private theorem metOfAny_frac (n d v b : Nat) :
    (Portion.frac n d).metOfAny v b = (Portion.frac n d).met v b := by
  cases b <;> simp [Portion.metOfAny, Portion.met]

/-- **Class voting is never easier than the pooled vote of (b)**, at the default
two-thirds: if every voting class and the shares "otherwise entitled to vote"
each give two-thirds, then two-thirds of all shares entitled to vote are for it. -/
theorem s364c_implies_s364b (isClass : ShareClass → Bool) (cs : List ShareClass)
    (h : s364c twoThirds twoThirds isClass cs = true) : s364b twoThirds cs = true := by
  simp only [s364c, s364b, twoThirds, metOfAny_frac, Portion.met, Bool.and_eq_true, List.all_eq_true,
    Bool.or_eq_true, Bool.not_eq_true', decide_eq_true_eq] at h ⊢
  obtain ⟨hcls, hpool⟩ := h
  have hrest := sumBy_two_thirds (fun c => c.entitled && !inPool isClass c) cs (by
    intro c hc hk
    have hc' := hcls c hc
    simp [inPool] at hk
    cases hi : isClass c <;> simp_all)
  rw [sumBy_split (·.entitled) (inPool isClass) (·.outstanding),
      sumBy_split (·.entitled) (inPool isClass) (·.votesFor)]
  rw [sumBy_entitled_inPool, sumBy_entitled_inPool]
  omega

/-- **Under (d)(1) a majority suffices.** Preferred (50 shares, 30 for) and
common (100 shares, 60 for); the amendment only doubles the authorized preferred,
under a certificate provision of the kind (d)(1)(A) describes. 90 of 150 shares
(60%) carry it, though that is short of the two-thirds of (b). -/
theorem d1_majority_suffices :
    let cs : List ShareClass :=
      [{ outstanding := 100, votesFor := 60 },
       { outstanding := 50, votesFor := 30, effects := [.authorizedCount],
         d1Provision := true, newAuthorized := 100 }]
    approved {} .amendment false cs = true ∧ s364b twoThirds cs = false := by
  decide

/-- If the same amendment also changes the preferences of the preferred
((d)(5) as well as (d)(1)), the exception no longer covers the class: its
separate two-thirds vote is needed, and 30 of 50 fails. -/
example :
    approved {} .amendment false
      [{ outstanding := 100, votesFor := 60 },
       { outstanding := 50, votesFor := 30, effects := [.authorizedCount, .changeRights],
         d1Provision := true, newAuthorized := 100 }] = false := by decide

/-- The recorded choice in `approved`: in a (d)(1) case, a certificate class vote
for the preferred under (c) is not applied. Common (100, all for) and preferred
(50, none for); the majority of 100 of 150 carries it, although the preferred
class gave none of the two-thirds that (c) would ask of it. -/
theorem d1_certificate_provision_controls :
    let cs : List ShareClass :=
      [{ outstanding := 100, votesFor := 100, effects := [.authorizedCount],
         d1Provision := true, newAuthorized := 200 },
       { outstanding := 50, votesFor := 0, asClassByCert := true }]
    approved {} .amendment false cs = true ∧
    s364c twoThirds twoThirds (·.asClassByCert) cs = false := by
  decide

/-- The (d)(1) exception stops at the outstanding shares: reducing authorized
preferred below the 50 outstanding needs the preferred class's own vote. -/
example :
    approved {} .amendment false
      [{ outstanding := 100, votesFor := 100 },
       { outstanding := 50, votesFor := 0, effects := [.authorizedCount],
         d1Provision := true, newAuthorized := 40 }] = false := by decide

/-- **A supermajority clause can be amended only by the same supermajority.**
The certificate requires three-quarters for some other matter (as § 21.363(b)
allows); amending that clause is a fundamental action, and 70% of the shares meet
its default two-thirds, but not § 21.365(c), unless the certificate says otherwise. -/
theorem supermajority_needs_same_vote :
    let cs : List ShareClass := [{ outstanding := 100, votesFor := 70 }]
    approved {} .amendment false cs = true ∧
    amendSupermajorityApproved {} (.frac 3 4) false cs = false ∧
    amendSupermajorityApproved {} (.frac 3 4) true cs = true := by
  decide

/-- § 21.365(d) for a class: a 4/5 class clause needs 4/5 of the class to amend it. -/
example : s365d (.frac 4 5) false { outstanding := 50, votesFor := 39 } = false ∧
    s365d (.frac 4 5) false { outstanding := 50, votesFor := 40 } = true := by decide

namespace CaseLaw

/-- `Portion.notLessThanMajority`, and through it `elected`, `s365a`, `s365b1`. -/
def portionAboveWhole : OpenQuestion where
  sections := [(.BO, "21.359"), (.BO, "21.365")]
  question := "Is a certificate or bylaw provision requiring a 'specified portion, but not less \
    than the majority' (§ 21.359(b), § 21.365(a)-(b)(1)) that exceeds all of the shares \
    (say 5/4) a valid provision, or is it outside what the text permits?"
  assumed := "Outside it: a fraction must be more than one half and no more than the whole \
    (`Portion.notLessThanMajority`), so such a provision leaves the default rule in force."

/-- `s358b2`, and through it `quorumPermitted` and `s358a`. -/
def halfQuorum : OpenQuestion where
  sections := [(.BO, "21.358")]
  question := "Is a certificate quorum of 'at least one half' of the shares a portion 'less than \
    the majority but not less than one-third' under § 21.358(b)(2)?"
  assumed := "Yes: exactly half is not a majority, so at-least-one-half is permitted by (b)(2) \
    (`s358b2`)."

/-- `elected` and `b1_alone_does_not_need_quorum`. -/
def b1NeedsQuorum : OpenQuestion where
  sections := [(.BO, "21.358"), (.BO, "21.359")]
  question := "Does an election under a § 21.359(b)(1) provision (a portion of all shares \
    entitled to vote), which names no quorum, still need the quorum of § 21.358(a)?"
  assumed := "Yes: § 21.358(a) governs 'the consideration of a matter', so `elected` requires \
    its quorum under (b)(1) as under (a), (b)(2) and (b)(3)."

/-- `s359a` and the tie example before `b1_alone_does_not_need_quorum`. -/
def pluralityTie : OpenQuestion where
  sections := [(.BO, "21.359")]
  question := "Under § 21.359(a), when two candidates for one seat tie for the most votes cast, \
    does either have 'a plurality', and is a candidate with no votes elected unopposed?"
  assumed := "No to both: a plurality is more votes than every rival and at least one vote \
    (`s359a`), so a tie or a zero-vote candidate elects no one."

/-- `approved` and `d1_certificate_provision_controls`. -/
def d1ControlsCertificate : OpenQuestion where
  sections := [(.BO, "21.364"), (.BO, "21.365")]
  question := "When the certificate has a § 21.364(d)(1) provision letting authorized shares be \
    changed by a majority of the stock, does that majority suffice even if the certificate also \
    grants a class vote on the amendment under § 21.364(c) or raises the threshold under \
    § 21.365(a)?"
  assumed := "Yes: the specific (d)(1) provision controls the general class-vote and threshold \
    provisions, so `approved` requires only a majority of all shares entitled to vote."

/-- `meetingShares`, and through it `approvedAtMeeting`. -/
def quorumCountsClassShares : OpenQuestion where
  sections := [(.BO, "21.358"), (.BO, "21.364")]
  question := "For the § 21.358(a) quorum on a fundamental action, do shares that vote only as a \
    class or series (§ 21.364(c), (e)) count among 'the shares entitled to vote at a meeting', \
    including shares whose certificate class vote a § 21.364(d)(1) majority displaces?"
  assumed := "Those with a vote on the action count: they are entitled to vote at that meeting, \
    so they are in the base and count when present. A share whose only vote is a class vote that \
    is not applied in a (d)(1) case is left out of the base (`meetingShares`)."

theorem quorumCountsClassShares_settled : Settled quorumCountsClassShares := sorry
theorem portionAboveWhole_settled : Settled portionAboveWhole := sorry
theorem halfQuorum_settled : Settled halfQuorum := sorry
theorem b1NeedsQuorum_settled : Settled b1NeedsQuorum := sorry

def pluralityTie_statute : StatuteAnswer pluralityTie where
  citation := "Tex. Bus. Orgs. Code § 21.359(a)"
  code := .BO
  sect := "21.359"
  words := "directors of a corporation shall be elected by a plurality of the votes cast by the \
    holders of shares entitled to vote in the election of directors"
  holding := "No to both for a single seat. A plurality of the votes cast means more votes than any \
    rival, which a tied candidate does not have. A candidate who received none of the votes \
    cast has no plurality of them."
  changed := false

theorem d1ControlsCertificate_settled : Settled d1ControlsCertificate := sorry

end CaseLaw

end TxLaw.Rules.BO.ShareholderVoteThresholds
