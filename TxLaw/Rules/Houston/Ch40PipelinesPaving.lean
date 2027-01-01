import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 40, Articles VIII–X: bus shelters,
# pipelines in streets, and paving assessments on unrestricted homesteads

Written from the printed code (Supplement No. 92), §§ 40-200 to 40-255. Written out:
the bus shelter permit, its repair, appeal, notice and restoration periods,
insurance and ten-year term (§ 40-200); the pipeline permit ordinance: what is
an emergency (§ 40-228), the fine and its 15-business-day grace (§ 40-229), the
fee substitution under Tax Code § 182.025 (§ 40-230), the requirement and
application (§§ 40-231, 40-232), and the conditions of § 40-234: term, the
5,000-foot rule, notice periods, removal, the indemnity carve-out, insurance,
deductibles, self-insurance, events of termination and cure, and transfer; and
the paving assessment relief for unrestricted homesteads: one-tenth of the
excess cancelled per year of exemption (§§ 40-251 to 40-255).

What the text leaves open, each stated as a theorem:

* **Who consents to a pipeline permit's assignment?** § 40-234(r)(2) forbids
  assignment "without the prior consent of the city council expressed by
  resolution or ordinance"; (r)(6) releases the assignor "Upon receiving the
  director's consent to an assignment" (`assignment_consent_two_bodies`). Read
  together, the director's consent in (r)(6) is likely the transmission of the
  council's; as written, the release can be read to follow a director's consent
  the council never gave.
* **A $1,000 daily fine against a $500 ceiling.** § 40-229(b) allows "a fine of
  not more than $1,000.00" a day. Local Government Code § 54.001(b) caps a "fine
  or penalty" for an ordinance violation at $500, or $2,000 for an ordinance that
  "governs fire safety, zoning, or public health and sanitation". Under that
  subsection $1,000 is valid only if a pipeline ordinance governs fire safety or
  public health (`pipeline_fine_needs_category`). The section does not call the
  violation a misdemeanor, and its fine runs only after the director's notice and
  15 business days, so it may instead be meant as a civil penalty under
  §§ 54.012 and 54.017, which allow up to $1,000 a day, but only in a suit
  against an owner or representative with control of the premises, after actual
  notice, and § 54.012 lists the kinds of ordinance a civil action may enforce.
  Both points are open, recorded below.
* **Termination for not accepting, before there is anything to terminate.** A
  permit ordinance takes effect only "upon the filing of such written acceptance"
  (§ 40-234(m)), yet failure to file it is an event of termination (q)(7) with a
  30-day cure period; read literally, a permittee who never accepts holds a
  permit that has not begun (`unaccepted_permit_never_effective`). Read as
  lapsing the council's grant, the clause does work.
* **Ten years cancel the excess.** One-tenth a year of the excess paving
  assessment is cancelled (§ 40-252); after ten years of exemption nothing is
  left (`ten_years_cancel_excess`), and the balance only falls
  (`excess_balance_falls`). The table adds up; no defect.

Choices, each marked "**A choice:**" where made: "within N days" includes day N.
A year is a calendar year (§ 1-2), counted by Core's `plusYears`.

Not modelled: the shelter permit's legal descriptions and recording (§ 40-200(e)(1)a.–c.);
the contents of a pipeline application beyond who applies (§ 40-232(a)); the form
of the permit ordinance (§ 40-233) and preemption (§ 40-235); the policy
declaration (§ 40-250). Judgment standards ("public necessity", "unduly
interfere", "hazard, nuisance or other threat", "reasonable diligence") are Bool
inputs. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch40PipelinesPaving

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 40-230 and § 40-234(f) reserve the city's charge under Tax Code § 182.025;
§ 40-229's fine is bounded by Local Government Code § 54.001, or, as a civil
penalty, by § 54.017 for the ordinances § 54.012 lists. -/
def cites : List (Code × String) :=
  [(.TX, "182.025"), (.LG, "54.001"), (.LG, "54.012"), (.LG, "54.017")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["40-200", "40-228", "40-229", "40-230", "40-231", "40-232", "40-234", "40-251",
   "40-252", "40-253", "40-254", "40-255"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Article VIII: bus shelters, § 40-200 -/

/-- § 40-200(a): who may apply: a landholder for the area abutting its land, a
franchisee, or the Metropolitan Transit Authority. -/
inductive ShelterApplicant where
  | landholder (areaAbuts : Bool) | franchisee | metro
  deriving DecidableEq, Repr

def mayApply : ShelterApplicant → Bool
  | .landholder a => a
  | _ => true

/-- § 40-200(b): no permit until (1) public necessity is certified and (2) the
director certifies consistency with traffic plans. -/
def shelterPermitIssuable (a : ShelterApplicant) (necessity trafficPlans : Bool) : Bool :=
  mayApply a && necessity && trafficPlans

/-- § 40-200(d)(1): repairs due "within ten days after the receipt of such notice
by certified mail", else the permit "will be revoked". -/
def shelterRevoked (receiptDay today : Nat) (repaired : Bool) : Bool :=
  !repaired && receiptDay + 10 < today

/-- § 40-200(d)(2): appeal "within ten days of the date of such revocation". -/
def shelterAppealTimely (revokedDay appealDay : Nat) : Bool := appealDay ≤ revokedDay + 10

/-- § 40-200(d)(2): "The decision of the city council on the revocation appeal
shall be final. The city shall have the right to remove such public
transportation structure ... after the expiration of the ten-day appeal period".
`appealed`: a timely appeal; `councilUpheld`: council has upheld the revocation.
**A choice:** no removal while a timely appeal is undecided. -/
def cityMayRemoveShelter (revokedDay today : Nat) (appealed : Bool)
    (councilUpheld : Bool := false) : Bool :=
  (!appealed || councilUpheld) && revokedDay + 10 < today

#guard cityMayRemoveShelter 0 100 true (councilUpheld := true)
#guard !cityMayRemoveShelter 0 100 true

/-- § 40-200(f)(1): "not less than $300,000.00 per accident for property damage
and $300,000.00 for public liability". -/
def shelterInsuranceOk (property liability : Cents) : Bool :=
  dollars 300_000 ≤ property && dollars 300_000 ≤ liability

/-- § 40-200(f)(2)–(3): "30 days' written notice" either way. -/
def shelterNoticeRun (noticeDay today : Nat) : Bool := noticeDay + 30 ≤ today

/-- § 40-200(f)(4): "a period not to exceed ten years", ending sooner with the
franchise. Calendar years (§ 1-2). -/
def shelterPermitInForce (issued franchiseEnd today : Day) (isFranchisee : Bool) : Bool :=
  issued ≤ today && today < plusYears issued 10 && (!isFranchisee || today < franchiseEnd)

/-- § 40-200(f)(4): restoration "within 30 days after such termination";
§ 40-200(e)(1)g.: street repair begun within 30 days of notice. -/
def cityMayRestoreShelterSite (terminationDay today : Nat) (restored : Bool) : Bool :=
  !restored && terminationDay + 30 < today

/-- § 40-200(f)(8): no permittee "shall knowingly cause, permit or allow any
advertising materials"; but "an incidental use of a structure for advertising
purposes" is lawful if the permittee holds a franchise granting it. -/
def advertisingLawful (advertising knowingly incidentalUse franchisePrivilege : Bool) : Bool :=
  !advertising || !knowingly || (incidentalUse && franchisePrivilege)

#guard !advertisingLawful true true false true
#guard advertisingLawful true false false false
#guard advertisingLawful true true true true

/-- § 40-200(g): cancellation "upon 20 days' written notice", unless the breach
has ceased or is being remedied diligently. -/
def shelterMayCancel (noticeDay today : Nat) (ceased remedying : Bool) : Bool :=
  noticeDay + 20 ≤ today && !ceased && !remedying

/-- § 40-200(f)(7): "No transfer or assignment ... without the approval of the city council." -/
def shelterTransferOk (councilApproved : Bool) : Bool := councilApproved

/-! ## 2. Article IX: pipelines in streets -/

/-- § 40-228 "Emergency": "an incident that may cause an immediate threat to
public health, safety, or welfare, including an incident in which" (i)–(vi) has
occurred, is occurring or is imminent. (i) is "fire or explosion not initiated by
the permittee as part of its operations, in accordance with accepted safety
practices"; (v) is "damage to private or public property not owned by the
permittee in excess of $5,000.00 in combined values". -/
structure Incident where
  fireOrExplosion : Bool := false
  release : Bool := false
  death : Bool := false
  seriousInjury : Bool := false
  thirdPartyDamage : Cents := 0
  reroutingOrEvacuation : Bool := false
  /-- the general words: the incident may cause an immediate threat -/
  mayThreatenPublic : Bool := false
  /-- the fire or explosion was initiated by the permittee as part of its
  operations, in accordance with accepted safety practices -/
  permittedOperationalFire : Bool := false
  deriving Repr

def isEmergency (i : Incident) : Bool :=
  i.mayThreatenPublic || (i.fireOrExplosion && !i.permittedOperationalFire) || i.release ||
    i.death || i.seriousInjury || dollars 5_000 < i.thirdPartyDamage || i.reroutingOrEvacuation

#guard isEmergency { mayThreatenPublic := true }
#guard !isEmergency { fireOrExplosion := true, permittedOperationalFire := true }

/-- § 40-228: "Each gathering system shall be treated as one pipeline". -/
def pipelinesCounted (gatheringSystems otherLines : Nat) : Nat := gatheringSystems + otherLines

/-- § 40-231: no pipeline in a street "except in accordance with a permit ordinance". -/
def pipelineLawful (permitOrdinance : Bool) : Bool := permitOrdinance

/-- § 40-229(b): "a fine of not more than $1,000.00, which shall be assessed per
day following any failure to comply within 15 business days after notice". The
grace is counted in business days; the fine "per day", every day after it.
`lastDay` is the last day of noncompliance. -/
def pipelineMaxFine (holiday : Holidays) (notice lastDay : Day) (materialAndWillful : Bool) : Cents :=
  if materialAndWillful then
    perDay (dollars 1_000) (daysBetween (plusBusinessDays holiday notice 15) lastDay)
  else 0

/-! Local Government Code § 54.001(b), the ceiling on a fine for an ordinance
violation by what the ordinance governs, is Common's `stateCap`. -/

/-- § 40-230: a charge under Tax Code § 182.025 or other law, if assessed, is
"in lieu of the charges set forth in section 40-234(f)". -/
def pipelineCharge (permitFee : Cents) (otherLawCharge : Option Cents) : Cents :=
  match otherLawCharge with
  | some c => c
  | none => permitFee

/-- § 40-232(f), § 40-234(c)(2): the director "shall endeavor to process
applications within 120 days". -/
def processingTarget (submitted : Nat) : Nat := submitted + 120

/-- § 40-234(a): "a maximum of 30 years from and after its effective date". -/
def termOk (years : Nat) : Bool := years ≤ 30

/-- § 40-234(c)(1): no new pipeline "within and parallel to the right of way ...
for a distance of 5,000 or more consecutive feet, unless expressly authorized by
the city council"; replacement pipelines excepted. (c)(2): the director permits
it on determining it "will not unduly interfere with the construction,
maintenance, or use of any existing or planned public work or utility". -/
def directorMayApproveNewLine (replacement : Bool) (parallelFeet : Nat) (councilAuthorized : Bool)
    (undulyInterferes : Bool) : Bool :=
  (replacement || parallelFeet < 5_000 || councilAuthorized) && !undulyInterferes

#guard !directorMayApproveNewLine false 100 false true

/-- § 40-234(d): updates "within 30 days after changes occur"; notice "ten days or
more prior" to a change of material, pressure above maximum, or a disabled valve. -/
def updateTimely (changeDay filedDay : Nat) : Bool := filedDay ≤ changeDay + 30
def priorNoticeTimely (noticeDay changeDay : Nat) : Bool := noticeDay + 10 ≤ changeDay

/-- § 40-234(e)(2): an abandoned pipeline removed "within 120 days" of the
request; (e)(3): no fees after abandonment, and no refund of fees paid. -/
def removalTimely (requestDay doneDay : Nat) : Bool := doneDay ≤ requestDay + 120

def feeDue (abandoned : Bool) (fee : Cents) : Cents := if abandoned then 0 else fee

/-- § 40-234(k): relocation at the permittee's expense, unless there was no
street or easement before the pipeline, which the permittee must prove. -/
def cityPaysRelocation (provedNoPriorStreet : Bool) : Bool := provedNoPriorStreet

/-- § 40-234(m): the permit ordinance takes effect "immediately upon the filing
of such written acceptance", due "within 30 days after the date of passage". -/
def permitEffective (accepted : Bool) : Bool := accepted
def acceptanceTimely (passageDay filedDay : Nat) : Bool := filedDay ≤ passageDay + 30

/-- § 40-234(o): no indemnity where the claims arise from complying with the
city's directives "(other than those ordering compliance with applicable laws,
ordinances, rules, or regulations)" "and additionally" a final, nonappealable
judgment finds the city "51 percent or more at fault". -/
def mustIndemnify (fromCityDirective : Bool) (cityFaultPct : Nat)
    (directiveOrdersLawCompliance : Bool := false) : Bool :=
  !(fromCityDirective && !directiveOrdersLawCompliance && 51 ≤ cityFaultPct)

#guard mustIndemnify true 60 (directiveOrdersLawCompliance := true)

/-- § 40-234(p)(1)–(4): minimum insurance. -/
structure PipelineInsurance where
  /-- (1) "Worker's compensation at statutory limits" -/
  workersCompAtStatutoryLimits : Bool
  employerPerOccurrence : Cents
  employerAggregate : Cents
  cglPerOccurrence : Cents
  cglAggregate : Cents
  auto : Cents
  deriving Repr

/-- The (p)(2)–(4) limits as printed. The director of administration and regulatory
affairs "shall adjust the above minimum liability limits every five years" for
inflation. -/
def printedPipelineMinimums : PipelineInsurance :=
  ⟨true, dollars 500_000, dollars 1_000_000, dollars 5_000_000, dollars 10_000_000,
    dollars 2_000_000⟩

/-- § 40-234(p): all four coverages, at the limits then in force (`minimum`). -/
def pipelineInsuranceOk (i : PipelineInsurance)
    (minimum : PipelineInsurance := printedPipelineMinimums) : Bool :=
  i.workersCompAtStatutoryLimits && minimum.employerPerOccurrence ≤ i.employerPerOccurrence &&
    minimum.employerAggregate ≤ i.employerAggregate &&
    minimum.cglPerOccurrence ≤ i.cglPerOccurrence && minimum.cglAggregate ≤ i.cglAggregate &&
    minimum.auto ≤ i.auto

#guard pipelineInsuranceOk printedPipelineMinimums
#guard !pipelineInsuranceOk { printedPipelineMinimums with workersCompAtStatutoryLimits := false }

/-- § 40-234(p): "No deductible shall exceed ten percent of the minimum limits of
liability or one percent of the consolidated net worth ..., whichever is greater." -/
def deductibleOk (minimumLimit netWorth deductible : Cents) : Bool :=
  deductible ≤ max (minimumLimit / 10) (netWorth / 100)

/-- § 40-234(p): self-insurance by "a net worth that exceeds ten times the
aggregate minimum limits", or reserves equal to the minimum limits. -/
def mayselfInsure (reserves netWorth aggregateMinimum : Cents) : Bool :=
  aggregateMinimum ≤ reserves || 10 * aggregateMinimum < netWorth

/-- § 40-234(p): the insurer's notice "not less than 30 days before" a change;
the permittee's notice "within five days" of the aggregate eroding; claims-made
cover extended "at least two years"; limits adjusted "every five years". -/
def insurerNoticeOk (days : Nat) : Bool := 30 ≤ days

/-- § 40-234(q): the events of termination. -/
inductive Event where
  /-- (1) council finds a hazard or interference: 180 days' notice, no cure -/
  | hazard
  /-- (2) the term expires: no cure -/
  | expiry
  | unpaidFees | noInsurance
  /-- (5) required work not begun within 30 days of notice -/
  | workNotDone
  | abandoned | noAcceptance | breach | dissolution
  deriving DecidableEq, Repr

/-- § 40-234(q): events (1) and (2) "may not be cured"; the others allow 30 days. -/
def curable : Event → Bool
  | .hazard | .expiry => false
  | _ => true

/-- § 40-234(q): only (1), (5) and (6) terminate as to the affected pipeline alone. -/
def partialOnly : Event → Bool
  | .hazard | .workNotDone | .abandoned => true
  | _ => false

/-- § 40-234(q): council may terminate after a curable event if the 30 days pass
without cure, unless the permittee "commences efforts to cure ... within 30 days"
"and thereafter prosecutes such efforts with reasonable diligence in the sole
determination of city council until such event of termination is cured". -/
def councilMayTerminate (e : Event) (noticeDay today : Nat)
    (cured effortsBegun diligentSince : Bool) : Bool :=
  !curable e || (noticeDay + 30 < today && !cured && !(effortsBegun && diligentSince))

#guard councilMayTerminate .unpaidFees 0 200 false true false

/-- § 40-234(q)(1): termination for hazard takes effect "after permittee has been
given 180 days' notice", unless an emergency warrants sooner. -/
def hazardTerminationEffective (noticeDay today : Nat) (emergency : Bool) : Bool :=
  emergency || noticeDay + 180 ≤ today

/-- § 40-234(r)(1): a buyer may own before being permitted if (i) the permittee
notifies "within ten days of the transfer of ownership, and (ii) permittee
retains all responsibilities associated with the permit until the city approves
the transfer". -/
def preApprovalOwnershipOk (transferDay noticeDay : Nat) (permitteeRetains : Bool) : Bool :=
  noticeDay ≤ transferDay + 10 && permitteeRetains

#guard !preApprovalOwnershipOk 0 3 false

/-- § 40-234(r)(2), (5): council consent, unless to a permitted affiliate, a
co-owner the permittee still manages for, or a current permit holder.
`lenderPledge`: "A mortgage or other pledge of assets in a bona fide lending
transaction shall not be considered an assignment". -/
inductive Assignee where
  | affiliate | managedCoOwner | currentHolder | lenderPledge | other
  deriving DecidableEq, Repr

def councilConsentNeeded : Assignee → Bool
  | .other => true
  | _ => false

/-- § 40-234(r)(6): "Upon receiving the director's consent to an assignment or, in
the event of an assignment qualifying under subsection (r)(5), upon giving notice
under subsection (r)(5)", the assignor is released. A pledge is no assignment, so
releases nothing. -/
def assignorReleasedLiteral (directorConsent _councilConsent noticeGiven : Bool) :
    Assignee → Bool
  | .other => directorConsent
  | .lenderPledge => false
  | _ => noticeGiven

/-- The reading that ties (r)(6) to (r)(2). -/
def assignorReleasedCouncil (directorConsent councilConsent noticeGiven : Bool) : Assignee → Bool
  | .other => directorConsent && councilConsent
  | .lenderPledge => false
  | _ => noticeGiven

#guard !assignorReleasedLiteral false false false .affiliate
#guard !assignorReleasedCouncil false false false .affiliate
#guard !councilConsentNeeded .lenderPledge

/-! ## 3. Article X: paving assessments on unrestricted homesteads -/

/-- § 40-251(3): "Excess assessment shall mean the amount by which an assessment
on an eligible unrestricted residence homestead property exceeds the assessment
on a similar restricted dwelling." Cents. -/
def excess (assessment restrictedEquivalent : Cents) : Cents := assessment - restrictedEquivalent

/-- § 40-252: the excess "may be reduced and cancelled by one-tenth ... for each
year of occupancy in which the owner has received an exemption". Balance after
`years` qualifying years. **A choice:** the cancelled part is `years` tenths of
the excess, rounded down to the cent, so that ten years cancel all of it. -/
def excessBalance (ex : Cents) (years : Nat) : Cents := ex - ex * min years 10 / 10

/-- § 40-251(1), § 40-253: a property is "eligible" only if "the ordinance closing
the hearing and assessing the benefits has not been adopted at the time of the
effective date of this article"; then occupied by the owner when the initiation
ordinance passed, exempt that year, and proof each year. -/
def eligibleForReduction (assessedByEffectiveDate occupiedAtInitiation exemptThatYear
    annualProof : Bool) : Bool :=
  !assessedByEffectiveDate && occupiedAtInitiation && exemptThatYear && annualProof

#guard !eligibleForReduction true true true true
#guard eligibleForReduction false true true true

/-- § 40-254: the equivalent assessment is owed regardless; if the exemption ends
first, the remaining excess becomes a personal obligation. -/
def owed (equivalent ex : Cents) (years : Nat) (exemptionLost : Bool) : Cents :=
  equivalent + (if exemptionLost then excessBalance ex years else 0)

/-- § 40-255: a release issues once the equivalent is paid and the excess is
cancelled or paid. -/
def releaseDue (equivalentPaid : Bool) (excessLeft : Cents) (excessPaid : Bool) : Bool :=
  equivalentPaid && (excessLeft == 0 || excessPaid)

/-! ## 4. Statements and proofs -/

/-- § 40-200: a landholder may not seek a shelter on land that does not abut its own. -/
example : shelterPermitIssuable (.landholder false) true true = false := by decide

/-- § 40-200(d): revoked on day 11 after receipt; removable on day 11 after
revocation if no appeal. -/
example : shelterRevoked 0 10 false = false ∧ shelterRevoked 0 11 false = true := by decide
example : cityMayRemoveShelter 0 10 false = false ∧ cityMayRemoveShelter 0 11 false = true := by decide

/-- § 40-200(f)(4): a franchisee's permit ends with a franchise that ends in year
three, though the ten years have not run. -/
example : shelterPermitInForce (date 2027 1 1) (date 2030 1 1) (date 2031 1 1) true = false ∧
    shelterPermitInForce (date 2027 1 1) (date 2030 1 1) (date 2031 1 1) false = true := by decide

/-- Ten calendar years, not 3,650 days. -/
example : shelterPermitInForce (date 2027 1 1) (date 2027 1 1) (date 2036 12 31) false = true ∧
    shelterPermitInForce (date 2027 1 1) (date 2027 1 1) (date 2037 1 1) false = false := by decide

/-- § 40-228: $5,000 of damage is not an emergency; $5,001 is. -/
example : isEmergency { thirdPartyDamage := dollars 5_000 } = false ∧
    isEmergency { thirdPartyDamage := dollars 5_001 } = true := by decide

/-- § 40-229(b): notice on Monday 1 March 2027; the 15th business day is 22 March.
No fine through it; 14 days later (10 of them business days), up to $14,000. -/
example : pipelineMaxFine noHolidays (date 2027 3 1) (date 2027 3 22) true = 0 ∧
    pipelineMaxFine noHolidays (date 2027 3 1) (date 2027 4 5) true = dollars 14_000 := by decide

/-- § 40-229(b) against Local Government Code § 54.001(b): $1,000 is over the
general ceiling and within the fire-safety-or-health ceiling. -/
theorem pipeline_fine_needs_category :
    stateCap .ordinary < dollars 1_000 ∧ dollars 1_000 ≤ stateCap .fireSafety ∧
    dollars 1_000 ≤ stateCap .publicHealthSanitation := by decide

/-- § 40-230: a charge under other law replaces the § 40-234(f) fee, even when lower. -/
example : pipelineCharge 1_000_00 (some 600_00) = 600_00 ∧ pipelineCharge 1_000_00 none = 1_000_00 := by
  decide

/-- § 40-234(c)(1): 4,999 parallel feet the director may approve; 5,000 he may not
without council. -/
example : directorMayApproveNewLine false 4_999 false false = true ∧
    directorMayApproveNewLine false 5_000 false false = false := by decide

/-- § 40-234(o): the carve-out needs both conditions; 50 percent city fault is not enough. -/
example : mustIndemnify true 50 = true ∧ mustIndemnify true 51 = false ∧
    mustIndemnify false 100 = true := by decide

/-- § 40-234(p): with $10 million minimum aggregate, a deductible of $1 million
is allowed for any permittee; a $2 million deductible needs $200 million net worth. -/
example : deductibleOk (dollars 10_000_000) 0 (dollars 1_000_000) = true ∧
    deductibleOk (dollars 10_000_000) (dollars 199_999_999) (dollars 2_000_000) = false ∧
    deductibleOk (dollars 10_000_000) (dollars 200_000_000) (dollars 2_000_000) = true := by decide

/-- § 40-234(p): net worth of exactly ten times the aggregate does not qualify;
"exceeds" needs more. -/
example : mayselfInsure 0 (dollars 130_000_000) (dollars 13_000_000) = false ∧
    mayselfInsure 0 (dollars 130_000_001) (dollars 13_000_000) = true := by decide

/-- § 40-234(q): a hazard finding cannot be cured; unpaid fees can, within 30 days. -/
theorem hazard_not_curable : curable .hazard = false ∧ curable .unpaidFees = true ∧
    councilMayTerminate .unpaidFees 0 30 false false false = false ∧
    councilMayTerminate .unpaidFees 0 31 false false false = true ∧
    councilMayTerminate .unpaidFees 0 31 false true true = false := by decide

/-- § 40-234(q)(1): the hazard termination waits 180 days, absent an emergency. -/
example : hazardTerminationEffective 0 179 false = false ∧
    hazardTerminationEffective 0 180 false = true ∧ hazardTerminationEffective 0 1 true = true := by
  decide

/-- § 40-234(m), (q)(7): without acceptance the permit never takes effect, so
termination under (q)(7) ends a permit that never began. -/
theorem unaccepted_permit_never_effective :
    permitEffective false = false ∧ curable .noAcceptance = true := by decide

/-- § 40-234(r)(2) and (r)(6): read literally, a director's consent without the
council's releases the assignor; read with (r)(2), it does not. -/
theorem assignment_consent_two_bodies :
    assignorReleasedLiteral true false false .other = true ∧
    assignorReleasedCouncil true false false .other = false ∧
    assignorReleasedLiteral false false true .affiliate = true := by decide

/-- § 40-252: a $3,000 excess falls by $300 a year: $1,500 after five years,
nothing after ten, and still nothing after twelve. -/
example : excessBalance 3_000_00 5 = 1_500_00 ∧ excessBalance 3_000_00 10 = 0 ∧
    excessBalance 3_000_00 12 = 0 := by decide

/-- § 40-252: ten tenths are the whole: ten qualifying years cancel any excess. -/
theorem ten_years_cancel_excess (ex : Nat) : excessBalance ex 10 = 0 := by
  show ex - ex * min 10 10 / 10 = 0
  rw [show min 10 10 = 10 from rfl]
  omega

/-- The balance never grows with another qualifying year. -/
theorem excess_balance_falls (ex y : Nat) : excessBalance ex (y + 1) ≤ excessBalance ex y := by
  unfold excessBalance
  have : ex * min y 10 / 10 ≤ ex * min (y + 1) 10 / 10 :=
    Nat.div_le_div_right (Nat.mul_le_mul_left _ (by omega))
  exact Nat.sub_le_sub_left this ex

/-- § 40-254: an owner who loses the exemption after four years owes the
equivalent plus six-tenths of the excess. -/
example : owed 2_000_00 3_000_00 4 true = 3_800_00 ∧ owed 2_000_00 3_000_00 4 false = 2_000_00 := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

def pipelineFineCategory : OpenQuestion where
  sections := [(.LG, "54.001"), (.LG, "54.012"), (.LG, "54.017")]
  question := "Houston Code § 40-229(b): does an ordinance regulating pipelines in streets \
    govern 'fire safety' or 'public health and sanitation' under Local Government Code \
    § 54.001(b)(1), so that a fine of up to $1,000 a day is within the ceiling on a \
    'fine or penalty'; or may it be recovered as a civil penalty under §§ 54.012 and \
    54.017, which allow $1,000 a day?"
  assumed := "Not decided; `pipeline_fine_needs_category` shows that under § 54.001(b) \
    the fine is valid only in the $2,000 category."

def shelterRemovalPendingAppeal : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 40-200(d)(2): may the city remove a shelter after the \
    ten-day appeal period while a timely revocation appeal is still undecided?"
  assumed := "No: removal waits for the council to uphold the revocation."

def assignmentConsent : OpenQuestion where
  sections := [(.TX, "182.025")]
  question := "Houston Code § 40-234(r)(2), (r)(6): is an assigning permittee released \
    on the director's consent alone, or only after the council consents?"
  assumed := "Both readings are modelled (`assignorReleasedLiteral`, \
    `assignorReleasedCouncil`)."

theorem pipelineFineCategory_settled : Settled pipelineFineCategory := sorry
theorem assignmentConsent_settled : Settled assignmentConsent := sorry
theorem shelterRemovalPendingAppeal_settled : Settled shelterRemovalPendingAppeal := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch40PipelinesPaving
