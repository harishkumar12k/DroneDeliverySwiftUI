//
//  PickUpDropStageRowView.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import SwiftUI

/// Single timeline stage row displaying the `#8AB174` status circle, connector line, and stage title.
public struct PickUpDropStageRowView: View {
    // MARK: - Constants

    private enum Constants {
        static let circleDiameter: CGFloat = 18
        static let connectorWidth: CGFloat = 2
        static let connectorHeight: CGFloat = 14
        static let circleStrokeWidth: CGFloat = 2
        static let rowMinimumHeight: CGFloat = 24
    }

    // MARK: - Properties

    private let item: DeliveryStageItem
    private let showsConnectorBelow: Bool
    private let remainingTimeText: String

    // MARK: - Lifecycle

    /// Creates a stage timeline row view.
    /// - Parameters:
    ///   - item: Stage status and metadata.
    ///   - showsConnectorBelow: Draws the vertical green connector line beneath the circle when not last.
    ///   - remainingTimeText: Countdown text rendered when this stage is `.inProgress`.
    public init(
        item: DeliveryStageItem,
        showsConnectorBelow: Bool,
        remainingTimeText: String
    ) {
        self.item = item
        self.showsConnectorBelow = showsConnectorBelow
        self.remainingTimeText = remainingTimeText
    }

    // MARK: - Body

    public var body: some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            timelineIndicatorColumn

            Text(item.stage.title)
                .font(.subheadline.weight(item.status == .inProgress ? .semibold : .regular))
                .frame(maxWidth: .infinity, minHeight: Constants.rowMinimumHeight, alignment: .leading)
                .foregroundStyle(AppColors.textDark)

            if item.status == .inProgress && !remainingTimeText.isEmpty {
                Text(remainingTimeText)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, Spacing.xs)
                    .padding(.vertical, Spacing.xxxs)
                    .background(AppColors.deliveryProgressGreen.opacity(0.2))
                    .clipShape(Capsule())
                    .foregroundStyle(AppColors.deliveryProgressGreen)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("stage_row_\(item.stage.rawValue)")
    }

    private var timelineIndicatorColumn: some View {
        VStack(spacing: Spacing.zero) {
            stageStatusCircle

            if showsConnectorBelow {
                Rectangle()
                    .frame(width: Constants.connectorWidth, height: Constants.connectorHeight)
                    .foregroundStyle(AppColors.deliveryProgressGreen)
            }
        }
    }

    @ViewBuilder
    private var stageStatusCircle: some View {
        switch item.status {
        case .completed:
            Image(systemName: "checkmark")
                .font(.system(size: 10, weight: .bold))
                .frame(width: Constants.circleDiameter, height: Constants.circleDiameter)
                .background(AppColors.deliveryProgressGreen)
                .clipShape(Circle())
                .foregroundStyle(.white)

        case .inProgress:
            ZStack {
                Circle()
                    .stroke(AppColors.deliveryProgressGreen, lineWidth: Constants.circleStrokeWidth)
                    .frame(width: Constants.circleDiameter, height: Constants.circleDiameter)

                Circle()
                    .frame(width: Constants.circleDiameter * 0.45, height: Constants.circleDiameter * 0.45)
                    .foregroundStyle(AppColors.deliveryProgressGreen)
            }

        case .pending:
            Circle()
                .stroke(AppColors.deliveryProgressGreen, lineWidth: Constants.circleStrokeWidth)
                .frame(width: Constants.circleDiameter, height: Constants.circleDiameter)
        }
    }
}

#Preview {
    VStack(spacing: Spacing.zero) {
        PickUpDropStageRowView(
            item: DeliveryStageItem(stage: .takeOffFromHub, status: .completed, durationSeconds: 10),
            showsConnectorBelow: true,
            remainingTimeText: ""
        )
        PickUpDropStageRowView(
            item: DeliveryStageItem(stage: .transitToPickup, status: .inProgress, durationSeconds: 15),
            showsConnectorBelow: true,
            remainingTimeText: "12s"
        )
        PickUpDropStageRowView(
            item: DeliveryStageItem(stage: .arrivedAndWaitingForPackage, status: .pending, durationSeconds: 10),
            showsConnectorBelow: false,
            remainingTimeText: ""
        )
    }
    .padding(Spacing.md)
}
