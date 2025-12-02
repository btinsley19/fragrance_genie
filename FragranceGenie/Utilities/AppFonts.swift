import SwiftUI

extension Font {
    /// Custom font family: "Martina Plantijn Test", Georgia, sans-serif
    static func appFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        // Try custom font first, fallback to system font with Georgia-like characteristics
        if let customFont = UIFont(name: "Martina Plantijn Test", size: size) {
            return Font(customFont).weight(weight)
        } else {
            // Fallback to system font with serif design (similar to Georgia)
            return .system(size: size, weight: weight, design: .serif)
        }
    }
    
    /// Large title with custom font
    static var appLargeTitle: Font {
        appFont(size: 34, weight: .bold)
    }
    
    /// Title with custom font
    static var appTitle: Font {
        appFont(size: 28, weight: .semibold)
    }
    
    /// Title 2 with custom font
    static var appTitle2: Font {
        appFont(size: 22, weight: .semibold)
    }
    
    /// Title 3 with custom font
    static var appTitle3: Font {
        appFont(size: 20, weight: .semibold)
    }
    
    /// Headline with custom font
    static var appHeadline: Font {
        appFont(size: 17, weight: .semibold)
    }
    
    /// Body with custom font
    static var appBody: Font {
        appFont(size: 17, weight: .regular)
    }
    
    /// Subheadline with custom font
    static var appSubheadline: Font {
        appFont(size: 15, weight: .regular)
    }
    
    /// Caption with custom font
    static var appCaption: Font {
        appFont(size: 12, weight: .regular)
    }
}

