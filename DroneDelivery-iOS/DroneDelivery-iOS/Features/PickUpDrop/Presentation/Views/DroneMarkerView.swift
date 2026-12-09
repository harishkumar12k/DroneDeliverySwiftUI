//
//  DroneMarkerView.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import SwiftUI

/// Animated map annotation view depicting the delivery drone oriented along its flight heading.
public struct DroneMarkerView: View {
    // MARK: - Constants

    private enum Constants {
        static let markerSize: CGFloat = 34
        static let haloSize: CGFloat = 46
        static let haloScaleActive: CGFloat = 1.15
    }

    // MARK: - Properties

    private let headingDegrees: Double
    private let isInFlight: Bool

    @State private var isPulsing: Bool = false

    // MARK: - Lifecycle

    /// Creates a drone marker view.
    /// - Parameters:
    ///   - headingDegrees: Compass heading in degrees where `0` points north.
    ///   - isInFlight: Enables subtle rotor pulse while mission is running.
    public init(headingDegrees: Double, isInFlight: Bool) {
        self.headingDegrees = headingDegrees
        self.isInFlight = isInFlight
    }

    // MARK: - Body

    public var body: some View {
        ZStack {
            if isInFlight {
                Circle()
                    .frame(width: Constants.haloSize, height: Constants.haloSize)
                    .background(AppColors.deliveryProgressGreen.opacity(0.28))
                    .clipShape(Circle())
                    .foregroundStyle(AppColors.deliveryProgressGreen.opacity(0.28))
                    .scaleEffect(isPulsing ? Constants.haloScaleActive : 1.0)
            }

            Image(systemName: "drone.fill")
                .font(.system(size: Constants.markerSize * 0.55, weight: .bold))
                .frame(width: Constants.markerSize, height: Constants.markerSize)
                .background(AppColors.primary)
                .clipShape(Circle())
                .foregroundStyle(.white)
                .overlay(
                    Circle()
                        .stroke(Color.white, lineWidth: 2)
                )
                .rotationEffect(.degrees(headingDegrees))
                .shadow(color: .black.opacity(0.25), radius: 4, x: 0, y: 2)
        }
        .task(id: isInFlight) {
            guard isInFlight else {
                isPulsing = false
                return
            }
            withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
        .accessibilityLabel("Delivery Drone")
        .accessibilityIdentifier("drone_map_marker")
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        DroneMarkerView(headingDegrees: 45, isInFlight: true)
        DroneMarkerView(headingDegrees: 0, isInFlight: false)
    }
    .padding(Spacing.xl)
}
