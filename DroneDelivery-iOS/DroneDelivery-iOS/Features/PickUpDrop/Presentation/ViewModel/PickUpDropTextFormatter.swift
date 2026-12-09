//
//  PickUpDropTextFormatter.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Presentation-layer text formatter keeping formatting rules out of SwiftUI views.
public enum PickUpDropTextFormatter {
    private enum Constants {
        static let metersPerKilometer: Double = 1_000.0
    }

    /// Formats distance in meters as either `XXX m` or `X.XX km`.
    /// - Parameter meters: Straight-line distance in meters.
    /// - Returns: Human-readable distance label.
    public static func formatDistance(meters: Double) -> String {
        if meters < Constants.metersPerKilometer {
            return "\(Int(meters.rounded())) m from Hub"
        }
        let kilometers = meters / Constants.metersPerKilometer
        return String(format: "%.2f km from Hub", kilometers)
    }
}
