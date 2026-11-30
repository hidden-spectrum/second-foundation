//
//  Copyright © 2024 Hidden Spectrum, LLC.
//

import SwiftUI


public struct ColorSemanticsMap<CR: ColorRoleProvider, ACC: AssetCatalogColorProvider>: Sendable {
    
    // MARK: Internal
    
    @usableFromInline let colorSets: [CR: ColorSet<ACC>]
    
    // MARK: Lifecycle
    
    public init(_ map: [ColorSet<ACC>: [CR]] = [:]) {
        var colorSets: [CR: ColorSet<ACC>] = [:]
        for (colorSet, colorRoles) in map {
            for colorRole in colorRoles {
                colorSets[colorRole] = colorSet
            }
        }
        self.colorSets = colorSets
    }
    
    init(colorSets: [CR: ColorSet<ACC>]) {
        self.colorSets = colorSets
    }
    
    // MARK: Registering Colors
    
    public func register(_ colorSet: ColorSet<ACC>, for semanticColors: [CR]) -> Self {
        var colorSets = self.colorSets
        for semanticColor in semanticColors {
            guard colorSets[semanticColor] == nil else {
                assertionFailure("Semantic color already registered: \(semanticColor)")
                return self
            }
            colorSets[semanticColor] = colorSet
        }
        return .init(colorSets: colorSets)
    }
    
    // MARK: Getting Colors
    
    @inlinable
    public func color(for colorRole: CR) -> Color {
        guard let colorSet = colorSets[colorRole] else {
            assertionFailure("No ColorSet registered for semantic color: \(colorRole)")
            return .red
        }
        return colorSet.base
    }
    
    @inlinable
    public func color(for colorRole: CR, vibrant: Bool) -> Color {
        guard let colorSet = colorSets[colorRole] else {
            assertionFailure("No ColorSet registered for semantic color: \(colorRole)")
            return .red
        }
        guard let vibrantColor = colorSet.vibrant else {
            assertionFailure("No vibrant color in ColorSet for semantic color: \(colorRole)")
            return .red
        }
        return vibrant ? vibrantColor : colorSet.base
    }
}
