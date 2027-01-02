import TxLaw.Rules.Core

/-!
# Government Code §§ 312.002, 312.005, 2001.001, 2001.058, 2001.175: words, intent, and administrative review

From the official text, current through the 89th Legislature, 2nd Called
Session (2025).

**Modelled.**

* § 312.002 with § 312.001: ordinary meaning, and the expert meaning of a word
  of a trade, subject matter or art, in civil statutes.
* § 312.005: the court's duty to attempt to ascertain legislative intent and to
  consider the old law, the evil and the remedy.
* § 2001.001: the three stated purposes of the Administrative Procedure Act.
* § 2001.058(a)-(f): hearings by an administrative law judge of the State
  Office of Administrative Hearings (SOAH): what the agency may and may not do,
  dismissal on default (d-1), when the agency may change a finding, conclusion
  or order (e), the fee-award exception (e-1), and occupational licensing
  cases in which the judge renders the final decision (f).
* § 2001.175(a)-(e): procedure on judicial review other than by trial de novo:
  the agency record, its cost, additional evidence, the record as an exhibit,
  and the bar on a jury and on outside evidence. With § 2001.177(a) (a rule on
  record costs) and § 2001.1775 (no change by the agency during review).

**Effective dates.** § 2001.058(d-1) "applies only to a hearing conducted by
the State Office of Administrative Hearings on or after September 1, 2015"
(H.B. 2154, 84th Leg., § 27(a)). Subsection (e-1) applies "only to a claim
filed or regulatory action taken on or after" September 1, 2019 (S.B. 27, 86th
Leg., §§ 7-8). The other subsections are modelled in their current form only.

**Not modelled.** The scope of review: § 2001.174 (substantial evidence) and
§ 2001.1721 (questions of law de novo, from September 1, 2025). Filing and
finality (§§ 2001.144, 2001.146, 2001.176). Trial de novo (§ 2001.173). The
award of fees itself (§ 2001.903). Statutes for a particular agency that
narrow or replace § 2001.058(e). Whether a statement is a finding of fact or a
conclusion of law, and whether a determination under (e) is right (inputs).
The rest of ch. 312, including the definitions of § 312.011; the Code
Construction Act (ch. 311), which reads codes, except § 311.014 for the one
period of days here. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.CodeConstructionAndAdministrativeReview

open TxLaw.Rules

/-! ## §§ 312.001-312.002: meaning of words -/

/-- A word as a statute uses it. -/
structure WordUse where
  /-- § 312.001: "This subchapter applies to the construction of all civil
  statutes." -/
  civilStatute : Bool := true
  /-- § 312.002(b): "connected with" a particular trade or subject matter. -/
  connectedWithTradeOrSubject : Bool := false
  /-- § 312.002(b): "and used with reference to" it. -/
  usedWithReferenceToIt : Bool := false
  /-- § 312.002(b): "or is used as a word of art". -/
  usedAsWordOfArt : Bool := false
  /-- The statute itself assigns the word a meaning (`CaseLaw.definedWords`). -/
  statuteAssignsMeaning : Bool := false
  deriving DecidableEq, Repr

inductive Meaning where
  /-- (a): "their ordinary meaning". -/
  | ordinary
  /-- (b): "the meaning given by experts in the particular trade, subject
  matter, or art". -/
  | expert
  /-- The meaning the statute assigns. -/
  | statutory
  deriving DecidableEq, Repr

/-- § 312.002(b): "If a word is connected with and used with reference to a
particular trade or subject matter or is used as a word of art". -/
def s312_002b (w : WordUse) : Bool :=
  (w.connectedWithTradeOrSubject && w.usedWithReferenceToIt) || w.usedAsWordOfArt

/-- § 312.002(a): "Except as provided by Subsection (b), words shall be given
their ordinary meaning." -/
def s312_002a (w : WordUse) : Bool := !s312_002b w

/-- The meaning a word gets; `none` where the subchapter does not apply
(§ 312.001). A statute's own definition comes first: `CaseLaw.definedWords_ruling`. -/
def meaning (w : WordUse) : Option Meaning :=
  if !w.civilStatute then none
  else if w.statuteAssignsMeaning then some .statutory
  else if s312_002b w then some .expert
  else some .ordinary

example : meaning {} = some .ordinary := by decide
example : meaning { usedAsWordOfArt := true } = some .expert := by decide
example : meaning { connectedWithTradeOrSubject := true, usedWithReferenceToIt := true }
    = some .expert := by decide
-- Connected with a trade but not used with reference to it: ordinary.
example : meaning { connectedWithTradeOrSubject := true } = some .ordinary := by decide
example : meaning { statuteAssignsMeaning := true, usedAsWordOfArt := true }
    = some .statutory := by decide
example : meaning { civilStatute := false } = none := by decide

/-! ## § 312.005: legislative intent -/

/-- "the old law, the evil, and the remedy". -/
inductive IntentMatter where
  | oldLaw | evil | remedy
  deriving DecidableEq, Repr

/-- "a court shall diligently attempt to ascertain legislative intent": the
duty is to attempt, in interpreting a civil statute (§ 312.001). -/
def s312_005_mustAttempt (civilStatute : Bool) : Bool := civilStatute

/-- "and shall consider at all times the old law, the evil, and the remedy."
A choice: "at all times" includes a text that is not ambiguous, so
`textAmbiguous` changes nothing (`CaseLaw.intentWhenUnambiguous`). -/
def s312_005_mustConsider (civilStatute _textAmbiguous : Bool) : List IntentMatter :=
  if civilStatute then [.oldLaw, .evil, .remedy] else []

example : s312_005_mustConsider true false = [.oldLaw, .evil, .remedy] := by decide
example : s312_005_mustConsider false true = [] := by decide
example : s312_005_mustAttempt true = true := by decide

/-! ## § 2001.001: purpose -/

/-- "It is the public policy of the state through this chapter to:". -/
inductive Purpose where
  /-- (1) "provide minimum standards of uniform practice and procedure for
  state agencies". -/
  | minimumStandards
  /-- (2) "provide for public participation in the rulemaking process". -/
  | publicParticipationInRulemaking
  /-- (3) "restate the law of judicial review of state agency action". -/
  | restateJudicialReview
  deriving DecidableEq, Repr

/-- § 2001.001(1)-(3), all three together. A statement of policy: it decides no
case by itself. -/
def s001 : List Purpose :=
  [.minimumStandards, .publicParticipationInRulemaking, .restateJudicialReview]

#guard s001.length == 3

/-! ## § 2001.058(a)-(d): the judge and the agency

§ 2001.058(a): "This section applies only to an administrative law judge
employed by the State Office of Administrative Hearings." Each function below
returns `none`, or `false`, for another presiding officer. -/

/-- Something an agency does toward the judge in a contested case. -/
inductive AgencyStep where
  /-- (b): "supervise the administrative law judge". -/
  | supervise
  /-- (c): give the judge "a written statement of applicable rules or
  policies". -/
  | provideStatement
  /-- (d): influence "by proper evidence". -/
  | properEvidence
  /-- (d): or by "legal argument". -/
  | legalArgument
  /-- (d): any other attempt to influence "the finding of facts or the
  administrative law judge's application of the law". -/
  | otherInfluence
  deriving DecidableEq, Repr

/-- § 2001.058(b)-(d): may the agency do it? (b) "the state agency deciding the
case may not supervise the administrative law judge"; (d) "may not attempt to
influence ... except by proper evidence and legal argument." -/
def s058_agencyMay (soah : Bool) (s : AgencyStep) : Option Bool :=
  if !soah then none else some <| match s with
    | .supervise => false
    | .provideStatement => true
    | .properEvidence => true
    | .legalArgument => true
    | .otherInfluence => false

/-- § 2001.058(b): "shall consider applicable agency rules or policies in
conducting the hearing". -/
def s058b_judgeMustConsider (soah applicableRuleOrPolicy : Bool) : Bool :=
  soah && applicableRuleOrPolicy

/-- § 2001.058(c): "A state agency shall provide the administrative law judge
with a written statement of applicable rules or policies." -/
def s058c_agencyMustProvide (soah : Bool) : Bool := soah

#guard s058_agencyMay true .supervise == some false
#guard s058_agencyMay true .legalArgument == some true
#guard s058_agencyMay true .otherInfluence == some false
#guard s058_agencyMay false .supervise == none
#guard s058b_judgeMustConsider true true

/-! ## § 2001.058(f): occupational licensing, final decision by the judge -/

/-- How the case was disposed of (compare § 2001.056). -/
inductive Disposition where
  | stipulation | agreedSettlement | consentOrder
  /-- § 2001.056(4). Not one of the three (f) leaves out. -/
  | default
  /-- Decided, not disposed of informally. -/
  | notInformal
  deriving DecidableEq, Repr

structure LicenseCase where
  /-- (a): the judge is employed by SOAH. -/
  soahJudge : Bool := true
  /-- (f): "A state agency by rule may provide" that the judge renders the
  final decision. -/
  agencyAdoptedRule : Bool := false
  /-- (f): the case "concerns licensing in relation to an occupational
  license". -/
  concernsOccupationalLicensing : Bool := false
  disposition : Disposition := .notInformal
  deriving DecidableEq, Repr

/-- § 2001.058(f): the case is one covered by the rule, and "the administrative
law judge shall render the final decision". It must not be "disposed of by
stipulation, agreed settlement, or consent order". -/
def s058f_covers (c : LicenseCase) : Bool :=
  c.soahJudge && c.agencyAdoptedRule && c.concernsOccupationalLicensing &&
    !(c.disposition == .stipulation || c.disposition == .agreedSettlement ||
      c.disposition == .consentOrder)

def licenseRuleCase : LicenseCase :=
  { agencyAdoptedRule := true, concernsOccupationalLicensing := true }

#guard s058f_covers licenseRuleCase
#guard !s058f_covers { licenseRuleCase with disposition := .consentOrder }
#guard s058f_covers { licenseRuleCase with disposition := .default }
#guard !s058f_covers { licenseRuleCase with agencyAdoptedRule := false }
#guard !s058f_covers { licenseRuleCase with soahJudge := false }

/-- The facts of (f)(1)'s deadline. -/
structure DecisionClock where
  /-- "the date on which the hearing is finally closed". -/
  hearingClosed : Day
  /-- "the date by which the judge has ordered all briefs, reply briefs, and
  other posthearing documents to be filed", if the judge ordered any. -/
  filingsDue : Option Day := none
  /-- A later day the decision is put off to. -/
  extendedTo : Option Day := none
  /-- (f)(1): consent "of all parties, including the occupational licensing
  agency". -/
  agencyConsents : Bool := false
  otherPartiesConsent : List Bool := []
  deriving DecidableEq, Repr

/-- (f)(1): "the latter of" the two dates. -/
def s058f1_start (k : DecisionClock) : Day :=
  match k.filingsDue with
  | some b => k.hearingClosed.later b
  | none => k.hearingClosed

/-- (f)(1): "not later than the 60th day after" it, extended past a Saturday,
Sunday or legal holiday (§ 311.014(b)). -/
def s058f1_unextended (holiday : Holidays) (k : DecisionClock) : Day :=
  ((s058f1_start k).plus 60).rollPast fun d => !isBusinessDay holiday d

/-- (f)(1): "the 60-day period may be extended only with the consent of all
parties, including the occupational licensing agency". One entry for each party
besides the agency; a contested case has at least one, so an empty list shows no
consent. -/
def s058f1_mayExtend (k : DecisionClock) : Bool :=
  k.agencyConsents && !k.otherPartiesConsent.isEmpty && k.otherPartiesConsent.all id

/-- The last day to render the decision. An extended period that ends on a
Saturday, Sunday or legal holiday runs on too (§ 311.014(b): "the last day of
any period"). -/
def s058f1_due (holiday : Holidays) (k : DecisionClock) : Day :=
  match k.extendedTo with
  | some e =>
      if s058f1_mayExtend k then
        ((s058f1_unextended holiday k).later e).rollPast fun d => !isBusinessDay holiday d
      else s058f1_unextended holiday k
  | none => s058f1_unextended holiday k

def s058f1_timely (holiday : Holidays) (k : DecisionClock) (rendered : Day) : Bool :=
  rendered ≤ s058f1_due holiday k

def exampleClock : DecisionClock :=
  { hearingClosed := date 2026 3 2, filingsDue := some (date 2026 4 1) }

-- 60 days after 1 April 2026 is Sunday 31 May: the period runs to Monday 1 June.
#guard s058f1_due noHolidays exampleClock == date 2026 6 1
#guard s058f1_timely noHolidays exampleClock (date 2026 6 1)
#guard !s058f1_timely noHolidays exampleClock (date 2026 6 2)
-- One party withholds consent: no extension.
#guard s058f1_due noHolidays { exampleClock with
  extendedTo := some (date 2026 8 3), agencyConsents := true,
  otherPartiesConsent := [true, false] } == date 2026 6 1
#guard s058f1_due noHolidays { exampleClock with
  extendedTo := some (date 2026 8 3), agencyConsents := true,
  otherPartiesConsent := [true] } == date 2026 8 3
-- Extended to Saturday 1 August: the period runs to Monday the 3rd.
#guard s058f1_due noHolidays { exampleClock with
  extendedTo := some (date 2026 8 1), agencyConsents := true,
  otherPartiesConsent := [true] } == date 2026 8 3
-- The agency's consent alone is not that of all parties.
#guard !s058f1_mayExtend { exampleClock with
  extendedTo := some (date 2026 8 3), agencyConsents := true }

/-- (f)(2): the judge "shall include in the findings of fact and conclusions of
law a determination whether the license at issue is primarily a license to
engage in an occupation". -/
def s058f2_mustDetermine (c : LicenseCase) : Bool := s058f_covers c

inductive Office where
  | soah
  /-- The agency the case came from. -/
  | referringAgency
  deriving DecidableEq, Repr

/-- (f)(3): where a motion for rehearing or a reply is filed under § 2001.146,
and who acts on it or extends a time period. -/
def s058f3_rehearingOffice (c : LicenseCase) : Office :=
  if s058f_covers c then .soah else .referringAgency

/-- (f)(4): who sends the decision, or an order on rehearing, to "the parties,
including the occupational licensing agency". -/
def s058f4_sender (c : LicenseCase) : Office :=
  if s058f_covers c then .soah else .referringAgency

/-- (f)(5): "the occupational licensing agency and any other party to the
contested case is entitled to obtain judicial review of the final decision in
accordance with this chapter". `false` means (f)(5) gives nothing, not that no
other provision does. -/
def s058f5_entitled (c : LicenseCase) (partyToTheCase : Bool) : Bool :=
  s058f_covers c && partyToTheCase

#guard s058f2_mustDetermine licenseRuleCase
#guard s058f3_rehearingOffice licenseRuleCase == .soah
#guard s058f4_sender {} == .referringAgency
#guard s058f5_entitled licenseRuleCase true

/-! ## § 2001.058(d-1): default -/

/-- (d-1) applies to a hearing conducted "on or after September 1, 2015". -/
def d1Effective : Day := date 2015 9 1

structure DefaultFacts where
  soah : Bool := true
  /-- The day of the hearing SOAH conducted. -/
  hearingDay : Day
  /-- "a finding that a party to a contested case has defaulted under the rules
  of the State Office of Administrative Hearings". -/
  defaultFound : Bool
  license : LicenseCase := {}
  /-- The judge is authorized by some other law to render a final decision. -/
  otherwiseAuthorizedFinal : Bool := false
  /-- The judge has dismissed the case from SOAH's docket and remanded it to the
  referring agency. Dismissal is the judge's choice ("may dismiss"). -/
  dismissedAndRemanded : Bool := false
  deriving DecidableEq, Repr

/-- (d-1), last sentence: "a contested case in which the administrative law
judge is authorized to render a final decision", under (f) or otherwise. -/
def judgeMayRenderFinal (f : DefaultFacts) : Bool :=
  s058f_covers f.license || f.otherwiseAuthorizedFinal

/-- (d-1): the judge "may dismiss the case from the docket of the State Office
of Administrative Hearings and remand it to the referring agency for informal
disposition under Section 2001.056." -/
def s058d1_mayDismissAndRemand (f : DefaultFacts) : Bool :=
  f.soah && d1Effective ≤ f.hearingDay && f.defaultFound && !judgeMayRenderFinal f

inductive DefaultRules where
  /-- "its own rules". -/
  | agencyOwn
  /-- "the procedural rules of the State Office of Administrative Hearings
  relating to default proceedings". -/
  | soahDefault
  | other
  deriving DecidableEq, Repr

/-- (d-1): "After the case is dismissed and remanded, the agency may informally
dispose of the case by applying" those rules. -/
def s058d1_mayDisposeUnder (f : DefaultFacts) (r : DefaultRules) : Bool :=
  s058d1_mayDismissAndRemand f && f.dismissedAndRemanded &&
    (r == .agencyOwn || r == .soahDefault)

def defaulted : DefaultFacts := { hearingDay := date 2026 2 10, defaultFound := true }

#guard s058d1_mayDismissAndRemand defaulted
#guard s058d1_mayDismissAndRemand { defaulted with hearingDay := date 2015 9 1 }
#guard !s058d1_mayDismissAndRemand { defaulted with hearingDay := date 2015 8 31 }
#guard !s058d1_mayDismissAndRemand { defaulted with license := licenseRuleCase }
-- Still on SOAH's docket: nothing for the agency to dispose of yet.
#guard !s058d1_mayDisposeUnder defaulted .agencyOwn
#guard s058d1_mayDisposeUnder { defaulted with dismissedAndRemanded := true } .soahDefault
#guard !s058d1_mayDisposeUnder { defaulted with dismissedAndRemanded := true } .other

/-! ## § 2001.058(e) and (e-1): changing the judge's decision -/

/-- (e)(1): what the judge "did not properly apply or interpret". -/
inductive Basis where
  | applicableLaw
  | agencyRules
  /-- A written policy; (1) counts only those "provided under Subsection
  (c)". -/
  | writtenPolicy (providedUnderC : Bool)
  | priorAdministrativeDecision
  deriving DecidableEq, Repr

def Basis.counts : Basis → Bool
  | .writtenPolicy provided => provided
  | _ => true

/-- (e)(2): "a prior administrative decision". -/
structure PriorDecision where
  /-- "on which the administrative law judge relied". -/
  judgeReliedOnIt : Bool
  /-- "is incorrect". -/
  incorrect : Bool
  /-- "or should be changed". -/
  shouldBeChanged : Bool
  deriving DecidableEq, Repr

/-- What "the agency determines". -/
structure Determination where
  /-- (1): each thing it determines the judge did not properly apply or
  interpret. -/
  misapplied : List Basis := []
  /-- (2). -/
  prior : Option PriorDecision := none
  /-- (3): "that a technical error in a finding of fact should be changed". -/
  technicalErrorShouldChange : Bool := false
  deriving DecidableEq, Repr

def s058e1 (d : Determination) : Bool := d.misapplied.any Basis.counts

def s058e2 (d : Determination) : Bool :=
  d.prior.any fun p => p.judgeReliedOnIt && (p.incorrect || p.shouldBeChanged)

def s058e3 (d : Determination) : Bool := d.technicalErrorShouldChange

/-- (e): what the agency may do "only if" it makes a determination. -/
inductive Change where
  | findingOfFact
  | conclusionOfLaw
  | vacateOrder
  | modifyOrder
  deriving DecidableEq, Repr

/-- (e-1) applies to a regulatory action taken on or after September 1, 2019. -/
def e1Effective : Day := date 2019 9 1

structure AgencyReview where
  soah : Bool := true
  license : LicenseCase := {}
  determination : Determination := {}
  /-- (e-1): the order "awards attorney's fees and costs under Section
  2001.903". -/
  orderAwardsFees : Bool := false
  /-- The day the agency took the regulatory action. -/
  regulatoryActionDay : Day := date 2026 1 5
  deriving DecidableEq, Repr

/-- (e-1): "Notwithstanding Subsection (e), a state agency may not vacate or
modify an order" that awards those fees. A choice: the bar reaches the two acts
it names, not changes to findings or conclusions (`CaseLaw.feeOrderFindings`). -/
def s058e1Bar (r : AgencyReview) (k : Change) : Bool :=
  r.orderAwardsFees && e1Effective ≤ r.regulatoryActionDay &&
    (k == .vacateOrder || k == .modifyOrder)

/-- (e): a determination that opens the change. A choice: (1) and (2) open any
of the four acts; (3), a determination "that a technical error in a finding of
fact should be changed", opens only a change to a finding of fact
(`CaseLaw.technicalErrorReach`). -/
def s058e_ground (d : Determination) (k : Change) : Bool :=
  s058e1 d || s058e2 d || (s058e3 d && k == .findingOfFact)

/-- (e) with (a), (e-1) and (f): may the agency do it? `none` where § 2001.058
does not apply. A choice: where the judge "shall render the final decision"
under (f), the agency has no power under (e) to change it
(`CaseLaw.finalDecisionCases`). `true` means this section does not forbid it;
another statute may. -/
def s058e_may (r : AgencyReview) (k : Change) : Option Bool :=
  if !r.soah then none
  else some (!s058f_covers r.license && !s058e1Bar r k && s058e_ground r.determination k)

/-- The writing (e) asks for. -/
structure Explanation where
  inWriting : Bool
  /-- "the specific reason". -/
  specificReason : Bool
  /-- "and legal basis". -/
  legalBasis : Bool
  deriving DecidableEq, Repr

/-- (e), last sentence: "The agency shall state in writing the specific reason
and legal basis for a change made under this subsection." A choice: vacating or
modifying an order is "a change" too (`CaseLaw.reasonForVacatur`). -/
def s058e_explained (x : Explanation) : Bool :=
  x.inWriting && x.specificReason && x.legalBasis

def s058e_complies (r : AgencyReview) (k : Change) (x : Explanation) : Option Bool :=
  (s058e_may r k).map (· && s058e_explained x)

def lawMisread : AgencyReview := { determination := { misapplied := [.applicableLaw] } }
def typo : AgencyReview := { determination := { technicalErrorShouldChange := true } }
def full : Explanation := { inWriting := true, specificReason := true, legalBasis := true }

#guard s058e_may lawMisread .conclusionOfLaw == some true
#guard s058e_may lawMisread .vacateOrder == some true
#guard s058e_may {} .findingOfFact == some false
#guard s058e_may typo .findingOfFact == some true
#guard s058e_may typo .conclusionOfLaw == some false
-- A policy never given to the judge under (c) does not count.
#guard s058e_may { determination := { misapplied := [.writtenPolicy false] } }
  .conclusionOfLaw == some false
-- A decision the judge did not rely on does not count, wrong or not.
#guard s058e_may { determination := { prior := some ⟨false, true, true⟩ } }
  .conclusionOfLaw == some false
#guard s058e_may { determination := { prior := some ⟨true, false, true⟩ } }
  .conclusionOfLaw == some true
#guard s058e_may { lawMisread with orderAwardsFees := true } .modifyOrder == some false
-- The regulatory action came before (e-1).
#guard s058e_may { lawMisread with
  orderAwardsFees := true, regulatoryActionDay := date 2019 8 31 } .modifyOrder == some true
#guard s058e_may { lawMisread with license := licenseRuleCase } .conclusionOfLaw == some false
#guard s058e_complies lawMisread .modifyOrder full == some true
#guard s058e_complies lawMisread .modifyOrder { full with legalBasis := false } == some false
#guard s058e_may { lawMisread with soah := false } .modifyOrder == none

/-! ## § 2001.175(a): when these procedures apply -/

/-- "the manner of review authorized by law for the decision". -/
inductive Manner where
  | trialDeNovo
  | substantialEvidence
  /-- The law does not define the scope of review. -/
  | undefinedScope
  | otherThanDeNovo
  deriving DecidableEq, Repr

/-- § 2001.175(a): "if the manner of review ... is other than by trial de
novo." The heading's narrower words do not limit this. -/
def s175a (m : Manner) : Bool := m != .trialDeNovo

#guard s175a .substantialEvidence
#guard s175a .otherThanDeNovo
#guard !s175a .trialDeNovo

/-! ## § 2001.175(b): the agency record -/

/-- (b): "within the time permitted for filing an answer or within additional
time allowed by the court". The day the answer is due is an input: the rules of
civil procedure set it. -/
def s175b_due (answerDue : Day) (courtAllows : Option Day) : Day :=
  match courtAllows with
  | some c => answerDue.later c
  | none => answerDue

inductive RecordForm where
  | original
  | certifiedCopy
  | uncertifiedCopy
  deriving DecidableEq, Repr

/-- (b): "The record may be shortened by stipulation of all parties to the
review proceedings." One entry per party. -/
def s175b_mayShorten (partiesStipulate : List Bool) : Bool :=
  !partiesStipulate.isEmpty && partiesStipulate.all id

structure Transmittal where
  /-- "After service of the petition on a state agency". -/
  served : Day
  sent : Day
  answerDue : Day
  courtAllows : Option Day := none
  form : RecordForm
  /-- "The record shall be filed with the clerk of the court." -/
  filedWithClerk : Bool
  entireRecord : Bool
  /-- For a shortened record, which parties stipulated to it. -/
  partiesStipulate : List Bool := []
  deriving DecidableEq, Repr

def s175b_inTime (t : Transmittal) : Bool :=
  t.served ≤ t.sent && t.sent ≤ s175b_due t.answerDue t.courtAllows

/-- (b): did the agency do what it "shall"? -/
def s175b_complies (t : Transmittal) : Bool :=
  s175b_inTime t && (t.form == .original || t.form == .certifiedCopy) && t.filedWithClerk &&
    (t.entireRecord || s175b_mayShorten t.partiesStipulate)

def sentRecord : Transmittal :=
  { served := date 2026 3 2, sent := date 2026 3 23, answerDue := date 2026 3 23
    form := .certifiedCopy, filedWithClerk := true, entireRecord := true }

#guard s175b_complies sentRecord
#guard !s175b_complies { sentRecord with sent := date 2026 3 24 }
#guard s175b_complies { sentRecord with
  sent := date 2026 3 24, courtAllows := some (date 2026 4 22) }
#guard !s175b_complies { sentRecord with form := .uncertifiedCopy }
#guard s175b_complies { sentRecord with entireRecord := false, partiesStipulate := [true, true] }
#guard !s175b_complies { sentRecord with entireRecord := false, partiesStipulate := [true, false] }

/-- § 2001.177(a): what a rule of the agency makes "a party who appeals" pay of
the cost of preparing the record. -/
inductive CostShare where
  | none
  | part
  | all
  deriving DecidableEq, Repr

structure ReviewParty where
  agreesToLimit : Bool
  refusalUnreasonable : Bool
  rule2001_177 : CostShare := .none
  deriving DecidableEq, Repr

/-- (b): "The court may assess additional costs against a party who
unreasonably refuses to stipulate to limit the record, unless the party is
subject to a rule adopted under Section 2001.177 requiring payment of all costs
of record preparation." -/
def s175b_mayAssessExtraCosts (p : ReviewParty) : Bool :=
  !p.agreesToLimit && p.refusalUnreasonable && p.rule2001_177 != .all

#guard s175b_mayAssessExtraCosts { agreesToLimit := false, refusalUnreasonable := true }
#guard s175b_mayAssessExtraCosts
  { agreesToLimit := false, refusalUnreasonable := true, rule2001_177 := .part }
#guard !s175b_mayAssessExtraCosts
  { agreesToLimit := false, refusalUnreasonable := true, rule2001_177 := .all }
#guard !s175b_mayAssessExtraCosts { agreesToLimit := false, refusalUnreasonable := false }

/-! ## § 2001.175(c): additional evidence -/

structure EvidenceRequest where
  /-- "A party may apply to the court to present additional evidence." -/
  applied : Bool
  /-- "the additional evidence is material". -/
  material : Bool
  /-- "there were good reasons for the failure to present it in the proceeding
  before the state agency". -/
  goodReasons : Bool
  deriving DecidableEq, Repr

/-- (c): the court "may order that the additional evidence be taken before the
agency on conditions determined by the court". Permission, not a duty. -/
def s175c_mayOrder (q : EvidenceRequest) : Bool := q.applied && q.material && q.goodReasons

inductive Taker where
  | agency
  | reviewingCourt
  deriving DecidableEq, Repr

/-- (c): the evidence is taken "before the agency", not by the court. -/
def s175c_takenBefore : Taker := .agency

/-- What the agency files with the reviewing court. -/
inductive Filing where
  | additionalEvidence
  | changes
  | newFindings
  | newDecision
  deriving DecidableEq, Repr

/-- (c): the agency "shall file the additional evidence and any changes, new
findings, or decisions with the reviewing court." The evidence is filed whether
or not anything changes. -/
def s175c_mustFile (changes newFindings newDecision : Bool) : List Filing :=
  [.additionalEvidence] ++ (if changes then [.changes] else []) ++
    (if newFindings then [.newFindings] else []) ++ (if newDecision then [.newDecision] else [])

/-- § 2001.1775: "Except as provided by Section 2001.175(c), an agency may not
modify its findings or decision in a contested case after proceedings for
judicial review of the case have been instituted under Section 2001.176 and
during the time that the case is under judicial review." (c): "The agency may
change its findings and decision by reason of the additional evidence". -/
def s1775_mayModify (reviewInstituted underReview : Bool)
    (orderedUnderC byReasonOfThatEvidence : Bool) : Bool :=
  !(reviewInstituted && underReview) || (orderedUnderC && byReasonOfThatEvidence)

#guard s175c_mayOrder ⟨true, true, true⟩
#guard !s175c_mayOrder ⟨true, true, false⟩
#guard !s175c_mayOrder ⟨true, false, true⟩
#guard s175c_mustFile false false false == [.additionalEvidence]
#guard !s1775_mayModify true true false false
#guard s1775_mayModify true true true true
#guard !s1775_mayModify true true true false
#guard s1775_mayModify false false false false

/-! ## § 2001.175(d): the record as an exhibit -/

structure Exhibit where
  offered : Bool
  admitted : Bool
  filedWithClerk : Bool := true
  /-- Both sides argued from the record and the court decided on it. -/
  reliedOnAsInEvidence : Bool := false
  /-- A party objected that the record was not in evidence. -/
  objected : Bool := false
  deriving DecidableEq, Repr

/-- (d): "the reviewing court shall admit" the record the seeker offers. -/
def s175d_mustAdmit (x : Exhibit) : Bool := x.offered

/-- (d) followed as written: "The party seeking judicial review shall offer,
and the reviewing court shall admit, the state agency record into evidence as
an exhibit." -/
def s175d_followed (x : Exhibit) : Bool := x.offered && x.admitted

/-- Is the record before the court? When (d) was not followed, a record filed
with the clerk, relied on by both sides and the court without objection, still
counts (`CaseLaw.recordNotOffered_ruling`). The ruling does not reach a record a
party objected to, and that one is not counted here. -/
def s175d_recordBeforeCourt (x : Exhibit) : Bool :=
  s175d_followed x || (x.filedWithClerk && x.reliedOnAsInEvidence && !x.objected)

#guard s175d_mustAdmit { offered := true, admitted := false }
#guard s175d_recordBeforeCourt { offered := true, admitted := true }
#guard !s175d_recordBeforeCourt { offered := false, admitted := false }
#guard s175d_recordBeforeCourt
  { offered := false, admitted := false, reliedOnAsInEvidence := true }
#guard !s175d_recordBeforeCourt
  { offered := false, admitted := false, reliedOnAsInEvidence := true, objected := true }

/-! ## § 2001.175(e): no jury, the agency record -/

/-- (e): "A court shall conduct the review sitting without a jury". `none`
where the section does not apply (see § 2001.173(b) for trial de novo). -/
def s175e_jury (m : Manner) : Option Bool := if s175a m then some false else none

/-- Something a party asks the reviewing court to look at. -/
inductive Evidence where
  | agencyRecord
  /-- (c): evidence taken before the agency and filed with the court, with any
  new findings. -/
  | takenUnderC (filed : Bool)
  /-- (b): "later corrections or additions to the record" the court "may require
  or permit". -/
  | laterCorrection (requiredOrPermitted : Bool)
  /-- (e): evidence of a procedural irregularity. -/
  | irregularity (allegedBeforeAgency reflectedInRecord : Bool)
  | other
  deriving DecidableEq, Repr

/-- (e): the court "is confined to the agency record, except that the court may
receive evidence of procedural irregularities alleged to have occurred before
the agency that are not reflected in the record." A choice: what (b) and (c)
put before the court is part of the record. An irregularity the record already
reflects is proved from the record, not by new evidence. -/
def s175e_mayReceive : Evidence → Bool
  | .agencyRecord => true
  | .takenUnderC filed => filed
  | .laterCorrection ok => ok
  | .irregularity alleged reflected => alleged && !reflected
  | .other => false

#guard s175e_jury .substantialEvidence == some false
#guard s175e_jury .trialDeNovo == none
#guard s175e_mayReceive (.irregularity true false)
#guard !s175e_mayReceive (.irregularity true true)
#guard !s175e_mayReceive (.irregularity false false)
#guard !s175e_mayReceive .other

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.GV, "311.002"), (.GV, "311.014"), (.GV, "312.001"), (.GV, "312.002"),
   (.GV, "312.005"), (.GV, "2001.001"), (.GV, "2001.056"), (.GV, "2001.058"),
   (.GV, "2001.146"), (.GV, "2001.173"), (.GV, "2001.175"), (.GV, "2001.176"),
   (.GV, "2001.177"), (.GV, "2001.1775"), (.GV, "2001.903")]

#guard citesExist cites

/-- **Every word of a civil statute gets a meaning.** -/
theorem meaning_total (w : WordUse) (h : w.civilStatute = true) : (meaning w).isSome = true := by
  unfold meaning
  rw [h]
  cases w.statuteAssignsMeaning <;> cases s312_002b w <;> rfl

/-- **Connection with a trade is not enough**: without use with reference to it,
and not as a word of art, an undefined word keeps its ordinary meaning. -/
theorem connection_alone (w : WordUse) (h₁ : w.civilStatute = true)
    (h₂ : w.statuteAssignsMeaning = false) (h₃ : w.usedWithReferenceToIt = false)
    (h₄ : w.usedAsWordOfArt = false) : meaning w = some .ordinary := by
  simp [meaning, s312_002b, h₁, h₂, h₃, h₄]

/-- **Ambiguity does not matter to what § 312.005 asks a court to consider**
(on the reading here). -/
theorem consider_regardless (civil a b : Bool) :
    s312_005_mustConsider civil a = s312_005_mustConsider civil b := rfl

/-- **No determination, no change.** -/
theorem no_change_without_ground (r : AgencyReview) (k : Change)
    (h : r.determination = {}) : s058e_may r k ≠ some true := by
  cases hs : r.soah <;>
    simp [s058e_may, s058e_ground, s058e1, s058e2, s058e3, h, hs]

/-- **A technical error alone reaches only a finding of fact.** -/
theorem technical_error_only_findings (r : AgencyReview) (k : Change)
    (h₁ : s058e1 r.determination = false) (h₂ : s058e2 r.determination = false)
    (hk : k ≠ .findingOfFact) : s058e_may r k ≠ some true := by
  cases hs : r.soah <;> simp [s058e_may, s058e_ground, h₁, h₂, hk, hs]

/-- **(e-1) alone never stops a change to a finding of fact or a conclusion of
law**, even one under an order it protects. -/
theorem fee_bar_leaves_findings (r : AgencyReview) :
    s058e1Bar r .findingOfFact = false ∧ s058e1Bar r .conclusionOfLaw = false := by
  simp [s058e1Bar]

/-- **A default does not take an occupational licensing case out of (f)**, and
so the judge may not remand it under (d-1). -/
theorem default_stays_with_judge (f : DefaultFacts) (hs : f.license.soahJudge = true)
    (h : f.license.agencyAdoptedRule = true)
    (h' : f.license.concernsOccupationalLicensing = true)
    (hd : f.license.disposition = .default ∨ f.license.disposition = .notInformal) :
    s058d1_mayDismissAndRemand f = false := by
  have hc : s058f_covers f.license = true := by
    rcases hd with hd | hd <;> simp [s058f_covers, hs, h, h', hd]
  simp [s058d1_mayDismissAndRemand, judgeMayRenderFinal, hc]

/-- **The (f)(1) deadline is never earlier than the 60th day.** -/
theorem sixty_days_at_least (holiday : Holidays) (k : DecisionClock) :
    (s058f1_start k).plus 60 ≤ s058f1_unextended holiday k :=
  Day.le_rollPast _ _ _

/-- **An extension never shortens the period.** -/
theorem extension_never_shortens (holiday : Holidays) (k : DecisionClock) :
    s058f1_unextended holiday k ≤ s058f1_due holiday k := by
  have later_ge : ∀ a b : Day, a ≤ a.later b := by
    intro a b
    unfold Day.later
    split
    · assumption
    · exact Nat.le_refl _
  unfold s058f1_due
  split
  · split
    · exact Nat.le_trans (later_ge _ _) (Day.le_rollPast _ _ _)
    · exact Nat.le_refl _
  · exact Nat.le_refl _

/-- **One party is enough to keep the record whole.** -/
theorem one_refusal_keeps_record (ps : List Bool) (h : false ∈ ps) :
    s175b_mayShorten ps = false := by
  have : ps.all id = false := by
    rw [List.all_eq_false]
    exact ⟨false, h, by simp⟩
  simp [s175b_mayShorten, this]

/-- **During review the agency's only way to change its decision is (c).** -/
theorem during_review_only_through_c (c e : Bool)
    (h : s1775_mayModify true true c e = true) : c = true ∧ e = true := by
  simpa [s1775_mayModify] using h

/-- **Where § 2001.175 applies there is no jury.** -/
theorem no_jury (m : Manner) (h : s175a m = true) : s175e_jury m = some false := by
  simp [s175e_jury, h]

namespace CaseLaw

/-- `meaning`. -/
def definedWords : OpenQuestion where
  sections := [(.GV, "312.002")]
  question := "§ 312.002(a) excepts only Subsection (b). Where a statute itself assigns a \
    word a particular meaning, does that meaning control over the ordinary one?"
  assumed := "Yes; the statute's meaning controls (`meaning` returns `statutory`)."

def definedWords_ruling : Ruling definedWords where
  citation := "Youngkin v. Hines, 546 S.W.3d 675, 680 (Tex. 2018)"
  opinion := 6108627
  court := .highest
  words := "Courts must adhere to legislative definitions of terms when they are supplied."
  holding := "A statute's own definition of a term binds the court."
  changed := false
  currency := "§ 312.002 has not been amended since its 1985 enactment. The court applied the \
    Citizens Participation Act's definitions, citing § 311.011(b) and TGS-NOPEC, 340 S.W.3d at \
    439, not § 312.002."

/-- `s312_005_mustConsider`. -/
def intentWhenUnambiguous : OpenQuestion where
  sections := [(.GV, "312.005")]
  question := "§ 312.005 says a court shall consider the old law, the evil, and the remedy \
    'at all times'. Must it do so when the statute's text is not ambiguous?"
  assumed := "Yes (`s312_005_mustConsider` ignores ambiguity)."

theorem intentWhenUnambiguous_settled : Settled intentWhenUnambiguous := sorry

/-- `s058e_ground`; see `technical_error_only_findings`. -/
def technicalErrorReach : OpenQuestion where
  sections := [(.GV, "2001.058")]
  question := "Does a determination under § 2001.058(e)(3), a technical error in a finding \
    of fact, let the agency also change a conclusion of law or vacate or modify the order?"
  assumed := "No; only a finding of fact (`s058e_ground`)."

theorem technicalErrorReach_settled : Settled technicalErrorReach := sorry

/-- `s058e_may`. -/
def finalDecisionCases : OpenQuestion where
  sections := [(.GV, "2001.058")]
  question := "Where an agency rule under § 2001.058(f) has the administrative law judge \
    render the final decision, may the agency still change it on a § 2001.058(e) ground?"
  assumed := "No; the agency's remedy is judicial review under (f)(5) (`s058e_may`)."

def finalDecisionCases_statute : StatuteAnswer finalDecisionCases where
  citation := "Tex. Gov't Code § 2001.058(f)"
  code := .GV
  sect := "2001.058"
  words := "the administrative law judge shall render the final decision in the contested case."
  holding := "No. Under a rule adopted under (f), the judge's decision is the final one. SOAH acts on \
    rehearing, and the licensing agency, like any other party, gets judicial review of that \
    final decision under (f)(5). An agency power to rewrite it under (e) would mean the judge \
    had not rendered the final decision."
  changed := false

/-- `s058e1Bar`; see `fee_bar_leaves_findings`. -/
def feeOrderFindings : OpenQuestion where
  sections := [(.GV, "2001.058")]
  question := "§ 2001.058(e-1) forbids vacating or modifying an order that awards fees under \
    § 2001.903. Does it also forbid changing the findings and conclusions under the order?"
  assumed := "No; it reaches only vacating and modifying the order (`s058e1Bar`)."

theorem feeOrderFindings_settled : Settled feeOrderFindings := sorry

/-- `s058e_explained`, `s058e_complies`. -/
def reasonForVacatur : OpenQuestion where
  sections := [(.GV, "2001.058")]
  question := "Must the agency state its reason and legal basis in writing when it vacates \
    or modifies an order, as well as when it changes a finding or conclusion?"
  assumed := "Yes; each is 'a change made under this subsection' (`s058e_complies`)."

theorem reasonForVacatur_settled : Settled reasonForVacatur := sorry

/-- `s175d_recordBeforeCourt`. -/
def recordNotOffered : OpenQuestion where
  sections := [(.GV, "2001.175")]
  question := "§ 2001.175(d) requires the record to be offered and admitted. If it was not, \
    may the court still decide on a record filed with the clerk that both sides relied on \
    without objection?"
  assumed := "Yes (`s175d_recordBeforeCourt`)."

def recordNotOffered_ruling : Ruling recordNotOffered where
  citation := "Tex. Dep't of Pub. Safety v. Guajardo, 970 S.W.2d 602, 605 (Tex. App.—Houston \
    [14th Dist.] 1998), following Texas Health Enterprises, Inc. v. Tex. Dep't of Human Services, \
    949 S.W.2d 313, 313–14 (Tex. 1997)"
  opinion := 1491499
  court := .appeals
  words := "where neither party offers the record of an administrative hearing into evidence, but \
    the record has been filed with the district court clerk and the statement of facts and court \
    order leave no doubt that both parties relied on the record in their arguments and that the \
    court based its decision on the record, the appeals court should treat the record as if it \
    had been admitted into evidence."
  holding := "Yes. A record filed with the clerk, which both parties relied on and the court \
    decided from, is treated as admitted although never offered."
  changed := false
  currency := "§ 2001.175 has not been amended since its 1993 enactment."

end CaseLaw

end TxLaw.Rules.GV.CodeConstructionAndAdministrativeReview
