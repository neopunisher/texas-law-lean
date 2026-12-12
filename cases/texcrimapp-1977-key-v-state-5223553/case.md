# Key v. State

- Court: Court of Criminal Appeals of Texas; opinion by Green, Commissioner, approved by the Court
- Decided: 21 September 1977
- CourtListener cluster: 5223553
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (arts. 36.14, 36.19)

## Facts

On 29 November 1975 Key and his wife ran up a $28.75 bar bill at a Galveston
establishment and he refused to pay. The information charged theft of service
(Penal Code § 31.04(a)(1)) by one means only, false token. The court's charge
let the jury convict if he secured the service "by deception, threat, or false
token". Key objected in writing, in time, that the charge did not limit the law
to false token; the objection was overruled. He was convicted and fined $25.

## What the court held

Reversed and remanded. The charge authorized conviction on conduct not alleged,
and the error had been preserved:

> "The court erred to the prejudice of appellant in authorizing a conviction on conduct not alleged in the information."

The court expressly did not decide whether the error was fundamental.

Results checked:

1. The timely written objection preserved the complaint.
2. The judgment is reversed.

## Formalization notes

- The trial date is not given; 1 June 1976 stands in (any day from 1 September
  1975, when dictated objections began to count, to the decision gives the same
  result for a written objection). The decision date is from the opinion.
- `convictsOnUnallegedTheory := true` is read off the two instruments quoted in
  the opinion: the information names false token, the application paragraph
  also names deception and threat.
- `specifiesGround := true`: the objection said the charge "fail[ed] to limit
  the law to a violation accomplished by false token".
- The block reaches reversal through its pre-*Almanza* fundamental-error branch
  (`fundamental`), which the court found it did not need to decide. Its other
  route, preserved error with some harm (`s3619`), takes the degree of harm as
  an argument, so it is not claimed: that would only repeat the court's finding.
- Not modelled: theft of service itself (§ 31.04(a)) and its 1975 value bands.

Not legal advice.
