# Ex parte Lozoya

- Court: Court of Criminal Appeals of Texas
- Docket: WR-92,475-01 (cause no. F46837-A, 18th District Court, Johnson County)
- Decided: 29 March 2023 (666 S.W.3d 618)
- CourtListener cluster: 9388792
- Block: `TxLaw.Rules.CR.CommunitySupervisionPeriods`

The text in this cluster is Judge Yeary's **dissent** only. The Court's result
is taken from what the dissent reports and from the Court's own summary of
*Lozoya* in *Ex parte Grinstead* (cluster 9426748).

## Facts (from the dissent)

On 7 October 2013 Lozoya pleaded guilty to two counts of obtaining a
controlled substance by fraud, third degree felonies under Chapter 481 of the
Health and Safety Code. Count 1: four years' imprisonment. Count 2: ten years'
community supervision. The State's operative motion to revoke was filed on
8 May 2019; he pleaded true in November 2019 and got five years in prison. An
earlier motion, filed 13 August 2018, was withdrawn on 26 October 2018.

## What the court decided

Relief granted: the maximum supervision period for Count 2 was five years, the
motion to revoke came after it had run, and the trial court lacked
jurisdiction to revoke. As the dissent puts it:

> "The Court grants post-conviction habeas corpus relief in this case"

Results checked:

1. The maximum period of community supervision for Count 2 was five years.
2. The ten years imposed exceeded the maximum.

## Formalization notes

- Governing date: the plea, 7 October 2013. The statute then was former
  art. 42.12 § 3(b)(2)(B); the block models its recodification, art. 42A.053(d)
  (in force 1 January 2017). *Grinstead* cites the two as the same rule.
- `grade := .third` and `ch481 := true` are the offense as described in the
  opinion; no block grades HS § 481.129.
- No block computes the jurisdiction to revoke (arts. 42A.751, 42A.758), so
  the timing of the two motions is not tested.
- The claims are reported *stale* only because art. 42A.053 replaced former
  art. 42.12 in 2017, after the plea.
