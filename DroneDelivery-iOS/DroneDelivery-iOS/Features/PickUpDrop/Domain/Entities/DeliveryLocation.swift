//
//  DeliveryLocation.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Represents a selected pickup or drop location with its formatted address and coordinate.
public struct DeliveryLocation: Identifiable, Sendable, Equatable, Hashable {
    /// Unique identifier for the location
    public let id: String
    /// Formatted street or place address
    public let address: String
    /// Geographic coordinate of the location
    public let coordinate: GeoCoordinate

    /// Creates a delivery location entity.
    /// - Parameters:
    ///   - id: Unique location identifier.
    ///   - address: Human-readable address string.
    ///   - coordinate: Geographic coordinate.
    public init(id: String = UUID().uuidString, address: String, coordinate: GeoCoordinate) {
        self.id = id
        self.address = address
        self.coordinate = coordinate
    }
}
