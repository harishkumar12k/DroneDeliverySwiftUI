//
//  PickUpDropTimelineView.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import SwiftUI

/// Vertical 9-stage operational timeline under the "Pick Up and Drop" section header.
public struct PickUpDropTimelineView: View {
    // MARK: - Properties

    private let stages: [DeliveryStageItem]
    private let remainingTimeText: String

    // MARK: - Lifecycle

    /// Creates a timeline view displaying all 9 PickUp/Drop stages.
    /// - Parameters:
    ///   - stages: Ordered stage list.
    ///   - remainingTimeText: Countdown label displayed next to the active stage.
    public init(stages: [DeliveryStageItem], remainingTimeText: String) {
        self.stages = stages
        self.remainingTimeText = remainingTimeText
    }

    // MARK: - Body

    public var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Pick Up and Drop")
                .font(.headline.weight(.bold))
                .frame(maxWidth: .infinity, alignment: .center)
                .foregroundStyle(AppColors.textDark)

            VStack(alignment: .leading, spacing: Spacing.zero) {
                ForEach(Array(stages.enumerated()), id: \.element.id) { index, stageItem in
                    PickUpDropStageRowView(
                        item: stageItem,
                        showsConnectorBelow: index < stages.count - 1,
                        remainingTimeText: stageItem.status == .inProgress ? remainingTimeText : ""
                    )
                }
            }
        }
        .accessibilityIdentifier("pickup_drop_timeline")
    }
}

#Preview {
    let sampleStages: [DeliveryStageItem] = DeliveryStageType.allCases.map { stage in
        let status: DeliveryStageStatus = if stage.rawValue < 1 {
            .completed
        } else if stage.rawValue == 1 {
            .inProgress
        } else {
            .pending
        }
        return DeliveryStageItem(stage: stage, status: status, durationSeconds: 10)
    }

    return ScrollView {
        PickUpDropTimelineView(stages: sampleStages, remainingTimeText: "8s")
            .padding(Spacing.md)
    }
}
