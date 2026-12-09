//
//  DroneFlightConfiguration.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Operational parameters governing delivery range, drone speed, and stationary stage timing.
public struct DroneFlightConfiguration: Sendable, Equatable {
    /// Delivery zone radius in meters around the Drone Hub (1 km zone)
    public let allowedRadiusMeters: Double
    /// Constant drone flight cruise speed in meters per second
    public let droneSpeedMetersPerSecond: Double
    /// Duration in seconds for each non-transit operational stage
    public let stationaryStageDurationSeconds: TimeInterval
    /// Frame update interval in seconds used during transit interpolation
    public let animationFrameIntervalSeconds: TimeInterval

    /// Default production configuration matching specifications (1 km zone, 30 m/s speed, 10 sec stationary stages).
    public static let standard: DroneFlightConfiguration = DroneFlightConfiguration(
        allowedRadiusMeters: 1_000.0,
        droneSpeedMetersPerSecond: 30.0,
        stationaryStageDurationSeconds: 10.0,
        animationFrameIntervalSeconds: 1.0 / 30.0
    )

    /// Creates a drone flight configuration.
    /// - Parameters:
    ///   - allowedRadiusMeters: Maximum allowed distance from Drone Hub in meters.
    ///   - droneSpeedMetersPerSecond: Drone transit speed in meters per second.
    ///   - stationaryStageDurationSeconds: Duration of each non-transit stage in seconds.
    ///   - animationFrameIntervalSeconds: Frame cadence for transit coordinate interpolation.
    public init(
        allowedRadiusMeters: Double,
        droneSpeedMetersPerSecond: Double,
        stationaryStageDurationSeconds: TimeInterval,
        animationFrameIntervalSeconds: TimeInterval
    ) {
        self.allowedRadiusMeters = allowedRadiusMeters
        self.droneSpeedMetersPerSecond = droneSpeedMetersPerSecond
        self.stationaryStageDurationSeconds = stationaryStageDurationSeconds
        self.animationFrameIntervalSeconds = animationFrameIntervalSeconds
    }
}
