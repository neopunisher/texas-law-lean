import TxLaw.Rules.Core
import TxLaw.Rules.CP.CivilLimitations

/-!
# Civil Practice and Remedies Code §§ 16.035, 16.069, 34.001, 73.001, 101.056

Limitations on real property liens, late counterclaims and cross claims,
dormant judgments, what libel is, and the discretionary-powers exclusion of the
Tort Claims Act. Written from the official text as downloaded (current through
2025). The five sections are independent of one another.

**Modelled.**
* § 16.035(a)–(g), with what it refers to: recorded extensions (§ 16.036(a)–(d))
  and their effect on third parties (§ 16.037), death (§ 16.062), rescission of
  an acceleration (§ 16.038), the state's exemption (§ 16.061) and the weekend
  rules (§ 16.072, Gov't Code § 311.014(b)).
* § 16.069(a)–(b), with the requirement courts of appeals add, that the opposing
  party seek affirmative relief.
* § 34.001(a)–(c), with revival (§ 31.006) and the rule that a state or state
  agency judgment does not become dormant (Prop. Code § 52.006(b), S.B. 300 of
  2007, which reaches a judgment not dormant on April 23, 2007, and later ones).
* § 73.001, all four tendencies.
* § 101.056(1)–(2), and the reading of it that the Supreme Court of Texas has
  given for a discretionary design (*Flynn*).

**Not modelled.**
* When a cause of action accrues (an input), except § 16.035(e) and the
  acceleration of a note.
* The affidavit of § 16.038(c), which is evidence of service; § 16.038(d).
* Older forms of § 16.035 (amended 1997) and § 31.006 (amended 1995), and their
  transition clauses, which are not on disk.
* Whether and when the period was suspended for a reason other than death or a
  recorded extension (absence, § 16.063, and others): each such stretch of days
  is a fact.
* A judgment lien and its abstract (Prop. Code ch. 52) and the lien-on-record
  clause of S.B. 300 § 2(2); writs when a party dies (§§ 34.002–34.003); what a
  revival does to the ten years (`revived` is a fact).
* The rest of ch. 73 (privilege, mitigation, broadcasters, truth, correction):
  § 73.001 says what a libel is, not whether an action for it succeeds. Its
  one-year limitation is in `CivilLimitations` (§ 16.002(a)).
* Whether immunity is waived at all (§ 101.021, in `CommonClaims`), traffic
  signs (§ 101.060) and the proprietary functions of a city (§ 101.0215).
* Which days are holidays and which days county offices are closed (inputs).

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.LimitationsLibelAndDiscretionaryImmunity

open TxLaw.Rules.CP.CivilLimitations (s072)

/-! ## 1. § 16.035: lien on real property -/

/-- (g)(1): where the vendor retained the superior title. -/
inductive TitleInstrument where
  | deedOfConveyance | purchaseMoneyNote | other
  deriving DecidableEq, Repr

/-- The kinds of lien (g) names, and some it does not. -/
inductive LienKind where
  /-- (g)(1): "a superior title retained by a vendor" -/
  | superiorTitle (in_ : TitleInstrument)
  /-- (g)(2) -/
  | vendorsLien | mortgage | deedOfTrust | mechanicsLien | materialmansLien
  /-- Not in (g): a judgment lien, a tax lien and any other. -/
  | judgmentLien | taxLien | other
  deriving DecidableEq, Repr

structure Lien where
  kind : LienKind
  /-- (g)(2): "a voluntary mechanic's lien, or a voluntary materialman's lien" -/
  voluntary : Bool := true
  /-- (g)(2): "on real estate" -/
  onRealEstate : Bool := true
  /-- (g)(2): "securing a note or other written obligation" -/
  securesWriting : Bool := true
  deriving DecidableEq, Repr

/-- (g)(1): "a superior title retained by a vendor in a deed of conveyance or a
purchase money note" -/
def s035g1 (l : Lien) : Bool :=
  match l.kind with
  | .superiorTitle i => i != .other
  | _ => false

/-- (g)(2): "a vendor's lien, a mortgage, a deed of trust, a voluntary
mechanic's lien, or a voluntary materialman's lien on real estate, securing a
note or other written obligation." "On real estate" and "securing" are read
with every lien in the list.
**A choice:** they are not limited to the materialman's lien, the last named
(`CaseLaw.lienQualifiers`). -/
def s035g2 (l : Lien) : Bool :=
  (match l.kind with
   | .vendorsLien | .mortgage | .deedOfTrust => true
   | .mechanicsLien | .materialmansLien => l.voluntary
   | _ => false) && l.onRealEstate && l.securesWriting

/-- (g): "real property lien" means (1) or (2). -/
def realPropertyLien (l : Lien) : Bool := s035g1 l || s035g2 l

/-- § 16.036(b): a "written extension agreement". -/
structure Extension where
  /-- "the extended maturity date". (d): the date in "the date of the recorded
  renewal and extension is conclusive evidence of the maturity date". -/
  maturity : Day
  /-- (a): made by "The party or parties primarily liable" -/
  byPrimarilyLiable : Bool := true
  written : Bool := true
  /-- (b)(1): "signed and acknowledged as provided by law for a deed conveying
  real property" -/
  signedAcknowledged : Bool := true
  /-- (b)(2): the county clerk's office "of the county where the real property
  is located" -/
  rightCounty : Bool := true
  /-- (b)(2): the day "filed for record", if it was. -/
  filed : Option Day
  /-- The day the agreement was made, to set it against an acceleration. -/
  made : Option Day := filed
  /-- § 16.037: the day "recorded", if it was. -/
  recorded : Option Day := filed
  deriving DecidableEq, Repr

/-- § 16.036(a)–(b): the formalities of an extension that suspends the period. -/
def s036b (x : Extension) : Bool :=
  x.byPrimarilyLiable && x.written && x.signedAcknowledged && x.rightCounty && x.filed.isSome

/-- Who else deals with the property (§§ 16.035(c), 16.037). -/
inductive ThirdKind where
  | bonaFidePurchaserForValue | lienholder | lessee | other
  deriving DecidableEq, Repr

structure ThirdParty where
  kind : ThirdKind
  /-- § 16.035(c): has "notice or knowledge of the suspension of the limitations
  period". -/
  knowsOfSuspension : Bool := false
  /-- § 16.037: has "actual notice of the agreement". -/
  actualNoticeOfAgreement : Bool := false
  /-- The day the person "acquires an interest in the property" (§ 16.035(c))
  or "deals with real property" (§ 16.037). -/
  deals : Day
  deriving DecidableEq, Repr

/-- § 16.037: "An extension agreement is void as to a bona fide purchaser for
value, a lienholder, or a lessee who deals with real property affected by a real
property lien without actual notice of the agreement and before the agreement is
acknowledged, filed, and recorded." -/
def s037Void (x : Extension) (t : ThirdParty) : Bool :=
  t.kind != .other && !t.actualNoticeOfAgreement &&
    (match x.recorded with
     | none => true
     | some r => decide (t.deals < r) || !x.signedAcknowledged || x.filed.isNone)

/-- § 16.035(c): "a bona fide purchaser for value, a lienholder, or a lessee who
has no notice or knowledge of the suspension of the limitations period and who
acquires an interest in the property when a cause of action on an outstanding
real property lien has accrued for more than four years". "More than": on the
fourth anniversary it has accrued for exactly four years.
**A choice:** both "who" clauses qualify all three, not the lessee alone. -/
def s035c (t : ThirdParty) (accrued : Day) : Bool :=
  t.kind != .other && !t.knowsOfSuspension && decide (plusYears accrued 4 < t.deals)

/-- § 16.062: a death, and when a personal representative qualified. -/
structure Death where
  died : Day
  qualified : Option Day := none
  deriving DecidableEq, Repr

/-- § 16.062: the day the statute runs again: 12 months after the death, or on
an executor's or administrator's qualification before that. -/
def s062Resumes (d : Death) : Day :=
  match d.qualified with
  | some q => if q < plusMonths d.died 12 then q else plusMonths d.died 12
  | none => plusMonths d.died 12

/-- § 16.038(b): who serves the notice. -/
inductive Server where
  | lienholder | servicer | lienholdersAttorney | other
  deriving DecidableEq, Repr

/-- § 16.038(c): how it is mailed. -/
inductive Mail where
  | firstClass | certified | other
  deriving DecidableEq, Repr

/-- A notice of rescission or waiver of acceleration, § 16.038(b)–(c). -/
structure Notice where
  written : Bool := true
  server : Server := .lienholder
  /-- Served "on each debtor who, according to the records of the lienholder or
  the servicer of the debt, is obligated to pay the debt". -/
  everyDebtor : Bool := true
  mail : Mail := .certified
  postagePrepaid : Bool := true
  lastKnownAddress : Bool := true
  /-- (c): service "is complete when the notice is deposited in the United States
  mail". -/
  deposited : Day
  deriving DecidableEq, Repr

/-- § 16.038(b)–(c): is the notice effective? -/
def s038b (n : Notice) : Bool :=
  n.written && n.server != .other && n.everyDebtor && n.mail != .other &&
    n.postagePrepaid && n.lastKnownAddress

/-- An exercised acceleration of a note payable in installments. -/
structure Acceleration where
  /-- The accelerated maturity date. -/
  maturity : Day
  notice : Option Notice := none
  /-- § 16.038(e): the section "does not create an exclusive method": the day of
  a rescission or waiver effective by another route. -/
  otherwiseWaived : Option Day := none
  deriving DecidableEq, Repr

/-- The secured debt. -/
inductive Debt where
  /-- One obligation: the day the cause of action accrues. -/
  | single (accrues : Day)
  /-- (e): "a series of notes or obligations or a note or obligation payable in
  installments", with the maturity date of the last, and the acceleration in
  force if the holder made one. -/
  | installments (last : Day) (acceleration : Option Acceleration)
  deriving DecidableEq, Repr

/-- A stretch of days for which the period did not run, for a reason other than
a recorded extension: absence (§ 16.063) and others. -/
structure Suspension where
  begins : Day
  ends : Day
  deriving DecidableEq, Repr

structure LienFacts where
  lien : Lien := { kind := .deedOfTrust }
  debt : Debt
  /-- § 16.036(c): the extension agreements, in the order made. -/
  extensions : List Extension := []
  /-- § 16.062: the death of a person for or against whom the action lies. -/
  death : Option Death := none
  /-- The stretches for which the period was suspended for any other reason. -/
  otherSuspensions : List Suspension := []
  /-- § 16.061(a): the right of action is "of this state or a political
  subdivision of the state". -/
  stateOrSubdivision : Bool := false
  deriving DecidableEq, Repr

/-- The day a period ending on `last` expires: Gov't Code § 311.014(b) extends a
last day that is a Saturday, Sunday or holiday. -/
def expires (holiday : Holidays) (last : Day) : Day :=
  last.rollPast (fun d => isWeekend d || holiday d)

/-- § 16.062(a): "suspends the running of an applicable statute of limitations
for 12 months after the death", or to the qualification of (b). -/
def deathSuspension (d : Death) : Suspension := ⟨d.died, s062Resumes d⟩

/-- The death and the other suspensions in the order they began. `shut`: the
others are left out, as § 16.035(c) requires against a protected third party. -/
def suspensions (f : LienFacts) (shut : Bool) : List Suspension :=
  ((if shut then [] else f.otherSuspensions) ++ f.death.toList.map deathSuspension).mergeSort
    (fun a b => decide (a.begins ≤ b.begins))

/-- One suspension applied to a period. `st` is the period's last day so far and
the day through which days have been counted, at first the day the period began.
The suspension counts only if it begins while the period is still running, and
only for its days after those already counted: a period already suspended is not
suspended twice. -/
def suspend (holiday : Holidays) (st : Day × Day) (s : Suspension) : Day × Day :=
  if s.begins ≤ expires holiday st.1 then
    (st.1.plus (daysBetween (s.begins.later st.2) s.ends), st.2.later s.ends)
  else st

/-- The last day of four years running from `start` with its suspensions, before
any weekend or holiday. -/
def runFrom (f : LienFacts) (shut : Bool) (holiday : Holidays) (start : Day) : Day :=
  ((suspensions f shut).foldl (suspend holiday) (plusYears start 4, start)).1

/-- § 16.036(b): "The limitations period is suspended and the lien remains in
effect for four years after the extended maturity date". Takes the day from which
the four years run and returns it after the agreement `x`; `t` is the third party
against whom it is asked, if any. The four years then run afresh from the
extended date, so a suspension that ended before it adds nothing.
**A choice:** an agreement suspends a period only if filed while the period,
with its death and other suspensions, is still running
(`CaseLaw.lateExtension`). -/
def extend (f : LienFacts) (shut : Bool) (holiday : Holidays) (t : Option ThirdParty)
    (start : Day) (x : Extension) : Day :=
  match x.filed with
  | some filed =>
    if s036b x && !(t.any (s037Void x)) &&
        decide (filed ≤ expires holiday (runFrom f shut holiday start)) then
      x.maturity
    else start
  | none => start

/-- The last day of the period counted from `start`, before any weekend or
holiday: the recorded extensions (§ 16.036), then death (§ 16.062) and other
suspensions, each if it began before the period ended. § 16.035(c) shuts out the
other suspensions against `t`. -/
def periodEnd (f : LienFacts) (start : Day) (t : Option ThirdParty := none)
    (holiday : Holidays := noHolidays) : Day :=
  let shut := t.any (fun p => s035c p start)
  runFrom f shut holiday (f.extensions.foldl (extend f shut holiday t) start)

/-- The maturity date of the last installment; for a single obligation, the day
it accrues. -/
def lastMaturity (f : LienFacts) : Day :=
  match f.debt with
  | .single accrues => accrues
  | .installments last _ => last

/-- Was the agreement made before the accelerated date? One made on that day or
later is taken to follow the acceleration.
**A choice:** an acceleration advances the date an earlier recorded extension
set, though § 16.036(d) makes that date "conclusive evidence of the maturity
date" (`CaseLaw.accelerationAfterExtension`). -/
def madeBefore (a : Acceleration) (x : Extension) : Bool :=
  x.made.any (fun d => decide (d < a.maturity))

/-- The day the cause of action accrues if the acceleration `a` stands: the
accelerated date, or the maturity as the earlier agreements left it if that comes
first. -/
def acceleratedStart (f : LienFacts) (a : Acceleration) (t : Option ThirdParty := none)
    (holiday : Holidays := noHolidays) : Day :=
  let shut := t.any (fun p => s035c p (lastMaturity f))
  a.maturity.earlier
    ((f.extensions.filter (madeBefore a)).foldl (extend f shut holiday t) (lastMaturity f))

/-- § 16.038(a): is the acceleration "rescinded or waived ... before the
limitations period expires"? That is the period the acceleration started, with
only the agreements made after it. The last day of the period, as `expires` moves
it, counts as before it expires. H.B. 2067 § 2 applies this to accelerations and
notices "before, on, or after" June 17, 2015, so no date is asked. -/
def s038a (f : LienFacts) (a : Acceleration) (holiday : Holidays := noHolidays) : Bool :=
  let last := expires holiday (periodEnd
    { f with extensions := f.extensions.filter (fun x => !madeBefore a x) }
    (acceleratedStart f a none holiday) none holiday)
  a.notice.any (fun n => s038b n && decide (n.deposited ≤ last)) ||
    a.otherwiseWaived.any (fun d => decide (d ≤ last))

/-- (e): "the four-year limitations period does not begin to run until the
maturity date of the last note, obligation, or installment." An acceleration
advances that date (§ 16.038(a), (e)); a rescinded one is treated "as if no
acceleration had occurred". An acceleration cannot put the date later than the
maturity it advances. -/
def s035e (f : LienFacts) (holiday : Holidays := noHolidays)
    (t : Option ThirdParty := none) : Day :=
  match f.debt with
  | .single accrues => accrues
  | .installments last none => last
  | .installments last (some a) =>
    if s038a f a holiday then last else acceleratedStart f a t holiday

/-- The agreements that bear on the period begun on `s035e`: all of them, save
that an acceleration still standing has overtaken those made before it. -/
def liveExtensions (f : LienFacts) (holiday : Holidays := noHolidays) : List Extension :=
  match f.debt with
  | .installments _ (some a) =>
    if s038a f a holiday then f.extensions else f.extensions.filter (fun x => !madeBefore a x)
  | _ => f.extensions

/-- The last day of the period on this debt, before any weekend or holiday. -/
def lienPeriodEnd (f : LienFacts) (t : Option ThirdParty := none)
    (holiday : Holidays := noHolidays) : Day :=
  periodEnd { f with extensions := liveExtensions f holiday } (s035e f holiday t) t holiday

/-- (a): "not later than four years after the day the cause of action accrues".
The last day to bring suit, as § 16.072 extends it; `none` for a lien outside
(g). -/
def s035aLastDay (f : LienFacts) (t : Option ThirdParty := none)
    (holiday : Holidays := noHolidays) (closed : Holidays := holiday) : Option Day :=
  if realPropertyLien f.lien then
    some (s072 holiday closed (lienPeriodEnd f t holiday))
  else none

/-- (a), with § 16.061: may a suit "for the recovery of real property under a
real property lien or the foreclosure of a real property lien" still be brought
on `filed`? -/
def s035a (f : LienFacts) (filed : Day) (t : Option ThirdParty := none)
    (holiday : Holidays := noHolidays) (closed : Holidays := holiday) : Option Bool :=
  (s035aLastDay f t holiday closed).map fun d => f.stateOrSubdivision || decide (filed ≤ d)

/-- (b): "A sale of real property under a power of sale in a mortgage or deed of
trust that creates a real property lien must be made not later than four years
after the day the cause of action accrues." `none` if there is no such power.
§ 16.072 speaks of "filing suit", so a last day on a weekend or holiday is moved
here by Gov't Code § 311.014(b) (`CaseLaw.saleRollover`).
**A choice:** § 16.061(a) says that a "right of action" of the state is "not
barred"; it is read to let the state or a subdivision sell under the power too
(`CaseLaw.stateSaleAndVoiding`). -/
def s035b (f : LienFacts) (sold : Day) (t : Option ThirdParty := none)
    (holiday : Holidays := noHolidays) : Option Bool :=
  if realPropertyLien f.lien && (f.lien.kind == .mortgage || f.lien.kind == .deedOfTrust) then
    some (f.stateOrSubdivision ||
      decide (sold ≤ expires holiday (lienPeriodEnd f t holiday)))
  else none

/-- (d): "On the expiration of the four-year limitations period, the real
property lien and a power of sale to enforce the real property lien become
void." Taken to expire after the last day on which suit could be brought.
**A choice:** nor does the lien or power of sale of the state or a subdivision
become void, though § 16.061(a) speaks only of a right of action not being barred
(`CaseLaw.stateSaleAndVoiding`). -/
def s035d (f : LienFacts) (on : Day) (t : Option ThirdParty := none)
    (holiday : Holidays := noHolidays) (closed : Holidays := holiday) : Bool :=
  !f.stateOrSubdivision && (s035aLastDay f t holiday closed).any (fun d => decide (d < on))

/-! Examples. A single note accrued 1 March 2021: the fourth anniversary is
Saturday 1 March 2025, so the last day is Monday the 3rd. -/

def note2021 : LienFacts := { debt := .single (date 2021 3 1) }

#guard s035aLastDay note2021 == some (date 2025 3 3)
#guard s035a note2021 (date 2025 3 3) == some true
#guard s035a note2021 (date 2025 3 4) == some false
#guard s035b note2021 (date 2025 3 3) == some true
#guard s035b note2021 (date 2025 3 4) == some false
#guard !s035d note2021 (date 2025 3 3) && s035d note2021 (date 2025 3 4)
-- A judgment lien is not a "real property lien"; an involuntary mechanic's lien is not either.
#guard s035a { note2021 with lien := { kind := .judgmentLien } } (date 2030 1 1) == none
#guard !realPropertyLien { kind := .mechanicsLien, voluntary := false }
#guard realPropertyLien { kind := .superiorTitle .purchaseMoneyNote }
-- A vendor's lien can be sued on but has no power of sale under (b).
#guard s035b { note2021 with lien := { kind := .vendorsLien } } (date 2022 1 1) == none
-- The state is not barred (§ 16.061), and its lien does not become void.
#guard s035a { note2021 with stateOrSubdivision := true } (date 2040 1 1) == some true
#guard !s035d { note2021 with stateOrSubdivision := true } (date 2040 1 1)

/-- Installments ending 2 March 2026, accelerated to 1 March 2021. -/
def accelerated (n : Option Notice) : LienFacts :=
  { debt := .installments (date 2026 3 2) (some { maturity := date 2021 3 1, notice := n }) }

#guard s035e (accelerated none) == date 2021 3 1
-- Rescinded on the last day (1 March 2025 is a Saturday, so Monday the 3rd):
-- as if never accelerated.
#guard s035e (accelerated (some { deposited := date 2025 3 3 })) == date 2026 3 2
-- One day after the period expired: too late.
#guard s035e (accelerated (some { deposited := date 2025 3 4 })) == date 2021 3 1
-- Regular mail is enough only if first class; another class is not.
#guard s035e (accelerated (some { deposited := date 2022 1 1, mail := .other })) == date 2021 3 1
#guard s035e (accelerated (some { deposited := date 2022 1 1, mail := .firstClass }))
  == date 2026 3 2
#guard s035e { debt := .installments (date 2026 3 2) none } == date 2026 3 2

/-- A recorded extension to 1 March 2027 runs the period to 1 March 2031. -/
def extended : LienFacts :=
  { note2021 with extensions := [{ maturity := date 2027 3 1, filed := some (date 2024 6 1) }] }

#guard periodEnd extended (date 2021 3 1) == date 2031 3 1
-- Not acknowledged, or filed after the period ran: no suspension.
#guard periodEnd { note2021 with extensions :=
    [{ maturity := date 2027 3 1, filed := some (date 2024 6 1), signedAcknowledged := false }] }
    (date 2021 3 1) == date 2025 3 1
#guard periodEnd { note2021 with extensions :=
    [{ maturity := date 2027 3 1, filed := some (date 2025 3 4) }] } (date 2021 3 1) == date 2025 3 1
-- § 16.037: void as to a lessee without actual notice who dealt before recording,
-- not as to one who dealt on the day of recording.
#guard periodEnd extended (date 2021 3 1) (some { kind := .lessee, deals := date 2024 5 31 })
  == date 2025 3 1
#guard periodEnd extended (date 2021 3 1) (some { kind := .lessee, deals := date 2024 6 1 })
  == date 2031 3 1
-- (c): 100 days of absence do not count against a purchaser without notice who
-- bought more than four years after accrual; they do against one who bought on
-- the fourth anniversary.
def away100 : List Suspension := [⟨date 2022 1 1, date 2022 4 11⟩]
#guard periodEnd { note2021 with otherSuspensions := away100 } (date 2021 3 1)
  (some { kind := .bonaFidePurchaserForValue, deals := date 2025 3 2 }) == date 2025 3 1
#guard periodEnd { note2021 with otherSuspensions := away100 } (date 2021 3 1)
  (some { kind := .bonaFidePurchaserForValue, deals := date 2025 3 1 }) == (date 2025 3 1).plus 100
-- (c)(1): death still suspends, here for the full 12 months.
#guard periodEnd { note2021 with death := some { died := date 2022 1 1 } } (date 2021 3 1)
  == (date 2025 3 1).plus 365
-- An administrator who qualifies after 90 days ends the suspension then.
def administered : Death := { died := date 2022 1 1, qualified := some (date 2022 4 1) }
#guard periodEnd { note2021 with death := some administered } (date 2021 3 1)
  == (date 2025 3 1).plus 90

/-- 200 days of absence run the period to 17 September 2025. -/
def away200 : LienFacts :=
  { note2021 with otherSuspensions := [⟨date 2022 1 1, date 2022 7 20⟩] }

#guard periodEnd away200 (date 2021 3 1) == date 2025 9 17
-- A death while the period runs only because of the absence adds its 12 months;
-- one after the period ran adds nothing.
#guard periodEnd { away200 with death := some { died := date 2025 5 1 } } (date 2021 3 1)
  == (date 2025 9 17).plus 365
#guard periodEnd { away200 with death := some { died := date 2025 10 1 } } (date 2021 3 1)
  == date 2025 9 17
-- A death during an absence: the days they share are counted once.
#guard periodEnd { away200 with death := some { died := date 2022 1 1 } } (date 2021 3 1)
  == (date 2025 3 1).plus 365

-- An agreement filed while a death or an absence keeps the period running counts,
-- and the four years then run from the extended date.
def renewal : Extension := { maturity := date 2030 3 1, filed := some (date 2025 6 1) }
#guard periodEnd { note2021 with extensions := [renewal] } (date 2021 3 1) == date 2025 3 1
#guard periodEnd { note2021 with extensions := [renewal], death := some { died := date 2022 1 1 } }
  (date 2021 3 1) == date 2034 3 1
#guard periodEnd { away200 with extensions := [renewal] } (date 2021 3 1) == date 2034 3 1

/-- Installments ending 1 January 2030, that date recorded in 2020, and the debt
accelerated to 1 March 2022. -/
def renewedThenAccelerated (n : Option Notice) : LienFacts :=
  { debt := .installments (date 2030 1 1) (some { maturity := date 2022 3 1, notice := n }),
    extensions := [{ maturity := date 2030 1 1, filed := some (date 2020 1 1) }] }

-- The earlier agreement does not undo the acceleration (1 March 2026 is a Sunday),
#guard s035e (renewedThenAccelerated none) == date 2022 3 1
#guard s035aLastDay (renewedThenAccelerated none) == some (date 2026 3 2)
-- nor let a rescission come after the accelerated period ran.
#guard s035aLastDay (renewedThenAccelerated (some { deposited := date 2026 3 3 }))
  == some (date 2026 3 2)
#guard s035aLastDay (renewedThenAccelerated (some { deposited := date 2026 3 2 }))
  == some (date 2034 1 2)
-- An agreement made after the acceleration does extend.
#guard s035aLastDay { renewedThenAccelerated none with
    extensions := [{ maturity := date 2030 1 1, filed := some (date 2023 1 1) }] }
  == some (date 2034 1 2)

/-- **(a) and (e): with nothing suspending it, the period is four years from the
start day**. (f): "The limitations period under this section is not affected by
Section 3.118, Business & Commerce Code", so the note's six years do not enter;
§ 3.118(h) says the same from its side. -/
theorem s035f (start : Day) (f : LienFacts) (h₁ : f.extensions = []) (h₂ : f.death = none)
    (h₃ : f.otherSuspensions = []) : periodEnd f start = plusYears start 4 := by
  simp [periodEnd, runFrom, suspensions, h₁, h₂, h₃]

/-- **(c): against a protected third party no other suspension counts.** -/
theorem s035c_ignores_other (f : LienFacts) (start : Day) (p : ThirdParty)
    (l : List Suspension) (h : s035c p start = true) :
    periodEnd { f with otherSuspensions := l } start (some p) = periodEnd f start (some p) := by
  have e : extend { f with otherSuspensions := l } true = extend f true := rfl
  have r : runFrom { f with otherSuspensions := l } true = runFrom f true := rfl
  simp [periodEnd, h, e, r]

/-- **§ 16.061: a right of action of the state is never barred.** -/
theorem state_not_barred (f : LienFacts) (filed : Day) (h : f.stateOrSubdivision = true)
    (hl : realPropertyLien f.lien = true) : s035a f filed = some true := by
  simp [s035a, s035aLastDay, hl, h]

/-! ## 2. § 16.069: counterclaim or cross claim -/

inductive ResponsiveClaim where
  | counterclaim | crossClaim
  deriving DecidableEq, Repr

structure Counterclaim where
  kind : ResponsiveClaim := .counterclaim
  /-- (a): "a party to the action may file" -/
  byParty : Bool := true
  /-- (a): "arises out of the same transaction or occurrence that is the basis of
  an action" -/
  sameTransaction : Bool
  /-- "the date on which the party's answer is required" -/
  answerDue : Day
  filed : Day
  /-- The last day it could be brought "as a separate action". -/
  lastAsSeparate : Day
  /-- Not in the words of § 16.069: the opposing party has sought "affirmative
  relief", "rather than just a declaration". A claim for attorney's fees is
  one. -/
  opponentSeeksAffirmativeRelief : Bool
  deriving DecidableEq, Repr

/-- (b): "not later than the 30th day after the date on which the party's answer
is required." The day the answer is required is not counted; a 30th day on a
weekend or holiday moves to the next business day (Gov't Code § 311.014(b)). -/
def s069bDeadline (c : Counterclaim) (holiday : Holidays := noHolidays) : Day :=
  (c.answerDue.plus 30).rollPast (fun d => isWeekend d || holiday d)

/-- (a), its words: filed "even though as a separate action it would be barred
by limitation on the date the party's answer is required." -/
def barredOnAnswerDate (c : Counterclaim) : Bool := decide (c.lastAsSeparate < c.answerDue)

/-- (a)–(b): does § 16.069 save the claim?
**A choice:** it also saves a claim still alive on the answer date that became
barred before it was filed (`CaseLaw.barredAfterAnswer`).
**A choice:** following courts of appeals, it saves a claim only when the
opposing party has sought affirmative relief, which the words do not ask
(`CaseLaw.affirmativeRelief`). -/
def s069 (c : Counterclaim) (holiday : Holidays := noHolidays) : Bool :=
  c.byParty && c.sameTransaction && c.opponentSeeksAffirmativeRelief &&
    decide (c.filed ≤ s069bDeadline c holiday)

/-- The narrow reading of the same words: only a claim already barred on the
answer date is saved. -/
def s069Narrow (c : Counterclaim) (holiday : Holidays := noHolidays) : Bool :=
  s069 c holiday && barredOnAnswerDate c

/-- Is the claim free of the limitations bar: timely on its own, or saved? -/
def notBarred (c : Counterclaim) (holiday : Holidays := noHolidays) : Bool :=
  decide (c.filed ≤ c.lastAsSeparate) || s069 c holiday

/-- Answer due Monday 3 March 2025; the 30th day after is Wednesday 2 April. -/
def stale : Counterclaim :=
  { sameTransaction := true, answerDue := date 2025 3 3, filed := date 2025 4 2,
    lastAsSeparate := date 2024 1 1, opponentSeeksAffirmativeRelief := true }

#guard s069bDeadline stale == date 2025 4 2
#guard notBarred stale
#guard !notBarred { stale with filed := date 2025 4 3 }
#guard !notBarred { stale with sameTransaction := false }
#guard notBarred { stale with kind := .crossClaim }
-- The opposing party seeks only a declaration: the barred claim is not saved.
#guard !notBarred { stale with opponentSeeksAffirmativeRelief := false }
-- A claim still timely on its own needs no help from § 16.069, whenever filed.
#guard notBarred { stale with filed := date 2025 6 1, lastAsSeparate := date 2026 1 1 }
-- Answer due 1 March: the 30th day is Monday 31 March. Due 6 March, Saturday
-- 5 April rolls to Monday the 7th.
#guard s069bDeadline { stale with answerDue := date 2025 3 6 } == date 2025 4 7

/-- **A claim timely as a separate action is not lost by § 16.069(b).** -/
theorem timely_anyway (c : Counterclaim) (h : c.filed ≤ c.lastAsSeparate) : notBarred c = true := by
  simp [notBarred, h]

/-- **A barred claim filed after the 30th day stays barred.** -/
theorem late_and_barred (c : Counterclaim) (h₁ : c.lastAsSeparate < c.filed)
    (h₂ : s069bDeadline c < c.filed) : notBarred c = false := by
  have a : ¬ c.filed ≤ c.lastAsSeparate := Nat.not_le.mpr h₁
  have b : ¬ c.filed ≤ s069bDeadline c := Nat.not_le.mpr h₂
  simp [notBarred, s069, a, b]

/-- **With no affirmative relief sought against it, a barred claim stays
barred**, on the reading of the courts of appeals. -/
theorem declaration_only (c : Counterclaim) (h₁ : c.lastAsSeparate < c.filed)
    (h₂ : c.opponentSeeksAffirmativeRelief = false) : notBarred c = false := by
  have a : ¬ c.filed ≤ c.lastAsSeparate := Nat.not_le.mpr h₁
  simp [notBarred, s069, a, h₂]

/-- **The two readings of (a) part ways** for a claim that expires between the
answer date and its filing. -/
theorem s069_readings_differ :
    s069 { stale with lastAsSeparate := date 2025 3 10 } = true ∧
      s069Narrow { stale with lastAsSeparate := date 2025 3 10 } = false := by decide

/-! ## 3. § 34.001: dormant judgments, and § 31.006: revival -/

inductive JudgmentCourt where
  | courtOfRecord | justiceCourt | other
  deriving DecidableEq, Repr

/-- Whose judgment it is: Prop. Code § 52.006(b) names the state and a state
agency; § 16.061(a) the state and a political subdivision. -/
inductive Creditor where
  | state | stateAgency | politicalSubdivision | privateParty
  deriving DecidableEq, Repr

structure Judgment where
  court : JudgmentCourt := .courtOfRecord
  rendered : Day
  /-- The days writs of execution were issued, in order. -/
  writs : List Day := []
  /-- (c): "a judgment for child support under the Family Code" -/
  childSupport : Bool := false
  creditor : Creditor := .privateParty
  deriving DecidableEq, Repr

/-- The last day "within 10 years after" `d`, the tenth anniversary included; a
weekend or holiday moves it (Gov't Code § 311.014(b)). -/
def within10 (holiday : Holidays) (d : Day) : Day :=
  (plusYears d 10).rollPast (fun x => isWeekend x || holiday x)

/-- A writ issued in time starts a new ten years; one issued later does not. -/
def renew (holiday : Holidays) (deadline writ : Day) : Day :=
  if writ ≤ deadline then within10 holiday writ else deadline

/-- (a)–(b): the last day on which a writ can still be issued without revival.
(a): "If a writ of execution is not issued within 10 years after the rendition";
(b): "A second writ may be issued at any time within 10 years after issuance of
the first writ."
**A choice:** each later writ issued in time starts ten years again, though (b)
speaks only of the first and second (`CaseLaw.laterWrits`). -/
def writDeadline (j : Judgment) (holiday : Holidays := noHolidays) : Day :=
  j.writs.foldl (renew holiday) (within10 holiday j.rendered)

/-- The other reading of (b): it provides for dormancy only until a second writ
issues in time (`none`: no further limit). -/
def writDeadlineTwoOnly (j : Judgment) (holiday : Holidays := noHolidays) : Option Day :=
  match j.writs with
  | [] => some (within10 holiday j.rendered)
  | first :: rest =>
    if within10 holiday j.rendered < first then some (within10 holiday j.rendered)
    else match rest with
      | [] => some (within10 holiday first)
      | second :: _ =>
        if second ≤ within10 holiday first then none else some (within10 holiday first)

/-- Prop. Code § 52.006(b): "Notwithstanding Section 34.001 ... a judgment in
favor of the state or a state agency ... does not become dormant." S.B. 300
§ 2(1) and (3) applies this to a judgment "not then dormant" on April 23, 2007,
and to one entered on or after that day. -/
def stateJudgmentExempt (j : Judgment) (holiday : Holidays := noHolidays) : Bool :=
  (j.creditor == .state || j.creditor == .stateAgency) &&
    !decide (writDeadline j holiday < date 2007 4 23)

/-- (a)–(c): is the judgment dormant on `on`? It is one "of a court of record or
a justice court"; (c): "This section does not apply to a judgment for child
support under the Family Code." -/
def dormant (j : Judgment) (on : Day) (holiday : Holidays := noHolidays) : Bool :=
  j.court != .other && !j.childSupport && !stateJudgmentExempt j holiday &&
    decide (writDeadline j holiday < on)

/-- (a): "execution may not be issued on the judgment unless it is revived." -/
def mayIssue (j : Judgment) (on : Day) (revived : Bool := false)
    (holiday : Holidays := noHolidays) : Bool :=
  revived || !dormant j on holiday

/-- "the date that the judgment becomes dormant" (§ 31.006).
**A choice:** the day after the last day for a writ (`CaseLaw.dormancyDate`). -/
def dormantFrom (j : Judgment) (holiday : Holidays := noHolidays) : Day :=
  (writDeadline j holiday).plus 1

/-- § 31.006: "by scire facias or by an action of debt" -/
inductive Revival where
  | scireFacias | actionOfDebt | other
  deriving DecidableEq, Repr

/-- § 31.006: "not later than the second anniversary of the date that the
judgment becomes dormant", extended by § 16.072. -/
def s31006LastDay (j : Judgment) (holiday : Holidays := noHolidays)
    (closed : Holidays := holiday) : Day :=
  s072 holiday closed (plusYears (dormantFrom j holiday) 2)

/-- § 31.006: "A dormant judgment may be revived" by either method, in time.
§ 16.061(a) lists § 31.006, so the state and a political subdivision are not
barred by the two years. **A choice:** the two years govern scire facias as
well as the action of debt (`CaseLaw.scireFaciasLimit`). -/
def s31006 (j : Judgment) (how : Revival) (brought : Day) (holiday : Holidays := noHolidays)
    (closed : Holidays := holiday) : Bool :=
  how != .other && dormant j brought holiday &&
    (j.creditor != .privateParty || decide (brought ≤ s31006LastDay j holiday closed))

/-- Rendered Monday 2 March 2015; the tenth anniversary is Sunday 2 March 2025. -/
def unexecuted : Judgment := { rendered := date 2015 3 2 }

#guard writDeadline unexecuted == date 2025 3 3
#guard !dormant unexecuted (date 2025 3 3) && dormant unexecuted (date 2025 3 4)
#guard !mayIssue unexecuted (date 2025 3 4) && mayIssue unexecuted (date 2025 3 4) (revived := true)
#guard !dormant { unexecuted with childSupport := true } (date 2060 1 1)
#guard !dormant { unexecuted with court := .other } (date 2060 1 1)
#guard dormant { unexecuted with court := .justiceCourt } (date 2025 3 4)
-- A first writ in 2020 runs the ten years to 2030; one issued too late does not.
#guard !dormant { unexecuted with writs := [date 2020 6 1] } (date 2030 6 3)
#guard dormant { unexecuted with writs := [date 2020 6 1] } (date 2030 6 4)
#guard dormant { unexecuted with writs := [date 2025 3 4] } (date 2025 3 5)
-- A state judgment not dormant in 2007 never becomes dormant; one already dormant stays so.
#guard !dormant { unexecuted with creditor := .state } (date 2060 1 1)
#guard dormant { rendered := date 1990 1 5, creditor := .stateAgency } (date 2020 1 1)
-- Revival: dormant from 4 March 2025, so by Thursday 4 March 2027.
#guard s31006LastDay unexecuted == date 2027 3 4
#guard s31006 unexecuted .scireFacias (date 2027 3 4)
#guard !s31006 unexecuted .actionOfDebt (date 2027 3 5)
#guard !s31006 unexecuted .actionOfDebt (date 2025 3 3)   -- not yet dormant
#guard !s31006 unexecuted .other (date 2026 1 1)
#guard s31006 { unexecuted with creditor := .politicalSubdivision } .actionOfDebt (date 2040 1 1)

/-- **(c): a child support judgment never becomes dormant under § 34.001.** -/
theorem s34001c (j : Judgment) (on : Day) (h : j.childSupport = true) : dormant j on = false := by
  simp [dormant, h]

/-- **The two readings of (b) part ways** after a second writ: ten years after
it, one says dormant and the other sets no limit. -/
theorem writ_readings_differ :
    let j : Judgment := { unexecuted with writs := [date 2020 6 1, date 2029 6 1] }
    dormant j (date 2040 1 1) = true ∧ writDeadlineTwoOnly j = none := by decide

/-! ## 4. § 73.001: elements of libel -/

/-- "expressed in written or other graphic form" -/
inductive Form where
  | written | otherGraphic | spokenOnly
  deriving DecidableEq, Repr

inductive Subject where
  | living | dead
  deriving DecidableEq, Repr

/-- What the publication tends to expose the person to. -/
inductive Exposure where
  | hatred | contempt | ridicule | financialInjury
  deriving DecidableEq, Repr

/-- "honesty, integrity, virtue, or reputation" -/
inductive Trait where
  | honesty | integrity | virtue | reputation
  deriving DecidableEq, Repr

structure Publication where
  /-- "a defamation": not defined here. -/
  defamation : Bool
  form : Form := .written
  subject : Subject := .living
  blackensMemory : Bool := false
  injuresReputation : Bool := false
  /-- What the injury to reputation thereby tends to expose the person to. -/
  injuryExposes : List Exposure := []
  /-- What it tends to impeach. -/
  impeaches : List Trait := []
  publishesNaturalDefects : Bool := false
  /-- What publishing the defects thereby tends to expose the person to. -/
  defectsExpose : List Exposure := []
  deriving DecidableEq, Repr

/-- "tends to blacken the memory of the dead" -/
def s73001dead (p : Publication) : Bool := p.subject == .dead && p.blackensMemory

/-- "tends to injure a living person's reputation and thereby expose the person
to public hatred, contempt or ridicule, or financial injury" -/
def s73001living (p : Publication) : Bool :=
  p.subject == .living && p.injuresReputation && !p.injuryExposes.isEmpty

/-- "or to impeach any person's honesty, integrity, virtue, or reputation". No
"thereby expose" follows it (`CaseLaw.impeachExposure`).
**A choice:** "any person" here, and "anyone" below, are not limited to the
living, as the limb before them is (`CaseLaw.anyPersonDead`). -/
def s73001impeach (p : Publication) : Bool := !p.impeaches.isEmpty

/-- "or to publish the natural defects of anyone and thereby expose the person
to public hatred, ridicule, or financial injury." Contempt is not in this
list. -/
def s73001defects (p : Publication) : Bool :=
  p.publishesNaturalDefects &&
    p.defectsExpose.any (fun e => e == .hatred || e == .ridicule || e == .financialInjury)

/-- § 73.001: "A libel is a defamation expressed in written or other graphic form
that tends to" do one of the four. -/
def s73001 (p : Publication) : Bool :=
  p.defamation && p.form != .spokenOnly &&
    (s73001dead p || s73001living p || s73001impeach p || s73001defects p)

#guard s73001 { defamation := true, injuresReputation := true, injuryExposes := [.contempt] }
#guard !s73001 { defamation := true, injuresReputation := true }
#guard s73001 { defamation := true, subject := .dead, blackensMemory := true }
-- Injury to a dead person's reputation is not the living-person limb.
#guard !s73001 { defamation := true, subject := .dead,
                 injuresReputation := true, injuryExposes := [.hatred] }
#guard s73001 { defamation := true, impeaches := [.honesty] }
#guard s73001 { defamation := true, form := .otherGraphic, impeaches := [.virtue] }
#guard s73001 { defamation := true, publishesNaturalDefects := true, defectsExpose := [.ridicule] }
#guard !s73001 { defamation := true, publishesNaturalDefects := true, defectsExpose := [.contempt] }
#guard !s73001 { defamation := false, impeaches := [.honesty] }

/-- **Words only spoken are never libel.** -/
theorem spoken_not_libel (p : Publication) (h : p.form = .spokenOnly) : s73001 p = false := by
  simp [s73001, h]

/-- **A written defamation that impeaches is libel with no showing of exposure**,
whether its subject is living or dead. This holds only on two readings the words
leave open: that "thereby expose" does not reach this limb
(`CaseLaw.impeachExposure`) and that "any person" includes the dead
(`CaseLaw.anyPersonDead`). -/
theorem impeach_is_enough (p : Publication) (hd : p.defamation = true) (hf : p.form = .written)
    (t : Trait) (ts : List Trait) (h : p.impeaches = t :: ts) : s73001 p = true := by
  simp [s73001, s73001impeach, hd, hf, h]

/-! ## 5. § 101.056: discretionary powers -/

/-- What the claim is "based on". -/
inductive Basis where
  /-- (1): the unit did not perform an act. -/
  | failureToPerform
  /-- (2): "a governmental unit's decision not to perform an act" -/
  | decisionNotToPerform
  /-- (2): "its failure to make a decision on the performance or nonperformance
  of an act" -/
  | failureToDecide
  /-- A decision to act, and how: design or the formulation of policy. -/
  | design
  /-- Negligence in carrying an act out. -/
  | implementation
  deriving DecidableEq, Repr

/-- The act was not performed. -/
def Basis.isNonperformance : Basis → Bool
  | .failureToPerform | .decisionNotToPerform | .failureToDecide => true
  | _ => false

structure GovClaim where
  basis : Basis
  /-- (1): the unit is "required by law to perform" the act. -/
  requiredByLaw : Bool := false
  /-- (2): "the law leaves the performance or nonperformance of the act to the
  discretion of the governmental unit"; for a design, leaves the choice to it. -/
  leftToDiscretion : Bool := false
  deriving DecidableEq, Repr

/-- (1): "the failure of a governmental unit to perform an act that the unit is
not required by law to perform". However the nonperformance came about. -/
def s101056_1 (c : GovClaim) : Bool := c.basis.isNonperformance && !c.requiredByLaw

/-- (2): "a governmental unit's decision not to perform an act or on its failure
to make a decision on the performance or nonperformance of an act if the law
leaves the performance or nonperformance of the act to the discretion of the
governmental unit."
**A choice:** the "if" clause governs both the decision and the failure to decide
(`CaseLaw.discretionBothLimbs`). -/
def s101056_2 (c : GovClaim) : Bool :=
  (c.basis == .decisionNotToPerform || c.basis == .failureToDecide) && c.leftToDiscretion

/-- The discretionary design that courts read into the exclusion. The Supreme
Court of Texas keeps immunity for the negligent formulation of policy, such as
the design of a public work, and not for its negligent implementation:
*Stephen F. Austin State Univ. v. Flynn*, 228 S.W.3d 653, 657 (Tex. 2007)
(`CaseLaw.designDecision_ruling`). -/
def s101056design (c : GovClaim) : Bool := c.basis == .design && c.leftToDiscretion

/-- "This chapter does not apply to a claim based on" (1) or (2), or, following
*Flynn*, on a discretionary design. -/
def s101056 (c : GovClaim) : Bool := s101056_1 c || s101056_2 c || s101056design c

/-- Is there still a waiver? `waived` is what § 101.021 and the rest of the
chapter would give. § 101.025(a) waives immunity only "to the extent of
liability created by this chapter". -/
def stillWaived (waived : Bool) (c : GovClaim) : Bool := waived && !s101056 c

#guard s101056 { basis := .failureToPerform }
#guard !s101056 { basis := .failureToPerform, requiredByLaw := true }
#guard s101056 { basis := .decisionNotToPerform, leftToDiscretion := true }
#guard s101056 { basis := .failureToDecide, leftToDiscretion := true }
#guard !s101056 { basis := .failureToDecide, requiredByLaw := true }
#guard s101056 { basis := .design, leftToDiscretion := true }
#guard !s101056 { basis := .design }
#guard !s101056 { basis := .implementation, leftToDiscretion := true }
#guard stillWaived true { basis := .implementation }
#guard !stillWaived true { basis := .failureToPerform }

/-- **Negligent carrying out is never within the exclusion.** -/
theorem implementation_not_excluded (c : GovClaim) (h : c.basis = .implementation) :
    s101056 c = false := by
  simp [s101056, s101056_1, s101056_2, s101056design, h, Basis.isNonperformance]

/-- **(2) adds nothing to (1)** if an act left to the unit's discretion is never
one the law requires. -/
theorem s101056_2_within_1 (c : GovClaim) (h : c.leftToDiscretion = true → c.requiredByLaw = false)
    (h₂ : s101056_2 c = true) : s101056_1 c = true := by
  obtain ⟨b, r, d⟩ := c
  simp [s101056_2] at h₂
  obtain ⟨hb, hd⟩ := h₂
  have hr : r = false := h hd
  rcases hb with rfl | rfl <;> simp [s101056_1, Basis.isNonperformance, hr]

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.CP, "1.002"), (.CP, "16.035"), (.CP, "16.036"), (.CP, "16.037"), (.CP, "16.038"),
   (.CP, "16.061"), (.CP, "16.062"), (.CP, "16.063"), (.CP, "16.069"), (.CP, "16.072"),
   (.CP, "31.006"), (.CP, "34.001"), (.CP, "34.002"), (.CP, "34.003"), (.CP, "73.001"),
   (.CP, "101.021"), (.CP, "101.025"), (.CP, "101.056"),
   (.PR, "52.006"), (.BC, "3.118"), (.GV, "311.014")]

#guard citesExist cites

namespace CaseLaw

/-- `s035c`. -/
def thirdPartyClause : OpenQuestion where
  sections := [(.CP, "16.035")]
  question := "In § 16.035(c), do the clauses 'who has no notice or knowledge of the suspension' \
    and 'who acquires an interest ... more than four years' qualify the bona fide purchaser and \
    the lienholder as well as the lessee?"
  assumed := "Yes, all three (`s035c`)."

/-- `extend`. -/
def lateExtension : OpenQuestion where
  sections := [(.CP, "16.035"), (.CP, "16.036"), (.CP, "16.037")]
  question := "Between the parties, does an extension agreement filed after the four years have \
    run revive a lien that § 16.035(d) has made void?"
  assumed := "No: § 16.036(a) lets the parties 'suspend the running' of a period, and one that \
    has run is not running (`extend`). Cadle Co. v. Butler (Tex. App.—Corpus Christi) held such \
    an extension ineffective against an intervening lienholder, and suggested by 'cf.' that it \
    may be permissible if no third party had acquired an interest."

/-- `s035b`. -/
def saleRollover : OpenQuestion where
  sections := [(.CP, "16.035"), (.CP, "16.072"), (.GV, "311.014")]
  question := "§ 16.072 extends 'the period for filing suit'. Is the period for a sale under a \
    power of sale (§ 16.035(b)) also extended when its last day is a weekend or holiday?"
  assumed := "Yes, by Gov't Code § 311.014(b) (`s035b`)."

/-- `s069`; see `s069_readings_differ`. -/
def barredAfterAnswer : OpenQuestion where
  sections := [(.CP, "16.069")]
  question := "§ 16.069(a) speaks of a claim barred 'on the date the party's answer is required'. \
    Does it also save one that becomes barred after that date and before it is filed within the \
    30 days?"
  assumed := "Yes (`s069`)."

/-- `s069`: `Counterclaim.opponentSeeksAffirmativeRelief`. -/
def affirmativeRelief : OpenQuestion where
  sections := [(.CP, "16.069")]
  question := "Does § 16.069 save a barred counterclaim when the opposing party seeks only a \
    declaration and no affirmative relief?"
  assumed := "No (`s069`), though § 16.069(a) asks only for the same transaction or occurrence. \
    Moore v. 1789 Minerals Fund (Tex. App.—Texarkana 2026, mem. op.) states the rule that courts \
    require affirmative relief, quoting Holman St. Baptist Church v. Jefferson, 317 S.W.3d 540, \
    545 (Tex. App.—Houston [14th Dist.] 2010, pet. denied), as quoted in Ramsland v. WFW Family \
    (Tex. App.—Dallas 2018, pet. denied), and finds its facts unlike a case where the statute did \
    not apply. Holman and Ramsland themselves were not read."

/-- `madeBefore`, `s035e`. -/
def accelerationAfterExtension : OpenQuestion where
  sections := [(.CP, "16.035"), (.CP, "16.036"), (.CP, "16.038")]
  question := "§ 16.036(d) makes the date in a recorded extension conclusive evidence of the \
    maturity date. Does a later acceleration still start the four years from the accelerated date?"
  assumed := "Yes: agreements made before the acceleration do not move the accelerated date, and \
    § 16.038(a) looks to the period the acceleration started (`madeBefore`, `s035e`)."

/-- `s035b`, `s035d`. -/
def stateSaleAndVoiding : OpenQuestion where
  sections := [(.CP, "16.035"), (.CP, "16.061")]
  question := "§ 16.061(a) says a right of action of the state or a political subdivision is not \
    barred. Does it also let them sell under a power of sale after four years (§ 16.035(b)), and \
    keep their lien and power of sale from becoming void (§ 16.035(d))?"
  assumed := "Yes, both: § 16.061(a) lists §§ 16.035-16.037 whole (`s035b`, `s035d`)."

/-- `s035g2`. -/
def lienQualifiers : OpenQuestion where
  sections := [(.CP, "16.035")]
  question := "In § 16.035(g)(2), do 'on real estate' and 'securing a note or other written \
    obligation' qualify every lien listed, or only the voluntary materialman's lien?"
  assumed := "Every lien listed (`s035g2`)."

/-- `s31006`. -/
def scireFaciasLimit : OpenQuestion where
  sections := [(.CP, "31.006")]
  question := "Does 'brought not later than the second anniversary' limit revival by scire facias, \
    or only the action of debt?"
  assumed := "Both (`s31006`)."

/-- `s73001impeach`, `s73001defects`. -/
def anyPersonDead : OpenQuestion where
  sections := [(.CP, "73.001")]
  question := "Do 'any person' whose honesty, integrity, virtue, or reputation is impeached, and \
    'anyone' whose natural defects are published, include the dead?"
  assumed := "Yes (`s73001impeach`, `s73001defects`)."

/-- `s101056_2`. -/
def discretionBothLimbs : OpenQuestion where
  sections := [(.CP, "101.056")]
  question := "In § 101.056(2), does 'if the law leaves the performance or nonperformance of the \
    act to the discretion of the governmental unit' limit the decision not to perform as well as \
    the failure to make a decision?"
  assumed := "Both (`s101056_2`)."

/-- `writDeadline`; see `writ_readings_differ`. -/
def laterWrits : OpenQuestion where
  sections := [(.CP, "34.001")]
  question := "§ 34.001(b) speaks of a first and a second writ. Does a judgment become dormant \
    ten years after a second or later writ with no further one?"
  assumed := "Yes, each writ issued in time starts ten years again (`writDeadline`)."

/-- `dormantFrom`. -/
def dormancyDate : OpenQuestion where
  sections := [(.CP, "34.001"), (.CP, "31.006")]
  question := "For the two years of § 31.006, is 'the date that the judgment becomes dormant' \
    the last day on which a writ could issue or the day after it?"
  assumed := "The day after (`dormantFrom`)."

/-- `s73001impeach`. -/
def impeachExposure : OpenQuestion where
  sections := [(.CP, "73.001")]
  question := "Must a publication that tends to impeach a person's honesty, integrity, virtue, \
    or reputation also tend to expose the person to hatred, ridicule or financial injury?"
  assumed := "No: 'thereby expose' follows only the injury to a living person's reputation and \
    the natural defects (`s73001impeach`)."

/-- `s101056design`. -/
def designDecision : OpenQuestion where
  sections := [(.CP, "101.056")]
  question := "§ 101.056 names a failure to perform an act and a decision not to perform one. \
    Does it also keep the chapter from a claim that attacks a discretionary decision to act, \
    such as the design of a road?"
  assumed := "Yes, following the courts, though the words name only nonperformance \
    (`s101056design`)."

theorem thirdPartyClause_settled : Settled thirdPartyClause := sorry
theorem lateExtension_settled : Settled lateExtension := sorry
theorem saleRollover_settled : Settled saleRollover := sorry
theorem barredAfterAnswer_settled : Settled barredAfterAnswer := sorry
theorem affirmativeRelief_settled : Settled affirmativeRelief := sorry
theorem laterWrits_settled : Settled laterWrits := sorry
theorem dormancyDate_settled : Settled dormancyDate := sorry
theorem impeachExposure_settled : Settled impeachExposure := sorry
theorem accelerationAfterExtension_settled : Settled accelerationAfterExtension := sorry
theorem stateSaleAndVoiding_settled : Settled stateSaleAndVoiding := sorry
theorem lienQualifiers_settled : Settled lienQualifiers := sorry
theorem scireFaciasLimit_settled : Settled scireFaciasLimit := sorry
theorem anyPersonDead_settled : Settled anyPersonDead := sorry
theorem discretionBothLimbs_settled : Settled discretionBothLimbs := sorry

def designDecision_ruling : Ruling designDecision where
  citation := "Stephen F. Austin State Univ. v. Flynn, 228 S.W.3d 653, 657 (Tex. 2007)"
  opinion := 894881
  court := .highest
  words := "When the government in the exercise of its discretion decides to act, however, a \
    distinction is drawn between the negligent formulation of policy, for which sovereign \
    immunity is preserved, and the negligent implementation of policy, for which immunity is \
    waived ... Another test distinguishes the design of public works, for which there is \
    immunity, from their maintenance, for which there is not immunity."
  holding := "Yes. A discretionary decision to act that formulates policy, such as the design of \
    a public work, keeps immunity under § 101.056; negligent implementation of the policy does \
    not."
  changed := true
  currency := "§ 101.056 has not been amended since its 1985 codification (its source note), so \
    the opinion read the current text."

end CaseLaw

end TxLaw.Rules.CP.LimitationsLibelAndDiscretionaryImmunity
