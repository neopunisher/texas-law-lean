import TxLaw.Rules.Core

/-!
# Utilities Code §§ 39.001 and 39.262: restructuring policy and the stranded cost true-up

Written from the official text as downloaded. Sections read: §§ 39.001 and
39.262, and for what their rules turn on §§ 39.002, 39.052, 39.152, 39.153,
39.156, 39.201, 39.202, 39.251–39.259, 39.261, 39.263, 39.301–39.303, 31.002,
14.101 and 1.002, and Gov't Code §§ 22.220 and 311.014.

Modelled:
* § 39.001(a), which services the policy leaves to competition; (c), what a
  regulatory authority may not do; (d), competitive methods; (e), the court and
  the rulemaking record on review of a competition rule; (f), the deadlines,
  the court's power to modify them and its judgment;
* § 39.262(a), no overrecovery; (b), annual reports after the freeze period;
  (c), the joint filing, reconciliation and securitization; (d), the generation
  company's credit or bill; (e), the price-to-beat credit and its cap; (f),
  regulatory assets; (g), the delivery-rate adjustment; (h), the four market
  valuation methods; (i), nuclear assets and the ECOM model; (j), the final
  order; (k), on-site generation; (l)–(n), approval of mergers and sales;
  (o), enforcing commitments;
* from § 39.251(7), the definition of stranded cost, the date of book value and
  the § 39.263 costs it takes in, which § 39.262(h) feeds.

§ 39.002 keeps these sections from municipally owned utilities and electric
cooperatives (`chapterApplies`). § 39.001(c) and (d) bind regulatory
authorities, including a municipality's governing body.

**Dates that change the rule.**
* § 39.001(e) named the Third Court of Appeals before Acts 2023, 88th Leg., ch.
  459 (S.B. 1045), which applies to appeals perfected on or after September 1,
  2024, and moves to the Fifteenth Court cases filed on or after September 1,
  2023, still pending that day and within its exclusive jurisdiction
  (`s001eCourt`, `s001eHearingCourt`).
* § 39.262(l)–(o) were added effective June 15, 2007. The commission's power to
  extend the (m) deadline was added effective May 27, 2017.
* Before June 15, 2007, (c) let the utility securitize "remaining stranded
  costs", not "amounts recovered under this section". That older text is not
  modelled.

**Not modelled.** § 39.001(b), findings of what is in the public interest (an
open market on January 1, 2002, recovery of excess costs over market, customer
education, confidentiality), whose operative rules are elsewhere in the chapter;
the (a) sentence on the chapter's purpose. The content of the annual reports
(§§ 39.257–39.259), the capacity auctions, securitization under subchapter G
beyond the utility's option, and judicial review under Gov't Code chapter 2001
of the (j) order. How the (e) difference is added up over more than one pricing
period. Which capital costs § 39.263 lets into stranded costs (its (c) and (d))
and what share of a customer's load a facility served under § 39.262(k) are
facts given. From § 39.001(f), expedited hearing with precedence and the Rules of
Appellate Procedure "to the extent not inconsistent"; review otherwise follows
Gov't Code chapter 2001 (§ 39.001(e)). The § 39.262(h)(3) panel's costs, paid by
each transferee corporation. Whether a sale is bona fide, whether a method is
feasible, whether a transaction is in the public interest and the like are
findings given as facts.

Money is in cents (`100_00` is $100); a signed amount is an `Int`. Deadlines
counted in days, and the two years of § 39.262(e), are extended past a weekend or
legal holiday (Gov't Code § 311.014(b), applied by Util. Code § 1.002); which days
are holidays is a fact.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.UT.RestructuringAndStrandedCosts

/-- The last day of a period that ends on `d`, Gov't Code § 311.014(b): "If the
last day of any period is a Saturday, Sunday, or legal holiday, the period is
extended to include the next day that is not a Saturday, Sunday, or legal
holiday." -/
def lastDay (holiday : Holidays) (d : Day) : Day :=
  d.rollPast fun x => isWeekend x || holiday x

/-- Saturday January 1, 2028 runs to Monday the 3rd. -/
example : lastDay noHolidays (date 2028 1 1) = date 2028 1 3 := by decide

/-! ## § 39.002: who the chapter reaches -/

inductive Provider where
  | municipallyOwnedUtility | electricCooperative | other
  deriving DecidableEq, Repr

/-- § 39.002: "This chapter, other than Sections" it lists, "does not apply to a
municipally owned utility or an electric cooperative." Neither § 39.001 nor
§ 39.262 is listed. -/
def chapterApplies (p : Provider) : Bool := p == .other

#guard chapterApplies .other && !chapterApplies .electricCooperative
  && !chapterApplies .municipallyOwnedUtility

/-! ## § 39.001(a): what competition is to determine -/

inductive ElectricService where
  | generation | retailSale | transmission | distribution | strandedCostRecovery
  deriving DecidableEq, Repr

/-- (a): "except for transmission and distribution services and for the recovery
of stranded costs, electric services and their prices should be determined by
customer choices and the normal forces of competition." -/
def s001a (s : ElectricService) : Bool :=
  !(s == .transmission || s == .distribution || s == .strandedCostRecovery)

#guard s001a .generation && s001a .retailSale && !s001a .transmission && !s001a .distribution
  && !s001a .strandedCostRecovery

/-! ## § 39.001(c)–(d): regulatory authorities -/

inductive Authority where
  /-- The Public Utility Commission. -/
  | commission
  /-- "the governing body of a municipally owned electric utility" -/
  | municipalUtilityGoverningBody
  /-- "the body vested with power to manage and operate a municipally owned
  electric utility" -/
  | municipalUtilityManagingBody
  /-- Any other regulatory authority, such as a municipality regulating an
  investor-owned utility. -/
  | otherAuthority
  deriving DecidableEq, Repr

structure Regulator where
  kind : Authority
  /-- Whether the municipally owned utility "has not opted for customer choice";
  read only for the two municipal utility bodies. -/
  utilityOptedForChoice : Bool := false
  deriving DecidableEq, Repr

/-- (c) and (d): "Regulatory authorities, excluding the governing body of a
municipally owned electric utility that has not opted for customer choice or the
body vested with power to manage and operate a municipally owned electric
utility that has not opted for customer choice". -/
def Regulator.bound (r : Regulator) : Bool :=
  !((r.kind == .municipalUtilityGoverningBody || r.kind == .municipalUtilityManagingBody)
    && !r.utilityOptedForChoice)

/-- A rule or order, as (c) and (d) look at it. -/
structure Measure where
  /-- "regulating competitive electric services, prices, or competitors" -/
  regulatesCompetitive : Bool := false
  /-- "or restricting or conditioning competition" -/
  restrictsCompetition : Bool := false
  /-- "except as authorized in this title" -/
  authorizedByTitle : Bool := false
  /-- "discriminate against any participant or type of participant" -/
  discriminates : Bool := false
  /-- (d): it uses competitive rather than regulatory methods. -/
  competitiveMethod : Bool := true
  /-- (d): a competitive method is feasible ("to the greatest extent feasible"). -/
  competitiveFeasible : Bool := true
  /-- (d): "practical" -/
  practical : Bool := true
  /-- (d): "limited so as to impose the least impact on competition" -/
  leastImpact : Bool := true
  deriving DecidableEq, Repr

/-- (c): the authority "may not make rules or issue orders regulating
competitive electric services, prices, or competitors or restricting or
conditioning competition except as authorized in this title and may not
discriminate against any participant or type of participant during the
transition to a competitive market and in the competitive market." The title's
authorization excuses the first prohibition; the ban on discrimination is a
second verb the exception does not reach. `true`: (c) does not forbid it. -/
def s001c (r : Regulator) (m : Measure) : Bool :=
  !r.bound ||
    ((!(m.regulatesCompetitive || m.restrictsCompetition) || m.authorizedByTitle)
      && !m.discriminates)

/-- (d): the authority "shall authorize or order competitive rather than
regulatory methods to achieve the goals of this chapter to the greatest extent
feasible and shall adopt rules and issue orders that are both practical and
limited so as to impose the least impact on competition." `true`: the measure
does not fall short of (d). -/
def s001d (r : Regulator) (m : Measure) : Bool :=
  !r.bound ||
    ((m.competitiveMethod || !m.competitiveFeasible) && m.practical && m.leastImpact)

#guard s001c ⟨.commission, false⟩ { regulatesCompetitive := true, authorizedByTitle := true }
#guard !s001c ⟨.commission, false⟩ { restrictsCompetition := true }
#guard !s001c ⟨.commission, false⟩ { authorizedByTitle := true, discriminates := true }
#guard s001c ⟨.municipalUtilityGoverningBody, false⟩ { discriminates := true }
#guard !s001c ⟨.municipalUtilityGoverningBody, true⟩ { discriminates := true }
#guard s001d ⟨.commission, false⟩ { competitiveMethod := false, competitiveFeasible := false }
#guard !s001d ⟨.otherAuthority, false⟩ { competitiveMethod := false }
#guard !s001d ⟨.commission, false⟩ { leastImpact := false }

/-! ## § 39.001(e): review of competition rules -/

inductive ReviewCourt where
  | third | fifteenth
  deriving DecidableEq, Repr

/-- (e): "Judicial review of the validity of competition rules shall be
commenced in the Court of Appeals for the Fifteenth Court of Appeals District".
S.B. 1045 (2023), § 1.15(a): the change applies "to appeals perfected on or after
September 1, 2024"; an earlier appeal went to the Third Court. -/
def s001eCourt (perfected : Day) : ReviewCourt :=
  if date 2024 9 1 ≤ perfected then .fifteenth else .third

/-- The court that has the appeal on `asOf`. S.B. 1045 § 1.15(b): "On September
1, 2024, all cases pending in other courts of appeal that were filed on or after
September 1, 2023", and within the Fifteenth Court's exclusive jurisdiction, are
transferred to it. A challenge to a commission rule is a matter brought against
a commission of the executive branch (Gov't Code § 22.220(d)(1)). The filing
day is taken to be the day the appeal is perfected. -/
def s001eHearingCourt (perfected asOf : Day) (pendingOnTransferDay : Bool) : ReviewCourt :=
  if date 2024 9 1 ≤ asOf && date 2023 9 1 ≤ perfected && pendingOnTransferDay then .fifteenth
  else s001eCourt perfected

#guard s001eCourt (date 2024 8 31) == .third && s001eCourt (date 2024 9 1) == .fifteenth
#guard s001eHearingCourt (date 2023 9 1) (date 2024 10 1) true == .fifteenth
#guard s001eHearingCourt (date 2023 8 31) (date 2024 10 1) true == .third
#guard s001eHearingCourt (date 2024 1 5) (date 2024 8 31) true == .third
#guard s001eHearingCourt (date 2024 1 5) (date 2024 10 1) false == .third

/-- Something offered as part of the record on review. -/
inductive RecordItem where
  /-- (1) "the notice of the proposed rule" -/
  | notice
  /-- (2) "the comments of all interested persons" -/
  | comment
  /-- (3) "all studies, reports, memoranda, or other materials", with whether
  the commission relied on it in adopting the rule. -/
  | material (reliedOn : Bool)
  /-- (4) "the order adopting the rule" -/
  | adoptingOrder
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- (e)(1)–(4): what "The rulemaking record consists of". Review "shall be
limited to" it. -/
def s001eInRecord : RecordItem → Bool
  | .notice => true
  | .comment => true
  | .material reliedOn => reliedOn
  | .adoptingOrder => true
  | .other => false

#guard s001eInRecord (.material true) && !s001eInRecord (.material false) && !s001eInRecord .other

/-! ## § 39.001(f): the appeal -/

/-- (f): the notice of appeal is filed and served "not later than the 15th day
after the date on which the rule as adopted is published in the Texas
Register." -/
def s001fNoticeDue (holiday : Holidays) (published : Day) : Day :=
  lastDay holiday (published.plus 15)

/-- A challenger's notice of appeal. -/
structure NoticeOfAppeal where
  filed : Day
  servedOnCommission : Day
  /-- "designate the person challenging the rule as the appellant" -/
  challengerAsAppellant : Bool := true
  /-- "and the commission as the appellee" -/
  commissionAsAppellee : Bool := true
  deriving Repr

/-- Both the filing and the service by the 15th day. -/
def s001fNoticeTimely (holiday : Holidays) (published : Day) (n : NoticeOfAppeal) : Bool :=
  n.filed ≤ s001fNoticeDue holiday published
    && n.servedOnCommission ≤ s001fNoticeDue holiday published

/-- "The notice of appeal shall designate" both parties. -/
def s001fNoticeDesignates (n : NoticeOfAppeal) : Bool :=
  n.challengerAsAppellant && n.commissionAsAppellee

/-- "file it with the court of appeals not later than the 30th day after the
date the notice of appeal is served on the commission." -/
def s001fRecordDue (holiday : Holidays) (served : Day) : Day := lastDay holiday (served.plus 30)

/-- The appellant and supporting intervenors: "not later than the 30th day after
the date the commission files the rulemaking record." -/
def s001fAppellantBriefDue (holiday : Holidays) (recordFiled : Day) : Day :=
  lastDay holiday (recordFiled.plus 30)

/-- The commission and supporting intervenors: "not later than the 60th day after
the date the appellant files the appellant's brief." -/
def s001fAppelleeBriefDue (holiday : Holidays) (appellantBriefFiled : Day) : Day :=
  lastDay holiday (appellantBriefFiled.plus 60)

-- Published Friday January 2, 2026: the 15th day is Saturday the 17th, so the
-- notice is timely on Monday the 19th, or on Tuesday the 20th if the 19th is a holiday.
#guard s001fNoticeDue noHolidays (date 2026 1 2) == date 2026 1 19
#guard s001fNoticeDue (· == date 2026 1 19) (date 2026 1 2) == date 2026 1 20
#guard s001fNoticeTimely noHolidays (date 2026 1 2)
  { filed := date 2026 1 19, servedOnCommission := date 2026 1 19 }
#guard !s001fNoticeTimely noHolidays (date 2026 1 2)
  { filed := date 2026 1 19, servedOnCommission := date 2026 1 20 }
#guard s001fNoticeDesignates { filed := date 2026 1 5, servedOnCommission := date 2026 1 5 }
#guard s001fRecordDue noHolidays (date 2026 1 5) == date 2026 2 4
#guard s001fAppellantBriefDue noHolidays (date 2026 2 4) == date 2026 3 6
#guard s001fAppelleeBriefDue noHolidays (date 2026 3 6) == date 2026 5 5

/-- The deadlines (f) sets. -/
inductive FilingDeadline where
  | noticeOfAppeal | record | appellantBrief | appelleeBrief
  deriving DecidableEq, Repr

/-- "The court of appeals may, on its own motion or on motion of any person for
good cause, modify the filing deadlines prescribed by this subsection." **A
choice:** the 15-day notice of appeal, which is what brings the case to the
court, is not one it may modify; see `CaseLaw.modifyNoticeDeadline`. -/
def s001fMayModify (x : FilingDeadline) (goodCause : Bool) : Bool :=
  goodCause && x != .noticeOfAppeal

#guard s001fMayModify .record true && !s001fMayModify .record false
  && !s001fMayModify .noticeOfAppeal true

inductive Judgment where
  | affirm | reverse | reverseAndRemand
  deriving DecidableEq, Repr

/-- "The court of appeals shall render judgment affirming the rule or reversing
and, if appropriate on reversal, remanding the rule to the commission". -/
def s001fJudgment (ruleValid remandAppropriate : Bool) : Judgment :=
  if ruleValid then .affirm else if remandAppropriate then .reverseAndRemand else .reverse

#guard s001fJudgment true true == .affirm && s001fJudgment false true == .reverseAndRemand
  && s001fJudgment false false == .reverse

/-! ## Stranded cost (§ 39.251(7)) -/

/-- What § 39.251(7) sets against market value. -/
structure BookSide where
  /-- "the net book value of generation assets", as of `bookValueDate`. -/
  netBook : Cents
  /-- "stranded costs incurred under Section 39.263", the air quality capital costs
  that section lets in: "book value ... shall include" them. -/
  cleanup : Cents := 0
  /-- "any above market purchased power costs" -/
  aboveMarketPurchasedPower : Cents := 0
  /-- "any deferred debit related to a utility's discontinuance of the application
  of Statement of Financial Accounting Standards No. 71 ... for generation-related
  assets" -/
  deferredDebit : Cents := 0
  /-- "if required by the provisions of this chapter". -/
  debitRequired : Bool := true
  deriving DecidableEq, Repr

/-- § 39.251(7): "book value ... shall include stranded costs incurred under
Section 39.263." -/
def bookValue (b : BookSide) : Cents := b.netBook + b.cleanup

/-- The deferred debit, which counts only "if required by the provisions of this
chapter". -/
def deferredDebitCounted (b : BookSide) : Cents :=
  if b.debitRequired then b.deferredDebit else 0

/-- § 39.251(7): "the positive excess of the net book value of generation assets
over the market value of the assets, taking into account all of the electric
utility's generation assets, any above market purchased power costs, and any
deferred debit" for discontinuing Statement of Financial Accounting Standards
No. 71. **A choice:** the purchased power costs and the deferred debit are
added to book value before market value is subtracted, so a market value above
book offsets them; see `CaseLaw.strandedCostNetting`. -/
def strandedCost (b : BookSide) (marketValue : Cents) : Cents :=
  bookValue b + b.aboveMarketPurchasedPower + deferredDebitCounted b - marketValue

#guard strandedCost { netBook := 500_00, aboveMarketPurchasedPower := 100_00 } 450_00 == 150_00
#guard strandedCost { netBook := 500_00 } 600_00 == 0
#guard strandedCost { netBook := 500_00, cleanup := 40_00 } 450_00 == 90_00
#guard strandedCost { netBook := 500_00, deferredDebit := 30_00 } 450_00 == 80_00
#guard strandedCost { netBook := 500_00, deferredDebit := 30_00, debitRequired := false } 450_00
  == 50_00

/-- § 39.251(7): for § 39.262 "book value shall be established as of December 31,
2001, or the date a market value is established through a market valuation
method under Section 39.262(h), whichever is earlier, and shall include stranded
costs incurred under Section 39.263." The date; `bookValue` has what is
included. -/
def bookValueDate (marketValueEstablished : Option Day) : Day :=
  match marketValueEstablished with
  | none => date 2001 12 31
  | some x => x.earlier (date 2001 12 31)

#guard bookValueDate none == date 2001 12 31
#guard bookValueDate (some (date 2000 6 1)) == date 2000 6 1
#guard bookValueDate (some (date 2003 6 1)) == date 2001 12 31

/-! ## § 39.262(a): no overrecovery -/

/-- What the three companies have recovered of stranded costs, through this
section or "the measures provided by the other sections of this chapter". -/
structure Recovered where
  electricUtility : Cents := 0
  affiliatedRetailProvider : Cents := 0
  affiliatedTdu : Cents := 0
  deriving DecidableEq, Repr

/-- (a): the utility, "together with its affiliated retail electric provider and
its affiliated transmission and distribution utility, may not be permitted to
overrecover stranded costs". The three are counted together. -/
def s262a (r : Recovered) (stranded : Cents) : Bool :=
  stranded < r.electricUtility + r.affiliatedRetailProvider + r.affiliatedTdu

#guard !s262a { electricUtility := 60_00, affiliatedTdu := 40_00 } 100_00
#guard s262a { electricUtility := 60_00, affiliatedRetailProvider := 1,
               affiliatedTdu := 40_00 } 100_00

/-! ## § 39.262(b): annual reports after the freeze period -/

/-- § 31.002(8): "the period beginning on January 1, 1999, and ending on
December 31, 2001." The calendar years in it. -/
def freezeYear (y : Nat) : Bool := 1999 ≤ y && y ≤ 2001

/-- Whether a utility files the annual report for calendar year `y`. During the
freeze period § 39.257(a) requires it; afterwards (b): a utility in a power
region "that is not certified under Section 39.152" shall "continue to file
annual reports" as if the freeze period remained in effect, "until the time the
power region qualifies as certified". `certified` is the day of certification,
if any. **A choice:** a year is covered if any part of it came before
certification; see `CaseLaw.certificationYearReport`. -/
def s262b (certified : Option Day) (y : Nat) : Bool :=
  freezeYear y ||
    (2002 ≤ y && (match certified with
      | none => true
      | some x => date y 1 1 < x))

/-- The other reading of `s262b`: only a year that ended before certification. -/
def s262bWholeYear (certified : Option Day) (y : Nat) : Bool :=
  freezeYear y ||
    (2002 ≤ y && (match certified with
      | none => true
      | some x => date y 12 31 < x))

#guard s262b none 2005 && s262b (some (date 2000 1 1)) 2001 && !s262b none 1998
#guard s262b (some (date 2003 6 1)) 2003 && !s262b (some (date 2003 6 1)) 2004
#guard !s262b (some (date 2003 1 1)) 2003
#guard !s262bWholeYear (some (date 2003 6 1)) 2003 && s262bWholeYear (some (date 2003 6 1)) 2002

/-- § 39.257(a), which (b) keeps in effect: the report is filed "not later than 90
days after the end of each year". -/
def reportDue (holiday : Holidays) (y : Nat) : Day := lastDay holiday ((date y 12 31).plus 90)

/-- (b) and § 39.261(b): the staff and the office communicate disagreements "not
later than the 180th day after the date the report is filed". -/
def disagreementsDue (holiday : Holidays) (reportFiled : Day) : Day :=
  lastDay holiday (reportFiled.plus 180)

-- For 2001 the 90th day is Sunday March 31, 2002.
#guard reportDue noHolidays 2001 == date 2002 4 1
#guard reportDue noHolidays 2003 == date 2004 3 30
#guard disagreementsDue noHolidays (date 2002 4 1) == date 2002 9 30

/-! ## § 39.262(c): the joint filing -/

structure TrueUpFiling where
  filed : Day
  byTdu : Bool := true
  byRetailProvider : Bool := true
  byGenerationCompany : Bool := true
  deriving Repr

/-- (c): "After January 10, 2004, at a schedule and under procedures to be
determined by the commission," the three "shall jointly file". The commission's
own schedule is not modelled. -/
def s262cFiling (f : TrueUpFiling) : Bool :=
  date 2004 1 10 < f.filed && f.byTdu && f.byRetailProvider && f.byGenerationCompany

#guard s262cFiling { filed := date 2004 1 11 } && !s262cFiling { filed := date 2004 1 10 }
#guard !s262cFiling { filed := date 2004 3 31, byRetailProvider := false }

/-- (c): the finalized stranded costs less "the estimated stranded costs used to
develop the competition transition charge". Positive: under-estimated. -/
def s262cDifference (final estimated : Cents) : Int := (final : Int) - estimated

/-- (c): "the amounts recovered under this section": the under-estimated
difference of (c), and what is recovered under the other subsections, such as a
bill under (d) or an adjustment under (f). `other` is that second amount, as
shown; this file does not net it against credits. -/
def s262cRecovered (difference : Int) (other : Cents) : Cents := difference.toNat + other

/-- (c): "at the utility's option, any or all of the amounts recovered under this
section may be securitized under Subchapter G": how much of `wanted` may be. -/
def s262cSecuritized (recovered wanted : Cents) : Cents := min wanted recovered

/-- (c): "Any resulting difference shall be applied to the nonbypassable delivery
rates", except what is securitized. `ofDifference` is the part of the difference
the utility elects to securitize. -/
def s262cToRates (difference : Int) (ofDifference : Cents) : Int :=
  difference - s262cSecuritized difference.toNat ofDifference

#guard s262cDifference 120_00 100_00 == 20_00 && s262cDifference 80_00 100_00 == -20_00
#guard s262cToRates 20_00 0 == 20_00 && s262cToRates 20_00 15_00 == 5_00
#guard s262cToRates (-20_00) 15_00 == -20_00
-- No stranded cost difference, but $50 billed under (d): the $50 may be securitized.
#guard s262cSecuritized (s262cRecovered (s262cDifference 100_00 100_00) 50_00) 50_00 == 50_00
#guard s262cSecuritized (s262cRecovered 20_00 50_00) 90_00 == 70_00
#guard s262cSecuritized (s262cRecovered (-20_00) 0) 15_00 == 0

/-! ## § 39.262(d): the generation company's credit or bill -/

structure GenerationTrueUp where
  /-- (d)(1), the final fuel balance of § 39.202(c): fuel costs and revenues for
  the period ending the day before customer choice. -/
  fuelCosts : Cents := 0
  fuelRevenues : Cents := 0
  /-- (d)(2): what the capacity auctions of §§ 39.153 and 39.156 brought. -/
  auctionPrice : Cents := 0
  /-- (d)(2): the ECOM model's "power cost projections" for "the same time
  period". -/
  ecomProjection : Cents := 0
  deriving DecidableEq, Repr

inductive CreditOrBill where
  | credit (amount : Cents)
  | bill (amount : Cents)
  | nothing
  deriving DecidableEq, Repr

/-- (d): "the net sum of" (1) and (2); positive is owed by the transmission and
distribution utility. An under-recovered fuel balance is billed. **A choice:**
the text says "any difference" and not which way it runs; an auction price below
the projection is billed and one above it credited, since the estimate assumed
the projection. See `CaseLaw.auctionDifferenceDirection`. -/
def s262dNet (g : GenerationTrueUp) : Int :=
  ((g.fuelCosts : Int) - g.fuelRevenues) + ((g.ecomProjection : Int) - g.auctionPrice)

/-- (d): "either credit or bill to the transmission and distribution utility". -/
def s262d (g : GenerationTrueUp) : CreditOrBill :=
  if 0 < s262dNet g then .bill (s262dNet g).toNat
  else if s262dNet g < 0 then .credit (-s262dNet g).toNat
  else .nothing

#guard s262d { fuelCosts := 50_00, fuelRevenues := 40_00 } == .bill 10_00
#guard s262d { fuelCosts := 50_00, fuelRevenues := 40_00,
               auctionPrice := 130_00, ecomProjection := 100_00 } == .credit 20_00
#guard s262d { auctionPrice := 100_00, ecomProjection := 100_00 } == .nothing

/-! ## § 39.262(e): the price-to-beat credit -/

/-- The two classes that had a price to beat, § 39.202(e)(1) and (2). A small
commercial customer has "a peak demand of 1,000 kilowatts or less",
§ 39.202(o). -/
inductive CustomerClass where
  | residential | smallCommercial
  deriving DecidableEq, Repr

/-- One class of one affiliated retail electric provider. -/
structure PriceToBeatFacts where
  customerClass : CustomerClass := .residential
  /-- The price to beat of § 39.202, per megawatt hour. -/
  priceToBeat : Cents := 0
  /-- The nonbypassable delivery charge of § 39.201, per megawatt hour. -/
  deliveryCharge : Cents := 0
  /-- "the prevailing market price of electricity during the same time period",
  per megawatt hour. -/
  marketPrice : Cents := 0
  megawattHours : Nat := 0
  /-- The day the commission determined that the 40 percent of § 39.202(e)(1)
  (residential) or (e)(2) (small commercial) was met for this class, if it did. -/
  thresholdDetermined : Option Day := none
  /-- Customers of this class served by the affiliated transmission and
  distribution utility "buying electricity from the affiliated retail electric
  provider at the price to beat on the second anniversary". -/
  customersAtPriceToBeat : Nat := 0
  /-- "the number of new customers obtained outside the service area" -/
  newCustomersOutside : Nat := 0
  deriving Repr

/-- (e): "any positive difference between the price to beat", reduced by the
delivery charge, "and the prevailing market price", on the electricity sold. -/
def s262eDifference (f : PriceToBeatFacts) : Cents :=
  (f.priceToBeat - f.deliveryCharge - f.marketPrice) * f.megawattHours

/-- (e): no reconciliation "for the applicable customer class" for a provider
"that satisfies the requirements of Section 39.202(e)(1) or (2) before the
expiration of two years from the introduction of customer choice." **Choices:**
the two years end on the second anniversary, as Gov't Code § 311.014(c) counts
months, and that day is still before their expiration (`CaseLaw.twoYearBoundary`);
when that day is a Saturday, Sunday or legal holiday the period runs on to the
next day that is not, § 311.014(b) (`CaseLaw.twoYearHolidayExtension`). -/
def s262eExempt (holiday : Holidays) (customerChoice : Day) (f : PriceToBeatFacts) : Bool :=
  match f.thresholdDetermined with
  | none => false
  | some x => x ≤ lastDay holiday (plusYears customerChoice 2)

/-- (e): the ceiling, the customers at the price to beat "minus the number of new
customers obtained outside the service area, multiplied by $150." **A choice:**
counted class by class; see `CaseLaw.capPerClass`. -/
def s262eCap (f : PriceToBeatFacts) : Cents :=
  (f.customersAtPriceToBeat - f.newCustomersOutside) * 150_00

/-- (e): what the retail provider credits to the transmission and distribution
utility. -/
def s262e (holiday : Holidays) (customerChoice : Day) (f : PriceToBeatFacts) : Cents :=
  if s262eExempt holiday customerChoice f then 0 else min (s262eDifference f) (s262eCap f)

/-- $90 price to beat, $20 delivery, $40 market: $30 a megawatt hour on 1,000. -/
def sampleClass : PriceToBeatFacts :=
  { priceToBeat := 90_00, deliveryCharge := 20_00, marketPrice := 40_00, megawattHours := 1000,
    customersAtPriceToBeat := 300, newCustomersOutside := 100 }

#guard s262eDifference sampleClass == 30_000_00
#guard s262eCap sampleClass == 30_000_00
/-- New Year's Day 2004, a Thursday, on which the two years from January 1, 2002
end. -/
def newYear2004 : Holidays := (· == date 2004 1 1)

#guard s262e newYear2004 (date 2002 1 1) sampleClass == 30_000_00
#guard s262e newYear2004 (date 2002 1 1) { sampleClass with newCustomersOutside := 200 }
  == 15_000_00
#guard s262e newYear2004 (date 2002 1 1) { sampleClass with marketPrice := 80_00 } == 0
#guard s262e newYear2004 (date 2002 1 1)
  { sampleClass with thresholdDetermined := some (date 2004 1 1) } == 0
#guard s262e newYear2004 (date 2002 1 1)
  { sampleClass with thresholdDetermined := some (date 2004 1 2) } == 0
#guard s262e newYear2004 (date 2002 1 1)
  { sampleClass with thresholdDetermined := some (date 2004 1 3) } == 30_000_00

/-! ## § 39.262(f): regulatory assets -/

structure RateOrder where
  regulatoryAssetsApproved : Cents
  effective : Day
  deriving Repr

/-- (f): the amount "approved in a rate order which became effective on or before
September 1, 1999". **A choice:** with no such order, nothing was approved; see
`CaseLaw.noBaselineOrder`. -/
def s262fApproved : Option RateOrder → Cents
  | none => 0
  | some o => if o.effective ≤ date 1999 9 1 then o.regulatoryAssetsApproved else 0

/-- (f): to the extent the amount in a transition charge or competition
transition charge exceeds the approved amount, "the commission shall conduct a
review during the true-up proceeding". The amount under review. -/
def s262fReview (included : Cents) (order : Option RateOrder) : Cents :=
  included - s262fApproved order

inductive RateTarget where
  /-- "the transmission and distribution utility's nonbypassable delivery rates" -/
  | deliveryRates
  /-- "a transition charge established under Subchapter G" -/
  | transitionCharge
  deriving DecidableEq, Repr

/-- (f): on a finding that the amount is "subject to modification, a credit or
other rate adjustment shall be made" to delivery rates; "provided, however, that
no adjustment may be made to a transition charge". -/
def s262fAdjusts (subjectToModification : Bool) (t : RateTarget) : Bool :=
  subjectToModification && t == .deliveryRates

#guard s262fReview 80_00 (some ⟨50_00, date 1999 9 1⟩) == 30_00
#guard s262fReview 80_00 (some ⟨50_00, date 1999 9 2⟩) == 80_00
#guard s262fReview 40_00 (some ⟨50_00, date 1998 1 1⟩) == 0
#guard s262fAdjusts true .deliveryRates && !s262fAdjusts true .transitionCharge
  && !s262fAdjusts false .deliveryRates

/-! ## § 39.262(g): adjusting the delivery rates -/

/-- (g): "Based on the credits or bills received from its affiliates under
Subsections (d), (e), and (f)", the net adjustment; positive raises rates. `f` is
the signed adjustment ordered under (f). -/
def s262gNet (dNet : Int) (eCredit : Cents) (f : Int) : Int := dNet - eCredit + f

#guard s262gNet 100_00 30_00 (-10_00) == 60_00

/-- (g), rates "not sufficient": "the commission may extend the original
collection period for the charge". -/
def s262gMayExtend (insufficient : Bool) : Bool := insufficient

/-- "or, if necessary, increase the charge." **A choice:** an increase is
necessary only when extending the period would not suffice; see
`CaseLaw.increaseOnlyIfNecessary`. -/
def s262gMayIncrease (insufficient extensionSuffices : Bool) : Bool :=
  insufficient && !extensionSuffices

#guard s262gMayExtend true && !s262gMayExtend false
#guard s262gMayIncrease true false && !s262gMayIncrease true true

/-- The three reductions of (g)(1)–(3); (4) is any combination of them. -/
structure Reduction where
  /-- (1) "the competition transition charge" -/
  transitionCharge : Cents := 0
  /-- (2) "the depreciation expense that has been redirected under Section
  39.256" -/
  redirectedDepreciation : Cents := 0
  /-- (3) "the transmission and distribution utility's rates" -/
  rates : Cents := 0
  deriving DecidableEq, Repr

def Reduction.total (x : Reduction) : Cents :=
  x.transitionCharge + x.redirectedDepreciation + x.rates

/-- The limits on each part: the charge only "to the extent it has not been
securitized", and no more depreciation than was redirected. -/
def Reduction.within (x : Reduction) (unsecuritized redirected : Cents) : Bool :=
  x.transitionCharge ≤ unsecuritized && x.redirectedDepreciation ≤ redirected

/-- (g), rates "larger than are needed": "the commission shall correspondingly
reduce" by (1)–(4). The reductions must add up to the excess. -/
def s262gReduction (excess unsecuritized redirected : Cents) (x : Reduction) : Bool :=
  x.within unsecuritized redirected && x.total == excess

/-- § 39.201(l), for comparison: a competition transition charge "larger than is
needed to recover any remaining stranded costs", which "the commission may"
reduce. Nothing need be done. -/
def s201lReduction (excess unsecuritized redirected : Cents) (x : Reduction) : Bool :=
  x.within unsecuritized redirected && x.total ≤ excess

#guard s262gReduction 50_00 20_00 10_00 { transitionCharge := 20_00, redirectedDepreciation := 10_00,
                                          rates := 20_00 }
#guard !s262gReduction 50_00 20_00 10_00 { transitionCharge := 30_00, rates := 20_00 }
#guard s262gReduction 50_00 0 0 { rates := 50_00 }
#guard !s262gReduction 50_00 20_00 10_00 {}
#guard s201lReduction 50_00 20_00 10_00 {}

/-! ## § 39.262(h): market valuation -/

/-- "at any time after December 31, 1999" -/
def after1999 (x : Day) : Bool := date 1999 12 31 < x

/-- (h)(1), a sale of assets. -/
structure Sale where
  day : Day
  /-- The sale includes "all generating assets associated with each generating
  plant that is sold". -/
  wholePlants : Bool := true
  /-- "in a bona fide third-party transaction" -/
  bonaFideThirdParty : Bool := true
  /-- "under a competitive offering" -/
  competitiveOffering : Bool := true
  /-- "the total net value realized from the sale" -/
  netValueRealized : Cents := 0
  deriving Repr

/-- (h)(1): the market value the sale establishes, if it qualifies. -/
def s262h1 (s : Sale) : Option Cents :=
  if after1999 s.day && s.wholePlants && s.bonaFideThirdParty && s.competitiveOffering then
    some s.netValueRealized
  else none

#guard s262h1 { day := date 2000 1 1, netValueRealized := 900_00 } == some 900_00
#guard s262h1 { day := date 1999 12 31 } == none
#guard s262h1 { day := date 2001 1 1, wholePlants := false } == none

/-- (h)(2)–(3): one transferee corporation. -/
structure Transferee where
  transferred : Day
  sharesSold : Nat
  sharesOutstanding : Nat
  /-- The stock "is spun off and sold to public investors through a national
  stock exchange". -/
  soldThroughNationalExchange : Bool := true
  /-- The first day the common stock was traded. -/
  firstTraded : Day
  /-- The closing prices per share on "the last 120 consecutive trading days
  before the filing", oldest first. -/
  closes : List Cents
  /-- "book value of each transferee corporation's debt" -/
  debtBook : Cents := 0
  /-- "and preferred stock securities" -/
  preferredBook : Cents := 0
  /-- Net book value of assets it acquired "from any entity other than the
  affiliated electric utility or power generation company". -/
  acquiredFromOthersBook : Cents := 0
  deriving Repr

inductive StockMethod where
  /-- (h)(2) -/
  | full
  /-- (h)(3) -/
  | partialStock
  /-- Neither: too little stock sold, or another condition fails. -/
  | none
  deriving DecidableEq, Repr

/-- How much was sold: "not less than 51 percent" is (h)(2); "at least 19
percent, but less than 51 percent" is (h)(3). -/
def portion (sold outstanding : Nat) : StockMethod :=
  if outstanding == 0 then .none
  else if 51 * outstanding ≤ 100 * sold then .full
  else if 19 * outstanding ≤ 100 * sold then .partialStock
  else .none

#guard portion 51 100 == .full && portion 50 100 == .partialStock && portion 19 100 == .partialStock
  && portion 18 100 == .none

/-- "has been traded for not less than one year". **A choice:** the year is
complete by the day of the (c) filing; see `CaseLaw.oneYearMeasuredWhen`. -/
def tradedOneYear (firstTraded filing : Day) : Bool := plusYears firstTraded 1 ≤ filing

/-- Which stock method applies to `t` for a filing made on `filing`. -/
def stockMethod (filing : Day) (t : Transferee) : StockMethod :=
  if after1999 t.transferred && t.soldThroughNationalExchange && tradedOneYear t.firstTraded filing
  then portion t.sharesSold t.sharesOutstanding else .none

/-- The total of the "30 consecutive trading days chosen by the commission out of
the last 120 consecutive trading days", beginning `start` days into the 120.
`none` if the 30 do not lie inside them. -/
def windowTotal (closes : List Cents) (start : Nat) : Option Cents :=
  if closes.length == 120 && start + 30 ≤ 120 then some ((closes.drop start).take 30).sum
  else none

/-- "the resulting average daily closing price" over the 30 days, taken for all
the shares: "the market value of the common stock equity". Whole cents, the
remainder dropped. -/
def equityValue (t : Transferee) (start : Nat) : Option Cents :=
  (windowTotal t.closes start).map fun total => total * t.sharesOutstanding / 30

/-- (h)(2)–(3): debt and preferred book value "shall be added", and the value
"reduced by the corresponding net book value of the assets" acquired from
others. "The resulting market value of the assets". -/
def assetValue (t : Transferee) (equity : Cents) : Int :=
  ((equity + t.debtBook + t.preferredBook : Nat) : Int) - t.acquiredFromOthersBook

def sampleTransferee : Transferee :=
  { transferred := date 2001 1 2, sharesSold := 60, sharesOutstanding := 100,
    firstTraded := date 2002 6 3, closes := List.replicate 120 10_00,
    debtBook := 500_00, preferredBook := 100_00, acquiredFromOthersBook := 50_00 }

#guard stockMethod (date 2004 3 31) sampleTransferee == .full
#guard stockMethod (date 2003 6 2) sampleTransferee == .none
#guard stockMethod (date 2003 6 3) sampleTransferee == .full
#guard equityValue sampleTransferee 90 == some 1000_00 && equityValue sampleTransferee 91 == none
#guard assetValue sampleTransferee 1000_00 == 1550_00

inductive Ranking where
  | securitiesData | institutionalInvestor | other
  deriving DecidableEq, Repr

/-- A member of the (h)(3) valuation panel. -/
structure Expert where
  independent : Bool := true
  /-- "chosen from proposals submitted in response to commission requests" -/
  fromProposal : Bool := true
  /-- The rank of the expert's investment bank, by "the dollar amount of public
  offerings of long-term debt and equity of United States investor-owned electric
  companies over the immediately preceding three years". -/
  bankRank : Nat
  rankedBy : Ranking := .securitiesData
  deriving DecidableEq, Repr

/-- (h)(3): "a valuation panel of three independent financial experts", from
proposals, "from the top 10 nationally recognized investment banks" as ranked by
either publication. -/
def panelQualified (p : List Expert) : Bool :=
  p.length == 3 && p.all fun e =>
    e.independent && e.fromProposal && 1 ≤ e.bankRank && e.bankRank ≤ 10 && e.rankedBy != .other

#guard panelQualified [⟨true, true, 1, .securitiesData⟩, ⟨true, true, 10, .institutionalInvestor⟩,
  ⟨true, true, 5, .securitiesData⟩]
#guard !panelQualified [⟨true, true, 1, .securitiesData⟩, ⟨true, true, 11, .securitiesData⟩,
  ⟨true, true, 5, .securitiesData⟩]
#guard !panelQualified [{ bankRank := 1 }, { bankRank := 2 }]

/-- What the commission does with the (h)(3) market valuation, which is
"presumed to establish" the value. -/
inductive PanelRoute where
  /-- "The commission may accept the market valuation to conclusively establish
  the value". -/
  | accepted
  /-- It convenes a panel. `controlPremium` is the amount the panel determines
  for the retained interest, if it finds one exists; `representative`, whether
  the percentage sold "is fairly representative of the total common stock
  equity". -/
  | panel (representative : Bool) (controlPremium : Option Cents)
  deriving DecidableEq, Repr

/-- (h)(3): the value of the common stock equity. The commission "shall adopt"
the panel's premium "but may not increase the market value by a control premium
greater than 10 percent." The 10 percent is of the value of the retained block of
shares, the shares not sold (`CaseLaw.controlPremiumBase_ruling`). Whole cents,
the remainder dropped. -/
def s262h3Equity (market : Cents) (sharesSold sharesOutstanding : Nat) : PanelRoute → Cents
  | .accepted => market
  | .panel _ none => market
  | .panel _ (some p) =>
      market + min p (market * (sharesOutstanding - sharesSold) / (10 * sharesOutstanding))

#guard s262h3Equity 1000_00 40 100 .accepted == 1000_00
#guard s262h3Equity 1000_00 40 100 (.panel false (some 40_00)) == 1040_00
-- 60 percent retained, $600 of the equity: the premium adds at most $60.
#guard s262h3Equity 1000_00 40 100 (.panel false (some 400_00)) == 1060_00
#guard s262h3Equity 1000_00 50 100 (.panel false (some 400_00)) == 1050_00
#guard s262h3Equity 1000_00 40 100 (.panel false none) == 1000_00

/-- (h)(4), an exchange of assets. -/
structure Exchange where
  day : Day
  /-- "in a bona fide third-party exchange transaction" -/
  bonaFideThirdParty : Bool := true
  bookValue : Cents
  /-- "the market value of the transferred assets at the time of the exchange" -/
  marketValue : Cents
  considerationReceived : Cents := 0
  considerationGiven : Cents := 0
  deriving Repr

/-- (h)(4): "the stranded costs related to the transferred assets shall be the
difference between the book value and the market value of the transferred assets
at the time of the exchange, taking into account any other consideration received
or given." Signed: it is netted with the other assets (§ 39.251(7)). **A
choice:** consideration received lowers the figure and consideration given raises
it; see `CaseLaw.considerationDirection`. -/
def s262h4 (x : Exchange) : Option Int :=
  if after1999 x.day && x.bonaFideThirdParty then
    some ((x.bookValue : Int) - x.marketValue - x.considerationReceived + x.considerationGiven)
  else none

#guard s262h4 { day := date 2000 5 1, bookValue := 100_00, marketValue := 60_00,
                considerationReceived := 10_00 } == some 30_00
#guard s262h4 { day := date 2000 5 1, bookValue := 60_00, marketValue := 100_00 } == some (-40_00)
#guard s262h4 { day := date 1999 5 1, bookValue := 100_00, marketValue := 60_00 } == none

/-- The offer of sale that (h)(4) asks for. -/
structure OfferOfSale where
  /-- "broad public notice of the offer" -/
  broadPublicNotice : Bool
  /-- "a reasonable opportunity for other parties to bid on the asset" -/
  reasonableOpportunityToBid : Bool
  deriving DecidableEq, Repr

def OfferOfSale.proper (o : OfferOfSale) : Bool :=
  o.broadPublicNotice && o.reasonableOpportunityToBid

/-- (h)(4): market value "may be determined through an appraisal by a nationally
recognized independent appraisal firm, if the market value is subject to a market
valuation by means of an offer of sale". -/
def appraisalUsable (nationallyRecognizedIndependent : Bool) (offer : Option OfferOfSale) : Bool :=
  nationallyRecognizedIndependent && offer.any (·.proper)

/-- What the owner's reserve price may be "based on": "the sum of the appraised
value of the asset and the tax impact of selling the asset, as determined by the
commission." -/
def reservePriceBasis (appraised taxImpact : Cents) : Cents := appraised + taxImpact

#guard appraisalUsable true (some ⟨true, true⟩) && !appraisalUsable true none
#guard !appraisalUsable true (some ⟨true, false⟩) && !appraisalUsable false (some ⟨true, true⟩)
#guard reservePriceBasis 100_00 15_00 == 115_00

/-! ## § 39.262(i): nuclear assets and the ECOM method -/

inductive Method where
  | saleOfAssets | stockValuation | partialStockValuation | exchangeOfAssets | ecom
  deriving DecidableEq, Repr

/-- A generation asset, as (h) and (i) sort it. -/
structure Asset where
  nuclear : Bool
  /-- It has already been sold under (h)(1) or exchanged under (h)(4), so is not
  among the "remaining generation assets". -/
  soldOrExchanged : Bool := false
  deriving DecidableEq, Repr

/-- (i): "Unless" the utility or its generation company "combines all of its
remaining generation assets into one or more transferee corporations as described
in Subsections (h)(2) and (3)", it "shall quantify its stranded costs for nuclear
assets using the ECOM method." **A choice:** a nuclear asset already sold or
exchanged is not a remaining one; see `CaseLaw.soldNuclearAsset`. -/
def ecomRequired (x : Asset) (combinedAll : Bool) : Bool :=
  x.nuclear && !x.soldOrExchanged && !combinedAll

/-- (h) "Except as provided in Subsection (i)" and (i): may `m` be used for the
asset? -/
def methodAllowed (x : Asset) (combinedAll : Bool) (m : Method) : Bool :=
  if ecomRequired x combinedAll then m == .ecom else m != .ecom

#guard methodAllowed ⟨true, false⟩ false .ecom && !methodAllowed ⟨true, false⟩ false .saleOfAssets
#guard methodAllowed ⟨true, false⟩ true .stockValuation && !methodAllowed ⟨true, false⟩ true .ecom
#guard methodAllowed ⟨false, false⟩ false .saleOfAssets && !methodAllowed ⟨false, false⟩ false .ecom
#guard methodAllowed ⟨true, true⟩ false .saleOfAssets

/-- A rerun of the ECOM model, as (i) requires it. -/
structure EcomRun where
  /-- The methodology is that used in the 1998 report for the "base case". -/
  baseCaseMethodology : Bool := true
  updatedCompanyInputs : Bool := true
  updatedMarketPrice : Bool := true
  updatedGasForecasts : Bool := true
  /-- Capacity cost "based on the long-run marginal cost of the most economic new
  generation technology then available". -/
  longRunMarginalCapacityCost : Bool := true
  /-- Market-based natural gas forward prices are "available". -/
  forwardPricesAvailable : Bool := true
  usedForwardPrices : Bool := true
  /-- O&M and A&G growth rates benchmarked to comparable generating plants. -/
  costGrowthBenchmarked : Bool := true
  /-- Capital additions benchmarked "using the limitation in Section
  39.259(b)". -/
  capitalAdditionsBenchmarked : Bool := true
  deriving DecidableEq, Repr

def EcomRun.conforms (r : EcomRun) : Bool :=
  r.baseCaseMethodology && r.updatedCompanyInputs && r.updatedMarketPrice && r.updatedGasForecasts
    && r.longRunMarginalCapacityCost && (r.usedForwardPrices || !r.forwardPricesAvailable)
    && r.costGrowthBenchmarked && r.capitalAdditionsBenchmarked

#guard EcomRun.conforms {} && !EcomRun.conforms { usedForwardPrices := false }
#guard EcomRun.conforms { usedForwardPrices := false, forwardPricesAvailable := false }

/-- § 39.259(b), the limitation: capital additions "less than 1-1/2 percent" of
net plant in service on December 31, 1998, "less plant items previously
excluded", for each of 1999 through 2001, "are presumed prudent." -/
def presumedPrudent (y : Nat) (additions netPlant1998 excluded : Cents) : Bool :=
  freezeYear y && 200 * additions < 3 * (netPlant1998 - excluded)

#guard presumedPrudent 1999 14_99 1000_00 0 && !presumedPrudent 1999 15_00 1000_00 0
#guard !presumedPrudent 2002 1_00 1000_00 0

/-! ## § 39.262(j): the final order -/

/-- (j): "a final order not later than the 150th day after the date of the
filing under this section". -/
def s262jDue (holiday : Holidays) (filed : Day) : Day := lastDay holiday (filed.plus 150)

-- The 150th day after March 31, 2004 is Saturday August 28.
#guard s262jDue noHolidays (date 2004 3 31) == date 2004 8 30

/-! ## § 39.262(k): customers served by on-site generation -/

/-- The facility that served the customer's load. -/
inductive Facility where
  /-- A "fully operational qualifying facility": the day the load was first
  served by it, and the day of its substantially complete filings "for all
  necessary site-specific environmental permits", if any. -/
  | qualifying (servedFrom : Day) (permitFilings : Option Day)
  /-- "an on-site power production facility", its rated capacity in kilowatts. -/
  | onSite (ratedKw : Nat)
  deriving DecidableEq, Repr

/-- (k): load "lawfully served" by a qualifying facility "before September 1,
2001", whose filings were made "on or before December 31, 1999", or by an on-site
facility "with a rated capacity of 10 megawatts or less". This asks whether the
facility is one (k) reaches; how much of the load is `s262kProtectedLoad`. **A
choice:** the September 1 date belongs to the qualifying facility alone; see
`CaseLaw.septemberDateReachesOnSite`. -/
def s262kCovers (lawfullyServed : Bool) (f : Facility) : Bool :=
  lawfullyServed && (match f with
    | .qualifying servedFrom filings =>
        servedFrom < date 2001 9 1 && filings.any (· ≤ date 1999 12 31)
    | .onSite kw => kw ≤ 10000)

#guard s262kCovers true (.qualifying (date 2001 8 31) (some (date 1999 12 31)))
#guard !s262kCovers true (.qualifying (date 2001 9 1) (some (date 1999 12 31)))
#guard !s262kCovers true (.qualifying (date 2000 1 1) (some (date 2000 1 1)))
#guard s262kCovers true (.onSite 10000) && !s262kCovers true (.onSite 10001)
#guard !s262kCovers false (.onSite 100)

/-- (k): "to the extent that a customer's actual load has been lawfully served"
by such a facility: the part of the load (k) protects. `served` is the part the
facility served, a fact, in the same unit as `actualLoad`. -/
def s262kProtectedLoad (actualLoad served : Nat) (lawfullyServed : Bool) (f : Facility) : Nat :=
  if s262kCovers lawfullyServed f then min served actualLoad else 0

-- A 1 MW on-site unit served 300 of 1,000: the other 700 is charged as usual.
#guard s262kProtectedLoad 1000 300 true (.onSite 1000) == 300
#guard s262kProtectedLoad 1000 300 true (.onSite 10001) == 0

/-- What a stranded cost charge is figured on. -/
inductive ChargeBasis where
  /-- "services actually provided" by the transmission and distribution utility
  after the facility became fully operational. -/
  | servicesAfter
  /-- Costs of service under the utility's tariffs before then. -/
  | serviceBefore
  deriving DecidableEq, Repr

/-- (k): a charge on load the facility served (`s262kProtectedLoad`), assessed on
the customer after the facility becomes fully operational, is included only for
"services actually provided", and "may not include any costs associated with"
earlier service. Asked of each portion of the load: `protectedPortion` is whether
this portion is of the protected load. -/
def s262kMayInclude (protectedPortion assessedAfterOperational : Bool) (b : ChargeBasis) : Bool :=
  !(protectedPortion && assessedAfterOperational) || b == .servicesAfter

#guard !s262kMayInclude true true .serviceBefore && s262kMayInclude true true .servicesAfter
#guard s262kMayInclude false true .serviceBefore && s262kMayInclude true false .serviceBefore

/-- § 39.252(b)(1), which (k) is the exception to: "new on-site generation" is
capacity "greater than 10 megawatts" deliverable without the utility's lines that
was not, "on or before December 31, 1999," fully operational or supported by
substantially complete permit filings. -/
def newOnSiteGeneration (ratedKw : Nat) (deliverableWithoutUtilityLines : Bool)
    (operationalSince permitFilings : Option Day) : Bool :=
  10000 < ratedKw && deliverableWithoutUtilityLines
    && !operationalSince.any (· ≤ date 1999 12 31) && !permitFilings.any (· ≤ date 1999 12 31)

#guard newOnSiteGeneration 10001 true none none && !newOnSiteGeneration 10000 true none none
#guard !newOnSiteGeneration 50000 true none (some (date 1999 12 31))

/-! ## § 39.262(l)–(o): mergers and sales -/

structure Transaction where
  /-- (1): "merged or consolidated with another electric utility or transmission
  and distribution utility" -/
  mergedWithUtility : Bool := false
  /-- (2): stock transferred or sold, and all the stock. -/
  sharesTransferred : Nat := 0
  sharesTotal : Nat
  /-- (3): "a controlling interest or operational control" will be transferred. -/
  controlTransferred : Bool := false
  deriving Repr

/-- (l)(1)–(3). -/
def s262lCovers (t : Transaction) : Bool :=
  t.mergedWithUtility || (0 < t.sharesTotal && t.sharesTotal ≤ 2 * t.sharesTransferred)
    || t.controlTransferred

#guard s262lCovers { sharesTransferred := 50, sharesTotal := 100 }
#guard !s262lCovers { sharesTransferred := 49, sharesTotal := 100 }
#guard s262lCovers { sharesTotal := 100, controlTransferred := true }

/-- What (n) asks about an older transaction. -/
structure Pending2007 where
  definitiveAgreement : Option Day := none
  /-- The day a utility, or a person seeking to acquire or merge with one, filed
  for review under § 14.101. -/
  filedUnder14101 : Option Day := none
  /-- "the resulting proceeding was not withdrawn" -/
  withdrawn : Bool := false
  deriving Repr

/-- (n): "Subsections (l) and (m) do not apply" if the agreement was "executed
before April 1, 2007", a § 14.101 filing was made "before May 1, 2007", and the
proceeding was not withdrawn. -/
def s262nExempt (p : Pending2007) : Bool :=
  p.definitiveAgreement.any (· < date 2007 4 1) && p.filedUnder14101.any (· < date 2007 5 1)
    && !p.withdrawn

#guard s262nExempt { definitiveAgreement := some (date 2007 3 31),
                     filedUnder14101 := some (date 2007 4 30) }
#guard !s262nExempt { definitiveAgreement := some (date 2007 4 1),
                      filedUnder14101 := some (date 2007 4 30) }
#guard !s262nExempt { definitiveAgreement := some (date 2007 3 31),
                      filedUnder14101 := some (date 2007 5 1) }
#guard !s262nExempt { definitiveAgreement := some (date 2007 3 31),
                      filedUnder14101 := some (date 2007 4 30), withdrawn := true }

/-- (m): why the commission "may extend the deadline". -/
inductive ExtensionReason where
  | evaluateAdditionalInformation | otherJurisdictions | administrativeEfficiency
  | otherGoodCause
  deriving DecidableEq, Repr

structure Extension where
  ordered : Day
  days : Nat
  reason : ExtensionReason
  deriving Repr

/-- (m): the "180th day after the date the commission receives the relevant
report". -/
def s262mFirstDeadline (holiday : Holidays) (received : Day) : Day :=
  lastDay holiday (received.plus 180)

/-- The days an extension adds: "not more than 60 days", ordered while the
deadline has not expired. The power dates from May 27, 2017. **A choice:** it
reaches a report already pending that day; see
`CaseLaw.extensionForPendingReports`. -/
def s262mExtraDays (holiday : Holidays) (received : Day) : Option Extension → Nat
  | none => 0
  | some e =>
      if date 2017 5 27 ≤ e.ordered && e.ordered ≤ s262mFirstDeadline holiday received then
        min e.days 60
      else 0

/-- The deadline "provided by or extended under this subsection". **A choice:**
what is extended is the deadline as it stands, already carried past a weekend or
holiday, so the added days are counted from there, and § 311.014(b) is applied
to the new end; see `CaseLaw.extensionFromMovedDeadline`. -/
def s262mDeadline (holiday : Holidays) (received : Day) (e : Option Extension) : Day :=
  lastDay holiday
    ((s262mFirstDeadline holiday received).plus (s262mExtraDays holiday received e))

inductive Outcome where
  | approved | notApproved | consideredApproved | pending
  deriving DecidableEq, Repr

/-- (m), on `asOf`. `determination` is the day of the commission's determination
and whether it found the transaction "in the public interest". "If the commission
has not made a determination before the expiration of the deadline", "the
transaction is considered approved". -/
def s262m (holiday : Holidays) (received : Day) (e : Option Extension)
    (determination : Option (Day × Bool)) (asOf : Day) : Outcome :=
  let late : Outcome :=
    if s262mDeadline holiday received e < asOf then .consideredApproved else .pending
  match determination with
  | some (day, publicInterest) =>
      if day ≤ s262mDeadline holiday received e && day ≤ asOf then
        (if publicInterest then .approved else .notApproved)
      else late
  | none => late

-- Received Monday January 6, 2020: the 180th day is Saturday July 4, so Monday the 6th.
#guard s262mDeadline noHolidays (date 2020 1 6) none == date 2020 7 6
#guard s262mDeadline noHolidays (date 2020 1 6)
  (some ⟨date 2020 7 6, 60, .otherGoodCause⟩) == date 2020 9 4
#guard s262mDeadline noHolidays (date 2020 1 6)
  (some ⟨date 2020 7 7, 60, .otherGoodCause⟩) == date 2020 7 6
#guard s262m noHolidays (date 2020 1 6) none (some (date 2020 7 6, false)) (date 2020 8 1)
  == .notApproved
#guard s262m noHolidays (date 2020 1 6) none (some (date 2020 7 7, false)) (date 2020 8 1)
  == .consideredApproved
#guard s262m noHolidays (date 2020 1 6) none none (date 2020 7 6) == .pending
#guard s262m noHolidays (date 2020 1 6) none none (date 2020 7 7) == .consideredApproved

/-- (l): the utility "must report to and obtain approval of the commission before
closing" a covered transaction. The approval is the commission's determination
that it is in the public interest, or the one (m) supplies when no determination
is made by the deadline: "the transaction is considered approved" (`s262m`, with
the report's receipt day `reported`). (l) took effect June 15, 2007. In whole
days, **a choice:** a report or approval on the closing day counts as before the
closing; see `CaseLaw.sameDayApproval`. -/
def s262lMayClose (holiday : Holidays) (t : Transaction) (p : Pending2007) (closing : Day)
    (reported : Option Day) (e : Option Extension) (determination : Option (Day × Bool)) :
    Bool :=
  closing < date 2007 6 15 || !s262lCovers t || s262nExempt p
    || reported.any fun received =>
      received ≤ closing &&
        (s262m holiday received e determination closing == .approved
          || s262m holiday received e determination closing == .consideredApproved)

/-- A transfer of control. -/
def controlSale : Transaction := { sharesTotal := 100, controlTransferred := true }

#guard !s262lMayClose noHolidays controlSale {} (date 2019 6 1) (some (date 2019 1 1)) none none
#guard s262lMayClose noHolidays controlSale {} (date 2020 1 1) (some (date 2019 1 1)) none
  (some (date 2019 6 1, true))
#guard !s262lMayClose noHolidays controlSale {} (date 2020 1 1) (some (date 2019 1 1)) none
  (some (date 2019 6 1, false))
-- No determination: approved by lapse of time from the day after the deadline.
#guard !s262lMayClose noHolidays controlSale {} (date 2020 7 6) (some (date 2020 1 6)) none none
#guard s262lMayClose noHolidays controlSale {} (date 2020 7 7) (some (date 2020 1 6)) none none
#guard s262lMayClose noHolidays controlSale {} (date 2020 8 1) (some (date 2020 1 6)) none none
#guard !s262lMayClose noHolidays controlSale {} (date 2020 8 1) none none none
#guard s262lMayClose noHolidays controlSale {} (date 2007 6 14) none none none
#guard s262lMayClose noHolidays { sharesTotal := 100 } {} (date 2020 1 1) none none none

/-- (m): in deciding, "the commission shall consider" effects on "reliability of
service, availability of service, or cost of service". All three are to be
considered; none decides the matter by itself. -/
def s262mConsiders (reliability availability cost : Bool) : Bool :=
  reliability && availability && cost

#guard s262mConsiders true true true && !s262mConsiders true true false

/-- A stipulation, representation or commitment filed with the commission. -/
structure Commitment where
  /-- Filed by the utility "or a person seeking to acquire or merge with" it. -/
  byUtilityOrAcquirer : Bool := true
  /-- Filed "in advance of or as part of a filing under Subsection (l) or under
  Section 14.101". -/
  withTransactionFiling : Bool := true
  /-- "consistent with the standards provided by this section and Section
  14.101" -/
  consistentWithStandards : Bool := true
  /-- It affects the regulated utility, not only an affiliate. -/
  affectsRegulatedUtility : Bool := true
  deriving DecidableEq, Repr

/-- (o): "the commission may enforce" the commitment "to the extent that" it is
consistent with the standards. A commitment that touches only an unregulated
affiliate is outside them, as the commission reads the text. *Nucor* upheld that
reading as reasonable only under deference to the commission, so the question
stays open (`CaseLaw.affiliateOnlyCommitments`). -/
def s262o (x : Commitment) : Bool :=
  x.byUtilityOrAcquirer && x.withTransactionFiling && x.consistentWithStandards
    && x.affectsRegulatedUtility

/-- (o), last sentence: "The commission may reasonably interpret and enforce
conditions adopted under this section." -/
def s262oConditions (adoptedUnderSection reasonable : Bool) : Bool :=
  adoptedUnderSection && reasonable

#guard s262oConditions true true && !s262oConditions true false

#guard s262o {} && !s262o { consistentWithStandards := false }
#guard !s262o { affectsRegulatedUtility := false } && !s262o { withTransactionFiling := false }

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.UT, "39.001"), (.UT, "39.262"), (.UT, "39.002"), (.UT, "39.052"), (.UT, "39.152"),
   (.UT, "39.153"), (.UT, "39.156"), (.UT, "39.201"), (.UT, "39.202"), (.UT, "39.251"),
   (.UT, "39.252"), (.UT, "39.253"), (.UT, "39.254"), (.UT, "39.255"), (.UT, "39.256"),
   (.UT, "39.257"), (.UT, "39.258"), (.UT, "39.259"), (.UT, "39.261"), (.UT, "39.263"),
   (.UT, "39.301"), (.UT, "39.302"), (.UT, "39.303"), (.UT, "31.002"), (.UT, "14.101"),
   (.UT, "1.002"), (.GV, "22.220"), (.GV, "311.014")]

#guard citesExist cites

/-- **§ 39.001(a) excepts exactly three things.** -/
theorem a_exceptions (s : ElectricService) :
    s001a s = false ↔ s = .transmission ∨ s = .distribution ∨ s = .strandedCostRecovery := by
  cases s <;> simp [s001a] <;> decide

/-- **No authorization excuses discrimination** by a bound authority. -/
theorem no_authorized_discrimination (r : Regulator) (m : Measure) (hr : r.bound = true)
    (hm : m.discriminates = true) : s001c r m = false := by
  simp [s001c, hr, hm]

/-- **The commission is always bound** by (c) and (d). -/
theorem commission_bound (b : Bool) : Regulator.bound ⟨.commission, b⟩ = true := by
  cases b <;> decide

/-- **A challenger can be too late only after the 15th day**: any notice filed
and served within it is timely. -/
theorem within_fifteen_timely (holiday : Holidays) (published : Day) (n : NoticeOfAppeal)
    (hf : n.filed ≤ published.plus 15) (hs : n.servedOnCommission ≤ published.plus 15) :
    s001fNoticeTimely holiday published n = true := by
  have h : published.plus 15 ≤ s001fNoticeDue holiday published := LawCore.Day.le_rollPast _ _ _
  have h1 : n.filed ≤ s001fNoticeDue holiday published := Nat.le_trans hf h
  have h2 : n.servedOnCommission ≤ s001fNoticeDue holiday published := Nat.le_trans hs h
  simp [s001fNoticeTimely, h1, h2]

/-- **A transaction (m) considers approved may close**: reported, with the
deadline passed and no determination. -/
theorem deemed_approval_closes (holiday : Holidays) (t : Transaction) (p : Pending2007)
    (closing received : Day) (e : Option Extension) (hr : received ≤ closing)
    (hd : s262mDeadline holiday received e < closing) :
    s262lMayClose holiday t p closing (some received) e none = true := by
  have h : s262m holiday received e none closing = .consideredApproved := by
    simp [s262m, hd]
  simp [s262lMayClose, h, hr]

/-- **No stranded cost, no recovery**: any amount recovered is an overrecovery. -/
theorem any_recovery_over_zero (r : Recovered)
    (h : 0 < r.electricUtility + r.affiliatedRetailProvider + r.affiliatedTdu) :
    s262a r 0 = true := by
  simpa [s262a] using h

/-- **A market value at or above book, with the other items, leaves nothing
stranded.** -/
theorem nothing_stranded (b : BookSide) (market : Cents)
    (h : bookValue b + b.aboveMarketPurchasedPower + deferredDebitCounted b ≤ market) :
    strandedCost b market = 0 := Nat.sub_eq_zero_of_le h

/-- **(c) loses nothing**: what is securitized out of the difference and what
goes to rates make up the difference. -/
theorem difference_accounted (diff : Int) (ofDifference : Cents) :
    s262cToRates diff ofDifference + s262cSecuritized diff.toNat ofDifference = diff := by
  simp only [s262cToRates]; omega

/-- **The (e) credit never exceeds $150 a counted customer**, nor the price
difference. -/
theorem credit_capped (holiday : Holidays) (choice : Day) (f : PriceToBeatFacts) :
    s262e holiday choice f ≤ s262eCap f ∧ s262e holiday choice f ≤ s262eDifference f := by
  unfold s262e; split
  · exact ⟨Nat.zero_le _, Nat.zero_le _⟩
  · exact ⟨Nat.min_le_right _ _, Nat.min_le_left _ _⟩

/-- **No credit when the market price is not below the price to beat**, less the
delivery charge. -/
theorem no_credit_without_difference (holiday : Holidays) (choice : Day) (f : PriceToBeatFacts)
    (h : f.priceToBeat - f.deliveryCharge ≤ f.marketPrice) : s262e holiday choice f = 0 := by
  have hd : s262eDifference f = 0 := by simp [s262eDifference, Nat.sub_eq_zero_of_le h]
  exact Nat.le_zero.mp (Nat.le_trans (credit_capped holiday choice f).2 (Nat.le_of_eq hd))

/-- **Where § 39.262(g) and § 39.201(l) part**: with an excess, doing nothing is
open under "may" and not under "shall". See `CaseLaw.mayOrShall`. -/
theorem may_and_shall_differ (excess u r : Cents) (h : 0 < excess) :
    s201lReduction excess u r {} = true ∧ s262gReduction excess u r {} = false := by
  refine ⟨by simp [s201lReduction, Reduction.within, Reduction.total], ?_⟩
  have h' : ¬ (0 : Nat) = excess := Nat.ne_of_lt h
  simp [s262gReduction, Reduction.total, h']

/-- **Rates alone can always carry the (g) reduction.** -/
theorem rates_suffice (excess u r : Cents) :
    s262gReduction excess u r { rates := excess } = true := by
  simp [s262gReduction, Reduction.within, Reduction.total]

/-- **The control premium adds at most 10 percent of the retained block.** -/
theorem premium_capped (market : Cents) (sold outstanding : Nat) (route : PanelRoute) :
    market ≤ s262h3Equity market sold outstanding route ∧
      s262h3Equity market sold outstanding route ≤
        market + market * (outstanding - sold) / (10 * outstanding) := by
  have keep : market ≤ market ∧
      market ≤ market + market * (outstanding - sold) / (10 * outstanding) :=
    ⟨Nat.le_refl _, Nat.le_add_right _ _⟩
  cases route with
  | accepted => exact keep
  | panel representative premium =>
    cases premium with
    | none => exact keep
    | some p =>
      exact ⟨Nat.le_add_right _ _, Nat.add_le_add_left (Nat.min_le_right _ _) _⟩

/-- **(h)(2) and (h)(3) do not overlap and leave no gap from 19 percent up.** -/
theorem stock_portions (sold total : Nat) (h : 0 < total) :
    (portion sold total = .full ↔ 51 * total ≤ 100 * sold) ∧
    (portion sold total = .partialStock ↔ 19 * total ≤ 100 * sold ∧ 100 * sold < 51 * total) ∧
    (portion sold total = .none ↔ 100 * sold < 19 * total) := by
  have h0 : (total == 0) = false := by simp; omega
  by_cases h51 : 51 * total ≤ 100 * sold
  · have e : portion sold total = .full := by simp [portion, h0, h51]
    simp [e]; omega
  · by_cases h19 : 19 * total ≤ 100 * sold
    · have e : portion sold total = .partialStock := by simp [portion, h0, h51, h19]
      simp [e]; omega
    · have e : portion sold total = .none := by simp [portion, h0, h51, h19]
      simp [e]; omega

/-- **Every asset has a method.** -/
theorem some_method (x : Asset) (combinedAll : Bool) : ∃ m, methodAllowed x combinedAll m = true := by
  unfold methodAllowed
  split
  · exact ⟨.ecom, by decide⟩
  · exact ⟨.saleOfAssets, by decide⟩

/-- **A facility (k) covers is never "new on-site generation"** that § 39.252(b)
charges: it is either no larger than 10 megawatts or was permitted for by the end
of 1999. -/
theorem k_not_new_generation (served : Day) (filings operational : Option Day) (kw : Nat)
    (lines : Bool) (h : s262kCovers true (.qualifying served filings) = true) :
    newOnSiteGeneration kw lines operational filings = false := by
  simp only [s262kCovers, Bool.true_and, Bool.and_eq_true] at h
  simp [newOnSiteGeneration, h.2]

/-- The same for the on-site route. -/
theorem k_small_not_new (kw : Nat) (lines : Bool) (operational filings : Option Day)
    (h : s262kCovers true (.onSite kw) = true) :
    newOnSiteGeneration kw lines operational filings = false := by
  have h' : ¬ 10000 < kw := by
    simp [s262kCovers] at h; omega
  simp [newOnSiteGeneration, h']

/-- **A determination after the deadline changes nothing.** -/
theorem late_determination_ignored (holiday : Holidays) (received day asOf : Day)
    (e : Option Extension) (finding : Bool) (h : ¬ day ≤ s262mDeadline holiday received e) :
    s262m holiday received e (some (day, finding)) asOf = s262m holiday received e none asOf := by
  simp [s262m, h]

/-- **An extension never adds more than 60 days.** -/
theorem extension_at_most_sixty (holiday : Holidays) (received : Day) (e : Option Extension) :
    s262mExtraDays holiday received e ≤ 60 := by
  unfold s262mExtraDays; split
  · omega
  · split <;> omega

/-- **The two readings of (b) differ** in the year of a mid-year certification. -/
theorem certification_year_differs :
    s262b (some (date 2003 6 1)) 2003 ≠ s262bWholeYear (some (date 2003 6 1)) 2003 := by decide

namespace CaseLaw

def modifyNoticeDeadline : OpenQuestion where
  sections := [(.UT, "39.001")]
  question := "§ 39.001(f) lets the court of appeals modify \"the filing deadlines prescribed \
    by this subsection\" for good cause. Does that reach the 15-day deadline for the notice of \
    appeal?"
  assumed := "No: only the record and brief deadlines."

theorem modifyNoticeDeadline_settled : Settled modifyNoticeDeadline := sorry

def strandedCostNetting : OpenQuestion where
  sections := [(.UT, "39.251"), (.UT, "39.262")]
  question := "Does a market value above net book value offset above market purchased power \
    costs and the deferred debit, or is only the excess of book over market of the assets \
    taken as positive before they are added?"
  assumed := "It offsets them."

theorem strandedCostNetting_settled : Settled strandedCostNetting := sorry

def certificationYearReport : OpenQuestion where
  sections := [(.UT, "39.262"), (.UT, "39.257")]
  question := "§ 39.262(b) continues annual reports until the power region \"qualifies as \
    certified\". Is a report due for the calendar year in which it is certified?"
  assumed := "Yes, if any part of the year came before certification."

theorem certificationYearReport_settled : Settled certificationYearReport := sorry

def auctionDifferenceDirection : OpenQuestion where
  sections := [(.UT, "39.262")]
  question := "§ 39.262(d)(2) names \"any difference\" between the capacity auction price and \
    the ECOM projection. Which way is it credited and billed?"
  assumed := "A price above the projection is credited, one below it billed."

theorem auctionDifferenceDirection_settled : Settled auctionDifferenceDirection := sorry

/-- `s262eExempt`. -/
def twoYearHolidayExtension : OpenQuestion where
  sections := [(.UT, "39.262"), (.GV, "311.014"), (.UT, "1.002")]
  question := "The two years of § 39.262(e) from January 1, 2002 end on a legal holiday. Does \
    Gov't Code § 311.014(b) carry them to the next day that is not a Saturday, Sunday or \
    legal holiday?"
  assumed := "Yes (`s262eExempt`)."

theorem twoYearHolidayExtension_settled : Settled twoYearHolidayExtension := sorry

def twoYearBoundary : OpenQuestion where
  sections := [(.UT, "39.262"), (.UT, "39.202")]
  question := "Is a § 39.202(e) requirement met on the second anniversary of customer choice \
    met \"before the expiration of two years\"?"
  assumed := "Yes."

theorem twoYearBoundary_settled : Settled twoYearBoundary := sorry

def capPerClass : OpenQuestion where
  sections := [(.UT, "39.262")]
  question := "Is the § 39.262(e) ceiling figured separately for residential and small \
    commercial customers, or once for both?"
  assumed := "Separately for each class."

theorem capPerClass_settled : Settled capPerClass := sorry

def noBaselineOrder : OpenQuestion where
  sections := [(.UT, "39.262")]
  question := "When no rate order effective on or before September 1, 1999 approved any \
    regulatory assets, is the whole amount in the charge reviewed under § 39.262(f)?"
  assumed := "Yes."

theorem noBaselineOrder_settled : Settled noBaselineOrder := sorry

def increaseOnlyIfNecessary : OpenQuestion where
  sections := [(.UT, "39.262")]
  question := "Under § 39.262(g), may the commission increase the charge when extending the \
    collection period would be enough?"
  assumed := "No."

theorem increaseOnlyIfNecessary_settled : Settled increaseOnlyIfNecessary := sorry

def mayOrShall : OpenQuestion where
  sections := [(.UT, "39.262"), (.UT, "39.201")]
  question := "§ 39.201(l) says the commission \"may\" reduce a competition transition charge \
    larger than needed; § 39.262(g) says it \"shall correspondingly reduce\" when delivery \
    rates are larger than needed. Must it reduce when both describe the case?"
  assumed := "Yes: `s262gReduction` is not met by doing nothing."

theorem mayOrShall_settled : Settled mayOrShall := sorry

def oneYearMeasuredWhen : OpenQuestion where
  sections := [(.UT, "39.262")]
  question := "By what day must a transferee's common stock have been \"traded for not less \
    than one year\" under § 39.262(h)(2) or (3)?"
  assumed := "By the day of the filing under (c)."

theorem oneYearMeasuredWhen_settled : Settled oneYearMeasuredWhen := sorry

/-- `s262h3Equity`. -/
def controlPremiumBase : OpenQuestion where
  sections := [(.UT, "39.262")]
  question := "Of what is the 10 percent limit on a control premium under § 39.262(h)(3) \
    figured?"
  assumed := "Of the value of the retained block of shares (`s262h3Equity`)."

def controlPremiumBase_ruling : Ruling controlPremiumBase where
  citation := "Reliant Energy, Inc. v. Public Utility Commission, 101 S.W.3d 129, 144-45 \
    (Tex. App.—Austin 2003), rev'd in part sub nom. CenterPoint Energy, Inc. v. Public \
    Utility Commission, 143 S.W.3d 81 (Tex. 2004)"
  opinion := 1634695
  court := .appeals
  words := "Because a control premium represents value added to a retained block of shares, a \
    “control premium of ten percent” would naturally increase the value of the retained block \
    of shares by ten percent. Similarly the phrase “by a control premium no greater than 10 \
    percent” is limited to increasing the value of the retained block of shares by no more \
    than ten percent."
  holding := "The cap is 10 percent of the value of the retained block of shares, not of all \
    the corporation's assets; the commission rule that applied it to the assets was invalid."
  changed := true
  currency := "The Supreme Court's reversal concerned carrying costs on stranded costs (rule \
    25.263(l)(3)), not the control premium. § 39.262(h)(3) has not been amended since."

def considerationDirection : OpenQuestion where
  sections := [(.UT, "39.262")]
  question := "How does other consideration received or given in an exchange enter the \
    stranded costs of § 39.262(h)(4)?"
  assumed := "Received lowers them; given raises them."

theorem considerationDirection_settled : Settled considerationDirection := sorry

def soldNuclearAsset : OpenQuestion where
  sections := [(.UT, "39.262")]
  question := "Must a nuclear asset already sold or exchanged still be quantified by the ECOM \
    method when the utility has not combined its remaining assets into transferee corporations?"
  assumed := "No: it is not a remaining asset, and (h)(1) or (4) values it."

theorem soldNuclearAsset_settled : Settled soldNuclearAsset := sorry

def septemberDateReachesOnSite : OpenQuestion where
  sections := [(.UT, "39.262")]
  question := "Does \"before September 1, 2001\" in § 39.262(k) also limit load served by an \
    on-site facility of 10 megawatts or less?"
  assumed := "No."

theorem septemberDateReachesOnSite_settled : Settled septemberDateReachesOnSite := sorry

def sameDayApproval : OpenQuestion where
  sections := [(.UT, "39.262")]
  question := "Is approval given on the day a transaction closes obtained \"before closing\"?"
  assumed := "Yes, counting in whole days."

theorem sameDayApproval_settled : Settled sameDayApproval := sorry

/-- `s262mDeadline`. -/
def extensionFromMovedDeadline : OpenQuestion where
  sections := [(.UT, "39.262"), (.GV, "311.014")]
  question := "When the 180th day is a Saturday, Sunday or legal holiday, are the days of a \
    § 39.262(m) extension counted from that day or from the later day to which the deadline \
    had moved?"
  assumed := "From the day to which it had moved (`s262mDeadline`)."

theorem extensionFromMovedDeadline_settled : Settled extensionFromMovedDeadline := sorry

def extensionForPendingReports : OpenQuestion where
  sections := [(.UT, "39.262")]
  question := "May the commission extend the § 39.262(m) deadline for a report received \
    before May 27, 2017, whose 180 days had not run?"
  assumed := "Yes, by an order made on or after that day and before the deadline expired."

theorem extensionForPendingReports_settled : Settled extensionForPendingReports := sorry

/-- *Nucor* upheld the commission's reading, but only under deference to the
commission, and called the contrary reading reasonable too. Gov't Code
§ 2001.042 (2025) says a court is not required to defer. -/
def affiliateOnlyCommitments : OpenQuestion where
  sections := [(.UT, "39.262"), (.UT, "14.101")]
  question := "May the commission enforce under § 39.262(o) a commitment that concerns only an \
    unregulated affiliate and does not affect the transmission and distribution utility?"
  assumed := "No (`s262o`). Nucor Steel-Texas v. Public Utility Commission, 363 S.W.3d 871 \
    (Tex. App.—Austin 2012, no pet.), upheld the commission's reading to that effect as \
    reasonable and entitled to deference. Gov't Code § 2001.042, effective September 1, 2025, \
    says a court is not required to give that deference."

theorem affiliateOnlyCommitments_settled : Settled affiliateOnlyCommitments := sorry

end CaseLaw

end TxLaw.Rules.UT.RestructuringAndStrandedCosts
