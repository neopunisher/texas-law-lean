# Triage: batch existing-056

All 20 opinions cite Penal Code § 49.04 (some also § 49.09). One is testable.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 2942201 | Sierra v. State | texcrimapp | 2009-04-01 | PE.DwiGrading | no | Sufficiency of a deadly-weapon finding (reckless or dangerous driving). No block computes the finding. |
| 2943574 | Bowley v. State | texcrimapp | 2010-05-05 | PE.DwiGrading; PE.RepeatFelonyOffenders | no | Whether an instruction to disregard was required after a question about plea talks. The grade, habitual status and 30 years are recited, not decided. |
| 1370663 | Kuciemba v. State | texcrimapp | 2010-05-26 | PE.DwiGrading | no | Sufficiency of intoxication at the time of driving (temporal link). Not computed. |
| 2947177 | Kirsch v. State | texcrimapp | 2012-01-25 | CR.JuryChargeAndPunishment | no | Defining "operate" commented on the weight of the evidence. The block takes features such as `singlesOutEvidence` as inputs and has none for a definition that only steers the jury; setting one would enter the holding as a fact. |
| 2947176 | Kirsch v. State | texcrimapp | 2012-01-25 | CR.JuryChargeAndPunishment | no (duplicate) | The same opinion as cluster 2947177. |
| 2539465 | Lackey v. State | texcrimapp | 2012-03-07 | PE.DwiGrading | no | Preservation of a challenge to an appointed judge's authority. One prior making the DWI Class A is a footnote recital. |
| 2547894 | Texas DPS v. Caruana | tex | 2012-03-30 | none | no | Admissibility of an unsworn arrest report in a license hearing. Not computed. |
| 2946570 | Brewer v. State | texcrimapp | 2012-06-06 | none | no | Preservation of a complaint about the judge's comment during testimony. The block's preservation rule is for the jury charge only. |
| 2946079 | Crenshaw v. State | texcrimapp | 2012-09-26 | CR.JuryChargeAndPunishment | no | Whether the per se definition in the abstract charge enlarged an allegation of impairment only. Variance and notice are not computed; § 49.01(2) is not computed by the DWI block. |
| 2948891 | Clay v. State | texcrimapp | 2013-01-09 | CR.StatementsAndSuppression | no | Whether a warrant affidavit may be sworn by telephone. The block takes `affidavitSworn` as an input, which is the holding itself. |
| 2947628 | Farmer v. State | texcrimapp | 2013-10-09 | PE.CulpabilityAndParties | no | Entitlement to a voluntariness instruction under § 6.01(a), which no block models. That DWI needs no mental state is a premise the culpability block already takes from this opinion. |
| 4264564 | McGruder v. State | tex (listed) | 2015-02-27 | none | no | Not an opinion: a petitioner's brief on the mandatory blood draw statute. No ruling in the text. |
| 4269939 | Whitfield v. State | tex (listed) | 2015-05-12 | none | no | Not an opinion: a petition for discretionary review on confrontation at a suppression hearing. |
| 3062011 | Douds v. State | texcrimapp | 2015-10-14 | CR.StatementsAndSuppression | no | Preservation of a warrantless blood draw complaint. Not computed; the search itself was not decided. |
| 4279695 | Moore v. State | tex (listed) | 2015-10-22 | CR.StatementsAndSuppression | no | Not an opinion: the State's petition for discretionary review, with the Eastland court's opinion attached. |
| 4281022 | Nava v. State | tex (listed) | 2015-12-11 | CR.StatementsAndSuppression | no | Not an opinion: the State's petition on the community caretaking stop, with the First Court's opinion attached. |
| 5449397 | Ex parte Bowman | texcrimapp | 2017-06-28 | PE.DwiGrading | no | Ineffective assistance (Strickland) at a 2005 DWI trial. Not computed; the later Class A enhancement is background. |
| 4611143 | Couthren v. State | texcrimapp | 2019-04-17 | PE.DwiGrading | no | Sufficiency of a deadly-weapon finding. Not computed; the third-degree grade on two priors is recited. |
| 6244122 | Hyland v. State | texcrimapp | 2019-06-05 | CR.StatementsAndSuppression | no | Probable cause in a blood warrant affidavit after a Franks hearing. The block takes what the affidavit shows as inputs. |
| 4722427 | Burg v. State | texcrimapp | 2020-01-29 | PE.DwiGrading | yes | `texcrimapp-2020-burg-v-state-4722427` (0.212 makes a first DWI Class A; the term and fine are within range. The grade is the undisputed premise of the preservation holding; preservation itself is not computed) |
