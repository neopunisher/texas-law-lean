# Morales v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 43357
- Decided: 31 December 1970; on rehearing 24 March 1971 (466 S.W.2d 293)
- CourtListener cluster: 1783097
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (former art. 38.22, §§ 6 and 7, *Miranda*)

## Facts (from the opinion)

Israel Morales, Juan Morales and Brijido Pena were tried together for a killing
on 27 February 1969. Days later Israel and Pena went to the police chief, who
warned them; a justice of the peace also warned them. Israel gave a written
statement. At trial the State cross-examined Israel, who testified, with a
sentence from it; his own lawyer then put the whole statement in. Counsel
repeatedly asked for a hearing outside the jury's presence on whether the
defendants' statements were voluntary. It was refused, and the chief testified
to what Pena had said.

## What the court held (on rehearing)

- Pena: his oral statement should not have gone to the jury until the court had
  decided its admissibility outside the jury's presence. Reversed and remanded.
  > "Brijido's oral inculpatory statement should not have been admitted before
  > the jury until the court had first determined its admissibility"
- Israel: whether or not the warnings met *Miranda*, the statement was properly
  used to impeach him. Affirmed.
  > "Portions of this confession were properly admitted to impeach his testimony"
- Juan: evidence insufficient on the law of principals (not tested).

Results checked:

1. Pena's challenge required the court's own finding, outside the jury.
2. *Miranda* does not bar Israel's statement as impeachment.
3. Israel's statement was admissible to impeach him.

## Formalization notes

- Governing date: the opinion gives no date for the statements, only "several
  days" after 27 February 1969; 1 March 1969 is used. Nothing turns on it.
- Pena: `voluntarinessQuestioned := true` from counsel's objections.
- Israel: written, in custody (assumed; he had gone to the station himself),
  `fromMagistrate` from the justice of the peace's testimony,
  `offeredFor := .impeachment`. The opinion does not show that the warnings
  appeared on the face of the paper; former art. 38.22 applied to impeachment
  too, so claim 3 assumes they did. The court did not discuss art. 38.22.
- `warnings` otherwise leaves out the appointed-lawyer warning and waiver, the
  gap appellant relied on for *Miranda*.
