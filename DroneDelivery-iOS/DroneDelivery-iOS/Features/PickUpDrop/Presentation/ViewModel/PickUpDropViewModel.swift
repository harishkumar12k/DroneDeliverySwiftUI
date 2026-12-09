//
//  PickUpDropViewModel.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation
import Observation

/// Unidirectional `@MainActor` ViewModel driving address selection, 1 km zone validation, and 9-stage drone animation.
@Observable
@MainActor
public final class PickUpDropViewModel {
    // MARK: - Constants

    private enum Constants {
        static let completionPrefix = "Your last PickUp/Drop is Successful on"
    }

    // MARK: - Properties

    /// Current immutable UI state snapshot
    public private(set) var state: PickUpDropViewState
    /// Route callback observed by ``PickUpDropCoordinator``
    public var onRoute: ((PickUpDropRoute) -> Void)?

    private let getDroneHubLocationUseCase: GetDroneHubLocationUseCase
    private let resolveAddressUseCase: ResolveAddressUseCase
    private let executeDroneDeliveryUseCase: ExecuteDroneDeliveryUseCase
    private let getLastSuccessfulDeliveryUseCase: GetLastSuccessfulDeliveryUseCase

    private var initializationTask: Task<Void, Never>?
    private var mapTapResolutionTask: Task<Void, Never>?
    private var flightMissionTask: Task<Void, Never>?

    // MARK: - Lifecycle

    /// Creates the PickUpDrop ViewModel with injected Domain Use Cases.
    public init(
        getDroneHubLocationUseCase: GetDroneHubLocationUseCase,
        resolveAddressUseCase: ResolveAddressUseCase,
        executeDroneDeliveryUseCase: ExecuteDroneDeliveryUseCase,
        getLastSuccessfulDeliveryUseCase: GetLastSuccessfulDeliveryUseCase,
        initialConfiguration: DroneFlightConfiguration = .standard
    ) {
        self.getDroneHubLocationUseCase = getDroneHubLocationUseCase
        self.resolveAddressUseCase = resolveAddressUseCase
        self.executeDroneDeliveryUseCase = executeDroneDeliveryUseCase
        self.getLastSuccessfulDeliveryUseCase = getLastSuccessfulDeliveryUseCase
        self.state = PickUpDropViewState(allowedRadiusMeters: initialConfiguration.allowedRadiusMeters)
    }

    // MARK: - Public Methods

    /// Single entry point processing all UI actions in deterministic unidirectional flow.
    /// - Parameter action: The incoming user or lifecycle action.
    public func send(_ action: PickUpDropViewAction) {
        switch action {
        case .didAppear:
            loadInitialDataIfNeeded()

        case .didDisappear:
            cancelAllTasks()

        case .didTapPickupField:
            guard state.isPickupSelectionEnabled else { return }
            onRoute?(.locationPicker(.pickup))

        case .didTapDropField:
            guard state.isDropSelectionEnabled else { return }
            onRoute?(.locationPicker(.drop))

        case .didTapClearPickup:
            clearPickupAndDropAddresses()

        case .didTapClearDrop:
            clearDropAddressOnly()

        case .didSelectLocation(let location, let mode):
            applySelectedLocation(location, mode: mode)

        case .didTapMapCoordinate(let coordinate):
            resolveMapTapCoordinate(coordinate)

        case .didTapInitiateDrone:
            initiateDroneMission()

        case .didDismissError:
            updateState(errorMessage: .some(nil))
        }
    }

    // MARK: - Private Helpers

    private func loadInitialDataIfNeeded() {
        guard !state.hasLoadedInitialData, initializationTask == nil else { return }

        initializationTask = Task { @MainActor [weak self] in
            guard let self else { return }
            async let hubCoordinate = self.getDroneHubLocationUseCase.execute()
            async let lastCompletedDate = self.getLastSuccessfulDeliveryUseCase.execute()

            let resolvedHub = await hubCoordinate
            let resolvedLastDate = await lastCompletedDate
            guard !Task.isCancelled else { return }

            let formattedLastMessage = resolvedLastDate.map(self.formatCompletionMessage)
            let updatedDroneCoordinate = self.state.missionStatus == .idle
                ? resolvedHub
                : self.state.droneCoordinate

            self.updateState(
                droneHubCoordinate: resolvedHub,
                droneCoordinate: updatedDroneCoordinate,
                lastSuccessfulDeliveryMessage: .some(formattedLastMessage),
                hasLoadedInitialData: true
            )
            self.initializationTask = nil
        }
    }

    private func clearPickupAndDropAddresses() {
        guard state.missionStatus != .inProgress else { return }
        mapTapResolutionTask?.cancel()
        mapTapResolutionTask = nil

        updateState(
            pickupLocation: .some(nil),
            dropLocation: .some(nil),
            missionStatus: .idle,
            stages: [],
            currentStage: .some(nil),
            droneCoordinate: state.droneHubCoordinate,
            droneHeadingDegrees: 0,
            remainingStageTimeText: "",
            errorMessage: .some(nil),
            isResolvingMapTap: false
        )
    }

    private func clearDropAddressOnly() {
        guard state.missionStatus != .inProgress else { return }
        mapTapResolutionTask?.cancel()
        mapTapResolutionTask = nil

        updateState(
            dropLocation: .some(nil),
            missionStatus: .idle,
            stages: [],
            currentStage: .some(nil),
            droneCoordinate: state.droneHubCoordinate,
            droneHeadingDegrees: 0,
            remainingStageTimeText: "",
            errorMessage: .some(nil),
            isResolvingMapTap: false
        )
    }

    private func applySelectedLocation(_ location: DeliveryLocation, mode: LocationSelectionMode) {
        switch mode {
        case .pickup:
            updateState(
                pickupLocation: .some(location),
                missionStatus: .idle,
                stages: [],
                currentStage: .some(nil),
                droneCoordinate: state.droneHubCoordinate,
                droneHeadingDegrees: 0,
                remainingStageTimeText: "",
                errorMessage: .some(nil)
            )
        case .drop:
            guard state.pickupLocation != nil else { return }
            updateState(
                dropLocation: .some(location),
                missionStatus: .idle,
                stages: [],
                currentStage: .some(nil),
                droneCoordinate: state.droneHubCoordinate,
                droneHeadingDegrees: 0,
                remainingStageTimeText: "",
                errorMessage: .some(nil)
            )
        }
    }

    private func resolveMapTapCoordinate(_ coordinate: GeoCoordinate) {
        guard state.missionStatus != .inProgress else { return }

        let targetMode: LocationSelectionMode?
        if state.pickupLocation == nil {
            targetMode = .pickup
        } else if state.dropLocation == nil {
            targetMode = .drop
        } else {
            targetMode = nil
        }

        guard let resolvedMode = targetMode else { return }

        mapTapResolutionTask?.cancel()
        let hubCoordinate = state.droneHubCoordinate
        updateState(errorMessage: .some(nil), isResolvingMapTap: true)

        mapTapResolutionTask = Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                let location = try await self.resolveAddressUseCase.execute(
                    coordinate: coordinate,
                    hubCoordinate: hubCoordinate
                )
                guard !Task.isCancelled else { return }
                self.updateState(isResolvingMapTap: false)
                self.applySelectedLocation(location, mode: resolvedMode)
            } catch {
                guard !Task.isCancelled else { return }
                self.updateState(
                    errorMessage: .some(error.localizedDescription),
                    isResolvingMapTap: false
                )
            }
            self.mapTapResolutionTask = nil
        }
    }

    private func initiateDroneMission() {
        guard state.canInitiateDrone,
              let pickupLocation = state.pickupLocation,
              let dropLocation = state.dropLocation else {
            return
        }

        mapTapResolutionTask?.cancel()
        mapTapResolutionTask = nil
        flightMissionTask?.cancel()

        let hubCoordinate = state.droneHubCoordinate
        let initialSchedule = executeDroneDeliveryUseCase.makeStageSchedule(
            hubCoordinate: hubCoordinate,
            pickupCoordinate: pickupLocation.coordinate,
            dropCoordinate: dropLocation.coordinate
        )

        updateState(
            missionStatus: .inProgress,
            stages: initialSchedule,
            currentStage: .some(.takeOffFromHub),
            droneCoordinate: hubCoordinate,
            droneHeadingDegrees: hubCoordinate.bearingDegrees(to: pickupLocation.coordinate),
            remainingStageTimeText: formatRemainingSeconds(initialSchedule.first?.durationSeconds ?? 0),
            errorMessage: .some(nil)
        )

        flightMissionTask = Task { @MainActor [weak self] in
            guard let self else { return }
            let stream = self.executeDroneDeliveryUseCase.execute(
                hubCoordinate: hubCoordinate,
                pickupCoordinate: pickupLocation.coordinate,
                dropCoordinate: dropLocation.coordinate
            )

            for await progress in stream {
                guard !Task.isCancelled else { return }
                self.applyFlightProgress(progress)
            }

            guard !Task.isCancelled else { return }
            self.flightMissionTask = nil
        }
    }

    private func applyFlightProgress(_ progress: DroneFlightProgress) {
        if progress.isCompleted {
            let completionDate = progress.completedAt ?? Date()
            updateState(
                missionStatus: .completed,
                stages: progress.stages,
                currentStage: .some(progress.currentStage),
                droneCoordinate: progress.droneCoordinate,
                droneHeadingDegrees: progress.droneHeadingDegrees,
                remainingStageTimeText: "",
                lastSuccessfulDeliveryMessage: .some(formatCompletionMessage(completionDate))
            )
        } else {
            updateState(
                missionStatus: .inProgress,
                stages: progress.stages,
                currentStage: .some(progress.currentStage),
                droneCoordinate: progress.droneCoordinate,
                droneHeadingDegrees: progress.droneHeadingDegrees,
                remainingStageTimeText: formatRemainingSeconds(progress.currentStageRemainingSeconds)
            )
        }
    }

    private func cancelAllTasks() {
        initializationTask?.cancel()
        initializationTask = nil
        mapTapResolutionTask?.cancel()
        mapTapResolutionTask = nil
        flightMissionTask?.cancel()
        flightMissionTask = nil
    }

    private func formatRemainingSeconds(_ seconds: TimeInterval) -> String {
        "\(Int(ceil(max(seconds, 0))))s"
    }

    private func formatCompletionMessage(_ date: Date) -> String {
        let dateText = date.formatted(date: .abbreviated, time: .omitted)
        let timeText = date.formatted(date: .omitted, time: .shortened)
        return "\(Constants.completionPrefix) \(dateText) and \(timeText)"
    }

    private func updateState(
        droneHubCoordinate: GeoCoordinate? = nil,
        pickupLocation: DeliveryLocation?? = nil,
        dropLocation: DeliveryLocation?? = nil,
        missionStatus: PickUpDropMissionStatus? = nil,
        stages: [DeliveryStageItem]? = nil,
        currentStage: DeliveryStageType?? = nil,
        droneCoordinate: GeoCoordinate? = nil,
        droneHeadingDegrees: Double? = nil,
        remainingStageTimeText: String? = nil,
        lastSuccessfulDeliveryMessage: String?? = nil,
        errorMessage: String?? = nil,
        hasLoadedInitialData: Bool? = nil,
        isResolvingMapTap: Bool? = nil
    ) {
        state = PickUpDropViewState(
            droneHubCoordinate: droneHubCoordinate ?? state.droneHubCoordinate,
            allowedRadiusMeters: state.allowedRadiusMeters,
            pickupLocation: pickupLocation ?? state.pickupLocation,
            dropLocation: dropLocation ?? state.dropLocation,
            missionStatus: missionStatus ?? state.missionStatus,
            stages: stages ?? state.stages,
            currentStage: currentStage ?? state.currentStage,
            droneCoordinate: droneCoordinate ?? state.droneCoordinate,
            droneHeadingDegrees: droneHeadingDegrees ?? state.droneHeadingDegrees,
            remainingStageTimeText: remainingStageTimeText ?? state.remainingStageTimeText,
            lastSuccessfulDeliveryMessage: lastSuccessfulDeliveryMessage ?? state.lastSuccessfulDeliveryMessage,
            errorMessage: errorMessage ?? state.errorMessage,
            hasLoadedInitialData: hasLoadedInitialData ?? state.hasLoadedInitialData,
            isResolvingMapTap: isResolvingMapTap ?? state.isResolvingMapTap
        )
    }
}
