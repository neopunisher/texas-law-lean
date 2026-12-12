# Triage: batch existing-054

Random sample of opinions citing Penal Code §§ 46.02 and 46.04. 20 opinions read, 4 case folders written (one more row is a duplicate of one of them). Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 1502911 | Johnson v. State | texcrimapp | 1983-05-18 | PE.UnlawfulCarryingWeapons | no | Whether necessity (§ 9.22) is available for carrying on licensed premises; no block computes § 9.22, and the court did not detail facts. |
| 2383813 | Banks v. State | texcrimapp | 1983-06-15 | PE.SelfDefense | no | Right to arm oneself and seek an explanation, before § 9.31(b)(5) existed; the block's earliest text of § 9.31 is 1995. |
| 1799926 | Armstrong v. State | texcrimapp | 1983-07-20 | PE.UnlawfulCarryingWeapons | no | Necessity instruction for carrying a handgun after threats; no block computes § 9.22. |
| 2373876 | Christian v. State | texcrimapp | 1985-02-13 | PE.UnlawfulCarryingWeapons | no | Sufficiency of "carrying on or about his person" for nunchucks (a club); the block takes carrying as a fact and has no club. |
| 1793720 | Wisdom v. State | texcrimapp | 1986-04-23 | PE.RepeatFelonyOffenders | no | Former § 46.05 (violent felony), and one prior cannot both prove an element and enhance; no block computes that bar. |
| 1516638 | Huffman v. State | texcrimapp | 1987-03-18 | PE.UnlawfulCarryingWeapons | no | Variance in the name of a licensed premises; former § 46.02(c), not modelled. |
| 2436754 | Crosby v. State | texcrimapp | 1987-11-12 | PE.UnlawfulCarryingWeapons | no | Search of an entertainer's dressing room in a licensed club; nothing a block computes. |
| 1716683 | Moosani v. State | texcrimapp | 1995-12-06 | PE.UnlawfulCarryingWeapons | no | Common law defense for habitually carrying between home and work; the block has neither that defense nor the text then in force. |
| 4895134 | Ferguson v. Texas DPS | tex | 2021-06-25 | PE.UnlawfulCarryingWeapons | no | Concurrence in the denial of a petition for review; the Court applied no rule. |
| 10290186 | Bittick v. State | texcrimapp | 2024-11-27 | PE.UnlawfulCarryingWeapons | no | Holding is that § 71.02 needs only one predicate crime; no block computes § 71.02. §§ 46.02 and 46.04(a-1) appear only to distinguish Martin. |
| 1619394 | State v. Mason | texcrimapp | 1998-10-28 | PE.UnlawfulCarryingWeapons | yes | `texcrimapp-1998-state-v-mason-1619394`; 2 claims, both stale and failing under today's § 46.04(g) (added 2009). |
| 1768927 | Hall v. State | texcrimapp | 2007-05-09 | CR.JuryChargeAndPunishment | yes | `texcrimapp-2007-hall-v-state-1768927`; art. 37.09, 2 claims proved. § 46.04 is cited only in passing. |
| 2941509 | Tapps v. State | texcrimapp | 2009-09-30 | PE.UnlawfulCarryingWeapons | yes | `texcrimapp-2009-tapps-v-state-2941509`; state jail felony as predicate (thin test), 4 claims hold but stale. |
| 2941508 | Tapps v. State | texcrimapp | 2009-09-30 | PE.UnlawfulCarryingWeapons | yes (duplicate) | Same opinion as cluster 2941509; formalized there, no second folder. |
| 1464366 | Hubert v. State | texcrimapp | 2010-05-26 | PE.UnlawfulCarryingWeapons | no | Grandfather's authority to consent to a search; nothing a block computes. |
| 2546892 | Ex parte Jimenez | texcrimapp | 2012-02-08 | PE.UnlawfulCarryingWeapons | no | Setting aside the predicate felony later does not void the conviction; former § 46.05, and the block has no input for a later set-aside. |
| 4273344 | Simington v. State | tex (as listed) | 2015-07-02 | PE.UnlawfulCarryingWeapons | no | The record is a petition for discretionary review with the court of appeals opinion attached; it decides sufficiency of possession, which the block takes as a fact. |
| 4278757 | Turner v. State | tex (as listed) | 2015-08-18 | PE.UnlawfulCarryingWeapons | no | A party's petition for discretionary review (rejected at filing); no court holding. |
| 6240857 | Ex parte Clay | texcrimapp | 2018-01-31 | PE.RepeatFelonyOffenders | no | Same prior used for felon status and for enhancement; only the dissent's text is in the record, and no block computes the bar. |
| 8245968 | Ex parte Woods | texcrimapp | 2022-09-28 | PE.UnlawfulCarryingWeapons, PE.RepeatFelonyOffenders | yes | `texcrimapp-2022-ex-parte-woods-8245968`; one offense for two firearms (stale, holds) and the two recited punishment ranges (proved). |

## Tool finding

`build_amendments` in `tools/case.py` matches `Acts (\d{4}),[^\n;]*`. The "Amended by:" part of a source note separates acts with periods, so one match swallows all of them and only one row is written. For § 46.04 the 2009, 2019 and 2021 acts are missing from `results/section-amendments.csv`, and H.B. 2730 (2009) is listed as 2003; § 46.02 loses its 2007 to 2019 acts in the same way. Claims can therefore be reported as proved or failing when they should be stale. Not changed here.
