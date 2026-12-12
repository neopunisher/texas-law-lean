# Ex parte Brown

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 69450
- Decided: 14 September 1988 (757 S.W.2d 367)
- CourtListener cluster: 1496905
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

In January 1979 Brown was convicted of incest and, with two prior burglary
convictions found true, sentenced to life under former § 12.42(d). The
conviction was affirmed. On an art. 11.07 application he said the State had
offered no evidence that the offenses were in the required sequence. The State
had put in two pen packets with the judgments and sentences of both priors.

## What the court held

Relief denied. Sufficiency of the evidence is not reviewed on habeas corpus
while the record is not totally devoid of evidence for the allegations, and the
pen packets were some evidence.

> "To the extent that Ex parte Klasing, 738 S.W.2d 648 (Tex.Cr.App.1987), allows such claims to be advanced in habeas proceedings, it is overruled."

Results checked:

1. The ground is not cognizable.
2. The contrary approach of *Ex parte Klasing* (the merits reached) is rejected.

## Formalization notes

- Governing date: the filing of the application, not stated; 1 January 1986
  stands in. No rule used here turns on the day.
- `ground := .sufficiency`, which the block describes as legally insufficient
  evidence where some evidence existed: the complaint is about sequence proof
  and the pen packets were in evidence. The court's rule that such a ground is
  not heard is what the block computes.
- `inCustody := true`: a life sentence.
- Not modelled: whether the pen packets actually show the sequence (the
  concurrence's point).

Not legal advice.
