# Triage: batch appeal-arrest-003

Block under test: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (CCP art. 35.16; abbreviated AAS). 20 opinions read for this batch: 14 formalized, 6 not testable. Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 1511441 | Esquivel v. State | texcrimapp | 1980-01-09 | AAS | yes | texcrimapp-1980-esquivel-v-state-1511441 |
| 1637408 | Banks v. State | texcrimapp | 1982-11-03 | AAS | yes | texcrimapp-1982-banks-v-state-1637408 |
| 1748324 | Santana v. State | texcrimapp | 1986-04-09 | none | no | The only art. 35.16 point is a limit on voir dire about a lesser offense, held not reversible because the evidence did not raise the offense; no ruling on a venireperson |
| 2461154 | Clark v. State | texcrimapp | 1986-09-17 | AAS | yes | texcrimapp-1986-clark-v-state-2461154 |
| 2434132 | Sawyers v. State | texcrimapp | 1986-10-29 | AAS | yes | texcrimapp-1986-sawyers-v-state-2434132 (Bowser not expressible: higher burden of proof) |
| 1675432 | Barnard v. State | texcrimapp | 1987-04-08 | AAS | yes | texcrimapp-1987-barnard-v-state-1675432 |
| 2364191 | Drew v. State | texcrimapp | 1987-09-30 | AAS (gap) | no | Both art. 35.16(b)(3) rulings (Smith, Cotton) held the venireman would hold the State to more than the law requires; the block has no fact for that. Other points (new trial, sufficiency, argument) have no block |
| 1563012 | Felder v. State | texcrimapp | 1988-09-14 | AAS | yes | texcrimapp-1988-felder-v-state-1563012 (preservation only; the two juror biases are not expressible) |
| 1784392 | Warren v. State | texcrimapp | 1989-03-22 | AAS | yes | texcrimapp-1989-warren-v-state-1784392 |
| 2405635 | Rogers v. State | texcrimapp | 1989-05-03 | AAS | yes | texcrimapp-1989-rogers-v-state-2405635 |
| 2456529 | Thomas v. State | texcrimapp | 1990-10-03 | AAS | yes | texcrimapp-1990-thomas-v-state-2456529 (the block's docstrings cite it) |
| 1766632 | Butler v. State | texcrimapp | 1992-05-06 | AAS | yes | texcrimapp-1992-butler-v-state-1766632 (complete-list holding; the excusal itself is art. 35.03, not modelled) |
| 1471159 | Garrett v. State | texcrimapp | 1993-01-13 | AAS | yes | texcrimapp-1993-garrett-v-state-1471159 (the block's docstrings cite it) |
| 1685877 | Maddux v. State | texcrimapp | 1993-06-09 | none | no | Holds a voir dire question proper (commitment question); expressly leaves open whether the answer would be cause; the block does not model commitment questions |
| 2469568 | Colella v. State | texcrimapp | 1995-10-11 | AAS | yes | texcrimapp-1995-colella-v-state-2469568 |
| 1617655 | Quinn v. State | texcrimapp | 1997-12-03 | none | no | Juror's out-of-court conversation and motion for new trial; declines to apply art. 35.16(a)(10) after seating; no block computes juror misconduct |
| 2105493 | Ford v. State | texcrimapp | 2002-05-01 | none | no | Harm analysis for a denied jury shuffle (art. 35.11); no block computes it |
| 1588783 | Granados v. State | texcrimapp | 2002-05-08 | AAS | yes | texcrimapp-2002-granados-v-state-1588783 |
| 1691011 | Sanchez v. State | texcrimapp | 2005-06-22 | none | no | Harm standard for improper commitment questions (rejects the four-step test there); no block computes harm of that kind |
| 1768960 | White v. State | texcrimapp | 2007-06-06 | AAS | yes | texcrimapp-2007-white-v-state-1768960 (the disqualification is the premise; the art. 44.46 holding is not modelled) |

## Suspected block errors

1. `otherUnfitnessIsCause` is false for every ruling from 6 May 1992 (*Butler*). *Granados* (2002), footnote 37, citing *Mason v. State*, 905 S.W.2d 570, 577 (1995), says the State may still challenge on unlisted facts showing the venireperson "incapable of or unfit for jury service". Art. 35.16(a) opens: "A challenge for cause is an objection made to a particular juror, alleging some fact which renders the juror incapable or unfit to serve on the jury." *Mason* itself was not read.
2. No `Stance` for a venireperson who would hold the State to more than proof beyond a reasonable doubt (*Sawyers*, *Drew*; art. 35.16(b)(3): "any phase of the law upon which the State is entitled to rely"). Note that *Garrett* holds that wanting more than the legally sufficient minimum is not by itself bias, so the new fact must be distinct from `wantsMoreProofOfDangerousness`. The same list lacks requiring proof of a non-element such as motive (*Esquivel*, Gil).
3. No `Stance` under art. 35.16(c)(2) ("any of the law applicable to the case upon which the defense is entitled to rely") for a juror who would weigh parole against instructions (*Felder*, Johnson) or answer the deliberateness issue yes on any intentional murder (*Felder*, Stamford).
