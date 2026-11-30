//
//  Copyright © 2024 Hidden Spectrum, LLC.
//

import SwiftUI


public struct ColorSemanticsMap<CR: ColorRoleProvider, ACC: AssetCatalogColorProvider>: Sendable {
    
    // MARK: Internal
    
    @usableFromInline let colorSets: [ColorSet<ACC>?]
    
    // MARK: Lifecycle
    
    public init(_ map: [ColorSet<ACC>: [CR]] = [:]) {
        var colorSets: [ColorSet<ACC>?] = []
        for (colorSet, colorRoles) in map {
            for colorRole in colorRoles {
                Self.store(colorSet, for: colorRole, in: &colorSets)
            }
        }
        self.colorSets = colorSets
    }
    
    init(colorSets: [ColorSet<ACC>?]) {
        self.colorSets = colorSets
    }
    
    // MARK: Registering Colors
    
    public func register(_ colorSet: ColorSet<ACC>, for semanticColors: [CR]) -> Self {
        var colorSets = self.colorSets
        for semanticColor in semanticColors {
            guard self.colorSet(for: semanticColor) == nil else {
                assertionFailure("Semantic color already registered: \(semanticColor)")
                return self
            }
            Self.store(colorSet, for: semanticColor, in: &colorSets)
        }
        return .init(colorSets: colorSets)
    }
    
    // MARK: Getting Colors
    
    @inlinable
    public func color(for colorRole: CR) -> Color {
        guard let colorSet = colorSet(for: colorRole) else {
            assertionFailure("No ColorSet registered for semantic color: \(colorRole)")
            return .red
        }
        return colorSet.base
    }
    
    @inlinable
    public func color(for colorRole: CR, vibrant: Bool) -> Color {
        guard let colorSet = colorSet(for: colorRole) else {
            assertionFailure("No ColorSet registered for semantic color: \(colorRole)")
            return .red
        }
        guard let vibrantColor = colorSet.vibrant else {
            assertionFailure("No vibrant color in ColorSet for semantic color: \(colorRole)")
            return .red
        }
        return vibrant ? vibrantColor : colorSet.base
    }
    
    // MARK: Storage
    
    @inlinable
    func colorSet(for colorRole: CR) -> ColorSet<ACC>? {
        let index = colorRole.rawValue
        guard colorSets.indices.contains(index) else {
            return nil
        }
        return colorSets[index]
    }
    
    private static func store(_ colorSet: ColorSet<ACC>, for colorRole: CR, in colorSets: inout [ColorSet<ACC>?]) {
        let index = colorRole.rawValue
        precondition(index >= 0, "ColorRoleProvider raw values must be non-negative: \(colorRole)")
        if index >= colorSets.count {
            colorSets.append(contentsOf: repeatElement(nil, count: index - colorSets.count + 1))
        }
        colorSets[index] = colorSet
    }
}
