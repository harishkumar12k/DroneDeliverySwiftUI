//
//  PickUpDropRoute.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Navigation routes managed by ``PickUpDropCoordinator``.
public enum PickUpDropRoute: Hashable, Sendable, Identifiable {
    /// Presents the Apple MapKit search and zone-constrained picker modal for Pick Up or Drop To.
    case locationPicker(LocationSelectionMode)

    public var id: String {
        switch self {
        case .locationPicker(let mode):
            return "locationPicker-\(mode.rawValue)"
        }
    }
}
