//
//  PickUpDropDomainError.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Typed domain errors for PickUpDrop operations.
public enum PickUpDropDomainError: Error, Sendable, Equatable, LocalizedError {
    /// Selected location lies beyond the 1 km Drone Hub perimeter
    case outsideDeliveryZone(distanceMeters: Double, allowedRadiusMeters: Double)
    /// Current location could not be resolved
    case locationUnavailable
    /// Reverse geocoding failed to produce an address
    case geocodingFailed
    /// Address search failed with a reason
    case searchFailed(String)

    public var errorDescription: String? {
        switch self {
        case .outsideDeliveryZone(let distanceMeters, let allowedRadiusMeters):
            let distanceText = Int(distanceMeters.rounded())
            let allowedText = Int(allowedRadiusMeters.rounded())
            return "Selected location is \(distanceText) m from the Drone Hub. Please pick a location within the \(allowedText) m highlighted zone."
        case .locationUnavailable:
            return "Unable to determine the current Drone Hub location."
        case .geocodingFailed:
            return "Unable to resolve an address for the selected point."
        case .searchFailed(let message):
            return message
        }
    }
}
