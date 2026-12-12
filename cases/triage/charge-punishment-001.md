# Triage: charge-punishment-001 (jury charge and punishment)

Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`. Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 2465057 | James v. State | texcrimapp | 1967-06-28 | CR.JuryChargeAndPunishment | no | Affirmed on rehearing because the objection did not "distinctly specify" its ground; that judgment is the input `specifiesGround`, so a claim would repeat the holding. |
| 2440171 | Bass v. State | texcrimapp | 1968-02-14 | CR.JuryChargeAndPunishment | yes | texcrimapp-1968-bass-v-state-2440171 |
| 2375174 | Parker v. State | texcrimapp | 1968-07-24 | CR.JuryChargeAndPunishment | yes | texcrimapp-1968-parker-v-state-2375174 |
| 1566651 | Walker v. State | texcrimapp | 1969-04-02 | CR.JuryChargeAndPunishment | yes | texcrimapp-1969-walker-v-state-1566651 |
| 2464455 | Branch v. State | texcrimapp | 1969-06-18 | CR.JuryChargeAndPunishment | yes | texcrimapp-1969-branch-v-state-2464455 |
| 1534444 | Garza v. State | texcrimapp | 1971-05-26 | CR.JuryChargeAndPunishment | yes | texcrimapp-1971-garza-v-state-1534444 |
| 1663304 | Gilder v. State | texcrimapp | 1972-01-11 | CR.JuryChargeAndPunishment | no | Reversed for admitting an uninterpreted breath-test result; no charge or punishment rule was applied. |
| 1632034 | McCarter v. State | texcrimapp | 1972-03-01 | CR.JuryChargeAndPunishment | no | Too little time to write objections, held harmless because no limiting instruction was due for testimony that was also direct evidence; neither reasonable time nor dual-purpose evidence is computed. |
| 1661506 | Wood v. State | texcrimapp | 1974-11-06 | CR.JuryChargeAndPunishment | no | Whether the definition of "presence" commented on the weight of the evidence is itself the input to `s3614_forbidden`. |
| 2430627 | Mott v. State | texcrimapp | 1976-11-17 | CR.JuryChargeAndPunishment | yes | texcrimapp-1976-mott-v-state-2430627 |
| 1514997 | Evans v. State | texcrimapp | 1980-07-16 | CR.JuryChargeAndPunishment | yes | texcrimapp-1980-evans-v-state-1514997 |
| 1659784 | Doyle v. State | texcrimapp | 1982-04-28 | CR.JuryChargeAndPunishment | yes | texcrimapp-1982-doyle-v-state-1659784 (fails: `fundamental` lacks the omitted-element category) |
| 1502560 | Olveda v. State | texcrimapp | 1983-03-16 | CR.JuryChargeAndPunishment | yes | texcrimapp-1983-olveda-v-state-1502560 |
| 1518219 | Haynie v. State | texcrimapp | 1988-06-15 | CR.JuryChargeAndPunishment | yes | texcrimapp-1988-haynie-v-state-1518219 |
| 5247939 | Taylor v. State | texcrimapp | 1989-03-15 | CR.JuryChargeAndPunishment | no | Only question is whether the objection was specific enough; specificity is an input (`specifiesGround`), not computed. |
| 2377590 | Posey v. State | texcrimapp | 1998-03-25 | CR.JuryChargeAndPunishment | yes | texcrimapp-1998-posey-v-state-2377590 |
| 2387432 | Giesberg v. State | texcrimapp | 1998-09-30 | CR.JuryChargeAndPunishment | yes | texcrimapp-1998-giesberg-v-state-2387432 (fails: `isError` has no exception for negating theories such as alibi) |
| 1504742 | Gray v. State | texcrimapp | 2004-12-15 | CR.JuryChargeAndPunishment | no | Whether the synergistic-effect paragraph added an unalleged theory is itself the input `convictsOnUnallegedTheory`; the comment-on-evidence ground was not granted. |
| 2939292 | Druery v. State | texcrimapp | 2007-04-04 | CR.JuryChargeAndPunishment | yes | texcrimapp-2007-druery-v-state-2939292 |
| 2943601 | Mays v. State | texcrimapp | 2010-04-28 | CR.JuryChargeAndPunishment | no | The lesser-included ruling is that no affirmative evidence showed recklessness, which is what an `Account` would have to encode; the other charge points turn on harm, specificity or art. 37.071, not computed. |

20 read: 13 testable and formalized, 7 not testable. Of the 13, 11 hold and 2 fail (Doyle, Giesberg).
