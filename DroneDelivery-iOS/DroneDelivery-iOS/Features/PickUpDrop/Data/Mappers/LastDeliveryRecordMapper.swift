//
//  LastDeliveryRecordMapper.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Stateless mapper converting between ``LastDeliveryRecordDTO`` and Domain `Date` timestamps.
public enum LastDeliveryRecordMapper {
    /// Maps a persisted record DTO into a Domain completion timestamp.
    /// - Parameter dto: Decoded record DTO.
    /// - Returns: Domain completion `Date`.
    public static func toDomain(_ dto: LastDeliveryRecordDTO) -> Date {
        dto.completedAt
    }

    /// Maps a Domain completion timestamp into a persistable DTO.
    /// - Parameter date: Completion `Date`.
    /// - Returns: Encodable ``LastDeliveryRecordDTO``.
    public static func toDTO(_ date: Date) -> LastDeliveryRecordDTO {
        LastDeliveryRecordDTO(completedAt: date)
    }
}
