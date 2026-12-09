//
//  AppColors.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 13/11/26.
//

import SwiftUI

/// Semantic color tokens conforming to design system specifications.
public enum AppColors {
    /// Primary brand color loaded from asset catalog
    public static let primary: Color = Color("primary")
    /// Primary text color loaded from asset catalog
    public static let textLight: Color = Color("textLight")
    /// Primary text color loaded from asset catalog
    public static let textDark: Color = Color("textDark")
    /// Search bar background color loaded from asset catalog
    public static let searchBarBackground: Color = Color("searchBar")
    /// Neutral background color for screens and content
    public static let background: Color = Color(uiColor: .systemBackground)
    /// Card border color
    public static let cardBorder: Color = Color(uiColor: .systemGray4)
    /// Tag green background for discount badges
    public static let badgeBackground: Color = Color(red: 0.85, green: 0.95, blue: 0.85)
    /// Tag green text color for discount badges
    public static let badgeText: Color = Color(red: 0.15, green: 0.55, blue: 0.2)
    /// Strikethrough price color
    public static let strikethroughPrice: Color = Color(uiColor: .secondaryLabel)
    /// Light gray unselected tab color
    public static let tabUnselected: Color = Color(uiColor: .lightGray)
    /// White selected tab color
    public static let tabSelected: Color = Color.white
    /// Highlight color (#396000) for 1 km Drone Hub delivery zone circumference
    public static let allowedDeliveryZone: Color = Color(
        red: 57.0 / 255.0,
        green: 96.0 / 255.0,
        blue: 0.0 / 255.0
    )
    /// Green accent color (#8AB174) for PickUpDrop timeline and in-progress badge
    public static let deliveryProgressGreen: Color = Color(
        red: 138.0 / 255.0,
        green: 177.0 / 255.0,
        blue: 116.0 / 255.0
    )
    /// Validation error accent color
    public static let validationError: Color = Color(uiColor: .systemRed)
}
