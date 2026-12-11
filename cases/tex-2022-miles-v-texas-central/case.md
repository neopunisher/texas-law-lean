# Miles v. Texas Central Railroad & Infrastructure, Inc.

- Court: Supreme Court of Texas
- Docket: 20-0393
- Date: 24 June 2022
- CourtListener cluster: 6618792
- Citation: 647 S.W.3d 613 (Tex. 2022)

## Facts (from the opinion)

Texas Central Railroad was formed in December 2012. On 26 December 2012 it
sent the comptroller a letter naming Transportation Code provisions that give
railroad companies eminent-domain authority. The letter did not identify the
company as an interurban electric railway company or cite Chapter 131. On
21 January 2015 it amended its charter to state the purpose of operating an
interurban electric railway. Integrated Texas Logistics was formed in 2017.
Landowner James Miles argued that any Chapter 131 authority had expired on
1 September 2013 under Government Code § 2206.101(c), because the 2012 letter
did not identify it.

## Holding

The Texas Central entities have eminent-domain authority as interurban
electric railway companies under Chapter 131. On § 2206.101 the court agreed
with the court of appeals: the company did not acquire Chapter 131 authority
until its charter was amended in 2015, so it "could not have been expected to
file a letter ... purporting to have eminent domain powers that it had not
yet acquired". "Accordingly, Texas Central Railroad's eminent-domain authority
under that chapter did not expire in 2013." Texas Logistics, formed in 2017,
"is not subject to Section 2206.101". The court of appeals was affirmed.

## Formalization notes

- Block: `SD.EminentDomainLetterTemplate`. Its Government Code § 2206.101
  rules (`gvA`, `gvB`, `gvC`) are used. The block's district-specific
  revival provision (§ 7937.051) is not relevant.
- Governing date: 21 January 2015, when Chapter 131 authority was acquired.
  That is the fact § 2206.101(a) keys on.
- `powerAcquiredOn` is the Chapter 131 authority's acquisition date. The
  entity is modelled only as to that authority, as the court treated it.
  Whatever railroad-company authority it had earlier is not modelled (the
  court did not reach it).
- Creation dates: Texas Central Railroad in "December 2012" (the 1st is
  used); Texas Logistics in 2017 (1 January used). Neither choice affects the
  results: § 2206.101(a) excludes an entity that was created *or* acquired the
  power on or after 31 December 2012.
- Day checked for expiry: 2 September 2013, the day after the
  § 2206.101(c) expiry date.
- The letter's content (`identifiesEachProvision := false` as to Chapter 131)
  does not matter, because § 2206.101 does not reach the authority.

## Analysis

All three claims hold. They are marked stale because § 2206.101 was amended
by S.B. 241 (2019), and § 7937.051 was added by H.B. 4175 (2015), after the
governing date. The S.B. 241 change does not appear to affect (a)'s
December 31, 2012 test (the court in 2022 applied the same words), so a dated
rule should agree.
