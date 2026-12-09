//
//  PickUpDropHeaderView.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import SwiftUI

/// Top navigation header displaying "Pick Up from" and "Drop to" fields matching the design specification.
public struct PickUpDropHeaderView: View {
    // MARK: - Properties

    private let pickupAddressText: String
    private let dropAddressText: String
    private let isPickupEnabled: Bool
    private let isDropEnabled: Bool
    private let canClearPickup: Bool
    private let canClearDrop: Bool
    private let onTapPickupField: () -> Void
    private let onTapDropField: () -> Void
    private let onTapClearPickup: () -> Void
    private let onTapClearDrop: () -> Void

    // MARK: - Lifecycle

    /// Creates the PickUpDrop header view.
    public init(
        pickupAddressText: String,
        dropAddressText: String,
        isPickupEnabled: Bool,
        isDropEnabled: Bool,
        canClearPickup: Bool,
        canClearDrop: Bool,
        onTapPickupField: @escaping () -> Void,
        onTapDropField: @escaping () -> Void,
        onTapClearPickup: @escaping () -> Void,
        onTapClearDrop: @escaping () -> Void
    ) {
        self.pickupAddressText = pickupAddressText
        self.dropAddressText = dropAddressText
        self.isPickupEnabled = isPickupEnabled
        self.isDropEnabled = isDropEnabled
        self.canClearPickup = canClearPickup
        self.canClearDrop = canClearDrop
        self.onTapPickupField = onTapPickupField
        self.onTapDropField = onTapDropField
        self.onTapClearPickup = onTapClearPickup
        self.onTapClearDrop = onTapClearDrop
    }

    // MARK: - Body

    public var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            PickUpDropAddressRowView(
                title: LocationSelectionMode.pickup.headerTitle,
                addressText: pickupAddressText,
                isEnabled: isPickupEnabled,
                canClear: canClearPickup,
                accessibilityIdentifierPrefix: "pickup_address",
                onTapSelect: onTapPickupField,
                onTapClear: onTapClearPickup
            )

            PickUpDropAddressRowView(
                title: LocationSelectionMode.drop.headerTitle,
                addressText: dropAddressText,
                isEnabled: isDropEnabled,
                canClear: canClearDrop,
                accessibilityIdentifierPrefix: "drop_address",
                onTapSelect: onTapDropField,
                onTapClear: onTapClearDrop
            )
        }
        .padding(.horizontal, Spacing.md)
        .padding(.top, Spacing.xs)
        .padding(.bottom, Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.primary.ignoresSafeArea(edges: .top))
    }
}

#Preview {
    PickUpDropHeaderView(
        pickupAddressText: "",
        dropAddressText: "",
        isPickupEnabled: true,
        isDropEnabled: false,
        canClearPickup: false,
        canClearDrop: false,
        onTapPickupField: {},
        onTapDropField: {},
        onTapClearPickup: {},
        onTapClearDrop: {}
    )
}
