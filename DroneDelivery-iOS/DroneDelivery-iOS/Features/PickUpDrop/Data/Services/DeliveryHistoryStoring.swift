//
//  DeliveryHistoryStoring.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Persistence contract for storing and retrieving the latest PickUp/Drop completion record.
public protocol DeliveryHistoryStoring: Sendable {
    /// Reads the stored completion timestamp if present.
    func loadLastDeliveryDate() async -> Date?

    /// Persists the provided completion timestamp.
    func saveLastDeliveryDate(_ date: Date) async
}
