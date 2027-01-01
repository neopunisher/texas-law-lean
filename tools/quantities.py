#!/usr/bin/env python3
"""Level 2: the typed quantities and the defined terms of every section, found by parser.

Reads   data/derived/text/<CODE>.jsonl     the section text tools/inventory.py wrote
Writes  results/quantities/quantities.csv            one row per amount or date
        results/quantities/summary.json              counts per code and per kind
        results/quantities/comparator-conflicts.csv  one figure, different comparators, in one section
        results/quantities/impossible-ranges.csv     "X and Y" ranges that no value satisfies
        results/quantities/ladder-faults.csv         ladders of bands that leave a gap or overlap
        results/quantities/definitions.csv           every "In this chapter, X means ..." entry
        results/quantities/definition-clashes.csv    terms defined differently within one scope
        TxLaw/Quantities/<CODE>.lean, TxLaw/Quantities/Check.lean, TxLaw/Quantities.lean

    python3 -I tools/quantities.py <project root>
    python3 -I tools/quantities.py <project root> --sample 120 60 --seed 1   # rows to read against the text

Nothing here reads the law for meaning. A quantity is a number the text prints next to a unit (or
a number next to a comparator), and every row keeps the exact words and their offset in the
section text, so a row can be checked against the statute. The three reports are candidates: the
parser says where to look, a person reads the section before calling anything a fault.
"""
import bisect
import collections
import csv
import datetime
import difflib
import importlib.util
import json
import pathlib
import random
import re
import sys
from fractions import Fraction

HERE = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("generate", HERE / "generate.py")
generate = importlib.util.module_from_spec(spec)
spec.loader.exec_module(generate)

# ---------------------------------------------------------------- numbers

ONES = {w: i for i, w in enumerate(
    "zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen "
    "sixteen seventeen eighteen nineteen".split())}
TENS = {w: 10 * (i + 2) for i, w in enumerate("twenty thirty forty fifty sixty seventy eighty ninety".split())}
SCALES = {"hundred": 100, "thousand": 1000, "million": 10 ** 6, "billion": 10 ** 9, "trillion": 10 ** 12}
DENOMS = {"half": 2, "halves": 2, "third": 3, "fourth": 4, "quarter": 4, "fifth": 5, "sixth": 6, "seventh": 7,
          "eighth": 8, "ninth": 9, "tenth": 10, "twelfth": 12, "sixteenth": 16, "twentieth": 20,
          "hundredth": 100, "thousandth": 1000}
ORD_ONES = {"first": 1, "second": 2, "third": 3, "fourth": 4, "fifth": 5, "sixth": 6, "seventh": 7, "eighth": 8,
            "ninth": 9, "tenth": 10, "eleventh": 11, "twelfth": 12, "thirteenth": 13, "fourteenth": 14,
            "fifteenth": 15, "sixteenth": 16, "seventeenth": 17, "eighteenth": 18, "nineteenth": 19}
ORD_TENS = {"twentieth": 20, "thirtieth": 30, "fortieth": 40, "fiftieth": 50, "sixtieth": 60, "seventieth": 70,
            "eightieth": 80, "ninetieth": 90}

_ones = "|".join(sorted((w for w in ONES if w != "zero"), key=len, reverse=True))
_digit = "one|two|three|four|five|six|seven|eight|nine"
_tens = "|".join(TENS)
W99 = rf"(?:(?:{_tens})(?:-(?:{_digit}))?|(?:{_ones}))"
W999 = rf"(?:{W99} hundred(?: (?:and )?{W99})?|{W99})"
WORDNUM = rf"(?:{W999}(?: (?:thousand|million|billion)(?: {W999})?)?)"
_den = "half|halves|thirds?|fourths?|quarters?|fifths?|sixths?|sevenths?|eighths?|ninths?|tenths?|twelfths?|" \
       "sixteenths?|twentieths?|hundredths?|thousandths?"
FRACW = rf"(?:(?P<fw_whole>{W99}) and )?(?P<fw_num>{_ones})[- ](?P<fw_den>{_den})"
DIG = (r"(?:(?P<d_main>(?:\d{1,3}(?:,\d{3})+|\d+)(?:\.\d+)?|\.\d+)(?:(?:-| and | )(?P<d_frac>\d+/\d+))?"
       r"|(?P<d_fraconly>\d+/\d+))(?: (?P<d_scale>hundred|thousand|million|billion|trillion))?")
WORD = rf"(?P<w>{WORDNUM})(?: \((?P<w_dup>\$?[\d,]+(?:\.\d+)?)\))?"
TAIL = re.compile(rf"(?:,? (?:and )?{WORDNUM})+ \((\$?[\d,]+(?:\.\d+)?)\)", re.I)
TAIL_UNIT = re.compile(rf"(?P<rest>(?:,? (?:and )?{WORDNUM})+)(?= (?:[A-Za-z]+ ){{1,3}}\((?P<fig>\$?[\d,]+(?:\.\d+)?)\))", re.I)
NUM = re.compile(rf"(?<![\w.,/$-])(?P<dollar>\$ ?)?(?:(?P<fw>{FRACW})|{DIG}|{WORD})(?![\w]|\.\d|,\d|/\d)", re.I)

_ord_ones = "|".join(sorted(ORD_ONES, key=len, reverse=True))
ORDINAL = re.compile(
    rf"(?<![\w.,/$-])(?:(?P<od>\d{{1,4}})(?:st|nd|rd|th)|(?P<ow>(?:(?:{_tens})-(?:{_ord_ones})|{'|'.join(ORD_TENS)}|{_ord_ones})))"
    r"(?P<adj>(?: (?:business|calendar|working|consecutive|class|school|legislative|full))?)"
    r" (?P<unit>day|month|year|week|anniversary|birthday)\b", re.I)

ORD_ELIDED = re.compile(
    r"(?<![\w.,/$-])(\d{1,3})(?:st|nd|rd|th)(?= (?:or|nor|and|but) (?:(?:not |no )?(?:later|earlier|sooner) than |before |"
    r"after |on or before |on or after )?the \d{1,3}(?:st|nd|rd|th)(?: \w+)? day\b)")
MONTHS = {m: i + 1 for i, m in enumerate(
    "January February March April May June July August September October November December".split())}
ABBR = {"Jan": 1, "Feb": 2, "Mar": 3, "Apr": 4, "Aug": 8, "Sept": 9, "Sep": 9, "Oct": 10, "Nov": 11, "Dec": 12}
DATE = re.compile(rf"\b(?:(?P<m>{'|'.join(MONTHS)})|(?P<a>{'|'.join(ABBR)})\.) (?P<d>\d{{1,2}}), (?P<y>\d{{4}})\b")


def word_value(s):
    total = cur = 0
    for t in re.split(r"[ -]", s.lower()):
        if t in ONES:
            cur += ONES[t]
        elif t in TENS:
            cur += TENS[t]
        elif t == "hundred":
            cur = (cur or 1) * 100
        elif t in SCALES:
            total += (cur or 1) * SCALES[t]
            cur = 0
    return total + cur


def digits_value(s):
    s = s.replace(",", "")
    if s.startswith("."):
        s = "0" + s
    return Fraction(s)


def num_value(m):
    """The value of a NUM match, and a note when a word and its figure in brackets disagree."""
    if m.group("fw"):
        den = m.group("fw_den").lower()
        den = DENOMS.get(den) or DENOMS[den[:-1]]
        v = Fraction(ONES[m.group("fw_num").lower()], den)
        if m.group("fw_whole"):
            v += word_value(m.group("fw_whole"))
        return v, ""
    if m.group("w"):
        v = Fraction(word_value(m.group("w")))
        dup = m.group("w_dup")
        if dup and digits_value(dup.lstrip("$")) != v:
            return v, f"word and figure differ: {dup}"
        return v, ""
    if m.group("d_fraconly"):
        a, b = m.group("d_fraconly").split("/")
        v = Fraction(int(a), int(b)) if int(b) else Fraction(0)
    else:
        v = digits_value(m.group("d_main"))
        if m.group("d_frac"):
            a, b = m.group("d_frac").split("/")
            if int(b):
                v += Fraction(int(a), int(b))
    if m.group("d_scale"):
        v *= SCALES[m.group("d_scale").lower()]
    return v, ""


def calendar_year(m, value):
    """A bare four-figure number that names a year: no period in the statutes is that long."""
    return "," not in m.group(0) and len(m.group("d_main") or "") == 4 and 1700 <= value <= 2200


def show(v):
    """A Fraction as the shortest exact string: 2500, 0.5, 1/3."""
    if v.denominator == 1:
        return str(v.numerator)
    d = v.denominator
    while d % 2 == 0:
        d //= 2
    while d % 5 == 0:
        d //= 5
    if d == 1:
        s = f"{float(v):.10f}".rstrip("0")
        if Fraction(s) == v:
            return s
    return f"{v.numerator}/{v.denominator}"


# ---------------------------------------------------------------- units

POST_IN = r"(?P<pin> or (?:more|fewer|less|greater))?"
_tadj = (r"(?:[- ](?:consecutive|calendar|business|working|school|full|additional|successive|continuous|"
         r"instructional|legislative|class|fiscal|academic|tax|plan|policy|model|crop|license|contract|program|"
         r"state|federal|biennial|regular|complete|entire)){0,2}")
UNITS = [
    # kind, pattern (anchored where the number ends), how to name the unit
    ("age", re.compile(POST_IN + r"[- ](?P<u>years?|months?|weeks?|days?)(?: of age\b|[- ]old\b)", re.I), None),
    ("age", re.compile(r"(?P<pin>) (?P<u>years?) or (?=older\b|younger\b)", re.I), None),
    ("count", re.compile(POST_IN + r" (?P<u>(?:semester )?credit hours?|semester hours?|(?:kilo|mega)watt[- ]hours?)\b", re.I), "raw"),
    ("speed", re.compile(POST_IN + r" (?P<u>miles per hour|feet per second)\b", re.I), "raw"),
    ("days", re.compile(POST_IN + _tadj + r"[- ](?P<u>days?)\b", re.I), "time"),
    ("weeks", re.compile(POST_IN + _tadj + r"[- ](?P<u>weeks?)\b", re.I), "time"),
    ("months", re.compile(POST_IN + _tadj + r"[- ](?P<u>months?)\b", re.I), "time"),
    ("years", re.compile(POST_IN + _tadj + r"[- ](?P<u>years?)\b", re.I), "time"),
    ("hours", re.compile(POST_IN + _tadj + r"[- ](?P<u>hours?)\b", re.I), "time"),
    ("money", re.compile(POST_IN + r" (?P<u>dollars?|cents?)\b", re.I), None),
    ("percent", re.compile(POST_IN + r"(?: of (?:one|1|a))? ?(?P<u>percentage points?|percent\b|per cent\b|per centum\b|%)", re.I), None),
    ("volume", re.compile(POST_IN + r"[- ](?P<u>acre[- ]f(?:ee|oo)t|cubic (?:feet|foot|yards?|meters?|inch(?:es)?)|"
                          r"fluid ounces?|gallons?|barrels?|milliliters?|liters?|quarts?|pints?|bushels?)\b", re.I), "raw"),
    ("area", re.compile(POST_IN + r"[- ](?P<u>square (?:feet|foot|miles?|yards?|meters?|inch(?:es)?|kilometers?|centimeters?)|acres?|hectares?)\b", re.I), "raw"),
    ("distance", re.compile(POST_IN + r"[- ](?:(?:linear|lineal|statute|road|running|front) )?"
                            r"(?P<u>(?:nautical|air) miles?|feet|foot|miles?|yards?|inch(?:es)?|meters?|kilometers?|centimeters?|millimeters?)\b", re.I), "raw"),
    ("weight", re.compile(POST_IN + r"[- ](?:(?:metric|short|long|gross|net|troy) )?"
                          r"(?P<u>milligrams?|micrograms?|kilograms?|grams?|pounds?|ounces?|tons?)\b", re.I), "raw"),
]
PLURAL = {"day": "days", "week": "weeks", "month": "months", "year": "years", "hour": "hours", "foot": "feet",
          "inch": "inches", "mile": "miles", "nautical mile": "nautical miles", "air mile": "air miles", "yard": "yards", "meter": "meters", "kilometer": "kilometers",
          "centimeter": "centimeters", "millimeter": "millimeters", "square centimeter": "square centimeters",
          "gram": "grams", "kilogram": "kilograms", "milligram": "milligrams", "microgram": "micrograms",
          "pound": "pounds", "ounce": "ounces", "ton": "tons", "acre": "acres", "hectare": "hectares",
          "gallon": "gallons", "barrel": "barrels", "liter": "liters", "milliliter": "milliliters",
          "quart": "quarts", "pint": "pints", "bushel": "bushels", "acre-foot": "acre-feet",
          "acre foot": "acre-feet", "acre feet": "acre-feet", "square foot": "square feet",
          "square mile": "square miles", "square yard": "square yards", "square meter": "square meters",
          "square inch": "square inches", "cubic foot": "cubic feet", "cubic yard": "cubic yards",
          "cubic meter": "cubic meters", "fluid ounce": "fluid ounces", "credit hour": "credit hours",
          "semester credit hour": "semester credit hours", "semester hour": "semester hours",
          "percentage point": "percentage points"}
KEPT_ADJ = re.compile(r"\b(business|working|calendar|school|fiscal|class|legislative|instructional)\b", re.I)
RATE = re.compile(r" (?:per|a|an|each|for each|for every) (acre-foot|acre foot|day|month|year|week|hour|violation|mile|acre|ton|gallon|"
                  r"barrel|pound|page|person|copy|vehicle|head|animal|foot|unit|occurrence|offense)\b(?!-)", re.I)


# a physical figure over another: a pressure, a concentration, a flow ("15 pounds per square inch")
_NAMES = r"(?!(?:or|and|nor|in|on|at|for|by|from|to|more|less)\b)[a-z]+"
OF_WHAT = rf"(?: of {_NAMES}(?: {_NAMES}){{0,2}}?)?"  # "gallons of water per minute"
PER = re.compile(OF_WHAT + r" (?:per (?P<per>annum|calendar day|calendar year|square inch|square foot|square mile|cubic foot|cubic yard|cubic meter|"
                 r"running foot|two milliliters|second|minute|hour|day|week|month|year|liter|milliliter|deciliter|"
                 r"million|billion|thousand|gallon)|an? (?P<a>second|minute|hour|day|week|month|year))\b(?!-)", re.I)
# "200 milligrams of codeine per 100 milliliters": the second figure is a quantity of its own
PER_SOME = re.compile(OF_WHAT + r" per (\d+(?:\.\d+)? (?:milliliters|grams|liters))\b", re.I)
PHYSICAL = {"weight", "volume", "distance", "area", "speed"}
OF_ONE = re.compile(r"(?: \(\d+/\d+\))? of (?:one|an?|1)(?=[ -])", re.I)
MEASURED_COUNTS = {"kilobits", "megabits", "gigabits", "parts"}


def as_rate(q, r):
    q.kind = q.klass = "rate"
    q.unit, q.end = f"{q.unit} per {(r.group('per') or r.group('a')).lower()}", r.end()


def match_unit(text, pos):
    """The unit printed where a number ends: (kind, unit, end, 'or more' found before the unit)."""
    for kind, pat, how in UNITS:
        m = pat.match(text, pos)
        if not m:
            continue
        u = m.group("u").lower().replace("- ", " ")
        if kind == "percent":
            u = "percentage points" if u.startswith("percentage") else "percent"
        elif kind == "money":
            u = "cents" if u.startswith("cent") else "dollars"
        elif kind == "age":
            u = PLURAL.get(u, u)
        else:
            u = PLURAL.get(u, u)
            if how == "time":
                adj = KEPT_ADJ.search(text, pos, m.start("u"))
                if adj:
                    u = adj.group(1).lower() + " " + u
        return kind, u, m.end(), (m.group("pin") or "").strip()
    return None


# ---------------------------------------------------------------- comparators

# phrase -> (op, class).  Classes: M magnitude, T order in time, A age, D distance, O over/under,
# W within, E equal, C a date cue (an op only where the word is a comparison), B between
CORES = {
    "equal to or greater than": (">=", "M"), "equal to or more than": (">=", "M"), "greater than or equal to": (">=", "M"),
    "equal to or exceeds": (">=", "M"), "equals or exceeds": (">=", "M"), "meets or exceeds": (">=", "M"),
    "equalled or exceeded": (">=", "M"), "equaled or exceeded": (">=", "M"), "equal or exceed": (">=", "M"),
    "equals or exceeded": (">=", "M"), "meet or exceed": (">=", "M"),
    "equal to or less than": ("<=", "M"), "less than or equal to": ("<=", "M"),
    "more than": (">", "M"), "greater than": (">", "M"), "higher than": (">", "M"), "exceeds": (">", "M"),
    "exceed": (">", "M"), "exceeding": (">", "M"), "exceeded": (">", "M"), "in excess of": (">", "M"),
    "less than": ("<", "M"), "less then": ("<", "M"), "more then": (">", "M"), "fewer than": ("<", "M"), "lower than": ("<", "M"),
    "larger than": (">", "M"), "longer than": (">", "M"), "wider than": (">", "M"), "taller than": (">", "M"),
    "heavier than": (">", "M"), "smaller than": ("<", "M"), "shorter than": ("<", "M"),
    "narrower than": ("<", "M"), "lighter than": ("<", "M"),
    "a greater percentage than": (">", "M"), "a longer time than": (">", "M"), "a longer term than": (">", "M"),
    "longer duration than": (">", "M"), "a less area than": ("<", "M"), "less area than": ("<", "M"),
    "less often than": ("<", "M"), "less frequently than": ("<", "M"), "more often than": (">", "M"),
    "more frequently than": (">", "M"),  # of a count: how many times. Of a period, FREQ reads them first
    "at least equal to": (">=", "M"), "at least equivalent to": (">=", "M"), "at most equal to": ("<=", "M"),
    "up to and including": ("<=", "M"), "to and including": ("<=", "T"), "through and including": ("<=", "T"),
    "until and including": ("<=", "T"),
    "at least": (">=", "M"), "a minimum of": (">=", "M"), "minimum of": (">=", "M"),
    "at most": ("<=", "M"), "up to": ("<=", "M"), "a maximum of": ("<=", "M"), "maximum of": ("<=", "M"),
    "equal to": ("=", "E"), "equals": ("=", "E"), "exactly": ("=", "E"),
    "over the age of": (">", "A"), "above the age of": (">", "A"), "under the age of": ("<", "A"),
    "below the age of": ("<", "A"), "older than": (">", "A"), "younger than": ("<", "A"),
    "over age": (">", "A"), "under age": ("<", "A"),
    "over": (">", "O"), "above": (">", "O"), "under": ("<", "O"), "below": ("<", "O"),
    "at or above": (">=", "O"), "at or over": (">=", "O"), "at or below": ("<=", "O"), "at or under": ("<=", "O"),
    "on or after": (">=", "T"), "on or before": ("<=", "T"), "later than": (">", "T"), "earlier than": ("<", "T"),
    "sooner than": ("<", "T"), "after": (">", "T"), "beyond": (">", "T"),
    "on and after": (">=", "T"), "from and after": (">=", "T"), "on and before": ("<=", "T"),
    "on or prior to": ("<=", "T"), "before, on, or after": ("", "T"), "before, on or after": ("", "T"),
    "on, before, or after": ("", "T"), "before or after": ("", "T"), "before and after": ("", "T"),
    "prior to or after": ("", "T"), "prior to and after": ("", "T"), "prior to, on, or after": ("", "T"),
    "before": ("<", "T"), "prior to": ("<", "T"),
    "within": ("<=", "W"),
    "closer than": ("<", "D"), "nearer than": ("<", "D"), "farther than": (">", "D"), "further than": (">", "D"),
    "between": (">=", "B"),
    "by": ("<=", "C"), "through": ("<=", "C"), "on": ("=", "C"), "since": (">=", "C"), "from": (">=", "C"),
    "beginning on": (">=", "C"), "beginning": (">=", "C"), "ending on": ("<=", "C"), "ending": ("<=", "C"),
    "until": ("", "C"), "effective on": ("", "C"), "effective": ("", "C"), "expires on": ("", "C"),
    "expires": ("", "C"), "as of": ("", "C"),
}
FLIP = {">": "<=", "<": ">=", ">=": "<", "<=": ">", "=": "!=", "": ""}
_core = "|".join(re.escape(c) for c in sorted(CORES, key=len, reverse=True))
_fill = (r"(?:an?|the)(?: [a-z-]+){0,3} (?:amount|sum|total|rate|period|term|fee|fine|penalty|value|cost|price|limit|population) of|"
         r"a total of|an aggregate of|a period of|a term of|an amount of|the amount of|the sum of|the equivalent of|"
         r"an additional|the age of|approximately|the end of the|the close of the|"
         r"the (?:expiration|lapse|end) of(?: (?:an additional|a period of|the|a|an))?|a|an|the")
_fill_within = r"the final|the preceding|the previous|the next|the following|the first|the last|any"
PRE = re.compile(
    rf"\b(?:(?P<neg>in no (?:event|case|instance)|not|no|never|cannot|nor) (?:(?:be|to be|to|been|is|are) )?)?(?P<core>{_core})"
    rf"(?: (?P<fill>{_fill}|{_fill_within}))?(?: (?P<of>the greater of|the lesser of|the lower of|the higher of|the earlier of|the later of)(?: the)?)? $", re.I)
POST = re.compile(r",? (?:or|and) (?P<w>more|greater|older|over|above|longer|later|higher|fewer|less|younger|under|"
                  r"below|shorter|earlier|lower)\b(?! than| (?:the )?age\b| often\b| frequently\b)", re.I)
POST_OP = {**{w: ">=" for w in "more greater older over above longer later higher".split()},
           **{w: "<=" for w in "fewer less younger under below shorter earlier lower".split()}}
POST_DIST = re.compile(r",? (?:or|and) (?P<w>nearer|closer|farther|further)\b(?! than)", re.I)
POST_OP.update({"nearer": "<=", "closer": "<=", "farther": ">=", "further": ">="})
MAXMIN = re.compile(r"\b(?:(?:an?|the) )?(?P<mm>maximum|minimum)(?: [a-z-]+){1,3} of $", re.I)
MAXMIN_IS = re.compile(r"(?<!\bof )(?<!\bon )(?<!\bfor )(?<!\bwith )(?<!\bin )(?<!\bby )(?<!\bat )(?<!\bfrom )(?<!\bunder )"
                       r"(?<!\bthan )(?<!\bto )(?<!\bcompute )(?<!\bdetermine )(?<!\bcalculate )(?<!\bexceed )(?<!\bexceeds )"
                       r"\b(?:the|a|an|any|each) (?P<mm>maximum|minimum)(?: [A-Za-z'-]+){1,9}? "
                       r"(?:is|are|shall be|will be|was|were|is set at|shall be set at) $", re.I)
DATE_OF = re.compile(r" the (?:date|day)(?: that is| which is)? ?$", re.I)
ANCHOR_BA = re.compile(r",? (?:after|following|before|preceding|prior to)\b", re.I)
LESSER = re.compile(r"\bthe (?P<w>lesser|lower|smaller|greater|higher|larger) of (?:(?P<mid>[^.;:\n]*?),? or )?$", re.I)
# "not later than the earlier of the date the sale closes or the 30th day"
LATER_TERM = re.compile(r"\bthe (?P<w>earlier|later) of [^.;:\n]*?,? or (?:the )?$", re.I)
FOLLOWING = re.compile(r" (?:any of )?the following(?P<what>(?:(?! the following)[^.;:\n]){0,140}):$", re.I)
AMOUNT_EQ = re.compile(r"(?: (?:an?|the|any)(?: [a-z-]+){0,2})? (?:amounts?|sums?|rates?|charges?|percentages?|values?|fees?)"
                       r"(?: that (?:is|are))? $", re.I)
OF_TERM = re.compile(r"\bthe (lesser|lower|smaller|greater|higher|larger) of$", re.I)
TERM_GOES_ON = re.compile(r",? ?(?:multiplied by|divided by|times|plus|minus|less\b|for each|per\b)", re.I)
NESTED = re.compile(r"\bwhichever is\b|\bthe (?:greater|lesser|lower|higher|smaller|larger) of\b", re.I)
SUM_TERM = re.compile(r"(?:[;,] less|\bplus|\bminus|\bmultiplied by|\btimes)[:;,]?$", re.I)
LEAD_NEG = re.compile(r"\b(?:(?:may|shall|must|can|will|does|do|is|are|could|would|should) not|cannot|may no|shall no|"
                      r"no (?!later\b|earlier\b|sooner\b|more\b|less\b|fewer\b|greater\b|longer\b|lower\b|higher\b)"
                      r"(?:[a-z'-]+ ){1,8}?(?:may|shall))\b"
                      r"(?P<rest>(?:[^;:.\n]|(?<=\d)\.(?=\d))*)$", re.I)
# "No lease may be extended ... for more than 390 days": the "No" that opens the subject negates the clause
_NOT_NO = r"(?!later\b|earlier\b|sooner\b|more\b|less\b|fewer\b|greater\b|longer\b|lower\b|higher\b)"
NO_SUBJECT = re.compile(rf"(?:^|[.;:,] |\) ?|\n[ \t]*)(?:[Nn]o) {_NOT_NO}[A-Za-z'-]+(?:,? [A-Za-z0-9'()-]+){{0,14}}?,? "
                        r"(?:may|shall)\b(?P<rest>(?:[^;:.\n]|(?<=\d)\.(?=\d))*)$")
# "may not be less than the value received or more than three times that value": the first bound has no figure
OPPOSITE = {"more than": "less|fewer", "greater than": "less|fewer", "less than": "more|greater",
            "fewer than": "more|greater"}
OFFSET = re.compile(r" (?:less|more|greater|fewer|lower|higher) than\b", re.I)
# a sum of amounts ("$100, if the building is small, plus $25 for each other building", "$125 plus: (1) $5 for each unit", "$30 plus one-tenth of one percent of wages"), and not a
# second head of recovery ("a fine not to exceed $250, plus any administrative fees")
PLUS = re.compile(rf"(?:, if (?:[^;:.$\n]|(?<=\d)\.(?=\d)){{0,200}}?)?,? plus(?::| or minus\b| (?:\$|\d|(?:{WORDNUM})\b|(?:an?|the) (?:[a-z]+ )?(?:amount|rate|percentage|cost)\b))",
                  re.I)
ANCHOR = re.compile(r",? (after|following|from|before|preceding|prior to|of)\b(?! taking (?:into account|implementation)\b)", re.I)
# "a period not exceeding 60 days, after notice and hearing", "12 months, after which": not what the time counts from
NOT_AN_ANCHOR = re.compile(r", (?:after|following|from) (?:which\b|money\b|the sum of\b|notice and\b)", re.I)
OF_EVENT = re.compile(r" (?:the )?(?:date|day|time|receipt|receiving|notice|filing|effective|end|close|beginning|"
                      r"expiration|termination|completion)\b", re.I)
ANCHOR_DIR = {"after": "after", "following": "after", "from": "after", "before": "before",
              "preceding": "before", "prior to": "before", "of": "of"}
ALLOWED = {
    "count": "MB", "fraction": "MEB", "population": "MOEB", "money": "MOWEB", "percent": "MOWEB",
    "weight": "MOWEB", "area": "MOWEB", "volume": "MOWEB", "speed": "MOEB", "distance": "MOWDEB", "rate": "MOWEB",
    "days": "MTOWEBA", "weeks": "MTOWEBA", "months": "MTOWEBA", "years": "MTOWEBA", "hours": "MTOWEBA",
    "age": "MAOTEB", "ordinal": "TCWB", "date": "TCB",
}
NO_FILL = {"over", "under", "above", "below", "by", "on", "from", "through", "since"}
TIME = {"days": 1, "weeks": 7, "months": 30, "years": 365, "hours": Fraction(1, 24)}
REFWORD = re.compile(
    r"(?:Sections?|Secs?\.|Chapters?|Subchapters?|Articles?|Arts?\.|Titles?|Subtitles?|Subdivisions?|Subsections?|"
    r"Paragraphs?|Rules?|Forms?|Nos?\.|Numbers?|Bill|Class|Group|Level|Part|Parts|Precincts?|Districts?|Places?|"
    r"Regions?|Zones?|Types?|Tiers?|Category|Phase|Grade|Route|Highway|Interstate|Loop|Road|Tract|Lot|Block|"
    r"Survey|Abstract|Volume|Page|January|February|March|April|May|June|July|August|September|October|"
    r"November|December|U\.S\.C\.|C\.F\.R\.|Stat\.|Pub\. L\.|P\.L\.|and|or|,) $", re.I)
POPULATION = re.compile(
    r"\bpopulations?(?:,? according to [^.;\n]{0,80}census,?)? (?:of |is |was |that is |which is |that |equal to |"
    # "if the local population of the housing finance corporation is less than 300,000"
    r"of (?:the|a|an|that) (?:[a-z'-]+ ){1,5}?(?:is|was|exceeds|reaches) )?$", re.I)
STOP = set("of and or but if in to as is are the a an for by at on than that who may shall must with from under per "
           "when which unless until before after not nor because during each any has have was were be will would "
           "can only also then it its this these those such so whether where while except".split())
STOP |= {"into", "within", "upon", "could", "should", "might"}
# "partners authorized", "persons own": not part of the unit when they follow the noun
AFTER_NOUN = set("having appointed authorized own owns remain remains one".split())  # "from one or more insurers one or more"
COUNT_UNIT = re.compile(r" ([a-z][a-z'-]*)(?: ([a-z][a-z'-]*))?")
ELIDED = re.compile(r" (?P<c>or|nor|and|but|to|through) (?:(?:not|no) )?"
                    r"(?:(?:more|less|fewer|greater|later|earlier) than |at least |at most |up to )?", re.I)


INLINE_MARK = re.compile(r"\((?:[ivx]{1,4}|\d{1,2}|[A-Za-z])\) (?=(?:the |an? )?$)")
INLINE_FIRST = re.compile(r"\((?:i|1|a|A)\) (?:the |an? )?$")
ENUM_NEXT = re.compile(r"[^.;:\n]{0,160}?,? (?:or|and) \((?:ii|2|b|B)\) (?:the |an? )?")


# "before the young adult's 21st birthday", "on or after the person's 65th birthday"
POSSESSIVE = re.compile(r"\b(?:the|a|an|that|each) (?:(?!(?:the|a|an|that|each|after|before|on|from|of|to|until|for|in|by|or|and)\b)"
                        r"[a-z-]+ ){0,3}[a-z-]+(?:'s|s') $")
# "after the expiration of two years", "before the end of the 30-day period"
EXPIRY = re.compile(r"the (?:expiration|lapse|end|close) of\b")
# "six months after the child's 18th birthday", "the 30th day before September 1, 2019": the comparator is the
# period's, and the date or birthday is only what the period runs from
PERIOD_BEFORE = re.compile(rf"(?:\d(?:st|nd|rd|th)?|\)|\b(?:{WORDNUM}))[ -](?:(?:calendar|business|working|consecutive) )?"
                           r"(?:day|week|month|year|hour)s? (?:immediately )?$", re.I)
RUNS_FROM = {"after", "before", "prior to", "from"}
CLOCK_ON = re.compile(r" (?:\d{1,2}(?::\d\d)? ?[ap]\.m\.|noon|midnight),? (?:on|of) (?:the )?$", re.I)


# "not more often than every two years", "more frequently than once every 60 days", "at least once every five years"
FREQ = re.compile(r"\b(?:(?P<neg>not|no) )?(?:(?P<mf>more|less) (?:often|frequently) than(?: (?:once|one time))?"
                  r"(?: (?:every|each|in each|in every|during each|in any|in an?|in))?"
                  r"|(?P<al>at least|at most|more than|less than) (?:once|one time) "
                  r"(?:every|each|in each|in every|during each|in any|in an?)"
                  r"|(?P<ev>at least) every)(?: period of)? $", re.I)


# "once every four years or more often": the same, said after the period
ONCE_EVERY = re.compile(r"\b(?:every|(?:once|one time) (?:each|in each|during each)) $", re.I)
OR_OFTEN = re.compile(r",? (?:or|and) (?P<w>more|less) (?:often|frequently)\b(?! than)", re.I)


def frequency(left):
    """(words, op) of a phrase that says how often: the figure is the time between one occurrence and the next."""
    m = FREQ.search(left)
    if not m:
        return None
    word = (m.group("al") or m.group("mf") or m.group("ev")).lower()
    # more often is a shorter interval; "at least once every" is at most that long, "at most once" at least that long
    op = "<" if word.startswith("more") else ">" if word.startswith("less") else "<=" if word == "at least" else ">="
    if m.group("neg"):
        op = FLIP[op]
    return left[m.start():].rstrip(), op


def pre_comparator(text, line_start, start, klass):
    """The comparator printed just before a number: (words, op, where it starts, note) or None."""
    left = text[max(line_start, start - 90):start]
    full = len(left)
    often = frequency(left) if klass in TIME else None
    if often:
        return often[0], often[1], start - len(left) + FREQ.search(left).start(), "a bound on the time between occurrences"
    m = PRE.search(left)
    if klass == "ordinal" and (not m or m.group("core").lower() == "on"):
        # "not later than 5 p.m. on (or of) the fifth day before": the comparator before the hour bounds the day too
        ck = CLOCK_ON.search(left)
        outer = PRE.search(left[:ck.start()] + " ") if ck else None
        if outer and not outer.group("fill") and not outer.group("of"):
            op, cls = CORES[outer.group("core").lower()]
            if outer.group("neg"):
                op = FLIP[op]
            if cls in "TC" and cls in ALLOWED[klass] and op in ("<", "<=", ">", ">="):
                return (left[outer.start():].rstrip(), "<=" if op[0] == "<" else ">=", start - (full - outer.start()),
                        "the comparator bounds an hour on this day")
    if not m and klass == "ordinal":
        pm = POSSESSIVE.search(left)
        if pm and PRE.search(left[:pm.start()]):
            left = left[:pm.start()]
            m = PRE.search(left)
            if m:
                full, start = len(left), start - (len(text[max(line_start, start - 90):start]) - pm.start())
                core = m.group("core").lower()
                op, cls = CORES[core]
                term = (m.group("of") or "").lower()
                if cls not in ALLOWED[klass] or m.group("fill") or term not in ("", "the earlier of", "the later of"):
                    return None
                if core in RUNS_FROM and not m.group("neg") and PERIOD_BEFORE.search(left[:m.start()]):
                    return None
                neg = m.group("neg")
                return (text[max(line_start, start - (full - m.start())):start].rstrip() + " " + pm.group(0).strip(),
                        FLIP[op] if neg else op, start - (full - m.start()), term)
    if not m:
        im = INLINE_MARK.search(left)
        if im and left[:im.start()].strip():
            # "rejected within (i) one hour after that time, or (ii) ...": the comparator stands before the mark
            cut = left[:im.start()] + left[im.end():]
            m = PRE.search(cut)
            if m and m.start() < im.start():
                left = cut
            else:
                m = None
    if not m:
        mm = MAXMIN.search(left)  # "with a maximum refund of $2,500,000"
        if not mm:  # "The minimum passing grade for each section of Part A is 95 percent"
            left = text[max(line_start, start - 150):start]
            mm = MAXMIN_IS.search(left)
        if mm and "M" in ALLOWED[klass]:
            return (left[mm.start():].rstrip(), "<=" if mm.group("mm").lower() == "maximum" else ">=",
                    start - (len(left) - mm.start()), "")
        return None
    core = m.group("core").lower()
    op, cls = CORES[core]
    if core == "up to and including" and klass in ("ordinal", "date"):
        cls = "T"
    if cls not in ALLOWED[klass]:
        return None
    fill = (m.group("fill") or "").lower()
    if core in RUNS_FROM and not m.group("neg") and PERIOD_BEFORE.search(left[:m.start()]):
        return None
    expiry = bool(EXPIRY.match(fill))
    day_end = expiry and klass == "ordinal"
    if expiry and (core == "between" or (klass != "ordinal" and cls not in "TW")):
        return None
    if fill and core in NO_FILL and not (klass == "ordinal" and (fill == "the" or day_end) and cls == "C"):
        return None
    if fill in ("the final", "the preceding", "the previous", "the next", "the following", "the first", "the last", "any") and core != "within":
        return None
    neg = m.group("neg")
    if neg and cls == "C":
        return None
    if (day_end or expiry) and core in ("before", "prior to"):
        op = "<="  # "before the end of the 30th day", "before the expiration of 30 days": the 30th is in time
    if neg:
        op = FLIP[op]
    note = (m.group("of") or "").lower()
    if cls == "E" and not neg and not m.group("of") and not re.search(r"\b(?:sum|total|aggregate) of$", fill):
        # "may not exceed an amount equal to 10 percent of ...": the bound is the one before "an amount equal to"
        amt = AMOUNT_EQ.search(left[:m.start()])
        outer = PRE.search(left[:amt.start()] + " ") if amt else None
        if outer and CORES[outer.group("core").lower()][1] == "M" and not outer.group("fill") and not outer.group("of"):
            op = CORES[outer.group("core").lower()][0]
            return (left[outer.start():].rstrip(), FLIP[op] if outer.group("neg") else op,
                    start - (full - outer.start()), note)
    return left[m.start():].rstrip(), op, start - (full - m.start()), note


# ---------------------------------------------------------------- one section

MARK = re.compile(r"\((?:[0-9]{1,3}(?:-(?:[a-z]{1,2}|[A-Z])(?:-\d+)?|[A-Z])?|[a-z]{1,3}(?:-\d+(?:[a-z]|-\d+)?)?"
                  r"|[A-Z]{1,3}(?:-\d+)?)\)")
INNER = re.compile(r"(?:Sec\.|Section) (\d[\w.-]*?)\. (?:[^a-z\n]*?[A-Z]{2}[^a-z\n]*?\. )?")
HEAD = re.compile(r"(?:Sec|Art|Section|Article|Rule)\.? ?\S+?\. ")


def body_start(text, heading):
    """Where the body begins: after "Sec. 31.03. THEFT. "."""
    m = HEAD.match(text)
    if not m:
        return 0
    pos = m.end()
    h = heading.strip()
    if h and text[pos:pos + len(h)].lower() == h.lower():
        pos += len(h)
        while pos < len(text) and text[pos] in ". ":
            pos += 1
    return pos


ROMAN = {r: n for n, r in enumerate("i ii iii iv v vi vii viii ix x xi xii xiii xiv xv xvi xvii xviii xix xx".split(), 1)}


def _mark_key(k):
    """The kind, rank and suffix of a paragraph mark: "(3-a)" is ("n", 3, "a"), "(B)" is ("U", 66, "")."""
    body, _, suffix = k[1:-1].partition("-")
    if body[:-1].isdigit() and body[-1].isupper():
        return "n", int(body[:-1]), body[-1]  # "(2A)", between "(2)" and "(3)"
    if body.isdigit():
        return "n", int(body), suffix
    return ("U" if body.isupper() else "l"), (ord(body) if len(body) == 1 else None), suffix


def place(stack, mark, indent):
    """Where a mark belongs when the printed indent cannot be trusted: (indent to use, the stack above it).
    Some sections print every line flush left, or an old list flush left and its newer entries indented.
    The marks still say where a line stands: "(3)" follows "(2-a)" as its sibling whatever the indent, a flush
    "(1)" after a flush "(b)" is under it, a flush "(A)" is under the number before it and a flush "(i)" under
    the capital before it. ("(1)" five levels under "(1-a)" does not follow it in the count: a real child.)"""
    kind, rank, suffix = _mark_key(mark)
    last = stack[-1] if stack else None
    if kind == "l":
        value = ROMAN.get(mark[1:-1])
        if indent or not value or not last:
            return indent, stack
        if value == 1:
            sub_h = stack[0][0] == 0 and stack[0][1] == "(h)"
            return (last[0] + 2, stack) if _mark_key(last[1])[0] == "U" and not sub_h else (indent, stack)
        j = next((j for j in range(len(stack) - 1, -1, -1) if _mark_key(stack[j][1])[0] == "l"), None)
        if j is not None and stack[j][0] and ROMAN.get(stack[j][1][1:-1]) == value - 1:
            return stack[j][0], stack[:j]
        return indent, stack
    if rank is None:
        return indent, stack
    j = next((j for j in range(len(stack) - 1, -1, -1) if _mark_key(stack[j][1])[0] == kind), None)
    if j is not None:
        _, rank2, suffix2 = _mark_key(stack[j][1])
        if rank2 is not None and (rank - rank2 == 1 or (rank == rank2 and suffix > suffix2)) and stack[j][0] != indent:
            return indent or stack[j][0], stack[:j]
        return indent, stack
    if indent == 0 and last:
        if kind == "n" and rank == 1 and last[0] == 0 and _mark_key(last[1])[0] == "l" and len(last[1]) == 3:
            return 2, stack
        if kind == "U" and rank == ord("A"):
            num = next((j for j in range(len(stack) - 1, -1, -1) if _mark_key(stack[j][1])[0] == "n"), None)
            if num is not None:
                return stack[num][0] + 2, stack[:num + 1]
    return indent, stack


# a definition set flush left in a compact ('"Member State" means a State that ...') opens its own entry
QUOTED_ENTRY = re.compile(r'"[^"\n]{1,120}"(?:,? (?:or|and) "[^"\n]{1,120}")* (?:shall )?(?:means?|has|have|includes?|'
                          r'does not include|do not include|refers? to|is defined)\b')


# lines that end what stands above them: the history note, a heading, the next section, the end of a compact
HEADING = re.compile(r"\(|(?:Secs?|Arts?)\.|(?:ARTICLE|Article|SECTION|CHAPTER|PART|TITLE|SUBCHAPTER) [IVXL0-9]|"
                     r"(?:Done|DONE|In witness|IN WITNESS)\b|$")
HISTORY = re.compile(r"\n\((?:Added|Amended|Adopted|(?:Jan|Feb|Mar|Apr|May|June|July|Aug|Sept?|Oct|Nov|Dec)\.? \d)[^\n]*$")


# "in substantially the following form:", and "form and content:" (NR 91.402(d)) or "form and substance:"
FORM_LEAD = re.compile(r"\bfollowing (?:[a-z]+ )?form(?: and (?:content|substance))?:\s*$", re.I)


def paragraphs(text, start):
    """The lines of a section: (offset of the line's first word, indent, path such as "(e)(4)(A)", end of
    the line, the "Sec. 1D " an old article's line stands under, the indent its last mark stands for)."""
    out, stack, pos, inner = [], [], 0, ""
    form = None  # the path of "... must be in substantially the following form:", while the form runs
    opened = False  # whether the last marked line ends in a colon
    constitution = bool(HISTORY.search(text))  # only a section of the Constitution ends in its history
    for n, line in enumerate(text.split("\n")):
        body = line.lstrip(" ")
        indent = len(line) - len(body)
        at = pos + indent
        if n == 0:
            at = min(max(start, at), pos + len(line))
        elif indent == 0:
            sec = INNER.match(body)
            if sec:  # a section inside an article of the Civil Statutes, or inside a compact
                inner, stack, at = f"Sec. {sec.group(1)} ", [], at + sec.end()
        marks, q = [], at
        while True:
            m = MARK.match(text, q)
            if not m:
                break
            marks.append(m.group(0))
            q = m.end() + (1 if text[m.end():m.end() + 2] == " (" else 0)
        if n and marks:
            indent, stack = place(stack, marks[0], indent)
        if n and not marks and indent == 0 and body.startswith('"') and stack and stack[0][0] == 0 \
                and not QUOTED_ENTRY.match(body):
            stack = stack[:1]  # a quoted form set flush left under "(b) ... the following:" is still in (b)
        elif n and not marks and indent == 0 and form:
            stack = list(form)
        elif n and not marks and indent == 0 and stack and stack[0][0] == 0 and not QUOTED_ENTRY.match(body) \
                and not HEADING.match(body) and (opened or constitution or body.startswith("where ")):
            stack = stack[:1]  # a schedule set out under "(c) ... as follows:", a second paragraph of "(a)"
        else:
            stack = [(i, k) for i, k in stack if i < indent]
        if marks:
            opened = line.rstrip().endswith(":")
        if marks and indent == 0:
            form = None
        for j, k in enumerate(marks):
            stack.append((indent + 2 * j, k))
        out.append((at, indent, "".join(k for _, k in stack), pos + len(line), inner,
                    indent + 2 * max(0, len(marks) - 1)))
        if FORM_LEAD.search(body):
            form = list(stack)
        pos += len(line) + 1
    return out


class Q:
    __slots__ = ("kind", "value", "unit", "op", "cmp", "anchor", "start", "end", "note", "para", "num", "klass")

    def __init__(self, kind, value, unit, start, end, klass=None):
        self.kind, self.value, self.unit, self.start, self.end = kind, value, unit, start, end
        self.op = self.cmp = self.anchor = self.note = self.para = ""
        self.num = start  # where the number itself starts
        self.klass = klass or kind


# the two notes TxLaw.Quantities carries as flags (`negated`, `inNote`)
NEGATED_NOTE = "the clause is negated before the comparator"
IN_NOTE = "in a note on a repeal or amendment"
# a line of the section text that says which version of what follows this is: editorial, not the statute's words
VERSION_LINE = re.compile(r"\(?(?:Text of|Without reference|For (?:text|expiration))\b")


def add_note(q, note):
    if note:
        q.note = f"{q.note}; {note}" if q.note else note


def negated(q):
    return NEGATED_NOTE in q.note


NEGATED = re.compile(r"\b(?:(?:may|shall|must|can|will|does|do|did|is|are|was|were|could|would|should) not|cannot|"
                     r"may no|shall no|without|(?<!or )not)\b"
                     # a "not" that opens an earlier comparator ("not less than 15 percent ... up to 50 percent")
                     # negates that figure only
                     r"(?! (?:to )?(?:be )?(?:less|more|fewer|greater|later|earlier|sooner|longer|shorter|older|"
                     r"younger|higher|lower|exceed(?! by\b)|in excess)\b)(?P<rest>(?:, (?:[^,;:.\n]|(?<=\d)\.(?=\d))*,"
                     # "may not, before the 10th anniversary": one comma between the "not" and what it forbids
                     r"|(?:(?<=may not)|(?<=shall not)|(?<=must not)|(?<=may, not)|(?<=cannot)),)?"
                     # "may not cultivate, process, or otherwise produce hemp ... before"
                     r"(?:(?:(?<=may not)|(?<=shall not)|(?<=must not)) [a-z]+(?:, [a-z]+)*,? (?:or|and)"
                     r"(?: otherwise)? [a-z]+)?"
                     r"(?:(?:Sections?|Subsections?|Subdivisions?|Chapters?) [\w.()-]+(?:(?:, (?:or |and )?| or | and )[\d(][\w.()-]*)+"
                     r"|[^,;:.\n]|(?<=\d)\.(?=\d))*"  # "under Section 408.027" does not end the clause
                     # "did not bill the carrier, as provided by Section 408.027, before the 95th day"
                     r"(?:, (?:as (?:provided|required|described|prescribed|authorized) (?:by|in|under)|under|"
                     r"in accordance with|pursuant to|subject to) (?:[^,;:.\n]|(?<=\d)\.(?=\d))*,"
                     r"(?:[^,;:.\n]|(?<=\d)\.(?=\d))*)?)$", re.I)
CLAUSE = re.compile(r"\b(?:if|unless|when|where|because|while|except|until|whether|"
                    r"(?:and|or|but) (?:shall|may|must|will|is|are|was|were|has|have|if|that)\b)", re.I)
# "does not apply to property within five miles": the words after "to" describe what is left out, and
# the "not" does not reach their figures. "may not apply to ..." and "shall not apply to more than one"
# do bound something
LEFT_OUT = re.compile(r"(?:does|do|did|shall) not apply to\b(?! (?:extend|increase|reduce|limit|permit|"
                      r"authorize|require|allow|purchase|expenses|more than|less than)\b)", re.I)


PROHIBITS = re.compile(r"(?:may|shall|must) not\b|cannot\b|will not cause\b", re.I)
SERIES = re.compile(r"\b[a-z-]+(?:, [a-z-]+)+,? (?:or|and) [a-z-]+")  # "a director, officer, or employee"


def far_negation(text, line_start, at):
    """A prohibition further back than the usual window, with no other verb between it and the comparator:
    "may not submit a petition for recognition to the governing body of the municipality ... before"."""
    before = SERIES.sub(lambda m: m.group(0).replace(",", ""), text[max(line_start, at - 220):at])
    neg = NEGATED.search(before)
    return bool(neg and PROHIBITS.match(neg.group(0)) and reaches(neg)
                and not re.search(r"\b(?:shall|may|must|will|is|are|was|were|has|have|who|that|which)\b",
                                  neg.group("rest"), re.I))


def reaches(neg):
    """Whether a "not" found before a comparator is still in force when the comparator is reached."""
    return bool(neg) and not CLAUSE.search(neg.group("rest")) and not LEFT_OUT.match(neg.group(0)) \
        and not (re.match(r"(?:does|do|did) not\b", neg.group(0), re.I)  # "do not provide ... and require approval of"
                 and re.search(r" and requires? ", neg.group("rest")))


MAX_AFTER = re.compile(r"(?: \([\d.,]+%?\))? (?P<mm>maximum|minimum)\b(?! of\b)", re.I)


def finish(q, text, line_start, post_in="", hyphen=False):
    """Attach the comparator before or after, and the "after"/"before" that follows a time."""
    pre = pre_comparator(text, line_start, q.start, q.klass)
    if pre and hyphen and (pre[3] == "a bound on the time between occurrences" or _core_of(pre[0]) == "within"
                           or re.search(r"(?:er|est) of the$", pre[0], re.I)):
        pre = None  # "within an 18-month period", "equal to the higher of the three-year average": a name
    if not pre and q.kind in TIME and q.klass != "ordinal":
        # "dated not earlier than the date one year before": the comparator bounds the day the period ends on
        dm = DATE_OF.search(text[max(line_start, q.start - 30):q.start])
        if dm and ANCHOR_BA.match(text, q.end):
            at = q.start - len(dm.group(0)) + 1
            p2 = pre_comparator(text, line_start, at, "ordinal")
            if p2 and p2[1] and CORES[_core_of(p2[0])][1] in "TC":
                pre = (text[p2[2]:q.start].rstrip(), p2[1], p2[2], "the comparator bounds the day the period ends on")
    if pre:
        q.cmp, q.op, q.start, note = pre
        if q.op == "=" and note in ("the greater of", "the lesser of", "the lower of", "the higher of"):
            # "equal to the greater of A or B": the result is at least each term; "one month's rent" is a measure
            if (re.match(r"[\w$,.-]+(?: [a-z-]+)?'s\b", text[q.num:q.num + 60]) or TERM_GOES_ON.match(text, q.end)
                    or q.kind in TIME and re.match(r" of\b", text[q.end:q.end + 4])):
                q.op = ""  # "$110 multiplied by the years of service", "five years of district assessments"
            else:
                q.op = "<=" if note.split()[1] in ("lesser", "lower") else ">="
                note = f"a term of '{note}': the result is at {'most' if q.op == '<=' else 'least'} this figure"
        add_note(q, note)
        m = PRE.search(CLOCK_ON.sub(" ", DATE_OF.sub("", q.cmp) + " "))
        other = OPPOSITE.get(m.group("core").lower()) if m and not m.group("neg") else None
        o = None
        if other and q.op:
            o = re.search(rf"\bnot (?:be )?(?:{other}) than\b(?P<mid>[^.;:\n\d$]*?),? or $",
                          text[max(line_start, q.start - 260):q.start], re.I)
        if o and not re.search(rf"\b{WORDNUM}\b", o.group("mid"), re.I) and not CLAUSE.search(o.group("mid")):
            q.op = FLIP[q.op]
            add_note(q, f"'not' carried from '{o.group(0)[:o.start('mid') - o.start()]}'")
        elif q.op and not (m and m.group("neg")):
            neg = NEGATED.search(text[max(line_start, q.start - 90):q.start])
            no = NO_SUBJECT.search(text[max(line_start, q.start - 220):q.start])
            if reaches(neg) or no and not CLAUSE.search(no.group("rest")) \
                    or far_negation(text, line_start, q.start):
                add_note(q, NEGATED_NOTE)
            elif m:
                # "be not presented on or before the last day of the next term ... or on or before the 180th day":
                # the same comparator said twice, the first time under the "not"
                before = text[max(line_start, q.start - 260):q.start]
                twice = re.search(r"\b" + re.escape(m.group("core")) + r"\b[^.;:\n]*?,? (?:or|nor) $", before, re.I)
                if twice:
                    first = q.start - (len(before) - twice.start())
                    neg = NEGATED.search(text[max(line_start, first - 90):first])
                    # "not more than two years ... or more than seven": that "not" is the first comparator's own
                    if reaches(neg) and neg.group("rest").strip():
                        add_note(q, NEGATED_NOTE)
    if pre and pre[3] == "a bound on the time between occurrences" and not negated(q) \
            and re.search(r"\b(?:may|shall|must) not be [a-z ]+, $", text[max(line_start, q.start - 90):q.start]):
        add_note(q, NEGATED_NOTE)  # "may not be accepted for filing, more frequently"
    often = OR_OFTEN.match(text, q.end) if q.kind in TIME and not q.cmp and not q.op and not hyphen else None
    if often and ONCE_EVERY.search(text[max(line_start, q.start - 40):q.start]):
        q.cmp = f"or {often.group('w').lower()} often"
        q.op = "<=" if often.group("w").lower() == "more" else ">="
        q.end = often.end()
        add_note(q, "a bound on the time between occurrences")
    post = POST.match(text, q.end) if q.klass != "date" else None
    if not post and q.kind == "distance":
        post = POST_DIST.match(text, q.end)  # "500 feet or nearer"
    word = post.group("w").lower() if post else post_in.split(" ")[-1] if post_in else ""
    if post:
        q.end = post.end()
    if word and q.cmp and _core_of(q.cmp) in ("over", "under") and not PRE.search(q.cmp + " ").group("neg"):
        q.cmp, q.op, q.start = "", "", q.num
    if word:
        if q.op == "=" and q.cmp and _core_of(q.cmp) in ("equal to", "equals"):
            q.op = POST_OP[word]  # "equal to 10 percent or more" is a floor
        elif q.op and q.op != POST_OP[word]:
            add_note(q, f"also says 'or {word}'")
        elif not q.op:
            q.cmp, q.op = (q.cmp + " ... " if q.cmp else "") + f"or {word}", POST_OP[word]
    mx = MAX_AFTER.match(text, q.end) if not q.cmp and not q.op and q.klass not in ("date", "ordinal") else None
    if mx:
        q.cmp, q.op = mx.group("mm").lower(), "<=" if mx.group("mm").lower() == "maximum" else ">="
        q.end = mx.end()
    if q.kind in TIME and "of month" not in q.unit:
        a = None if NOT_AN_ANCHOR.match(text, q.end) else ANCHOR.match(text, q.end)
        if a and a.group(1).lower() == "of" and not (
                q.klass == "ordinal" or "anniversary" in q.unit or (q.cmp and _core_of(q.cmp) == "within")
                or OF_EVENT.match(text, a.end())):
            a = None  # "20 years of service", "eight hours of which"
        if a:
            q.anchor = ANCHOR_DIR[a.group(1).lower()]
            if q.anchor != "of":
                q.end = a.end()
    if q.klass not in ("ordinal", "date") and OFFSET.match(text, q.end):
        # "not more than $1,000 less than the salary of a district judge": the comparator bounds the
        # difference, not this figure
        q.op = ""
        add_note(q, "an amount more or less than another: no bound on this figure")
    if re.search(r"\ban additional$", q.cmp):
        add_note(q, "additional")


def section_quantities(text, heading):
    start = body_start(text, heading)
    paras = paragraphs(text, start)
    starts = [p[0] for p in paras]
    taken = []  # spans already read as a date or an ordinal
    out = []

    def line_of(pos):
        return paras[max(0, bisect.bisect_right(starts, pos) - 1)]

    for m in DATE.finditer(text, start):
        month = MONTHS.get(m.group("m")) or ABBR[m.group("a")]
        day, year = int(m.group("d")), int(m.group("y"))
        try:
            datetime.date(year, month, day)
        except ValueError:
            continue
        q = Q("date", f"{year:04d}-{month:02d}-{day:02d}", "", m.start(), m.end())
        finish(q, text, line_of(m.start())[0])
        if text[max(0, m.start() - 5):m.start()] == "eff. " or VERSION_LINE.match(text, line_of(m.start())[0]):
            add_note(q, IN_NOTE)
        out.append(q)
        taken.append((m.start(), m.end()))

    for m in ORDINAL.finditer(text, start):
        if any(a <= m.start() < b for a, b in taken):
            continue
        unit = m.group("unit").lower()
        if m.group("od"):
            n = int(m.group("od"))
        else:
            parts = m.group("ow").lower().split("-")
            n = TENS[parts[0]] + ORD_ONES[parts[1]] if len(parts) == 2 else ORD_ONES.get(parts[0]) or ORD_TENS[parts[0]]
        rest = text[m.end():m.end() + 40]
        anchored = re.match(r",? (?:after|following|before|preceding|from|prior to)\b", rest, re.I) or re.match(
            # "not earlier than 4 p.m. on the sixth day or later than 4 p.m. on the 10th day after": the first of two
            r",? (?:or|nor|and|but) (?:(?:not|no) )?(?:later|earlier|sooner) than\b", rest, re.I)
        of_month = re.match(r" of (?:(?:the|each|every|that|a|any|such) )?(?:(?:calendar|following|next|succeeding|"
                            r"preceding|same) )?(?:month\b|" + "|".join(MONTHS) + ")", rest)
        if unit in ("day", "month", "year", "week"):
            if of_month and unit == "day":
                u = "day of month"
            elif anchored or (m.group("od") and unit == "day" and not re.match(r" of\b", rest)):
                u = unit
            else:
                continue
            kind = {"day": "days", "month": "months", "year": "years", "week": "weeks"}[unit]
        elif unit == "anniversary":
            kind, u = "years", "anniversary"
        else:
            if not m.group("od") and re.match(r"[^.;\n]{0,60}\b(?:occurring|after|following|that occurs)\b", rest):
                continue  # "the first birthday occurring after": which birthday, not an age
            kind, u = "age", "birthday"
        adj = m.group("adj").strip().lower()
        if adj in ("business", "working", "calendar", "school", "class", "legislative") and u == "day":
            u = adj + " day"
        q = Q(kind, Fraction(n), u, m.start(), m.end(), "ordinal")
        finish(q, text, line_of(m.start())[0])
        out.append(q)
        taken.append((m.start(), m.end()))

    for m in ORD_ELIDED.finditer(text, start):
        if any(a <= m.start() < b for a, b in taken):
            continue
        q = Q("days", Fraction(int(m.group(1))), "day", m.start(), m.end(), "ordinal")
        finish(q, text, line_of(m.start())[0])
        add_note(q, "unit printed after the next number")
        out.append(q)
        taken.append((m.start(), m.end()))

    taken.sort()
    force = None  # (position, kind, unit, comparator, op, note) for the second number of "between 5 and 10"
    pos = start
    while True:
        m = NUM.search(text, pos)
        if not m:
            break
        pos = m.end()
        s, e = m.start(), m.end()
        i = bisect.bisect_right(taken, (s, 10 ** 9)) - 1
        if i >= 0 and taken[i][0] <= s < taken[i][1]:
            pos = max(pos, taken[i][1])
            continue
        if s > 0 and text[s - 1] == "(" and text[e:e + 1] == ")":
            continue  # "(3)" a paragraph, or the figure repeated in brackets after its words
        if m.group("w") and m.group("w").lower() == "one" and text[e:e + 1] == "-" and not match_unit(text, e):
            continue  # "one-way", "one-time"
        value, note = num_value(m)
        if m.group("w") and not m.group("w_dup"):
            tail = TAIL.match(text, e)  # "thirty thousand, one hundred thirty (30,130)": the figure in brackets
            if tail:
                value, e, pos = digits_value(tail.group(1).lstrip("$")), tail.end(), tail.end()
            else:
                # "Four Thousand, Two Hundred Dollars ($4,200)": the words go on after the comma, as the figure shows
                tail = TAIL_UNIT.match(text, e)
                whole = tail and value + word_value(tail.group("rest").replace(",", ""))
                if tail and whole == digits_value(tail.group("fig").lstrip("$")):
                    value, e, pos = whole, tail.end("rest"), tail.end("rest")
        ls = line_of(s)[0]
        dollar = bool(m.group("dollar"))
        um = match_unit(text, e)
        part = OF_ONE.match(text, e) if not um and (m.group("fw") or m.group("d_fraconly")) else None
        if part:
            um = match_unit(text, part.end())
            if um and text[um[2]:um[2] + 2] == "'s":
                um = None  # "one-half of one year's salary" is an amount of money
        q = None
        if dollar:
            q = Q("money", value, "dollars", s, e)
            pin = POST.match(text, e)
            r = RATE.match(text, pin.end() if pin else e)
            if r and not pin:
                q.unit, q.end = "dollars per " + r.group(1).lower(), r.end()
            finish(q, text, ls)
            if r and pin and q.end == pin.end():  # "$2 or more each day"
                q.unit, q.end = "dollars per " + r.group(1).lower(), r.end()
        elif um:
            kind, unit, end, pin = um
            if kind == "years" and m.group("d_main") and calendar_year(m, value):
                continue  # "the 2019 tax year", "the 2025 tax years"
            if kind == "money" and unit == "cents":
                value, unit = value / 100, "dollars"
                note = (note + "; " if note else "") + "printed in cents"
            q = Q(kind, value, unit, s, end)
            if kind == "money":
                r = RATE.match(text, end)
                if r:
                    q.unit, q.end = "dollars per " + r.group(1).lower(), r.end()
            r = PER.match(text, end) if kind in PHYSICAL else None
            if r:
                as_rate(q, r)
            elif kind in PHYSICAL and PER_SOME.match(text, end):
                q.kind = q.klass = "rate"
                q.unit = f"{unit} per {PER_SOME.match(text, end).group(1)}"
            late = PER.match(text, POST.match(text, end).end()) if kind in PHYSICAL and POST.match(text, end) else None
            if kind == "years" and unit == "years" and not pin:
                # "younger than 18 years", "the age of 18 years"
                left = text[max(ls, s - 90):s]
                age = pre_comparator(text, ls, s, "age")
                if AGE_LEFT.search(left) or (age and CORES[_core_of(age[0])][1] == "A"):
                    q.kind = q.klass = "age"
            finish(q, text, ls, pin, hyphen=text[e:e + 1] == "-")
            if late and q.end == POST.match(text, end).end():  # "three pounds or less per thousand"
                as_rate(q, late)
            force = None
            pos = max(pos, end)
        else:
            q, force = bare_number(text, m, value, s, e, ls, force)
            if q is not None and q.kind == "count" and q.unit in MEASURED_COUNTS and PER.match(text, q.end):
                as_rate(q, PER.match(text, q.end))  # "100 megabits per second", "50 parts per million"
        if q is None:
            continue
        add_note(q, note)
        out.append(q)

    out.sort(key=lambda q: q.num)
    for i in range(len(out) - 2, -1, -1):  # "from 20 to 45 pounds per square inch": both ends are the rate
        a, b = out[i], out[i + 1]
        if b.kind == "rate" and a.kind in PHYSICAL and b.unit.startswith(a.unit + " per ") \
                and re.fullmatch(r" (?:(?:nor|or|to|and|but) )?", text[a.end:b.start]):
            a.kind = a.klass = "rate"
            a.unit = b.unit
    whole, out = out, []
    for q in whole:
        p = out[-1] if out else None
        if p and p.kind == q.kind == "distance" and p.unit in ("feet", "foot") and q.unit in ("inches", "inch") \
                and text[p.end:q.start] in (" ", ", ", " and ") and not q.cmp:
            p.value, p.end = p.value + q.value / 12, q.end  # "two feet six inches" is one length
            add_note(p, "feet and inches")
            continue
        out.append(q)
    whole, out = out, []
    for q in whole:
        p = out[-1] if out else None
        if p and p.kind == q.kind and p.value == q.value \
                and (q.num < p.end and text[q.num - 1] == "(" or text[p.end:q.num] == " (" and text[q.end:q.end + 1] == ")"):
            continue  # the figure said again in brackets
        out.append(q)
    for q in out:
        ln = line_of(q.num)
        q.para = ln[4] + ln[2]
        if not q.cmp and not q.op and ln[1]:
            lead_in(q, text, paras, bisect.bisect_right(starts, q.num) - 1)
        elif q.cmp and q.op and ln[1] and not negated(q):
            negated_above(q, text, paras, bisect.bisect_right(starts, q.num) - 1)
    pair_up(out, text)
    carry_list(out, text)
    either_way(out, text)
    across_by(out, text)
    for q in out:
        if not q.cmp and not q.op and q.kind != "date":
            lesser_of(q, text, line_of(q.num)[0])
    or_day(out, text, line_of)
    for q in out:
        if q.op in ("<=", "<", "=") and q.kind in ("money", "percent") and PLUS.match(text, q.end):
            # "may not exceed $125 plus: (1) $5 for each unit": the cap is on the sum, not on the $125
            q.op = ""
            add_note(q, "a term of a sum ('plus'): the comparator bounds the total, not this figure")
    for q in out:
        if not q.op and NEGATED_NOTE in q.note:
            # the comparator was withdrawn after the note was made ("not ... more than 30 percent higher
            # ... than the presumptive rate" bounds another amount): nothing is left to negate
            q.note = "; ".join(n for n in q.note.split("; ") if n != NEGATED_NOTE)
    return out, paras, start


MODAL = re.compile(r"\b(?:shall|may|must|will|is entitled)\b")
OWN_CLAUSE = re.compile(r"(?:\S+ )+?(?<!that )(?<!who )(?<!which )(?:is|are|shall|may|must|will|has|have|was|were) ")


def lead_negated(before):
    """Whether the words of a lead-in line, up to its comparator, leave a "not" in force."""
    neg = NEGATED.search(before[-90:])
    if not reaches(neg):
        if neg and LEFT_OUT.match(neg.group(0)):
            return False
        neg = LEAD_NEG.search(before)
        if neg and MODAL.search(neg.group("rest")):
            neg = None  # "An employer who does not file a report ... shall pay a penalty equal to:"
    return bool(neg and not CLAUSE.search(neg.group("rest")))


def negated_above(q, text, paras, i):
    """"A municipality may not adopt a moratorium under this subchapter: (1) that exceeds an aggregate of
    180 days": the "not" stands on the lead-in line, the comparator on the line under it. Not where the
    lead-in ends in its own comparator ("may not exceed: (2) $50 for a session of six weeks or less"), nor
    where the line under it is a clause of its own ("If ... is not confirmed ...: (1) the district is
    dissolved on September 1, 2009")."""
    ln = paras[i]
    m = PRE.search(DATE_OF.sub("", q.cmp) + " ")
    own = ITEM.sub("", text[ln[0]:q.start], 1) if ITEM.match(text, ln[0]) else text[ln[0]:q.start]
    if (m and m.group("neg")) or len(own) > 60 or re.search(r"[.;:,]", own) or CLAUSE.search(own) \
            or OWN_CLAUSE.match(own):
        return
    for p in reversed(paras[:i]):
        if p[1] >= ln[1]:
            continue
        words = text[p[0]:p[3]].rstrip()
        head = words[:-1]
        if words.endswith(":") and not PRE.search(head + " ") and not OF_TERM.search(head) \
                and not FOLLOWING.search(words):
            neg = NEGATED.search(head[-150:])
            if reaches(neg) and not MODAL.search(neg.group("rest")):
                add_note(q, NEGATED_NOTE)
        return


AS_APPLIES = re.compile(r",? as (?:applicable|appropriate)$", re.I)


def cap_above(q, text, paras, i):
    """The cap a line "... shall not exceed the following:" puts over the whole of "the greater of:" under it."""
    level = paras[i][1]
    for p in reversed(paras[:i]):
        if p[1] >= level:
            continue
        level = p[1]
        words = text[p[0]:p[3]].rstrip()
        f = FOLLOWING.search(words)
        if f:
            head = AS_APPLIES.sub("", words[:f.start()])
            pre = pre_comparator(head + " ", 0, len(head) + 1, q.klass)
            return pre if pre and pre[1] == "<=" else None
    return None


def lead_in(q, text, paras, i):
    """A comparator that stands on a line above the figure's own.
    "an amount that is not more than: (i) $3 a month if ...": the figure opens its line, under the comparator.
    "not to exceed the following amounts: (1) for the first year, $30,000;": any amount on a line under it."""
    ln = paras[i]
    level, direct = ln[1], True
    own = text[ln[0]:ln[3]]
    if SUM_TERM.search(own.rstrip()) or (i and paras[i - 1][1] >= ln[1] and SUM_TERM.search(text[paras[i - 1][0]:paras[i - 1][3]].rstrip())):
        return  # "(A) 1.35 percent of ...; plus": a term of a sum, not the figure the line above bounds
    for p in reversed(paras[:i]):
        if p[1] >= level:
            continue
        if p[5] >= level:
            level = p[1]  # "(B)(i) ..." is the first of the items: (B) itself has no words of its own
            continue
        level = p[1]
        words = text[p[0]:p[3]].rstrip()
        if not words.endswith(":"):
            return
        head = pre = None
        opens = text[ln[0]:q.start]
        if q.klass == "ordinal":
            opens = re.sub(r"\bthe $", "", opens)  # "(1) the 30th day after ..."
        if direct and ITEM.fullmatch(opens):
            head, tail = AS_APPLIES.sub("", words[:-1]), ": ..."
            pre = pre_comparator(head + " ", 0, len(head) + 1, q.klass)
        f = FOLLOWING.search(words) if not pre else None
        if f:
            what = f.group("what").lower()
            kinds = ("money",) if re.search(r"\b(?:amounts?|sums?|fees?)\b", what) else \
                ("percent",) if re.search(r"\b(?:percentages?|rates?)\b", what) else \
                ("money", "percent") if not what.strip(" ,") else ()
            if q.kind in kinds and not re.search(r"\bwhichever is\b|\bthe (?:greater|lesser|lower|higher) of\b", own):
                head, tail = AS_APPLIES.sub("", words[:f.start()]), " the following ...: ..."
                pre = pre_comparator(head + " ", 0, len(head) + 1, q.klass)
        if pre and pre[1] and _core_of(pre[0]) != "between" \
                and not re.search(r"\b(?:sum|total|aggregate|product|difference) of$", pre[0]):
            # not "the sum of:" or "the difference between:", where the lines below are terms of one figure
            of = OF_TERM.search(pre[0])
            when = re.search(r"\bthe (earlier|later) of$", pre[0], re.I)
            if when and pre[1] == "=":
                return  # "expires on the earlier of: (1) ...; or (2) ...": neither date is the date it expires
            if of and pre[1] == "=" and (TERM_GOES_ON.match(text, q.end) or NESTED.search(own)):
                return  # "(1) $2,200 a month divided by 20 ...", "(2) $2,000 or 20 percent ..., whichever is less"
            q.cmp, q.op = pre[0] + tail, pre[1]
            add_note(q, "comparator from the lead-in line above")
            m = PRE.search(pre[0] + " ")
            if of and pre[1] == "=":
                # "is equal to the lesser of: (1) ...; or (2) $9,500": the fee is at most the figure
                low = of.group(1).lower() in ("lesser", "lower", "smaller")
                q.op = "<=" if low else ">="
                add_note(q, f"a term of 'the {of.group(1).lower()} of': the result is at {'most' if low else 'least'} "
                            "this figure")
            elif of or when:
                add_note(q, f"a term of 'the {(of or when).group(1).lower()} of'")
            if not (m and m.group("neg")) and lead_negated(head[:pre[2]]):
                add_note(q, NEGATED_NOTE)
            return
        of = OF_TERM.search(words[:-1])
        if of and q.kind in ("money", "percent"):
            cap = cap_above(q, text, paras, paras.index(p))
            if cap:  # "shall not exceed the following: (1) ..., the greater of: (A) $1,200": capped, not floored
                q.cmp, q.op = f"{cap[0]} the following ...: ...", cap[1]
                add_note(q, "comparator from the lead-in line above")
                add_note(q, f"a term of 'the {of.group(1).lower()} of'")
                return
        if of and direct and ITEM.fullmatch(text[ln[0]:q.start]) and not TERM_GOES_ON.match(text, q.end) \
                and not NESTED.search(own):
            low = of.group(1).lower() in ("lesser", "lower", "smaller")
            q.cmp, q.op = f"the {of.group(1).lower()} of: ...", "<=" if low else ">="
            add_note(q, "comparator from the lead-in line above")
            add_note(q, f"a term of 'the {of.group(1).lower()} of': the result is at {'most' if low else 'least'} "
                        "this figure")
            return
        if re.search(r"\bof:$", words):
            return  # "the greater of:", "the sum of:": the lines below are terms of one figure
        direct = False  # "(1) Prairie View A&M University:" is a heading; the comparator may stand further up


def lesser_of(q, text, line_start):
    """"limited to the lesser of the amount contributed or $2 million": the result is at most the figure."""
    left = text[max(line_start, q.start - 320):q.start]
    m = LESSER.search(left) or LATER_TERM.search(left)
    if not m or text[q.end:q.end + 2] == "'s":  # "the greater of one month's rent or $500"
        return
    at = q.start - (len(left) - m.start())
    low = m.group("w").lower() in ("lesser", "lower", "smaller")
    pre = pre_comparator(text, line_start, at, q.klass)
    if pre and pre[1] and pre[1] != "=":
        # "may not exceed the lesser of the amount contributed or $2 million": that comparator governs both terms
        q.op = pre[1]
        q.cmp = f"{pre[0]} the {m.group('w').lower()} of ..."
        mm = PRE.search(pre[0] + " ")
        if not (mm and mm.group("neg")):
            neg = NEGATED.search(text[max(line_start, pre[2] - 90):pre[2]])
            if neg and not CLAUSE.search(neg.group("rest")):
                add_note(q, NEGATED_NOTE)
    elif m.group("w").lower() in ("earlier", "later"):
        return  # "until the earlier of the date it closes or the 30th day": no bound on either
    else:
        q.op = "<=" if low else ">="
        q.cmp = f"the {m.group('w').lower()} of ..."
    add_note(q, f"a term of 'the {m.group('w').lower()} of': the result is at {'most' if low else 'least'} this figure"
             if m.group("w").lower() not in ("earlier", "later") and not (pre and pre[1] and pre[1] != "=") else f"a term of 'the {m.group('w').lower()} of'")


def _core_of(words):
    m = PRE.search(DATE_OF.sub("", words) + " ")
    return m.group("core").lower() if m else "more than"


ITEM = re.compile(r"(?:\([^)\n]{1,6}\) ?)+")
AGE_LEFT = re.compile(r"\b(?:ages?|aged) (?:of )?$", re.I)
CLOCK = re.compile(r" ?(?:a\.m\.|p\.m\.|o'clock|:\d\d)")
CODE_NUMBER = re.compile(r"\b[Cc]odes? (?:between )?(?:\d+ (?:and|to|through|or) )?$")


POP_AFTER = re.compile(rf"(?: or (?:more|less|fewer))?(?:,?(?: and| but| or)? (?:nor|not) more than "
                       rf"(?:{WORDNUM}(?:[ ,]+(?:and )?{WORDNUM})*(?: \([\d,]+\))?|[\d,]+))? population\b"
                       r"(?! (?:of|density|growth|estimates?|projections?|center|served)\b)", re.I)


def bare_number(text, m, value, s, e, ls, force):
    """A number with no unit after it: an age, a population, a fraction, a count, or nothing."""
    if CLOCK.match(text, e):
        return None, None
    left = text[max(ls, s - 90):s]
    if force and force[0] == s:
        q = Q(force[1], value, force[2], s, e)
        q.cmp, q.op = force[3], force[4]
        add_note(q, force[5])
        return q, None
    is_frac = bool(m.group("fw") or m.group("d_fraconly"))
    if CODE_NUMBER.search(left):
        return None, None  # "a standard industrial classification code between 20 and 39"
    if AGE_LEFT.search(left) or re.match(r" or (?:older|younger)\b", text[e:e + 12]):
        q = Q("age", value, "years", s, e)
        finish(q, text, ls)
        if AGE_LEFT.search(left) and not q.cmp:
            q.start = s - len(AGE_LEFT.search(left).group(0))
            pre = pre_comparator(text, ls, q.start, "age")  # "before age 65"
            if pre and not q.op:
                q.cmp, q.op, q.start = pre[0], pre[1], pre[2]
        return q, None
    age = pre_comparator(text, ls, s, "age")
    if age and CORES[_core_of(age[0])][1] == "A" and not is_frac:
        q = Q("age", value, "years", s, e)
        finish(q, text, ls)
        return q, None
    klass = "fraction" if is_frac else "count"
    pre = pre_comparator(text, ls, s, klass)
    if pre and _core_of(pre[0]) == "between" and not BETWEEN_AND.match(text, e):
        pre = None  # "between two adjacent lots"
    cstart = pre[2] if pre else s
    pop = POPULATION.search(text[max(ls, cstart - 130):cstart])
    if not pop and pre:  # "may not hold more than an average daily population of 500"
        pop = POPULATION.search(text[max(ls, s - 130):s])
        if pop:
            cstart = s
    # "not less than 3,850 and not more than 3,900 population": the noun follows the figure
    after_pop = not pop and value >= 100 and value.denominator == 1 and (pre or POST.match(text, e)) \
        and POP_AFTER.match(text, e)
    if not pop and MARK.match(text, ls) and re.fullmatch(r"(?:\([^)\n]{1,6}\) ?)+", text[ls:cstart]):
        # the number opens its paragraph: "a county with a population of:" may be the line above
        up = text[:ls].rstrip(" \n")
        up = up[up.rfind("\n") + 1:]
        if re.search(r"\bpopulations? of:$", up) or re.search(r"\bpopulations? of:$", line_above(text, ls)):
            pop = re.match("", "")
    if (pop or after_pop) and not is_frac:
        q = Q("population", value, "", s, e)
        finish(q, text, ls)
        if pop:
            q.start = min(q.start, cstart - len(pop.group(0)))
        rng = re.match(r" (to|through) ", text[q.end:q.end + 9])
        nxt = NUM.match(text, q.end + rng.end()) if rng and not q.op else None
        if nxt and not nxt.group("dollar") and not match_unit(text, nxt.end()):
            # "a population of 350,001 to 449,999": whole numbers, both ends in the bracket
            q.cmp, q.op = f"X {rng.group(1)} Y", ">="
            add_note(q, f"low end of 'X {rng.group(1)} Y'")
            return q, (nxt.start(), "population", "", f"X {rng.group(1)} Y", "<=", f"high end of 'X {rng.group(1)} Y'")
        return q, None
    # the unit printed once, after the second number: "not less than two nor more than 10 years"
    el = ELIDED.match(text, e)
    if el and not is_frac:
        nxt = NUM.match(text, el.end())
        um = match_unit(text, nxt.end()) if nxt else None
        conj = el.group("c").lower()
        if nxt and um and um[0] == "years" and calendar_year(m, value) and nxt.group("d_main") \
                and calendar_year(nxt, num_value(nxt)[0]):
            return None, None  # "the 2015 through 2025 tax years"
        if nxt and (um or nxt.group("dollar")) and (pre or conj in ("to", "through")):
            kind, unit = (um[0], um[1]) if um else ("money", "dollars")
            if conj in ("to", "through") and not pre and REFWORD.search(left):
                return None, None
            q = Q(kind, value, unit, s, e)
            finish(q, text, ls)
            add_note(q, "unit printed after the next number")
            return q, None
    post = POST.match(text, e)
    if not pre and not post and not (is_frac and re.match(r" of (?!(?:one|1|a) percent)", text[e:e + 16])):
        return None, None
    if not pre and REFWORD.search(left):
        return None, None
    q = Q(klass, value, "", s, e)
    finish(q, text, ls)
    if pre and pre[0].lower().startswith("between") and not is_frac and text[q.end:q.end + 5] == " and ":
        nxt = NUM.match(text, q.end + 5)
        if nxt and not match_unit(text, nxt.end()) and not nxt.group("dollar"):
            return q, (nxt.start(), "count", "", "between ... and", "<=", "")
    u = COUNT_UNIT.match(text, q.end)
    if u and u.group(1) not in STOP:
        words = [u.group(1)] + ([u.group(2)] if u.group(2) and u.group(2) not in STOP | AFTER_NOUN else [])
        q.unit = " ".join(words)
        q.end = u.start(1) + len(q.unit)
    return q, None


def line_above(text, ls):
    """The nearest line above that is indented less than the line `ls` stands on: its lead-in."""
    b = text.rfind("\n", 0, ls) + 1
    indent = len(text[b:ls]) - len(text[b:ls].lstrip(" "))
    while b > 0 and indent:
        pb = text.rfind("\n", 0, b - 1) + 1
        line = text[pb:b - 1]
        if line.strip() and len(line) - len(line.lstrip(" ")) < indent:
            return line.rstrip()
        b = pb
    return ""


BETWEEN_AND = re.compile(r"[^.;:\n]{0,60}? and (?=\$?\d|[a-z])")
CONJ = re.compile(r",? (?:and|but)(?: (?:is|are|was|not|that is|that are))? $")
OR = re.compile(r",? (?:or|nor) $")


def carry_list(qs, text):
    """Three amounts under one comparator: each is the next one's measure, "$100 a year, $50 a term, or ..."."""
    money = [q for q in qs if q.kind == "money"]
    for a, b in zip(money, money[1:]):
        if a.op not in ("<=", ">=") or b.cmp or b.op or "term of" in a.note \
                or not (CAP.search(a.cmp) or "carried" in a.note):
            continue
        gap = LIST_GAP.fullmatch(text[a.end:b.start])
        # the next figure is measured as one of those before it: "$35 per student for each semester or $17.50 for each term"
        measure = re.match(r" (for each|per|an?|each)\b", text[b.end:b.end + 12], re.I)
        same = bool(gap) and bool(re.match(" " + gap.group("p") + r"\b", text[b.end:b.end + 6], re.I)
                                  or measure and re.search(" " + measure.group(1) + r"\b", text[a.end:b.start], re.I))
        held = MEASURE.search(text[a.start:a.end])
        if not same and held and HELD_GAP.fullmatch(text[a.end:b.start]):
            same = re.search(" " + held.group("p") + " ", text[b.start:b.end + 12], re.I)
        if same:
            b.op = a.op
            add_note(b, f"'{a.cmp}' carried down a list" if a.cmp else "carried down a list")
            if negated(a):
                add_note(b, NEGATED_NOTE)


OR_DAY = re.compile(r",? or (?:(?:on )?the )?$", re.I)
FIRST_DATE = re.compile(r"\bthe (?:date|day)\b(?:(?!,? or )[^.;:\n]){0,160}?,? or (?:(?:on )?the )?$", re.I)


def or_day(qs, text, line_of):
    """"not later than the date the affidavit is filed or the 10th day after ...": the comparator before the first
    alternative bounds the day that is the second."""
    for i, q in enumerate(qs):
        if q.op or q.cmp or q.klass != "ordinal":
            continue
        ls = line_of(q.num)[0]
        left = text[max(ls, q.start - 260):q.start]
        if not OR_DAY.search(left):
            continue
        p = qs[i - 1] if i else None
        if p and p.klass == "ordinal" and p.kind == q.kind and p.op in ("<=", "<", ">=", ">") and p.cmp \
                and p.num >= ls and q.start - p.end <= 200 and not re.search(r"[.;:] |\n", text[p.end:q.start]):
            q.op, words = p.op, p.cmp
            neg_here = negated(p)
        else:
            m = FIRST_DATE.search(left)
            at = q.start - (len(left) - m.start()) if m else 0
            pre = pre_comparator(text, ls, at, "ordinal") if m else None
            if not pre or pre[1] not in ("<=", "<", ">=", ">"):
                continue
            q.op, words = pre[1], pre[0]
            neg = NEGATED.search(text[max(ls, pre[2] - 90):pre[2]])
            neg_here = reaches(neg) and not PRE.search(words + " ").group("neg")
        add_note(q, f"'{words}' carried across 'or'")
        if neg_here:
            add_note(q, NEGATED_NOTE)


BY_GAP = re.compile(r"(?: (?:wide|long|high|tall|in width|in length))? by ")


def across_by(qs, text):
    """"at least 11 inches by 17 inches": the comparator bounds each dimension."""
    for a, b in zip(qs, qs[1:]):
        if a.kind == b.kind == "distance" and a.op in (">=", "<=", ">", "<") and not b.cmp and not b.op \
                and BY_GAP.fullmatch(text[a.end:b.start]):
            b.op = a.op
            add_note(b, f"'{a.cmp}' carried across 'by'" if a.cmp else "carried across 'by'")
            if negated(a):
                add_note(b, NEGATED_NOTE)


WHICHEVER = re.compile(r",? whichever (?:(?:amount|sum|figure|number) )?(?:is )?(?:the )?"
                       r"(?P<w>greater|greatest|more|larger|higher|lesser|less|least|smaller|lower)\b(?! than)", re.I)
CLAUSE_BREAK = re.compile(r"[.;:] |\n")
CAPPED = re.compile(r"exceed|\b(?:more|less|greater|fewer) than\b|\bat least\b|\bmaximum\b|\bminimum\b|\blimit|"
                    r"\bup to\b|\bin excess of\b", re.I)


def either_way(qs, text):
    """"a fee of $20 or an amount set by the commission, whichever amount is more": each figure is a term of
    the alternatives, so the result is at least (or at most) it. Under a cap or floor already stated for the
    whole, the other terms take that comparator."""
    for m in WHICHEVER.finditer(text):
        low = m.group("w").lower() in ("lesser", "less", "least", "smaller", "lower")
        starts = [b.end() for b in CLAUSE_BREAK.finditer(text, max(0, m.start() - 600), m.start())]
        start = starts[-1] if starts else max(0, m.start() - 600)
        clause = text[start:m.start()]
        if re.search(r"\b(?:sum of|total of|plus|in addition)\b| the (?:greater|lesser|lower|higher) of ", clause):
            continue
        terms, at = [], start
        for part in re.split(r"(,? or )", clause):
            here = [q for q in qs if q.kind in ("money", "percent") and at <= q.num < at + len(part)]
            # a later alternative has to open with its figure: "or an amount ... at the rate of one percent"
            # defines an amount and is not itself one of the two
            lead_words = text[at:here[0].num] if len(here) == 1 else ""
            if len(here) == 1 and (at == start or len(lead_words) <= 35 and "rate" not in lead_words):
                terms.append(here[0])
            at += len(part)
        if not terms or " or " not in clause:
            continue
        # "for the year of the application, or for the year 2012": the choice is between occasions, not figures
        if re.match(r"(?:for|in|during|as of|at the time)\b", re.split(r",? or ", clause)[-1]):
            continue
        stated = next((q for q in terms if q.op and q.cmp and "term of" not in q.note and q.op != "="), None)
        above = text[max(0, start - 600):start]
        lead = " ".join(ln for ln in above.split("\n") if ln.rstrip().endswith(":"))
        for q in terms:
            if "term of" in q.note or q.op and q.op != "=" or TERM_GOES_ON.match(text, q.end):
                continue
            if stated:
                q.op = stated.op
                add_note(q, f"'{stated.cmp}' carried across 'or'")
            elif not CAPPED.search(clause) and not CAPPED.search(lead):
                q.op = "<=" if low else ">="
                add_note(q, f"a term of 'whichever is {m.group('w').lower()}': the result is at "
                            f"{'most' if low else 'least'} this figure")


def family(q):
    if q.kind in TIME:
        return "time"
    return q.kind


PARALLEL = re.compile(r" (?P<p>during|in|for|per|on|within|at|from|each|every|a|an) [^,.;:()\n]{0,70} (?P<c>and|or) ", re.I)
# the words between two figures of a list: "$8 a semester or 12-week summer session, "
LIST_GAP = re.compile(r" (?P<p>a|an|per|for|each) [^.;:()\n$]{0,70}?(?:, (?:(?:or|and) )?| (?:or|and) )")
# the same list where the quote already holds the measure: "$50 for each day, $100 for each day after notice"
MEASURE = re.compile(r" (?P<p>a|an|per|for each) (?=[a-z])", re.I)
HELD_GAP = re.compile(r"(?: after [a-z]+)?, (?:(?:or|and) )?")
CAP = re.compile(r"\bexceed|\bmore than\b|\bless than\b|\bat least\b", re.I)
# "the later of the 10th day after A or the 30th day after B": the words between two terms
NEXT_TERM = re.compile(r"[^.;:()\n]{0,90}?,? or (?:the )?")


def pair_up(qs, text):
    """What two neighbouring quantities say together: between X and Y, a carried "not", a shared unit."""
    for a, b in zip(qs, qs[1:]):
        if "\n" in text[a.end:b.start] or b.start < a.end:
            continue
        gap = text[a.end:b.start]
        if a.cmp.lower().startswith("between"):
            if gap in (" and ", ", and ") and not b.cmp and family(a) == family(b):
                b.cmp, b.op = "between ... and", "<="
                add_note(a, "between: the text does not say whether the ends are included")
                add_note(b, "between: the text does not say whether the ends are included")
            else:
                a.cmp, a.op, a.start = "", "", a.num  # "between 10 feet of pipe and the wall": no second figure
        elif gap in (" to ", " through ") and not b.cmp and family(a) == family(b) and a.kind != "date":
            add_note(a, f"low end of 'X{gap}Y'")
            add_note(b, f"high end of 'X{gap}Y'")
        # "not more than 20 years or less than 2 years": the "not" governs both
        if OR.fullmatch(gap) and family(a) == family(b) and b.cmp and a.cmp:
            ma, mb = PRE.search(CLOCK_ON.sub(" ", a.cmp + " ")), PRE.search(CLOCK_ON.sub(" ", b.cmp + " "))
            if ma and mb and ma.group("neg") and not mb.group("neg"):
                da, db = CORES[ma.group("core").lower()][0], CORES[mb.group("core").lower()][0]
                if da and db and da[0] != db[0] and CORES[mb.group("core").lower()][1] in "MTA":
                    b.op = FLIP[db]
                    add_note(b, f"'{ma.group('neg').lower()}' carried from '{a.cmp}'")
        of = re.search(r"the (?:greater|lesser|lower|higher|earlier|later) of", a.note)
        if of and not b.cmp and not b.op and a.op and (re.fullmatch(r",? (?:or|nor) (?:the )?", gap) or (
                a.anchor and a.anchor == b.anchor and family(a) == family(b) and NEXT_TERM.fullmatch(gap))):
            b.op = a.op
            add_note(b, f"second figure of '{a.cmp}'")
            if negated(a):
                add_note(b, NEGATED_NOTE)
        if OR.fullmatch(gap) and negated(a) and b.op and not negated(b) \
                and "carried" not in b.note:
            add_note(b, NEGATED_NOTE)
        if gap == " or " and a.kind == b.kind and a.kind in ("distance", "weight", "volume", "area") \
                and a.unit != b.unit and a.op and a.cmp and not b.cmp and not b.op:
            # "at least 7.6 centimeters or three inches": one measure in two units
            b.op = a.op
            add_note(b, f"the same measure in another unit: '{a.cmp}' carried")
            if negated(a):
                add_note(b, NEGATED_NOTE)
        par = PARALLEL.fullmatch(gap)
        if par and a.kind == b.kind and a.unit == b.unit and a.op and a.cmp and not b.cmp and not b.op \
                and a.kind != "date" and ("lead-in" not in a.note or par.group("c").lower() == "or") \
                and "term of" not in a.note \
                and re.match(" " + re.escape(par.group("p")) + r"\b", text[b.end:b.end + 20], re.I):
            b.op = a.op
            add_note(b, f"'{a.cmp}' carried across '{par.group('c').lower()}'")
            if negated(a):
                add_note(b, NEGATED_NOTE)
        if a.cmp and a.op and not b.cmp and not b.op and family(a) == family(b) == "time" and a.anchor \
                and a.anchor == b.anchor and a.anchor != "of" and "lead-in" not in a.note and "term of" not in a.note \
                and re.fullmatch(r"[^.;:()\n]{0,80}?,? or ", gap):
            # "within three years after dishonor of the draft or 10 years after the date of the draft"
            b.op = a.op
            add_note(b, f"'{a.cmp}' carried across 'or'")
            if negated(a):
                add_note(b, NEGATED_NOTE)
        if a.cmp and a.op and not b.cmp and not b.op and family(a) == family(b) and a.kind != "date" \
                and INLINE_FIRST.search(text[a.start:a.num]) and ENUM_NEXT.fullmatch(gap):
            # "within (i) one hour after that time, or (ii) one hour after the opening"
            b.op = a.op
            add_note(b, f"'{a.cmp}' carried to the second numbered figure")
            if negated(a):
                add_note(b, NEGATED_NOTE)
        if gap in (" or ", ", or ") and a.kind == "money" and b.kind == "percent" and a.op and a.cmp and not b.cmp \
                and not b.op and text[b.end:b.end + 4] == " of " and "lead-in" not in a.note and "term of" not in a.note:
            # "in an amount not less than $1 million or 10 percent of the amount contributed"
            b.op = a.op
            add_note(b, f"'{a.cmp}' carried across 'or'")
            if negated(a):
                add_note(b, NEGATED_NOTE)
        if a.kind in TIME and a.kind == b.kind and a.unit == b.unit and not a.anchor and b.anchor in ("after", "before") \
                and a.op and b.op and b.cmp and "of month" not in a.unit and re.fullmatch(r",? (?:(?:or|and|nor|but) )?", gap) \
                and (gap.strip(" ,") or re.match(r"(?:or|nor|and|but)\b", b.cmp, re.I)):
            # "not earlier than the 10th day or later than the 30th day after the date": both days are counted from it
            a.anchor = b.anchor
        joined = CONJ.fullmatch(gap) or OR.fullmatch(gap) or (
            gap in (" ", ", ") and re.match(r"(?:nor|or|and|but) ", b.cmp, re.I))
        if a.kind == "population" and b.kind == "count" and joined and b.cmp \
                and (not b.unit or b.value >= 1000 or b.unit.startswith("inhabitants")):
            b.kind = b.klass = "population"
            keep = "inhabitants" if b.unit.startswith("inhabitants") else ""
            if b.unit != keep and text[b.end - len(b.unit):b.end] == b.unit:
                # "nor more than 13,938 according to the last preceding Federal Census"
                b.end -= len(b.unit) - len(keep) + (0 if keep else 1)
                b.unit = keep


# ---------------------------------------------------------------- reports

def as_number(q):
    if q.kind == "date":
        return int(q.value.replace("-", ""))
    return q.value


def bound(q):
    """A quantity as a bound on a line: (side, value, strict), or None when it is not one.
    For times, "before" an event is the negative side, and a size ("at least 10 days before")
    turns round there."""
    op = q.op
    if op not in ("<", "<=", ">", ">="):
        return None
    if q.kind == "date":
        v = datetime.date.fromisoformat(q.value).toordinal()
        return ("lo", v + (op == ">"), False) if op[0] == ">" else ("hi", v - (op == "<"), False)
    v = as_number(q)
    if q.kind == "population" and v.denominator == 1:
        # whole numbers: "more than 5,000" is "5,001 or more"
        return ("lo", v + (op == ">"), False) if op[0] == ">" else ("hi", v - (op == "<"), False)
    if q.kind in TIME:
        v = v * TIME[q.kind]
        if q.anchor == "before":
            v = -v
            core = CORES.get(_core_of(q.cmp), ("", "M"))[1] if q.cmp and not q.cmp.startswith("or ") else "M"
            if core in "MWA" or q.cmp.startswith("or ") or " ... or " in q.cmp:
                op = {"<": ">", "<=": ">=", ">": "<", ">=": "<="}[op]
    return ("lo" if op[0] == ">" else "hi"), v, len(op) == 1


def same_measure(a, b):
    if a.kind == "date" or b.kind == "date":
        return a.kind == b.kind
    if family(a) != family(b):
        return False
    if family(a) == "time":
        ord_a, ord_b = a.klass == "ordinal", b.klass == "ordinal"
        if ord_a != ord_b or "of month" in a.unit + b.unit or "anniversary" in a.unit + b.unit:
            return a.unit == b.unit
        return True
    return a.unit == b.unit or a.kind in ("money", "population", "percent")


def ranges_of(qs, text):
    """Pairs joined by "and"/"but" (or a carried "not ... or ...") that bound one measure from both sides."""
    out = []
    for a, b in zip(qs, qs[1:]):
        if "\n" in text[a.end:b.start] or b.start < a.end:
            continue
        gap = text[a.end:b.start]
        joined = CONJ.fullmatch(gap) or (OR.fullmatch(gap) and "carried" in b.note) or \
            (gap == " and " and b.cmp == "between ... and")
        if not joined or not same_measure(a, b) or "additional" in a.note + b.note:
            continue
        if family(a) == "time":
            if not a.anchor and b.anchor in ("after", "before"):
                anchor_a = b.anchor  # "the 60th day or later than the 30th day before the election"
            else:
                anchor_a = a.anchor
            if {anchor_a, b.anchor} - {"after", "before"} and anchor_a != b.anchor:
                continue
            if anchor_a != b.anchor:
                continue  # one counts from an event and the other back from another
            saved, a.anchor = a.anchor, anchor_a
            ba, bb = bound(a), bound(b)
            a.anchor = saved
        else:
            ba, bb = bound(a), bound(b)
        if not ba or not bb or ba[0] == bb[0]:
            continue
        lo, hi = (ba, bb) if ba[0] == "lo" else (bb, ba)
        out.append((a, b, lo, hi))
    return out


def empty(lo, hi):
    return hi[1] < lo[1] or (hi[1] == lo[1] and (lo[2] or hi[2]))


def relation(ops):
    s = set(ops)
    if s <= {"<", ">="} or s <= {">", "<="}:
        return "complementary"       # the figure belongs to exactly one side
    if s == {"<", ">"}:
        return "gap at the figure"   # neither side takes the figure itself
    if s == {"<=", ">="}:
        return "both sides include the figure"
    if s <= {"<", "<="} or s <= {">", ">="}:
        return "same side, inclusive and exclusive"
    return "mixed"


# ---------------------------------------------------------------- definitions

SCOPE = (r"definition|code|title|subtitle|chapter|subchapter|part|subpart|article|section|subsection|subdivision|paragraph|"
         r"division|act|compact|constitution|rule")
LEAD = re.compile(rf"\b(?:in|as used in|for (?:the )?purposes? of(?: \w+)?|when used in) "
                  rf"(?:(?:subsections?|subdivisions?|sections?|paragraphs?) [\d(][^.;:\n]{{0,50}}? and (?:in )?)?"
                  rf"this ({SCOPE})\b", re.I)
VERBS = (r"means|mean|includes|include|has the meaning|have the meanings?|has the same meaning|"
         r"have the same meanings?|does not include|do not include|refers to|refer to|is defined|shall mean|"
         r"shall include|shall have the meaning")
ENTRY = re.compile(
    r'(?:(?<=^)|(?<=[.;:,] )|(?<=\) ))(?:[Tt]he (?:terms?|words?|phrases?) )?'
    r'(?P<terms>"[^"\n]{1,140}"(?:(?:,|,? or|,? and|(?<=,")) "[^"\n]{1,140}"){0,9})'
    rf',? (?:(?:as|when) used in this (?P<after>{SCOPE}),? )?(?P<verb>{VERBS})\b', re.M)
NAMED = re.compile(r"\b(?i:in|as used in|for (?:the )?purposes? of|when used in) ((?i:(?:sub)?sections?|"
                   r"subdivisions?|paragraphs?|subparagraphs?|(?:sub)?chapters?|articles?|titles?|subtitles?)) "
                   r"(?=[\d(A-Z])([^,:\"\n]{1,80}(?:, (?:(?:and|or|through) )?[\d(][^,:\"\n]{0,40}){0,12})[,:]? ?$")
PURPOSE = re.compile(r"\b[Ff]or (?:the )?purposes? of (?P<what>[^\"\n]{3,220}?),? ?$")
PURPOSE_UNIT = re.compile(r"((?i:(?:sub)?sections?|subdivisions?|paragraphs?|subparagraphs?|(?:sub)?chapters?|articles?|"
                          r"titles?|subtitles?)) [\d(][\w().-]*(?:,? (?:(?:and|or|through|to) )?[\d(][\w().-]*)*$")
SENTENCE = re.compile(r"(?<!\bNo)(?<!\bSec)(?<!\bArt)(?<!\bCh)(?<!\bLeg)(?<!U\.S\.C)(?<!C\.F\.R)(?<!R\.S)(?<!C\.S)"
                      r"(?<!\bInc)(?<!\bCo)(?<!\bCorp)(?<!\bSt)(?<!\bv)(?<!\b[A-Z])\. (?=[A-Z(])")
NEXT_OF_TERM = re.compile(r'(?:The terms?|The definition|"|It |Each term|Those terms|That term|Such term|'
                          r'If [^.;:\n]{1,90}?, (?:the|that) term )')
APPLIES = re.compile(r"\b[Ww]ith respect to [^,.;\"\n]{1,90}? to which this (?P<unit>subsection|section|chapter|subchapter) "
                     r"applies, (?:the term )?$")


def goes_on(terms):
    """A sentence that carries the definition of these terms further: "The costs may include:", "An interest
    in a limited partnership is considered a security"."""
    words = "|".join(re.escape(t.strip(" ,")) for t in terms)
    heads = "|".join(re.escape(t.strip(" ,").split()[-1]) for t in terms if t.strip(" ,"))
    if not words or not heads:
        return re.compile(r"(?!)")
    return re.compile(rf"(?:The (?:{heads}) (?:may |also |does not |do not )?includes?\b|"
                      rf"[^.;:\n]{{1,120}}? (?:is|are) (?:not )?(?:considered|deemed)(?: to be)?(?: an?)? (?:{words})\b)", re.I)


LINE_START = re.compile(r"(?:(?:\([^)\n]{1,6}\)|[A-Z]{1,2}\.|\d{1,3}\.) ?)*$")
NAMED_COMPACT = re.compile(r"\b[Ii]n the (?:[A-Z][\w'-]* ){1,8}(?:Compact|Agreement), the following (?:words|terms)\b[^.:]*")
POINTER = re.compile(r"^(?:has|have|shall have) the (?:same )?meanings? (?:assigned|given|ascribed|provided|prescribed|"
                     r"defined|set (?:out|forth)|described|stated|as)?\b[^.]*", re.I)


def norm_term(t):
    return re.sub(r"\s+", " ", t.strip(" \"',.").lower())


def norm_def(d):
    d = re.sub(r"[^a-z0-9 ]+", " ", d.lower())
    return re.sub(r"\s+", " ", d).strip()


ASSIGNED = re.compile(rf"\bmeanings? (?:assigned|given|ascribed) (?:to (?:them|it) )?(?:by|in) this ({SCOPE})\b", re.I)
ITEM_TERM = re.compile(r'(?:\([^)\n]{1,6}\) ?)+(?:[Tt]he (?:terms?|words?|phrases?) )?"')


def scope_above(text, paras, i, entry_lines):
    """The lead-in an entry sits under: "In this chapter:" on a line above it, at a lesser indent, or at
    the same indent when only other entries stand between."""
    level, broken = paras[i][1], False
    purpose = None  # "For purposes of the application of Sections ... under this section:", if nothing names a unit
    for p in range(i - 1, -1, -1):
        ind = paras[p][1]
        if ind > level:
            continue
        up = text[paras[p][0]:paras[p][3]]
        cm = NAMED_COMPACT.search(up)
        if cm:
            return "compact", cm.group(0).strip()
        colon = up.rstrip().endswith(":") or (p == 0 and up.rstrip().endswith(","))
        if p in entry_lines or ITEM_TERM.match(up):
            if ind < level:
                level, broken = ind, False
            continue  # another entry: its words define its own term
        if not colon and p > 0 and not MARK.match(up.lstrip()) and not HEAD.match(up):
            if ind == level:
                broken = True
            continue  # running text set flush left, closing the entry above: not what this entry sits under
        if ind < level or (colon and not broken):
            tail = up[up.rfind(". ", 0, len(up) - 2) + 1:] if colon else up
            lm = list(LEAD.finditer(tail)) or (list(ASSIGNED.finditer(tail)) if colon else [])
            if lm:
                return lm[-1].group(1).lower(), tail.strip()
            nm = NAMED.search(tail.rstrip()) if colon else None
            if nm:
                return nm.group(1).lower().rstrip("s"), tail.strip()
            if colon and not purpose and PURPOSE.search(tail.rstrip(" :")):
                purpose = tail.strip()
        if ind == level:
            broken = True
            continue
        if not paras[p][2] and p > 0:
            continue  # a line of running text set flush left, not what this entry sits under
        level, broken = ind, False
    return ("purpose", purpose) if purpose else ("", "")


def section_definitions(text, heading):
    start = body_start(text, heading)
    paras = paragraphs(text, start)
    rows = []
    entry_lines = set()
    for i, (at, indent, path, end, inner, deep) in enumerate(paras):
        m = ENTRY.search(text[at:end])
        if m and LINE_START.fullmatch(text[at:at + m.start()]):
            entry_lines.add(i)
    for i, (at, indent, path, end, inner, deep) in enumerate(paras):
        line = text[at:end]
        ms = list(ENTRY.finditer(line))
        if not ms:
            continue
        # the block this line heads: the lines below it that are indented further
        j = i + 1
        while j < len(paras) and paras[j][1] > deep:
            j += 1
        block_end = paras[j - 1][3] if j > i + 1 else end
        opens = LINE_START.fullmatch(line[:ms[0].start()]) is not None
        first = {norm_term(t) for t in re.findall(r'"([^"\n]{1,140})"', ms[0].group("terms"))}
        said = {}  # the scope each term of this line was given
        for k, m in enumerate(ms):
            if k and opens and {norm_term(t) for t in re.findall(r'"([^"\n]{1,140})"', m.group("terms"))} <= first:
                continue  # "X" means A, except that for a large city "X" means B: one entry, already whole
            stop = at + ms[k + 1].start() if k + 1 < len(ms) else block_end
            if LINE_START.fullmatch(line[:m.start()]):
                stop = block_end  # the entry the paragraph opens with: a term defined inside it does not end it
            body = text[at + m.start("verb"):stop]
            more = goes_on(re.findall(r'"([^"\n]{1,140})"', m.group("terms")))
            if not LINE_START.fullmatch(line[:m.start()]):
                # a definition given in running text ends with its sentence, and with "The term includes ..."
                # after it, not with the rule the subsection goes on to state
                for e in SENTENCE.finditer(body, 0, at + len(line) - (at + m.start("verb"))):
                    if not (NEXT_OF_TERM.match(body, e.end()) or more.match(body, e.end())):
                        body = body[:e.end()]
                        break
            if k + 1 < len(ms):
                tail = body.rfind(". ") + 2
                if tail > 1 and (LEAD.match(body[tail:].strip()) or NAMED.match(body[tail:])):
                    body = body[:tail]  # "... after that date. In this subsection, " opens the next entry
            # scope: the lead-in on this line before the term, else the nearest line above that this one sits under
            scope, lead_text = "", ""
            sentence = max(line.rfind(". ", 0, m.start()), line.rfind("; ", 0, m.start())) + 1
            leads = list(LEAD.finditer(line, sentence, m.start()))  # only the sentence the term stands in
            named = NAMED.search(line[sentence:m.start()])
            if m.group("after"):  # '"certificates," as used in this section, includes'
                scope = m.group("after").lower()
                lead_text = f"as used in this {scope}"
            elif named and not (leads and leads[-1].start() > sentence + named.start()):
                # "In Subsection (c)(2), "contractual relationship" includes ..."
                scope = named.group(1).lower().rstrip("s")
                lead_text = named.group(0).strip(" ,")
            elif leads:
                scope = leads[-1].group(1).lower()
                lead_text = line[leads[-1].start():m.start()].strip(" ,")
            elif APPLIES.search(line[sentence:m.start()]):
                # "With respect to a corporation to which this subsection applies, the term "X" includes"
                found = APPLIES.search(line[sentence:m.start()])
                scope = found.group("unit").lower()
                lead_text = found.group(0).strip(" ,")
            else:
                purpose = PURPOSE.search(line[sentence:m.start()])
                if purpose:
                    unit = PURPOSE_UNIT.fullmatch(purpose.group("what"))  # "For the purpose of Subsections (a), (b), and (c),"
                    scope = unit.group(1).lower().rstrip("s") if unit else "purpose"
                    lead_text = purpose.group(0).strip(" ,")
                else:
                    scope, lead_text = scope_above(text, paras, i, entry_lines)
            definition = " ".join(body.split())
            key_ = m.group("terms").lower()
            if not scope:  # 'In this section, "newspaper" means ... . "Newspaper" does not include ...'
                scope, lead_text = said.get(key_.strip('"., '), ("", ""))
            else:
                said[key_.strip('"., ')] = scope, lead_text
            for term in re.findall(r'"([^"\n]{1,140})"', m.group("terms")):
                rows.append({"paragraph": inner + path, "_path": path, "_inner": inner.strip(), "term": term.strip(" ,"), "key": norm_term(term),
                             "scope": scope or "unstated", "scope_words": lead_text[:200],
                             "verb": m.group("verb").lower(), "definition": definition[:2000],
                             "offset": at + m.start("terms")})
    return rows


# ---------------------------------------------------------------- output

Q_FIELDS = ["code", "section", "paragraph", "kind", "value", "unit", "op", "comparator", "anchor", "quote",
            "offset", "note"]
LEAN_KINDS = ["money", "percent", "days", "weeks", "months", "years", "hours", "age", "distance", "area", "volume",
              "weight", "speed", "rate", "population", "count", "fraction", "date"]
LEAN_OPS = {"": "none", "<": "lt", "<=": "le", ">": "gt", ">=": "ge", "=": "eq", "!=": "ne"}


def load(root, code):
    path = root / "data" / "derived" / "text" / f"{code}.jsonl"
    with open(path) as f:
        return [json.loads(line) for line in f]


def placed(root, code, sections):
    """(chapter index, section index) of every section, as TxLaw/Gen/<CODE>.lean numbers them.
    A chapter with no sections has a place there and no line in the text file, so the chapter
    numbers are read from the generated corpus, not counted here."""
    index, n = {}, -1
    for line in open(root / "TxLaw" / "Gen" / f"{code}.lean"):
        m = re.match(r"/-- (\S+): ", line)
        if m:
            name = m.group(1)
        elif re.match(r"def c\d+ : Chapter", line):
            n += 1
            index[name] = n
    out, si, last = [], 0, None
    for s in sections:
        if s["file"] != last:
            si, last = 0, s["file"]
        out.append((index[s["file"]], si))
        si += 1
    return out


def sense(q):
    """How the number is used (TxLaw.Quantities.Sense): a place on the calendar, a position counted
    from an event, or an amount of the unit."""
    if q.kind == "date" or q.unit == "day of month":
        return "calendar"
    return "ordinal" if q.klass == "ordinal" else "amount"


def lean_flags(q):
    notes = q.note.split("; ")
    return NEGATED_NOTE in notes, IN_NOTE in notes


def write_lean(root, code, name, sections, per_section, tally):
    lstr = generate.lean_str
    place = placed(root, code, sections)
    rows = []
    for (ci, si), s, qs in zip(place, sections, per_section):
        for q, quote in qs:
            v = as_number(q)
            num, den = (v, 1) if q.kind == "date" else (v.numerator, v.denominator)
            negated, in_note = lean_flags(q)
            rows.append(f"  ⟨{ci}, {si}, {generate.key_of(s['label']):#x}, {lstr(q.para.strip())}, .{q.kind}, {num}, {den}, "
                        f"{lstr(q.unit)}, .{sense(q)}, .{LEAN_OPS[q.op]}, .{q.anchor or 'none'}, "
                        f"{str(negated).lower()}, {str(in_note).lower()}, {lstr(quote)}⟩")
            tally["op", LEAN_OPS[q.op]] += 1
            tally["sense", sense(q)] += 1
            tally["anchor", q.anchor or "none"] += 1
            tally["negated", negated] += 1
            tally["inNote", in_note] += 1
    out = ["-- Generated by tools/quantities.py from data/derived/text. Do not edit.",
           "import TxLaw.Quantities.Model", "",
           f"/-! {name} ({code}): {len(rows)} quantities in {sum(1 for qs in per_section if qs)} sections. -/", "",
           "set_option maxRecDepth 100000", "", f"namespace TxLaw.Quantities.{code}", ""]
    CH = 500
    chunks = [rows[i:i + CH] for i in range(0, len(rows), CH)] or [[]]
    for n, c in enumerate(chunks):
        out.append(f"def q{n} : List Quantity := [")
        out.append(",\n".join(c) + "]")
        out.append("")
    out.append("/-- Every quantity the parser found in this code, in the order of the text. -/")
    out.append("def all : List Quantity := " + " ++ ".join(f"q{n}" for n in range(len(chunks))))
    out += ["", f"end TxLaw.Quantities.{code}", ""]
    (root / "TxLaw" / "Quantities" / f"{code}.lean").write_text("\n".join(out))


def write_lean_check(root, codes, per_code, kinds_total, tally):
    def over(test):
        return f"total (byCode.map fun (_, qs) => {test} qs)"

    out = ["-- Generated by tools/quantities.py. Do not edit.", "import TxLaw.Corpus"]
    out += [f"import TxLaw.Quantities.{c}" for c in codes]
    out += ["", "/-! The Level 2 quantities, checked against the corpus and counted again.",
            "`#guard` runs when the file is compiled: the counts in `results/quantities/summary.json`",
            "are recomputed here from the Lean data, and every quantity is shown to sit in a section",
            "that exists, at the place the generator recorded. -/", "",
            "namespace TxLaw.Quantities.Check", "open TxLaw TxLaw.Quantities", "",
            "/-- Every code's quantities, in the order of `allCodes`. -/",
            "def byCode : List (Code × List Quantity) := [",
            ",\n".join(f"  (.{c}, {c}.all)" for c in codes) + "]", "",
            "-- each quantity names a section of its code: the key at (chapter, section) is the one recorded",
            "#guard byCode.all fun (c, qs) => qs.all (Quantity.placed (corpus c))", "",
            "-- no quantity divides by zero, a date is a day the calendar has, a day of the month is 1 to 31,",
            "-- a position counted from an event is a whole number from 1, and only a comparator is negated",
            "#guard byCode.all fun (_, qs) => qs.all Quantity.wellFormed", "",
            "-- the count for each code"]
    for c in codes:
        out.append(f"#guard {c}.all.length == {sum(per_code[c].values())}")
    out += ["", "-- the count for each kind, over every code"]
    for k in LEAN_KINDS:
        out.append(f"#guard {over(f'countKind .{k}')} == {kinds_total.get(k, 0)}")
    out += ["", "-- the count for each comparator"]
    for o in sorted(LEAN_OPS.values()):
        out.append(f"#guard {over(f'countOp .{o}')} == {tally['op', o]}")
    out += ["", "-- how the number is used, and the event it is measured from"]
    for x in ("amount", "ordinal", "calendar"):
        out.append(f"#guard {over(f'countIf (·.sense == .{x})')} == {tally['sense', x]}")
    for x in ("none", "after", "before", "of"):
        out.append(f"#guard {over(f'countIf (·.anchor == .{x})')} == {tally['anchor', x]}")
    out += ["", "-- clauses negated before the comparator, and quantities in notes on a repeal or amendment",
            f"#guard {over('countIf (·.negated)')} == {tally['negated', True]}",
            f"#guard {over('countIf (·.inNote)')} == {tally['inNote', True]}",
            "", f"#guard {over('List.length')} == {sum(kinds_total.values())}", "",
            "end TxLaw.Quantities.Check", ""]
    (root / "TxLaw" / "Quantities" / "Check.lean").write_text("\n".join(out))
    (root / "TxLaw" / "Quantities.lean").write_text(
        "-- Generated by tools/quantities.py. Do not edit.\nimport TxLaw.Quantities.Check\n")


def main(root, lean_codes=None):
    res = root / "results" / "quantities"
    res.mkdir(parents=True, exist_ok=True)
    (root / "TxLaw" / "Quantities").mkdir(parents=True, exist_ok=True)
    codes = [c for c, _ in generate.CODES]
    names = dict(generate.CODES)
    per_code = {}
    kinds_total = collections.Counter()
    ops_total = collections.Counter()
    conflicts, impossible, ladders, defs = [], [], [], []
    n_ladders = 0
    sections_with = 0
    digits = collections.Counter()
    tally = collections.Counter()
    qf = open(res / "quantities.csv", "w", newline="")
    qw = csv.writer(qf)
    qw.writerow(Q_FIELDS)
    for code in codes:
        sections = load(root, code)
        per_code[code] = collections.Counter()
        per_section = []
        for s in sections:
            text = s["text"]
            qs, paras, start = section_quantities(text, s["heading"])
            keep = []
            for q in qs:
                quote = text[q.start:q.end]
                assert "\n" not in quote, (code, s["label"], quote)
                value = q.value if q.kind == "date" else show(q.value)
                qw.writerow([code, s["label"], q.para, q.kind, value, q.unit, q.op, q.cmp, q.anchor, quote,
                             q.start, q.note])
                per_code[code][q.kind] += 1
                kinds_total[q.kind] += 1
                ops_total[q.op or "none"] += 1
                keep.append((q, quote))
            per_section.append(keep)
            sections_with += bool(qs)
            # how many of the figures in the text a quantity accounts for
            spans = [(q.start, q.end) for q in qs]
            for m in re.finditer(r"(?<![\w.])\d[\d,]*(?:\.\d+)?", text[start:]):
                p = start + m.start()
                if any(a <= p < b for a, b in spans):
                    digits["in a quantity"] += 1
                elif text[p - 1:p] == "(" or REFWORD.search(text[max(0, p - 30):p]) or re.match(r"[\d,.]*[A-Za-z]", text[p:p + 12]):
                    digits["a citation, label or paragraph number"] += 1
                else:
                    digits["other"] += 1
            n_ladders += report_section(code, s, qs, text, conflicts, impossible, ladders)
            for d in section_definitions(text, s["heading"]):
                defs.append({"code": code, "chapter": s["chapter"], "file": s["file"], "section": s["label"],
                             "heading": s["heading"], "_rec": id(s), **d})
        if lean_codes is None or code in lean_codes:
            write_lean(root, code, names[code], sections, per_section, tally)
    qf.close()
    lean_list = [c for c in codes if lean_codes is None or c in lean_codes]
    write_lean_check(root, lean_list, per_code, collections.Counter(
        {k: sum(per_code[c][k] for c in lean_list) for k in LEAN_KINDS}), tally)

    def dump(name, rows, fields):
        with open(res / name, "w", newline="") as f:
            w = csv.DictWriter(f, fieldnames=fields)
            w.writeheader()
            w.writerows(rows)

    dump("comparator-conflicts.csv", conflicts,
         ["code", "section", "kind", "value", "unit", "relation", "ops", "quotes", "paragraphs"])
    dump("impossible-ranges.csv", impossible,
         ["code", "section", "paragraph", "kind", "low", "high", "quote", "offset"])
    dump("ladder-faults.csv", ladders,
         ["code", "section", "kind", "unit", "fault", "at", "band_a", "band_b", "ladder"])
    clashes, dsum = definition_clashes(defs)
    dump("definitions.csv", [{k: d[k] for k in DEF_FIELDS} for d in defs], DEF_FIELDS)
    dump("definition-clashes.csv", clashes, CLASH_FIELDS)

    summary = collections.OrderedDict()
    summary["sections"] = sum(len(load(root, c)) for c in codes)
    summary["sections_with_a_quantity"] = sections_with
    summary["quantities"] = sum(kinds_total.values())
    summary["by_kind"] = dict(kinds_total.most_common())
    summary["by_comparator"] = dict(ops_total.most_common())
    summary["figures_in_the_text"] = dict(digits.most_common())
    summary["by_code"] = {c: {"quantities": sum(per_code[c].values()), **dict(per_code[c].most_common())} for c in codes}
    rel = collections.Counter(c["relation"] for c in conflicts)
    summary["candidates"] = {
        "comparator_conflicts": {"rows": len(conflicts), "sections": len({(c["code"], c["section"]) for c in conflicts}),
                                 "by_relation": dict(rel.most_common())},
        "impossible_ranges": len(impossible),
        "ladders_checked": n_ladders,
        "ladder_faults": {"rows": len(ladders), "by_fault": dict(collections.Counter(l["fault"] for l in ladders))},
    }
    summary["definitions"] = dsum
    summary["lean"] = {"codes": lean_list, "quantities": sum(sum(per_code[c].values()) for c in lean_list),
                       "by_sense": {x: tally["sense", x] for x in ("amount", "ordinal", "calendar")},
                       "by_anchor": {x: tally["anchor", x] for x in ("none", "after", "before", "of")},
                       "negated": tally["negated", True], "in_a_note": tally["inNote", True]}
    (res / "summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(json.dumps({k: v for k, v in summary.items() if k != "by_code"}, indent=2))


def report_section(code, s, qs, text, conflicts, impossible, ladders):
    label = s["label"]
    # one figure, different comparators
    by = collections.defaultdict(list)
    for q in qs:
        if q.op in ("<", "<=", ">", ">=") and q.kind not in ("count", "fraction") and "of month" not in q.unit \
                and "additional" not in q.note:
            by[(q.kind, q.value if q.kind == "date" else show(q.value), q.unit, q.anchor)].append(q)
    for (kind, value, unit, anchor), group in by.items():
        ops = sorted({q.op for q in group})
        if len(ops) < 2:
            continue
        rel = relation(ops)
        if rel == "complementary":
            continue
        seen, quotes, paras = set(), [], []
        for q in group:
            if q.op not in seen:
                seen.add(q.op)
                quotes.append(f"{q.op}  {text[q.start:q.end]}")
                paras.append(q.para)
        conflicts.append({"code": code, "section": label, "kind": kind, "value": value,
                          "unit": (unit + " " + anchor).strip(), "relation": rel, "ops": " ".join(ops),
                          "quotes": " | ".join(quotes), "paragraphs": " ".join(paras)})
    # ranges and ladders
    rs = ranges_of(qs, text)
    bands = collections.defaultdict(dict)
    checked = 0
    for a, b, lo, hi in rs:
        quote = text[a.start:b.end]
        if empty(lo, hi):
            impossible.append({"code": code, "section": label, "paragraph": a.para, "kind": a.kind,
                               "low": f"{a.op if lo is bound(a) or bound(a) == lo else b.op} {a.value if bound(a) == lo else b.value}",
                               "high": f"{b.op if bound(b) == hi else a.op} {b.value if bound(b) == hi else a.value}",
                               "quote": quote, "offset": a.start})
            continue
        if family(a) == "time" and (a.anchor or b.anchor or a.klass == "ordinal"):
            continue
        if "carried" in b.note or a.kind == "population":
            # "not more than 20 years or less than 2 years" is a punishment range, and population
            # brackets are separate classes: neither is a band of a ladder
            continue
        bands[(measure(a), inner_of(a))].setdefault((lo[1], lo[2], hi[1], hi[2]), quote)
    for (key, inner), found in bands.items():
        whole = key[0] == "date"

        def linked(x, y):
            return 0 <= y[0] - x[2] <= 2 if whole else x[2] == y[0]

        order = sorted(found)
        order = [b for b in order if any(linked(b, o) or linked(o, b) for o in order if o is not b)]
        if len(order) < 2:
            continue  # separate brackets, not a ladder
        checked += 1
        desc = "  ".join(f"{'(' if b[1] else '['}{show_bound(b[0], whole)}, {show_bound(b[2], whole)}"
                         f"{')' if b[3] else ']'}" for b in order)
        seen = set()

        def fault(kind, x, y, at):
            row = {"code": code, "section": label, "kind": key[0], "unit": key[1], "fault": kind, "at": at,
                   "band_a": found[x] if x else "", "band_b": found[y] if y else "", "ladder": desc}
            if tuple(row.values()) not in seen:
                seen.add(tuple(row.values()))
                ladders.append(row)

        for x, y in zip(order, order[1:]):
            if x[0] == y[0] or x[2] == y[2]:
                continue  # two bands from one end: two ladders in the section
            at = f"{show_bound(x[2], whole)} .. {show_bound(y[0], whole)}"
            if whole:
                d = y[0] - x[2]
                if d != 1:
                    fault("gap" if d > 2 else "gap at the boundary" if d == 2 else
                          "overlap at the boundary" if d == 0 else "overlap", x, y, at)
            elif x[2] < y[0]:
                if y[0] - x[2] == 1 and not x[3] and not y[1] and key[0] == "money":
                    fault("gap between whole dollars", x, y, at)
                else:
                    fault("gap", x, y, at)
            elif x[2] == y[0]:
                if x[3] and y[1]:
                    fault("gap at the boundary", x, y, show_bound(x[2]))
                elif not x[3] and not y[1]:
                    fault("overlap at the boundary", x, y, show_bound(x[2]))
            else:
                fault("overlap", x, y, at)
        if whole:
            continue
        # the open ends: "less than $100" below the lowest band, "$300,000 or more" above the highest
        los = {b[0]: b for b in order}
        his = {b[2]: b for b in order}
        below, above = collections.defaultdict(list), collections.defaultdict(list)
        for q in qs:
            if measure(q) != key or inner_of(q) != inner or q.op not in ("<", "<=", ">", ">=") \
                    or "carried" in q.note or q.anchor:
                continue
            if any(q is a or q is b for a, b, _, _ in rs):
                continue
            v, strict = bound(q)[1], len(q.op) == 1
            if q.op[0] == "<" and v in los and v not in his:
                below[v].append((strict, q))
            if q.op[0] == ">" and v in his and v not in los:
                above[v].append((strict, q))
        # an end is sound when some open bound takes exactly what the band leaves: "$500,000 or more" after
        # "less than $500,000", whatever else the section says about $500,000
        for v, ends in below.items():
            b = los[v]
            if not any(strict != b[1] for strict, _ in ends):
                strict, q = ends[0]
                fault("gap at the boundary" if strict else "overlap at the boundary", None, b,
                      f"{show_bound(v)}: {text[q.start:q.end]}")
        for v, ends in above.items():
            b = his[v]
            if not any(strict != b[3] for strict, _ in ends):
                strict, q = ends[0]
                fault("gap at the boundary" if strict else "overlap at the boundary", b, None,
                      f"{show_bound(v)}: {text[q.start:q.end]}")
    return checked


def inner_of(q):
    """The "Sec. 5.09 " a quantity stands under inside an article of the Civil Statutes, else ""."""
    return q.para[:q.para.index("(")] if "(" in q.para else q.para if q.para.startswith("Sec. ") else ""


def measure(q):
    f = family(q)
    if f == "time":
        return ("time", "")
    return (f, "" if f in ("money", "population", "percent", "date") else q.unit)


def show_bound(v, day=False):
    if day:
        return datetime.date.fromordinal(v).isoformat()
    return show(v) if isinstance(v, Fraction) else str(v)


DEF_FIELDS = ["code", "section", "heading", "paragraph", "term", "scope", "scope_id", "scope_words", "verb",
              "definition", "offset"]
CLASH_FIELDS = ["code", "term", "kind", "similarity", "scope", "a_section", "a_paragraph", "a_definition",
                "b_section", "b_paragraph", "b_definition"]
WIDE = ("code", "constitution")


CHAPTERS = re.compile(r"\bChapters \d+[A-Z]?(?:(?:-|,? (?:and|or|through|to) |, )\d+[A-Z]?)*")


def scope_id(d):
    k = d["scope"]
    if k in WIDE:
        return d["code"]
    many = CHAPTERS.search(d["scope_words"]) if k == "chapter" else None
    if many:
        both = f"{d['file']} and " if re.search(r"\bthis chapter\b", d["scope_words"], re.I) else f"{d['code']} "
        return both + many.group(0)
    if k == "chapter" or (k == "article" and d["code"] == "CN"):
        return d["file"]
    here = f"{d['section']} {d['_inner']}".strip()  # "6243e.2(1) Sec. 1D": a section inside an article
    if NAMED_COMPACT.search(d["scope_words"]):
        return d["section"]
    if d["scope_words"] and not LEAD.search(d["scope_words"]):
        return f"{here} {d['scope_words']}"  # a unit the text names: "In Subsection (c)(2)"
    if k == "definition":
        return f"{here}{d['_path']}"
    if k == "subsection":
        top = re.match(r"\([^)]*\)", d["_path"])
        return f"{here}{top.group(0) if top else ''}"
    if k == "section":
        return here
    # a title, subtitle, subchapter or part is not marked in the derived text, so such a term is
    # compared only with the others its own section defines
    return d["section"]


def definition_clashes(defs):
    for d in defs:
        d["scope_id"] = scope_id(d)
        d["_n"] = norm_def(d["definition"])
        d["_ptr"] = bool(POINTER.match(d["definition"]))
    groups = collections.defaultdict(list)
    for d in defs:
        groups[(d["code"], d["scope"], d["scope_id"], d["key"])].append(d)
    clashes = []

    def pair(a, b, kind):
        sim = 1.0 if a["_n"] == b["_n"] else difflib.SequenceMatcher(None, a["_n"][:600], b["_n"][:600]).ratio()
        if a["_ptr"] or b["_ptr"]:
            k = "pointer"
        elif a["_n"] == b["_n"]:
            k = "identical"
        elif a["verb"].endswith("include") or b["verb"].endswith("include") or a["verb"].endswith("includes") \
                or b["verb"].endswith("includes"):
            k = "extension"
        elif kind == "same-scope" and a["section"] == b["section"] and a["_rec"] != b["_rec"]:
            k = "section number used twice"       # two sections printed under one number
        elif kind == "same-scope" and a["_rec"] == b["_rec"] and a["paragraph"] == b["paragraph"]:
            k = "two versions of one provision"   # the same subdivision printed twice, worded differently
        else:
            k = kind
        clashes.append({"code": a["code"], "term": a["key"], "kind": k, "similarity": round(sim, 2),
                        "scope": f"{a['scope']} {a['scope_id']}" if kind == "same-scope" else
                        f"{a['scope']} {a['scope_id']} / {b['scope']} {b['scope_id']}",
                        "a_section": a["section"], "a_paragraph": a["paragraph"], "a_definition": a["definition"][:500],
                        "b_section": b["section"], "b_paragraph": b["paragraph"], "b_definition": b["definition"][:500]})

    for (code, scope, sid, key), g in sorted(groups.items()):
        if scope == "unstated":
            continue
        for i in range(len(g)):
            for j in range(i + 1, len(g)):
                pair(g[i], g[j], "same-scope")
    # a term the chapter defines, defined again for a narrower part of that chapter
    by_file = collections.defaultdict(list)
    for d in defs:
        by_file[(d["code"], d["file"], d["key"])].append(d)
    for (code, file, key), g in sorted(by_file.items()):
        wide = [d for d in g if d["scope"] == "chapter"]
        narrow = [d for d in g if d["scope"] in ("section", "subsection", "subchapter", "subdivision", "part")
                  or (d["scope"] == "article" and code != "CN")]
        for a in wide:
            for b in narrow:
                pair(a, b, "chapter-and-narrower")
    kinds = collections.Counter(c["kind"] for c in clashes)
    terms_by_code = collections.defaultdict(set)
    chapters_of = collections.defaultdict(set)
    wordings = collections.defaultdict(set)
    for d in defs:
        terms_by_code[d["code"]].add(d["key"])
        if d["scope"] == "chapter":
            chapters_of[(d["code"], d["key"])].add(d["file"])
            wordings[(d["code"], d["key"])].add(d["_n"])
    dsum = {
        "entries": len(defs),
        "sections_with_an_entry": len({(d["code"], d["section"]) for d in defs}),
        "distinct_terms": len({d["key"] for d in defs}),
        "by_scope": dict(collections.Counter(d["scope"] for d in defs).most_common()),
        "by_verb": dict(collections.Counter(d["verb"] for d in defs).most_common()),
        "pointer_entries": sum(d["_ptr"] for d in defs),
        "by_code": {c: sum(1 for d in defs if d["code"] == c) for c in sorted(terms_by_code)},
        "pairs_by_kind": dict(kinds.most_common()),
        "terms_defined_differently_in_one_scope": len({(c["code"], c["scope"], c["term"]) for c in clashes
                                                       if c["kind"] == "same-scope"}),
        "chapter_terms_in_more_than_one_chapter_of_a_code": sum(1 for v in chapters_of.values() if len(v) > 1),
        "of_those_worded_differently": sum(1 for k, v in chapters_of.items() if len(v) > 1 and len(wordings[k]) > 1),
    }
    return clashes, dsum


def sample(root, n_q, n_d, seed):
    """Draw rows to read against the text: each with the words around it."""
    res = root / "results" / "quantities"
    rng = random.Random(seed)
    texts = {}

    def text_of(code, label, offset):
        if code not in texts:
            texts[code] = collections.defaultdict(list)
            for s in load(root, code):
                texts[code][s["label"]].append(s["text"])
        return texts[code][label]

    with open(res / "quantities.csv", newline="") as f:
        rows = list(csv.DictReader(f))
    picked = rng.sample(rows, n_q)
    with open(res / f"sample-quantities-seed{seed}.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(Q_FIELDS + ["context"])
        for r in picked:
            o = int(r["offset"])
            t = next((t for t in text_of(r["code"], r["section"], o) if t[o:o + len(r["quote"])] == r["quote"]), None)
            ctx = (t[max(0, o - 110):o] + "⟦" + r["quote"] + "⟧" + t[o + len(r["quote"]):o + len(r["quote"]) + 70]) if t else "QUOTE NOT FOUND"
            w.writerow([r[k] for k in Q_FIELDS] + [ctx.replace("\n", " ⏎ ")])
    with open(res / "definitions.csv", newline="") as f:
        rows = list(csv.DictReader(f))
    picked = rng.sample(rows, n_d)
    with open(res / f"sample-definitions-seed{seed}.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(DEF_FIELDS + ["context"])
        for r in picked:
            o = int(r["offset"])
            t = next((t for t in text_of(r["code"], r["section"], o) if '"' + r["term"] in t[o:o + 1500]), None)
            ctx = (t[max(0, o - 200):o] + "⟦" + t[o:o + 260] + "⟧") if t else "TERM NOT FOUND"
            w.writerow([r[k] for k in DEF_FIELDS] + [ctx.replace("\n", " ⏎ ")])
    print(f"wrote sample-quantities-seed{seed}.csv ({n_q}) and sample-definitions-seed{seed}.csv ({n_d})")


if __name__ == "__main__":
    args = sys.argv[1:]
    root = pathlib.Path(args[0] if args and not args[0].startswith("--") else ".").resolve()
    if "--sample" in args:
        i = args.index("--sample")
        seed = int(args[args.index("--seed") + 1]) if "--seed" in args else 1
        sample(root, int(args[i + 1]), int(args[i + 2]), seed)
    else:
        only = args[args.index("--lean") + 1].split(",") if "--lean" in args else None
        main(root, only)
