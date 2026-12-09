//
//  LocationSelectionMode.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Specifies whether the user is selecting the Pick Up origin or Drop destination address.
public enum LocationSelectionMode: String, Hashable, Sendable, Equatable, Identifiable {
    case pickup
    case drop

    public var id: String { rawValue }

    /// Display header label for the corresponding address field.
    public var headerTitle: String {
        switch self {
        case .pickup:
            return "Pick Up from"
        case .drop:
            return "Drop to"
        }
    }

    /// Navigation title displayed in the Apple MapKit location picker modal.
    public var pickerNavigationTitle: String {
        switch self {
        case .pickup:
            return "Select Pick Up Location"
        case .drop:
            return "Select Drop Location"
        }
    }
}
