# Ysasaga v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 28 May 1969 (444 S.W.2d 305)
- CourtListener cluster: 1729106
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14)

## Facts (from the opinion)

Burglary of a Parmer County warehouse on 11 January 1967; cases of the
herbicide Treflan were taken. Ruben Brock, a farmer, testified that after the
burglary he bought Treflan delivered by Anders and a man called "Harvey". Brock
denied knowing of the burglary, admitted he "figured" the Treflan was stolen,
and afterwards helped the sellers dispose of it at a profit. The State also
relied on a sale to two other farmers from a pickup registered to Ysasaga and
on his later flight to Idaho.

## What the court held

Reversed and remanded. Brock was an accomplice witness as a matter of law and
the jury should have been so instructed, not left to decide it. The evidence
was insufficient (also on the rule for circumstantial cases when an available
witness is not called).

> "renders him an accomplice witness as a matter of law and the jury should have been so instructed"

Morrison, J., concurred but would hold Brock no accomplice.

Results checked: Brock's status, and the jury instruction.

## Formalization notes

- Brock: nothing before or during the burglary, so `affirmativeAct := false`;
  `onlyPresentKnewOrHelpedAfter` (he dealt in the goods afterwards). He is not
  said to have been charged.
- The sufficiency holding rests partly on the circumstantial-evidence rule, so
  no claim is made about corroboration.

## Analysis: both claims fail (a real finding)

The block gives `notAccomplice` and no instruction. It applies the modern
definition (party to the offense with intent; help only afterwards does not
make an accomplice) at all dates. Art. 38.14 says only "the testimony of an
accomplice" and does not define the word, so the text does not decide this;
case law does, and it changed. Under the 1925 Penal Code an "accomplice
witness" included anyone connected with the crime as principal, accomplice or
accessory, by act or omission before, at the time of, or after it (stated in
*Paulus v. State*, 633 S.W.2d 827, and followed here for a buyer of the stolen
goods). The 1974 Penal Code ended accessory liability. Suspected block gap:
`accompliceStatus` needs a version for offenses before 1 January 1974 in which
a knowing after-the-fact participant is an accomplice witness. The date of the
change in the definition is from background knowledge, not from this opinion.

## Stale marks

The checker marks 2 of 2 claims stale because the block also reads
arts. 38.22 and 38.23, amended after the governing date, and these claims use no
dated rule (art. 38.14 has none). Those amendments do not touch art. 38.14,
which the block says is unchanged since 1965, so the marks are not findings. The 2 failing claims above are therefore listed by the
checker as "stale, fails"; the disagreement does not depend on any later
amendment.

Not legal advice.

## Block change since the analysis above (December 2026)

The block now dates the definition of accomplice by the day of the offense.
`unlawfulPartAfter := true` records that Brock helped dispose of goods he figured
were stolen. The claims use `accompliceStatusOn` and `accompliceChargeOn`, and
both hold.
