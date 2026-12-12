# Triage: confessions-004

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 1427754 | Nonn v. State | texcrimapp | 2003-10-15 | CR.StatementsAndSuppression | yes | texcrimapp-2003-nonn-v-state-1427754 |
| 2936065 | Weathers v. State | texcrimapp | 2003-10-22 | CR.StatementsAndSuppression | no | The disputes are whether "You mean I can call a lawyer if I want?" invoked counsel (a classification the block takes as input) and what the face of the statements shows (a record finding). |
| 2939027 | Davis v. State (Irving Alvin Davis) | texcrimapp | 2007-06-13 | CR.StatementsAndSuppression | yes | texcrimapp-2007-davis-v-state-2939027 (block error in `inCustody`) |
| 2334003 | Oursbourn v. State | texcrimapp | 2008-06-04 | CR.StatementsAndSuppression | yes | texcrimapp-2008-oursbourn-v-state-2334003 |
| 2940517 | Oursbourn v. State (second record) | texcrimapp | 2008-06-04 | CR.StatementsAndSuppression | duplicate | Same opinion as 2334003; covered by texcrimapp-2008-oursbourn-v-state-2334003. |
| 2941438 | Resendez v. State | texcrimapp | 2009-10-21 | CR.StatementsAndSuppression | no | Decided only on preservation of the art. 38.22 complaint; no block computes preservation. |
| 2187417 | Ford v. State | texcrimapp | 2009-10-21 | CR.StatementsAndSuppression | no | Whether a suppression hearing may rest on an unsworn police report (art. 28.01); not computed. |
| 2943865 | Joseph v. State | texcrimapp | 2010-02-24 | CR.StatementsAndSuppression | yes | texcrimapp-2010-joseph-v-state-2943865 |
| 2948716 | Jacobson v. State | texcrimapp | 2013-02-06 | none | no | Abolishes the De Garmo estoppel doctrine; jury argument, not suppression. |
| 4279382 | Benton v. State | tex (CCA filing with the Eastland court of appeals opinion) | 2015-09-18 | CR.StatementsAndSuppression | yes | tex-2015-benton-v-state-4279382 |
| 6448549 | Sandoval v. State | texcrimapp | 2022-03-02 | CR.StatementsAndSuppression | yes | texcrimapp-2022-sandoval-v-state-6448549 |
| 8515718 | Ex parte Salinas | texcrimapp | 2022-11-16 | CR.StatementsAndSuppression | no | Ineffective assistance: counsel not deficient on an unsettled question (whether a refusal to answer is part of an oral statement); no rule applied to decide admissibility. |
| 9520210 | Acosta v. State | texcrimapp | 2024-06-05 | CR.StatementsAndSuppression | no | The record holds only a concurrence on whether § 3(c) belongs in the jury charge; no holding of the court and no facts. |
| 1526233 | Taylor v. State | texcrimapp | 1967-06-14 | CR.StatementsAndSuppression | yes | texcrimapp-1967-taylor-v-state-1526233 (1 claim fails: pre-Chimel search doctrine missing) |
| 1527009 | Lujan v. State | texcrimapp | 1968-05-29 | CR.StatementsAndSuppression | yes | texcrimapp-1968-lujan-v-state-1527009 (fails: block has no rule for in-court identification) |
| 1566670 | Gaston v. State | texcrimapp | 1969-03-12 | CR.StatementsAndSuppression | no | The only issue is whether the affidavit showed the unnamed informant reliable; `Warrant` has no such feature, so the block would answer the same either way. |
| 2464495 | Corbitt v. State | texcrimapp | 1969-07-16 | CR.StatementsAndSuppression | yes | texcrimapp-1969-corbitt-v-state-2464495 |
| 1522501 | Hamel v. State | texcrimapp | 1979-03-28 | CR.StatementsAndSuppression | yes | texcrimapp-1979-hamel-v-state-1522501 |
| 1632971 | Knox v. State | texcrimapp | 1979-09-19 | CR.StatementsAndSuppression | yes | texcrimapp-1979-knox-v-state-1632971 |
| 2437775 | Ebarb v. State | texcrimapp | 1980-05-28 | CR.StatementsAndSuppression | no | The only question is whether a tip of unshown reliability was a specific articulable fact justifying a stop, which the block takes as input (`specificFacts`). |
