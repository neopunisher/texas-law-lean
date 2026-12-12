# Lofton v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 0085-00
- Decided: 2 May 2001 (45 S.W.3d 649)
- CourtListener cluster: 1580581
- Block: `TxLaw.Rules.PE.AssaultGrading`

## Facts (from the opinion)

On 23 June 1997 two uniformed Temple officers answered a domestic disturbance
call. When Officer Munoz tried to arrest Lofton, Lofton struck him twice in
the face; Munoz testified to pain and a cut. Lofton denied touching either
officer. He was convicted of assault on a public servant (10 years, with a
fine).

## What the court held

The court of appeals reversed for refusing an instruction on resisting arrest.
The CCA reversed that and affirmed the conviction: even if Lofton meant only to
stop the arrest, he at least recklessly injured the officer.

> "the force used by appellant against Munoz, at the very least, recklessly caused Munoz to suffer a bodily injury."

Results checked: assault on a public servant, third degree, on recklessness
alone.

## Formalization notes

- Governing date: the offense, 23 June 1997.
- `injuryMens := reckless`, the least the court found; the officers testified
  that the blows were intentional.
- Knowledge: the uniforms (§ 22.01(d)) and the arrest in progress
  (`actorKnewRole`).
- The arrest is taken as lawful (`dutyLawful`, the default); nothing in the
  opinion disputes it.
- Not checked: whether resisting arrest (§ 38.03, no block) was a lesser
  included offense the jury could have been charged on. That turns on whether
  any evidence showed he was guilty only of that, a judgment about the record.

Not legal advice.
