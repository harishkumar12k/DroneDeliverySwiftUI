# DroneDelivery iOS Application

## Overview
DroneDelivery iOS is a SwiftUI-based quick-commerce drone delivery application built with Swift 6 strict concurrency (`SWIFT_STRICT_CONCURRENCY = complete`), Clean Architecture, MVVM+C (Model-View-ViewModel + Coordinator), and Unidirectional Data Flow (UDF).

---

## Architecture & Design Patterns

The codebase strictly adheres to the engineering rules defined under `.agent/rules/ios-standards.md`:

```
┌────────────────────────────────────────────────────────┐
│                   Presentation Layer                   │
│      (SwiftUI Views, ViewModels, Coordinators)         │
└──────────────────────────┬─────────────────────────────┘
                           │ depends on
                           ▼
┌────────────────────────────────────────────────────────┐
│                      Domain Layer                      │
│      (Entities, Repository Protocols, Use Cases)       │
│               * Imports Foundation only *              │
└──────────────────────────▲─────────────────────────────┘
                           │ implemented by
┌──────────────────────────┴─────────────────────────────┐
│                       Data Layer                       │
│   (DTOs, Mappers, CoreLocation/MapKit, Repositories)   │
└────────────────────────────────────────────────────────┘
```

### Key Architectural Guidelines
1. **Pure Domain Layer:** Only imports `Foundation`. All domain models (`ProductCategory`, `ProductItem`, `HomeDashboard`, `Advertisement`, `DomainError`, `GeoCoordinate`, `DeliveryLocation`, `DeliveryStageType`, `DeliveryStageItem`, `DroneFlightProgress`, `DroneFlightConfiguration`, `LocationSearchResult`, `PickUpDropDomainError`) are immutable `Sendable` and `Equatable` value types.
2. **Stateless Mappers:** DTOs (`<Name>DTO`) and `Codable` mappings reside exclusively in `Data`. Stateless mappers (`<Name>Mapper.toDomain(_:)`, `LastDeliveryRecordMapper`, `MapKitLocationMapper`) transform external/storage models into pure domain entities before crossing into `Domain`.
3. **Single Responsibility Use Cases:** Each business action is encapsulated in a protocol and implementation (`GetHomeDashboardUseCase`, `GetDroneHubLocationUseCase`, `ResolveAddressUseCase`, `SearchDeliveryLocationsUseCase`, `ExecuteDroneDeliveryUseCase`, `GetLastSuccessfulDeliveryUseCase`).
4. **MVVM+C & UDF:**
   - **Single State Source of Truth:** `@Observable` `@MainActor` ViewModels expose `private(set) var state: <Feature>ViewState`.
   - **Single Action Entry Point:** `func send(_ action: <Feature>ViewAction)` processes all user intents deterministically.
   - **Coordinator Navigation & Persistence:** `HomeCoordinator` manages `NavigationPath` for Home routes; `PickUpDropCoordinator` retains `PickUpDropViewModel` across tab switches (`ZStack` hosting in `MainTabView`) and manages modal sheet routes (`PickUpDropRoute.locationPicker`).
5. **Dumb SwiftUI Views:** Views render immutable state and forward intents via `send(_:)`. All `View.body` implementations stay concise with extracted single-type subviews and `#Preview` blocks.
6. **Design System:** Uses typed design tokens (`Spacing`, `Radius`, `AppColors`, including `#396000` `allowedDeliveryZone` and `#8AB174` `deliveryProgressGreen`).

---

## Screen Flow & Navigation Hierarchy

```
MainTabView (ZStack-persisted Home & Pick Up/Drop + CustomTabBarView)
│
├── [Tab 0: Home] ── NavigationStack (managed by HomeCoordinator)
│   └── HomeView
│       ├── HomeNavigationBarView ───> InDevelopmentView("Address Selector" / "Cart")
│       ├── HomeSearchBarView ───────> InDevelopmentView("Search")
│       ├── HomeAdSliderView (16:9) ─> InDevelopmentView("<Ad Title>")
│       ├── HomeCategoryGridView ────> InDevelopmentView("<Category Title>")
│       ├── HomeDeliverySectionView ─> InDevelopmentView("2/5 Minutes Delivery" / "<Product>")
│       └── HomeQuoteView
│
├── [Tab 1: Pick Up/Drop] ── PickUpDropCoordinator (modal .sheet on PickUpDropRoute)
│   ├── PickUpDropView
│   │   ├── PickUpDropHeaderView (Hex #35385F)
│   │   │   ├── "Pick Up from" field (empty initially; clear button deletes BOTH Pick Up & Drop To)
│   │   │   └── "Drop to" field (empty & disabled until Pick Up is set; clear button deletes ONLY Drop To)
│   │   ├── Weight Note ("Note: Weight of product should be less than 1Kg")
│   │   ├── PickUpDropMapView (Apple MapKit)
│   │   │   ├── Drone Hub center (CoreLocation current location, fallback Bangalore hub)
│   │   │   ├── 1 km circumference overlay (#396000 @ alpha 0.5)
│   │   │   ├── Direct map tap coordinate resolution (Pick Up first, then Drop To)
│   │   │   ├── Straight-line MapPolyline (Hub -> Pick Up -> Drop To, plus Drop To -> Hub return)
│   │   │   └── Animated DroneMarkerView
│   │   └── PickUpDropActionSectionView
│   │       ├── State < 2 locations: "Please select address" prompt (+ last successful record if saved)
│   │       ├── State == 2 locations (idle): "Initiate Drone" button
│   │       ├── State inProgress: 9-stage PickUpDropTimelineView + #8AB174 "In Progress" badge
│   │       └── State completed: 9 completed stages + "Your last PickUp/Drop is Successful on <Date> and <Time>"
│   │
│   └── LocationPickerView (.sheet modal via PickUpDropRoute.locationPicker)
│       ├── Apple MapKit MKLocalSearch input & annotated LocationSearchResultRowView list
│       ├── Interactive MapKit 1 km zone circle (#396000 @ alpha 0.5) & tap-to-resolve pin
│       └── Zone validation banner (blocks > 1000 m selections) & Confirm button
│
├── [Tab 2: Order History] ── Centered Placeholder View ("Order History")
└── [Tab 3: Profile] ──────── Centered Placeholder View ("Profile")
```

### PickUp/Drop 9-Stage Operational Timeline (`30 m/s` Flight Speed)
1. **Drone Take OFF from Drone Hub** — `10 sec`
2. **In Transit to Pick Up location** — `distance(Hub -> Pick Up) / 30 s` straight-line animation
3. **Arrived and waiting for package** — `10 sec`
4. **Analysing the weight of product** — `10 sec`
5. **Examining surrounding to Take-OFF** — `10 sec`
6. **Drone Take OFF from Pick Up location** — `10 sec`
7. **Drone Transit to Drop Location** — `distance(Pick Up -> Drop To) / 30 s` straight-line animation
8. **Arrived and delivered the package** — `10 sec`
9. **Return to Drone Hub** — `distance(Drop To -> Hub) / 30 s` straight-line animation

---

## Directory Structure

```
DroneDelivery-iOS/
├── Core/
│   └── DesignSystem/
│       ├── AppColors.swift                 # Semantic colors (primary, allowedDeliveryZone #396000, deliveryProgressGreen #8AB174, validationError)
│       ├── Radius.swift                    # Corner radius tokens (small, button, card, large, capsule)
│       └── Spacing.swift                   # Layout spacing tokens (zero, xxxs..xxl)
│
├── Features/
│   ├── Home/
│   │   ├── Domain/                         # Entities, HomeRepository, GetHomeDashboardUseCase
│   │   ├── Data/                           # DTOs, Mappers, HomeRepositoryImpl
│   │   └── Presentation/                   # HomeCoordinator, HomeRoute, HomeViewModel, Home subviews
│   │
│   ├── PickUpDrop/
│   │   ├── Domain/
│   │   │   ├── Entities/
│   │   │   │   ├── DeliveryLocation.swift
│   │   │   │   ├── DeliveryStageItem.swift
│   │   │   │   ├── DeliveryStageStatus.swift
│   │   │   │   ├── DeliveryStageType.swift
│   │   │   │   ├── DroneFlightConfiguration.swift
│   │   │   │   ├── DroneFlightProgress.swift
│   │   │   │   ├── GeoCoordinate.swift
│   │   │   │   ├── LocationSearchResult.swift
│   │   │   │   └── PickUpDropDomainError.swift
│   │   │   ├── Repositories/
│   │   │   │   └── PickUpDropRepository.swift
│   │   │   └── UseCases/
│   │   │       ├── ExecuteDroneDeliveryUseCase.swift
│   │   │       ├── ExecuteDroneDeliveryUseCaseImpl.swift
│   │   │       ├── GetDroneHubLocationUseCase.swift
│   │   │       ├── GetDroneHubLocationUseCaseImpl.swift
│   │   │       ├── GetLastSuccessfulDeliveryUseCase.swift
│   │   │       ├── GetLastSuccessfulDeliveryUseCaseImpl.swift
│   │   │       ├── ResolveAddressUseCase.swift
│   │   │       ├── ResolveAddressUseCaseImpl.swift
│   │   │       ├── SearchDeliveryLocationsUseCase.swift
│   │   │       └── SearchDeliveryLocationsUseCaseImpl.swift
│   │   │
│   │   ├── Data/
│   │   │   ├── DTOs/
│   │   │   │   └── LastDeliveryRecordDTO.swift
│   │   │   ├── Mappers/
│   │   │   │   ├── LastDeliveryRecordMapper.swift
│   │   │   │   └── MapKitLocationMapper.swift
│   │   │   ├── Services/
│   │   │   │   ├── CoreLocationService.swift
│   │   │   │   ├── DeliveryHistoryStoring.swift
│   │   │   │   ├── LocationProviding.swift
│   │   │   │   ├── MapKitLocationService.swift
│   │   │   │   ├── MapKitLocationServicing.swift
│   │   │   │   └── UserDefaultsDeliveryStore.swift
│   │   │   └── Repositories/
│   │   │       └── PickUpDropRepositoryImpl.swift
│   │   │
│   │   └── Presentation/
│   │       ├── Coordinator/
│   │       │   ├── PickUpDropCoordinator.swift
│   │       │   └── PickUpDropRoute.swift
│   │       ├── ViewModel/
│   │       │   ├── LocationPickerViewAction.swift
│   │       │   ├── LocationPickerViewModel.swift
│   │       │   ├── LocationPickerViewState.swift
│   │       │   ├── LocationSelectionMode.swift
│   │       │   ├── PickUpDropMissionStatus.swift
│   │       │   ├── PickUpDropTextFormatter.swift
│   │       │   ├── PickUpDropViewAction.swift
│   │       │   ├── PickUpDropViewModel.swift
│   │       │   └── PickUpDropViewState.swift
│   │       └── Views/
│   │           ├── DroneMarkerView.swift
│   │           ├── LocationPickerView.swift
│   │           ├── LocationSearchResultRowView.swift
│   │           ├── PickUpDropActionSectionView.swift
│   │           ├── PickUpDropAddressRowView.swift
│   │           ├── PickUpDropHeaderView.swift
│   │           ├── PickUpDropMapView.swift
│   │           ├── PickUpDropStageRowView.swift
│   │           ├── PickUpDropTimelineView.swift
│   │           ├── PickUpDropView.swift
│   │           └── Preview/PreviewPickUpDropRepository.swift
│   │
│   └── MainTab/
│       └── Presentation/
│           └── Views/
│               ├── AppTab.swift
│               ├── CustomTabBarView.swift
│               └── MainTabView.swift
│
├── Assets.xcassets/
├── ContentView.swift
└── DroneDelivery_iOSApp.swift

DroneDelivery-iOSTests/
├── DroneDelivery_iOSTests.swift
└── Features/
    └── PickUpDrop/
        ├── Mocks/MockPickUpDropRepository.swift
        └── Tests/
            ├── ExecuteDroneDeliveryUseCaseTests.swift
            ├── LocationPickerViewModelTests.swift
            ├── PickUpDropViewModelTests.swift
            └── ResolveAddressUseCaseTests.swift
```

---

## Testing
Unit tests use Apple's `Testing` framework (`DroneDelivery-iOSTests`) covering:
- **Zone Perimeter Validation (`ResolveAddressUseCaseTests`)**: Accepts <= 1,000 m and throws `PickUpDropDomainError.outsideDeliveryZone` beyond 1 km.
- **9-Stage Flight Engine (`ExecuteDroneDeliveryUseCaseTests`)**: Verifies exact 9 operational stages, `10s` stationary timings, `distance / 30.0` transit timings, straight-line coordinate progression, and completion timestamp persistence.
- **Unidirectional State Machine (`PickUpDropViewModelTests`, `LocationPickerViewModelTests`)**: Verifies initial empty addresses, Drop To disable/enable locking, asymmetrical cross-clear behavior, `"Please select address"` / `"Initiate Drone"` transitions, out-of-zone search rejection, and completion message formatting.
