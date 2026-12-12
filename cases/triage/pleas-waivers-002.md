# Triage: pleas-waivers-002

Block for all testable rows: `TxLaw.Rules.CR.PleasAndWaivers` (PW). Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 2451650 | Williams v. State | texcrimapp | 1984-07-11 | PW | yes | texcrimapp-1984-williams-v-state-2451650: capital guilty plea to a jury; no jury waiver, no art. 1.15 evidence needed. |
| 1516702 | Gibson v. State | texcrimapp | 1987-03-04 | PW | yes | texcrimapp-1987-gibson-v-state-1516702: art. 40.08 right lost by failing to object. |
| 2451278 | Honc v. State | texcrimapp | 1989-03-01 | none | no | One conviction per indictment; art. 1.14(b) is only a "cf." citation. No block computes joinder of counts. |
| 2461417 | State v. Murk | texcrimapp | 1991-04-17 | PW | yes | texcrimapp-1991-state-v-murk-2461417: information without a mental state vests jurisdiction; complaint lost. |
| 2438427 | Hillin v. State | texcrimapp | 1991-05-01 | none | no | Amendment of an indictment during trial over objection (art. 28.10). No block computes amendments; 1.14(b) is used only to read art. 28.10(a). |
| 1513102 | Aguilar v. State | texcrimapp | 1993-01-20 | PW | yes | texcrimapp-1993-aguilar-v-state-1513102: information vests jurisdiction despite an invalid complaint; not raisable first on appeal. |
| 1471238 | Marin v. State | texcrimapp | 1993-03-10 | PW | yes | texcrimapp-1993-marin-v-state-1471238: art. 1.051(e) time is waivable only; claim fails (finding on `lostBySilence`). |
| 2432623 | State v. Turner | texcrimapp | 1995-05-10 | PW, CR.CriminalLimitations | yes | texcrimapp-1995-state-v-turner-2432623: limitations bar on the face of the indictment, forfeited on the day of trial. |
| 2426751 | Stine v. State | texcrimapp | 1995-05-10 | PW (read, dropped) | no | County-seat rule of Tex. Const. art. V, § 7 held a systemic requirement nobody can waive. `Right` has no category for a requirement that is not the defendant's right, so any choice would be forced. |
| 2405738 | Sotelo v. State | texcrimapp | 1995-11-01 | none | no | Preservation of a double jeopardy claim that arose in the court of appeals; art. 1.14(b) appears only in the discussion of another case. |
| 2428726 | Carroll v. State | texcrimapp | 1998-09-16 | PW (read, dropped) | no | Whether a written waiver of self-incrimination reaches punishment after a guilty plea (unitary trial). No definition computes that scope; `confrontationWaivedAtPunishment` is about art. 1.15 confrontation only. |
| 2939374 | Teal v. State (slip opinion) | texcrimapp | 2007-03-07 | PW | no (duplicate) | Same decision as 1396275, formalized there. |
| 1396275 | Teal v. State | texcrimapp | 2007-03-07 | PW | yes | texcrimapp-2007-teal-v-state-1396275: defective indictment vests jurisdiction; objection after the jury was empaneled forfeited. |
| 2166623 | Collins v. State | texcrimapp | 2007-11-21 | PW (read, dropped) | no | Whether a judgment nunc pro tunc may add back-time credit; the court says waiver of the credit is not the question before it. |
| 1496219 | Ex parte Reedy | texcrimapp | 2009-04-29 | PW | yes | texcrimapp-2009-ex-parte-reedy-1496219: unobjected indictment defect barred on habeas; habeas waivable. |
| 2284406 | Puente v. State | texcrimapp | 2010-09-22 | PW (read, dropped) | no | Whether altering a written judicial confession amends the indictment (arts. 28.10, 28.11). Sufficiency under art. 1.15 is not decided. |
| 2831416 | In re State Bar of Texas | tex | 2014-08-22 | PW | yes | tex-2014-in-re-state-bar-2831416: acquitted defendant may waive expunction rights (art. 1.14(a)); a thin test. |
| 9431482 | Delarosa v. State | texcrimapp | 2023-10-04 | none | no | The sampled text holds only Yeary, J.'s dissent; the Court's reasoning is not there to test. |
| 10623467 | Tates v. State | texcrimapp | 2025-07-02 | PW | yes | texcrimapp-2025-tates-v-state-10623467: art. 33.03 presence not forfeited (from the concurrence); claim fails (finding on `lostBySilence`). |
| 2445484 | Smith v. State | texcrimapp | 1967-05-10 | PW | yes | texcrimapp-1967-smith-v-state-2445484: art. 1.15 satisfied on a plea; the oral stipulation point is `#disputed`. |
