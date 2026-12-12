# Irvin v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: No. 53239
- Decided: 25 January 1978 (563 S.W.2d 920); State's rehearing motions denied
  April 1978
- CourtListener cluster: 2462390
- Blocks: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 14.01),
  `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23)

## Facts (from the opinion)

On 17 March 1974 a car dealer's office was burgled. The same night appellant
was at a nearby Holiday Inn, where an assistant innkeeper took a pistol from
his pocket before he entered the club. Later a motel security guard, not a
peace officer, arrested him. Officer Connally arrived, was told by the guard
that appellant had been causing a disturbance and waving a pistol, searched
him, and found a blank pistol, keys and pens taken in the burglary. The guard
did not testify. Nothing showed the lounge was licensed to sell alcohol.

## What the court held

Reversed and remanded. No felony was shown, and nothing showed that a breach of
the peace happened in the guard's presence or view, so art. 14.01(a) did not
authorize the arrest (nor did arts. 14.01(b), 14.02, 14.03 or 14.04):

> "The arrest being illegal, it follows that it was error to admit the fruits
> incident to such arrest into evidence."

Results checked:

1. The guard's arrest was not authorized by art. 14.01.
2. A private person may arrest for a misdemeanor only if it is a breach of the
   peace.
3. The fruits of the arrest were excluded by art. 38.23; the trial court's
   admission of them was rejected.

## Formalization notes

- `offense := .classA`: under the 1974 § 46.02 the carrying was a felony only
  on licensed premises, which was not shown. `TxLaw.Rules.PE.UnlawfulCarryingWeapons`
  models the 2021 text and was not used.
- `perceived := .nothingItself` for the guard: he did not testify, and the only
  evidence of what he acted on is Connally's hearsay, which does not say the
  guard saw it. This is the point on which the first claim turns, and it is a
  reading of the record the court itself made.
- `violence := true` credits the reported pistol-waving; it does not help
  without presence or view. The second claim instead supposes the guard saw the
  carrying, with no violence, so that only the grade and the arrester decide.
- `search.incidentToLawfulArrest` is not entered by hand: it is what
  `authorized1401` gives for the arrest.
- Art. 14.04 (felon about to escape) is not modelled by the arrest block; the
  court rejected it because no felony was shown. The harm analysis and the
  rehearing arguments about the other pistol are not modelled.
- Not legal advice.

## Analysis

All claims hold. The two art. 14.01 claims are reported stale because other
articles in the block's heading (35.16, 44.01, 15.17) were amended after 1974;
art. 14.01 itself has not changed since 1967.
