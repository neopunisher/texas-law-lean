import TxLaw.Rules.Core

/-!
# Education Code § 7.057: appeals to the commissioner of education and judicial review

From the official text as downloaded (current through the 89th Legislature,
2nd Called Session, 2025), with the cross-references that change who may appeal,
how the commissioner decides, or what a court may do.

**Modelled.**

* (a): who may appeal in writing (`s057_a1`, `s057_a2A`, `s057_a2B`), what a
  "decision of a board of trustees" is (§ 26A.001(d)), and "school laws of
  this state" (f)(2).
* (a-1): when a remedy under another law need not wait for the commissioner.
* (b): the hearing, its 180-day deadline, notice, cost and subpoena authority
  (§ 21.255(a)-(b)).
* (c): the record review of an appeal against a district, its 240-day deadline,
  the written extension, and the Open Meetings disclosure.
* (d): judicial review in Travis County, in the text before and after its
  amendment effective December 4, 2025, and the scope of review, with § 33.081(g).
* (e), with §§ 21.301, 21.209 and 37.006(h)-(k): the cases the section does not
  reach, and the one it reaches "notwithstanding" (e).
* (f): the minimum "record" and "school laws".
* Other sections that change who may appeal or what is final: § 13.051(j)
  (detachment and annexation), § 21.103(a) (probationary contracts),
  §§ 29.0485, 39.151(d), 48.317(e), 49.013(a) and 49.313. All but §§ 21.103(a)
  and 49.313 name § 7.057.

**Effective dates.** The 180-day deadline of (b) applies to appeals filed on or
after June 19, 2009 (H.B. 829, § 2). The 240-day deadline and extension of (c)
apply to appeals filed on or after June 14, 2013 (H.B. 2952, § 2). The words
"under this section" in (d) took effect December 4, 2025 (89th Leg., 2nd C.S.,
H.B. 8, § 3.001), with no transition clause for that section. (a-1) took effect
June 19, 2009 and is not dated here: this file applies it to any suit. The
deeming sentence of § 26A.001(d), that a committee's decision is the board's,
took effect September 1, 2025 and is not dated here either: this file applies it
to a decision made on any day, and does not say what the law was for an earlier
one. Older texts of (a), (e) and (f) are not modelled.

**Not modelled.** §§ 7.101 (who sits on the State Board of Education) and 11.171
(district grievance policies), which say nothing about this appeal; teacher
appeals under ch. 21, subch. G (§§ 21.301-21.307), which (e)(1) takes out of the
section; the district-level grievance itself (§§ 11.1511(b)(13), 26A.001-.003,
apart from the committee of § 26A.001(d)); the commissioner's powers over student
confidentiality in an appealed grievance (§ 26A.001(f)); the delegation to a
designee of the commissioner's decision on extracurricular eligibility
(§ 33.081(g)); §§ 28.004 and 29.022, which send a complaint to this appeal and
change none of its terms; the time and form for filing with the commissioner (agency rules); the judicial
doctrine of exhaustion of administrative remedies and its exceptions (for
example § 11.1512(c-2) suits by board members, *Webb Consolidated ISD v.
Marshall*, Tex. 2026), except where (a-1) answers it; § 26A.004 (testimony
after five adverse findings); (b)'s "This section does not deprive any party of
any legal remedy", a saving clause with nothing to compute. Whether a person is
"aggrieved" is a finding.

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.ED.CommissionerAndJudicialReview

/-! ## (f)(2): the school laws of this state -/

/-- Where a legal duty said to be violated comes from. -/
inductive LawSource where
  | title1Statute
  | title2Statute
  | ruleUnderTitle1Or2
  /-- Education Code title 3 (higher education) is neither title 1 nor title 2. -/
  | title3Statute
  | otherTexasStatute
  | federalLaw
  | constitution
  | districtPolicy
  deriving DecidableEq, Repr

/-- (f)(2): "'School laws of this state' means Title 1 and this title and rules
adopted under those titles." -/
def s057_f2 : LawSource → Bool
  | .title1Statute | .title2Statute | .ruleUnderTitle1Or2 => true
  | _ => false

/-! ## (a): who may appeal -/

/-- Who made the action or decision complained of. -/
inductive Decider where
  /-- The board of trustees itself. -/
  | board
  /-- A committee the board delegated a grievance to (§ 26A.001(d)). -/
  | grievanceCommittee (members : Nat) (onlyTrustees : Bool)
  /-- A superintendent, principal or other employee. -/
  | employee
  deriving DecidableEq, Repr

/-- (a)(2) with § 26A.001(d): "actions or decisions of any school district board
of trustees". A committee "of at least three members composed only of members of
the board of trustees" decides for the board: "For purposes of an appeal to the
commissioner under Section 7.057, a decision by the committee is a decision of
the board of trustees." That sentence took effect September 1, 2025; the
definition takes no date (see **Effective dates** above). -/
def s057_a2_ofBoard : Decider → Bool
  | .board => true
  | .grievanceCommittee members onlyTrustees => 3 ≤ members && onlyTrustees
  | .employee => false

/-- What § 7.057(a) asks about the person appealing. -/
structure Aggrievement where
  /-- (a): the appeal is "in writing". -/
  inWriting : Bool := true
  /-- (a)(1): "aggrieved by: (1) the school laws of this state" themselves. -/
  aggrievedBySchoolLaws : Bool := false
  /-- (a)(2): aggrieved by actions or decisions. A finding. -/
  aggrievedByAction : Bool := false
  /-- § 13.051(j) only: "an aggrieved party to the proceedings in either
  district". A finding: (j) does not say who is a party. -/
  partyToProceedings : Bool := false
  /-- Who acted or decided. -/
  decider : Decider := .board
  /-- (a)(2)(A): the sources of the duties the action or decision violates. -/
  violates : List LawSource := []
  /-- (a)(2)(B): it violates a provision of an employment contract between the
  district and a school district employee. -/
  violatesContractProvision : Bool := false
  /-- (a)(2)(B): the contract is "a written employment contract". -/
  contractWritten : Bool := true
  /-- (a)(2)(B): the violation "causes … monetary harm to the employee". -/
  causesMonetaryHarm : Bool := false
  /-- (a)(2)(B): or "would cause" it. -/
  wouldCauseMonetaryHarm : Bool := false
  deriving DecidableEq, Repr

/-- (a)(1): aggrieved by "the school laws of this state". -/
def s057_a1 (p : Aggrievement) : Bool := p.aggrievedBySchoolLaws

/-- (a)(2)(A): aggrieved by a board's action or decision that violates "the
school laws of this state". No monetary harm is asked. -/
def s057_a2A (p : Aggrievement) : Bool :=
  p.aggrievedByAction && s057_a2_ofBoard p.decider && p.violates.any s057_f2

/-- (a)(2)(B): aggrieved by a board's action or decision that violates "a
provision of a written employment contract between the school district and a
school district employee, if a violation causes or would cause monetary harm to
the employee". -/
def s057_a2B (p : Aggrievement) : Bool :=
  p.aggrievedByAction && s057_a2_ofBoard p.decider && p.violatesContractProvision &&
    p.contractWritten && (p.causesMonetaryHarm || p.wouldCauseMonetaryHarm)

/-- (a): aggrieved in one of the three ways. The text sets no other condition
(`CaseLaw.districtDefaultNotJurisdictional_ruling`). -/
def s057_a (p : Aggrievement) : Bool := s057_a1 p || s057_a2A p || s057_a2B p

/-! ## (e), and what other sections say about particular matters -/

/-- What the dispute is, as far as it decides whether and how § 7.057 applies. -/
inductive Matter where
  /-- Any school matter not listed below. -/
  | general
  /-- § 33.081(g): "a person's eligibility to participate in or attend an
  extracurricular activity". -/
  | extracurricularEligibility
  /-- A board decision under § 21.259 after a hearing examiner: ch. 21, subch. G
  applies (§ 21.301(a)). -/
  | hearingExaminerDecision
  /-- A decision not to renew a term contract under § 21.208: subch. G applies
  (§§ 21.209, 21.301(a)). -/
  | termContractNonrenewal
  /-- Termination at the end of a probationary contract: "The board's decision is
  final and may not be appealed." (§ 21.103(a)) -/
  | probationaryEndOfContract
  /-- A student disciplinary action under chapter 37, other than the next. -/
  | studentDiscipline
  /-- A board decision under § 37.006(i) reviewing a placement; `underA` says the
  placement was "made in accordance with Subsection (a)" of § 37.006. -/
  | placementReview (underA : Bool)
  /-- § 13.051(j): a petition to detach and annex territory, and which of the two
  boards disapproved it. -/
  | detachmentAnnexation (sourceDisapproves receivingDisapproves : Bool)
  deriving DecidableEq, Repr

/-- (e)(1): "a case to which Subchapter G, Chapter 21, applies". -/
def s057_e1 : Matter → Bool
  | .hearingExaminerDecision | .termContractNonrenewal => true
  | _ => false

/-- (e)(2): "a student disciplinary action under Chapter 37". -/
def s057_e2 : Matter → Bool
  | .studentDiscipline | .placementReview _ => true
  | _ => false

/-- (e): "This section does not apply to" either. -/
def s057_e (m : Matter) : Bool := s057_e1 m || s057_e2 m

/-- § 37.006(j), with (k): "Notwithstanding Section 7.057(e), the decision of
the board of trustees under Subsection (i) may be appealed to the commissioner
as provided by Sections 7.057(b), (c), (d), and (f)." Subsections (h)-(j) "do
not apply to placements made in accordance with Subsection (a)". -/
def s37006j : Matter → Bool
  | .placementReview underA => !underA
  | _ => false

/-- Matters another section keeps from being appealed: § 21.103(a), "The board's
decision is final and may not be appealed", and § 13.051(j), "If both boards of
trustees of the affected districts disapprove the petition, the decisions may not
be appealed." -/
def barredByAnotherSection : Matter → Bool
  | .probationaryEndOfContract => true
  | .detachmentAnnexation src rcv => src && rcv
  | _ => false

/-- A subsection of § 7.057. -/
inductive Subsection where
  | a | a1 | b | c | d | f
  deriving DecidableEq, Repr

/-- Which subsections reach a matter, after (e), § 37.006(j) and the bars of
§§ 13.051(j) and 21.103(a). § 37.006(j) brings back only (b), (c), (d) and (f).
A barred matter gets none of the subsections on the appeal, (a), (b), (c) and
(d); the bars say nothing of the other remedies of (a-1).

**A choice:** the bar on appealing the board's decision also keeps the matter out
of district court under (d), even as a suit on a commissioner's dismissal of an
attempted appeal (`CaseLaw.barredMatterInCourt`). -/
def sectionReaches (m : Matter) (s : Subsection) : Bool :=
  !(barredByAnotherSection m && (s == .a || s == .b || s == .c || s == .d)) &&
    (!s057_e m || (s37006j m && (s == .b || s == .c || s == .d || s == .f)))

/-- (a), "Except as provided by Subsection (e)", with §§ 13.051(j), 21.103(a)
and 37.006(j): may this be appealed to the commissioner under § 7.057?

* § 37.006(j) grants the appeal itself and does not incorporate (a), so no
  ground under (a) is asked.
* § 13.051(j): "If both boards … disapprove the petition, the decisions may not
  be appealed. If the board of trustees of only one affected district
  disapproves the petition, an aggrieved party to the proceedings in either
  district may appeal". Both things are asked: that the person is aggrieved and
  that the person was a party. **A choice:** where neither board disapproves,
  (j) says nothing and the general test of (a) is left to apply
  (`CaseLaw.detachmentNeitherDisapproves`). -/
def mayAppealToCommissioner (m : Matter) (p : Aggrievement) : Bool :=
  match m with
  | .general | .extracurricularEligibility => p.inWriting && s057_a p
  | .detachmentAnnexation src rcv =>
    if src && rcv then false
    else if src || rcv then p.inWriting && p.partyToProceedings && p.aggrievedByAction
    else p.inWriting && s057_a p
  | .placementReview _ => s37006j m
  | .hearingExaminerDecision | .termContractNonrenewal | .probationaryEndOfContract
  | .studentDiscipline => false

/-- May the commissioner grant relief? *Davis v. Morath* (Tex. 2021): a default
in the district's own procedure does not take away jurisdiction, but "the
Commissioner should deny relief to a party whose appeal arises from a grievance
that was not timely brought at the District level". -/
def mayGrantRelief (m : Matter) (p : Aggrievement) (timelyAtDistrict : Bool) : Bool :=
  mayAppealToCommissioner m p && timelyAtDistrict

/-! ## (a-1): remedies under other laws -/

/-- A remedy someone wants to pursue without first appealing to the commissioner. -/
structure Remedy where
  /-- (a-1): the law giving the remedy is "outside of Title 1 or this title". -/
  lawOutsideTitles : Bool
  /-- (a-1): "to which Title 1 or this title makes reference". -/
  titlesReferToIt : Bool := false
  /-- (a-1): "or with which Title 1 or this title requires compliance". -/
  titlesRequireCompliance : Bool := false
  /-- The claim, though framed under that law, necessarily asserts that the
  district failed to comply with title 1 or 2 (*Clint ISD v. Marquez*). -/
  restsOnSchoolLawViolation : Bool := false
  deriving DecidableEq, Repr

/-- (a-1): "A person is not required to appeal to the commissioner before
pursuing a remedy under" such a law. `false` means (a-1) does not excuse the
appeal, not that an appeal is required: that turns on the exhaustion doctrine,
which is not modelled. A claim that rests on a school-law violation is not
"outside" (`CaseLaw.constitutionalClaimNotOutside_ruling`). -/
def s057_a1_excused (r : Remedy) : Bool :=
  r.lawOutsideTitles && !r.restsOnSchoolLawViolation &&
    (r.titlesReferToIt || r.titlesRequireCompliance)

/-! ## (b) and (c): how and by when the commissioner decides -/

/-- What the commissioner decides on. -/
inductive Basis where
  /-- (b): a hearing held by the commissioner. -/
  | commissionerHearing
  /-- (c): "a review of the record developed at the district level under a
  substantial evidence standard of review". -/
  | districtRecordSubstantialEvidence
  /-- § 13.051(j): "An appeal under this subsection is de novo." -/
  | deNovo
  deriving DecidableEq, Repr

/-- (b) "Except as provided by Subsection (c)", (c) "In an appeal against a
school district", and § 13.051(j), which as the specific provision displaces
(c)'s standard (Gov't Code § 311.026). `none`: § 7.057 does not apply to the
matter, or it may not be appealed at all. -/
def s057_basis (m : Matter) (againstDistrict : Bool) : Option Basis :=
  let usual := if againstDistrict then Basis.districtRecordSubstantialEvidence
               else .commissionerHearing
  match m with
  | .detachmentAnnexation src rcv =>
    if src && rcv then none else if src || rcv then some .deNovo else some usual
  | .general | .extracurricularEligibility => some usual
  | .placementReview _ => if s37006j m then some usual else none
  | .hearingExaminerDecision | .termContractNonrenewal | .probationaryEndOfContract
  | .studentDiscipline => none

/-- Gov't Code § 311.014(b): a period ending on "a Saturday, Sunday, or legal
holiday" runs to the next day that is none of them. -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-- (b): "not later than the 180th day after the date an appeal under Subsection
(a) is filed", for an appeal filed on or after June 19, 2009 (H.B. 829, § 2).
`none`: the former law, which set no day. -/
def s057_b_lastDay (holiday : Holidays) (filed : Day) : Option Day :=
  if date 2009 6 19 ≤ filed then some ((filed.plus 180).rollPast (closed holiday)) else none

/-- An agreement of the parties under (c), third sentence. -/
structure Extension where
  /-- The days agreed in all. -/
  days : Nat
  /-- "may agree in writing". -/
  inWriting : Bool := true
  deriving DecidableEq, Repr

/-- (c): "extend, by not more than 60 days". An oral agreement extends nothing.
**A choice:** an agreement for more than 60 days extends by 60, rather than not
at all. -/
def s057_c_extensionDays : Option Extension → Nat
  | some e => if e.inWriting then min e.days 60 else 0
  | none => 0

/-- (c): "not later than the 240th day after the date the appeal is filed", plus
any agreed extension, for an appeal filed on or after June 14, 2013 (H.B. 2952,
§ 2). **A choice:** the extension is added to the 240th day and the weekend or
holiday rule is applied once, to the end of the whole period. -/
def s057_c_lastDay (holiday : Holidays) (filed : Day) (ext : Option Extension) : Option Day :=
  if date 2013 6 14 ≤ filed then
    some ((filed.plus (240 + s057_c_extensionDays ext)).rollPast (closed holiday))
  else none

/-- The commissioner's last day: (c) for an appeal against a district, else (b).
An extension is (c)'s alone. **A choice:** a de novo appeal under § 13.051(j) is
still "an appeal against a school district", so (c)'s 240 days apply
(`CaseLaw.detachmentDeadline`). -/
def decisionLastDay (holiday : Holidays) (againstDistrict : Bool) (filed : Day)
    (ext : Option Extension := none) : Option Day :=
  if againstDistrict then s057_c_lastDay holiday filed ext else s057_b_lastDay holiday filed

/-- The decision came after the last day, where there is one. -/
def decisionLate (lastDay : Option Day) (decided : Day) : Bool :=
  lastDay.any fun l => decide (l < decided)

/-- (b) and (c) state no consequence of a late decision (compare § 21.304(b):
"the decision of the board is affirmed"). **A choice:** a late decision stands
(`CaseLaw.lateCommissionerDecision`). -/
def lateDecisionStands (_lastDay : Option Day) (_decided : Day) : Bool := true

/-- What (b) asks of the commissioner. -/
structure Conduct where
  /-- "after due notice to the parties interested". -/
  dueNotice : Bool
  /-- "hold a hearing". -/
  heldHearing : Bool
  /-- "and issue a decision": the day, if issued. -/
  decided : Option Day
  /-- "without cost to the parties involved": what they were charged. -/
  chargedParties : Cents := 0
  deriving DecidableEq, Repr

/-- (b), first sentence, for an appeal not under (c): notice, a hearing, no cost,
and a decision by the last day. -/
def s057_b_complied (holiday : Holidays) (filed : Day) (k : Conduct) : Bool :=
  k.dueNotice && k.heldHearing && k.chargedParties == 0 &&
    k.decided.any fun d => !decisionLate (s057_b_lastDay holiday filed) d

/-- What a subpoena under § 21.255(a)-(b) is for. -/
inductive SubpoenaFor where
  /-- (a): "the attendance of witnesses" at the hearing. -/
  | attendanceAtHearing
  /-- (a): "the production of documents at the hearing". -/
  | documentsAtHearing
  /-- (b): attendance or documents at a deposition; `allowed`: the examiner "may
  allow either party to take one or more depositions", and did. -/
  | deposition (allowed : Bool)
  deriving DecidableEq, Repr

/-- (b), second sentence, with § 21.255(a)-(b): in a (b) hearing the commissioner
has a hearing examiner's authority relating to discovery and conduct of a
hearing, so may issue subpoenas "at the request of either party". Good cause is
asked where the person is not a district employee, for "a subpoena for the
attendance of a person" ((a)) and "a subpoena for the deposition of any person"
((b)). The limit of (a) does not mention documents, so none is asked for
documents at the hearing. `districtEmployee` and `goodCause` are about the person
subpoenaed. -/
def s057_b_maySubpoena (what : SubpoenaFor) (requestedByParty districtEmployee goodCause : Bool) :
    Bool :=
  requestedByParty &&
    match what with
    | .documentsAtHearing => true
    | .attendanceAtHearing => districtEmployee || goodCause
    | .deposition allowed => allowed && (districtEmployee || goodCause)

/-- (c), last sentence: "A school district's disclosure of the record to the
commissioner under this subsection is not an offense under Section 551.146,
Government Code." `elementsMet` is what § 551.146 would otherwise require. -/
def s057_c_disclosureIsOffense (elementsMet toCommissionerUnderC : Bool) : Bool :=
  elementsMet && !toCommissionerUnderC

/-! ## (f)(1): the record -/

/-- How one piece of oral testimony or argument was preserved. -/
inductive Capture where
  | audibleElectronicRecording
  | writtenTranscript
  /-- Minutes or a summary. -/
  | summaryNotes
  | notPreserved
  deriving DecidableEq, Repr

/-- (f)(1): the record "includes, at a minimum, an audible electronic recording
or written transcript of all oral testimony or argument". One entry for each
piece of testimony or argument; each may be preserved either way. -/
def s057_f1 (oral : List Capture) : Bool :=
  oral.all fun c => c == .audibleElectronicRecording || c == .writtenTranscript

/-! ## (d): judicial review -/

/-- Where the power to take the challenged act comes from. -/
inductive ActSource where
  /-- Taken under § 7.057, such as a decision of an appeal under (a). -/
  | underThisSection
  /-- A decision another statute makes "appealable under Section 7.057"
  (§ 49.013(a)). -/
  | madeAppealableByAnotherSection
  /-- Taken under another law only. -/
  | otherLaw
  deriving DecidableEq, Repr

/-- The act appealed from. -/
structure ChallengedAct where
  /-- A "decision of the commissioner"; otherwise an "action of the agency". -/
  byCommissioner : Bool := true
  source : ActSource := .underThisSection
  deriving DecidableEq, Repr

/-- The two texts of (d)'s first sentence. -/
inductive DText where
  /-- "an action of the agency or decision of the commissioner may appeal". -/
  | original
  /-- "… decision of the commissioner under this section may appeal". -/
  | hb8of2025
  deriving DecidableEq, Repr

/-- The day each took effect. -/
def DText.since : DText → Day
  | .original => date 1995 5 30
  | .hb8of2025 => date 2025 12 4

/-- The text of (d) for a petition filed on `filed`. **A choice:** H.B. 8 has no
transition clause for (d), so the day the petition is filed chooses
(`CaseLaw.amendmentByFilingDate`). -/
def dTextOn (filed : Day) : Option DText :=
  inForceOn DText.since [.original, .hb8of2025] filed

/-- "under this section". **A choice:** a decision another statute makes
appealable under § 7.057 counts. -/
def underThisSection (s : ActSource) : Bool := s != .otherLaw

/-- (d), first sentence: is the act one that may be appealed? **A choice** for
the amended text: "under this section" limits both "action of the agency" and
"decision of the commissioner", which share one "an"
(`CaseLaw.underThisSectionLimitsBoth`). -/
def s057_d_reaches (t : DText) (a : ChallengedAct) : Bool :=
  match t with
  | .original => true
  | .hb8of2025 => underThisSection a.source

/-- The amended text on the other reading, by the last antecedent: only the
commissioner's decisions are limited; any agency action may still be appealed. -/
def s057_d_reachesLastAntecedent (a : ChallengedAct) : Bool :=
  !a.byCommissioner || underThisSection a.source

/-- Determinations other sections make final. -/
inductive FinalDetermination where
  /-- § 39.151(d), accountability ratings: "may not be appealed under Section
  7.057 or other law". -/
  | accountabilityChallenge
  /-- § 29.0485: "Notwithstanding Section 7.057, a determination of the
  commissioner under this subchapter is final" (supplemental special education
  services). In effect June 20, 2025. -/
  | supplementalSpecialEducation
  /-- § 48.317(e): the third grade supplementary supports funding adjustment.
  In effect September 1, 2026. -/
  | thirdGradeFundingAdjustment
  /-- § 49.313: "A decision or determination of the commissioner under this
  subchapter is final and not appealable" (ch. 49, subch. G, the exception in
  § 49.013(a)). -/
  | chapter49SubchapterG
  deriving DecidableEq, Repr

/-- Is the determination, made on `determined`, final under its section? The
history of §§ 39.151(d) and 49.313 was not read, so they carry no date. -/
def isFinalElsewhere (f : FinalDetermination) (determined : Day) : Bool :=
  match f with
  | .accountabilityChallenge | .chapter49SubchapterG => true
  | .supplementalSpecialEducation => decide (date 2025 6 20 ≤ determined)
  | .thirdGradeFundingAdjustment => decide (date 2026 9 1 ≤ determined)

/-- Where the appeal was filed. -/
inductive Forum where
  | travisDistrictCourt
  | otherDistrictCourt
  | otherCourt
  deriving DecidableEq, Repr

/-- What (d) asks about an appeal to court. -/
structure CourtAppeal where
  /-- "A person aggrieved by" the act. -/
  aggrieved : Bool := true
  act : ChallengedAct := {}
  matter : Matter := .general
  /-- The determination is one another section makes final, and the day it was made. -/
  finalElsewhere : Option (FinalDetermination × Day) := none
  forum : Forum := .travisDistrictCourt
  /-- "by serving the commissioner with citation issued and served in the manner
  provided by law for civil suits". -/
  servedCommissionerWithCitation : Bool := true
  /-- "The petition must state the action or decision from which the appeal is taken." -/
  petitionStatesAct : Bool := true
  /-- The day the petition is filed. -/
  filed : Day
  deriving DecidableEq, Repr

/-- (d), first sentence, with (e): a person aggrieved by an act the section
reaches, in a matter it reaches, that no other section makes final. -/
def s057_d_may (c : CourtAppeal) : Bool :=
  c.aggrieved && sectionReaches c.matter .d &&
    !(c.finalElsewhere.any fun x => isFinalElsewhere x.1 x.2) &&
    (dTextOn c.filed).any fun t => s057_d_reaches t c.act

/-- (d): the appeal is allowed and made as the subsection says: in a Travis
County district court, by citation served on the commissioner, with a petition
that states the act. -/
def s057_d_proper (c : CourtAppeal) : Bool :=
  s057_d_may c && c.forum == .travisDistrictCourt && c.servedCommissionerWithCitation &&
    c.petitionStatesAct

/-- (d) sets no time for filing the petition (compare § 21.307(b), 30 days).
Any period from other law, such as Gov't Code § 2001.176(a), is not applied here
(`CaseLaw.noFilingDeadlineInSection`). -/
def s057_d_filingDeadline (_c : CourtAppeal) : Option Day := none

/-- What a court may overturn on. -/
inductive Standard where
  /-- The substantial evidence rule of Gov't Code § 2001.174. -/
  | substantialEvidence
  /-- (d): "At trial, the court shall determine all issues of law and fact". -/
  | allIssuesOfLawAndFact
  /-- § 33.081(g): "may not be appealed except on the grounds that the decision
  is arbitrary or capricious". -/
  | arbitraryOrCapricious
  deriving DecidableEq, Repr

/-- (d), last sentence, "except as provided by Section 33.081(g)".
`reviewsDistrictRecord` says the commissioner decided under (c). There the court
applies substantial evidence (`CaseLaw.districtCourtStandard_ruling`).
**A choice** for other appeals: the text's own words, which say nothing of the
weight given to the commissioner (`CaseLaw.standardOutsideRecordReview`). -/
def s057_d_standard (m : Matter) (reviewsDistrictRecord : Bool) : Standard :=
  if m == .extracurricularEligibility then .arbitraryOrCapricious
  else if reviewsDistrictRecord then .substantialEvidence
  else .allIssuesOfLawAndFact

/-- § 33.081(g): "Evidence may not be introduced on appeal other than the record
of the evidence before the commissioner." `true` means this sentence bars new
evidence; `false` that it does not speak. -/
def s33081g_recordOnly (m : Matter) : Bool := m == .extracurricularEligibility

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.ED, "7.057"), (.ED, "13.051"), (.ED, "21.103"), (.ED, "21.208"), (.ED, "21.209"),
   (.ED, "21.255"), (.ED, "21.259"), (.ED, "21.301"), (.ED, "21.304"), (.ED, "21.307"),
   (.ED, "26A.001"), (.ED, "28.004"), (.ED, "29.022"), (.ED, "29.0485"), (.ED, "33.081"), (.ED, "37.006"), (.ED, "39.151"),
   (.ED, "48.317"), (.ED, "49.013"), (.ED, "49.313"), (.GV, "311.014"), (.GV, "311.026"),
   (.GV, "551.146"),
   (.GV, "2001.174"), (.GV, "2001.176")]

#guard citesExist cites

/-! ### Worked examples -/

-- (f)(2): a constitution and a district policy are not school laws; a TEA rule under title 2 is.
#guard s057_f2 .ruleUnderTitle1Or2 && !s057_f2 .constitution && !s057_f2 .districtPolicy
-- § 26A.001(d): three trustees are the board; two are not.
#guard s057_a2_ofBoard (.grievanceCommittee 3 true) &&
  !s057_a2_ofBoard (.grievanceCommittee 2 true) && !s057_a2_ofBoard (.grievanceCommittee 5 false)
#guard s057_a1 { aggrievedBySchoolLaws := true }
#guard s057_a2A { aggrievedByAction := true, violates := [.title2Statute] }
#guard !s057_a2A { aggrievedByAction := true, violates := [.districtPolicy] }
#guard !s057_a2A { aggrievedByAction := true, violates := [.title2Statute], decider := .employee }
#guard s057_a2B { aggrievedByAction := true, violatesContractProvision := true,
                  wouldCauseMonetaryHarm := true }
#guard !s057_a2B { aggrievedByAction := true, violatesContractProvision := true }
#guard !s057_a2B { aggrievedByAction := true, violatesContractProvision := true,
                   causesMonetaryHarm := true, contractWritten := false }

-- (e) and § 37.006(j).
#guard s057_e .termContractNonrenewal && s057_e .studentDiscipline && !s057_e .general
#guard sectionReaches (.placementReview false) .c && !sectionReaches (.placementReview false) .a1
#guard !sectionReaches (.placementReview true) .c
#guard mayAppealToCommissioner (.placementReview false) {}
#guard !mayAppealToCommissioner (.placementReview true) {}

-- § 13.051(j): one disapproval may be appealed by an aggrieved party, two may not.
#guard mayAppealToCommissioner (.detachmentAnnexation true false)
  { aggrievedByAction := true, partyToProceedings := true }
#guard !mayAppealToCommissioner (.detachmentAnnexation true false) { aggrievedByAction := true }
#guard !mayAppealToCommissioner (.detachmentAnnexation false true) { partyToProceedings := true }
#guard !mayAppealToCommissioner (.detachmentAnnexation true true)
  { aggrievedByAction := true, partyToProceedings := true }
-- Neither disapproves: the test of (a), on the reading used.
#guard mayAppealToCommissioner (.detachmentAnnexation false false)
  { aggrievedByAction := true, violates := [.title2Statute] }

-- *Davis*: late at the district, there is jurisdiction but no relief.
#guard mayAppealToCommissioner .general { aggrievedByAction := true, violates := [.title2Statute] }
#guard !mayGrantRelief .general { aggrievedByAction := true, violates := [.title2Statute] } false

-- (a-1): the Open Meetings Act is outside; a constitutional claim resting on title 2 is not.
#guard s057_a1_excused { lawOutsideTitles := true, titlesRequireCompliance := true }
#guard !s057_a1_excused { lawOutsideTitles := true, titlesRequireCompliance := true,
                          restsOnSchoolLawViolation := true }
#guard !s057_a1_excused { lawOutsideTitles := true }

#guard s057_basis .general true == some .districtRecordSubstantialEvidence
#guard s057_basis .general false == some .commissionerHearing
#guard s057_basis (.detachmentAnnexation false true) true == some .deNovo
#guard s057_basis .hearingExaminerDecision true == none

-- (b): filed Monday 5 January 2026, the 180th day is Saturday 4 July: Monday the 6th.
#guard s057_b_lastDay noHolidays (date 2026 1 5) == some (date 2026 7 6)
#guard s057_b_lastDay noHolidays (date 2009 6 18) == none
#guard (s057_b_lastDay noHolidays (date 2009 6 19)).isSome
-- (c): the 240th day is Wednesday 2 September 2026; 60 days more is Sunday 1 November.
#guard s057_c_lastDay noHolidays (date 2026 1 5) none == some (date 2026 9 2)
#guard s057_c_lastDay noHolidays (date 2026 1 5) (some { days := 60 }) == some (date 2026 11 2)
#guard s057_c_lastDay noHolidays (date 2013 6 13) none == none
#guard (s057_c_lastDay noHolidays (date 2013 6 14) none).isSome
#guard s057_c_extensionDays (some { days := 60, inWriting := false }) == 0
#guard s057_c_extensionDays (some { days := 90 }) == 60
-- "Not later than": the last day itself is in time.
#guard !decisionLate (decisionLastDay noHolidays true (date 2026 1 5)) (date 2026 9 2)
#guard decisionLate (decisionLastDay noHolidays true (date 2026 1 5)) (date 2026 9 3)
#guard lateDecisionStands (some (date 2026 9 2)) (date 2026 9 3)

#guard s057_b_complied noHolidays (date 2026 1 5)
  { dueNotice := true, heldHearing := true, decided := some (date 2026 7 6) }
#guard !s057_b_complied noHolidays (date 2026 1 5)
  { dueNotice := true, heldHearing := true, decided := some (date 2026 7 6), chargedParties := 1 }
-- § 21.255(a): good cause for a non-employee's attendance, not for documents.
#guard s057_b_maySubpoena .attendanceAtHearing true true false &&
  !s057_b_maySubpoena .attendanceAtHearing true false false
#guard s057_b_maySubpoena .documentsAtHearing true false false &&
  !s057_b_maySubpoena .documentsAtHearing false false false
-- § 21.255(b): a deposition must be allowed, and a non-employee's needs good cause.
#guard s057_b_maySubpoena (.deposition true) true false true &&
  !s057_b_maySubpoena (.deposition true) true false false &&
  !s057_b_maySubpoena (.deposition false) true true false
#guard !s057_c_disclosureIsOffense true true && s057_c_disclosureIsOffense true false

#guard s057_f1 [.audibleElectronicRecording, .writtenTranscript]
#guard !s057_f1 [.writtenTranscript, .summaryNotes]

-- (d): the amendment's first day.
#guard dTextOn (date 2025 12 3) == some .original
#guard dTextOn (date 2025 12 4) == some .hb8of2025
#guard s057_d_proper { filed := date 2026 3 2 }
#guard !s057_d_proper { filed := date 2026 3 2, forum := .otherDistrictCourt }
#guard !s057_d_proper { filed := date 2026 3 2, servedCommissionerWithCitation := false }
#guard !s057_d_proper { filed := date 2026 3 2, petitionStatesAct := false }
#guard s057_d_may { filed := date 2025 12 3, act := { source := .otherLaw } }
#guard !s057_d_may { filed := date 2025 12 4, act := { source := .otherLaw } }
#guard s057_d_may { filed := date 2026 3 2, act := { source := .madeAppealableByAnotherSection } }
#guard !s057_d_may { filed := date 2026 3 2, matter := .termContractNonrenewal }
#guard !s057_d_may { filed := date 2026 3 2, matter := .probationaryEndOfContract }
#guard !s057_d_proper { filed := date 2026 3 2, matter := .detachmentAnnexation true true }
#guard s057_d_may { filed := date 2026 3 2, matter := .detachmentAnnexation true false }
#guard s057_d_may { filed := date 2026 3 2, matter := .placementReview false }
#guard !s057_d_may { filed := date 2026 10 1,
                     finalElsewhere := some (.thirdGradeFundingAdjustment, date 2026 9 1) }
#guard s057_d_filingDeadline { filed := date 2026 3 2 } == none
#guard s057_d_standard .general true == .substantialEvidence
#guard s057_d_standard .extracurricularEligibility true == .arbitraryOrCapricious
#guard s33081g_recordOnly .extracurricularEligibility && !s33081g_recordOnly .general

/-! ### What the text guarantees -/

/-- **A violation of school law needs no monetary harm; a contract violation
does.** -/
theorem contract_ground_needs_harm (p : Aggrievement)
    (h₁ : p.causesMonetaryHarm = false) (h₂ : p.wouldCauseMonetaryHarm = false) :
    s057_a2B p = false := by simp [s057_a2B, h₁, h₂]

/-- **(e) leaves (a) nowhere:** in an excepted matter there is an appeal only
through § 37.006(j). -/
theorem excepted_only_by_37006j (m : Matter) (p : Aggrievement) (h : s057_e m = true)
    (ha : mayAppealToCommissioner m p = true) : s37006j m = true := by
  cases m <;> simp_all [s057_e, s057_e1, s057_e2, mayAppealToCommissioner]

/-- **A subchapter G case has nothing under § 7.057.** -/
theorem subchapterG_nothing (m : Matter) (s : Subsection) (h : s057_e1 m = true) :
    sectionReaches m s = false := by
  cases m <;> simp_all [sectionReaches, s057_e, s057_e1, s057_e2, s37006j]

/-- **Two disapprovals end it**, whoever is aggrieved. -/
theorem both_disapprove_no_appeal (p : Aggrievement) :
    mayAppealToCommissioner (.detachmentAnnexation true true) p = false := rfl

/-- **A matter another section bars gets no appeal**: none to the commissioner,
no basis for a decision, and on the reading used none to district court. -/
theorem barred_nowhere (m : Matter) (p : Aggrievement) (againstDistrict : Bool) (c : CourtAppeal)
    (h : barredByAnotherSection m = true) (hc : c.matter = m) :
    mayAppealToCommissioner m p = false ∧ s057_basis m againstDistrict = none ∧
      s057_d_may c = false := by
  have hd : sectionReaches m .d = false := by simp [sectionReaches, h]
  refine ⟨?_, ?_, ?_⟩
  · cases m <;> simp_all [barredByAnotherSection, mayAppealToCommissioner]
  · cases m <;> simp_all [barredByAnotherSection, s057_basis]
  · simp [s057_d_may, hc, hd]

/-- **Under § 13.051(j) with one disapproval, only a party appeals.** -/
theorem one_disapproval_needs_party (src rcv : Bool) (p : Aggrievement) (h : src ≠ rcv)
    (hp : p.partyToProceedings = false) :
    mayAppealToCommissioner (.detachmentAnnexation src rcv) p = false := by
  cases src <;> cases rcv <;> simp_all [mayAppealToCommissioner]

/-- **Rolling never shortens the commissioner's time.** -/
theorem c_not_before_240 (holiday : Holidays) (filed l : Day) (ext : Option Extension)
    (h : s057_c_lastDay holiday filed ext = some l) : filed.plus 240 ≤ l := by
  unfold s057_c_lastDay at h
  split at h
  · injection h with h
    subst h
    refine Nat.le_trans ?_ (Day.le_rollPast _ _ _)
    show filed.n + 240 ≤ filed.n + (240 + s057_c_extensionDays ext)
    omega
  · cases h

/-- **No agreement adds more than 60 days.** -/
theorem extension_capped (ext : Option Extension) : s057_c_extensionDays ext ≤ 60 := by
  unfold s057_c_extensionDays
  split
  · split <;> omega
  · omega

/-- **The 2025 amendment only narrows (d)**, on either reading. -/
theorem amendment_narrows (a : ChallengedAct)
    (_h : s057_d_reaches .hb8of2025 a = true ∨ s057_d_reachesLastAntecedent a = true) :
    s057_d_reaches .original a = true := rfl

/-- **Two readings of the amended text.** An agency action taken under another law
may be appealed on the last-antecedent reading and not on the reading used. -/
theorem under_this_section_readings_differ :
    ∃ a : ChallengedAct, s057_d_reachesLastAntecedent a = true ∧
      s057_d_reaches .hb8of2025 a = false :=
  ⟨{ byCommissioner := false, source := .otherLaw }, by decide⟩

/-! ### What rests on a ruling, not on the words alone -/

/-- **Not a trial anew after a (c) decision.** The words of (d) say "all issues
of law and fact"; this comes from *Jenkins v. Crosby ISD*
(`CaseLaw.districtCourtStandard_ruling`), which the definition follows. -/
theorem record_review_is_not_trial_anew (m : Matter) :
    s057_d_standard m true ≠ .allIssuesOfLawAndFact := by
  unfold s057_d_standard
  split <;> simp

/-! ### Questions for case law -/

namespace CaseLaw

/-- `s057_d_standard`. -/
def districtCourtStandard : OpenQuestion where
  sections := [(.ED, "7.057")]
  question := "§ 7.057(d) says that at trial the court shall determine all issues of law and \
    fact. On appeal from a commissioner's decision of a district grievance, does the district \
    court try the matter anew, or review under the substantial evidence rule?"
  assumed := "It reviews under the substantial evidence rule (`s057_d_standard`)."

def districtCourtStandard_ruling : Ruling districtCourtStandard where
  citation := "Jenkins v. Crosby Indep. Sch. Dist., 537 S.W.3d 142, 148 (Tex. App.—Austin 2017)"
  opinion := 5288483
  court := .appeals
  words := "Our review of the Commissioner’s decision to affirm the decision of the Board is \
    governed by the same analysis as in the district court and before the Commissioner—the \
    familiar “substantial-evi- . dence” rule that is codified in Section 2001.174"
  holding := "The commissioner's decision affirming a board is reviewed under the substantial \
    evidence rule of Gov't Code § 2001.174, in the district court as on appeal."
  changed := false
  currency := "The 2025 amendment of § 7.057(d) added \"under this section\" to the first \
    sentence and left the sentence about trial unchanged. The appeal was from a decision under \
    (c), so the holding is used only there."

/-- `s057_a`, `mayGrantRelief`. -/
def districtDefaultNotJurisdictional : OpenQuestion where
  sections := [(.ED, "7.057")]
  question := "Does a person's failure to follow the district's grievance procedure, such as \
    filing late, deprive the commissioner of jurisdiction under § 7.057(a)?"
  assumed := "No: jurisdiction asks only what (a) asks (`s057_a`); the default goes to the \
    merits (`mayGrantRelief`)."

def districtDefaultNotJurisdictional_ruling : Ruling districtDefaultNotJurisdictional where
  citation := "Davis v. Morath, 624 S.W.3d 215 (Tex. 2021)"
  opinion := 4691389
  court := .highest
  words := "nothing in the statute conditions the Commissioner’s jurisdiction on the timeliness \
    or procedural validity of the complainant’s actions at the district level."
  holding := "The commissioner has jurisdiction of an appeal that fits § 7.057(a) although the \
    grievance was untimely in the district; the commissioner should then deny relief."
  changed := false
  currency := "§ 7.057(a) has not been amended since. § 26A.001(e)(9), added in 2025, requires \
    a district policy under chapter 26A to decide the merits \"notwithstanding procedural \
    errors\", which may change when relief is to be denied for such a grievance, not the \
    jurisdiction."

/-- `s057_a1_excused`, `Remedy.restsOnSchoolLawViolation`. -/
def constitutionalClaimNotOutside : OpenQuestion where
  sections := [(.ED, "7.057")]
  question := "Is a constitutional claim that necessarily asserts a failure to comply with \
    title 2 a remedy under a law outside titles 1 and 2, excused by § 7.057(a-1) from an \
    appeal to the commissioner?"
  assumed := "No (`s057_a1_excused`)."

def constitutionalClaimNotOutside_ruling : Ruling constitutionalClaimNotOutside where
  citation := "Clint Indep. Sch. Dist. v. Marquez, 487 S.W.3d 538 (Tex. 2016)"
  opinion := 3191899
  court := .highest
  words := "while the parents allege that the school district has violated their children’s \
    constitutional rights, they necessarily assert that the district did this by failing to \
    comply with title 2 of the Education Code. Thus, they are not pursuing claims “outside” of \
    title 2"
  holding := "Such a claim is not outside the school laws, so (a-1) does not excuse exhaustion; \
    a claim under an independent law that the school laws only reference or require compliance \
    with, such as the Open Meetings Act, is outside."
  changed := false
  currency := "§ 7.057(a-1), added in 2009, has not been amended since. McIntyre v. El Paso \
    Indep. Sch. Dist. (Tex. 2016), decided later, requires no appeal for constitutional claims \
    that do not rest on a violation of the school laws; (a-1) is not what it turns on."

/-- `sectionReaches` for a matter `barredByAnotherSection`. -/
def barredMatterInCourt : OpenQuestion where
  sections := [(.ED, "7.057"), (.ED, "13.051"), (.ED, "21.103")]
  question := "Where §§ 13.051(j) or 21.103(a) bar an appeal of a board's decision, may a person \
    still sue in district court under § 7.057(d), for example on the commissioner's dismissal of \
    an attempted appeal?"
  assumed := "No: (d) does not reach the matter (`sectionReaches`)."

/-- `mayAppealToCommissioner (.detachmentAnnexation false false)`. -/
def detachmentNeitherDisapproves : OpenQuestion where
  sections := [(.ED, "7.057"), (.ED, "13.051")]
  question := "§ 13.051(j) speaks of disapproval by one board or both. Where both approve the \
    petition, may an aggrieved person appeal to the commissioner under § 7.057(a)?"
  assumed := "The general test of § 7.057(a) applies (`mayAppealToCommissioner`, `s057_basis`)."

/-- `s057_d_standard` with `reviewsDistrictRecord := false`. -/
def standardOutsideRecordReview : OpenQuestion where
  sections := [(.ED, "7.057")]
  question := "On appeal under § 7.057(d) from a commissioner's act that did not review a \
    district record under (c), what weight does a court that shall determine all issues of law \
    and fact give the commissioner's findings?"
  assumed := "The section states none (`allIssuesOfLawAndFact`)."

/-- `s057_d_reaches`. -/
def underThisSectionLimitsBoth : OpenQuestion where
  sections := [(.ED, "7.057"), (.ED, "49.013")]
  question := "In § 7.057(d) as amended in 2025, does \"under this section\" limit both an \
    action of the agency and a decision of the commissioner, and does it include a decision \
    another statute makes appealable under § 7.057?"
  assumed := "Both are limited, and such a decision is included (`s057_d_reaches`, \
    `underThisSection`)."

/-- `dTextOn`. -/
def amendmentByFilingDate : OpenQuestion where
  sections := [(.ED, "7.057"), (.GV, "311.022")]
  question := "Which text of § 7.057(d) governs when the act appealed from, or the appeal to \
    the commissioner, came before December 4, 2025 and the court case was pending or filed \
    after it?"
  assumed := "The text in force when the petition is filed in court (`dTextOn`)."

/-- `s057_d_filingDeadline`. -/
def noFilingDeadlineInSection : OpenQuestion where
  sections := [(.ED, "7.057"), (.GV, "2001.176")]
  question := "§ 7.057(d) states no time to file in district court. Is there one, for example \
    the 30 days of Gov't Code § 2001.176(a)?"
  assumed := "None is applied (`s057_d_filingDeadline`)."

/-- `lateDecisionStands`. -/
def lateCommissionerDecision : OpenQuestion where
  sections := [(.ED, "7.057")]
  question := "What follows when the commissioner misses the deadline of § 7.057(b) or (c)?"
  assumed := "The later decision still stands (`lateDecisionStands`)."

/-- `s057_c_extensionDays`. -/
def overlongExtension : OpenQuestion where
  sections := [(.ED, "7.057")]
  question := "Under § 7.057(c), does a written agreement to extend by more than 60 days \
    extend by 60 days or not at all, and is a weekend rule applied before the extension?"
  assumed := "By 60 days, with the weekend and holiday rule applied once at the end \
    (`s057_c_extensionDays`, `s057_c_lastDay`)."

/-- `decisionLastDay` for a § 13.051(j) appeal. -/
def detachmentDeadline : OpenQuestion where
  sections := [(.ED, "7.057"), (.ED, "13.051")]
  question := "Is a de novo appeal under § 13.051(j) due under the 240 days of § 7.057(c) or \
    the 180 days of (b)?"
  assumed := "The 240 days of (c), as an appeal against a school district (`decisionLastDay`)."

theorem barredMatterInCourt_settled : Settled barredMatterInCourt := sorry
theorem detachmentNeitherDisapproves_settled : Settled detachmentNeitherDisapproves := sorry
theorem standardOutsideRecordReview_settled : Settled standardOutsideRecordReview := sorry
theorem underThisSectionLimitsBoth_settled : Settled underThisSectionLimitsBoth := sorry
theorem amendmentByFilingDate_settled : Settled amendmentByFilingDate := sorry
theorem noFilingDeadlineInSection_settled : Settled noFilingDeadlineInSection := sorry
theorem lateCommissionerDecision_settled : Settled lateCommissionerDecision := sorry
theorem overlongExtension_settled : Settled overlongExtension := sorry
theorem detachmentDeadline_settled : Settled detachmentDeadline := sorry

end CaseLaw

end TxLaw.Rules.ED.CommissionerAndJudicialReview
