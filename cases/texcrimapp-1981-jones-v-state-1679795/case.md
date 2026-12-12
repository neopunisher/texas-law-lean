# Jones v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 28 January 1981 (611 S.W.2d 87)
- CourtListener cluster: 1679795
- Block: `TxLaw.Rules.CR.PleasAndWaivers` (art. 1.14(b), defects in the indictment)

## Facts (from the opinion)

Jones was convicted of credit card abuse (Penal Code § 32.31(b)(1)(A)) and
sentenced to ten years, enhanced by a prior felony conviction. In a pro se
brief on appeal he said the indictment was void because it failed to allege
(1) use of the card without the consent of the cardholder and (2) to whom he
presented the card. The indictment named Nathaniel Bobino as owner. The card
had been issued to her husband, William Bobino, the person named on its face
and so the statutory "cardholder"; he had died and she went on using the card.
Jones had not objected to (2) by motion to quash before trial.

## What the court held

The judgment was reversed and the indictment ordered dismissed. The
indictment did not name the cardholder, so it failed to allege a necessary
element. The complaint about the person to whom the card was presented went to
certainty and notice and was lost:

> "such an objection to the indictment comes too late when it is made after trial."

Results checked:

1. The complaint that the indictment does not say to whom the card was
   presented, first made on appeal, is forfeited.
2. The complaint that it omits an element (the cardholder) may be raised for
   the first time on appeal.
3. Rejected: that the cardholder defect is forfeited too, leaving the
   conviction in place.

## Formalization notes

- Governing day: the day the indictment was presented (art. 1.14(b) is dated by
  it). The opinion does not give it; 1 January 1979 stands in. The appeal was
  decided in January 1981, so any possible day is before the 1 December 1985
  amendment and gives the same answer.
- `trialDay` is also a stand-in (1 June 1979). It matters only through
  `objected := none`: no objection was made before trial.
- `defect`: the missing cardholder is `.missingElement`; the failure to say to
  whom the card was presented is `.form`, following the opinion's description
  of it as going to "certainty" and "notice". Both classifications are inputs.
  The block does not decide whether an allegation is an element, so these
  claims test only what follows for forfeiture.
- Not modelled: whether the indictment alleged the elements of § 32.31(b); who
  is the "cardholder" (§ 32.31(a)(1)); the variance on ownership.
  `TxLaw.Rules.PE.IdentityAndCardFraud` was looked at and dropped: it models
  the § 32.31(d) grade, the (c) notice presumption and (b)(9), none of which
  the court applied.
- Not legal advice.
