# Beasley v. State

- Court: Court of Criminal Appeals of Texas (Panel No. 1)
- Docket: 61770, 61771 (Bobby Lee Beasley; Donald Ray Beasley)
- Decided: 15 September 1982 (674 S.W.2d 762); rehearing denied 18 July 1984
- CourtListener cluster: 2451560
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

On 25 October 1978 Mesquite officers answered a call about "suspicious people"
and found the appellants beside a legally parked pickup. They said they were
electricians on the way to work, the clutch had failed and help was coming; both
produced driver's licenses. A computer check reported them as "known offenders".
When they had to ask for cigarettes from the truck, an officer opened the door,
saw a gun case, opened it, found a pistol and arrested both for unlawfully
carrying a weapon. They were taken to jail. On 28 October an investigator visited
them in the Dallas County Jail, warned them of their rights, and both confessed to
an aggravated robbery. The trial court found the confessions voluntary and
admitted them. Punishment: life under Penal Code § 12.42(d).

## What the court decided

Reversed and remanded (both). The detention had no justification, so opening the
truck door was unreasonable and the arrests were not shown to be lawful. The
confessions were voluntary, but the State did not carry its burden of showing they
were not the product of the illegal arrests and detentions (Brown v. Illinois:
temporal proximity, intervening circumstances, flagrancy).

> "we do hold the State has failed to address and, therefore meet, the burden of
> proof which is justly placed upon it by appellants' motions to suppress."

Results checked:

1. The warrantless detention violated the law.
2. The confessions are excluded.
3. Rejected: the trial court's admission of the confessions.

## Formalization notes

- Dates: detention 25 October 1978; confessions 28 October 1978 (the day the
  evidence was obtained).
- The detention is `act := .stop`. The court did not decide whether the officers'
  arrival was already a seizure; it found a detention by the time of the request
  for cigarettes. `specificFacts := false`: the State never asserted a
  particularized basis.
- The confessions are formalized as evidence got by that detention (the
  primary illegality). The block has no chain from one item to the next; the gun
  and the arrest that followed it are not modelled as separate steps.
- `interveningEvent := false`: the court says the record is "essentially silent"
  and expressly does not hold that there were none. The block has no burden of
  proof; "none shown" is formalized as none.
- `flagrantMisconduct := true` (the court's "patently investigatory mission").
  It does not change the answer while no intervening event is shown.
- The block ignores temporal proximity (about two and a half to three days here).
- Art. 38.23 is the block's vehicle; the opinion reasons mainly from the Fourth
  Amendment, art. I, § 9, *Brown* and *Dunaway*.
- The life sentence under § 12.42(d) was not at issue and is not checked.

Not legal advice.
