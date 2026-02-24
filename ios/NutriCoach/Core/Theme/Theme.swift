import SwiftUI

enum Theme {
    enum Colors {
        static let primary = Color(red: 0.22, green: 0.70, blue: 0.45) // Fresh green
        static let secondary = Color(red: 0.96, green: 0.65, blue: 0.14) // Warm orange
        static let accent = Color(red: 0.20, green: 0.49, blue: 0.96) // Blue
        static let background = Color(uiColor: .systemBackground)
        static let secondaryBackground = Color(uiColor: .secondarySystemBackground)
        static let textPrimary = Color(uiColor: .label)
        static let textSecondary = Color(uiColor: .secondaryLabel)
        static let destructive = Color.red
        static let success = Color.green
        static let warning = Color.orange

        // Macro colors
        static let protein = Color(red: 0.35, green: 0.56, blue: 0.96)
        static let carbs = Color(red: 0.96, green: 0.75, blue: 0.20)
        static let fat = Color(red: 0.93, green: 0.42, blue: 0.36)
        static let fiber = Color(red: 0.56, green: 0.80, blue: 0.44)
    }

    enum Fonts {
        static let largeTitle = Font.system(.largeTitle, design: .rounded, weight: .bold)
        static let title = Font.system(.title2, design: .rounded, weight: .semibold)
        static let headline = Font.system(.headline, design: .rounded, weight: .semibold)
        static let body = Font.system(.body, design: .default)
        static let caption = Font.system(.caption, design: .default)
        static let macroValue = Font.system(.title3, design: .rounded, weight: .bold)
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }

    enum Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
    }
}
