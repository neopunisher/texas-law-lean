import TxLaw.Rules.Core

/-!
# Property Code §§ 92.055–92.0563: repair and deduct, and judicial remedies

What a residential tenant may do when the landlord does not repair a condition
that materially affects health or safety. Written from the official text as
downloaded (current through 2025; § 92.0561 as amended effective
September 1, 2025). Each section has its own namespace: `S056.b4` is
§ 92.056(b)(4), `S0561.e2` is § 92.0561(e)(2), `S0563.a3` is § 92.0563(a)(3).
Money is in cents (`500_00` is $500); days are whole days numbered in order.
Periods are counted as Government Code § 311.014(a) says, the first day excluded
and the last included: a period of seven days after day 0 runs through day 7, so
the landlord has had it, and has failed to act within it, only from day 8.

Modelled: liability (§ 92.056(a)–(d), the seven-day presumption as a rebuttable
default, the insurance delay of § 92.054(a)); remedies kept on termination
(§ 92.056(e)–(f)); § 92.0561(b)–(d), (e)(1)–(4), (f), (i), (k); the penalties
of § 92.0563(a)(3), (b) and § 92.0562(f); § 92.0563(d)–(f); what a notice closing
the rental unit leaves of these remedies (§ 92.055(c)).

Stated rather than settled quietly:
* § 92.0561(e)(2) refers the potable-water case to "Paragraph (A)", but water is
  Paragraph (B). Read as written, (e)(2) never permits anything (e)(1) does not
  already permit (`e2_literal_adds_nothing`), and a total water cutoff under
  (d)(3)(B) fits no subdivision of (e) at all (`water_cutoff_falls_through`).
  See `e2` for why reading it as (B) is a choice the construction rules support
  but do not compel.
* § 92.056(b)(4) does not say whether a subsequent notice is "applicable" when the
  first notice was tracked and a subsequent one was sent anyway
  (`b4_applicable_two_readings`).
* "Not covered by Paragraph (A), (B), or (C)" in § 92.0561(e)(4) can mean "that
  paragraph's event has not occurred" or "not the kind of condition that
  paragraph addresses" (`covered_two_readings`).
* § 92.0561(f) read strictly (every sentence a restriction) and read as letting a
  (g) agreement excuse the "independent" requirement give different answers for
  a repair by the tenant (`f_readings_differ`); the strict reading still gives
  the (g) exception work to do (`g_exception_matters`).
* "Immediately" in § 92.0561(e)(1) does not dispense with the reasonable time
  that § 92.056(b)(4) requires before the landlord is liable at all
  (`immediately_still_waits_for_liability`). The presumption is rebuttable, so
  this is a point of reading, not a defect.
* § 92.055(c)(2) keeps only certain remedies for a tenant whose unit is closed
  before a reasonable time to repair has run. It is read as limiting remedies,
  not as granting them before § 92.056(b) is met (`S055.available`).

Not modelled: what "materially affects" health or safety means, and what is a
"diligent effort"; the rest of § 92.054 (casualty termination and rent
reduction); the affidavit for delay of § 92.0562 except its penalty, and its
rules for a new landlord; § 92.0561(g) beyond the `agreedUnderG` flag; (h) and
(j); § 92.056(f)(1)–(2) and (g); (k) beyond counting a trip charge as a repair
cost; how a § 92.0563(a)(2) rent reduction is computed, or an "order of repair"
counted by § 92.0563(e) is valued; the burden of proof under § 92.0563(b); what a
§ 92.055(a) closing notice must say, and § 92.055(b), (d) and (e); the weekend and
holiday extension of Government Code § 311.014(b), except for the hearing window
of § 92.0563(d) (`S0563.dOn`), so not for the reasonable time of § 92.056 or the
waits of § 92.0561(e). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PR.RepairAndDeductRemedies

/-! ## 1. Types -/

/-- What § 92.056(a)–(d) asks about the condition and the tenant's notices.
Days are absolute day numbers. -/
structure Liability where
  /-- Notice given to the person to whom, or the place where, rent is normally paid. (b)(1) -/
  noticeToRentPlace : Bool := false
  /-- "the condition materially affects the physical health or safety of an ordinary tenant". (b)(2) -/
  materiallyAffects : Bool := false
  /-- Day the (b)(1) notice was given. (b)(3) -/
  firstGiven : Nat := 0
  /-- Day the landlord received the (b)(1) notice, as (c) defines receipt. (b)(4) -/
  firstReceived : Nat := 0
  /-- The (b)(1) notice was sent by certified, registered or tracked mail. (b)(3) -/
  firstTracked : Bool := false
  /-- A subsequent written notice was given. (b)(3) -/
  subsequentWritten : Bool := false
  /-- Day the subsequent notice was given. (b)(3) -/
  subsequentGiven : Nat := 0
  /-- Day the landlord received the subsequent notice. (b)(4), (c) -/
  subsequentReceived : Nat := 0
  /-- The day on which liability is asked about. (b)(4) -/
  today : Nat := 0
  /-- A reasonable time to repair, in days. (d): presumed seven; the facts may rebut it. -/
  reasonableDays : Nat := 7
  /-- The landlord has made a diligent effort to repair. (b)(5) -/
  diligentEffort : Bool := false
  /-- The tenant was delinquent in rent when a notice was given. (b)(6) -/
  delinquent : Bool := false
  /-- Caused by the tenant, an occupant, family member, guest or invitee. (a), § 92.052(b) -/
  causedByTenantSide : Bool := false
  /-- Caused by normal wear and tear. (a), § 92.052(b) -/
  normalWearAndTear : Bool := false
  /-- The condition results from an insured casualty loss. (a), § 92.054(a) -/
  insuredCasualty : Bool := false
  /-- Day the landlord received the insurance proceeds. § 92.054(a) -/
  proceedsReceived : Nat := 0
  /-- Day the landlord gave the tenant the notice closing the rental unit, if a
  notice as § 92.055(a) describes was given. § 92.055(c) -/
  closingGiven : Option Nat := none
  deriving DecidableEq, Repr

/-- What § 92.0561(d)–(e) asks about the condition. -/
structure Condition where
  /-- The landlord has a duty to repair under § 92.052. (d)(1) -/
  landlordDuty : Bool := false
  /-- That duty was waived in a written lease under § 92.006(e) or (f). (d)(1) -/
  waived : Bool := false
  /-- The notices required by § 92.056(b)(1) and, if required, (b)(3) were given. (d)(2) -/
  noticesGiven : Bool := false
  /-- At least one of them states that the tenant intends to repair. (d)(2) -/
  intentStated : Bool := false
  /-- The notice reasonably describes the intended repair. (d)(2) -/
  description : Bool := false
  /-- Unremedied sewage backup or overflow, or flooding from broken pipes or
  natural drainage, inside the dwelling. (d)(3)(A) -/
  sewageOrFlooding : Bool := false
  /-- The landlord agreed in the lease to furnish potable water. (d)(3)(B) -/
  furnishesWater : Bool := false
  /-- Water service to the dwelling "has totally ceased". (d)(3)(B), (e)(2) -/
  waterCeased : Bool := false
  /-- The landlord agreed in the lease to furnish heating or cooling equipment. (d)(3)(C) -/
  furnishesHeatCool : Bool := false
  /-- The equipment produces inadequate heat or cooled air. (d)(3)(C), (e)(3) -/
  inadequateHeatCool : Bool := false
  /-- An official has notified the landlord in writing that the lack of heat
  or cooling materially affects health or safety. (d)(3)(C) -/
  officialNoticeHeatCool : Bool := false
  /-- An official has notified the landlord in writing that the condition
  materially affects health or safety. (d)(3)(D) -/
  officialNotice : Bool := false
  /-- Days since delivery of the tenant's notice of intent to repair. (e)(2)–(4) -/
  daysSinceIntent : Nat := 0
  /-- The landlord has repaired or remedied the condition. (e)(2)–(4) -/
  landlordRepaired : Bool := false
  deriving DecidableEq, Repr

/-- Who makes the repair. § 92.0561(f) -/
structure Repairer where
  /-- An "independent company, contractor, or repairman". (f), first sentence -/
  independent : Bool := true
  /-- Licensed where the municipality requires it, or no licence required. (f), second sentence -/
  licensedIfRequired : Bool := true
  /-- The tenant, immediate family, employer or employees, or a company the
  tenant owns part of. (f), third sentence -/
  tenantSide : Bool := false
  /-- The landlord and tenant agreed otherwise under (g). (f), third sentence -/
  agreedUnderG : Bool := false
  /-- The repair is to the foundation or load-bearing structure of a building
  with two or more units. (f), fourth sentence -/
  structuralMultiUnit : Bool := false
  deriving DecidableEq, Repr

/-- The rent figures § 92.0561(b)–(c) asks about. -/
structure Rent where
  /-- "one month's rent under the lease", in cents. (b) -/
  rent : Cents
  /-- Rent subsidized in whole or part by a governmental agency. (b) -/
  subsidized : Bool := false
  /-- Fair market rent as determined by the agency, or a reasonable amount. (b) -/
  fairMarketRent : Cents := 0
  deriving DecidableEq, Repr

/-- The remedies of § 92.056(e) and § 92.0563(a). -/
inductive Remedy where
  | terminate | repairAndDeduct
  | orderRepair | rentReduction | civilPenalty | actualDamages | costsAndFees
  deriving DecidableEq, Repr

/-- A justice court judgment under § 92.0563, by component, in cents. -/
structure Judgment where
  /-- Value of an order of repair, (a)(1); the text does not say how to value it. -/
  repairOrder : Cents := 0
  /-- (a)(2) -/
  rentReduction : Cents := 0
  /-- (a)(3) -/
  civilPenalty : Cents := 0
  /-- (a)(4) -/
  actualDamages : Cents := 0
  /-- (a)(5) -/
  attorneysFees : Cents := 0
  /-- (a)(5); excluded from the (e) ceiling -/
  courtCosts : Cents := 0
  /-- Excluded from the (e) ceiling -/
  interest : Cents := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

namespace S055

/-- (c)(1): the closing notice was given "before the tenant gives a repair notice
to the landlord", so "the remedies of this subchapter do not apply". Also true
when there is no (b)(1) notice, the only repair notice the facts record; without
one § 92.056(b)(1) gives no liability either.

**A choice:** a closing notice given the same day as the repair notice is not
"before" it, so it falls under (c)(2)–(3), which keep some remedies. The facts
are in whole days, which cannot order the two, and the text does not say how a
same-day pair is treated; see `CaseLaw.sameDayClosingNotice`. -/
def c1 (l : Liability) : Bool :=
  match l.closingGiven with
  | some day => !l.noticeToRentPlace || day < l.firstGiven
  | none => false

/-- (c)(2)–(3): the closing notice was given after the repair notice. Before or
after a reasonable time to repair, the two paragraphs name the same remedies. -/
def c23 (l : Liability) : Bool := l.closingGiven.isSome && !c1 l

/-- (c): the remedies of § 92.056(e) and § 92.0563(a) the closing leaves open.
After a repair notice, "only" § 92.0563(a)(3), (4) and (5) (and (d)'s moving
expenses and refund, not modelled). (f): "this section controls". -/
def c (l : Liability) (r : Remedy) : Bool :=
  !c1 l && (!c23 l || match r with
    | .civilPenalty | .actualDamages | .costsAndFees => true
    | .terminate | .repairAndDeduct | .orderRepair | .rentReduction => false)

end S055

namespace S056

/-- A day, pushed back to the receipt of insurance proceeds for an insured
casualty: § 92.054(a), "the period for repair does not begin until the landlord
receives the insurance proceeds". **A choice:** applied to every period § 92.056
measures. -/
def start (l : Liability) (d : Nat) : Nat :=
  if l.insuredCasualty then max d l.proceedsReceived else d

/-- (a): liability "is subject to Section 92.052(b)": no duty for a condition the
tenant's side caused, "unless the condition was caused by normal wear and tear". -/
def a (l : Liability) : Bool := !l.causedByTenantSide || l.normalWearAndTear

/-- (b)(1): notice "to the person to whom or to the place where the tenant's rent is normally paid" -/
def b1 (l : Liability) : Bool := l.noticeToRentPlace

/-- (b)(2): "materially affects the physical health or safety of an ordinary tenant" -/
def b2 (l : Liability) : Bool := l.materiallyAffects

/-- (b)(3): a subsequent written notice "after a reasonable time ... following
the notice given under Subdivision (1)", or the first notice sent by tracked mail.
"After" the period: its last day is part of it (Government Code § 311.014(a)). -/
def b3 (l : Liability) : Bool :=
  l.firstTracked || (l.subsequentWritten && start l l.firstGiven + l.reasonableDays < l.subsequentGiven)

/-- (b)(4): "a reasonable time to repair ... after the landlord received the
tenant's notice under Subdivision (1) and, if applicable, the tenant's
subsequent notice". The landlord has "had" the time once its last day is over
(Government Code § 311.014(a)). **A choice:** the subsequent notice is
"applicable" when (b)(3) needed it, that is, when the first notice was not
tracked. The other reading is `b4AllNotices`; see `b4_applicable_two_readings`. -/
def b4 (l : Liability) : Bool :=
  start l l.firstReceived + l.reasonableDays < l.today &&
    (l.firstTracked || start l l.subsequentReceived + l.reasonableDays < l.today)

/-- (b)(4), the other reading: a subsequent notice is "applicable" whenever one
was given, so the landlord gets a reasonable time after it even if the first
notice was tracked. -/
def b4AllNotices (l : Liability) : Bool :=
  start l l.firstReceived + l.reasonableDays < l.today &&
    ((l.firstTracked && !l.subsequentWritten) ||
      start l l.subsequentReceived + l.reasonableDays < l.today)

/-- (b)(5): "the landlord has not made a diligent effort to repair" -/
def b5 (l : Liability) : Bool := !l.diligentEffort

/-- (b)(6): "not delinquent in the payment of rent at the time any notice ... was given" -/
def b6 (l : Liability) : Bool := !l.delinquent

/-- (b): "A landlord is liable to a tenant ... if" (b)(1)–(6), subject to (a),
and not where § 92.055(c)(1) takes away the subchapter's remedies. What a later
closing notice leaves is `S055.available`. -/
def liable (l : Liability) : Bool :=
  a l && b1 l && b2 l && b3 l && b4 l && b5 l && b6 l && !S055.c1 l

/-- (e)–(f): the remedies open to a tenant to whom the landlord is liable. A
tenant who terminates is "not entitled to" the repair and deduct remedies or
"the judicial remedies under Subdivisions (1) and (2)" of § 92.0563(a). -/
def available (liable terminated : Bool) : Remedy → Bool
  | .terminate => liable
  | .repairAndDeduct | .orderRepair | .rentReduction => liable && !terminated
  | .civilPenalty | .actualDamages | .costsAndFees => liable

end S056

namespace S055

/-- The remedies open on the facts: those of § 92.056(e)–(f), as far as (c)
leaves them. **A choice:** (c) limits remedies and grants none, so the
§ 92.0563(a)(3)–(5) remedies it keeps still need § 92.056(b), a reasonable time
to repair included, even under (c)(2). -/
def available (l : Liability) (terminated : Bool) (r : Remedy) : Bool :=
  S056.available (S056.liable l) terminated r && c l r

end S055

namespace S0561

/-- (b), second sentence: for a subsidized tenant "the deduction limitation of
one month's rent shall mean the fair market rent for the dwelling and not the
rent that the tenant pays". -/
def monthRent (r : Rent) : Cents := if r.subsidized then r.fairMarketRent else r.rent

/-- (b): the deduction "may not exceed the amount of one month's rent under the
lease or $500, whichever is greater". -/
def b (r : Rent) : Cents := max (monthRent r) 500_00

/-- (c): "the total repairs and deductions in any one month do not exceed one
month's rent or $500, whichever is greater". "One month's rent" here takes
(b)'s subsidy rule, because (b) defines "the deduction limitation of one month's
rent" in general terms and (c)'s monthly cap is such a limitation. -/
def cCap (r : Rent) : Cents := max (monthRent r) 500_00

/-- Sum of a month's repairs and deductions. -/
def total : List Cents → Cents
  | [] => 0
  | d :: ds => d + total ds

/-- (c): the month's total is within the cap. -/
def c (r : Rent) (month : List Cents) : Bool := total month ≤ cCap r

/-- (i): no "authority to contract for labor or materials in excess of what the
tenant may deduct under this section". **A choice:** measured against the (c)
monthly cap less what was already deducted this month, since (b)'s
per-deduction cap is the same figure as `cCap`. -/
def i (r : Rent) (alreadyThisMonth contracted : Cents) : Bool :=
  alreadyThisMonth + contracted ≤ cCap r

/-- (k): if the landlord repairs, or delivers an affidavit for delay, "after the
tenant has contacted a repairman but before the repairman commences work", the
trip charge is deductible "as if it were a repair cost". `repairCost` is the bill
for any repair actually carried out, including any trip charge billed with it;
(k) adds a separate trip charge only when the landlord acted before work began,
and is silent otherwise. -/
def k (repairCost tripCharge : Cents) (landlordActedBeforeWork : Bool) : Cents :=
  repairCost + (if landlordActedBeforeWork then tripCharge else 0)

/-- (d)(1): a duty under § 92.052 "and the duty has not been waived" under § 92.006(e) or (f). -/
def d1 (x : Condition) : Bool := x.landlordDuty && !x.waived

/-- (d)(2): the notices were given, one "states that the tenant intends to
repair", and the notice contains "a reasonable description of the intended repair". -/
def d2 (x : Condition) : Bool := x.noticesGiven && x.intentStated && x.description

/-- (d)(3)(A): unremedied raw sewage backup or overflow, or flooding, inside the dwelling. -/
def d3A (x : Condition) : Bool := x.sewageOrFlooding

/-- (d)(3)(B): the landlord agreed to furnish potable water "and the water
service to the dwelling has totally ceased". -/
def d3B (x : Condition) : Bool := x.furnishesWater && x.waterCeased

/-- (d)(3)(C): agreed heating or cooling, inadequate, and an official's written notice. -/
def d3C (x : Condition) : Bool := x.furnishesHeatCool && x.inadequateHeatCool && x.officialNoticeHeatCool

/-- (d)(3)(D): an official's written notice that the condition materially affects health or safety. -/
def d3D (x : Condition) : Bool := x.officialNotice

/-- (d): "all of the following requirements are met"; (d)(3) is "any one of" (A)–(D). -/
def d (x : Condition) : Bool := d1 x && d2 x && (d3A x || d3B x || d3C x || d3D x)

/-- The landlord "has failed to repair or remedy the condition within" `n` days
after delivery of the notice of intent. The day of delivery is not counted and
the `n`th day after it still is (Government Code § 311.014(a)), so the failure is
complete only from day `n + 1`. -/
def failedWithin (x : Condition) (n : Nat) : Bool := n < x.daysSinceIntent && !x.landlordRepaired

/-- (e)(1): repair "immediately following the tenant's notice of intent to
repair if the condition involves sewage or flooding as referred to in Paragraph (A)". -/
def e1 (x : Condition) : Bool := d x && d3A x

/-- (e)(2) **as written**: "a cessation of potable water as referred to in
Paragraph (A)", and three days without repair. Paragraph (A) is sewage and
flooding; water is Paragraph (B). -/
def e2Literal (x : Condition) : Bool := d x && x.waterCeased && d3A x && failedWithin x 3

/-- (e)(2) reading "Paragraph (A)" as Paragraph (B). **A choice**, and the one
used by `mayRepair`. Reasons: the words "a cessation of potable water" match only
(B); § 92.0562(g)(2) speaks of "a cutoff of potable water under Subsection (e)
of Section 92.0561", so the Legislature took (e) to reach water; (e)(4)
excludes conditions "covered by Paragraph (A), (B), or (C)", which presupposes
(B) has its own subdivision; and Government Code § 311.021(2)–(3) presumes the
entire statute effective and a just and reasonable result, and § 311.023(5)
lets a court weigh the "consequences of a particular construction". None of these
compels the correction; a court that holds to the letter would reach
`water_cutoff_falls_through`. -/
def e2 (x : Condition) : Bool := d x && d3B x && failedWithin x 3

/-- (e)(3): "inadequate heat or cooled air as referred to in Paragraph (C)",
and three days without repair. -/
def e3 (x : Condition) : Bool := d x && d3C x && failedWithin x 3

/-- (e)(4): "not covered by Paragraph (A), (B), or (C)", a (D) condition, and
seven days without repair. **A choice:** a condition is "covered by" (A), (B) or
(C) only when that paragraph's event has occurred (all its elements met). The
other reading is `e4ByKind`; see `covered_two_readings`. -/
def e4 (x : Condition) : Bool :=
  d x && !(d3A x || d3B x || d3C x) && d3D x && failedWithin x 7

/-- (e)(4), the other reading: a condition of the kind (A), (B) or (C) addresses
(sewage or flooding, water stopped, inadequate heat or cooling) is "covered by"
that paragraph even when the paragraph's other elements fail. -/
def e4ByKind (x : Condition) : Bool :=
  d x && !(x.sewageOrFlooding || x.waterCeased || x.inadequateHeatCool) && d3D x &&
    failedWithin x 7

/-- (e): the tenant may have the condition repaired (reading (e)(2) as (B)).
**A choice:** (e)(1)–(4) are read as the exclusive list of when a (d)-qualified
tenant may repair, though (a) and (e) are phrased as grants ("may"); otherwise
the waits in (e)(2)–(4) would have no effect (Government Code § 311.021(2)). -/
def mayRepair (x : Condition) : Bool := e1 x || e2 x || e3 x || e4 x

/-- (e) with (e)(2) as written; the same exclusive reading of (e) as `mayRepair`. -/
def mayRepairLiteral (x : Condition) : Bool := e1 x || e2Literal x || e3 x || e4 x

/-- The days (e) gives the landlord, computed from the paragraph of (d)(3)
alone; where there are any, the tenant may repair once they are over. -/
def wait (x : Condition) : Nat :=
  if d3A x then 0 else if d3B x || d3C x then 3 else 7

/-- (f): who may make the repair, each sentence read as a restriction that must
hold: "must be made by an independent company, contractor, or repairman";
licensed where required; "Unless the landlord and tenant agree otherwise under
Subsection (g), repairs may not be made by the tenant, ..."; no structural
repairs in a multi-unit building. **A choice** between readings:
(i) this one, in which the (g) exception frees only a tenant-side repairer that
is also independent (the tenant's employer that is a repair firm, a repair
company the tenant partly owns; see `g_exception_matters`); (ii) a (g) repair is
made under the mutual agreement, not "pursuant to the tenant's notice", so (f)
does not reach it at all. Neither needs the (g) exception to relax the first
sentence, and `a` uses (i). The looser reading `fByAgreement`, in which it does,
differs (`f_readings_differ`). -/
def f (p : Repairer) : Bool :=
  p.independent && p.licensedIfRequired && (!p.tenantSide || p.agreedUnderG) &&
    !p.structuralMultiUnit

/-- (f) read so that a (g) agreement also excuses the first sentence: a
tenant-side repairer under a (g) agreement need not be independent. -/
def fByAgreement (p : Repairer) : Bool :=
  (p.independent || (p.tenantSide && p.agreedUnderG)) && p.licensedIfRequired
    && (!p.tenantSide || p.agreedUnderG) && !p.structuralMultiUnit

/-- (a): the tenant may repair and deduct only "if the landlord is liable to
the tenant under Section 92.056(b)", and then as (d)–(f) provide; § 92.055(c)
and (f) take the remedy away once the landlord has given a closing notice. -/
def a (l : Liability) (x : Condition) (p : Repairer) : Bool :=
  S056.liable l && S055.c l .repairAndDeduct && mayRepair x && f p

end S0561

namespace S0563

/-- (a)(3): "a civil penalty of one month's rent plus $500". -/
def a3 (rent : Cents) : Cents := rent + 500_00

/-- (b): a knowing waiver in violation of § 92.006: "one month's rent plus $2,000". -/
def b (rent : Cents) : Cents := rent + 2_000_00

/-- § 92.0562(f): an affidavit for delay in violation of that section: "one
month's rent plus $1,000". -/
def delayPenalty (rent : Cents) : Cents := rent + 1_000_00

/-- (d): a justice court hearing "not earlier than the sixth day after the date
of service of citation and not later than the 10th day after that date". This is
the count before Government Code § 311.014(b); `dOn` is the window with it. -/
def d (served hearing : Nat) : Bool := served + 6 ≤ hearing && hearing ≤ served + 10

/-- (d) with Government Code § 311.014(b): when the 10th day is a Saturday,
Sunday or legal holiday, the period runs on to the next day that is none of
these. `holiday` marks the legal holidays. The sixth day, the earliest, does not
move. -/
def dOn (holiday : Holidays) (served hearing : Day) : Bool :=
  served.plus 6 ≤ hearing &&
    hearing ≤ (served.plus 10).rollPast fun x => isWeekend x || holiday x

/-- (e): the part of a judgment that counts against the ceiling, "including an
order of repair" and "excluding interest and costs of court". -/
def counted (j : Judgment) : Cents :=
  j.repairOrder + j.rentReduction + j.civilPenalty + j.actualDamages + j.attorneysFees

/-- (e): a justice court "may not award a judgment ... that exceeds $20,000". -/
def e (j : Judgment) : Bool := counted j ≤ 20_000_00

/-- (f): the county court appeal "may be held at any time after the eighth day
after the date the transcript is filed". **A choice:** "after the eighth day"
means from the ninth day on. -/
def f (filed hearing : Nat) : Bool := filed + 8 < hearing

end S0563

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PR, "92.056"), (.PR, "92.0561"), (.PR, "92.0563"), (.PR, "92.052"), (.PR, "92.054"),
   (.PR, "92.006"), (.PR, "92.0562"), (.PR, "92.055"), (.GV, "311.014"), (.GV, "311.021"),
   (.GV, "311.023")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

open S056 S0561

/-! ### § 92.056: when the landlord is liable -/

/-- § 92.054(a) can only postpone a period, never shorten it. -/
theorem start_ge (l : Liability) (d : Nat) : d ≤ start l d := by
  unfold start
  split
  · exact Nat.le_max_left _ _
  · exact Nat.le_refl _

/-- With an ordinary (untracked) first notice, the landlord is liable no sooner
than two reasonable periods after the first notice was given: one before the
subsequent notice may be sent, (b)(3), and another after it is received,
(b)(4), each over before the next step. Under the seven-day presumption, the
sixteenth day after at the earliest. Assumes a notice is not received before it
is given. -/
theorem ordinary_notice_waits_two_periods (l : Liability) (h : liable l = true)
    (hu : l.firstTracked = false) (hr : l.subsequentGiven ≤ l.subsequentReceived) :
    l.firstGiven + 2 * l.reasonableDays + 2 ≤ l.today := by
  have s1 := start_ge l l.firstGiven
  have s2 := start_ge l l.subsequentReceived
  simp only [liable, S056.a, b1, b2, b3, b4, b5, b6, hu, Bool.and_eq_true,
    Bool.or_eq_true, decide_eq_true_eq] at h
  simp at h
  omega

/-- With a tracked first notice, the day after one reasonable period from when it
was given is the earliest. Assumes it is not received before it is given. -/
theorem tracked_notice_waits_one_period (l : Liability) (h : liable l = true)
    (hr : l.firstGiven ≤ l.firstReceived) :
    l.firstGiven + l.reasonableDays < l.today := by
  have s1 := start_ge l l.firstReceived
  simp only [liable, S056.a, b1, b2, b3, b4, b5, b6, Bool.and_eq_true,
    Bool.or_eq_true, decide_eq_true_eq] at h
  omega

/-- An insured casualty postpones liability: the landlord is never liable until
a reasonable time has run from receipt of the insurance proceeds. § 92.054(a). -/
theorem casualty_postpones (l : Liability) (h : liable l = true)
    (hc : l.insuredCasualty = true) : l.proceedsReceived + l.reasonableDays < l.today := by
  have hm := Nat.le_max_right l.firstReceived l.proceedsReceived
  simp only [liable, b4, start, hc, ite_true, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- **(b)(4)'s "if applicable" gives two answers.** The first notice was tracked
and received on day 0; the tenant also sent a subsequent written notice, received
on day 8. On day 10, under the seven-day presumption, the landlord is liable if
the subsequent notice is "applicable" only when (b)(3) needed it (`b4`), and is
not if any subsequent notice given is "applicable" (`b4AllNotices`). -/
theorem b4_applicable_two_readings :
    ∃ l : Liability, liable l = true ∧ b4AllNotices l = false :=
  ⟨{ noticeToRentPlace := true, materiallyAffects := true, firstTracked := true,
     subsequentWritten := true, subsequentGiven := 8, subsequentReceived := 8,
     today := 10 }, by decide, by decide⟩

/-- Terminating the lease never adds a remedy. § 92.056(f)(3). -/
theorem terminating_never_adds (lb : Bool) (r : Remedy)
    (h : available lb true r = true) : available lb false r = true := by
  cases r <;> cases lb <;> simp_all [available]

/-- A tenant who terminates keeps the civil penalty, actual damages and costs and
fees, but loses repair and deduct and orders of repair or rent reduction. -/
example :
    (available true true .civilPenalty && available true true .actualDamages &&
      available true true .costsAndFees) = true ∧
    (available true true .repairAndDeduct || available true true .orderRepair ||
      available true true .rentReduction) = false := by
  decide

-- Tracked notice received on day 0: on day 7 the seventh day is still running.
example :
    let l : Liability :=
      { noticeToRentPlace := true, materiallyAffects := true, firstTracked := true, today := 7 }
    liable l = false ∧ liable { l with today := 8 } = true := by decide

-- Untracked: a subsequent notice on day 7 is not "after" the seven days; on day 8 it is.
example :
    let l : Liability := { subsequentWritten := true, subsequentGiven := 7 }
    b3 l = false ∧ b3 { l with subsequentGiven := 8 } = true := by decide

/-! ### § 92.055(c): closing the rental unit -/

/-- A closing notice given before the repair notice leaves no remedy of this
subchapter. (c)(1) -/
theorem closed_before_notice_no_remedy (l : Liability) (h : S055.c1 l = true)
    (t : Bool) (r : Remedy) : S055.available l t r = false := by
  simp [S055.available, S055.c, h]

/-- Once a closing notice has been given, whenever it was given, only the civil
penalty, actual damages and costs and fees can remain, and there is no repair and
deduct. (c), (f) -/
theorem closed_only_money (l : Liability) (h : l.closingGiven.isSome = true) :
    (∀ t r, S055.available l t r = true →
      r = .civilPenalty ∨ r = .actualDamages ∨ r = .costsAndFees) ∧
    ∀ x p, S0561.a l x p = false := by
  have key : ∀ r, S055.c l r = true →
      r = .civilPenalty ∨ r = .actualDamages ∨ r = .costsAndFees := by
    intro r hr
    cases hc : S055.c1 l <;> cases r <;> simp_all [S055.c, S055.c23]
  refine ⟨fun t r hr => ?_, fun x p => ?_⟩
  · simp only [S055.available, Bool.and_eq_true] at hr
    exact key r hr.2
  · have : S055.c l .repairAndDeduct = false := by
      apply Bool.eq_false_iff.mpr
      intro hc
      rcases key _ hc with h' | h' | h' <;> cases h'
    simp [S0561.a, this]

-- Tracked repair notice given and received on day 5, asked on day 30. Closing on
-- day 1 leaves nothing; closing on day 6 leaves the money remedies only.
example :
    let l : Liability :=
      { noticeToRentPlace := true, materiallyAffects := true, firstTracked := true,
        firstGiven := 5, firstReceived := 5, today := 30 }
    S055.available l false .repairAndDeduct = true ∧
    liable { l with closingGiven := some 1 } = false ∧
    S055.available { l with closingGiven := some 1 } false .civilPenalty = false ∧
    S055.available { l with closingGiven := some 6 } false .civilPenalty = true ∧
    S055.available { l with closingGiven := some 6 } false .repairAndDeduct = false ∧
    S055.available { l with closingGiven := some 6 } false .orderRepair = false ∧
    S055.available { l with closingGiven := some 6 } false .terminate = false := by decide

-- Closing the same day as the repair notice is not "before" it: the money
-- remedies remain.
example :
    let l : Liability :=
      { noticeToRentPlace := true, materiallyAffects := true, firstTracked := true,
        firstGiven := 5, firstReceived := 5, today := 30, closingGiven := some 5 }
    S055.c1 l = false ∧
    S055.available l false .civilPenalty = true ∧
    S055.available l false .repairAndDeduct = false := by decide

/-! ### § 92.0561: how much may be deducted -/

/-- The ceiling is never below $500, and more rent (lease and fair market alike)
never lowers it. (b) -/
theorem b_floor_and_monotone (r : Rent) (more : Nat) :
    500_00 ≤ b r ∧
      b r ≤ b { r with rent := r.rent + more, fairMarketRent := r.fairMarketRent + more } := by
  have h : monthRent r ≤
      monthRent { r with rent := r.rent + more, fairMarketRent := r.fairMarketRent + more } := by
    unfold monthRent
    split <;> simp_all
  simp only [b]
  exact ⟨Nat.le_max_right _ _,
    Nat.max_le.2 ⟨Nat.le_trans h (Nat.le_max_left _ _), Nat.le_max_right _ _⟩⟩

/-- Each item of a month is at most the month's total. -/
theorem le_total (ds : List Nat) (x : Nat) (hx : x ∈ ds) : x ≤ total ds := by
  induction ds with
  | nil => cases hx
  | cons y ys ih =>
    simp only [total]
    cases hx with
    | head => exact Nat.le_add_right _ _
    | tail _ h => have := ih h; omega

/-- A month within (c) has every deduction within (b). -/
theorem c_implies_b (r : Rent) (month : List Cents) (h : c r month = true) :
    ∀ x ∈ month, x ≤ b r := by
  intro x hx
  exact Nat.le_trans (le_total month x hx) (of_decide_eq_true h)

/-- (c) is narrower than (b): two $400 repairs on $600 rent are each within (b)
but together exceed the month's cap. -/
theorem c_narrower_than_b :
    ∃ (r : Rent) (month : List Cents), (∀ x ∈ month, x ≤ b r) ∧ c r month = false :=
  ⟨{ rent := 600_00 }, [400_00, 400_00], by decide, by decide⟩

/-- (i): having already deducted $300 this month on $600 rent, the tenant may
contract for $300 more but not $301. -/
example : i { rent := 600_00 } 300_00 300_00 = true ∧ i { rent := 600_00 } 300_00 300_01 = false := by
  decide

/-- (k): the landlord delivered a § 92.0562 affidavit for delay after the tenant
contacted a repairman but before work began; the $75 trip charge is deductible
along with $450 of other repair costs. Without such a landlord act, no separate
trip charge is added. -/
example : k 450_00 75_00 true = 525_00 ∧ k 450_00 75_00 false = 450_00 := by decide

/-! ### § 92.0561(e): how long the tenant waits -/

/-- **(e)(2) as written adds nothing.** Read literally it requires a Paragraph
(A) condition, and whenever it applies (e)(1) already lets the tenant repair
immediately. -/
theorem e2_literal_adds_nothing (x : Condition) (h : e2Literal x = true) : e1 x = true := by
  simp only [e2Literal, e1, Bool.and_eq_true] at *
  exact ⟨h.1.1.1, h.1.2⟩

/-- **A total water cutoff fits no subdivision of (e) as written.** The landlord
agreed to furnish water, it has ceased, the notices of (d)(2) were given, and
thirty days have passed without repair. (d) is met through (d)(3)(B); (e)(1)
needs sewage or flooding; (e)(2) as written needs Paragraph (A); (e)(3) needs
heating or cooling; (e)(4) excludes conditions "covered by Paragraph ... (B)".
Reading (e)(2) as (B) lets the tenant repair after three days. Under the
exclusive reading of (e) (`mayRepair`), falling through means no repair right. -/
theorem water_cutoff_falls_through :
    ∃ x : Condition, d x = true ∧ d3B x = true ∧
      mayRepairLiteral x = false ∧ mayRepair x = true :=
  ⟨{ landlordDuty := true, noticesGiven := true, intentStated := true, description := true,
     furnishesWater := true, waterCeased := true, daysSinceIntent := 30 },
   by decide, by decide, by decide, by decide⟩

/-- **"Covered by" in (e)(4) gives two answers.** Heat is inadequate, but the
landlord did not agree to furnish heating, so (d)(3)(C) is not met; an official
has given (d)(3)(D) notice, and seven days have run out. Under `e4` the condition
is not "covered by" (C) and the tenant may repair after seven days; under
`e4ByKind` it is, and it fits no subdivision of (e). -/
theorem covered_two_readings :
    ∃ x : Condition, mayRepair x = true ∧
      (e1 x || e2 x || e3 x || e4ByKind x) = false :=
  ⟨{ landlordDuty := true, noticesGiven := true, intentStated := true, description := true,
     inadequateHeatCool := true, officialNotice := true, daysSinceIntent := 8 },
   by decide, by decide⟩

/-- The waits computed two ways agree: clause by clause through (e)(1)–(4), and
as "none for (A), three days for (B) or (C), seven otherwise", those days over
and the condition still not remedied. -/
theorem wait_matches (x : Condition) :
    mayRepair x = true ↔
      (d x = true ∧
        (d3A x = true ∨ (wait x < x.daysSinceIntent ∧ x.landlordRepaired = false))) := by
  have key : d x = true → (d3A x || d3B x || d3C x || d3D x) = true := by
    intro h
    simp only [d, Bool.and_eq_true] at h
    exact h.2
  simp only [mayRepair, e1, e2, e3, e4, wait, failedWithin]
  generalize d3A x = A, d3B x = B, d3C x = C, d3D x = D, d x = Dd,
    x.daysSinceIntent = n, x.landlordRepaired = r at *
  cases A <;> cases B <;> cases C <;> cases D <;> cases Dd <;> cases r <;> simp_all <;> omega

/-- "Immediately" in (e)(1) does not mean before the landlord is liable: § 92.0561(a)
still requires § 92.056(b)(4)'s reasonable time. Sewage backs up; the tenant
sends a tracked notice stating the intent to repair, received on day 0. On day
2 (e)(1) is met but, under the seven-day presumption, liability is not. If the
presumption is rebutted (§ 92.056(d) names "the severity and nature of the
condition") and one day is a reasonable time, the tenant may repair. -/
theorem immediately_still_waits_for_liability :
    let l : Liability :=
      { noticeToRentPlace := true, materiallyAffects := true, firstTracked := true, today := 2 }
    let x : Condition :=
      { landlordDuty := true, noticesGiven := true, intentStated := true, description := true,
        sewageOrFlooding := true }
    e1 x = true ∧ S0561.a l x {} = false ∧ S0561.a { l with reasonableDays := 1 } x {} = true := by
  decide

-- Water cut off, notice of intent delivered on day 0: day 3 is still "within three days".
example :
    let x : Condition :=
      { landlordDuty := true, noticesGiven := true, intentStated := true, description := true,
        furnishesWater := true, waterCeased := true, daysSinceIntent := 3 }
    mayRepair x = false ∧ mayRepair { x with daysSinceIntent := 4 } = true := by decide

-- The same for the seven days of (e)(4); (e)(1) has no wait.
example :
    let x : Condition :=
      { landlordDuty := true, noticesGiven := true, intentStated := true, description := true,
        officialNotice := true, daysSinceIntent := 7 }
    mayRepair x = false ∧ mayRepair { x with daysSinceIntent := 8 } = true ∧
      mayRepair { x with sewageOrFlooding := true, daysSinceIntent := 0 } = true := by decide

/-! ### § 92.0561(f): who may repair -/

/-- **The (g) exception has work to do even on the strict reading.** The tenant's
employer is an independent repair firm: without a (g) agreement it may not do
the work; with one it may. -/
theorem g_exception_matters :
    ∃ p : Repairer, p.independent = true ∧ S0561.f p = false ∧
      S0561.f { p with agreedUnderG := true } = true :=
  ⟨{ tenantSide := true }, rfl, by decide, by decide⟩

/-- The strict reading is narrower than the looser one ... -/
theorem f_le_fByAgreement (p : Repairer) (h : S0561.f p = true) : fByAgreement p = true := by
  cases p with
  | mk i l t g s => cases i <;> cases l <;> cases t <;> cases g <;> cases s <;> simp_all [S0561.f, fByAgreement]

/-- ... and the two differ on the tenant repairing personally under a (g)
agreement: not "an independent company", yet within "Unless the landlord and
tenant agree otherwise". -/
theorem f_readings_differ :
    ∃ p : Repairer, S0561.f p = false ∧ fByAgreement p = true :=
  ⟨{ independent := false, tenantSide := true, agreedUnderG := true }, by decide, by decide⟩

/-! ### § 92.0563: judicial remedies -/

/-- The three civil penalties, for any rent: § 92.0563(a)(3) below the affidavit
penalty of § 92.0562(f), below the knowing-waiver penalty of § 92.0563(b); the
waiver penalty is $1,500 above the ordinary one. -/
theorem penalties_ordered (rent : Nat) :
    S0563.a3 rent < S0563.delayPenalty rent ∧ S0563.delayPenalty rent < S0563.b rent ∧
    S0563.b rent = S0563.a3 rent + 1_500_00 := by
  show rent + 500_00 < rent + 1_000_00 ∧ rent + 1_000_00 < rent + 2_000_00 ∧
    rent + 2_000_00 = rent + 500_00 + 1_500_00
  omega

/-- On $1,000 rent the ordinary penalty is $1,500 and the waiver penalty $3,000. -/
example : S0563.a3 1_000_00 = 1_500_00 ∧ S0563.b 1_000_00 = 3_000_00 := by decide

/-- Before the weekend and holiday extension, (d)'s window has five days, the
sixth through the tenth after service. `dOn` adds days when the tenth is closed. -/
theorem d_five_days (served : Nat) (hearing : Nat) :
    S0563.d served hearing = true ↔ ∃ k, k ≤ 4 ∧ hearing = served + 6 + k := by
  simp only [S0563.d, Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · intro ⟨h1, h2⟩
    exact ⟨hearing - served - 6, by omega, by omega⟩
  · intro ⟨k, hk, he⟩
    omega

example : (List.range 12).filter (S0563.d 0) = [6, 7, 8, 9, 10] := by decide

/-- The extension only adds days: a hearing timely without it is timely with it. -/
theorem d_implies_dOn (holiday : Holidays) (served hearing : Day)
    (h : S0563.d served.n hearing.n = true) : S0563.dOn holiday served hearing = true := by
  simp only [S0563.d, S0563.dOn, Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨h.1, Nat.le_trans (m := (served.plus 10).n) h.2 (Day.le_rollPast _ _ _)⟩

-- Citation served Wednesday 4 March 2026; the 10th day is Saturday the 14th, so
-- Monday the 16th is still in time and Tuesday the 17th is not. With Monday a
-- holiday, Tuesday is.
example :
    S0563.dOn noHolidays (date 2026 3 4) (date 2026 3 16) = true ∧
    S0563.dOn noHolidays (date 2026 3 4) (date 2026 3 17) = false ∧
    S0563.dOn (fun x => x == date 2026 3 16) (date 2026 3 4) (date 2026 3 17) = true ∧
    S0563.dOn noHolidays (date 2026 3 4) (date 2026 3 9) = false := by decide

/-- (e) excludes interest and court costs but not attorney's fees: $19,000 of
penalty and damages with $2,000 of fees exceeds the ceiling, while the same with
$2,000 of court costs and interest does not. -/
example :
    S0563.e { civilPenalty := 1_500_00, actualDamages := 17_500_00,
              attorneysFees := 2_000_00 } = false ∧
    S0563.e { civilPenalty := 1_500_00, actualDamages := 17_500_00,
              courtCosts := 1_000_00, interest := 1_000_00 } = true := by
  simp [S0563.e, S0563.counted]

/-- (f): with the transcript filed on day 0, the appeal may be heard on day 9 but not day 8. -/
example : S0563.f 0 9 = true ∧ S0563.f 0 8 = false := by decide

namespace CaseLaw

/-- `S056.start`, and through it `S056.b3`, `S056.b4`, `S056.liable`. -/
def insuranceDelayReach : OpenQuestion where
  sections := [(.PR, "92.054"), (.PR, "92.056")]
  question := "For an insured casualty loss, § 92.054(a) says \"the period for repair does not \
    begin until the landlord receives the insurance proceeds\". Does that postpone every \
    period § 92.056(b) measures (the reasonable time before a subsequent notice under (b)(3) \
    as well as the reasonable time to repair under (b)(4)), or only the time to repair?"
  assumed := "Every period § 92.056 measures starts no earlier than receipt of the proceeds (`S056.start`)."

/-- `S056.b4` versus `S056.b4AllNotices` (`b4_applicable_two_readings`). -/
def subsequentNoticeApplicable : OpenQuestion where
  sections := [(.PR, "92.056")]
  question := "Under § 92.056(b)(4), is the tenant's subsequent notice \"applicable\" (so the \
    landlord gets a reasonable time after it) when the first notice was sent by tracked mail \
    under (b)(3) and a subsequent notice was sent anyway?"
  assumed := "Only when (b)(3) required it, that is, when the first notice was not tracked (`S056.b4`), \
    not whenever one was given (`S056.b4AllNotices`)."

/-- `S0561.e2`, `S0561.mayRepair` versus `S0561.e2Literal`, `S0561.mayRepairLiteral`
(`e2_literal_adds_nothing`, `water_cutoff_falls_through`). -/
def waterParagraphReference : OpenQuestion where
  sections := [(.PR, "92.0561"), (.PR, "92.0562")]
  question := "§ 92.0561(e)(2) speaks of \"a cessation of potable water as referred to in \
    Paragraph (A)\" of (d)(3), but potable water is Paragraph (B). Is the reference read as \
    Paragraph (B), so a tenant may repair a total water cutoff after three days?"
  assumed := "Yes: (e)(2) is read as referring to Paragraph (B) (`S0561.e2`, used by `S0561.mayRepair`)."

/-- `S0561.e4` versus `S0561.e4ByKind` (`covered_two_readings`). -/
def coveredByParagraph : OpenQuestion where
  sections := [(.PR, "92.0561")]
  question := "In § 92.0561(e)(4), is a condition \"covered by Paragraph (A), (B), or (C)\" of (d)(3) \
    only when that paragraph's event has occurred, or whenever it is the kind of condition the \
    paragraph addresses (sewage or flooding, water stopped, inadequate heat or cooling) even if \
    the paragraph's other elements fail?"
  assumed := "Only when that paragraph's event has occurred (`S0561.e4`), not by kind (`S0561.e4ByKind`)."

/-- `S0561.mayRepair`, `S0561.mayRepairLiteral`, and through them `S0561.a`. -/
def subsectionEExclusive : OpenQuestion where
  sections := [(.PR, "92.0561")]
  question := "Are § 92.0561(e)(1)-(4) the exclusive list of when a tenant who meets (d) may \
    repair and deduct, so the tenant must wait the three or seven days (e) sets, even though \
    (a) and (e) are phrased as grants (\"may\")?"
  assumed := "Yes: a (d)-qualified tenant may repair only as (e)(1)-(4) allow (`S0561.mayRepair`)."

/-- `S0561.f` versus `S0561.fByAgreement` (`f_readings_differ`, `g_exception_matters`). -/
def subsectionGExcusesIndependence : OpenQuestion where
  sections := [(.PR, "92.0561")]
  question := "Under § 92.0561(f), does an agreement under (g) that lets the tenant's side make \
    the repair also excuse the first sentence's requirement that repairs be made by \"an \
    independent company, contractor, or repairman\"?"
  assumed := "No: every sentence of (f) is a separate restriction, and (g) lifts only the third \
    (`S0561.f`, used by `S0561.a`), not the first as well (`S0561.fByAgreement`)."

/-- `S0561.i`. -/
def contractingAuthorityLimit : OpenQuestion where
  sections := [(.PR, "92.0561")]
  question := "Under § 92.0561(i), is \"what the tenant may deduct under this section\" the full \
    (b) per-deduction limit, or the (c) monthly cap less what the tenant has already repaired \
    and deducted that month?"
  assumed := "The (c) monthly cap less what was already deducted this month (`S0561.i`)."

/-- `S055.available`. -/
def closedUnitNeedsLiability : OpenQuestion where
  sections := [(.PR, "92.055"), (.PR, "92.056")]
  question := "A landlord gives the § 92.055(a) closing notice after the tenant's repair notice \
    but before a reasonable time to repair has run. Does § 92.055(c)(2) give the tenant the \
    § 92.0563(a)(3)-(5) remedies without that time running, or only limit the remedies to those \
    once § 92.056(b) is met?"
  assumed := "It only limits: the kept remedies still need liability under § 92.056(b), a \
    reasonable time to repair included (`S055.available`)."

theorem closedUnitNeedsLiability_settled : Settled closedUnitNeedsLiability := sorry

/-- `S055.c1`. -/
def sameDayClosingNotice : OpenQuestion where
  sections := [(.PR, "92.055")]
  question := "When the landlord gives the closing notice on the same day the tenant gives the \
    repair notice, and the order within the day is not counted, is it given 'before' the repair \
    notice under § 92.055(c)(1), so that no remedy of the subchapter applies?"
  assumed := "No: it is not before, and (c)(2)-(3) limit the remedies without removing them \
    (`S055.c1`)."

theorem sameDayClosingNotice_settled : Settled sameDayClosingNotice := sorry
theorem insuranceDelayReach_settled : Settled insuranceDelayReach := sorry
theorem subsequentNoticeApplicable_settled : Settled subsequentNoticeApplicable := sorry
theorem waterParagraphReference_settled : Settled waterParagraphReference := sorry
theorem coveredByParagraph_settled : Settled coveredByParagraph := sorry
theorem subsectionEExclusive_settled : Settled subsectionEExclusive := sorry
theorem subsectionGExcusesIndependence_settled : Settled subsectionGExcusesIndependence := sorry
theorem contractingAuthorityLimit_settled : Settled contractingAuthorityLimit := sorry

end CaseLaw

end TxLaw.Rules.PR.RepairAndDeductRemedies
