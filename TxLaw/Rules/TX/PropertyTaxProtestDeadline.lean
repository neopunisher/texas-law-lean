import TxLaw.Rules.Core

/-!
# Tax Code § 41.44: when a notice of protest must be filed, and the late filings allowed

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text clause by clause, what follows.

Modelled: the five deadlines of § 41.44(a); the late filings of (b) (good
cause, before the records are approved), (c) (a protest under § 41.411, before
delinquency), (c-1) (work in the Gulf of Mexico), (c-2) (active duty abroad)
and (c-3) (the 125-day window and the postponed delinquency date); the
sufficiency of a notice under (d) and the ownership rule of (e).

Days are Core's `Day`; `year` is the tax year (`delinquency` defaults to
February 1 of the next year, § 31.02(a)). "The 30th day after" day `d` is
`d.plus 30`; "before" a date is strictly earlier; "not later than" is on or
before.

Points the text leaves open are recorded rather than settled quietly:
whether (a)(1) also governs a protest that (a)(2)–(5) name
(`general_and_specific_deadlines_differ`), what the second sentence of (c) does
(`c_second_sentence_readings_differ`), and how far (c-3)'s postponed
delinquency date reaches (`delinquencyDate`, `c3_claim_and_finding_differ`).
The no-notice case of (a)(1) (`a1`) is read on its plain words (May 15) and
recorded as a cautious choice only. Choices are marked "**A choice:**".

§ 1.06, which makes filing on the next business day timely when the last day is a
weekend or holiday, is applied by `lastDayToFile` and the functions whose names
end in `On`; the other functions use the days § 41.44 and the delinquency date
give.

Not modelled: how §§ 31.02–31.04 fix the delinquency date (taken as given);
when the board approves the records under § 41.12 (taken as given); what
"good cause" is (the board decides); the payment requirement of § 41.4115;
the form the comptroller prescribes under (d); and the "untimely" half of (e)
(only its effect on sufficiency is modelled). Day counts such as the 20 days of
(c-1) are taken as found facts. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TX.PropertyTaxProtestDeadline

/-! ## 1. Types -/

/-- May 15 of the tax year: the fixed date of (a)(1). -/
def may15 (year : Nat) : Day := date year 5 15

/-- The kinds of protest § 41.44(a) gives a deadline for. -/
inductive Kind where
  /-- (a)(1): every protest not named in (a)(2)–(5). -/
  | general
  /-- (a)(2): a change in the appraisal records ordered under ch. 41 subch. A or ch. 25. -/
  | recordsChange
  /-- (a)(3): a determination that the use of special-appraisal land changed. -/
  | landUseChange
  /-- (a)(4): a determination of eligibility for a refund under § 23.1243. -/
  | refundEligibility
  /-- (a)(5): a modification or denial of a § 11.35 disaster exemption, or its damage rating. -/
  | disasterExemption
  deriving DecidableEq, Repr

/-- What § 41.44(a)–(c-3) ask about one notice of protest. -/
structure Facts where
  /-- The tax year. (a)(1) -/
  year : Nat
  /-- Which deadline of (a) the protest falls under. -/
  kind : Kind := .general
  /-- (a)(1): day the § 25.19 notice of appraised value was delivered; `none`
  if none was (§ 25.19(a) and (g) require one only in listed cases). -/
  valueNoticeDay : Option Day := none
  /-- (a)(2)–(4): day the notice of the change or determination was delivered;
  (a)(5): day the owner received the § 11.45(e) notice. Unused for (a)(1). -/
  noticeDay : Day := date year 1 1
  /-- Day the notice of protest was filed. -/
  filed : Day
  /-- (b): day the appraisal review board approves the appraisal records.
  The default is July 20 (§ 41.12(a)). -/
  recordsApproved : Day := date year 7 20
  /-- (c)–(c-3): day the taxes on the property become delinquent. The default
  is February 1 of the next year (§ 31.02(a)). -/
  delinquency : Day := date (year + 1) 2 1
  /-- (c), (c-3): the protest is one authorized by § 41.411 (failure to give notice). -/
  under41411 : Bool := false
  /-- (b): the owner showed good cause, "as determined by the board". -/
  goodCause : Bool := false
  /-- (c-1): length in days of the owner's continuous employment in the Gulf of Mexico. -/
  gulfDays : Nat := 0
  /-- (c-1): the (a) deadline passed during that period. -/
  gulfDeadlinePassed : Bool := false
  /-- (c-1): a letter from the owner's employer or supervisor was submitted. -/
  employerLetter : Bool := false
  /-- (c-1): the owner is self-employed. -/
  selfEmployed : Bool := false
  /-- (c-1): a sworn affidavit was submitted. -/
  swornAffidavit : Bool := false
  /-- (c-2): on full-time active duty in the U.S. armed forces outside the U.S.
  on the day the (a) deadline passed. -/
  activeDutyAbroad : Bool := false
  /-- (c-2): a valid DoD military identification card was submitted. -/
  militaryId : Bool := false
  /-- (c-2): a deployment order was submitted. -/
  deploymentOrder : Bool := false
  /-- (c-3): the day the owner, "in the protest filed, claims to have first
  received written notice of the taxes". -/
  claimedFirstNotice : Day := date year 1 1
  /-- (c-3): the board determined that all taxing units failed to timely deliver a tax bill. -/
  boardFoundAllFailed : Bool := false
  /-- (c-3): the day the board determines at least one taxing unit first
  delivered written notice of the taxes. -/
  boardFirstDelivered : Day := date year 1 1
  deriving DecidableEq, Repr

/-- What the owner is entitled to. -/
inductive Hearing where
  /-- No hearing on this notice. -/
  | none
  /-- (c-3): a hearing "solely on the issue of whether one or more taxing units
  timely delivered a tax bill", which did not lead to a full hearing. -/
  | taxBillOnly
  /-- "a hearing and determination of the protest". -/
  | full
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (a)(1): "not later than May 15 or the 30th day after the date that notice to
the property owner was delivered ... as provided by Section 25.19, whichever is
later". **A choice:** when no § 25.19 notice was delivered, the second date does
not exist and the deadline is May 15. -/
def a1 (f : Facts) : Day :=
  match f.valueNoticeDay with
  | none => may15 f.year
  | some d => (may15 f.year).later (d.plus 30)

/-- (a)(2): "not later than the 30th day after the date notice of the change is delivered" -/
def a2 (f : Facts) : Day := f.noticeDay.plus 30

/-- (a)(3): "not later than the 30th day after the date the notice of the determination is delivered" -/
def a3 (f : Facts) : Day := f.noticeDay.plus 30

/-- (a)(4): "not later than the 30th day after the date the notice of the determination is delivered" -/
def a4 (f : Facts) : Day := f.noticeDay.plus 30

/-- (a)(5): "not later than the 30th day after the date the property owner
receives the notice required under Section 11.45(e)" — counted from receipt,
not delivery. -/
def a5 (f : Facts) : Day := f.noticeDay.plus 30

/-- "The deadline prescribed by Subsection (a)". **A choice:** a protest named
in (a)(2)–(5) takes that subdivision's deadline only, not also (a)(1)'s; the
specific provision controls the general one. See
`general_and_specific_deadlines_differ`. -/
def deadlineA (f : Facts) : Day :=
  match f.kind with
  | .general => a1 f
  | .recordsChange => a2 f
  | .landUseChange => a3 f
  | .refundEligibility => a4 f
  | .disasterExemption => a5 f

/-- (a): filed by the deadline. -/
def a (f : Facts) : Bool := decide (f.filed ≤ deadlineA f)

/-- (b): filed "after the deadline prescribed by Subsection (a) of this section
but before the appraisal review board approves the appraisal records", with
"good cause as determined by the board". -/
def b (f : Facts) : Bool :=
  decide (deadlineA f < f.filed) && decide (f.filed < f.recordsApproved) && f.goodCause

/-- (c-3), first sentence: a § 41.411 protest filed "on or after the date the
taxes ... become delinquent, but not later than the 125th day after" the date
the owner claims to have first received written notice of the taxes. -/
def c3 (f : Facts) : Bool :=
  f.under41411 && decide (f.delinquency ≤ f.filed)
    && decide (f.filed ≤ f.claimedFirstNotice.plus 125)

/-- (c-3), second sentence: "the delinquency date is postponed to the 125th day
after" the date the board finds a taxing unit first delivered written notice. -/
def postponedDelinquency (f : Facts) : Day := f.boardFirstDelivered.plus 125

/-- The delinquency date "for the purposes of this section": postponed under
(c-3) when the board finds that all taxing units failed to timely deliver a bill.
"Postponed" is taken as never earlier than the original date (`Day.later`); an earlier
computed date would change no result here, since (c-3) needs a filing on or
after the original date.

**A choice:** "for the purposes of this section" is read to reach (c), (c-1)
and (c-2) alike, and a filing that qualifies under (c-3) is re-tested under (c)
against the postponed date, so that it can turn into a full hearing (`hearing`).
The words do not force this: (c-3) opens "Notwithstanding Subsection (c)" and
gives a hearing "solely on the issue" of the tax bill, so it could be read as a
self-contained remedy whose postponement matters only elsewhere. § 41.4115(a)
has its own, separate 125-day postponement keyed to the (c-3) hearing, stated
"for purposes of Subsection (b)" of that section (the payment rule). See
`c3_claim_and_finding_differ` and `CaseLaw.postponedDateReach`. -/
def delinquencyDate (f : Facts) : Day :=
  if c3 f && f.boardFoundAllFailed then f.delinquency.later (postponedDelinquency f)
  else f.delinquency

/-- (c), first sentence: a § 41.411 protest filed "prior to the date the taxes
... become delinquent". The second sentence, on (a)(3), adds nothing to this
model under the reading chosen; see `bWide`. -/
def c (f : Facts) : Bool := f.under41411 && decide (f.filed < delinquencyDate f)

/-- (c-1): "a letter from the property owner's employer or supervisor or, if the
property owner is self-employed, a sworn affidavit". -/
def c1Evidence (f : Facts) : Bool := f.employerLetter || (f.selfEmployed && f.swornAffidavit)

/-- (c-1): filed after the (a) deadline but before delinquency, by an owner
"continuously employed in the Gulf of Mexico ... for a period of not less than
20 days during which the deadline ... passed", with evidence. -/
def c1 (f : Facts) : Bool :=
  decide (deadlineA f < f.filed) && decide (f.filed < delinquencyDate f)
    && decide (20 ≤ f.gulfDays) && f.gulfDeadlinePassed && c1Evidence f

/-- (c-2): filed after the (a) deadline but before delinquency, by an owner
"serving on full-time active duty in the United States armed forces outside the
United States on the day on which the deadline ... passed", with "a valid
military identification card ... and a deployment order". -/
def c2 (f : Facts) : Bool :=
  decide (deadlineA f < f.filed) && decide (f.filed < delinquencyDate f)
    && f.activeDutyAbroad && f.militaryId && f.deploymentOrder

/-- What the owner gets: a full hearing under (a), (b), (c), (c-1) or (c-2)
(with (c) and the rest using the delinquency date as (c-3) may postpone it), or
the limited hearing of (c-3) alone. -/
def hearing (f : Facts) : Hearing :=
  if a f || b f || c f || c1 f || c2 f then .full
  else if c3 f then .taxBillOnly
  else .none

/-- The other reading of (c), second sentence: an owner protesting under (a)(3)
is "entitled to a hearing ... without regard to whether the appraisal records
are approved", which would lift (b)'s records-approval cutoff for a late (a)(3)
protest shown to have good cause. The only cutoff in § 41.44 tied to records
approval is the one in (b). -/
def bWide (f : Facts) : Bool :=
  b f || (f.kind == .landUseChange && decide (deadlineA f < f.filed) && f.goodCause)

/-! ### (d) and (e): what a notice must say -/

/-- Who a notice of protest names as the owner. -/
inductive Named where
  /-- (e)(1)(A): an owner of the property at any time during the tax year. -/
  | ownerDuringYear
  /-- (e)(1)(B): the owner shown on the appraisal records, who filed the protest. -/
  | recordOwnerWhoFiled
  /-- (e)(1)(C): a lessee authorized to file a protest. -/
  | authorizedLessee
  /-- (e)(1)(D): an affiliate of or entity related to one of the above. -/
  | affiliate
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- A notice of protest, for (d) and (e). -/
structure Notice where
  /-- (d): identifies the protesting owner (including a claimant of an ownership
  interest not on the records), as the board finds. -/
  identifiesOwner : Bool := true
  /-- (d): identifies the property. -/
  identifiesProperty : Bool := true
  /-- (d): "indicates apparent dissatisfaction with some determination of the appraisal office". -/
  dissatisfaction : Bool := true
  /-- (e)(1): who the notice names, for the tax year at issue. -/
  named : Named := .other
  /-- (e)(2): the name is a misnomer of that person. -/
  misnomer : Bool := false
  deriving DecidableEq, Repr

/-- (e)(1): names a person described in (A)–(D). -/
def e1 (n : Notice) : Bool := !n.misnomer && n.named != .other

/-- (e)(2): "uses a misnomer of a person described by Subdivision (1)". -/
def e2 (n : Notice) : Bool := n.misnomer && n.named != .other

/-- (d), with (e): the notice is sufficient. Under (e) it "may not be found ...
insufficient based on a finding of incorrect ownership" if (e)(1) or (e)(2) holds. -/
def sufficient (n : Notice) : Bool :=
  (n.identifiesOwner || e1 n || e2 n) && n.identifiesProperty && n.dissatisfaction

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TX, "41.44"), (.TX, "41.411"), (.TX, "41.4115"), (.TX, "41.12"), (.TX, "25.19"),
   (.TX, "31.02"), (.TX, "31.04"), (.TX, "1.06")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- May 15 is the 30th day after April 15, in a leap year or not: the two ways
of reading (a)(1)'s "whichever is later" meet at an April 15 notice. -/
theorem may15_is_30_days_after_april15 (year : Nat) :
    may15 year = (date year 4 15).plus 30 := by
  have h : (may15 year).n = ((date year 4 15).plus 30).n := by simp [may15, Day.plus, Date.date_n]
  exact congrArg LawCore.Day.mk h

/-- The later of two days, as numbers. -/
theorem later_n (a b : Day) : (a.later b).n = max a.n b.n := by
  unfold LawCore.Day.later; split <;> rename_i h <;> rw [Day.le_def] at h <;> omega

/-- (a)(1) never falls before May 15, and never gives fewer than 30 days after
the § 25.19 notice. -/
theorem a1_bounds (f : Facts) :
    may15 f.year ≤ a1 f ∧ ∀ d, f.valueNoticeDay = some d → d.plus 30 ≤ a1 f := by
  unfold a1
  cases f.valueNoticeDay with
  | none => simp [Day.le_def]
  | some d =>
    simp only [Option.some.injEq, forall_eq', later_n, Day.le_def]
    omega

/-- (a)(1) is exactly May 15 when, and only when, the § 25.19 notice was
delivered on or before April 15. -/
theorem a1_is_may15_iff (f : Facts) (d : Day) (h : f.valueNoticeDay = some d) :
    a1 f = may15 f.year ↔ d ≤ date f.year 4 15 := by
  have e : (may15 f.year).n = (date f.year 4 15).n + 30 :=
    congrArg LawCore.Day.n (may15_is_30_days_after_april15 f.year)
  have hn : a1 f = may15 f.year ↔ (a1 f).n = (may15 f.year).n :=
    ⟨congrArg LawCore.Day.n, congrArg LawCore.Day.mk⟩
  rw [hn]
  simp only [a1, h, later_n, Day.le_def, Day.plus]
  omega

/-- **(a)(1) and (a)(2) can both reach one protest.** (a)(1) is not limited to
any kind of protest; (a)(2) names protests of a change in the records. A change
noticed on March 1 and protested on May 10 is late under (a)(2) and on time
under (a)(1). Specific-over-general resolves it for `deadlineA` (a choice). -/
theorem general_and_specific_deadlines_differ :
    ∃ f : Facts, f.filed ≤ a1 f ∧ a f = false := by
  refine ⟨{ year := 2026, kind := .recordsChange, noticeDay := date 2026 3 1,
            valueNoticeDay := some (date 2026 4 1), filed := date 2026 5 10 }, ?_⟩
  decide

/-- Each late-filing route of (b), (c-1) and (c-2) really reaches past the (a)
deadline: for each there are facts on which (a) fails and that route alone gives
the full hearing. -/
theorem late_routes_reach_past_deadline :
    (∃ f : Facts, a f = false ∧ b f = true ∧ c1 f = false ∧ c2 f = false) ∧
    (∃ f : Facts, a f = false ∧ b f = false ∧ c1 f = true ∧ c2 f = false) ∧
    (∃ f : Facts, a f = false ∧ b f = false ∧ c1 f = false ∧ c2 f = true) :=
  ⟨⟨{ year := 2026, filed := date 2026 5 16, goodCause := true }, by decide⟩,
   ⟨{ year := 2026, filed := date 2026 8 1, gulfDays := 30, gulfDeadlinePassed := true,
      employerLetter := true }, by decide⟩,
   ⟨{ year := 2026, filed := date 2026 8 1, activeDutyAbroad := true, militaryId := true,
      deploymentOrder := true }, by decide⟩⟩

/-- Filing earlier keeps a filing before delinquency: if day `f.filed` is before
the delinquency date of this section (as (c-3) may postpone it), so is any
earlier day. Needed because the postponement itself depends on the filing day. -/
theorem before_delinquency_earlier (f : Facts) (t : Day) (ht : t ≤ f.filed)
    (h : f.filed < delinquencyDate f) : t < delinquencyDate { f with filed := t } := by
  unfold delinquencyDate postponedDelinquency c3 at *
  split at h <;> split <;> simp_all [Day.le_def, Day.lt_def, later_n] <;> omega

/-- Filing earlier never hurts: if a notice filed on day `f.filed` gets a full
hearing, the same notice filed on any earlier day does too. -/
theorem filing_earlier_never_hurts (f : Facts) (t : Day) (ht : t ≤ f.filed)
    (h : hearing f = .full) : hearing { f with filed := t } = .full := by
  have hD : deadlineA { f with filed := t } = deadlineA f := rfl
  have hL := before_delinquency_earlier f t ht
  unfold hearing at *
  split at h
  · rename_i hf
    have : (a { f with filed := t } || b { f with filed := t } || c { f with filed := t }
        || c1 { f with filed := t } || c2 { f with filed := t }) = true := by
      simp only [a, b, c, c1, c2, hD, Bool.or_eq_true, Bool.and_eq_true,
        decide_eq_true_eq, Day.le_def, Day.lt_def] at hf hL ht ⊢
      by_cases hd : t.n ≤ (deadlineA f).n
      · exact Or.inl (Or.inl (Or.inl (Or.inl hd)))
      · rcases hf with (((h1 | ⟨⟨h2, h3⟩, h4⟩) | ⟨h5, h6⟩) | ⟨⟨⟨⟨h7, h8⟩, h9⟩, h10⟩, h11⟩)
          | ⟨⟨⟨⟨h12, h13⟩, h14⟩, h15⟩, h16⟩
        · omega
        · exact Or.inl (Or.inl (Or.inl (Or.inr ⟨⟨by omega, by omega⟩, h4⟩)))
        · exact Or.inl (Or.inl (Or.inr ⟨h5, hL h6⟩))
        · exact Or.inl (Or.inr ⟨⟨⟨⟨by omega, hL h8⟩, h9⟩, h10⟩, h11⟩)
        · exact Or.inr ⟨⟨⟨⟨by omega, hL h13⟩, h14⟩, h15⟩, h16⟩
    simp [this]
  · split at h <;> simp at h

/-- After the taxes become delinquent, nothing but (a), (c) or (c-3) helps: an
owner whose protest is not under § 41.411 and who files after the (a) deadline
and on or after delinquency gets no hearing. The hypothesis that the records are
approved before delinquency is an ordering the facts do not force (§ 41.12
says July 20; § 31.02(a) says February 1 of the next year). -/
theorem nothing_after_delinquency (f : Facts) (h411 : f.under41411 = false)
    (hlate : deadlineA f < f.filed) (hdel : f.delinquency ≤ f.filed)
    (hord : f.recordsApproved ≤ f.delinquency) : hearing f = .none := by
  simp only [hearing, a, b, c, c1, c2, c3, delinquencyDate, h411]
  simp [Day.le_def, Day.lt_def] at *
  omega

/-- (c-1) asks for at least 20 days: 19 days in the Gulf is not enough, 20 is. -/
theorem gulf_twenty_days :
    hearing { year := 2026, filed := date 2026 6 1, gulfDays := 19, gulfDeadlinePassed := true,
              employerLetter := true } = .none ∧
    hearing { year := 2026, filed := date 2026 6 1, gulfDays := 20, gulfDeadlinePassed := true,
              employerLetter := true } = .full := by decide

/-- (c-1)'s affidavit is for the self-employed: an employee's own affidavit,
without the employer's letter, does not satisfy it. -/
theorem affidavit_only_if_self_employed :
    c1Evidence { year := 2026, filed := date 2026 1 1, swornAffidavit := true } = false ∧
    c1Evidence { year := 2026, filed := date 2026 1 1, swornAffidavit := true,
                 selfEmployed := true } = true := by decide

/-- (c-2) needs both papers: a military ID without a deployment order fails. -/
theorem military_needs_both_papers :
    hearing { year := 2026, filed := date 2026 6 1, activeDutyAbroad := true, militaryId := true } = .none ∧
    hearing { year := 2026, filed := date 2026 6 1, activeDutyAbroad := true, militaryId := true,
              deploymentOrder := true } = .full := by decide

/-- **(c-3) counts from two different dates.** The 125-day window opens on the
date the owner *claims*; the postponed delinquency date runs from the date the
board *finds*. A § 41.411 protest filed 20 days after delinquency, within 125
days of the claimed date, gets the limited hearing; if the board finds an
earlier first delivery, the postponed date has already passed and no full
hearing follows, while a later finding gives one. -/
theorem c3_claim_and_finding_differ :
    hearing { year := 2026, filed := date 2027 2 21, under41411 := true,
              claimedFirstNotice := date 2026 10 28, boardFoundAllFailed := true,
              boardFirstDelivered := date 2026 10 8 } = .taxBillOnly ∧
    hearing { year := 2026, filed := date 2027 2 21, under41411 := true,
              claimedFirstNotice := date 2026 10 28, boardFoundAllFailed := true,
              boardFirstDelivered := date 2026 10 28 } = .full := by decide

/-- Without the board's finding, (c-3) gives only the limited hearing. -/
theorem c3_alone_is_limited (f : Facts) (h : c3 f = true) (hn : f.boardFoundAllFailed = false)
    (hlate : deadlineA f < f.filed) (hord : f.recordsApproved ≤ f.delinquency) :
    hearing f = .taxBillOnly := by
  simp only [c3, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [hearing, a, b, c, c1, c2, delinquencyDate, hn, Bool.and_false]
  simp [c3, h]
  simp only [Day.le_def, Day.lt_def] at *
  omega

/-- **The second sentence of (c) can be read two ways.** A land-use protest under
(a)(3), filed late with good cause after the records were approved: no hearing
if the sentence only confirms that timely (a)(3) protests survive approval
(`b`), a hearing if it lifts (b)'s approval cutoff (`bWide`). -/
theorem c_second_sentence_readings_differ :
    ∃ f : Facts, b f = false ∧ bWide f = true ∧ hearing f = .none :=
  ⟨{ year := 2026, kind := .landUseChange, noticeDay := date 2026 7 30,
     filed := date 2026 9 8, recordsApproved := date 2026 7 20, goodCause := true }, by decide⟩

/-- (e) cures only a finding of incorrect ownership: a notice naming a lessee
authorized to protest is sufficient even if the board finds it names the wrong
owner, but not if it fails to identify the property. -/
theorem e_cures_only_ownership :
    sufficient { identifiesOwner := false, named := .authorizedLessee } = true ∧
    sufficient { identifiesOwner := false, named := .authorizedLessee,
                 identifiesProperty := false } = false ∧
    sufficient { identifiesOwner := false } = false := by decide

/-- (e)(2) through (d): a notice that misnames a person (e)(1) describes is
sufficient even when the board finds it does not identify the owner; a misnomer
of someone outside (e)(1) is not rescued. -/
theorem misnomer_still_sufficient :
    sufficient { identifiesOwner := false, named := .ownerDuringYear, misnomer := true } = true ∧
    sufficient { identifiesOwner := false, named := .other, misnomer := true } = false := by
  decide

/-! ### Worked cases -/

-- A homestead notice delivered April 1, 2025 (common year): deadline May 15.
example : a1 { year := 2025, filed := date 2025 5 1, valueNoticeDay := some (date 2025 4 1) } =
    date 2025 5 15 := by decide
-- Delivered April 20: the deadline is May 20, the 30th day after.
example : a1 { year := 2025, filed := date 2025 5 1, valueNoticeDay := some (date 2025 4 20) } =
    date 2025 5 20 := by decide
-- In a leap year May 15 is 135 days after January 1.
example : daysBetween (date 2028 1 1) (may15 2028) = 135 := by decide
-- Filed May 16 with no notice delivered: late, but heard for good cause before July 20.
example : hearing { year := 2025, filed := date 2025 5 16, recordsApproved := date 2025 7 20,
                    goodCause := true } = .full := by decide
-- The same without good cause: no hearing.
example : hearing { year := 2025, filed := date 2025 5 16 } = .none := by decide
-- A § 41.411 protest filed in December, before February 1 delinquency: heard under (c).
example : hearing { year := 2025, filed := date 2025 12 1, under41411 := true } = .full := by decide

/-! ## Weekends and holidays (§ 1.06) -/

/-- § 1.06: the last day filing is timely under (a). When that day is "a Saturday,
Sunday, or legal state or national holiday", the next regular business day. -/
def lastDayToFile (holiday : Holidays) (f : Facts) : Day :=
  (deadlineA f).rollPast fun d => isWeekend d || holiday d

/-- (a) with § 1.06. -/
def aOn (holiday : Holidays) (f : Facts) : Bool := decide (f.filed ≤ lastDayToFile holiday f)

/-- (c-3), first sentence, with § 1.06 on its "not later than the 125th day". -/
def c3On (holiday : Holidays) (f : Facts) : Bool :=
  f.under41411 && decide (f.delinquency ≤ f.filed)
    && decide (f.filed ≤
      (f.claimedFirstNotice.plus 125).rollPast fun d => isWeekend d || holiday d)

/-- `delinquencyDate` with § 1.06: a (c-3) filing made timely by § 1.06 is a
(c-3) filing like any other, so the board's finding postpones the date for it too. -/
def delinquencyDateOn (holiday : Holidays) (f : Facts) : Day :=
  if c3On holiday f && f.boardFoundAllFailed then f.delinquency.later (postponedDelinquency f)
  else f.delinquency

/-- § 1.06 for (c), (c-1) and (c-2): "prior to the date the taxes ... become
delinquent", so the last day is the day before, carried past a weekend or holiday.
**A choice:** § 1.06 reaches a day fixed by the delinquency date; see
`CaseLaw.filingBeforeDelinquencyRolls`. -/
def beforeDelinquencyOn (holiday : Holidays) (f : Facts) : Bool :=
  decide (f.filed ≤
    ((delinquencyDateOn holiday f).minus 1).rollPast fun d => isWeekend d || holiday d)

/-- `hearing` with § 1.06. (b)'s "before the appraisal review board approves the
appraisal records" is an event, not a last day, and does not move. -/
def hearingOn (holiday : Holidays) (f : Facts) : Hearing :=
  if aOn holiday f
      || (beforeDelinquencyOn holiday f
        && (f.under41411
          || (decide (deadlineA f < f.filed)
              && ((decide (20 ≤ f.gulfDays) && f.gulfDeadlinePassed && c1Evidence f)
                || (f.activeDutyAbroad && f.militaryId && f.deploymentOrder))))) then .full
  else if hearing f = .full then .full
  else if c3On holiday f then .taxBillOnly
  else hearing f

/-- **§ 1.06 never costs a full hearing.** -/
theorem hearingOn_keeps_full (holiday : Holidays) (f : Facts) (h : hearing f = .full) :
    hearingOn holiday f = .full := by
  unfold hearingOn
  simp [h]

/-- May 15, 2027 is a Saturday: filing on Monday the 17th is timely. -/
example : deadlineA { kind := .general, year := 2027, filed := date 2027 5 17 }
      = date 2027 5 15 ∧
    lastDayToFile noHolidays { kind := .general, year := 2027, filed := date 2027 5 17 }
      = date 2027 5 17 := by decide

/-- The 125th day after a claimed November 1, 2026 notice is Saturday, March 6,
2027: a (c-3) filing on Monday the 8th is timely (§ 1.06), so the finding
postpones delinquency to March 15 and the filing is heard in full under (c). On
Tuesday the 9th it is out of time under (c-3). -/
example :
    let f : Facts :=
      { year := 2026, filed := date 2027 3 8, under41411 := true,
        claimedFirstNotice := date 2026 11 1, boardFoundAllFailed := true,
        boardFirstDelivered := date 2026 11 10 }
    hearingOn noHolidays f = .full ∧
    hearingOn noHolidays { f with filed := date 2027 3 9 } = .none := by decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `deadlineA`, `general_and_specific_deadlines_differ`. -/
def specificOverGeneral : OpenQuestion where
  sections := [(.TX, "41.44")]
  question := "Does a protest named in § 41.44(a)(2)-(5) (for example, a change in the \
    appraisal records) also have the benefit of (a)(1)'s later of May 15 or 30 days after \
    the § 25.19 notice, given that (a)(1) is not limited by kind of protest and the list \
    is joined by 'or'?"
  assumed := "No: the specific subdivision's 30-day deadline alone applies (`deadlineA`)."

/-- `a1`, and every deadline for a `.general` protest. -/
def noValueNotice : OpenQuestion where
  sections := [(.TX, "41.44"), (.TX, "25.19")]
  question := "Under § 41.44(a)(1), when no notice under § 25.19 was delivered, is the \
    deadline May 15?"
  assumed := "Yes: with no delivery date, 'whichever is later' leaves May 15 (`a1`)."

/-- `c`, `hearing`, `bWide`, `c_second_sentence_readings_differ`. -/
def landUseAfterApproval : OpenQuestion where
  sections := [(.TX, "41.44")]
  question := "Does the second sentence of § 41.44(c) (an (a)(3) protest is heard 'without \
    regard to whether the appraisal records are approved') lift the records-approval \
    cutoff of (b) for a late (a)(3) protest shown to have good cause?"
  assumed := "No: it confirms that a timely (a)(3) protest is heard after approval; (b) \
    keeps its cutoff (`b`, not `bWide`)."

/-- `delinquencyDate`, `delinquencyDateOn`, `c`, `c1`, `c2`, `hearing`,
`c3_claim_and_finding_differ`. -/
def postponedDateReach : OpenQuestion where
  sections := [(.TX, "41.44"), (.TX, "41.4115")]
  question := "When the board finds under § 41.44(c-3) that all taxing units failed to \
    timely deliver a tax bill, does the postponed delinquency date ('for the purposes of \
    this section') apply to (c), (c-1) and (c-2), so that a § 41.411 protest filed before \
    the postponed date gets a full hearing under (c), even though (c-3) begins \
    'Notwithstanding Subsection (c)' and grants a hearing 'solely on the issue' of the bill?"
  assumed := "Yes: the postponed date replaces the delinquency date in (c), (c-1) and \
    (c-2), and a (c-3) filing is re-tested under (c) (`delinquencyDate`, `hearing`)."

theorem specificOverGeneral_settled : Settled specificOverGeneral := sorry
theorem postponedDateReach_settled : Settled postponedDateReach := sorry

def noValueNotice_statute : StatuteAnswer noValueNotice where
  citation := "Tex. Tax Code § 41.44(a)(1)"
  code := .TX
  sect := "41.44"
  words := "not later than May 15 or the 30th day after the date that notice to the property owner was \
    delivered to the property owner as provided by Section 25.19, whichever is later"
  holding := "Yes. With no delivery there is no 30th day after delivery, leaving May 15. An owner who \
    was entitled to a notice and did not get it has the separate remedy of a § 41.411 protest \
    under § 41.44(c)."
  changed := false

theorem landUseAfterApproval_settled : Settled landUseAfterApproval := sorry

/-- `beforeDelinquencyOn`. -/
def filingBeforeDelinquencyRolls : OpenQuestion where
  sections := [(.TX, "1.06"), (.TX, "41.44")]
  question := "§ 41.44(c), (c-1) and (c-2) allow a filing made before the date the taxes \
    become delinquent. When the day before that date is a weekend or holiday, does § 1.06 \
    allow filing on the next business day?"
  assumed := "Yes (`hearingOn`)."

def filingBeforeDelinquencyRolls_statute : StatuteAnswer filingBeforeDelinquencyRolls where
  citation := "Tex. Tax Code § 1.06"
  code := .TX
  sect := "1.06"
  words := "An act is timely if: (1) the last day for the performance of the act is: (A) a Saturday, \
    Sunday, or legal state or national holiday; or (B) in the case of a payment of taxes \
    imposed by a taxing unit, a day on which the office of the collector for the taxing unit \
    is closed; and (2) the act is performed on the next regular business day."
  holding := "Yes. Filing 'prior to the date' of delinquency makes the day before it the last day to \
    file. If that day is a weekend or holiday, § 1.06, in the same title as § 41.44, makes a \
    filing on the next regular business day timely."
  changed := false

end CaseLaw

end TxLaw.Rules.TX.PropertyTaxProtestDeadline
