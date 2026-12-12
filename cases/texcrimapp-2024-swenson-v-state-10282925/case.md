# Swenson v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0589-22
- Decided: 20 November 2024
- CourtListener cluster: 10282925 (cluster 10282926 is Slaughter, J.'s dissent)
- Block: `TxLaw.Rules.PE.CulpabilityAndParties` (§ 15.01)

## Facts (from the opinion)

On 11 April 2020 Swenson posted that he meant to kill police that night, drove
toward Texarkana streaming video, spotted Officer Price's patrol car, turned
back to it saying he had found his prey, and searched for it when it drove off.
He had three loaded firearms within reach, each with a round in the chamber. He
did not point or take up any of them. He was convicted of attempted capital
murder of a peace officer.

## What the court decided

He crossed from mere preparation to attempt. The Sixth Court of Appeals'
acquittal was reversed.

> "We conclude that he did cross that line because, with the expressed intent to kill, he hunted a particular individual."

## Formalization notes

- Governing date: the offense, 11 April 2020.
- The offense intended is murder (first degree), aggravated to capital because
  the target was known to be a peace officer (§ 15.01(b)).
- Specific intent is entered from the posts and video; the court found the
  evidence of it sufficient and it was not the disputed question.
- `step := .huntedTargetWithLoadedGun` was written into the block from this
  opinion, so the test on the act is a regression check. The grade (first
  degree for attempted capital murder) is computed independently of the pattern.
- The 25-year minimum of § 15.01(e) (1 September 2025) does not apply.
