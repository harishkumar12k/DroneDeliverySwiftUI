//
//  PickUpDropAddressRowView.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import SwiftUI

/// Single interactive address row for either "Pick Up from" or "Drop to" inside the purple header.
public struct PickUpDropAddressRowView: View {
    // MARK: - Constants

    private enum Constants {
        static let addressMinHeight: CGFloat = 20
        static let disabledOpacity: Double = 0.5
        static let fieldBackgroundOpacity: Double = 0.14
        static let clearButtonHitSize: CGFloat = 28
    }

    // MARK: - Properties

    private let title: String
    private let addressText: String
    private let isEnabled: Bool
    private let canClear: Bool
    private let accessibilityIdentifierPrefix: String
    private let onTapSelect: () -> Void
    private let onTapClear: () -> Void

    // MARK: - Lifecycle

    /// Creates an address row view.
    public init(
        title: String,
        addressText: String,
        isEnabled: Bool,
        canClear: Bool,
        accessibilityIdentifierPrefix: String,
        onTapSelect: @escaping () -> Void,
        onTapClear: @escaping () -> Void
    ) {
        self.title = title
        self.addressText = addressText
        self.isEnabled = isEnabled
        self.canClear = canClear
        self.accessibilityIdentifierPrefix = accessibilityIdentifierPrefix
        self.onTapSelect = onTapSelect
        self.onTapClear = onTapClear
    }

    // MARK: - Body

    public var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xxxs) {
            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white)

            HStack(spacing: Spacing.xs) {
                addressSelectionButton
                clearAddressButton
            }
        }
        .opacity(isEnabled ? 1.0 : Constants.disabledOpacity)
        .accessibilityElement(children: .contain)
    }

    private var addressSelectionButton: some View {
        Button(action: onTapSelect) {
            HStack(spacing: Spacing.xs) {
                Text(addressText)
                    .font(.subheadline)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, minHeight: Constants.addressMinHeight, alignment: .leading)

                Image(systemName: "map")
                    .font(.caption)
            }
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xs)
            .background(Color.white.opacity(Constants.fieldBackgroundOpacity))
            .clipShape(RoundedRectangle(cornerRadius: Radius.button))
            .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityLabel(addressText.isEmpty ? "\(title), empty" : "\(title), \(addressText)")
        .accessibilityIdentifier("\(accessibilityIdentifierPrefix)_select_button")
    }

    @ViewBuilder
    private var clearAddressButton: some View {
        if canClear {
            Button(action: onTapClear) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .frame(width: Constants.clearButtonHitSize, height: Constants.clearButtonHitSize)
                    .foregroundStyle(.white.opacity(0.9))
            }
            .buttonStyle(.plain)
            .disabled(!isEnabled)
            .accessibilityLabel("Clear \(title)")
            .accessibilityIdentifier("\(accessibilityIdentifierPrefix)_clear_button")
        }
    }
}

#Preview {
    VStack(spacing: Spacing.sm) {
        PickUpDropAddressRowView(
            title: "Pick Up from",
            addressText: "#123, HSK, Bangalore",
            isEnabled: true,
            canClear: true,
            accessibilityIdentifierPrefix: "pickup",
            onTapSelect: {},
            onTapClear: {}
        )
        PickUpDropAddressRowView(
            title: "Drop to",
            addressText: "",
            isEnabled: false,
            canClear: false,
            accessibilityIdentifierPrefix: "drop",
            onTapSelect: {},
            onTapClear: {}
        )
    }
    .padding(Spacing.md)
    .background(AppColors.primary)
}
