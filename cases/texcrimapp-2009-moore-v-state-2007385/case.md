# Moore v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 1 July 2009
- CourtListener cluster: 2007385
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Moore agreed to plead guilty to manufacturing methamphetamine for a recommended
28 years and dismissal of two other charges. At the plea (4 January 2006) the
trial court approved the bargain with an added condition: if he did not appear
for sentencing, the plea would become an open plea. He did not appear. On 27
February 2006 the court treated the plea as open and imposed 40 years. He did
not object at either hearing and did not move to withdraw the plea.

## What the court held

The court of appeals reversed because of the added condition. The CCA reversed
it: when the trial court rejected the agreement at sentencing it had to permit
withdrawal of the plea, but the complaint was forfeited because nothing was
raised in the trial court; it is not a systemic matter.

> "when the trial court rejected the plea agreement during the sentencing
> hearing, it was required to permit appellant to withdraw his plea of guilty."

Results checked:

1. Moore had a right to withdraw the plea when the court rejected the bargain.
2. The complaint is lost by not raising it in the trial court.
3. Rejected (court of appeals): the judgment can be reversed on the complaint
   although nothing was raised.

## Formalization notes

- Governing date: the plea, 4 January 2006.
- `courtRejects := true` is the court's reading of the conversion to an open
  plea at sentencing; the opinion leaves open whether the added condition was a
  side agreement or an altered bargain, and says rejection happened either way.
- Forfeiture: the block has no right for "the court intruded on the plea
  bargain" or for the (a)(2) withdrawal, so `.otherStatutory` ("rights secured
  him by law") is used. That constructor answers "lost by silence" for every
  statutory right; compare Davison v. State (cluster 2948153), where an art.
  26.13 complaint was not lost by silence.
