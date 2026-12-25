//
//  Solar.swift
//  SolarExample
//
//  Created by Chris Howell on 16/01/2016.
//  Copyright © 2016 Chris Howell. All rights reserved.
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the “Software”), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in
//  all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED “AS IS”, WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
//  THE SOFTWARE.
//

internal import Angle
internal import Calendar_Gregorian
public import CoreLocation
public import Foundation
internal import Sun
internal import Tagged
internal import Time
internal import Time_Foundation_Integration

public struct Solar {

    /// The coordinate that is used for the calculation
    public let coordinate: CLLocationCoordinate2D

    /// The date to generate sunrise / sunset times for
    public fileprivate(set) var date: Date

    public fileprivate(set) var sunrise: Date?
    public fileprivate(set) var sunset: Date?
    public fileprivate(set) var civilSunrise: Date?
    public fileprivate(set) var civilSunset: Date?
    public fileprivate(set) var nauticalSunrise: Date?
    public fileprivate(set) var nauticalSunset: Date?
    public fileprivate(set) var astronomicalSunrise: Date?
    public fileprivate(set) var astronomicalSunset: Date?

    public init?(for date: Date = Date(), coordinate: CLLocationCoordinate2D) {
        self.date = date

        guard CLLocationCoordinate2DIsValid(coordinate) else {
            return nil
        }

        self.coordinate = coordinate

        calculate()
    }
}

extension Solar {

    private static let secondsPerDay: TimeInterval = 60 * 60 * 24

    /// Whether the location specified by the `latitude` and `longitude` is in daytime on `date`.
    /// The `sunrise` / `sunset` window is anchored to the UTC calendar day of `date`, so when
    /// the local solar day straddles UTC midnight the window containing `date` can belong to
    /// the previous or next UTC day; those windows are checked too.
    /// - Complexity: O(1)
    public var isDaytime: Bool {
        if let sunrise, let sunset, date >= sunrise, date < sunset {
            return true
        }

        return [-Solar.secondsPerDay, Solar.secondsPerDay].contains { offset in
            let times = times(on: date.addingTimeInterval(offset), horizon: .official)
            guard let sunrise = times.rise, let sunset = times.set else {
                return false
            }
            return date >= sunrise && date < sunset
        }
    }

    /// Whether the location specified by the `latitude` and `longitude` is in nighttime on `date`
    /// - Complexity: O(1)
    public var isNighttime: Bool {
        !isDaytime
    }
}

extension Solar {

    /// Sets all of the Solar object's sunrise / sunset variables, if possible.
    /// - Note: Can return `nil` objects if sunrise / sunset does not occur on that day.
    public mutating func calculate() {
        (sunrise, sunset) = times(on: date, horizon: .official)
        (civilSunrise, civilSunset) = times(on: date, horizon: .civil)
        (nauticalSunrise, nauticalSunset) = times(on: date, horizon: .nautical)
        (astronomicalSunrise, astronomicalSunset) = times(on: date, horizon: .astronomical)
    }

    private func times(on date: Date, horizon: Sun.Horizon) -> (rise: Date?, set: Date?) {
        do {
            let place = try Sun.Place(
                latitude: Angle.Degree.Value(_unchecked: coordinate.latitude),
                longitude: Angle.Degree.Value(_unchecked: coordinate.longitude)
            )
            let moment = try Calendar.Gregorian.Moment(instant: Time.Instant(date))
            let day = try Sun.Day(moment.date, at: place, horizon: horizon)
            return (Solar.date(of: day.rise), Solar.date(of: day.set))
        } catch {
            return (nil, nil)
        }
    }

    private static func date(of crossing: Sun.Crossing) -> Date? {
        switch crossing {
        case .at(let instant): Date(instant)
        case .above, .below: nil
        }
    }
}
