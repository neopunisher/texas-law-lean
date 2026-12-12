# Fort Worth Transportation Authority v. Rodriguez

- Court: Supreme Court of Texas
- Decided: 27 April 2018 (547 S.W.3d 830)
- CourtListener cluster: 6241703
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 101.106)

## Facts (from the opinion)

Vaughn was driving a Fort Worth public bus on its regular route when the
accident happened. She was employed through McDonald Transit (MTA and MTI),
independent contractors that ran the system for the Fort Worth Transportation
Authority under Transportation Code chapter 452. Rodriguez sued the Authority
and the contractors and sought damages from Vaughn, arguing that a private
contractor's employee has no election-of-remedies protection.

## What the court decided

Transportation Code § 452.056(d) makes such a contractor liable only as the
authority would be, so its employee acting in scope has the protection of
§ 101.106 as if she were a government employee.

> "we hold that she is entitled to the protection of the TTCA's
> election-of-remedies provision"

Results checked:

1. Vaughn is out of the suit.
2. Had she been employed by the Authority itself, she would be (stated by the
   court as the starting point).

## Formalization notes

- Governing date: the filing of suit. Not stated in the opinion text used; 2010
  is a stand-in. Any date from 1 September 2003 gives the same result.
- `isEmployee := false`: the field is "a paid employee of the unit, not an
  independent contractor", and Vaughn was the contractor's. Setting it `true`
  because § 452.056(d) treats her as the government's would put the holding
  into the facts.
- `sued := .bothAtOnce`, `unitMovedToDismiss := true`: the Authority and
  contractors asserted the election bar. The opinion text does not say which
  subsection's motion was filed.
- `withinScope := true`: driving her regular route, which the court calls clear
  on the record.
- Not modelled: the single damages cap (§ 101.023) and the interpleader fees.

## Analysis

Claim 1 fails: a gap in the block. CPRC § 101.001(2) excludes "an independent
contractor, an agent or employee of an independent contractor", and the block
follows it. The result comes from a special statute, Transportation Code
§ 452.056(d) (a contractor performing a function of the authority "is liable for
damages only to the extent that the authority or entity would be liable if the
authority or entity itself were performing the function"), which § 101.106 in
the block does not take into account. Three justices dissented.

## Update (2026-12-11)

Claim 1 is now `#disputed`. The block keeps § 101.001(2)'s words. Transportation
Code § 452.056(d) says the contractor "is liable for damages only to the extent
that the authority or entity would be liable" and says nothing of the
contractor's employees. The block's "Not modelled" note now names the statute and
this case.
