//
//  UserDefaultsDeliveryStore.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation
import OSLog

/// Actor-isolated `UserDefaults` storage for PickUp/Drop delivery completion timestamps.
public actor UserDefaultsDeliveryStore: DeliveryHistoryStoring {
    // MARK: - Constants

    private enum Constants {
        static let storageKey = "pick_up_drop_last_delivery_record"
    }

    // MARK: - Properties

    private let suiteName: String?
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    private let logger: Logger

    private var userDefaults: UserDefaults {
        suiteName.flatMap(UserDefaults.init(suiteName:)) ?? .standard
    }

    // MARK: - Lifecycle

    /// Creates a store backed by the given `UserDefaults` suite.
    /// - Parameter suiteName: Optional `UserDefaults` suite name; defaults to `.standard`.
    public init(suiteName: String? = nil) {
        self.suiteName = suiteName
        self.encoder = JSONEncoder()
        self.encoder.dateEncodingStrategy = .iso8601
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601
        self.logger = Logger(
            subsystem: Bundle.main.bundleIdentifier ?? "com.dronedelivery.ios",
            category: "UserDefaultsDeliveryStore"
        )
    }

    // MARK: - Public Methods

    /// Loads and maps the stored delivery completion date from `UserDefaults`.
    public func loadLastDeliveryDate() async -> Date? {
        guard let encodedData = userDefaults.data(forKey: Constants.storageKey) else {
            return nil
        }

        do {
            let recordDTO = try decoder.decode(LastDeliveryRecordDTO.self, from: encodedData)
            return LastDeliveryRecordMapper.toDomain(recordDTO)
        } catch {
            logger.error("Failed to decode last delivery record: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }

    /// Encodes and persists the delivery completion date to `UserDefaults`.
    public func saveLastDeliveryDate(_ date: Date) async {
        let recordDTO = LastDeliveryRecordMapper.toDTO(date)
        do {
            let encodedData = try encoder.encode(recordDTO)
            userDefaults.set(encodedData, forKey: Constants.storageKey)
        } catch {
            logger.error("Failed to encode last delivery record: \(error.localizedDescription, privacy: .public)")
        }
    }
}
