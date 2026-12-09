//
//  LocationProviding.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Abstraction over CoreLocation providing the user's current coordinate as the Drone Hub.
@MainActor
public protocol LocationProviding: Sendable {
    /// Requests the current device coordinate, falling back to a default hub coordinate if unavailable.
    /// - Returns: Current ``GeoCoordinate`` for the Drone Hub.
    func requestCurrentCoordinate() async -> GeoCoordinate
}
