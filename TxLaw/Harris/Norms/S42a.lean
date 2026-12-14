import TxLaw.Harris.Norm
import TxLaw.Harris.Rules.PoolSpa
import TxLaw.Harris.Rules.PoolSpa2
import TxLaw.Harris.Rules.TaxAbatement

/-!
# Norms of shard S42a

First half of shard S42: the end of Chapter 43 (Pool and Spa Safety, Order of
11-15-2022: denial, suspension and revocation with notice and hearing,
reinstatement, appeals, penalties, injunction, fees and the fund, enforcement
and closures, severability, effective date, Exhibit A fees) and Subchapter 44A
(Guidelines and Criteria for Granting Tax Abatement in a Reinvestment Zone,
re-adopted 4/25/2023), formalized as `TxLaw.Harris.Norm.Norm`s following
`data/harris/norms/BRIEF.md`. The second half (44C, 48A, 48B) is `S42b`.

Findings recorded as `issues`:
* Ch 43 Sec 6A cites "Texas Health & Safety Code Section 341.064(0)", a zero
  for the letter (o) (Sec 8 B(2) and Sec 9 print "(o)").
* Ch 43 Sec 6A attaches a closure order to a *suspension*; Sec 6F's second
  paragraph attaches one to a *revocation*.
* Ch 43 Sec 6F lets a former holder seek reinstatement "of a suspended or
  denied permit" but names the conditions "that led to the suspension or
  revocation"; the Executive Director's reinstatement test names only "the pool
  or artificial swimming lagoon".
* Ch 43 Sec 6B, Sec 12 (Severability) and Exhibit A line 1 repeat Ch 20 (food
  rules) word for word (clusters D028, D032, D184), but "these rules" there
  are the food establishment rules: the SameAs is refused and they are
  formalized here in full.
* Ch 43 Sec 6C/6D/6E differ from Ch 20 Sec 5C/5D/5E (clusters D029-D031) in
  the facility named and in 6C's added "in person or emailed" delivery; Sec
  6E's cessation duty names only "a pool or artificial swimming lagoon permit".
* Ch 43 Sec 7 names no time limit for an appeal to the Health Authority.
* Ch 43 Sec 8 A(2) leaves the Class C fine to "a fine set forth by the Justice
  of the Peace"; A(3)'s enhanced punishment ($10-$1,000 and 30 days' jail)
  exceeds a Class C misdemeanor (Penal Code 12.23) and speaks of "an offense
  under this chapter"; B(4) raises the civil penalty for one who "has
  previously violated this section" and speaks of "the trial of the
  defendant" for a civil penalty.
* Ch 43 Sec 9's injunction names "a swimming pool, spa, interactive water
  features and fountains" but not an artificial swimming lagoon.
* Ch 43 Sec 10A: fees "set by PHS" but the schedule is "authorized by
  Commissioners Court"; "scheduled of fees" misprint. Sec 10C "therefore" for
  "thereof".
* Ch 43 Sec 11 A's closure list omits artificial swimming lagoons, though the
  next sentence locks lagoon gates; the disinfectant minimums are left to the
  Texas Department of State Health Services.
* Ch 43: two provisions are labelled "Sec 12" (Severability, Effective Date).
* Ch 43 Exhibit A prices the pool/spa permit "per separate filter system"
  while Sec 3A requires a permit "for each pool"; no fourth re-inspection fee.
* Ch 44A Sec 1 "Base Year Value" prints "January I"; "Convergence Technology
  Facility" and "Green Industries Facility" are defined as companies, not
  facilities; Sec 2 lists a "Brownfield Site", Sec 1 defines a "Brownfield
  Facility".
* Ch 44A Sec 2 cross-refers to "Section 2(g)", "h. 4." and "f. 1." though the
  text prints no letters; read as the Basic Qualifications, Taxability item 4
  and Value and Term item 1, as the rules block does.
* Ch 44A Sec 2 "Value and Term": the cap of $1 million per job never binds
  against the $1 million minimum value requirement only when jobs are few;
  "Adjusted Cap" is undefined there; the census-tract incentives (up to 10 %,
  up to 20 % increase) have no overall ceiling above the 50 % base rate, and
  "2 % increase" can be read as points or as a relative increase.
* Ch 44A Sec 2 line 9 differs from line 8 (cluster D449) only in the
  requirement (employment creation and retention vs minimum value); Sec 3
  line 17 differs from Sec 2 line 19 (cluster D450): it drops the fair chance
  hiring requirement.
* Ch 44A Sec 2 "Current Amount Eligible for Abatement" is conditional on being
  at least the value of eligible property, with no rule for the other case;
  "Current Property Value" is fixed "for the year in which the Abatement
  Agreement is executed", not the current year.
* Ch 44A Sec 2 LEED: investment figures given only for Platinum and Basic; "a
  commercial with the Basic Certification" lacks a noun; the final-year
  increase is "up to $1,000".
* Ch 44A Sec 2 cites "the Patient Protections and Affordable Care Act".
* Ch 44A Sec 3 asks for "a passed inspection report ... including
  non-compliance issues identified"; its timeliness test (before any public
  expression of a siting decision) differs from the bar in the same section
  (application after construction commenced).
* Ch 44A Sec 6(3) "as set out in herein".
* Ch 44A Sec 8: indebtedness is an absolute bar though consent "shall not be
  unreasonably withheld"; Sec 9 bars an abatement only if every competing
  county has agreed to forgo incentives.
* Ch 44A Sec 10: the guidelines were to remain in effect until April 24, 2025;
  the code still carries them.
-/

namespace TxLaw.Harris.Norms.S42a

open TxLaw TxLaw.Rules TxLaw.Harris.Norm

/-- The provisions of shard S42a: the first 28 items of shard S42 as generated
by `python3 -I tools/harris_shards.py . lean S42`; do not edit. -/
def items : List (Nat × String) := [
  (43, "Sec_6A_Permit_Hearings"),
  (43, "Sec_6B_Service_Of_Notice"),
  (43, "Sec_6C_Right_To_Request_A_Hearing"),
  (43, "Sec_6D_Hearing_Procedures"),
  (43, "Sec_6E_Findings_Of_The_Hearing"),
  (43, "Sec_6F_Reinstatement"),
  (43, "Sec_7_Appeals"),
  (43, "Sec_8_Penalties"),
  (43, "Sec_9_Injunction"),
  (43, "Sec_10A_Set_By_PHS"),
  (43, "Sec_10B_Collected_At_Application"),
  (43, "Sec_10C_Accounting"),
  (43, "Sec_10D_Fund"),
  (43, "Sec_11_Enforcement,_Pools_And_Spas"),
  (43, "Sec_12,_Severability,_Pools_And_Spas"),
  (43, "Sec_12_Effective_Date"),
  (43, "Exhibit_A,_Pool,_Spa,_Lagoon_Fees"),
  (44, "Subchapter_44A_-_Tax_Abatement"),
  (44, "Sec_1_Definitions_Tax_Abatement"),
  (44, "Sec_2_Abatement_Authorized"),
  (44, "Sec_3_Application"),
  (44, "Sec_4_Public_Hearing_And_Approval"),
  (44, "Sec_5_Agreement"),
  (44, "Sec_6_Recapture"),
  (44, "Sec_7_Administration"),
  (44, "Sec_8_Assignment"),
  (44, "Sec_9_Non-Compete_Agreements"),
  (44, "Sec_10_Sunset_Provision,_Tax_Abatements")]

/-! ## Chapter 43: Pool and Spa Safety (end) -/

def s6A (l : List Nat) : Src := src 43 "Sec_6A_Permit_Hearings" l
def s6B (l : List Nat) : Src := src 43 "Sec_6B_Service_Of_Notice" l
def s6C (l : List Nat) : Src := src 43 "Sec_6C_Right_To_Request_A_Hearing" l
def s6D (l : List Nat) : Src := src 43 "Sec_6D_Hearing_Procedures" l
def s6E (l : List Nat) : Src := src 43 "Sec_6E_Findings_Of_The_Hearing" l
def s6F (l : List Nat) : Src := src 43 "Sec_6F_Reinstatement" l
def s7 (l : List Nat) : Src := src 43 "Sec_7_Appeals" l
def s8 (l : List Nat) : Src := src 43 "Sec_8_Penalties" l
def s9 (l : List Nat) : Src := src 43 "Sec_9_Injunction" l
def s11 (l : List Nat) : Src := src 43 "Sec_11_Enforcement,_Pools_And_Spas" l
def s12sev (l : List Nat) : Src := src 43 "Sec_12,_Severability,_Pools_And_Spas" l
def exA (l : List Nat) : Src := src 43 "Exhibit_A,_Pool,_Spa,_Lagoon_Fees" l

def phs : Party := .dept "PHS"
def execDir : Party := .official "Executive Director of PHS"
def holder : Party := .role "permit holder"
def eph : Party := .dept "Environmental Public Health (EPH), PHS"
def examiner : Party := .official "Hearing Examiner"
def healthAuthority : Party := .official "Health Authority"
def operator : Party := .role "certified pool operator retained by the permit holder"

/-- Ch 20 food-rule canonicals of the near-duplicate clusters. -/
def c5C (l : List Nat) : Ref := .county 20 "Sec_5C_Right_To_Request_A_Hearing" l
def c5D (l : List Nat) : Ref := .county 20 "Sec_5D_Hearing_Procedures" l
def c5E (l : List Nat) : Ref := .county 20 "Sec_5E_Findings_Of_The_Hearing" l

/-- Why an identical Ch 20 text is not a SameAs here. -/
def refusedSameAs (cluster : String) (canon : String) : Issue :=
  .ambiguous s!"identical to {canon} (cluster {cluster}), but \"these rules\" there are the Ch 20 food establishment rules and here the Ch 43 pool and spa rules: SameAs refused, formalized in full"

def ch43 : List Norm := [
  -- Sec 6A
  { id := "43.6A.deny", src := s6A [1], kind := .power, who := phs, whom := some holder,
    act := "deny, suspend, or revoke any pool, spa, interactive water features and fountains or artificial swimming lagoon system permit",
    cond := [.any [.fact "the holder of the permit does not comply with State law and regulations and these rules",
                   .fact "the operation of the facility otherwise constitutes a substantial hazard to public health"]],
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6AGrounds] },
  { id := "43.6A.usual", src := s6A [1], kind := .procedure, who := phs,
    act := "denying, suspending, or revoking a permit for a pool system is usually initiated as a result of a series of inspections, but may result in response to a single incident" },
  { id := "43.6A.hearingFirst", src := s6A [1], kind := .procedure, who := phs,
    act := "a permit may be denied, suspended, or revoked only after notice and an opportunity for a hearing, as described in this Section, has been given",
    refs := [.county 43 "Sec_6B_Service_Of_Notice" [1], .county 43 "Sec_6C_Right_To_Request_A_Hearing" [1]],
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6AMayAct, ``TxLaw.Harris.Rules.PoolSpa2.no_action_without_hearing] },
  { id := "43.6A.closure", src := s6A [1], kind := .power, who := execDir,
    act := "accompany the suspension of a permit with an order closing the pool, spa, interactive water features and fountains or artificial swimming lagoon to the public for a period of time specified in the order",
    cond := [.fact "a permit is suspended"],
    vals := [⟨"closure period", .eq (.param "period of time specified in the order" execDir)⟩],
    refs := [.state .HS "341.064"],
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6AClosureMayAccompany, ``TxLaw.Harris.Rules.PoolSpa2.closure_attaches_to_different_actions],
    issues := [.typo "cites \"Section 341.064(0)\": a zero for subsection (o), which Sec 8 B(2) and Sec 9 print as \"(o)\"",
               .conflict (.county 43 "Sec_6F_Reinstatement" [2]) "here the closure order accompanies a suspension; Sec 6F attaches a closure order to a revocation"] },
  -- Sec 6B (identical to Ch 20 Sec 5B, refused)
  { id := "43.6B.served", src := s6B [1], kind := .procedure, who := phs, whom := some holder,
    act := "a notice of the right to request a hearing, provided for in these rules, is properly served when it is hand delivered or sent electronically to the permit holder or person in charge, or when it is sent by registered or certified mail, return-receipt requested, to the last known address of the holder of the permit",
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6BProperlyServed, ``TxLaw.Harris.Rules.PoolSpa2.regular_mail_never_serves],
    issues := [refusedSameAs "D028" "Ch 20 Sec 5B (Service of Notice)"] },
  { id := "43.6B.file", src := s6B [1], kind := .obligation, who := phs,
    act := "file a copy of the notice in the records of PHS",
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6BProperlyServed, ``TxLaw.Harris.Rules.PoolSpa2.unfiled_never_served],
    issues := [refusedSameAs "D028" "Ch 20 Sec 5B (Service of Notice)",
               .ambiguous "\"must be filed\" is passive; the rules block reads filing as a condition of proper service"] },
  -- Sec 6C
  { id := "43.6C.request", src := s6C [1], kind := .permission, who := holder,
    within := ["43.6C.requestDays"], hence := ["43.6C.schedule"],
    act := "request a hearing to appeal the findings that conditions are not acceptable for continuing operation of the pool, spa, interactive water features and fountains or artificial swimming lagoon system",
    issues := [.differs (c5C [1]) "D029" "the food rule says \"continuing operation as a food establishment\""] },
  { id := "43.6C.requestDays", src := s6C [1], kind := .deadline, who := holder,
    lest := ["43.6C.default"], hence := ["43.6C.schedule"],
    act := "request such a hearing",
    timing := [.within (qty 3 .businessDay) "receipt of the notice"],
    model := [``TxLaw.Harris.Rules.PoolSpa.sec6CRequestDays] },
  { id := "43.6C.writing", src := s6C [1], kind := .procedure, who := holder, whom := some eph,
    act := "make the request in writing; it may be delivered in person or emailed or faxed to the offices of Environmental Public Health (EPH), PHS; sent by registered or certified mail, return receipt requested; or delivered to EPH by other documentable means",
    issues := [.differs (c5C [1]) "D029" "adds delivery \"in person or emailed\"; the food rule says \"may be delivered or faxed\""] },
  { id := "43.6C.schedule", src := s6C [1], kind := .procedure, who := eph,
    act := "upon request for the hearing by the permit holder, schedule a hearing at a date and time specified by EPH" },
  { id := "43.6C.holdWithin", src := s6C [1], kind := .deadline, who := .inferred eph,
    hence := ["43.6E.prepare"],
    act := "hold the hearing",
    timing := [.within (qty 15 .businessDay) "receipt of the permit holder's request for a hearing"],
    model := [``TxLaw.Harris.Rules.PoolSpa.sec6CHearingDays, ``TxLaw.Harris.Rules.PoolSpa.hearing_within_18_business_days],
    issues := [.gap "the hearing must be held, but the text does not say who holds it; read as EPH, which schedules it (a Hearing Examiner presides under Sec 6D)"] },
  { id := "43.6C.notify", src := s6C [1], kind := .obligation, who := .inferred eph, whom := some holder,
    act := "deliver written notification of the hearing date and time to the permit holder by regular mail, facsimile, or electronic mail",
    except := [.fact "the permit holder fails to request a hearing"],
    issues := [.gap "passive voice: who delivers the notification is not said; read as EPH, which sets the hearing date and time"] },
  { id := "43.6C.default", src := s6C [1], kind := .penalty, who := holder,
    act := "the permit holder fails to request a hearing or fails to appear at a scheduled hearing: the permit will be denied, suspended, or revoked",
    sanctions := [.denyPermit, .suspendPermit, .revokePermit],
    issues := [.gap "which of denial, suspension or revocation follows is not said"] },
  -- Sec 6D
  { id := "43.6D.preside", src := s6D [1], kind := .obligation, who := examiner,
    act := "preside over the proceedings, including the administration of oath to all parties giving testimony",
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6DProper] },
  { id := "43.6D.attend", src := s6D [1], kind := .permission,
    who := .eachOf [.agentOf phs, holder, .agentOf holder, examiner],
    act := "be present at the hearing (the permit holder's representatives include attorneys)",
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6DMayAttend] },
  { id := "43.6D.record", src := s6D [1], kind := .obligation, who := .unspecified,
    act := "electronically record the proceedings of the hearing",
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6DProper] },
  { id := "43.6D.review", src := s6D [2], kind := .permission, who := .role "representatives of PHS",
    act := "at the hearing, review each inspection report leading to the denial, suspension, or revocation of the permit demonstrating the pool, spa, interactive water features and fountains or artificial swimming lagoon's lack of compliance with State law, rules adopted under State law, or rules adopted by the County",
    issues := [.differs (c5D [2]) "D030" "the food rule speaks of \"the food establishment's lack of compliance\""] },
  { id := "43.6D.present", src := s6D [2], kind := .permission, who := .anyOf [holder, .agentOf holder],
    act := "present facts or circumstances as to why the permit should not be denied, suspended, or revoked" },
  { id := "43.6D.witnesses", src := s6D [2], kind := .permission, who := .eachOf [phs, holder],
    act := "call witnesses to testify and cross-examine each other's witnesses" },
  -- Sec 6E
  { id := "43.6E.prepare", src := s6E [1], kind := .obligation, who := .unspecified,
    hence := ["43.6E.final"],
    act := "prepare a written summary of the hearing, the Hearing Examiner's recommendation to the Executive Director of PHS stating measures to be taken, and letter to be addressed and delivered to the permit holder detailing the Executive Director's orders for the establishment",
    issues := [.differs (c5E [1]) "D031" "drops the article \"a\" before \"letter\"; no change of meaning",
               .gap "passive voice: who prepares the summary, recommendation and letter is not said"] },
  { id := "43.6E.final", src := s6E [2], kind := .obligation, who := execDir,
    act := "make a final finding based upon the findings and recommended orders of the Hearing Examiner" },
  { id := "43.6E.sustain", src := s6E [2], kind := .obligation, who := execDir,
    hence := ["43.6E.copy"],
    act := "sustain, modify, or rescind any notice or order considered in the hearing" },
  { id := "43.6E.copy", src := s6E [2], kind := .obligation, who := .unspecified, whom := some holder,
    act := "give the permit holder a copy of the letter and a copy of the hearing proceedings/findings",
    cond := [.fact "upon the Executive Director's approval and signature"] },
  { id := "43.6E.file", src := s6E [2], kind := .obligation, who := phs,
    act := "place a signed copy of the letter that is obtained by PHS along with the hearing proceedings/findings in the establishment's permanent file" },
  { id := "43.6E.cease", src := s6E [3], kind := .obligation, who := .role "establishment",
    lest := ["43.8.A2.classC", "43.8.B1.civil", "43.8.B2.permitting", "43.6E.enforce", "43.9.enjoin"],
    act := "cease all operations related to the requirement of a pool or artificial swimming lagoon permit",
    cond := [.fact "the Executive Director orders a formal permit denial, or suspends or revokes the permit"],
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6EMustCease],
    issues := [.differs (c5E [3]) "D031" "the food rule says \"a food permit\"",
               .gap "names only a pool or artificial swimming lagoon permit, not a spa or interactive water features and fountains permit"] },
  { id := "43.6E.enforce", src := s6E [3], kind := .obligation, who := phs,
    act := "seek further enforcement action through the use of citations and/or referral to the County Attorney's Office for civil penalties or injunctive relief",
    cond := [.fact "the pool, spa, interactive water features and fountains or artificial swimming lagoon continues to operate during the permit denial, suspension, or revocation period"],
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6EEnforcementWarranted],
    issues := [.differs (c5E [3]) "D031" "the food rule says \"if the food establishment continues to operate\""] },
  -- Sec 6F
  { id := "43.6F.apply", src := s6F [1], kind := .permission, who := .role "former permit holder",
    hence := ["43.6F.reinstate"],
    act := "apply for reinstatement of a suspended or denied permit by demonstrating that all reasons and/or conditions that led to the suspension or revocation have been corrected and that corrections and controls have been implemented to prevent recurrence of conditions in violation",
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6FReinstatable, ``TxLaw.Harris.Rules.PoolSpa2.sec6FConditionsNamed,
              ``TxLaw.Harris.Rules.PoolSpa2.reinstatement_kinds_disagree],
    issues := [.ambiguous "reinstatement is open for \"a suspended or denied permit\", but the conditions named are those \"that led to the suspension or revocation\": whether a revoked permit can be reinstated is unclear"] },
  { id := "43.6F.reinstate", src := s6F [1], kind := .power, who := execDir,
    act := "reinstate the permit",
    cond := [.fact "PHS has determined that the pool or artificial swimming lagoon no longer poses a risk to public health and safety"],
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6FMayReinstate, ``TxLaw.Harris.Rules.PoolSpa2.no_reinstate_with_risk],
    issues := [.gap "the risk test names only a pool or artificial swimming lagoon, not a spa or interactive water features and fountains"] },
  { id := "43.6F.exam", src := s6F [1], kind := .power, who := execDir, whom := some operator,
    act := "require the certified pool operator retained by the permit holder to demonstrate, by passing a written examination covering the pool sanitation requirements found in Texas Administrative Code, Title 25, Chapter 265, Subchapter L, that they possess a minimum essential knowledge of pool management, operations and maintenance including an acceptable knowledge of State and Harris County and local laws, ordinances and rules",
    cond := [.fact "the operator's current license has not expired"],
    refs := [.ext "Texas Administrative Code, Title 25, Chapter 265, Subchapter L"],
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6FOperatorDuties],
    issues := [.typo "\"the pool sanitation requirements of the requirements found in\": doubled \"requirements\""] },
  { id := "43.6F.examFail", src := s6F [1], kind := .obligation, who := operator,
    lest := ["43.8.A2.classC", "43.8.B1.civil"],
    act := "attend an approved pool operator training course and pass a written examination",
    cond := [.fact "the operator failed the written examination"],
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6FOperatorDuties],
    issues := [.gap "who approves the training course is not said"] },
  { id := "43.6F.expired", src := s6F [1], kind := .obligation, who := .role "operator with an expired license",
    lest := ["43.8.A2.classC", "43.8.B1.civil"],
    act := "attend a training course and pass a written examination",
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6FOperatorDuties, ``TxLaw.Harris.Rules.PoolSpa2.expired_always_trains] },
  { id := "43.6F.reapply", src := s6F [1], kind := .obligation, who := .role "person re-applying for a permit under this section",
    lest := ["43.8.A2.classC", "43.8.B1.civil", "43.8.B2.permitting"],
    act := "is subject to all requirements as stated in these rules" },
  { id := "43.6F.close", src := s6F [2], kind := .power, who := phs,
    act := "by order close the pool, spa, interactive water features and fountains or artificial swimming lagoon for a period of time specified in the order, until the owner demonstrates after application for a new permit, any required examination and training, re-inspection of the pool, and/or plan review that the permit holder has complied with the permitting and inspection requirements, including the sanitary conditions imposed by Texas Health & Safety Code Section 341.064",
    cond := [.fact "after the revocation of a permit for violation of a permitting or inspection requirement imposed by these rules"],
    vals := [⟨"closure period", .eq (.param "period of time specified in order" phs)⟩],
    refs := [.state .HS "341.064"],
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec6FClosureMayAttach, ``TxLaw.Harris.Rules.PoolSpa2.sec6FMayReopen],
    issues := [.ambiguous "the closure runs \"for a period of time specified in order, until\" the owner demonstrates compliance: whether the fixed period or the demonstration ends it is unclear",
               .conflict (.county 43 "Sec_6A_Permit_Hearings" [1]) "Sec 6A gives the closing power to the Executive Director with a suspension; here PHS closes after a revocation"] },
  -- Sec 7
  { id := "43.7.appeal", src := s7 [1, 2, 3], kind := .permission, who := .role "person aggrieved by an action of PHS made pursuant to this order",
    hence := ["43.7.sustain"],
    whom := some healthAuthority,
    act := "appeal such action to the Health Authority",
    cond := [.fact "all the appropriate steps required of the aggrieved person by the terms and conditions of this rule have been met",
             .fact "the aggrieved person has made a conscientious effort to resolve the problem with the PHS"],
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec7MayAppeal, ``TxLaw.Harris.Rules.PoolSpa2.appeal_needs_effort],
    issues := [.gap "no time limit or form for the appeal is given",
               .ambiguous "\"this order\" and \"this rule\" are used for the Ch 43 rules"] },
  { id := "43.7.final", src := s7 [3], kind := .procedure, who := healthAuthority,
    act := "the decision of the Health Authority is final",
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec7Final] },
  { id := "43.7.sustain", src := s7 [3], kind := .obligation, who := healthAuthority,
    hence := ["43.7.report"],
    act := "in its final decision, sustain, modify or rescind any notice or order considered" },
  { id := "43.7.report", src := s7 [3], kind := .obligation, who := .inferred healthAuthority, whom := some (.role "aggrieved party"),
    act := "furnish a written report of the decision to the aggrieved party",
    issues := [.gap "passive voice: who furnishes the report, and when, is not said; read as the Health Authority, whose decision it is"] },
  -- Sec 8
  { id := "43.8.authority", src := s8 [1], kind := .record,
    act := "the criminal and civil penalties of Sec 8 for violations of these rules are authorized by Texas Health & Safety Code Sections 341.091 - 341.092, as amended",
    refs := [.state .HS "341.091", .state .HS "341.092"] },
  { id := "43.8.A1.offense", src := s8 [3], kind := .prohibition, who := .anyPerson,
    lest := ["43.8.A2.classC", "43.8.A3.enhanced", "43.8.A4.eachDay", "43.8.B1.civil", "43.8.B2.permitting", "43.9.enjoin"],
    act := "violate any portion of these rules, including a permitting or inspection requirement imposed by these rules, or an order of the Executive Director closing the pool to the public for a period specified in the closure order" },
  { id := "43.8.A2.classC", src := s8 [4], kind := .penalty,
    act := "an offense under these rules or a regulation adopted by these rules",
    except := [.fact "otherwise noted or enhanced"],
    sanctions := [.offense (some .classC), .fine (.eq (.param "fine set forth by the Justice of the Peace" (.outside "Justice of the Peace")))],
    refs := [.norm "43.8.A1.offense", .state .PE "12.23"],
    model := [``TxLaw.Harris.Rules.PoolSpa.criminalMaxFine],
    issues := [.ambiguous "\"punishable by a fine set forth by the Justice of the Peace\": the amount is left to the court; a Class C misdemeanor carries a fine of up to $500 (Penal Code 12.23)"] },
  { id := "43.8.A3.enhanced", src := s8 [5], kind := .penalty,
    act := "an offense by a defendant shown on the trial to have been convicted of an offense under this chapter within a year before the date on which the offense being tried occurred: punished by a fine, confinement in jail, or both",
    cond := [.cmp "time since the prior conviction" (.le (qty 1 .year))],
    sanctions := [.fine (.between (usd 10) (usd 1000)), .jail (.le (qty 30 .day))],
    model := [``TxLaw.Harris.Rules.PoolSpa.criminalMaxFine, ``TxLaw.Harris.Rules.PoolSpa.criminalMinFine,
              ``TxLaw.Harris.Rules.PoolSpa.criminalMaxJailDays, ``TxLaw.Harris.Rules.PoolSpa.enhanced_exceeds_class_C],
    issues := [.conflict (.state .PE "12.23") "a Class C misdemeanor is punishable by fine only, up to $500; the enhanced punishment allows $1,000 and 30 days' jail (it tracks HS 341.091)",
               .ambiguous "\"an offense under this chapter\": Ch 43 of the county code or HS ch. 341"] },
  { id := "43.8.A4.eachDay", src := s8 [6], kind := .penalty,
    act := "a continuing violation", sanctions := [.eachDaySeparate] },
  { id := "43.8.B1.civil", src := s8 [8], kind := .penalty, who := .anyPerson,
    act := "a person who violates these rules shall be assessed a civil penalty",
    sanctions := [.civilPenalty (.between (usd 10) (usd 200))],
    refs := [.norm "43.8.B3.amount"],
    model := [``TxLaw.Harris.Rules.PoolSpa.civilRange] },
  { id := "43.8.B1.hoa", src := s8 [8], kind := .definition, term := "person (in a violation regarding Homeowner's Associations (HOA) and Condominium Associations)",
    act := "the president of an HOA or Condominium Association" },
  { id := "43.8.B2.permitting", src := s8 [9], kind := .penalty, who := .anyPerson,
    act := "a person who violates a permitting or inspection requirement imposed by these rules as authorized by HS 341.064(n), or a closure order issued by the Executive Director as authorized by HS 341.064(o), shall be assessed a civil penalty",
    sanctions := [.civilPenalty (.between (usd 10) (usd 200))],
    refs := [.state .HS "341.064", .norm "43.8.B3.amount"] },
  { id := "43.8.B3.amount", src := s8 [10], kind := .penalty,
    act := "a civil penalty under this section, for each violation and for each day of a continuing violation",
    sanctions := [.civilPenalty (.between (usd 10) (usd 200)), .eachDaySeparate],
    model := [``TxLaw.Harris.Rules.PoolSpa.civilRange, ``TxLaw.Harris.Rules.PoolSpa.civilMaxTotal] },
  { id := "43.8.B4.prior", src := s8 [11], kind := .penalty,
    act := "a defendant shown on the trial to have previously violated this section, for each violation and for each day of a continuing violation",
    cond := [.fact "the defendant has previously violated this section"],
    sanctions := [.civilPenalty (.between (usd 10) (usd 1000)), .eachDaySeparate],
    model := [``TxLaw.Harris.Rules.PoolSpa.civilRange, ``TxLaw.Harris.Rules.PoolSpa.civil_prior_five_times],
    issues := [.ambiguous "\"previously violated this section\": Sec 8 imposes no duties of its own; read as a prior violation of these rules",
               .ambiguous "speaks of \"the trial of the defendant\" for a civil penalty"] },
  -- Sec 9
  { id := "43.9.enjoin", src := s9 [1], kind := .power, who := .countyAttorney,
    whom := some (.role "owner of a swimming pool, spa, interactive water features and fountains"),
    act := "sue in district court to enjoin the owner from violating or threatening to violate these rules, or a permitting or inspection requirement of these rules, or a closure order issued by the Executive Director as authorized by HS 341.064(o), or from operating without a permit, if one is required",
    refs := [.state .HS "341.064"],
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec9MaySue],
    issues := [.gap "an owner of an artificial swimming lagoon is not named"] },
  { id := "43.9.civil", src := s9 [1], kind := .power, who := .countyAttorney,
    act := "seek in such civil action the assessment and recovery of a civil penalty, or both injunctive relief and a civil penalty",
    refs := [.state .HS "341.092"],
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec9MaySeek] },
  -- Sec 10A-10D
  { id := "43.10A.set", src := src 43 "Sec_10A_Set_By_PHS" [1], kind := .obligation, who := phs,
    act := "set the fees",
    issues := [.ambiguous "fees are \"set by PHS\", but the schedule is the one \"authorized by Commissioners Court\" in Exhibit A"] },
  { id := "43.10A.cap", src := src 43 "Sec_10A_Set_By_PHS" [1], kind := .prohibition, who := phs,
    act := "impose fees that exceed the reasonable cost of administering the program of permits, inspections, operator licenses, and enforcement of these rules",
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec10AWithinCost] },
  { id := "43.10A.exhibit", src := src 43 "Sec_10A_Set_By_PHS" [1], kind := .adoption,
    act := "the schedule of fees authorized by Commissioners Court is listed in Exhibit A, attached to and incorporated in these rules",
    refs := [.county 43 "Exhibit_A,_Pool,_Spa,_Lagoon_Fees"],
    issues := [.typo "\"the scheduled of fees\" for \"the schedule of fees\""] },
  { id := "43.10B.collect", src := src 43 "Sec_10B_Collected_At_Application" [1], kind := .obligation, who := phs,
    act := "collect all permit or inspection fees at the time of application",
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec10BTimely, ``TxLaw.Harris.Rules.PoolSpa2.collected_at_application_implies_paid_before_issue] },
  { id := "43.10C.account", src := src 43 "Sec_10C_Accounting" [1], kind := .obligation, who := phs,
    act := "keep an accurate accounting of all permit fees and other monies collected, the names of all persons upon whose account the same was paid, and the date and amount",
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec10CAccurate, ``TxLaw.Harris.Rules.PoolSpa2.sec10CEntryComplete],
    issues := [.typo "\"the date and amount, therefore\" for \"thereof\""] },
  { id := "43.10D.fund", src := src 43 "Sec_10D_Fund" [1], kind := .obligation, who := .countyTreasurer,
    act := "deposit the fees in a separate \"Swimming Pool Permit Fund\"",
    refs := [.state .LG "113.001", .state .LG "113.021", .state .LG "113.022"],
    model := [``TxLaw.Harris.Rules.PoolSpa2.sec10DSeparateFund] },
  -- Sec 11
  { id := "43.11.enforce", src := s11 [1], kind := .obligation,
    who := .anyOf [execDir, .agentOf execDir],
    act := "enforce the provisions of these Rules" },
  { id := "43.11.citations", src := s11 [2], kind := .power,
    who := .role "PHS employees who are not police officers but who have been trained to enforce the health and safety laws relating to food, water, waste control, general sanitation, or vector control",
    act := "issue citations for violations occurring in the unincorporated areas of Harris County, including areas in the extraterritorial jurisdiction of a municipality",
    refs := [.state .HS "121.031", .state .HS "121.032", .ext "Order of Harris County Commissioners Court of February 24, 1998"],
    issues := [.differs (.county 20 "Sec_12_Enforcement_Of_Food_Establishment_Regulations" [2]) "D185" "cites \"Section 121.031 and Section 121.032\" where the food rule says \"Sections 121.031 and 121.032\"; \"these Rules\" are the pool rules"] },
  { id := "43.11.citationContent", src := s11 [2], kind := .standard, who := .role "PHS employee issuing a citation",
    act := "a citation must state the name of the person cited, the violation charged, and the time and place the person is required to appear in court" },
  { id := "43.11.A.close", src := s11 [4, 5, 6, 7, 8, 9, 10], kind := .obligation, who := .inferred (.anyOf [execDir, .agentOf execDir]),
    hence := ["43.11.A.sign"],
    act := "close a public pool, spa or interactive water features and fountains",
    cond := [.any [.cmp "disinfectant level" (.lt (.paramRef "minimum disinfectant level" (.ext "minimums set by the Texas Department of State Health Services"))),
                   .cmp "pH" (.outside (dec 70 1 .pH) (dec 78 1 .pH)),
                   .fact "inability to see main drain, if applicable (poor visibility)",
                   .cmp "chlorine level" (.outside (dec 10 1 (.other "ppm")) (qty 8 (.other "ppm"))),
                   .fact "any other imminent health hazards"]],
    model := [``TxLaw.Harris.Rules.PoolSpa.mustClose, ``TxLaw.Harris.Rules.PoolSpa.mustCloseWater,
              ``TxLaw.Harris.Rules.PoolSpa.closePH, ``TxLaw.Harris.Rules.PoolSpa.closeChlorine,
              ``TxLaw.Harris.Rules.PoolSpa.closeDrain, ``TxLaw.Harris.Rules.PoolSpa.closureListNames,
              ``TxLaw.Harris.Rules.PoolSpa.closure_iff_out_of_band, ``TxLaw.Harris.Rules.PoolSpa.lagoon_not_in_closure_list],
    issues := [.gap "an artificial swimming lagoon is not in the closure list, though the next sentence locks lagoon gates",
               .gap "passive voice: who closes the facility is not said; read as the Executive Director or the Executive Director's authorized representative, who enforce these Rules (line 1)"] },
  { id := "43.11.A.sign", src := s11 [11], kind := .obligation, who := .inferred (.anyOf [execDir, .agentOf execDir]),
    act := "immediately post a closed sign, and lock the pool, spa, artificial swimming lagoon or interactive water features and fountains access gate(s) until all violations have been corrected",
    cond := [.fact "the facility is closed under Sec 11 A"],
    refs := [.norm "43.11.A.close"],
    model := [``TxLaw.Harris.Rules.PoolSpa.gateLockNames],
    issues := [.gap "passive voice: who posts the sign and locks the gates is not said; read as the enforcing Executive Director or authorized representative (line 1)"] },
  -- Sec 12 Severability (identical to Ch 20 Sec 13, refused)
  { id := "43.12.sev", src := s12sev [1], kind := .severability,
    act := "if any section, subsection, clause, phrase, or portion of these Rules is held invalid or unconstitutional by any court of competent jurisdiction, such portion is deemed a separate, distinct, and independent provision, and the holding does not affect the validity of the remaining portions of these Rules",
    issues := [refusedSameAs "D032" "Ch 20 Sec 13 (Severability, Food Regulations)"] },
  -- Sec 12 Effective date
  { id := "43.12.eff", src := src 43 "Sec_12_Effective_Date" [1], kind := .effective,
    act := "these regulations are in effect", timing := [.from_ (date 2023 1 1)],
    issues := [.typo "two provisions of Ch 43 carry the label \"Sec 12\" (Severability and Effective Date)"] },
  -- Exhibit A
  { id := "43.A.pay", src := exA [1], kind := .obligation, who := .role "applicant",
    lest := ["43.8.A2.classC", "43.8.B1.civil", "43.8.B2.permitting"],
    act := "pay the Exhibit A fees in connection with applications submitted pursuant to these Rules for the issuance or renewal of a permit",
    model := [``TxLaw.Harris.Rules.PoolSpa.fee],
    issues := [refusedSameAs "D184" "Ch 20 Sec 11 (Fees) line 1"] },
  { id := "43.A.poolSpa", src := exA [3, 4], kind := .fee, who := .role "applicant",
    act := "permit (swimming pool/spa), per separate filter system",
    vals := [⟨"permit fee", .eq (.per (usd 125) (.item "separate filter system"))⟩],
    model := [``TxLaw.Harris.Rules.PoolSpa.permitFee, ``TxLaw.Harris.Rules.PoolSpa.permit_count_and_fee_measure_differently],
    issues := [.ambiguous "charged \"per separate filter system\", while Sec 3A requires a permit \"for each pool\""] },
  { id := "43.A.iwf", src := exA [5, 6], kind := .fee, who := .role "applicant",
    act := "interactive water features and fountains permit",
    vals := [⟨"permit fee", .eq (usd 125)⟩], model := [``TxLaw.Harris.Rules.PoolSpa.fee] },
  { id := "43.A.lagoon", src := exA [6, 7], kind := .fee, who := .role "applicant",
    act := "permit (artificial swimming lagoon)",
    vals := [⟨"permit fee", .eq (usd 125)⟩], model := [``TxLaw.Harris.Rules.PoolSpa.fee] },
  { id := "43.A.reinsp1", src := exA [8, 9], kind := .fee, who := .role "permit holder",
    act := "1st re-inspection", vals := [⟨"re-inspection fee", .eq (usd 200)⟩],
    model := [``TxLaw.Harris.Rules.PoolSpa.reinspectionFee, ``TxLaw.Harris.Rules.PoolSpa.reinspection_escalates] },
  { id := "43.A.reinsp2", src := exA [9, 10], kind := .fee, who := .role "permit holder",
    act := "2nd re-inspection", vals := [⟨"re-inspection fee", .eq (usd 350)⟩],
    model := [``TxLaw.Harris.Rules.PoolSpa.reinspectionFee] },
  { id := "43.A.reinsp3", src := exA [11, 12], kind := .fee, who := .role "permit holder",
    act := "3rd re-inspection", vals := [⟨"re-inspection fee", .eq (usd 500)⟩],
    model := [``TxLaw.Harris.Rules.PoolSpa.reinspectionFee, ``TxLaw.Harris.Rules.PoolSpa.no_fourth_reinspection_fee],
    issues := [.gap "no fee is listed for a fourth or later re-inspection"] },
  { id := "43.A.planReview", src := exA [13, 14], kind := .fee, who := .role "applicant",
    act := "facility plan review", vals := [⟨"plan review fee", .eq (usd 125)⟩], model := [``TxLaw.Harris.Rules.PoolSpa.fee] },
  { id := "43.A.nonactive", src := exA [15, 16], kind := .fee, who := .role "owner of a nonactive pool",
    act := "nonactive pool surveillance", vals := [⟨"surveillance fee", .eq (usd 75)⟩], model := [``TxLaw.Harris.Rules.PoolSpa.fee] },
  { id := "43.A.planReinsp", src := exA [16, 17], kind := .fee, who := .role "applicant",
    act := "plan review re-inspection", vals := [⟨"re-inspection fee", .eq (usd 50)⟩], model := [``TxLaw.Harris.Rules.PoolSpa.fee] },
  { id := "43.A.ownership", src := exA [17, 18], kind := .fee, who := .role "new owner",
    act := "change of ownership", vals := [⟨"change of ownership fee", .eq (usd 125)⟩], model := [``TxLaw.Harris.Rules.PoolSpa.fee] },
  { id := "43.A.ownershipReinsp", src := exA [19, 20], kind := .fee, who := .role "new owner",
    act := "change of ownership re-inspection", vals := [⟨"re-inspection fee", .eq (usd 50)⟩], model := [``TxLaw.Harris.Rules.PoolSpa.fee] },
  { id := "43.A.duplicate", src := exA [20, 21], kind := .fee, who := .role "permit holder",
    act := "duplicate or replacement permit", vals := [⟨"duplicate permit fee", .eq (usd 40)⟩], model := [``TxLaw.Harris.Rules.PoolSpa.fee] },
  { id := "43.A.training", src := exA [21, 22], kind := .fee, who := .role "attendee",
    act := "pool training class", vals := [⟨"class fee", .eq (usd 50)⟩], model := [``TxLaw.Harris.Rules.PoolSpa.fee] }]

def ch43Asides : List Aside := [
  { src := s6A [2], kind := .history },
  { src := s6B [2], kind := .history },
  { src := s6C [2], kind := .history },
  { src := s6D [3], kind := .history },
  { src := s6E [4], kind := .history },
  { src := s6F [3], kind := .history },
  { src := s7 [4], kind := .history },
  { src := s8 [2, 7], kind := .caption },
  { src := s8 [12], kind := .history },
  { src := s9 [2], kind := .history },
  { src := src 43 "Sec_10A_Set_By_PHS" [2], kind := .history },
  { src := src 43 "Sec_10B_Collected_At_Application" [2], kind := .history },
  { src := src 43 "Sec_10C_Accounting" [2], kind := .history },
  { src := src 43 "Sec_10D_Fund" [2], kind := .history },
  { src := s11 [3], kind := .caption },
  { src := s11 [12], kind := .history },
  { src := s12sev [2], kind := .editorNote, refs := [.county 1 "Sec_11_Severability"] },
  { src := s12sev [3], kind := .history },
  { src := src 43 "Sec_12_Effective_Date" [2], kind := .history },
  { src := exA [2], kind := .caption }]

/-! ## Subchapter 44A: Tax Abatement -/

def pre (l : List Nat) : Src := src 44 "Subchapter_44A_-_Tax_Abatement" l
def d1 (l : List Nat) : Src := src 44 "Sec_1_Definitions_Tax_Abatement" l
def a2 (l : List Nat) : Src := src 44 "Sec_2_Abatement_Authorized" l
def a3 (l : List Nat) : Src := src 44 "Sec_3_Application" l
def a4 (l : List Nat) : Src := src 44 "Sec_4_Public_Hearing_And_Approval" l
def a5 (l : List Nat) : Src := src 44 "Sec_5_Agreement" l
def a6 (l : List Nat) : Src := src 44 "Sec_6_Recapture" l
def a7 (l : List Nat) : Src := src 44 "Sec_7_Administration" l
def r2 (l : List Nat) : Ref := .county 44 "Sec_2_Abatement_Authorized" l

def deeo : Party := .dept "Department of Economic Equity and Opportunity (DEEO)"
def hcad : Party := .outside "Harris County Appraisal District (HCAD)"
def owner : Party := .role "Owner (property owner and/or lessee party to the Agreement)"
def applicant : Party := .role "applicant"

/-- A Sec 1 definition. -/
def def1 (id : String) (line : List Nat) (term act : String) (vals : List Val := [])
    (model : List Lean.Name := []) (refs : List Ref := []) (issues : List Issue := []) : Norm :=
  { id := id, src := d1 line, kind := .definition, term := term, act := act, vals := vals,
    model := model, refs := refs, issues := issues }

/-- A basic qualification of Sec 2 (lead line 11 plus the item's line). -/
def qual (id : String) (line : Nat) (act : String) (vals : List Val := [])
    (model : List Lean.Name := []) (refs : List Ref := []) (issues : List Issue := []) : Norm :=
  { id := id, src := a2 [11, line], kind := .eligibility, who := .role "planned improvement (project)",
    act := act, vals := vals, model := model, refs := refs, issues := issues,
    gloss := "a basic qualification to be eligible for designation as a reinvestment zone and to receive tax abatement" }

def ch44pre : List Norm := [
  { id := "44A.pre.jobs", src := pre [2, 3, 4], kind := .purpose, who := .commissionersCourt,
    act := "the creation and retention of job opportunities that bring new wealth is the highest civic priority; new jobs and investments will benefit the area economy, provide needed opportunities, strengthen the real estate market and generate tax revenue to support local services; communities within Harris County must compete with other localities offering tax inducements" },
  { id := "44A.pre.limit", src := pre [5], kind := .purpose, who := .commissionersCourt,
    act := "any tax incentives would reduce needed tax revenue unless strictly limited in the application to new and existing industries that bring effective and equitable stimulus and economic opportunities to the region" },
  { id := "44A.pre.competition", src := pre [6], kind := .purpose, who := .commissionersCourt,
    act := "any tax incentives should not have a substantial adverse effect on the competitive position of existing companies operating in Harris County" },
  { id := "44A.pre.environment", src := pre [7], kind := .purpose, who := .commissionersCourt,
    act := "tax incentives should not be used to attract industries that have demonstrated a lack of commitment to protecting the environment and the health of those living in close proximity to the facility, but should be used to encourage projects designed to protect environmental and human health and reduce emissions" },
  { id := "44A.pre.primaryJobs", src := pre [8], kind := .purpose, who := .commissionersCourt,
    act := "abatement of property taxes, when offered to attract primary jobs in industries bringing investment from outside a community and that but for the incentive would not be economically feasible, has been shown to be an effective method of enhancing and diversifying an area's economy" },
  { id := "44A.pre.ch312", src := pre [9], kind := .record,
    act := "Chapter 312 of the Texas Tax Code requires an eligible taxing jurisdiction to establish Guidelines and Criteria as to eligibility for tax abatements prior to granting any tax abatement, to be unchanged for a two-year period unless amended by a three-quarters vote",
    vals := [⟨"period the guidelines stay unchanged", .eq (qty 2 .year)⟩, ⟨"vote to amend within the period", .ge (.frac 3 4 .count)⟩],
    refs := [.stateCh .TX "312"],
    issues := [.typo "the recital ends \"; an\" for \"; and\""] },
  { id := "44A.pre.coordination", src := pre [10], kind := .purpose, who := .commissionersCourt,
    act := "to assure a common, coordinated effort to promote economic development, Guidelines and Criteria should be adopted only through the cooperation of municipalities, taxing jurisdictions, and Harris County" },
  { id := "44A.pre.circulation", src := pre [11], kind := .record, who := .commissionersCourt,
    act := "Commissioners Court has approved the circulation of the Guidelines and Criteria to affected taxing jurisdictions for consideration as a common policy for all jurisdictions choosing to participate in tax abatement agreements" },
  { id := "44A.pre.adopt", src := pre [12], kind := .establishment, who := .county,
    act := "adopts these Guidelines and Criteria for granting tax abatements within reinvestment zones created in Harris County" }]

def ch44def : List Norm := [
  def1 "44A.1.abatement" [1] "Abatement" "partial exemption from ad valorem taxes of certain real property (including fixed-in-place machinery and equipment) in a reinvestment zone designated for economic development purposes",
  def1 "44A.1.agreement" [2] "Agreement" "a contractual agreement between a property owner and/or lessee (the Owner) and an eligible jurisdiction for the purposes of tax abatement",
  def1 "44A.1.baseYear" [3] "Base Year Value" "the greater of: the appraised value in the reinvestment zone on January 1 preceding the effective date of the tax abatement agreement plus the agreed upon value of eligible property improvements made after January 1 but before the effective date of the agreement; or the sales price if the property was conveyed subsequent to January 1"
    (vals := [⟨"Base Year Value", .eq (.max [.sum [.var "appraised value in the reinvestment zone on January 1 preceding the effective date of the agreement", .var "agreed upon value of eligible property improvements made after January 1 but before the effective date of the agreement"], .var "sales price, if the property was conveyed subsequent to January 1"])⟩])
    (model := [``TxLaw.Harris.Rules.TaxAbatement.baseYearValue])
    (issues := [.typo "prints \"January I\" for \"January 1\"",
                .ambiguous "\"whichever is greater\" can compare the sales price with the appraised value alone or with the appraised value plus improvements; the rules block takes the latter"]),
  def1 "44A.1.brownfield" [4] "Brownfield Facility" "real property, the expansion, redevelopment, or reuse of which may be complicated by the presence or potential presence of a hazardous substance, pollutant, or contaminant"
    (issues := [.ambiguous "Sec 2 lists a \"Brownfield Site\" as an authorized facility; read as this term"]),
  def1 "44A.1.wage" [5] "Competitive Market Wage" "the greatest of (a) the wage established through industry analysis, competitive markets and business financial evaluation, or prevailing wage rates; (b) an hourly wage of $15.00; or (c) the minimum hourly wage in effect at the time for Harris County employees"
    (vals := [⟨"Competitive Market Wage", .eq (.max [.var "wage established through industry analysis, competitive markets and business financial evaluation, or prevailing wage rates", .per (usd 15) .hour, .param "minimum hourly wage in effect at the time for Harris County employees" .commissionersCourt])⟩])
    (model := [``TxLaw.Harris.Rules.TaxAbatement.competitiveMarketWage]),
  def1 "44A.1.competitive" [6] "Competitively-Sited Project" "a project where the applicant has completed a written evaluation of competing locations for expansion, relocation, or new operations, including identification of specific sites in those locations",
  def1 "44A.1.convergence" [7] "Convergence Technology Facility" "companies engaged in research and development activities, computer and other electronic systems and hardware design or testing, software development, testing, or publishing, wireless communication, or related manufacturing"
    (issues := [.ambiguous "a facility is defined as \"companies\""]),
  def1 "44A.1.schedule" [8] "Detailed Investment Schedule" "the capital investment proposed by the applicant for the proposed project, subject to the Harris County Appraisal District's review and determination of eligible property for abatement calculation in accordance with the Texas Tax Code and these Guidelines and Criteria"
    (refs := [.ext "Texas Tax Code"])
    (issues := [.ambiguous "the term is not used elsewhere in 44A; Sec 2 and Sec 3 speak of an \"Investment Budget\""]),
  def1 "44A.1.life" [9] "Economic Life" "the number of years a property improvement is expected to be in service in a reinvestment zone",
  def1 "44A.1.jurisdiction" [10] "Eligible Jurisdiction" "Harris County (the County) and any municipality or other taxing jurisdiction eligible to abate its taxes according to Texas law that levies ad valorem taxes upon and provides services to property located within the proposed or existing reinvestment zone",
  def1 "44A.1.employee" [11] "Employee" "a person whose employment is both permanent and full-time, who works for and is an employee of the Owner or of a contract provider to the Owner, who works a minimum of 1,750 hours per year exclusively within the reinvestment zone, who receives industry-standard benefits, and whose employment is reflected in the Owner's (and/or contract provider's) quarterly report filed with the Texas Workforce Commission (TWC); excluding any direct contract (seasonal, part-time, and full-time equivalent)"
    (vals := [⟨"hours worked per year within the reinvestment zone", .ge (.per (qty 1750 .hour) .year)⟩])
    (model := [``TxLaw.Harris.Rules.TaxAbatement.isEmployee])
    (issues := [.ambiguous "includes employees of a contract provider to the Owner but excludes \"any direct contract\"; where the line falls is unclear"]),
  def1 "44A.1.expansion" [12] "Expansion" "the addition of buildings, structures, or fixed-in-place machinery and equipment for purposes of increasing production capacity",
  def1 "44A.1.facility" [13] "Facility" "property improvements completed or in the process of construction which together comprise an integral whole",
  def1 "44A.1.fairChance" [14] "Fair Chance Hiring" "giving employment applicants the opportunity to demonstrate their qualifications for an available position without criminal history being the sole basis of denying such opportunity",
  def1 "44A.1.green" [15] "Green Industries Facility" "companies engaged in clean energy and resource conservation; \"clean energy\" includes research and development, headquarters, production, or manufacturing projects involving any type of energy efficiency, energy storage, energy resource conservation, smart grid, renewable energy, clean mobility, or low- or no-emissions alternative fuel technology; \"resource conservation\" includes companies involved in the research, development and manufacturing of products focused on improved efficiency and availability of natural resources including clean air and water"
    (issues := [.ambiguous "a facility is defined as \"companies\""]),
  def1 "44A.1.manufacturing" [16] "Manufacturing Facility" "buildings and structures, including fixed-in-place machinery and equipment, the primary purpose of which is or will be the manufacture of tangible goods or materials or the processing of such goods or materials by physical or chemical change",
  def1 "44A.1.mwbe" [17] "MWBE" "Minority/Women-owned Businesses and Enterprises",
  def1 "44A.1.new" [18] "New Facility" "a property, previously undeveloped, which is placed into service by means other than or in conjunction with expansion or modernization",
  def1 "44A.1.otherBasic" [19] "Other Basic Industry Facility" "buildings and structures including fixed-in-place machinery and equipment not elsewhere described, used or to be used for the production of products or services which primarily serve a market in the creation of new permanent employment and bring in new wealth",
  def1 "44A.1.qct" [20, 21] "Qualified Census Tract" "as provided by the U.S. Department of Housing and Urban Development (HUD), any population census tract in which either the poverty rate is at least 25 percent, or at least 50 percent of the households have incomes below 60 percent of the Area Median Gross Income (AMGI); described as a common, readily accessible, and geographically granular method of identifying communities with a large proportion of low-income residents"
    (vals := [⟨"poverty rate of the tract", .ge (qty 25 .percent)⟩,
              ⟨"share of households with incomes below 60 percent of AMGI", .ge (qty 50 .percent)⟩])
    (refs := [.ext "U.S. Department of Housing and Urban Development (HUD) Qualified Census Tracts"])
    (model := [``TxLaw.Harris.Rules.TaxAbatement.qualifiedCensusTract])
    (issues := [.ambiguous "\"at least 50 percent or more\" is redundant"]),
  def1 "44A.1.distribution" [22] "Regional Distribution Center Facility" "buildings and structures, including fixed-in-place machinery and equipment, used or to be used primarily to receive, store, service or distribute goods or materials owned by the facility operator where a majority of the goods or services are distributed to points at least 100 miles from any part of the County boundaries"
    (vals := [⟨"distance of distribution points from the County boundaries", .ge (qty 100 .mile)⟩])
    (model := [``TxLaw.Harris.Rules.TaxAbatement.regionalTest]),
  def1 "44A.1.entertainment" [23] "Regional Entertainment Facility" "buildings and structures, including fixed-in-place machinery and equipment used or to be used to provide entertainment through the admission of the general public where the majority of users reside at least 100 miles from any part of the County boundaries"
    (vals := [⟨"distance of users' residence from the County boundaries", .ge (qty 100 .mile)⟩])
    (model := [``TxLaw.Harris.Rules.TaxAbatement.regionalTest]),
  def1 "44A.1.service" [24] "Regional Service Facility" "buildings and structures, including fixed-in-place machinery and equipment used or to be used to service goods where a majority of the goods being serviced originate at least 100 miles from any part of the County boundaries"
    (vals := [⟨"distance of goods' origin from the County boundaries", .ge (qty 100 .mile)⟩])
    (model := [``TxLaw.Harris.Rules.TaxAbatement.regionalTest]),
  def1 "44A.1.research" [25] "Research Facility" "buildings and structures, including fixed-in-place machinery and equipment, used or to be used primarily for research or experimentation to improve or develop new tangible goods or materials or to improve or develop the production processes thereto",
  def1 "44A.1.rd" [26] "Research and Development Facility" "buildings and structures, including fixed-in-place machinery and equipment, used or to be used entirely for research or experimentation to improve or develop current technology in biomedicine, electronics, clean energy, or pre-commercial emerging industries",
  def1 "44A.1.workforce" [27] "Workforce Development" "job training and/or skills building opportunities, programs or policies"]

def ch44s2 : List Norm := [
  -- (a) Authorized Facility
  { id := "44A.2.a.authorized", src := a2 [1], kind := .eligibility, who := .role "facility",
    act := "a facility may be eligible for abatement if it is a Convergence Technology Facility, Green Industries Facility, Manufacturing Facility, Brownfield Site, Research Facility, Regional Distribution Center Facility, Regional Service Facility, Regional Entertainment Facility, Research and Development Facility, or Other Basic Industry Facility",
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2a_authorized],
    issues := [.ambiguous "lists a \"Brownfield Site\"; Sec 1 defines a \"Brownfield Facility\""] },
  -- (b) Creation of New Value
  { id := "44A.2.b.newValue", src := a2 [2], kind := .eligibility,
    act := "abatement may only be granted for the additional value of eligible real property (including fixed-in-place machinery and equipment) listed in an agreement between the County and the property owner and/or lessee as applicable",
    except := [.fact "such limitations as Commissioners Court and the Texas Property Tax Code may require"],
    refs := [.ext "Texas Property Tax Code"] },
  -- (c) Eligible Property
  { id := "44A.2.c.eligible", src := a2 [3], kind := .eligibility,
    act := "an abatement may be extended to the value of buildings, structures, fixed-in-place machinery and equipment, site improvements plus that office space and related fixed-in-place improvements necessary to the operation and administration of the facility or that contribute to mitigation of existing air, emissions, water, or soil pollution",
    model := [``TxLaw.Harris.Rules.TaxAbatement.eligibleKind, ``TxLaw.Harris.Rules.TaxAbatement.s2cd_eligible] },
  { id := "44A.2.c.value", src := a2 [3], kind := .construction, who := hcad,
    act := "the value of all property is the Certified Appraised Value for each year, as finally determined by the Harris County Appraisal District (HCAD)" },
  -- (d) Ineligible Property
  { id := "44A.2.d.ineligible", src := a2 [4], kind := .eligibility,
    act := "fully taxable and ineligible for abatement: land; inventories; supplies; tools; furnishings and other forms of movable personal property; vehicles; vessels; aircraft; housing; hotel accommodations; deferred maintenance investments; property to be rented or leased (except as provided in Leased Facilities); property with an economic life of less than 15 years; property owned or used by the State of Texas or its political subdivisions or by any organization owned, operated or directed by a political subdivision of the State of Texas; any property exempted by local, state or federal law",
    vals := [⟨"economic life making property ineligible", .lt (qty 15 .year)⟩],
    refs := [.norm "44A.2.e.leased"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2d_minEconomicLife, ``TxLaw.Harris.Rules.TaxAbatement.s2cd_eligible] },
  { id := "44A.2.d.exemptMachinery", src := a2 [4], kind := .prohibition,
    act := "the value of exempted property that includes manufacturing machinery and equipment listed in the Investment Budget (as required in the Application) may not be included toward the achievement of investment or valuation thresholds set out in the Agreement",
    refs := [.county 44 "Sec_3_Application" [6]] },
  -- (e) Leased Facility
  { id := "44A.2.e.leased", src := a2 [5], kind := .obligation, who := .county,
    act := "execute the Agreement with both the lessor (property owner) and the lessee",
    cond := [.fact "a leased facility is granted a tax abatement"] },
  -- (f) Value and Term
  { id := "44A.2.f.perAgreement", src := a2 [6], kind := .construction,
    act := "a tax abatement is granted in accordance with the terms of a tax abatement agreement, as follows" },
  { id := "44A.2.f.cap", src := a2 [7], kind := .standard,
    act := "projects are eligible for abatement of new value, subject to an abatement cap calculated as $1 million per job created/retained times the number of such jobs as required in a tax abatement agreement; the cap shall not exceed the increased value requirement set out in the Agreement and will be adjusted annually",
    vals := [⟨"abatement cap", .eq (.per (usd 1000000) (.item "job created/retained as required in the agreement"))⟩,
             ⟨"abatement cap", .le (.param "increased value requirement set out in the Agreement" .commissionersCourt)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2f_cap, ``TxLaw.Harris.Rules.TaxAbatement.cap_bounded,
              ``TxLaw.Harris.Rules.TaxAbatement.minimum_project_cap],
    issues := [.gap "how the cap \"will be adjusted annually\" is not said here (Taxability item 4 reduces it when Base Year Value falls)"] },
  { id := "44A.2.f.rate", src := a2 [7], kind := .standard,
    act := "to determine the amount of the abatement each year, the Adjusted Cap is multiplied by up to 50%, up to a total of 10 years",
    vals := [⟨"abatement rate", .le (qty 50 .percent)⟩, ⟨"years of abatement", .le (qty 10 .year)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2f_maxRateBp, ``TxLaw.Harris.Rules.TaxAbatement.exemption_at_most_half],
    issues := [.gap "\"Adjusted Cap\" is not defined"] },
  { id := "44A.2.f.tenYears", src := a2 [7], kind := .prohibition, who := .role "facility",
    act := "receive the benefit of a tax abatement for more than 10 years, under any circumstance",
    vals := [⟨"maximum years of benefit", .le (qty 10 .year)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2f_maxYears, ``TxLaw.Harris.Rules.TaxAbatement.no_eleventh_year] },
  { id := "44A.2.f.minValue", src := a2 [7], kind := .obligation, who := owner,
    lest := ["44A.2.f.noValueYear"],
    act := "keep the value of eligible property greater than or equal to the contractually-defined minimum value requirement",
    vals := [⟨"value of eligible property", .ge (.param "contractually-defined minimum value requirement" .commissionersCourt)⟩] },
  { id := "44A.2.f.noValueYear", src := a2 [8], kind := .prohibition, who := .county,
    act := "give a tax abatement in any year in which the facility fails to meet the contractually-defined minimum value requirement",
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2f_yearAbated] },
  { id := "44A.2.f.noJobsYear", src := a2 [9], kind := .prohibition, who := .county,
    act := "give a tax abatement in any year in which the facility fails to meet the contractually-defined employment creation and retention requirement",
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2f_yearAbated],
    issues := [.differs (r2 [8]) "D449" "the same rule for the employment creation and retention requirement instead of the minimum value requirement"] },
  { id := "44A.2.f.method", src := a2 [10], kind := .obligation, who := .county,
    act := "set out in the Agreement in detail the exact method to be used in computing the tax abatement each year" },
  -- (g) Basic Qualifications
  qual "44A.2.g.value" 12 "must be shown to increase the appraised value of the property upon completion of the contractually-defined construction period"
    (vals := [⟨"increase in appraised value", .ge (usd 1000000)⟩])
    (model := [``TxLaw.Harris.Rules.TaxAbatement.g1, ``TxLaw.Harris.Rules.TaxAbatement.basicQualifications]),
  qual "44A.2.g.jobs" 13 "must be shown to directly create or prevent the loss of permanent full-time employment within the reinvestment zone upon completion of the contractually-defined employment period"
    (vals := [⟨"people employed permanent full-time", .ge (qty 25 .count)⟩])
    (model := [``TxLaw.Harris.Rules.TaxAbatement.g2, ``TxLaw.Harris.Rules.TaxAbatement.jobs_needed]),
  qual "44A.2.g.wage" 14 "must provide salaries to all Employees, including contract Employees and employees hired by contractors for construction of the Company's facilities related to the incentive Agreement, at a \"Competitive Market Wage\" with Workers' Compensation Insurance"
    (model := [``TxLaw.Harris.Rules.TaxAbatement.g3]) (refs := [.norm "44A.1.wage"]),
  qual "44A.2.g.local" 15 "must, regardless of project size, hire at least 50% of its new employees at the project location from residents of the County of Harris, subject to documentation evidencing compliance, as submitted by the company"
    (vals := [⟨"share of new employees who are County residents", .ge (qty 50 .percent)⟩])
    (model := [``TxLaw.Harris.Rules.TaxAbatement.g4]),
  qual "44A.2.g.mwbe" 16 "must commit to making a good faith effort to increase opportunities for MWBE contractors and subcontractors in alignment with the Harris County policy and practices for the construction of the project, including Harris County's aspirational goal for MWBE participation of 30% of the total construction investment (hard costs and soft costs)"
    (vals := [⟨"aspirational MWBE participation, share of total construction investment", .eq (qty 30 .percent)⟩])
    (model := [``TxLaw.Harris.Rules.TaxAbatement.g5]) (refs := [.ext "Harris County MWBE policy and practices"]),
  qual "44A.2.g.contractors" 17 "must not involve contractors that have (1) any outstanding wage theft complaints against them or any wage theft violations committed in the last three years; or (2) any outstanding OSHA investigations or violations in the past three years"
    (vals := [⟨"look-back period for wage theft and OSHA violations", .eq (qty 3 .year)⟩])
    (model := [``TxLaw.Harris.Rules.TaxAbatement.g6]),
  qual "44A.2.g.benefits" 18 "have a human resources benefits policy and commit to a sustainable workforce development policy: (a) meeting all applicable state and federal requirements, including provision of health benefits at a level which, as determined by the Commissioners Court, meets or exceeds the requirements of the Patient Protection and Affordable Care Act in effect as of the date of the adoption of these Guidelines and Criteria; (b) including group coverage or contribution to health benefits in a dollar amount that provides meaningful opportunity for all workers to purchase coverage for all Employees and Employee family members (including same sex/domestic partners); and (c) including the applicant's sustainable workforce development plan, scholarship opportunities for job training and skills development, certification, apprenticeship, and/or education programs"
    (model := [``TxLaw.Harris.Rules.TaxAbatement.g7_8])
    (refs := [.ext "Patient Protections and Affordable Care Act"])
    (issues := [.typo "\"Patient Protections and Affordable Care Act\" for the Patient Protection and Affordable Care Act",
                .gap "the dollar amount of the health benefit contribution is not set"]),
  qual "44A.2.g.eeo" 19 "provide the County with a copy of the applicant's equal employment opportunity policy, which must account for fair chance hiring opportunities"
    (model := [``TxLaw.Harris.Rules.TaxAbatement.g7_8]) (refs := [.norm "44A.1.fairChance"]),
  { id := "44A.2.g.eeoPlan", src := a2 [19], kind := .deadline, who := applicant,
    lest := ["44A.2.g.eeoNoAgreement"],
    act := "if the applicant does not have a written equal employment policy at the time of application, provide the County with a written plan for adoption of such policy, the policy to be completed and provided to the County",
    timing := [.priorTo "any Agreement being executed"] },
  { id := "44A.2.g.eeoNoAgreement", src := a2 [19], kind := .prohibition, who := .county,
    act := "enter into an Agreement until the copy of the equal employment opportunity policy is provided to the County" },
  qual "44A.2.g.sited" 20 "must be competitively-sited"
    (model := [``TxLaw.Harris.Rules.TaxAbatement.g9]) (refs := [.norm "44A.1.competitive"]),
  qual "44A.2.g.transfer" 21 "must be shown not to solely or primarily have the effect of transferring employment from one part of the County to another"
    (model := [``TxLaw.Harris.Rules.TaxAbatement.g10]),
  qual "44A.2.g.osha" 22 "must provide OSHA-10 training for construction workers and OSHA-30 training for supervisors in language the employees can understand, and continue providing OSHA training, as applicable, after the construction of the facility"
    (model := [``TxLaw.Harris.Rules.TaxAbatement.g11_12]) (refs := [.ext "OSHA-10 training", .ext "OSHA-30 training"]),
  qual "44A.2.g.retaliation" 23 "must prohibit any retaliation by Owner against workers who report safety issues on the site"
    (model := [``TxLaw.Harris.Rules.TaxAbatement.g11_12]),
  -- (h) Taxability
  { id := "44A.2.h.ineligible", src := a2 [24, 25], kind := .standard,
    act := "from execution to expiration of the Agreement, the value of ineligible property in the reinvestment zone is fully taxable",
    refs := [.norm "44A.2.d.ineligible"] },
  { id := "44A.2.h.nonabatable", src := a2 [24, 26], kind := .standard,
    act := "from execution to expiration of the Agreement, non-abatable real property in the reinvestment zone is fully taxable each year" },
  { id := "44A.2.h.newValue", src := a2 [24, 27], kind := .standard,
    act := "from execution to expiration of the Agreement, the additional value of new eligible property is taxable in the manner described in Value and Term of Abatement",
    refs := [r2 [6, 7]] },
  { id := "44A.2.h.capReduce", src := a2 [28], kind := .standard,
    act := "the maximum amount of abatable value to be used in abatement calculation (the Cap) is reduced each year at the same rate",
    cond := [.any [.fact "Base Year Value decreases during the term of a tax abatement",
                   .fact "an additional exemption is granted by the state or federal government"]],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2h_capAfterBaseChange, ``TxLaw.Harris.Rules.TaxAbatement.cap_reduction_never_raises] },
  { id := "44A.2.h.compute", src := a2 [29], kind := .obligation, who := hcad,
    act := "compute the exemption each year in the manner of Taxability items (a)-(c)",
    timing := [.every (qty 1 .year)] },
  { id := "44A.2.h.current", src := a2 [30], kind := .definition, term := "Current Property Value",
    act := "the current appraised value of all Eligible property and existing property within the reinvestment zone for the year in which the Abatement Agreement is executed",
    issues := [.ambiguous "\"for the year in which the Abatement Agreement is executed\" fixes the value at the execution year, though the computation is made each year"] },
  { id := "44A.2.h.amount", src := a2 [31], kind := .definition, term := "Current Amount Eligible for Abatement",
    act := "Base Year Value subtracted from the Current Property Value, provided the result is greater than or equal to the value of Eligible property; in no case may it exceed the lower of the Cap (see h. 4.) or the Adjusted Cap (see f. 1.)",
    vals := [⟨"Current Amount Eligible for Abatement", .le (.min [.var "the Cap (Taxability item 4)", .var "the Adjusted Cap (Value and Term item 1)"])⟩],
    refs := [r2 [28], r2 [7]],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2h_amountEligible],
    issues := [.dangling "\"see h. 4.\" and \"see f. 1.\": the text prints no section letters; read as Taxability item 4 (line 28) and Value and Term item 1 (line 7)",
               .gap "what follows when the result is less than the value of Eligible property is not said"] },
  { id := "44A.2.h.exemption", src := a2 [32], kind := .standard, who := hcad,
    act := "the Current Amount Eligible for Abatement is multiplied by up to 50% to determine the amount of exemption in each year, after adjustment is made to the Cap, if applicable",
    vals := [⟨"exemption rate", .le (qty 50 .percent)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2h_exemption, ``TxLaw.Harris.Rules.TaxAbatement.exemption_at_most_half,
              ``TxLaw.Harris.Rules.TaxAbatement.total_at_most_five_caps] },
  -- Environmental and Worker Safety Qualification
  { id := "44A.2.env.texas", src := a2 [33], kind := .procedure, who := .unspecified,
    act := "in determining whether to grant a tax abatement, give consideration to compliance with all state and federal laws designed to protect human health, welfare and the environment (environmental laws) applicable to all facilities in the State of Texas owned or operated by the owner of the facility or lessee, its parent, subsidiaries and every member of the joint venture or partnership, as applicable (applicants)",
    issues := [.gap "passive voice: who gives the consideration (DEEO, Commissioners Court) is not said"] },
  { id := "44A.2.env.us", src := a2 [33], kind := .procedure, who := .unspecified,
    act := "also give consideration to compliance with environmental and worker safety laws by applicants at other facilities within the United States" },
  -- (i) LEED
  { id := "44A.2.i.leed", src := a2 [34], kind := .power, who := deeo, whom := some .commissionersCourt,
    act := "recommend approval of a partial tax abatement for the incremental investment associated with obtaining LEED Certification or other Green Building Certification, Inc. (GBCI) certification",
    cond := [.fact "the owner of a new commercial construction project has registered with the U.S. Green Building Council (USGBC) seeking LEED Certification, or other GBCI certifications related to new commercial construction projects"],
    refs := [.ext "LEED Certification (U.S. Green Building Council)", .ext "Green Building Certification, Inc. (GBCI) certifications"] },
  { id := "44A.2.i.term", src := a2 [34], kind := .validity,
    act := "the LEED Agreement is effective for up to 10 years, at a percentage based upon the level of certification actually obtained after completion of construction",
    timing := [.lasting (qty 10 .year)],
    vals := [⟨"term of the LEED Agreement", .le (qty 10 .year)⟩] },
  { id := "44A.2.i.certified", src := a2 [35, 36, 37], kind := .standard,
    act := "LEED (or equivalent GBCI) Certified (Basic) level: Imputed LEED-Related Value Increment",
    vals := [⟨"imputed value increment", .eq (qty 1 .percent)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.leedRateBp] },
  { id := "44A.2.i.silver", src := a2 [38], kind := .standard,
    act := "LEED Silver level: Imputed LEED-Related Value Increment",
    vals := [⟨"imputed value increment", .eq (dec 25 1 .percent)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.leedRateBp] },
  { id := "44A.2.i.gold", src := a2 [39], kind := .standard,
    act := "LEED Gold level: Imputed LEED-Related Value Increment",
    vals := [⟨"imputed value increment", .eq (qty 5 .percent)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.leedRateBp] },
  { id := "44A.2.i.platinum", src := a2 [40], kind := .standard,
    act := "LEED Platinum level: Imputed LEED-Related Value Increment",
    vals := [⟨"imputed value increment", .eq (qty 10 .percent)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.leedRateBp] },
  { id := "44A.2.i.minIncrease", src := a2 [41], kind := .eligibility,
    act := "the minimum value increase requirement derived from the Imputed LEED-Related Value Increment to meet the eligibility test",
    vals := [⟨"minimum value increase", .ge (usd 100000)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.leedMinIncrement, ``TxLaw.Harris.Rules.TaxAbatement.leedIncrement,
              ``TxLaw.Harris.Rules.TaxAbatement.leed_thresholds] },
  { id := "44A.2.i.seek", src := a2 [42], kind := .permission, who := applicant,
    act := "seek a LEED tax abatement as an applicant of the County's standard economic development tax abatement or as a stand-alone tax abatement" },
  { id := "44A.2.i.standalone", src := a2 [42], kind := .exemption, who := applicant,
    act := "no job creation target or competitive siting is required in order to qualify",
    cond := [.fact "the applicant seeks only a LEED Certification Tax Abatement"],
    refs := [.norm "44A.2.g.jobs", .norm "44A.2.g.sited"] },
  { id := "44A.2.i.investment", src := a2 [42], kind := .eligibility, who := applicant,
    act := "investment requirement for a stand-alone LEED abatement (assumes the percentages of the table and the minimum value increase of $100,000)",
    vals := [⟨"investment, commercial structure with Platinum LEED Certification", .ge (usd 1000000)⟩,
             ⟨"investment, commercial structure with Basic Certification", .ge (usd 10000000)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.leed_thresholds],
    issues := [.gap "no investment figure is given for Silver or Gold (the table and the $100,000 minimum imply $4 million and $2 million)",
               .typo "\"a commercial with the Basic Certification\" lacks a noun (structure)"] },
  { id := "44A.2.i.register", src := a2 [43], kind := .deadline, who := applicant,
    act := "be registered with USGBC seeking LEED Certification (or equivalent GBCI certification)",
    timing := [.priorTo "submitting its Application to the County"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2i_leedEligible] },
  { id := "44A.2.i.apply", src := a2 [44], kind := .deadline, who := applicant,
    lest := ["44A.3.late"],
    act := "submit the Application for a LEED Certification Tax Abatement to the County",
    timing := [.priorTo "commencing construction of the applicable new development"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2i_leedEligible] },
  { id := "44A.2.i.fee", src := a2 [44], kind := .fee, who := applicant,
    act := "provide a non-refundable application fee, made payable to Harris County, with an Application for a LEED Certification Tax Abatement",
    vals := [⟨"application fee", .eq (usd 1000)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2i_leedFee] },
  { id := "44A.2.i.effective", src := a2 [45], kind := .effective,
    act := "the LEED Agreement becomes effective in the year the application is approved by Commissioners Court and is effective up to 10 years",
    timing := [.lasting (qty 10 .year)] },
  { id := "44A.2.i.commence", src := a2 [45], kind := .standard,
    act := "the tax abatement benefit (partial exemption of value from ad valorem taxes) does not commence until construction of the project is completed and LEED Certification is obtained; its value is calculated on the appraised value after LEED Certification is obtained" },
  { id := "44A.2.i.finalYear", src := a2 [46], kind := .power, who := .county,
    act := "increase the value of the tax abatement in the final year of the Agreement, at the County's discretion",
    vals := [⟨"final-year increase", .le (usd 1000)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2i_finalYearBonusMax],
    issues := [.ambiguous "\"by up to $1,000\": whether a dollar amount of value or of tax is meant is not said"] },
  -- (j) Qualified Census Tract site incentive
  { id := "44A.2.j.site", src := a2 [47], kind := .power, who := deeo, whom := some .commissionersCourt,
    act := "recommend that Commissioners Court approve an additional tax abatement for construction of a new eligible facility in a HUD-Qualified Census Tract within the County, as determined on the application date",
    vals := [⟨"additional tax abatement", .le (qty 10 .percent)⟩],
    refs := [.norm "44A.1.qct"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2j_siteBonusMaxBp, ``TxLaw.Harris.Rules.TaxAbatement.incentives_can_pass_fifty],
    issues := [.ambiguous "the incentive is added to a base rate of \"up to 50%\" with no overall ceiling stated"] },
  { id := "44A.2.j.basic", src := a2 [48], kind := .eligibility, who := .role "qualifying project",
    act := "must nevertheless meet the basic requirements for an economic development tax abatement specified in Section 2(g)",
    refs := [r2 [11]],
    issues := [.dangling "\"Section 2(g)\": the text prints no letters; read as the Basic Qualifications (lines 11-23)"] },
  { id := "44A.2.j.agreement", src := a2 [49], kind := .obligation, who := .commissionersCourt,
    act := "a specific Qualified Census Tract Project Site Incentive provision must be contained in the Agreement approved by Commissioners Court and cannot be added at a later date" },
  -- (k) Qualified Census Tract jobs incentive
  { id := "44A.2.k.jobs", src := a2 [50], kind := .power, who := deeo, whom := some .commissionersCourt,
    act := "recommend that Commissioners Court approve an additional tax abatement, per the table, for construction of a new eligible facility resulting in creation of full-time permanent jobs at Competitive Market Wage for residents of HUD-Qualified Census Tracts within the County, as determined on the application date",
    refs := [.norm "44A.1.qct", .norm "44A.1.wage"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2k_jobsBonusBp, ``TxLaw.Harris.Rules.TaxAbatement.jobs_table_exactly_one,
              ``TxLaw.Harris.Rules.TaxAbatement.jobs_bonus_monotone] },
  { id := "44A.2.k.t10", src := a2 [51, 52], kind := .standard,
    act := "10 jobs (up to 24): increase in tax abatement",
    vals := [⟨"jobs", .between (qty 10 .count) (qty 24 .count)⟩, ⟨"increase in tax abatement", .eq (qty 2 .percent)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.k10, ``TxLaw.Harris.Rules.TaxAbatement.increase_readings_differ],
    issues := [.ambiguous "\"2% increase in tax abatement\" can mean 2 percentage points or 2 % of the rate"] },
  { id := "44A.2.k.t25", src := a2 [53, 54], kind := .standard,
    act := "25 jobs (up to 49): increase in tax abatement",
    vals := [⟨"jobs", .between (qty 25 .count) (qty 49 .count)⟩, ⟨"increase in tax abatement", .eq (qty 5 .percent)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.k25] },
  { id := "44A.2.k.t50", src := a2 [55, 56], kind := .standard,
    act := "50 jobs (up to 99): increase in tax abatement",
    vals := [⟨"jobs", .between (qty 50 .count) (qty 99 .count)⟩, ⟨"increase in tax abatement", .eq (qty 10 .percent)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.k50] },
  { id := "44A.2.k.t100", src := a2 [57, 58], kind := .standard,
    act := "100 jobs (or more): increase in tax abatement",
    vals := [⟨"jobs", .ge (qty 100 .count)⟩, ⟨"increase in tax abatement", .eq (qty 20 .percent)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.k100] },
  { id := "44A.2.k.monitor", src := a2 [60], kind := .procedure, who := .inferred deeo, whom := some (.role "employer"),
    act := "monitor compliance annually based on W-2s and other pertinent employee-specific data to be required/requested from the employer as needed",
    timing := [.every (qty 1 .year)],
    issues := [.gap "passive voice: who monitors is not said; read as DEEO, which annually evaluates each abated facility for compliance (Sec 7)"] },
  { id := "44A.2.k.agreement", src := a2 [60], kind := .obligation, who := .commissionersCourt,
    act := "a specific Qualified Census Tract Employment Incentive provision must be contained in the Agreement approved by Commissioners Court and cannot be added at a later date" },
  -- (l) Variance Requests
  { id := "44A.2.l.consider", src := a2 [61], kind := .power, who := .commissionersCourt,
    act := "consider a variance to these guidelines" },
  { id := "44A.2.l.request", src := a2 [61], kind := .procedure, who := applicant,
    act := "make any request for a variance in written form and submit it with the application for tax abatement, including a complete description of the circumstances explaining why the applicant should be granted a variance" },
  { id := "44A.2.l.tenYears", src := a2 [61], kind := .prohibition, who := .commissionersCourt,
    act := "grant a tax abatement (with or without a variance) whose total duration exceeds ten years",
    vals := [⟨"total duration", .le (qty 10 .year)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2f_maxYears] },
  { id := "44A.2.l.docs", src := a2 [61], kind := .power, who := .county, whom := some applicant,
    act := "request additional documentation for its consideration of the request for a variance" },
  { id := "44A.2.l.vote", src := a2 [61], kind := .procedure, who := .commissionersCourt,
    act := "approve any request for a variance to these guidelines by a vote of at least three-fourths of the Commissioners Court",
    vals := [⟨"vote of the Commissioners Court", .ge (.frac 3 4 .count)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.threeFourths, ``TxLaw.Harris.Rules.TaxAbatement.threeFourths_exact] }]

def ch44s3to10 : List Norm := [
  -- Sec 3
  { id := "44A.3.request", src := a3 [1], kind := .permission, who := .role "current or potential owner or lessee of taxable property in the County",
    hence := ["44A.3.determine"],
    whom := some deeo,
    act := "request a tax abatement by filing a completed Application with DEEO",
    timing := [.priorTo "any public expression of a siting decision or any commitment (legal or financial) to the proposed project"],
    issues := [.ambiguous "the filing deadline here (before any public expression of a siting decision or commitment) differs from the bar in Sec 3 line 22 (application after construction commenced)"] },
  { id := "44A.3.package", src := a3 [2, 3, 5, 6, 7, 8, 10, 11, 12, 14, 15, 18], kind := .obligation, who := applicant,
    within := ["44A.3.request"], hence := ["44A.3.determine"],
    act := "submit a complete application package consisting of: a completed County Application form; a completed narrative prepared in accordance with the template provided with the County Application and its instructions; an Investment Budget detailing components and costs of the real property improvements and fixed-in-place machinery and equipment improvements for which tax abatement is requested, including type, number, economic life, and eligibility for a tax exemption granted by the Texas Commission on Environmental Quality (TCEQ), if known; a map and legal description of the property; a time schedule for undertaking and completing the proposed improvements; a copy of a passed inspection report issued by Harris County Pollution Control Services, including non-compliance issues identified; a copy of the evaluation of competing locations; information on the reasons the requested abatement is necessary to ensure the project is built in the County (documentation that \"but for\" a tax abatement the project could not be constructed in the County); financial and other information the County deems appropriate for evaluating the financial capacity and other factors of the applicant; certification by the County Tax Assessor-Collector that all tax accounts within the County are paid on a current basis; a copy of the applicant's human resource benefits policy including family leave and paid sick leave policies",
    issues := [.ambiguous "a \"passed\" inspection report that includes \"non-compliance issues identified\""] },
  { id := "44A.3.fee", src := a3 [4], kind := .fee, who := applicant,
    act := "a non-refundable check payable to Harris County, as part of the application package",
    vals := [⟨"application fee", .eq (usd 1000)⟩],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s3_fee] },
  { id := "44A.3.history", src := a3 [9], kind := .obligation, who := applicant,
    act := "include an environmental and worker safety compliance history for all facilities located within the State of Texas and owned in whole or in part by applicants, as defined in the Environmental and Worker Safety Qualification",
    vals := [⟨"compliance history period", .eq (qty 10 .year)⟩],
    refs := [r2 [33]] },
  { id := "44A.3.twc", src := a3 [13], kind := .obligation, who := applicant,
    act := "include copies of the immediately preceding quarterly reports filed with TWC, documenting the current number of permanent full-time employees, and full-time contract provider's employees, as applicable, at the time the Application is submitted",
    vals := [⟨"quarterly reports", .eq (qty 4 .count)⟩] },
  { id := "44A.3.lease", src := a3 [16], kind := .obligation, who := applicant,
    act := "for a leased facility, provide with the Application the name and address of the lessor and a draft copy of the proposed lease, or option contract",
    cond := [.fact "the facility is leased"] },
  { id := "44A.3.leaseTerminate", src := a3 [16], kind := .standard, who := applicant,
    act := "a lease or option contract already executed with the owner of the site must include a provision whereby the abatement applicant may terminate the contract without penalty or loss of earnest money in the event that the County does not grant a tax abatement",
    cond := [.fact "a lease or option contract has already been executed with the owner of the site"] },
  { id := "44A.3.eeo", src := a3 [17], kind := .obligation, who := applicant,
    lest := ["44A.3.eeoNoAgreement"],
    act := "include a copy of the applicant's equal employment opportunity policy; if the applicant does not have a written equal employment policy at the time of application, provide the County with a written plan for adoption of such policy, to be completed and provided to the County prior to any Agreement being executed",
    issues := [.differs (r2 [19]) "D450" "drops \"provide the County with\" and the requirement that the policy account for fair chance hiring opportunities"] },
  { id := "44A.3.eeoNoAgreement", src := a3 [17], kind := .prohibition, who := .county,
    act := "enter into an Agreement until the copy of the equal employment opportunity policy is provided to the County",
    refs := [.norm "44A.2.g.eeoNoAgreement"] },
  { id := "44A.3.optional", src := a3 [19, 20], kind := .obligation, who := applicant,
    act := "include a copy of the applicant's MWBE utilization policy or commitment, and a copy of the applicant's Fair Chance Hiring and Workforce Development policy",
    cond := [.fact "if available"] },
  { id := "44A.3.determine", src := a3 [21], kind := .obligation, who := deeo,
    hence := ["44A.3.submit"],
    act := "upon receipt of a completed Application, determine whether a project qualifies for a tax abatement under these guidelines and criteria" },
  { id := "44A.3.submit", src := a3 [21], kind := .obligation, who := deeo, whom := some .commissionersCourt,
    hence := ["44A.4.notice"],
    act := "submit a request to Commissioners Court to schedule a public hearing, request creation of a reinvestment zone, and request approval of a tax abatement agreement in accordance with the Texas Property Tax Code",
    cond := [.fact "DEEO determines that the project qualifies"],
    refs := [.ext "Texas Property Tax Code"] },
  { id := "44A.3.late", src := a3 [22], kind := .prohibition, who := .county,
    act := "establish a reinvestment zone or enter into a tax abatement agreement",
    cond := [.fact "the County finds that an Application was received after a project commenced construction or installation of improvements"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s3_timely] },
  { id := "44A.3.newOnly", src := a3 [22], kind := .eligibility,
    act := "property eligible for abatement includes only new improvements commencing after approval of an agreement with the County" },
  -- Sec 4
  { id := "44A.4.hearing", src := a4 [1], kind := .prohibition, who := .commissionersCourt,
    act := "approve an order designating a reinvestment zone for the purpose of considering approval of a tax abatement Agreement until it has held a public hearing" },
  { id := "44A.4.speakZone", src := a4 [1], kind := .permission, who := .publicMember,
    act := "interested persons are entitled to speak and present evidence for, on, or against the designation at the public hearing" },
  { id := "44A.4.notice", src := a4 [1], kind := .deadline, who := .commissionersCourt,
    act := "clearly identify notice of the hearing on the Commissioners Court agenda",
    timing := [.before (qty 13 .day) "the public hearing"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s4_noticeOk] },
  { id := "44A.4.speakAgreement", src := a4 [2], kind := .permission, who := .publicMember,
    act := "at the public hearing, interested persons are entitled to speak and present written materials for, on, or against the approval of the proposed project or Agreement" },
  { id := "44A.4.variance", src := a4 [3], kind := .procedure, who := .commissionersCourt,
    act := "approve any variance to these guidelines by a vote of at least three-fourths of the Commissioners Court",
    vals := [⟨"vote of the Commissioners Court", .ge (.frac 3 4 .count)⟩],
    refs := [.norm "44A.2.l.vote"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.threeFourths] },
  { id := "44A.4.findings", src := a4 [4, 5, 6], kind := .obligation, who := .commissionersCourt,
    hence := ["44A.5.execute"],
    act := "in order to enter into a tax abatement agreement, find that the terms of the proposed agreement conform to these Guidelines and Criteria, that there will be no substantial adverse effect on the provision of the jurisdictions' service or tax base, and that the planned use of the property will not constitute a hazard to public safety, health or morals" },
  -- Sec 5
  { id := "44A.5.execute", src := a5 [1, 2, 3, 4, 5, 6, 7], kind := .obligation, who := .county, whom := some owner,
    within := ["44A.5.sixtyDays"],
    act := "after approval, formally pass an order and execute an Agreement with the owner of the facility (and/or lessee, where applicable) which shall include: estimated value to be abated; percent of value to be abated each year as provided in Abatement Authorized; the commencement date and the termination date of abatement; the proposed use of the facility, nature of construction, time schedule, survey, property description, and improvement list; contractual obligations in the event of default, violation of terms or conditions, delinquent taxes, recapture, administration and assignment as provided in Abatement Authorized, Recapture, Administration, and Assignment, or other provisions that may be required for uniformity or by state law; amount of investment, increase in appraised value, and number of jobs involved, as provided in Abatement Authorized",
    refs := [r2 [], .county 44 "Sec_6_Recapture", .county 44 "Sec_7_Administration", .county 44 "Sec_8_Assignment"] },
  { id := "44A.5.annualReport", src := a5 [8], kind := .obligation, who := applicant, whom := some deeo,
    lest := ["44A.5.noReport"],
    act := "annually submit to HCAD and DEEO, as of January 1: a January employee count for the abated facility corresponding to the employee counts reported in the facility Employer's Quarterly Report to TWC for the quarter most recently ended at calendar year-end; a separate notarized letter certifying the number of jobs created or retained as a direct result of the abated improvements; the number of employees in other facilities located within the County; compliance with good faith efforts to increase opportunities for MWBE contractors and subcontractors in alignment with Harris County's MWBE policy (aspirational goal of 30% MWBE participation of the project's total construction costs, hard and soft); and compliance with the environmental and worker safety requirements in the Agreement for the preceding calendar year",
    vals := [⟨"aspirational MWBE participation, share of total construction costs", .eq (qty 30 .percent)⟩],
    timing := [.every (qty 1 .year), .asOf (.dayOfYear 101) "the information submitted"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2f_yearAbated],
    issues := [.ambiguous "\"as of January 1\" may fix the date of the data or the date of submission"] },
  { id := "44A.5.audit", src := a5 [8], kind := .power, who := .body "governing body",
    act := "the submission is used to determine abatement eligibility and is subject to audit if requested by the governing body",
    issues := [.ambiguous "\"the governing body\" is not defined (Commissioners Court, or the governing body of each eligible jurisdiction)"] },
  { id := "44A.5.noReport", src := a5 [8], kind := .penalty, who := applicant,
    act := "failure to submit the annual report",
    sanctions := [.administrative "ineligibility to receive an abatement"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s2f_yearAbated] },
  { id := "44A.5.permits", src := a5 [9, 10], kind := .obligation, who := owner,
    act := "obtain and maintain all required permits and other authorizations from the United States Environmental Protection Agency and the TCEQ for the construction and operation of its facility and for the storage, transport and disposal of solid waste" },
  { id := "44A.5.grandfathered", src := a5 [11], kind := .deadline, who := owner, whom := some (.outside "Texas Commission on Environmental Quality (TCEQ)"),
    act := "seek a permit from the TCEQ for all grandfathered units on the site of the abated facility by filing a technically complete application for such a permit",
    timing := [.within (qty 3 .year) "receiving the abatement"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s5_tceqYears] },
  { id := "44A.5.sixtyDays", src := a5 [12], kind := .deadline, who := .county,
    act := "normally execute the Agreement",
    timing := [.within (qty 60 .day) "the applicant has forwarded all necessary information and documentation to the County"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s5_executeDays],
    issues := [.ambiguous "\"normally\": the 60 days is not a firm limit"] },
  -- Sec 6
  { id := "44A.6.discontinue", src := a6 [1], kind := .penalty, who := owner,
    act := "the facility is completed and begins producing product or service but subsequently discontinues producing for any reason for a period of 180 days while the Agreement is active, or one year in the event of a natural disaster: the Agreement terminates, and so does the abatement of the taxes for the calendar year during which the facility no longer produces",
    cond := [.any [.all [.not (.fact "the discontinuance is due to a natural disaster"),
                         .cmp "period of discontinuance" (.ge (qty 180 .day))],
                   .all [.fact "the discontinuance is due to a natural disaster",
                         .cmp "period of discontinuance" (.ge (qty 1 .year))]]],
    sanctions := [.administrative "the Agreement terminates, and so does the abatement of the taxes for the calendar year during which the facility no longer produces"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s6_discontinuanceEnds, ``TxLaw.Harris.Rules.TaxAbatement.disaster_allows_longer] },
  { id := "44A.6.discontinuePay", src := a6 [1], kind := .deadline, who := owner, whom := some .county,
    act := "pay to the County the taxes otherwise abated for that calendar year",
    timing := [.within (qty 60 .day) "the date of termination"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s6_discontinuanceOwed, ``TxLaw.Harris.Rules.TaxAbatement.discontinuance_costs_less] },
  { id := "44A.6.discontinueNotice", src := a6 [1], kind := .deadline, who := owner, whom := some .county,
    lest := ["44A.6.discontinueRecapture"],
    act := "notify the County in writing at the address stated in the Agreement of any discontinuation, stating the reason for the discontinuation and the projected length of the discontinuation",
    timing := [.within (qty 10 .day) "any discontinuation"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s6_noticeDays] },
  { id := "44A.6.discontinueRecapture", src := a6 [1], kind := .power, who := .county, whom := some owner,
    act := "terminate the Agreement immediately and recapture all taxes previously abated by virtue of the Agreement, to be paid within 60 days of the termination",
    cond := [.fact "the County determines that the notice requirement has not been complied with"],
    timing := [.within (qty 60 .day) "the termination"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s6_discontinuanceOwed] },
  { id := "44A.6.defaultNotice", src := a6 [2], kind := .deadline, who := owner, whom := some .county,
    lest := ["44A.6.defaultRecapture"],
    act := "notify the County in writing at the address stated in the Agreement of a default according to the terms and conditions of its Agreement",
    timing := [.within (qty 10 .day) "the default"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s6_noticeDays, ``TxLaw.Harris.Rules.TaxAbatement.s6_defaultTerminable] },
  { id := "44A.6.defaultCure", src := a6 [2], kind := .deadline, who := owner,
    lest := ["44A.6.defaultRecapture"],
    act := "cure the default (Cure Period)",
    timing := [.within (qty 60 .day) "the date of the default"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s6_cureDays, ``TxLaw.Harris.Rules.TaxAbatement.cure_period_boundary] },
  { id := "44A.6.defaultRecapture", src := a6 [2], kind := .power, who := .county, whom := some owner,
    act := "terminate the Agreement immediately and recapture all taxes previously abated by virtue of the Agreement, together with interest calculated from the effective date of the Agreement, to be paid within 60 days of the termination",
    cond := [.fact "the County determines that the notice and cure requirement has not been complied with"],
    vals := [⟨"interest rate", .eq (.per (qty 10 .percent) .year)⟩],
    timing := [.within (qty 60 .day) "the termination"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s6_defaultTerminable, ``TxLaw.Harris.Rules.TaxAbatement.s6_interest] },
  { id := "44A.6.defaultPenalty", src := a6 [2], kind := .penalty, who := owner,
    act := "the County does not receive full payment within the 60 days after termination for default",
    sanctions := [.discretionary (.civilPenalty (.eq (.pctOf ⟨100, 0⟩ (.var "total amount abated"))))],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s6_defaultOwed, ``TxLaw.Harris.Rules.TaxAbatement.default_unpaid_doubles] },
  { id := "44A.6.delinquent", src := a6 [3], kind := .power, who := .county, whom := some owner,
    act := "terminate the Agreement and recapture all taxes previously abated by virtue of the Agreement, to be paid within 60 days of the termination, and assess penalties and interest as set out herein",
    cond := [.fact "the Owner allows its ad valorem taxes owed the County to become delinquent and fails to timely and properly follow the legal procedures for its protest and/or contest"],
    timing := [.within (qty 60 .day) "the termination"],
    refs := [.norm "44A.6.defaultRecapture", .norm "44A.6.defaultPenalty"],
    issues := [.typo "\"as set out in herein\""] },
  -- Sec 7
  { id := "44A.7.assess", src := a7 [1], kind := .obligation, who := hcad,
    hence := ["44A.7.notify"],
    act := "determine an assessment of the real and personal property comprising the reinvestment zone",
    timing := [.every (qty 1 .year)] },
  { id := "44A.7.furnish", src := a7 [1], kind := .obligation, who := .role "Owner receiving a tax abatement",
    act := "furnish HCAD and DEEO with such information as may be necessary for the abatement",
    timing := [.every (qty 1 .year)] },
  { id := "44A.7.notify", src := a7 [1], kind := .obligation, who := hcad, whom := some (.role "affected taxing jurisdictions"),
    act := "after value has been established, notify the affected taxing jurisdictions of the certified appraised value" },
  { id := "44A.7.access", src := a7 [2], kind := .standard, who := .county,
    act := "the Agreement shall stipulate that employees and/or designated representatives of the County will have access to the reinvestment zone during the term of the abatement to inspect the facility to determine if the terms and conditions of the Agreement are being met" },
  { id := "44A.7.inspectNotice", src := a7 [2], kind := .deadline, who := .county, whom := some owner,
    act := "make an inspection only after giving prior notice, and only in such a manner as to not unreasonably interfere with the construction and/or operation of the facility",
    timing := [.before (qty 24 .hour) "the inspection"],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s7_inspectionNoticeHours] },
  { id := "44A.7.inspectWith", src := a7 [2], kind := .procedure, who := .county,
    act := "make all inspections with one or more representatives of the Owner and in accordance with the facility's safety standards" },
  { id := "44A.7.evaluate", src := a7 [3], kind := .obligation, who := deeo,
    act := "upon completion of construction, annually evaluate each facility receiving an abatement to ensure compliance with its Agreement and report violations to the County Attorney, Commissioners Court, and affected taxing jurisdictions",
    timing := [.every (qty 1 .year)] },
  -- Sec 8
  { id := "44A.8.assign", src := src 44 "Sec_8_Assignment" [1], kind := .power, who := .commissionersCourt,
    act := "consent in writing to the assignment of a tax abatement Agreement to a new owner or lessee of a facility; the consent shall not be unreasonably withheld",
    model := [``TxLaw.Harris.Rules.TaxAbatement.s8_mustConsent, ``TxLaw.Harris.Rules.TaxAbatement.valid_needs_consent,
              ``TxLaw.Harris.Rules.TaxAbatement.mustConsent_mayApprove] },
  { id := "44A.8.assume", src := src 44 "Sec_8_Assignment" [1], kind := .standard, who := .role "assignee",
    act := "any assignment shall provide that the assignee irrevocably and unconditionally assumes all the duties and obligations of the assignor upon the same terms and conditions as set out in the Agreement",
    model := [``TxLaw.Harris.Rules.TaxAbatement.s8_valid] },
  { id := "44A.8.sameUse", src := src 44 "Sec_8_Assignment" [1], kind := .eligibility, who := .role "assignee",
    act := "any assignment shall be to an owner that continues the same improvements or repairs to the property (except to the extent completed) and continues the same use of the facility as stated in the original Agreement with the Owner",
    model := [``TxLaw.Harris.Rules.TaxAbatement.s8_valid] },
  { id := "44A.8.indebted", src := src 44 "Sec_8_Assignment" [1], kind := .prohibition, who := .commissionersCourt,
    act := "approve an assignment if the assignor or the assignee is indebted to the County for past due ad valorem taxes or other obligations",
    model := [``TxLaw.Harris.Rules.TaxAbatement.s8_mayApprove, ``TxLaw.Harris.Rules.TaxAbatement.indebted_never_assigned] },
  -- Sec 9
  { id := "44A.9.noncompete", src := src 44 "Sec_9_Non-Compete_Agreements" [1], kind := .prohibition, who := .county,
    act := "grant a tax abatement for projects whose competitive siting consists only of counties that have agreed with the County to forego the use of tax incentives to compete for such projects",
    model := [``TxLaw.Harris.Rules.TaxAbatement.s9_barred, ``TxLaw.Harris.Rules.TaxAbatement.one_free_county_lifts_bar] },
  -- Sec 10
  { id := "44A.10.sunset", src := src 44 "Sec_10_Sunset_Provision,_Tax_Abatements" [1], kind := .effective,
    act := "these Guidelines and Criteria are effective April 25, 2023, and will remain in effect until April 24, 2025",
    timing := [.from_ (date 2023 4 25), .by_ (date 2025 4 24)],
    model := [``TxLaw.Harris.Rules.TaxAbatement.s10_from, ``TxLaw.Harris.Rules.TaxAbatement.s10_until,
              ``TxLaw.Harris.Rules.TaxAbatement.s10_inEffect, ``TxLaw.Harris.Rules.TaxAbatement.sunset],
    issues := [.stale "the sunset date of April 24, 2025 has passed; the code still carries the guidelines and no renewal is recorded"] },
  { id := "44A.10.review", src := src 44 "Sec_10_Sunset_Provision,_Tax_Abatements" [1], kind := .obligation, who := .county,
    act := "at the sunset, review all tax abatement contracts created pursuant to these provisions to determine whether the goals have been achieved",
    timing := [.on (date 2025 4 24)] },
  { id := "44A.10.modify", src := src 44 "Sec_10_Sunset_Provision,_Tax_Abatements" [1], kind := .procedure, who := .county,
    act := "based on that review, modify, renew, or eliminate the Guidelines and Criteria" }]

def ch44Asides : List Aside := [
  { src := pre [1], kind := .caption },
  { src := pre [13], kind := .history },
  { src := d1 [28], kind := .history },
  { src := a2 [62], kind := .history },
  { src := a3 [23], kind := .history },
  { src := a4 [7], kind := .history },
  { src := a5 [13], kind := .history },
  { src := a6 [4], kind := .history },
  { src := a7 [4], kind := .history },
  { src := src 44 "Sec_8_Assignment" [2], kind := .history },
  { src := src 44 "Sec_9_Non-Compete_Agreements" [2], kind := .history },
  { src := src 44 "Sec_10_Sunset_Provision,_Tax_Abatements" [2, 4], kind := .history },
  { src := src 44 "Sec_10_Sunset_Provision,_Tax_Abatements" [3], kind := .editorNote, refs := [.stateCh .TX "312"] }]

/-! ## The shard -/

def norms : List Norm := ch43 ++ ch44pre ++ ch44def ++ ch44s2 ++ ch44s3to10

/-- Sec 2 line 59 repeats line 48 word for word (cluster D451). The Ch 20
identical clusters (D028, D032, D184) are refused: see `refusedSameAs`. -/
def sameAs : List SameAs := [
  { src := a2 [59], canon := a2 [48], cluster := "D451" }]

def asides : List Aside := ch43Asides ++ ch44Asides

def shard : Shard := { id := "S42a", items := items, norms := norms, sameAs := sameAs, asides := asides }

#guard shard.problems.isEmpty

end TxLaw.Harris.Norms.S42a
