# Mulder v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 68789, 68790
- Decided: 9 April 1986 (707 S.W.2d 908)
- CourtListener cluster: 2458284
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14 part)

## Facts (from the opinion)

Glen and Claude Mulder were convicted of attempted capital murder of Paul
Hamilton in a break-in on 10 August 1979. Roger Green testified against both.
He said he furnished two shotguns for the armed robbery, let them use his
pickup, followed them, and was to be paid out of the proceeds. The jury was
told he was an accomplice as a matter of law.

Other evidence: both Hamiltons identified Glen as the armed intruder. For
Claude, a produce stand operator identified him as asking directions to the
Hamiltons' house the afternoon before, and blood at the back of the house was
consistent with his (1.1% of the Caucasian population). He also had a tetanus
shot the next day and was treated for a cut forearm.

## What the court held

Affirmed. The evidence corroborated Green as to both appellants. The order for
Claude's blood sample rested on an affidavit without probable cause, but its
admission was harmless.

> "This evidence tends to connect Claude, as a party, to the offense and corroborates Green's testimony concerning what Claude told him happened to his arm."

Results checked:

1. Green is an accomplice as a matter of law; the jury is so instructed.
2. His testimony needs corroboration.
3. The corroboration suffices for Glen.
4. The corroboration suffices for Claude (Claude's contrary claim rejected).

## Formalization notes

- Governing date: the offense, 10 August 1979. Art. 38.14 has read the same
  since.
- Green: `affirmativeAct` (furnished the shotguns and truck) and
  `sharedIntent` (to share the proceeds) are from his own testimony. Whether he
  was charged is not stated, so `chargedSameOrLesser` is left false.
- Glen: `eyewitness`. Claude: `presentNearScene` (the directions, the day
  before) and `physicalTrace` (the blood match). The blood result counts for
  sufficiency although wrongly admitted, as the court counted it. The tetanus
  shot and cut arm have no matching `Item` and are left out.
- Not modelled: that the corroboration must reach the robbery element of
  attempted capital murder (the court found it did); the search warrant under
  art. 18.01; the unsigned prior judgments; the other trial complaints. The
  § 12.42(d) life sentence is recited and not decided.

Not legal advice.
