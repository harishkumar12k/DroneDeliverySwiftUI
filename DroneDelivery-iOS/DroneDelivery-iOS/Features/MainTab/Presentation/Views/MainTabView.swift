//
//  MainTabView.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 13/11/26.
//

import SwiftUI

/// Main application screen managing tab navigation and hosting feature coordinators.
public struct MainTabView: View {
    // MARK: - Properties

    @State private var selectedTab: AppTab = .home
    @State private var homeCoordinator: HomeCoordinator
    @State private var pickUpDropCoordinator: PickUpDropCoordinator

    // MARK: - Lifecycle

    /// Creates the root tabbed shell with optional injected feature coordinators.
    @MainActor
    public init(
        homeCoordinator: HomeCoordinator? = nil,
        pickUpDropCoordinator: PickUpDropCoordinator? = nil
    ) {
        let resolvedHomeCoordinator = homeCoordinator ?? HomeCoordinator(
            getHomeDashboardUseCase: GetHomeDashboardUseCaseImpl(
                repository: HomeRepositoryImpl()
            )
        )
        _homeCoordinator = State(initialValue: resolvedHomeCoordinator)

        let resolvedPickUpDropCoordinator: PickUpDropCoordinator
        if let pickUpDropCoordinator {
            resolvedPickUpDropCoordinator = pickUpDropCoordinator
        } else {
            let pickUpDropRepository = PickUpDropRepositoryImpl()
            resolvedPickUpDropCoordinator = PickUpDropCoordinator(
                getDroneHubLocationUseCase: GetDroneHubLocationUseCaseImpl(repository: pickUpDropRepository),
                resolveAddressUseCase: ResolveAddressUseCaseImpl(repository: pickUpDropRepository),
                searchDeliveryLocationsUseCase: SearchDeliveryLocationsUseCaseImpl(repository: pickUpDropRepository),
                executeDroneDeliveryUseCase: ExecuteDroneDeliveryUseCaseImpl(repository: pickUpDropRepository),
                getLastSuccessfulDeliveryUseCase: GetLastSuccessfulDeliveryUseCaseImpl(repository: pickUpDropRepository)
            )
        }
        _pickUpDropCoordinator = State(initialValue: resolvedPickUpDropCoordinator)
    }

    // MARK: - Body

    public var body: some View {
        VStack(spacing: Spacing.zero) {
            tabContentSection
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            CustomTabBarView(selectedTab: $selectedTab)
        }
        .background(AppColors.primary)
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    // MARK: - Subviews

    private var tabContentSection: some View {
        ZStack {
            homeTabContent
                .opacity(selectedTab == .home ? 1 : 0)
                .allowsHitTesting(selectedTab == .home)
                .accessibilityHidden(selectedTab != .home)

            pickUpDropTabContent
                .opacity(selectedTab == .pickUpDown ? 1 : 0)
                .allowsHitTesting(selectedTab == .pickUpDown)
                .accessibilityHidden(selectedTab != .pickUpDown)

            if selectedTab == .orderHistory {
                dummyTabCenterView(title: "Order History")
            }

            if selectedTab == .profile {
                dummyTabCenterView(title: "Profile")
            }
        }
    }

    private var homeTabContent: some View {
        NavigationStack(path: $homeCoordinator.navigationPath) {
            homeCoordinator.makeHomeView()
                .navigationDestination(for: HomeRoute.self) { route in
                    switch route {
                    case .inDevelopment(let title):
                        InDevelopmentView(title: title)
                    case .cart:
                        InDevelopmentView(title: "Cart")
                    }
                }
        }
    }

    private var pickUpDropTabContent: some View {
        pickUpDropCoordinator.makePickUpDropView()
            .sheet(item: $pickUpDropCoordinator.presentedRoute) { route in
                switch route {
                case .locationPicker(let mode):
                    pickUpDropCoordinator.makeLocationPickerView(for: mode)
                }
            }
    }

    private func dummyTabCenterView(title: String) -> some View {
        VStack {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.primary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background)
    }
}

#Preview {
    MainTabView()
}
