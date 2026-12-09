//
//  ExecuteDroneDeliveryUseCase.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Orchestrates the 9-stage PickUp/Drop drone animation, stage timers, and completion persistence.
public protocol ExecuteDroneDeliveryUseCase: Sendable {
    /// Starts streaming live flight progress across all 9 operational stages.
    /// - Parameters:
    ///   - hubCoordinate: Drone Hub origin and return coordinate.
    ///   - pickupCoordinate: Selected package pickup coordinate.
    ///   - dropCoordinate: Selected package delivery coordinate.
    /// - Returns: An asynchronous stream of real-time ``DroneFlightProgress`` updates.
    func execute(
        hubCoordinate: GeoCoordinate,
        pickupCoordinate: GeoCoordinate,
        dropCoordinate: GeoCoordinate
    ) -> AsyncStream<DroneFlightProgress>

    /// Builds the initial 9-stage timeline with calculated transit durations.
    /// - Parameters:
    ///   - hubCoordinate: Drone Hub origin coordinate.
    ///   - pickupCoordinate: Selected pickup coordinate.
    ///   - dropCoordinate: Selected drop coordinate.
    /// - Returns: Ordered array of 9 ``DeliveryStageItem`` models.
    func makeStageSchedule(
        hubCoordinate: GeoCoordinate,
        pickupCoordinate: GeoCoordinate,
        dropCoordinate: GeoCoordinate
    ) -> [DeliveryStageItem]
}
