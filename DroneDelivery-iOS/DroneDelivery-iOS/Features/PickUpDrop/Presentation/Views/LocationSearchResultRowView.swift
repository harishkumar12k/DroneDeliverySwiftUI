//
//  LocationSearchResultRowView.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import SwiftUI

/// Candidate address row inside the Apple MapKit location picker list showing distance and zone eligibility.
public struct LocationSearchResultRowView: View {
    // MARK: - Constants

    private enum Constants {
        static let disabledOpacity: Double = 0.6
    }

    // MARK: - Properties

    private let result: LocationSearchResult
    private let onTapSelect: () -> Void

    // MARK: - Lifecycle

    /// Creates a search result row view.
    /// - Parameters:
    ///   - result: MapKit search candidate model.
    ///   - onTapSelect: Callback triggered when tapped.
    public init(result: LocationSearchResult, onTapSelect: @escaping () -> Void) {
        self.result = result
        self.onTapSelect = onTapSelect
    }

    // MARK: - Body

    public var body: some View {
        Button(action: onTapSelect) {
            HStack(spacing: Spacing.sm) {
                Image(systemName: result.isWithinAllowedZone ? "mappin.circle.fill" : "exclamationmark.triangle.fill")
                    .font(.title3)
                    .foregroundStyle(result.isWithinAllowedZone ? AppColors.deliveryProgressGreen : AppColors.validationError)

                VStack(alignment: .leading, spacing: Spacing.xxxs) {
                    Text(result.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.textLight)

                    Text(result.address)
                        .font(.caption)
                        .lineLimit(2)
                        .foregroundStyle(AppColors.strikethroughPrice)

                    Text(zoneSubtitleText)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(result.isWithinAllowedZone ? AppColors.deliveryProgressGreen : AppColors.validationError)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .background(AppColors.background)
        }
        .buttonStyle(.plain)
        .opacity(result.isWithinAllowedZone ? 1.0 : Constants.disabledOpacity)
    }

    private var zoneSubtitleText: String {
        let distanceText = PickUpDropTextFormatter.formatDistance(meters: result.distanceFromHubMeters)
        return result.isWithinAllowedZone ? "\(distanceText) • Within 1 km zone" : "\(distanceText) • Outside 1 km zone"
    }
}

#Preview {
    VStack(spacing: Spacing.zero) {
        LocationSearchResultRowView(
            result: LocationSearchResult(
                title: "HSK Park",
                address: "Main Road, HSK, Bangalore",
                coordinate: GeoCoordinate(latitude: 12.914, longitude: 77.646),
                distanceFromHubMeters: 350,
                isWithinAllowedZone: true
            ),
            onTapSelect: {}
        )
        LocationSearchResultRowView(
            result: LocationSearchResult(
                title: "Outer Mall",
                address: "Outer Ring Road, Bangalore",
                coordinate: GeoCoordinate(latitude: 12.930, longitude: 77.660),
                distanceFromHubMeters: 2_300,
                isWithinAllowedZone: false
            ),
            onTapSelect: {}
        )
    }
}
