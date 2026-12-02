import SwiftUI

// MARK: - Colors

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }

    static let brand       = Color(hex: 0x0E7C7B)   // teal buttons / chips
    static let brandSoft   = Color(hex: 0xE4F3F2)
    static let ink         = Color(hex: 0x17212B)   // primary text
    static let muted       = Color(hex: 0x6B7682)   // secondary text
    static let line        = Color(hex: 0xE7EAEE)   // borders
    static let surface     = Color(hex: 0xF5F6F8)   // screen background
    static let danger      = Color(hex: 0xE5484D)
    static let dangerSoft  = Color(hex: 0xFDECEC)
    static let success     = Color(hex: 0x1F7A4D)
    static let successSoft = Color(hex: 0xE5F3EB)
    static let warning     = Color(hex: 0xE58A2B)
}

extension TimeZone {
    static let bahrain = TimeZone(identifier: "Asia/Bahrain")!
}

// MARK: - Date formatting

enum Fmt {
    private static func make(_ format: String) -> DateFormatter {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = .bahrain
        f.dateFormat = format
        return f
    }
    static let time     = make("h:mm a")            // 6:30 PM
    static let shortDay = make("EEE d MMM")         // Sat 14 Nov
    static let longDay  = make("EEEE d MMM yyyy")   // Saturday 14 Nov 2026
    static let month    = make("MMM")               // Nov
    static let day      = make("d")                 // 14
}

// MARK: - Button styles

struct PrimaryButtonStyle: ButtonStyle {
    var color: Color = .brand

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(color.opacity(configuration.isPressed ? 0.85 : 1),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct OutlineButtonStyle: ButtonStyle {
    var color: Color = .brand

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.line, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

// MARK: - Small reusable views

struct Chip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isSelected ? Color.white : Color.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(isSelected ? Color.brand : Color.white))
                .overlay(Capsule().stroke(isSelected ? Color.clear : Color.line))
        }
        .buttonStyle(.plain)
    }
}

struct SectionHeader: View {
    let title: String

    var body: some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.brand)
                .frame(width: 4, height: 18)
            Text(title)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.ink)
            Spacer()
        }
    }
}

struct Tag: View {
    let text: String
    var foreground: Color = .danger
    var background: Color = .dangerSoft

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 10, weight: .heavy))
            .tracking(0.6)
            .foregroundStyle(foreground)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(background, in: Capsule())
    }
}

/// Green check inside a soft halo — used on "You're going!" and "Listing Approved".
struct SuccessBadge: View {
    var color: Color = .success

    var body: some View {
        ZStack {
            Circle().fill(color.opacity(0.12)).frame(width: 96, height: 96)
            Circle().fill(color).frame(width: 56, height: 56)
            Image(systemName: "checkmark")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(.white)
        }
    }
}

/// Shows a real photo if one with `imageName` exists in Assets.xcassets,
/// otherwise a gradient + SF Symbol placeholder.
struct ArtworkView: View {
    let colors: [Color]
    let symbol: String
    var imageName: String? = nil
    var symbolSize: CGFloat = 20

    var body: some View {
        if let imageName, UIImage(named: imageName) != nil {
            Image(imageName)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                Image(systemName: symbol)
                    .font(.system(size: symbolSize, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
            }
        }
    }
}

struct CircleIconButton: View {
    let systemName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.ink)
                .frame(width: 36, height: 36)
                .background(Circle().fill(.white))
                .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
        }
        .buttonStyle(.plain)
    }
}

extension View {
    func cardStyle(radius: CGFloat = 16) -> some View {
        self
            .background(Color.white, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
    }
}
