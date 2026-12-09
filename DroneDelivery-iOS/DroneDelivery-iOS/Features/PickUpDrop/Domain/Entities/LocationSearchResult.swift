//
//  LocationSearchResult.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Represents a location search candidate returned from address lookup.
public struct LocationSearchResult: Identifiable, Sendable, Equatable, Hashable {
    /// Unique identifier for the search result
    public let id: String
    /// Primary location title or place name
    public let title: String
    /// Full formatted address or subtitle
    public let address: String
    /// Geographic coordinate of the candidate location
    public let coordinate: GeoCoordinate
    /// Distance in meters from the Drone Hub
    public let distanceFromHubMeters: Double
    /// Whether this location lies within the 1 km allowed delivery circumference
    public let isWithinAllowedZone: Bool

    /// Creates a location search result entity.
    public init(
        id: String = UUID().uuidString,
        title: String,
        address: String,
        coordinate: GeoCoordinate,
        distanceFromHubMeters: Double,
        isWithinAllowedZone: Bool
    ) {
        self.id = id
        self.title = title
        self.address = address
        self.coordinate = coordinate
        self.distanceFromHubMeters = distanceFromHubMeters
        self.isWithinAllowedZone = isWithinAllowedZone
    }
}
