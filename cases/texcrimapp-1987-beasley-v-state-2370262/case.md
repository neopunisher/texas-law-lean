# Beasley v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 68964
- Decided: 11 March 1987 (728 S.W.2d 353)
- CourtListener cluster: 2370262
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression`,
  `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 14.01)

## Facts (from the opinion)

A police officer was shot dead answering a burglar alarm. A commander thought
the eyewitness description and the glasses found nearby might be those of his
son-in-law, Beasley. He went with other officers to Beasley's apartment.
Beasley answered the door with fresh cuts; asked about them, he said he did not
know, and was told he would have to come to the police department. There was no
warrant. No testimony showed circumstances, other than the crime itself, that
he was likely to flee. He was given Miranda warnings, was not taken before a
magistrate, and signed a confession about seven hours after the arrest.

## What the court held

The warrantless arrest was unlawful and nothing attenuated the taint, though
the arrest was not especially flagrant. The confession should have been
suppressed; the judgment (capital murder, death) was reversed.

> "Given the lack of attenuating factors, the court erred in overruling the motion to suppress insofar as it related to the confession"

Results checked:

1. The arrest was not one art. 14.01 allows (nothing was seen by the officers).
2. The arrest was in violation of law.
3. The confession obtained by it is excluded under art. 38.23.
4. Rejected: the trial court's admission of the confession.

## Formalization notes

- The arrest date is not in the opinion; 1 January 1981 stands in. Any date
  before 1 September 1987 gives the same result (and there was no warrant for
  art. 38.23(b) to act on).
- The confession is modelled as evidence got by the arrest (`act := .arrest`),
  because the illegality is the arrest, not the questioning.
- `suspiciousPlaceOrEscaping := false`: the opinion says no testimony showed a
  likelihood of flight. The State argued escape, so this field carries part of
  the court's reading of the record; the block has no rule of its own for when
  a suspect is "about to escape" (art. 14.04). What the block does compute is
  that, with no lawful ground and no intervening event, the confession is out.
- `interveningEvent := false`: no magistrate, warrant or new offense came
  between. The police's strong evidence, which the State called attenuating, is
  not an event of that kind. `flagrantMisconduct := false` as the court found.
- The block has no field for Miranda warnings or time elapsed in the
  attenuation analysis; the court held they did not purge the taint.
- The art. 14.01 and `violation` claims are reported *stale* because they take no
  day and other articles cited by those blocks have since been amended.
- Not legal advice.
