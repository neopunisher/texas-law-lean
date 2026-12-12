# Triage: batch existing-030

Random-sample opinions citing a section an existing block models (all cite Penal
Code § 12.42, mostly as the source of a life sentence that is not at issue; one
also § 31.03). All date from 1982-1983, before the dated rules of
PE.RepeatFelonyOffenders begin (1 September 1994). Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 2459107 | Ex Parte Rice | texcrimapp | 1982-03-17 | PE.RepeatFelonyOffenders | no | Habeas attack on a 1964 weapon conviction under former art. 489c (not modelled). A final felony conviction stays usable for enhancement although the law changed; the block takes a prior's kind as an input, so a claim would repeat the holding. |
| 1774765 | Garza v. State | texcrimapp | 1982-03-31 | none | no | Jury misconduct (other evidence about the defendant's record, art. 40.03(7)). No block computes it; the § 12.42(d) life sentence is recited. |
| 2459062 | Johnson v. State | texcrimapp | 1982-03-31 | none | no | Discretionary review refused; only a concurrence on jury argument. Nothing is decided. |
| 1622436 | Ricondo v. State | texcrimapp | 1982-06-30 | CR.PleasAndWaivers | no | On rehearing, a misstated punishment range was not reversible "under the particular circumstances" (plea changed mid-trial in a bifurcated trial; full range later in the charge). The block has no input for that procedure, and the answer would turn on how `knewAnyway` is filled. |
| 1776191 | Diremiggio v. State | texcrimapp | 1982-07-07 | PE.RepeatFelonyOffenders | no | Whether a suspended Virginia sentence was a final conviction. Finality is not modelled. |
| 1776175 | Taylor v. State | texcrimapp | 1982-07-14 | PE.RobberyAndBurglary | no | Variance: the indictment alleged the clerk was threatened by use of a handgun, but the gun was turned only on another employee. The block computes § 29.03(a)(2), not the allegations of an indictment (and not parties). |
| 2451560 | Beasley v. State | texcrimapp | 1982-09-15 | CR.StatementsAndSuppression | yes | `texcrimapp-1982-beasley-v-state-2451560` (voluntary confessions after an unjustified detention, no intervening event shown; claims hold). |
| 1518562 | Ex Parte Augusta | texcrimapp | 1982-10-06 | PE.RepeatFelonyOffenders | no | Double jeopardy bars a second try at proving a prior after the proof of sequence was held insufficient. No block computes it, and the opinion does not restate the dates. |
| 2440366 | Newton v. State | texcrimapp | 1982-10-27 | CN.BillOfRightsAndProperty | no | State not ready under the Speedy Trial Act (art. 32A.02). No block computes its time limits; the CN block records only the later holding that the Act is invalid. |
| 1637439 | Williams v. State | texcrimapp | 1982-11-24 | PE.InsanityDefense | no | Harmless unresponsive answer, and a 1972 mental commitment offered to raise a presumption of insanity; the block does not model that presumption. |
| 5237230 | Mayo v. State | texcrimapp | 1982-12-15 | none | no | Harm from showing the jury a void prior conviction. No block computes harm; the third degree maximum is a recital. |
| 1798844 | Brooks v. State | texcrimapp | 1982-12-15 | PE.RepeatFelonyOffenders | no | Evidence, affidavit and preservation points; a Nebraska conviction counts as a felony on the admitted penitentiary sentence. Felony status is an input of the block. |
| 1502843 | Phillips v. State | texcrimapp | 1983-01-05 | none | no | Constitutional speedy trial (Barker v. Wingo balancing). No block computes it. |
| 2444887 | Welch v. State | texcrimapp | 1983-01-18 | none | no | Evidence heard before the plea to the enhancement allegations was not before the jury. No block computes the order of trial. |
| 1519819 | Coleman v. State | texcrimapp | 1983-03-16 | CR.StatementsAndSuppression | yes | `texcrimapp-1983-coleman-v-state-1519819` (questioning after a request for counsel; claims hold). |
| 2407868 | Gonzales v. State | texcrimapp | 1983-03-23 | CR.StatementsAndSuppression | no | Balloons in the mouth: the contested point was whether officers' training made them immediately apparent as contraband. The block does not ask that (`plainView` or `sawOrSmelledContraband` alone justifies a person search), so either field would carry the holding. |
| 1782542 | Apple v. State | texcrimapp | 1983-03-23 | PE.RepeatFelonyOffenders | no | Dismissed under the Speedy Trial Act (not computed). The remark that no offense date proved the § 12.42(d) sequence is a failure of proof said in passing; the block has no unproved date. |
| 1782711 | English v. State | texcrimapp | 1983-03-30 | CR.StatementsAndSuppression; PE.RobberyAndBurglary | no | Home entry without warrant: the contested points (consent, exigency under art. 14.04) are inputs of the block. Knife as a deadly weapon: `capableAsUsed` is the finding itself. |
| 1782737 | Prior v. State | texcrimapp | 1983-04-06 | none | no | Admission of extraneous exposures. No block computes it; that the charged offense was proven is background. |
| 1502575 | Acosta v. State | texcrimapp | 1983-06-01 | PE.RepeatFelonyOffenders | no | Burden to show that California priors on information were void. Validity of a prior is not modelled. |
