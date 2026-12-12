# Triage: robbery-burglary-002

Block for every row: `TxLaw.Rules.PE.RobberyAndBurglary` (abbreviated RB). Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 1511680 | Brown v. State | texcrimapp | 1980-03-19 | RB | no | Fundamental charge error (a theory not alleged); no facts of the offense, and charge sufficiency is not computed. |
| 2388026 | Miracle v. State | texcrimapp | 1980-06-04 | RB | no | Offense of 1972 under former art. 1408; punishment and enhancement questions. |
| 1623079 | Morris v. State | texcrimapp | 1980-11-12 | RB | no | Charge said "threaten or place in fear" where the indictment alleged only fear; charge error, no facts applied to §§ 29.02 or 29.03. |
| 5229316 | Dukes v. State | texcrimapp | 1981-01-21 | RB | no | Corroboration of accomplices and charge error; neither is computed. |
| 2458823 | Williams v. State | texcrimapp | 1981-03-18 | RB | no | Same charge error as Morris; no facts of the offense. |
| 1519599 | Jeffers v. State | texcrimapp | 1983-02-02 | RB | no | Gambling promotion; robbery appears only in a cited indictment-notice case. |
| 1799822 | Woods v. State | texcrimapp | 1983-07-06 | RB | yes | `texcrimapp-1983-woods-v-state-1799822`: unseen pistol held used and exhibited. |
| 2468422 | Ibanez v. State | texcrimapp | 1986-06-11 | RB | no | Capital murder (1980 offense, before the CapitalMurder block). The only robbery question is whether the evidence showed the killing was meant to get the car; `intendedToGetOrKeep` would be the court's own conclusion. |
| 2461507 | Lane v. State | texcrimapp | 1989-01-25 | RB | yes | `texcrimapp-1989-lane-v-state-2461507`: pain from a wallet struggle is enough for robbery by bodily injury. |
| 2384922 | Jackson v. State | texcrimapp | 1994-06-01 | RB | no | Ineffective assistance at jury selection; no rule of §§ 29.02 or 30.02 applied. |
| 2335618 | Cooper v. State | texcrimapp | 2002-01-30 | RB | no | Whether intent may be inferred from a theft right after an assault; the block does not compute inference, and the fields would state the conclusion. |
| 1672847 | Herring v. State | texcrimapp | 2006-09-27 | RB | yes | `texcrimapp-2006-herring-v-state-1672847`: unseen knife used or exhibited (the block cites this case). |
| 2938477 | Clay v. State | texcrimapp | 2007-11-21 | RB | no | Harm from a Confrontation Clause error; no block computes it. |
| 2166699 | Clay v. State | texcrimapp | 2007-11-21 | RB | no | The same opinion as 2938477. |
| 1450982 | Ex parte Hernandez | texcrimapp | 2009-01-28 | RB | no | Parole time credit under Gov't Code §§ 508.149 and 508.283, which no block computes. |
| 2944843 | Sorrells v. State | texcrimapp | 2011-06-22 | RB | duplicate | The same opinion as 2538822, formalized there. |
| 2944842 | Sorrells v. State | texcrimapp | 2011-06-22 | RB | duplicate | The same opinion as 2538822, formalized there. |
| 2538822 | Sorrells v. State | texcrimapp | 2011-06-22 | RB | yes | `texcrimapp-2011-sorrells-v-state-2538822`: both claims fail; the court says the assault's motive is no element, the block's `intendedToGetOrKeep` asks what the violence was for. |
| 4283154 | Moore v. State | texcrimapp (as listed) | 2015-07-31 | RB | no | Not an opinion: an appellant's brief filed in the Sixth Court of Appeals. |
| 10275229 | Floyd v. State | texcrimapp | 2024-11-13 | RB | no | Jury unanimity between § 29.02(a)(1) and (a)(2), not computed; the corpus has only the concurrence. |
