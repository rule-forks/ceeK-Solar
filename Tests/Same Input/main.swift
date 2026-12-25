import CoreLocation
import Foundation
import Solar

struct Input {
    var latitude: Double
    var longitude: Double
    var seconds: Double

    var coordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: latitude, longitude: longitude) }
    var date: Date { Date(timeIntervalSince1970: seconds) }
}

func make(_ random: inout Random) -> Input {
    let latitude =
        random.chance(3)
        ? random.pick([-90.0, 90, 0, -90.001, 90.001, 180, .nan, .infinity])
        : Double(random.number(-90_000...90_000)) / 1_000
    let longitude =
        random.chance(3)
        ? random.pick([-180.0, 180, 0, -180.001, 180.001, 360, .nan, -.infinity])
        : Double(random.number(-180_000...180_000)) / 1_000
    // 1950 to 2070 mostly, else any time from the year 1 to the year 9999.
    let seconds =
        random.chance(90)
        ? Double(random.number(-631_152_000...3_155_759_999))
        : Double(random.number(-62_135_596_800...253_402_300_799))
    return Input(latitude: latitude, longitude: longitude, seconds: seconds)
}

// The sun's altitude in degrees, by the formulae of J. Meeus, Astronomical Algorithms, chapters 12 and 25: a third
// opinion, the same on both sides, on whether a time given is a time at which the sun stands where it should.
func altitude(at date: Date, _ input: Input) -> Double {
    let degree = Double.pi / 180
    let days = date.timeIntervalSince1970 / 86_400 - 10_957.5
    let century = days / 36_525
    let mean = 280.46646 + 36_000.76983 * century
    let anomaly = (357.52911 + 35_999.05029 * century) * degree
    let centre =
        (1.914602 - 0.004817 * century) * sin(anomaly) + 0.019993 * sin(2 * anomaly) + 0.000289 * sin(3 * anomaly)
    let longitude = (mean + centre) * degree
    let obliquity = (23.439291 - 0.0130042 * century) * degree
    let ascension = atan2(cos(obliquity) * sin(longitude), cos(longitude)) / degree
    let declination = asin(sin(obliquity) * sin(longitude))
    let hour = (280.46061837 + 360.98564736629 * days + input.longitude - ascension) * degree
    let latitude = input.latitude * degree
    return asin(sin(latitude) * sin(declination) + cos(latitude) * cos(declination) * cos(hour)) / degree
}

// Noon of mean solar time at the place, on the date that `date` has in universal time.
func noon(_ input: Input) -> Double {
    (input.seconds / 86_400).rounded(.down) * 86_400 + 43_200 - input.longitude * 240
}

func judge(_ time: Date?, _ horizon: Double, rising: Bool, _ input: Input) -> String {
    guard let time else { return "none" }
    let height = abs(altitude(at: time, input) - horizon) < 1.5 ? "on the horizon" : "off the horizon"
    let from = (time.timeIntervalSince1970 - noon(input)) * (rising ? -1 : 1)
    return height + (from > -3_600 && from < 46_800 ? ", of that day" : ", of another day")
}

func times(_ solar: Solar, _ input: Input) -> String {
    let events: [(String, Date?, Date?, Double)] = [
        ("official", solar.sunrise, solar.sunset, -0.833),
        ("civil", solar.civilSunrise, solar.civilSunset, -6),
        ("nautical", solar.nauticalSunrise, solar.nauticalSunset, -12),
        ("astronomical", solar.astronomicalSunrise, solar.astronomicalSunset, -18),
    ]
    return events.map { name, rise, set, horizon in
        "\(name): rise \(judge(rise, horizon, rising: true, input)); set \(judge(set, horizon, rising: false, input))"
    }.joined(separator: "\n")
}

func read(_ input: Input) -> String {
    guard var solar = Solar(for: input.date, coordinate: input.coordinate) else { return "no value" }
    let first = times(solar, input)
    solar.calculate()
    let kept =
        "\(solar.date.timeIntervalSince1970) \(solar.coordinate.latitude) \(solar.coordinate.longitude)"
    return kept + "\n" + first + "\nagain: " + (times(solar, input) == first ? "the same" : "not the same")
}

func daytime(_ input: Input) -> String {
    guard let solar = Solar(for: input.date, coordinate: input.coordinate) else { return "no value" }
    let day = solar.isDaytime
    let opposite = solar.isNighttime != day
    // Within 1.5 degrees of the horizon the two may differ by the minutes between their sunrises.
    let height = altitude(at: input.date, input) + 0.833
    return (abs(height) < 1.5 ? "at the edge" : day ? "day" : "night") + (opposite ? "" : ", and night too")
}

Same(
    make: { random in make(&random) },
    show: { input in "latitude \(input.latitude), longitude \(input.longitude), seconds \(input.seconds)" },
    causes: [
        (
            "a high latitude",
            { input in
                var lower = input
                if abs(input.latitude) <= 90 { lower.latitude = min(45, max(-45, input.latitude)) }
                return lower
            }
        ),
        (
            "a year far from 2000",
            { input in
                var near = input
                if input.seconds < -631_152_000 || input.seconds > 3_155_759_999 {
                    // The same place in a span of four years, moved to 2000 to 2003.
                    near.seconds = 946_684_800 + input.seconds - (input.seconds / 126_230_400).rounded(.down) * 126_230_400
                }
                return near
            }
        ),
    ],
    operations: [
        ("read", { input in read(input) }),
        ("daytime", { input in daytime(input) }),
    ]
).run()
