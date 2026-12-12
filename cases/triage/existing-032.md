# Triage: batch existing-032

Random-sample opinions citing a section an existing block models (here all cite
Penal Code § 12.42, mostly in passing). Twenty opinions, 1986 to 1988. Not
legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 2458251 | Ex parte Gonzales | texcrimapp | 1986-02-12 | none | no | Double jeopardy bars the State from proving a substitute prior after a failure of proof. Which priors may be used is the whole decision; the § 12.42(a)/(d) consequence only follows from it, and no block computes it. |
| 2391538 | Whalon v. State | texcrimapp | 1986-02-19 | PE.RepeatFelonyOffenders | yes | texcrimapp-1986-whalon-v-state-2391538 (one prior robbery alone makes third degree theft punishable as second degree; claims stale, no text before 1994) |
| 1777016 | Cude v. State | texcrimapp | 1986-03-05 | none | no | Sufficiency of affirmative links to drugs in another's apartment. No block computes them; § 12.42(d) is a recital. |
| 1499781 | Jones v. State | texcrimapp | 1986-03-05 | PE.RepeatFelonyOffenders | no | Proof that a prior conviction was final when the sentence shows an appeal. The block takes finality as given. |
| 2458284 | Mulder v. State | texcrimapp | 1986-04-09 | CR.StatementsAndSuppression | yes | texcrimapp-1986-mulder-v-state-2458284 (art. 38.14 corroboration of an accomplice) |
| 2391803 | Fain v. State | texcrimapp | 1986-12-17 | CR.JuryChargeAndPunishment | yes | texcrimapp-1986-fain-v-state-2391803 (unobjected, uncontested charge error on sequence: no egregious harm) |
| 1485436 | Gressett v. State | texcrimapp | 1986-12-17 | CR.StatementsAndSuppression | yes | texcrimapp-1986-gressett-v-state-1485436 (refusal of a blood test out of custody is not barred by art. 38.22; the block lacks a prompt for a test request) |
| 2434124 | Ex parte Wilson | texcrimapp | 1987-02-04 | none | no | Ineffective assistance: a plea offer not passed on. No block computes it; the life sentence under former § 12.42(d) is a recital. |
| 2430949 | Collins v. State | texcrimapp | 1987-04-01 | CR.StatementsAndSuppression | no | Whether asking about a lawyer in another city invokes counsel. The block takes the kind of invocation as input, so a claim would put the holding in a fact field. |
| 2430952 | Velasquez v. State | texcrimapp | 1987-04-08 | none | no | Spousal disqualification (former art. 38.11). Not modelled. |
| 1668437 | Ex parte Russell | texcrimapp | 1987-07-01 | CR.HabeasCorpus | no | Waiver, by failure to object, of a void prior used only as punishment evidence. The block has no field for a missing objection; setting `couldHaveAppealed` would encode the holding. |
| 1668453 | Ex parte Klasing | texcrimapp | 1987-09-16 | PE.RepeatFelonyOffenders; CR.CriminalLimitations | no | Limitations presumption cannot prove the date of a prior to a jury not instructed on it. No block computes that; the offense date is unknown, and the three-year period is only a premise. Overruled in part by *Ex parte Brown* (1496905). |
| 2467130 | Robinson v. State | texcrimapp | 1987-09-16 | CR.PleasAndWaivers | yes | texcrimapp-1987-robinson-v-state-2467130 (misstated range, sentence within both: substantial compliance) |
| 1513455 | Ex parte Sewell | texcrimapp | 1987-10-07 | none | no | Double jeopardy bars seeking habitual status at retrial after abandoning a prior. Not computed. |
| 1513787 | Woodfox v. State | texcrimapp | 1987-12-02 | CR.JuryChargeAndPunishment | no | Whether others' testimony can raise mistake of fact for a silent defendant. `raisedByEvidence` is an input, so a claim would restate the holding; § 8.02 for unauthorized use is not modelled. |
| 2468597 | Human v. State | texcrimapp | 1988-03-16 | PE.DwiGrading | no | Sufficiency of circumstantial proof that the defendant was the person in two prior DWI judgments. Identity and variance are not computed; art. 6701l-1 has no version in the block. |
| 2468477 | Ware v. State | texcrimapp | 1988-04-06 | none | no | Whether a prior involuntary manslaughter was a violent felony under former § 46.05. That element is no longer in § 46.04 and no block has it. |
| 1780490 | Turner v. State | texcrimapp | 1988-05-18 | none | no | Admission of an extraneous offense. Not computed; § 12.42(c) is a recital. |
| 1496905 | Ex parte Brown | texcrimapp | 1988-09-14 | CR.HabeasCorpus | yes | texcrimapp-1988-ex-parte-brown-1496905 (sufficiency of sequence proof not cognizable on habeas) |
| 2402746 | Ex parte Christian | texcrimapp | 1988-11-23 | CR.HabeasCorpus | yes | texcrimapp-1988-ex-parte-christian-2402746 (same rule as Brown) |
