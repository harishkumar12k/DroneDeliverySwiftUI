//
//  GetDroneHubLocationUseCase.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Retrieves the Drone Hub origin coordinate used as the center of the delivery zone.
public protocol GetDroneHubLocationUseCase: Sendable {
    /// Executes the Drone Hub coordinate lookup.
    /// - Returns: The resolved Drone Hub coordinate.
    func execute() async -> GeoCoordinate
}
