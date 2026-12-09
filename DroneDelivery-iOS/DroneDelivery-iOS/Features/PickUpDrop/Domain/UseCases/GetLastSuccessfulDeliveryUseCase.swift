//
//  GetLastSuccessfulDeliveryUseCase.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Retrieves the timestamp of the user's most recent completed PickUp/Drop drone mission.
public protocol GetLastSuccessfulDeliveryUseCase: Sendable {
    /// Fetches the persisted completion timestamp, if available.
    /// - Returns: The last completion `Date`, or `nil` if no mission has completed yet.
    func execute() async -> Date?
}
