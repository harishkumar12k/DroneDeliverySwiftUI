//
//  GeoCoordinate.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Pure domain geographic coordinate represented by latitude and longitude degrees.
public struct GeoCoordinate: Sendable, Equatable, Hashable {
    /// Latitude in decimal degrees
    public let latitude: Double
    /// Longitude in decimal degrees
    public let longitude: Double

    /// Creates a geographic coordinate.
    /// - Parameters:
    ///   - latitude: Latitude in decimal degrees.
    ///   - longitude: Longitude in decimal degrees.
    public init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }

    /// Interpolates linearly along a straight path to a destination coordinate.
    /// - Parameters:
    ///   - destination: Target coordinate at `fraction == 1.0`.
    ///   - fraction: Clamped progress fraction in `[0, 1]`.
    /// - Returns: Interpolated `GeoCoordinate`.
    public func interpolated(to destination: GeoCoordinate, fraction: Double) -> GeoCoordinate {
        let clampedFraction = min(max(fraction, 0.0), 1.0)
        let interpolatedLatitude = latitude + (destination.latitude - latitude) * clampedFraction
        let interpolatedLongitude = longitude + (destination.longitude - longitude) * clampedFraction
        return GeoCoordinate(latitude: interpolatedLatitude, longitude: interpolatedLongitude)
    }

    /// Computes initial forward bearing in degrees (`0..<360`) toward a destination coordinate.
    /// - Parameter destination: Target coordinate.
    /// - Returns: Compass bearing in degrees where `0` is due north.
    public func bearingDegrees(to destination: GeoCoordinate) -> Double {
        let startLatitude = latitude * .pi / 180.0
        let startLongitude = longitude * .pi / 180.0
        let endLatitude = destination.latitude * .pi / 180.0
        let endLongitude = destination.longitude * .pi / 180.0
        let deltaLongitude = endLongitude - startLongitude

        let verticalComponent = sin(deltaLongitude) * cos(endLatitude)
        let horizontalComponent = cos(startLatitude) * sin(endLatitude)
            - sin(startLatitude) * cos(endLatitude) * cos(deltaLongitude)
        let radians = atan2(verticalComponent, horizontalComponent)
        let degrees = radians * 180.0 / .pi
        return (degrees + 360.0).truncatingRemainder(dividingBy: 360.0)
    }
}
