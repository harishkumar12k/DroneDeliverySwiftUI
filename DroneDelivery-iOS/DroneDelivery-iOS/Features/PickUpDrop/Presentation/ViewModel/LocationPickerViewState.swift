//
//  LocationPickerViewState.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Immutable UI state snapshot for the Apple MapKit location picker modal.
public struct LocationPickerViewState: Sendable, Equatable {
    /// Whether selecting Pick Up or Drop To address
    public let mode: LocationSelectionMode
    /// Drone Hub center coordinate of the 1 km delivery zone
    public let hubCoordinate: GeoCoordinate
    /// Delivery zone radius in meters (1,000 m / 1 km)
    public let allowedRadiusMeters: Double
    /// Current address search input text
    public let searchQuery: String
    /// Apple MapKit search candidates annotated with distance and zone status
    public let searchResults: [LocationSearchResult]
    /// Currently validated location selected for confirmation
    public let selectedLocation: DeliveryLocation?
    /// Indicates an ongoing Apple MapKit search request
    public let isSearching: Bool
    /// Indicates ongoing reverse-geocoding after a map tap
    public let isResolvingCoordinate: Bool
    /// User-visible error message when out of range or lookup fails
    public let errorMessage: String?

    /// Whether user can confirm and apply the currently selected location
    public var canConfirmSelection: Bool {
        selectedLocation != nil && !isResolvingCoordinate
    }

    /// Creates a location picker ViewState snapshot.
    public init(
        mode: LocationSelectionMode,
        hubCoordinate: GeoCoordinate,
        allowedRadiusMeters: Double = DroneFlightConfiguration.standard.allowedRadiusMeters,
        searchQuery: String = "",
        searchResults: [LocationSearchResult] = [],
        selectedLocation: DeliveryLocation? = nil,
        isSearching: Bool = false,
        isResolvingCoordinate: Bool = false,
        errorMessage: String? = nil
    ) {
        self.mode = mode
        self.hubCoordinate = hubCoordinate
        self.allowedRadiusMeters = allowedRadiusMeters
        self.searchQuery = searchQuery
        self.searchResults = searchResults
        self.selectedLocation = selectedLocation
        self.isSearching = isSearching
        self.isResolvingCoordinate = isResolvingCoordinate
        self.errorMessage = errorMessage
    }
}
