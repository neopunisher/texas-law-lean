import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code §§ 16.001–16.004, 16.051: limitation periods for personal actions

How long a person has to bring a civil suit, and what a legal disability does
to that time. Written from the official text as downloaded (current through
2025), in three passes:

1. **Types** – calendar dates, kinds of action, the facts about the plaintiff.
2. **The text, clause by clause** – §§ 16.002, 16.003, 16.004 and 16.051 as
   tests named after their subdivisions (`s002a` is § 16.002(a)), then
   § 16.001. The three sections § 16.003(a) excepts (§§ 16.010, 16.0031,
   16.0045) are read as far as the exception needs.
3. **Statements and proofs**.

The unit is one cause of action, already characterized: whether a petition
states "debt" or "fraud" is a question for the court and is an input here.
The day the cause of action accrues is an input too.

Things the text leaves open are stated rather than settled quietly:

* § 16.0045(a) (30 years) and (b) (5 years) can both cover one injury
  (`s0045_a_and_b_both_apply`). Only (b)(3) has words keeping them apart.
* § 16.0045(a) and (b) speak of "suit for personal injury", and § 16.003(b)
  has no exception clause, yet § 16.0045(c) sets the accrual day for a death
  action arising from the same conduct. This file gives that death action
  § 16.0045's periods, so that (c) has effect (Gov't Code § 311.021(2)); it is
  recorded as a choice at `s0045a`, not as a gap.
* § 16.001(b) does not say how the excluded time is taken out (see `runsFrom`).
* Whether an action is "a personal action" (§ 16.001(b)) is an input.

One action has no period at all: an owner's suit to quiet title against a lien
on the homestead that is invalid under Tex. Const. art. XVI, § 50(c) ("No ...
lien on the homestead shall ever be valid unless it secures a debt described by
this section"). § 16.051's words do not except it; the constitution is read over
them, as *Wood v. HSBC Bank USA*, 505 S.W.3d 542 (Tex. 2016), held (see
`s50c`). Whether the lien is invalid is an input, through the choice of `Action`.

Not modelled: characterization and accrual (including the discovery rule and
§ 16.0031); recovery of real property (Subchapter B, § 16.022); express
periods outside §§ 16.002–16.004, 16.010 and 16.0045; a disability that never
ends; § 16.0045(d); what else a borrower claims on an invalid homestead lien
(forfeiture, damages); death, absence and the other rules of Subchapter D
except § 16.072; which days are holidays and which days the county offices are
closed (both inputs). § 16.072, which extends a period whose last day is a
Saturday, Sunday, or holiday, is applied by `lastDayOn` and `timely`; `lastDay`
is the day the period ends before that extension. This is a reading aid, not
legal advice.
-/

namespace TxLaw.Rules.CP.CivilLimitations

/-! ## 1. Types -/

/-- The kinds of action the block names, one constructor per item of text. -/
inductive Action where
  /-- § 16.002(a) -/
  | maliciousProsecution | libel | slander | breachOfPromiseOfMarriage
  /-- § 16.002(b): to set aside a sale of property seized under Tax Code ch. 33, subch. E. -/
  | setAsideSeizureSale
  /-- § 16.003(a) -/
  | trespassInjuryToProperty | conversion | takingOrDetaining | personalInjury
  | forcibleEntryAndDetainer | forcibleDetainer
  /-- § 16.003(b) -/
  | injuryResultingInDeath
  /-- § 16.004(a)(1)–(5) -/
  | specificPerformanceRealProperty | penalBondRealProperty | debt | fraud | breachOfFiduciaryDuty
  /-- § 16.004(b): on the bond of an executor, administrator, or guardian. -/
  | fiduciaryBond
  /-- § 16.004(c) -/
  | partnershipAccounts | openOrStatedAccount | mutualCurrentAccount
  /-- § 16.010(a), which § 16.003(a) excepts. -/
  | tradeSecrets
  /-- § 16.051: "an action for the recovery of real property". -/
  | recoveryOfRealProperty
  /-- Any other action that has an express limitations period somewhere else. -/
  | otherWithExpressPeriod
  /-- Any other action with no express limitations period. -/
  | otherWithoutExpressPeriod
  /-- Tex. Const. art. XVI, § 50(c): an owner's suit to quiet title against a
  lien on the homestead that secures no "debt described by this section", a
  home-equity lien with an uncured defect among them. A lien that is compliant
  or cured is not this action. -/
  | quietTitleInvalidHomesteadLien
  deriving DecidableEq, Repr

/-- The provisions § 16.0045 lists, one constructor per item of (a) and (b). -/
inductive ListedOffense where
  /-- (a)(1): "Section 22.011(a)(2), Penal Code (sexual assault of a child)" -/
  | sexualAssaultOfChild
  /-- (a)(2): "Section 22.021(a)(1)(B), Penal Code (aggravated sexual assault of a child)" -/
  | aggravatedSexualAssaultOfChild
  /-- (a)(3): "Section 21.02, Penal Code (continuous sexual abuse of young child
  or disabled individual)" -/
  | continuousSexualAbuse
  /-- (a)(4): "Section 20A.02(a)(7)(A), (B), (C), (D), or (H) or Section
  20A.02(a)(8), Penal Code ... (certain sexual trafficking)" -/
  | certainSexualTrafficking
  /-- (a)(5): "Section 43.05(a)(2) or (3), Penal Code (compelling prostitution
  by a child or disabled individual)" -/
  | compellingProstitutionByChild
  /-- (a)(6): "Section 21.11, Penal Code (indecency with a child)" -/
  | indecencyWithChild
  /-- (b)(1): "Section 22.011(a)(1), Penal Code (sexual assault)" -/
  | sexualAssault
  /-- (b)(2): "Section 22.021(a)(1)(A), Penal Code (aggravated sexual assault)" -/
  | aggravatedSexualAssault
  /-- (b)(3): "Section 20A.02, Penal Code (trafficking of persons), other than
  conduct described by Subsection (a)(4)" -/
  | otherTrafficking
  /-- (b)(4): "Section 43.05(a)(1), Penal Code (compelling prostitution)" -/
  | compellingProstitution
  deriving DecidableEq, Repr

/-- Is the provision one of § 16.0045(a)(1)–(6)? The rest are (b)(1)–(4). -/
def ListedOffense.inA : ListedOffense → Bool
  | .sexualAssaultOfChild | .aggravatedSexualAssaultOfChild | .continuousSexualAbuse
  | .certainSexualTrafficking | .compellingProstitutionByChild | .indecencyWithChild => true
  | _ => false

/-- § 16.0045(a): the conduct "violates" a provision listed in (a)(1)–(6). -/
def conductInA (violated : List ListedOffense) : Bool := violated.any (·.inA)

/-- § 16.0045(b): the conduct "violates" a provision listed in (b)(1)–(4). -/
def conductInB (violated : List ListedOffense) : Bool := violated.any (!·.inA)

/-- One cause of action. -/
structure Claim where
  action : Action
  /-- § 16.0045(a)–(b): the listed provisions violated by the conduct the
  injury "arises as a result of"; for a death action, § 16.0045(c) "conduct
  described by Subsection (a) or (b)". Empty if none. One act can violate a
  provision of each list (`s0045_a_and_b_both_apply`). -/
  conduct : List ListedOffense := []
  deriving DecidableEq, Repr

/-- The day a period is counted from. -/
inductive Clock where
  /-- "the day the cause of action accrues" -/
  | accrual
  /-- § 16.002(b): "the date the property is sold" -/
  | sale
  /-- § 16.004(b): "the day of the death, resignation, removal, or discharge" -/
  | endOfOffice
  /-- § 16.010(a): "discovered or by the exercise of reasonable diligence should have been" -/
  | discovery
  deriving DecidableEq, Repr

/-- A limitations period: suit "not later than" `years` years after the clock's day. -/
structure Period where
  years : Nat
  clock : Clock := .accrual
  deriving DecidableEq, Repr

/-- § 16.001(a): the two legal disabilities. -/
inductive Disability where
  /-- (a)(1): "younger than 18 years of age, regardless of whether the person
  is married". `turns18` is the 18th birthday. -/
  | minor (turns18 : Day)
  /-- (a)(2): "of unsound mind", from `arises` up to but not including `ends`. -/
  | unsoundMind (arises ends : Day)
  deriving DecidableEq, Repr

/-- The first day the person is no longer under the disability. -/
def Disability.endsOn : Disability → Day
  | .minor turns18 => turns18
  | .unsoundMind _ ends => ends

/-- What the block asks about one claim and the person who holds it. -/
structure Facts where
  claim : Claim
  /-- The day the claim's clock names (`Period.clock`): the accrual day, or
  for §§ 16.002(b), 16.004(b) and 16.010(a) the sale, end of office, or
  discovery day. -/
  start : Day
  /-- § 16.001(b): the day "the cause of action accrues", on which the
  disability is tested. Only needed where the clock is not accrual
  (§§ 16.002(b), 16.004(b), 16.010(a)), whose sections do not say when the
  action accrues; `none` means it is `start`. -/
  accrues : Option Day := none
  /-- § 16.001(b): "a person entitled to bring a personal action". Whether
  the action is a personal one is characterization, left as an input. -/
  personalAction : Bool := true
  /-- Every legal disability the person has ever been under (§ 16.001(a)). -/
  disabilities : List Disability := []

/-! ## 2. The text, clause by clause -/

/-! ### §§ 16.002–16.004, 16.051: which period -/

/-- § 16.002(a): "malicious prosecution, libel, slander, or breach of promise
of marriage" – one year after accrual. -/
def s002a (c : Claim) : Bool :=
  match c.action with
  | .maliciousProsecution | .libel | .slander | .breachOfPromiseOfMarriage => true
  | _ => false

/-- § 16.002(b): "to set aside a sale of property seized under Subchapter E,
Chapter 33, Tax Code" – one year "after the date the property is sold". -/
def s002b (c : Claim) : Bool := c.action == .setAsideSeizureSale

/-- Personal injury, or (§ 16.0045(c)) "an action for injury resulting in
death arising as a result of conduct described by Subsection (a) or (b)". -/
def injuryOrDeath (c : Claim) : Bool :=
  c.action == .personalInjury || c.action == .injuryResultingInDeath

/-- § 16.0045(a): "suit for personal injury ... if the injury arises as a
result of conduct that violates" a listed provision – 30 years after accrual.
**A choice:** the death action of § 16.0045(c) is given this period too.
(a) says "personal injury" and § 16.003(b) has no exception clause, so the
words alone would leave the death action at two years. But § 16.003(b)
already fixes the same accrual day, so on that reading (c) would do nothing;
Gov't Code § 311.021(2) (applied by § 1.002) presumes "the entire statute is
intended to be effective", and § 16.0045(d) speaks of "a limitations period
under this section" for that action as for any other. -/
def s0045a (c : Claim) : Bool := injuryOrDeath c && conductInA c.conduct

/-- § 16.0045(b): the same for its own list – five years after accrual. The
death action is read in as for (a). -/
def s0045b (c : Claim) : Bool := injuryOrDeath c && conductInB c.conduct

/-- § 16.010(a): "misappropriation of trade secrets" – three years from
discovery. In this model it is its own kind of action, so the "Except as
provided by Sections 16.010, ..." of § 16.003(a) is met by classification. -/
def s010a (c : Claim) : Bool := c.action == .tradeSecrets

/-- § 16.003(a): "trespass for injury to the estate or to the property of
another, conversion of personal property, taking or detaining the personal
property of another, personal injury, forcible entry and detainer, and forcible
detainer" – two years after accrual, "except as provided by Sections 16.010,
16.0031, and 16.0045". § 16.0031 moves the accrual day, not the period. -/
def s003a (c : Claim) : Bool :=
  (match c.action with
    | .trespassInjuryToProperty | .conversion | .takingOrDetaining | .personalInjury
    | .forcibleEntryAndDetainer | .forcibleDetainer => true
    | _ => false)
  && !(s0045a c || s0045b c)

/-- § 16.003(b): "an action for injury resulting in death" – two years after
accrual, which is "on the death of the injured person". Unlike (a), (b) has no
"except as provided" clause. **A choice:** a death action arising from conduct
in § 16.0045(a) or (b) is left to § 16.0045 (see `s0045a` for why). -/
def s003b (c : Claim) : Bool :=
  c.action == .injuryResultingInDeath && !(s0045a c || s0045b c)

/-- § 16.004(a): "(1) specific performance of a contract for the conveyance of
real property; (2) penalty or damages on the penal clause of a bond to convey
real property; (3) debt; (4) fraud; or (5) breach of fiduciary duty" – four
years after accrual. -/
def s004a (c : Claim) : Bool :=
  match c.action with
  | .specificPerformanceRealProperty | .penalBondRealProperty | .debt | .fraud
  | .breachOfFiduciaryDuty => true
  | _ => false

/-- § 16.004(b): "on the bond of an executor, administrator, or guardian" –
four years "after the day of the death, resignation, removal, or discharge". -/
def s004b (c : Claim) : Bool := c.action == .fiduciaryBond

/-- § 16.004(c): "against his partner for a settlement of partnership
accounts", "on an open or stated account, or on a mutual and current account
concerning the trade of merchandise between merchants or their agents or
factors" – four years after accrual, which is "on the day that the dealings
in which the parties were interested together cease". -/
def s004c (c : Claim) : Bool :=
  match c.action with
  | .partnershipAccounts | .openOrStatedAccount | .mutualCurrentAccount => true
  | _ => false

/-- Does the action have an "express limitations period" (§ 16.051)? Either
one of the clauses above, or one outside this file. -/
def expressPeriod (c : Claim) : Bool :=
  s002a c || s002b c || s003a c || s003b c || s004a c || s004b c || s004c c
    || s010a c || s0045a c || s0045b c || c.action == .otherWithExpressPeriod

/-- Tex. Const. art. XVI, § 50(c): "No mortgage, trust deed, or other lien on
the homestead shall ever be valid unless it secures a debt described by this
section". No limitations period cuts off the owner's suit to quiet title
against such a lien. The words speak of validity, not of limitations; the
step from "shall ever be valid" to no period is the Supreme Court's in *Wood v.
HSBC Bank USA*, 505 S.W.3d 542 (Tex. 2016) (three justices dissenting, who
would have applied § 16.051). -/
def s50c (c : Claim) : Bool := c.action == .quietTitleInvalidHomesteadLien

/-- § 16.051: "Every action for which there is no express limitations period,
except an action for the recovery of real property" – four years after accrual.
An action that § 50(c) of the constitution leaves open without limit (`s50c`)
is not reached either. -/
def s051 (c : Claim) : Bool :=
  !expressPeriod c && c.action != .recoveryOfRealProperty && !s50c c

/-- Every period some clause gives this claim. -/
def applies (c : Claim) (p : Period) : Bool :=
  (s002a c && p == ⟨1, .accrual⟩) || (s002b c && p == ⟨1, .sale⟩)
    || (s003a c && p == ⟨2, .accrual⟩) || (s003b c && p == ⟨2, .accrual⟩)
    || (s004a c && p == ⟨4, .accrual⟩) || (s004b c && p == ⟨4, .endOfOffice⟩)
    || (s004c c && p == ⟨4, .accrual⟩) || (s010a c && p == ⟨3, .discovery⟩)
    || (s0045a c && p == ⟨30, .accrual⟩) || (s0045b c && p == ⟨5, .accrual⟩)
    || (s051 c && p == ⟨4, .accrual⟩)

/-- The period, where this file has one. `none` means the answer lies outside
it, or that there is no period at all (`s50c`); `timely` tells the two apart.
**A choice:** when § 16.0045(a) and (b) both cover the injury, (a) is
taken. (a) lists the narrower offenses (a child or disabled victim), and a
special provision prevails over a general one (Gov't Code § 311.026). Read as
two commands to be obeyed together, the text would give five years instead. -/
def period (c : Claim) : Option Period :=
  if s0045a c then some ⟨30, .accrual⟩
  else if s0045b c then some ⟨5, .accrual⟩
  else if s002a c then some ⟨1, .accrual⟩
  else if s002b c then some ⟨1, .sale⟩
  else if s003a c || s003b c then some ⟨2, .accrual⟩
  else if s010a c then some ⟨3, .discovery⟩
  else if s004b c then some ⟨4, .endOfOffice⟩
  else if s004a c || s004c c || s051 c then some ⟨4, .accrual⟩
  else none

/-! ### § 16.001: legal disability -/

/-- § 16.001(a): is the person under this legal disability on `day`? "(1)
younger than 18 years of age ... or (2) of unsound mind". -/
def s001a (d : Disability) (day : Day) : Bool :=
  match d with
  | .minor turns18 => decide (day < turns18)
  | .unsoundMind arises ends => decide (arises ≤ day) && decide (day < ends)

/-- § 16.001(b): the disabilities whose time "is not included" – those "a
person entitled to bring a personal action" is under "when the cause of
action accrues"; none if the action is not a personal one. (c) and (d) are why
nothing else is on the list: a disability that arises later is neither tacked
on nor suspends the period. **A choice:** when two disabilities exist on the
accrual day, each is counted under (b) in its own right; that is not tacking,
because neither is needed to reach the other. Gribble v. Layton (Tex. App.—Houston
[14th Dist.] 2012) so held for a minor of unsound mind from birth
(`CaseLaw.concurrentDisabilitiesNotTacking_ruling`). -/
def s001b (personal : Bool) (accrual : Day) (ds : List Disability) : List Disability :=
  if personal then ds.filter (s001a · accrual) else []

/-- The day the period is counted from once § 16.001(b) is applied: the
clock's day, or the day the last disability on (b)'s list ends, if later.
**A choice:** (b) says only that the time "is not included". This takes the
whole period to run from the day the disability ends, as § 16.022(c) says in
terms for real property ("after the termination of the legal disability, a
person has the same time"). Counting from the last day of disability instead
would end the period one day sooner. Where the clock starts after accrual
(say, on discovery) and the disability is over by then, no time of disability
falls in the period and nothing is excluded. -/
def runsFrom (start : Day) (ds : List Disability) : Day :=
  ds.foldl (fun acc d => acc.later d.endsOn) start

/-- The day the cause of action accrues (`Facts.accrues`, else `start`). -/
def Facts.accrual (f : Facts) : Day := f.accrues.getD f.start

/-- The last day of the limitations period, where this file gives a period,
before § 16.072 extends it (`lastDayOn` applies that). "Not later
than" includes the day itself. § 16.001(b) is applied to every period here:
its words are "a limitations period", without limit. It sits in Subchapter A
and the residual period in Subchapter C, but "for the purposes of this
subchapter" in (a) limits only the definition, which (b) uses within A.

A period of years ends on the same month and day (Core's `plusYears`): Gov't
Code § 311.014(c), which applies here by § 1.002, ends it "on the same numerical
day in the concluding month", or on the month's last day if it has no such day.
Only February 29 can lack its day. -/
def lastDay (f : Facts) : Option Day :=
  (period f.claim).map fun p =>
    plusYears (runsFrom f.start (s001b f.personalAction f.accrual f.disabilities)) p.years

/-- § 16.072: "If the last day of a limitations period under any statute of
limitations falls on a Saturday, Sunday, or holiday, the period for filing suit
is extended to include the next day that the county offices are open for
business." `holiday` marks the holidays; `closed` marks the weekdays on which
the county offices are not open, which are the holidays unless a case says
otherwise. The offices are taken not to open on a Saturday or Sunday. -/
def s072 (holiday closed : Holidays) (d : Day) : Day :=
  if isWeekend d || holiday d then (d.plus 1).rollPast (fun x => isWeekend x || closed x) else d

/-- The last day to bring suit: `lastDay`, extended by § 16.072. -/
def lastDayOn (holiday : Holidays) (f : Facts) (closed : Holidays := holiday) : Option Day :=
  (lastDay f).map (s072 holiday closed)

/-- Is a suit filed on `filed` in time? "Not later than" includes the last day,
as § 16.072 extends it (`lastDayOn`). With no `holiday` given only Saturdays and
Sundays are passed over, so a case must supply a holiday that falls on the last
day, or on a day the extension would otherwise stop at.
A suit with no limitations period (`s50c`) is in time whenever filed; `none`
means this file has no answer. -/
def timely (f : Facts) (filed : Day) (holiday : Holidays := noHolidays)
    (closed : Holidays := holiday) : Option Bool :=
  if s50c f.claim then some true
  else (lastDayOn holiday f closed).map fun d => decide (filed ≤ d)

/-! ## 3. Statements and proofs -/

/-- Every section read for this file. -/
def cites : List (Code × String) :=
  [(.CP, "1.002"), (.CP, "16.001"), (.CP, "16.002"), (.CP, "16.003"), (.CP, "16.0031"),
   (.CP, "16.004"), (.CP, "16.0045"), (.CP, "16.010"), (.CP, "16.022"), (.CP, "16.027"),
   (.CP, "16.028"), (.CP, "16.051"), (.CP, "16.062"), (.CP, "16.063"), (.CP, "16.072"),
   (.GV, "311.002"), (.GV, "311.005"), (.GV, "311.014"), (.GV, "311.021"), (.GV, "311.026"),
   (.TX, "33.54"), (.TX, "33.94"), (.TX, "33.95"), (.PE, "22.011"), (.CN, "16.50")]

#guard citesExist cites

/-- Every section the block's five sections point to, and those point to in
turn: Tax Code ch. 33 subch. E (§ 16.002(b)); §§ 16.010, 16.0031, 16.0045
(§ 16.003(a)); ch. 90 (§ 16.0031); the Penal Code (§ 16.0045). None dangles. -/
def pointsTo : List (Code × String) :=
  [(.TX, "33.91"), (.TX, "33.911"), (.TX, "33.912"), (.TX, "33.92"), (.TX, "33.93"),
   (.TX, "33.94"), (.TX, "33.95"), (.CP, "16.010"), (.CP, "16.0031"), (.CP, "16.0045"),
   (.CP, "90.001"), (.CP, "90.003"), (.CP, "90.004"), (.CP, "90.010"), (.PE, "22.011"),
   (.PE, "22.021"), (.PE, "21.02"), (.PE, "20A.02"), (.PE, "43.05"), (.PE, "21.11")]

#guard citesExist pointsTo

/-! ### Which period -/

/-- Each claim gets exactly the period `period` reports and no other, as long
as § 16.0045(a) and (b) do not both cover it. No kind of action is named in
two of the lists of §§ 16.002–16.004, and § 16.051 takes only what they leave. -/
theorem one_period (c : Claim) (p : Period) (h : (s0045a c && s0045b c) = false) :
    applies c p = true ↔ period c = some p := by
  obtain ⟨a, l⟩ := c
  cases a <;> cases hx : conductInA l <;> cases hy : conductInB l <;>
    simp_all [applies, period, s002a, s002b, s003a, s003b, s004a, s004b, s004c, s010a,
      s0045a, s0045b, injuryOrDeath, s50c, s051, expressPeriod] <;>
    exact eq_comm

/-- This file gives no period to exactly three kinds of action: recovery of
real property, which § 16.051 excepts; actions whose express period is
somewhere else; and the § 50(c) quiet-title suit, which has none. Nothing else
falls through. -/
theorem no_period_only_for (c : Claim) :
    period c = none ↔
      c.action = .recoveryOfRealProperty ∨ c.action = .otherWithExpressPeriod ∨
        c.action = .quietTitleInvalidHomesteadLien := by
  obtain ⟨a, l⟩ := c
  cases a <;> cases hx : conductInA l <;> cases hy : conductInB l <;>
    simp [period, s002a, s002b, s003a, s003b, s004a, s004b, s004c, s010a,
      s0045a, s0045b, injuryOrDeath, s50c, s051, expressPeriod, hx, hy]

/-- **The § 50(c) suit is never late**, whenever filed and whenever the lien
was made. -/
theorem homestead_lien_never_barred (f : Facts) (filed : Day) (h : s50c f.claim = true)
    (holiday closed : Holidays) :
    period f.claim = none ∧ timely f filed holiday closed = some true := by
  refine ⟨(no_period_only_for _).mpr (Or.inr (Or.inr ?_)), by simp [timely, h]⟩
  simpa [s50c] using h

/-- **§ 16.0045(a) and (b) can both apply.** A sexual assault of a child
without consent violates Penal Code § 22.011(a)(2), listed in (a)(1), and
§ 22.011(a)(1), listed in (b)(1). The text then says both "not later than 30
years" and "not later than five years". Only (b)(3) is worded to stay clear
of (a). `period` records the choice made. -/
theorem s0045_a_and_b_both_apply :
    ∃ c : Claim, applies c ⟨30, .accrual⟩ = true ∧ applies c ⟨5, .accrual⟩ = true :=
  ⟨{ action := .personalInjury, conduct := [.sexualAssaultOfChild, .sexualAssault] }, by decide⟩

-- The choice at `s0045a`: a death from conduct in § 16.0045(a) takes 30 years
-- (accruing at death, § 16.0045(c)); a death from other conduct, § 16.003(b)'s two.
example :
    period { action := .injuryResultingInDeath, conduct := [.indecencyWithChild] }
      = some ⟨30, .accrual⟩ ∧
    period { action := .injuryResultingInDeath } = some ⟨2, .accrual⟩ := by
  decide

-- Which list the provision is on decides the period: trafficking of the kinds
-- (a)(4) names takes 30 years, other trafficking under (b)(3) five.
example :
    period { action := .personalInjury, conduct := [.certainSexualTrafficking] }
      = some ⟨30, .accrual⟩ ∧
    period { action := .personalInjury, conduct := [.otherTrafficking] } = some ⟨5, .accrual⟩ ∧
    period { action := .personalInjury } = some ⟨2, .accrual⟩ := by
  decide

/-- Only § 16.0045 gives more years than the residual four. Being named in
§§ 16.002–16.004 or § 16.010 never gives more years; it can only give fewer or
change the day they are counted from. -/
theorem only_0045_outlasts_residual (c : Claim) (p : Period)
    (h : period c = some p) (h4 : 4 < p.years) :
    (c.action = .personalInjury ∨ c.action = .injuryResultingInDeath) ∧
      (conductInA c.conduct = true ∨ conductInB c.conduct = true) := by
  obtain ⟨a, l⟩ := c
  cases a <;> cases hx : conductInA l <;> cases hy : conductInB l <;>
    simp [period, s002a, s002b, s003a, s003b, s004a, s004b, s004c, s010a,
      s0045a, s0045b, injuryOrDeath, s50c, s051, expressPeriod, hx, hy] at h ⊢ <;>
    (subst h; simp at h4)

/-- The residual period is four years from accrual (§ 16.051). -/
theorem residual_is_four (c : Claim) (h : s051 c = true) : period c = some ⟨4, .accrual⟩ := by
  obtain ⟨a, l⟩ := c
  cases a <;> cases hx : conductInA l <;> cases hy : conductInB l <;>
    simp_all [period, s002a, s002b, s003a, s003b, s004a, s004b, s004c, s010a,
      s0045a, s0045b, injuryOrDeath, s50c, s051, expressPeriod]

/-- Every action on § 16.004's four-year list gets four years, never cut down
by another clause. -/
theorem four_year_list_is_four (c : Claim) (h : (s004a c || s004b c || s004c c) = true) :
    (period c).map Period.years = some 4 := by
  obtain ⟨a, l⟩ := c
  cases a <;> cases hx : conductInA l <;> cases hy : conductInB l <;>
    simp_all [period, s002a, s002b, s003a, s003b, s004a, s004b, s004c, s010a,
      s0045a, s0045b, injuryOrDeath, s50c, s051, expressPeriod]

/-- **The residual period is never shorter than a listed period of four years**
(nor longer): § 16.051 and § 16.004 give the same number of years. -/
theorem residual_matches_four_year_list (c c' : Claim) (h : s051 c = true)
    (h' : (s004a c' || s004b c' || s004c c') = true) :
    (period c).map Period.years = (period c').map Period.years := by
  rw [residual_is_four c h, four_year_list_is_four c' h']; rfl

/-! ### Dates -/

-- Accrual on 29 February 2024: two years end on 28 February 2026, four on 29 February 2028.
example : plusYears (date 2024 2 29) 2 = date 2026 2 28 ∧ plusYears (date 2024 2 29) 4 = date 2028 2 29 := by
  decide

/-! ### Saturdays, Sundays and holidays -/

/-- § 16.072 only ever adds time. -/
theorem le_s072 (holiday closed : Holidays) (d : Day) : d ≤ s072 holiday closed d := by
  unfold s072
  split
  · exact Nat.le_trans (Nat.le_succ d.n) (LawCore.Day.le_rollPast _ _ _)
  · exact Nat.le_refl _

/-- A last day that is not a Saturday, Sunday, or holiday stays where it is, even
if the county offices are closed on it. -/
theorem s072_only_weekends_and_holidays (holiday closed : Holidays) (d : Day)
    (hw : isWeekend d = false) (hh : holiday d = false) : s072 holiday closed d = d := by
  simp [s072, hw, hh]

/-! ### Legal disability -/

theorem le_foldl_later (l : List Disability) (s acc : Day) (h : s ≤ acc) :
    s ≤ l.foldl (fun acc d => acc.later d.endsOn) acc := by
  induction l generalizing acc with
  | nil => exact h
  | cons d tl ih => exact ih _ (Nat.le_trans h (Day.le_later acc d.endsOn))

/-- § 16.001(b) only ever moves the start forward. -/
theorem le_runsFrom (start : Day) (ds : List Disability) : start ≤ runsFrom start ds :=
  le_foldl_later _ _ _ (Nat.le_refl start.n)

/-- A legal disability never costs the plaintiff time: the last day with
disabilities is no earlier than it would be for a person with none. -/
theorem disability_never_shortens (f : Facts) (p : Period) (h : period f.claim = some p) :
    ∃ d, lastDay f = some d ∧ plusYears f.start p.years ≤ d :=
  ⟨plusYears (runsFrom f.start (s001b f.personalAction f.accrual f.disabilities)) p.years,
    by simp [lastDay, h],
    plusYears_mono (Nat.le_refl _) (le_runsFrom _ _)⟩

/-- **A minor's last day is the 18th birthday plus the period.** The accrual
day drops out: a personal claim that accrued at age 3 and one that accrued at
age 17 expire together, provided the clock has started by the birthday. -/
theorem minor_lastDay (f : Facts) (p : Period) (turns18 : Day)
    (hp : period f.claim = some p) (hd : f.disabilities = [.minor turns18])
    (hpa : f.personalAction = true) (hm : f.accrual < turns18) (hs : f.start ≤ turns18) :
    lastDay f = some (plusYears turns18 p.years) := by
  simp [lastDay, hp, hd, hpa, runsFrom, s001b, s001a, hm, Day.later, hs, Disability.endsOn]

/-- **§ 16.001(c) and (d): tacking adds nothing.** A disability the person was
not under on the accrual day changes no deadline, whenever it arises and
however long it lasts. That covers unsound mind setting in during minority
(c) and after the period has begun to run (d). This holds by construction of
`s001b`, which looks only at the accrual day; `no_tacking` below is a case. -/
theorem later_disability_adds_nothing (f : Facts) (d : Disability)
    (h : s001a d f.accrual = false) :
    lastDay { f with disabilities := d :: f.disabilities } = lastDay f := by
  cases hp : f.personalAction <;>
    simp [lastDay, runsFrom, s001b, Facts.accrual, hp] at h ⊢ <;> simp [h]

/-- One day decides. A two-year personal injury claim accrues on 2 June 2020.
If the plaintiff was of unsound mind that day and until 1 March 2025, the last
day is 1 March 2027. If the unsoundness set in a day after accrual, § 16.001(d)
applies and the last day is 2 June 2022. -/
theorem one_day_decides :
    lastDay { claim := { action := .personalInjury }, start := date 2020 6 2,
              disabilities := [.unsoundMind (date 2020 6 2) (date 2025 3 1)] } = some (date 2027 3 1) ∧
    lastDay { claim := { action := .personalInjury }, start := date 2020 6 2,
              disabilities := [.unsoundMind (date 2020 6 3) (date 2025 3 1)] } = some (date 2022 6 2) := by
  decide

/-- **§ 16.001(c): no tacking.** A debt accrues on 15 March 2024 to a minor who
turns 18 on 4 July 2025 and becomes of unsound mind on 1 September 2024,
until 1 February 2031. The last day is four years after the birthday; tacking
the unsoundness on would have given four years after 1 February 2031. -/
theorem no_tacking :
    lastDay { claim := { action := .debt }, start := date 2024 3 15,
              disabilities := [.minor (date 2025 7 4), .unsoundMind (date 2024 9 1) (date 2031 2 1)] }
      = some (date 2029 7 4) ∧
    plusYears (date 2031 2 1) 4 = date 2035 2 1 := by
  decide

-- The residual period with a minor: four years after the 18th birthday, not after accrual.
example :
    lastDay { claim := { action := .otherWithoutExpressPeriod }, start := date 2020 9 1,
              disabilities := [.minor (date 2030 5 10)] } = some (date 2034 5 10) := by
  decide
-- An action that is not a personal one: § 16.001(b) does not reach it.
example :
    lastDay { claim := { action := .otherWithoutExpressPeriod }, start := date 2020 9 1,
              personalAction := false, disabilities := [.minor (date 2030 5 10)] }
      = some (date 2024 9 1) := by
  decide
-- Trade secrets misappropriated on 1 January 2020 from a minor who turns 18 on
-- 1 January 2021. Discovered on 1 January 2023, after the disability ended: three
-- years from discovery. Discovered on 1 June 2020, during it: three years from the birthday.
example :
    lastDay { claim := { action := .tradeSecrets }, start := date 2023 1 1,
              accrues := some (date 2020 1 1), disabilities := [.minor (date 2021 1 1)] }
      = some (date 2026 1 1) ∧
    lastDay { claim := { action := .tradeSecrets }, start := date 2020 6 1,
              accrues := some (date 2020 1 1), disabilities := [.minor (date 2021 1 1)] }
      = some (date 2024 1 1) := by
  decide

/-! ### Worked cases -/

-- Libel published 15 March 2024: the year ends on Saturday 15 March 2025, so § 16.072
-- carries it to Monday the 17th. Suit that day is in time, on the 18th it is not.
example :
    let libel : Facts := { claim := { action := .libel }, start := date 2024 3 15 }
    lastDay libel = some (date 2025 3 15) ∧
    lastDayOn noHolidays libel = some (date 2025 3 17) ∧
    timely libel (date 2025 3 17) = some true ∧
    timely libel (date 2025 3 18) = some false := by
  decide
-- The same suit, with the county offices also closed on Monday the 17th.
example :
    lastDayOn noHolidays { claim := { action := .libel }, start := date 2024 3 15 }
      (closed := (· == date 2025 3 17)) = some (date 2025 3 18) := by
  decide
-- Trade secrets discovered on 1 January 2021: the last day is Monday 1 January 2024,
-- New Year's Day, so suit on 2 January is in time once the holiday is supplied.
example :
    let secrets : Facts := { claim := { action := .tradeSecrets }, start := date 2021 1 1 }
    lastDay secrets = some (date 2024 1 1) ∧
    timely secrets (date 2024 1 2) (holiday := (· == date 2024 1 1)) = some true ∧
    timely secrets (date 2024 1 2) = some false := by
  decide
-- Libel published 30 December 2022: the year ends on Saturday 30 December 2023, and
-- Monday 1 January 2024 is a holiday, so the period runs through Tuesday the 2nd.
example :
    lastDayOn (· == date 2024 1 1) { claim := { action := .libel }, start := date 2022 12 30 }
      = some (date 2024 1 2) := by
  decide
-- A minor who is also of unsound mind at accrual, until 2031: the later end governs.
example :
    lastDay { claim := { action := .debt }, start := date 2024 3 15,
              disabilities := [.minor (date 2025 7 4), .unsoundMind (date 2020 1 1) (date 2031 2 1)] }
      = some (date 2035 2 1) := by decide
-- Recovery of real property: § 16.051 steps aside and this file has no answer.
example : period { action := .recoveryOfRealProperty } = none := by decide
-- *Wood*: a home-equity lien of 2 July 2004 attacked on 9 July 2012.
example :
    timely { claim := { action := .quietTitleInvalidHomesteadLien }, start := date 2004 7 2 }
      (date 2012 7 9) = some true ∧
    timely { claim := { action := .otherWithoutExpressPeriod }, start := date 2004 7 2 }
      (date 2012 7 9) = some false := by decide

namespace CaseLaw

/-- `s0045a`, `s0045b`, `s003b`, `period`, `lastDay`: the death action's period. -/
def deathActionUnder0045 : OpenQuestion where
  sections := [(.CP, "16.0045"), (.CP, "16.003")]
  question := "Does an action for injury resulting in death arising from conduct listed in \
    § 16.0045(a) or (b) get the 30- or 5-year period of § 16.0045, given that (a) and (b) say \
    \"suit for personal injury\", § 16.0045(c) sets that action's accrual day, and § 16.003(b) \
    (two years) has no exception clause?"
  assumed := "Yes: § 16.0045's periods apply to it (`s0045a`, `s0045b`), and § 16.003(b) does \
    not (`s003b`)."

/-- `period`, `lastDay`: which of § 16.0045(a) and (b) governs when both apply. -/
def aOverB0045 : OpenQuestion where
  sections := [(.CP, "16.0045")]
  question := "When the conduct falls under both § 16.0045(a) (30 years) and § 16.0045(b) \
    (5 years), which period governs?"
  assumed := "(a)'s 30 years, as the more specific provision (`period`)."

/-- `runsFrom`, `lastDay`: how § 16.001(b) takes out the time of disability. -/
def periodRunsFromDisabilityEnd : OpenQuestion where
  sections := [(.CP, "16.001")]
  question := "Under § 16.001(b), \"the time of the disability is not included\": does the whole \
    period run from the day the disability ends, or from the last day of the disability \
    (ending one day sooner)?"
  assumed := "From the day the disability ends (`runsFrom`), so the period ends that many \
    years after the end day."

/-- `s001b`, `runsFrom`: two disabilities existing at accrual. -/
def concurrentDisabilitiesNotTacking : OpenQuestion where
  sections := [(.CP, "16.001")]
  question := "When a person is under two legal disabilities on the day the cause of action \
    accrues (say a minor of unsound mind), does § 16.001(c)'s bar on tacking stop the later-ending \
    one from counting, or does each count under § 16.001(b) in its own right?"
  assumed := "Each counts in its own right; the period runs from the end of the later one \
    (`s001b`, `runsFrom`)."

theorem deathActionUnder0045_settled : Settled deathActionUnder0045 := sorry
theorem aOverB0045_settled : Settled aOverB0045 := sorry
theorem periodRunsFromDisabilityEnd_settled : Settled periodRunsFromDisabilityEnd := sorry

def concurrentDisabilitiesNotTacking_ruling : Ruling concurrentDisabilitiesNotTacking where
  citation := "Gribble v. Layton, 389 S.W.3d 882 (Tex. App.—Houston [14th Dist.] 2012, pet. denied)"
  opinion := 2988198
  court := .appeals
  words := "Further, because Sharon has presented evidence that Michael’s legal disability of \
    unsound mind began at birth, we reject Layton’s argument that Sharon is attempting to \
    “tack” the disability of unsound mind to the disability of minority to impermissibly \
    extend the limitations period."
  holding := "A person who is both a minor and of unsound mind when the cause of action accrues \
    does not tack one disability to the other under § 16.001(c): the unsound-mind disability \
    counts under § 16.001(b) in its own right, so limitations stays tolled after the minority \
    ends for as long as the unsound mind lasts."
  changed := false
  currency := "None: § 16.001 was last amended in 1987 (eff. Sept. 1, 1987), before the 2012 \
    opinion, and the court read subsections (a)–(c) as they stand today."

end CaseLaw

end TxLaw.Rules.CP.CivilLimitations
