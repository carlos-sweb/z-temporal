# Z-Temporal standalone compatibility report

## Scope and identity

- Repository: `/home/sweb/z-temporal`.
- Branch/SHA: `master` / `67b3d27f75e5333128a9a3aa2bf9eec80e943538`.
- Report time: `2026-10-20T13:30:42-03:00` (America/Santiago).
- This is a **standalone z-temporal** audit. It did not invoke Test262, `runner.py`, `/home/sweb/test262`, z-run, or z-interpreter.
- The z-run dependency graph currently consumes the published `ztemporal` **v0.2.1**, while this report measures the local working-tree SHA above. This is therefore the **working-tree ceiling**, not a measurement of the published package embedded in z-run.

## Headline: 85.1% standalone surface score

The headline is a reproducible static surface score, not a Test262 rate:

- Audit universe: **131 logical operation families** in the tables below.
- Weight: implemented = 1; partial = 0.5; known environmental gap = 0.5; absent = 0.
- Result: **98 implemented + 16 partial + 11 known gaps + 6 absent = 111.5 / 131 = 85.1%**.

This intentionally does not use the green test result as a percentage of ECMA-262: the local test catalog is finite and does not claim to enumerate the specification. Conversely, this score includes Calendar and TimeZone protocols even though a typed Zig library cannot expose JavaScript protocol objects by itself. Thus it is a standalone capability score, not a mathematically strict upper bound for adapter work: z-interpreter can add JS object/proxy/coercion protocol support above this library-interface score, but cannot repair a missing typed algorithm without changing z-temporal.

## Surface score by type

| Type / protocol | Families | Implemented | Partial | Known gap | Absent | Score |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| PlainTime | 10 | 9 | 0 | 1 | 0 | 95.0% |
| PlainDate | 16 | 13 | 2 | 1 | 0 | 90.6% |
| PlainDateTime | 17 | 14 | 2 | 1 | 0 | 91.2% |
| PlainYearMonth | 13 | 10 | 2 | 1 | 0 | 88.5% |
| PlainMonthDay | 10 | 7 | 2 | 1 | 0 | 85.0% |
| Duration | 14 | 11 | 2 | 1 | 0 | 89.3% |
| Instant | 13 | 10 | 2 | 1 | 0 | 88.5% |
| ZonedDateTime | 22 | 16 | 3 | 3 | 0 | 86.4% |
| Temporal.Now | 6 | 4 | 1 | 1 | 0 | 83.3% |
| Calendar protocol | 5 | 0 | 0 | 0 | 5 | 0.0% |
| TimeZone protocol | 5 | 4 | 0 | 0 | 1 | 80.0% |
| **Total** | **131** | **98** | **16** | **11** | **6** | **85.1%** |

Known gap means the typed operation exists but requires an optional external capability in the default build (ICU/CLDR or host TZif data). Partial means a typed implementation exists with a documented algorithm or representation boundary. Absent means the standalone public API has no equivalent operation.

## Operation inventory

Status legend: **I** implemented, **P** partial, **G** known external gap, **A** absent from the standalone API.

| Type | Operation family | Status | Static evidence and boundary |
| --- | --- | --- | --- |
| PlainTime | constructor/init; from; fields/getters; compare/equals; with; add/subtract; until/since; round; toString/toJSON | I | `src/plain_time.zig` exposes all families. |
| PlainTime | toLocaleString | G | Present, but `locale.zig` requires `-Dintl=true`/ICU. |
| PlainDate | constructor/init; from; compare/equals; add/subtract; until/since; conversions to PlainDateTime/YearMonth/MonthDay/ZonedDateTime; ISO getters; toString/toJSON | I | `src/plain_date.zig`. |
| PlainDate | with and overflow/calendrical fields | P | Typed field inputs cover the algorithms, but not JS property-bag/calendar protocol. |
| PlainDate | withCalendar and non-ISO getters/era | P | Typed IDs work; non-ISO data requires ICU. |
| PlainDate | toLocaleString | G | Optional ICU/CLDR. |
| PlainDateTime | constructor/init; from; compare/equals; add/subtract; until/since; round; withPlainTime; Plain conversions; toZonedDateTime; ISO getters; toString/toJSON | I | `src/plain_date_time.zig`. |
| PlainDateTime | with and overflow/calendrical fields | P | Typed fields only; JS observation/protocol is outside this repo. |
| PlainDateTime | withCalendar/non-ISO getters | P | Typed IDs; ICU required for non-ISO data. |
| PlainDateTime | toLocaleString | G | Optional ICU/CLDR. |
| PlainYearMonth | constructor/init; from; compare/equals; add/subtract; until/since; toPlainDate; ISO getters; toString/toJSON | I | `src/plain_year_month.zig`. |
| PlainYearMonth | with and reference-date/monthCode semantics | P | Typed field path exists; richer protocol/edge validation remains adapter work. |
| PlainYearMonth | non-ISO getters/era | P | ICU-backed calendar data. |
| PlainYearMonth | toLocaleString | G | Optional ICU/CLDR. |
| PlainMonthDay | constructor/init; from; equals; toPlainDate; ISO getters; toString/toJSON | I | `src/plain_month_day.zig`. |
| PlainMonthDay | with and reference-year/monthCode semantics | P | Typed field path exists; no JS protocol layer. |
| PlainMonthDay | non-ISO getters/era | P | ICU-backed calendar data. |
| PlainMonthDay | toLocaleString | G | Optional ICU/CLDR. |
| Duration | constructor/init; from; fields/sign/blank/negated/abs; add/subtract; toString/toJSON | I | `src/duration.zig`, `src/duration_string.zig`. |
| Duration | compare with relativeTo | P | Typed `relativeTo` supported; non-equal calendar units require it and no JS bag protocol exists. |
| Duration | round/total with calendar or zoned relativeTo | P | Implemented typed path; calendar/DST balancing has finite catalog coverage rather than exhaustive proof. |
| Duration | toLocaleString | G | Optional ICU duration bridge. |
| Instant | from/init; fromEpochMilliseconds/Nanoseconds; epoch getters; compare/equals; add/subtract; until/since; round; toString/toJSON; toZonedDateTimeISO | I | `src/instant.zig`. |
| Instant | string/annotation and option conversion surface | P | Typed strings/options exist; JS `ToString`/property protocol is deliberately external. |
| Instant | toLocaleString | G | Optional ICU/CLDR. |
| ZonedDateTime | init/from; compare/equals; withPlainTime; withTimeZone; add/subtract; toInstant; Plain conversions; getters; startOfDay; hoursInDay; getTimeZoneTransition; toString/toJSON | I | `src/zoned_date_time.zig`; named zones, fixed offsets, DST, POSIX future transitions are implemented. |
| ZonedDateTime | with; until/since; round | P | Typed algorithms exist; detailed offset/disambiguation/calendar edge matrix remains finite-test covered only. |
| ZonedDateTime | calendar-aware operations | G | Non-ISO calendars require ICU. |
| ZonedDateTime | named-zone data | G | Requires host or explicitly supplied IANA TZif directory. |
| ZonedDateTime | toLocaleString | G | Optional ICU/CLDR. |
| Temporal.Now | instant; zonedDateTimeISO; plainDateISO; plainTimeISO | I | `src/now.zig`, using explicit `std.Io` real clock. |
| Temporal.Now | plainDateTimeISO | P | Implemented through zoned conversion; system-zone detection remains host-dependent. |
| Temporal.Now | timeZoneId | G | Detects `TZ`, `/etc/localtime`, then ICU, then UTC fallback; host configuration affects result. |
| Calendar protocol | JavaScript Calendar object methods and custom calendar objects | A | The public model is typed `calendar.Id`, not an ECMAScript Calendar object/protocol. |
| Calendar protocol | calendar parsing/field conversion/difference for built-in IDs | A | Algorithms exist in `src/calendar.zig`, but the requested JS protocol is absent; counted above in value types, not double-counted as a protocol implementation. |
| TimeZone protocol | fixed offsets; UTC; IANA name canonicalization; TZif transition lookup | I | `src/timezone.zig`, `src/timezone_links.zig`, `src/zoned_date_time.zig`. |
| TimeZone protocol | JavaScript TimeZone object/custom time-zone protocol | A | No standalone JS object protocol; adapter would own it. |

## Own tests and conformance samples

| Source | Command | Result | Interpretation |
| --- | --- | --- | --- |
| Unit suite | `timeout 300 zig build test` | Exit 0; build output prints no pass/fail/total count. | Green, but no runtime count is available from this command. Static source inventory finds 196 `test` declarations; this is not reported as an executed-test count. |
| Native parity sample | `timeout 300 zig build test-parity` | `514/514 parity cases passed`. | Own deterministic sample against Node `v26.5.0`, ICU `78.3`, tzdata `2026b`; it is not Test262. |
| In-suite conformance sample | Included by `zig build test` as `tests/conformance_test.zig` | Exit 0 as part of the unit suite. | Covers constructors/from/with, grammar, numeric errors, DST, formatting, future transitions, optional ICU boundary, and controllable Now clock. |

The test suite was executed in the default Debug configuration. Its output did not print a numeric total, so no synthetic pass/fail percentage is derived from `zig build test`.

## Published package versus working tree

| Consumer / tree | Version or SHA | What this report says |
| --- | --- | --- |
| Local z-temporal working tree | `67b3d27f75e5333128a9a3aa2bf9eec80e943538` | Measured here; candidate ceiling for subsequent fixes in this tree. |
| z-run dependency | published `ztemporal v0.2.1` | Not measured here. z-run’s manifest pins the release tarball rather than this checkout. |
| z-interpreter Test262 binding result | intentionally excluded | A separate adapter metric; do not combine it with this report. |

## No medido

- No Test262 data was executed, read, or used.
- No full exhaustive ECMA-262 proof exists for the 131-family rubric; it is a source inventory with declared weights.
- No ICU-enabled `zig build test -Dintl=true` or `test-parity -Dintl=true` run was performed, so ICU-enabled behavior is classified as a known gap rather than scored green.
- No run pinned `-Dtzdata-dir` to an immutable database; named-zone capabilities depend on the host TZif tree in the default build.
- No JS Calendar/TimeZone custom-object protocol can be measured standalone because this typed Zig API intentionally has no JS object runtime.
