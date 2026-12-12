# Villanueva v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0718-06, PD-0719-06 (227 S.W.3d 744)
- Decided: 27 June 2007
- CourtListener cluster: 1753581
- Block: `TxLaw.Rules.PE.AssaultGrading`

The same opinion appears again as cluster 2938907; it is formalized only here.

## Facts (from the opinion)

On 29 July 2003 Villanueva's two-month-old son was found limp and bruised after
being alone with him; the child showed signs of shaking and died on 5 August.
Villanueva was charged in two counts with intentionally or knowingly causing
serious bodily injury, by act (shaking and striking) and by omission (not
seeking care, having a legal duty). Convicted on both; 50 years each.

## What the court decided

The second conviction and punishment for the same injury violated double
jeopardy: act and omission are one offense under § 22.04. Among its reasons,
the punishment is essentially the same either way.

> "Serious bodily injury to a child, whether by act or omission, is a first
> degree felony if committed intentionally or knowingly, and a second degree
> felony if committed recklessly."

Results checked:

1. Intentional injury by act: first degree.
2. Intentional injury by omission with a legal duty: first degree.
3. Reckless, either way: second degree.
4. Criminal negligence: by omission no offense, by act a state jail felony
   (the same footnote).

## Formalization notes

- Governing date: 29 July 2003.
- `injury`: substantial risk of death and death (the child died of it).
- `legalDuty := true`: the father of the child; not contested.
- The double jeopardy holding itself (one punishment) is not modelled: the
  block answers one theory at a time and counts no convictions.
