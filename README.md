# ceeK-Solar

A fork of [ceeK/Solar](https://github.com/ceeK/Solar) 4.0.1: its API over rule.codes' packages. Not affiliated with ceeK.

The original is the work of ceeK, under the MIT licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-MIT`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of [Solar](https://github.com/ceeK/Solar) 4.0.1, over rule.codes. The module is still `Solar`.

| Solar's name | What gives it here |
|---|---|
| `Solar`: sunrise, sunset and the civil, nautical and astronomical twilights | [sun](https://github.com/rule-codes/sun), after the United States Naval Observatory's Approximate Solar Coordinates |
| The UTC date of `date` | [calendar](https://github.com/rule-codes/calendar), the Gregorian calendar |

## Platforms

Apple platforms only, from version 27: macOS, iOS, tvOS, watchOS and visionOS. `Solar`'s API shows `CLLocationCoordinate2D` of Apple's CoreLocation, so this package does not build or test on Linux, as the original does not.

## Use it in place of Solar

```swift
// Solar's package
.package(url: "https://github.com/ceeK/Solar.git", from: "4.0.0")
.product(name: "Solar", package: "Solar")

// This fork
.package(url: "https://github.com/rule-forks/ceeK-Solar", branch: "main")
.product(name: "Solar", package: "ceeK-Solar")
```

The manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

## What differs from Solar

The times are not the original's, second for second. `sun` computes the sun's place for the date and finds the moment its altitude meets the horizon. The original uses a shorter method that takes the day of the year and no year. Against the Naval Observatory's tables for 2026, which give whole minutes, the largest difference of any sunrise, sunset or twilight in them was:

| Place | This package | Solar 4.0.1 |
|---|---|---|
| Quito | 42 s | 51 s |
| Sydney | 36 s | 73 s |
| London | 54 s | 643 s |
| Tromsø | 91 s | 1,303 s |
| Longyearbyen | 168 s | 1,715 s |
| McMurdo | 58 s | 2,359 s |

- test `SolarTests.SolarTests.isDaytimeIsFalseExactlyAtSunset()`: the test expects the original's own sunset in London on 9 February 2017, 17:04:06, to be night. This package puts that sunset at 17:04:54, 40 seconds before the 17:05:34 of the test's own list of correct times, so the sun is still up at 17:04:06.
- input `a high latitude`: beyond 45 degrees of latitude the sun can cross a horizon at a shallow angle, and the original's error then moves a time by many minutes, or finds an event on a day that has none, and misses one on a day that has it.
- input `a year far from 2000`: the original takes no year into account, and before October 1582 Foundation counts its days in the Julian calendar, so its times drift from the sun. This package follows the Gregorian calendar (ISO 8601) and computes the sun for the year asked.

`Tests/Same Input` gives this package and Solar the same seeded input. It compares whether each time is there, whether the sun stands within 1.5 degrees of the horizon then, and on which day the time falls; it does not compare the times second by second.

## Notice

This package's own code is AGPL 3.0 only, or under the commercial licence (`LICENSE-COMMERCIAL.md`). The original's licence and notice are in `LICENSE-MIT`, and each file of the original keeps its header.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the MIT licence (`LICENSE-MIT`).
