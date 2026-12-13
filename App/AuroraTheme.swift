import SwiftUI
import ClearMyiPhoneCore

public enum AppTab: String, CaseIterable, Identifiable, Sendable {
    case declutter
    case similar
    case files
    case shield
    case health

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .declutter: return "Declutter"
        case .similar: return "Similar"
        case .files: return "Files"
        case .shield: return "Shield"
        case .health: return "Health"
        }
    }

    public func localizedTitle(in locale: AppLocale) -> String {
        switch self {
        case .declutter: return AppLocalizer.string(.tabDeclutter, locale: locale)
        case .similar: return AppLocalizer.string(.tabSimilar, locale: locale)
        case .files: return AppLocalizer.string(.tabFiles, locale: locale)
        case .shield: return AppLocalizer.string(.tabShield, locale: locale)
        case .health: return AppLocalizer.string(.tabHealth, locale: locale)
        }
    }

    public func localizedHeaderSubtitle(in locale: AppLocale) -> String {
        switch self {
        case .declutter: return AppLocalizer.string(.headerSubtitleDeclutter, locale: locale)
        case .similar: return AppLocalizer.string(.headerSubtitleSimilar, locale: locale)
        case .files: return AppLocalizer.string(.headerSubtitleFiles, locale: locale)
        case .shield: return AppLocalizer.string(.headerSubtitleShield, locale: locale)
        case .health: return AppLocalizer.string(.headerSubtitleHealth, locale: locale)
        }
    }

    public var symbolName: String {
        switch self {
        case .declutter: return "sparkles.rectangle.stack.fill"
        case .similar: return "square.on.square.badge.person.crop"
        case .files: return "folder.fill.badge.gearshape"
        case .shield: return "checkmark.shield.fill"
        case .health: return "waveform.path.ecg.rectangle.fill"
        }
    }

    public var primaryAurora: Color {
        switch self {
        case .declutter: return Color(red: 0.62, green: 0.28, blue: 0.98) // Violet
        case .similar:   return Color(red: 0.31, green: 0.36, blue: 0.96) // Indigo
        case .files:     return Color(red: 0.97, green: 0.43, blue: 0.16) // Coral
        case .shield:    return Color(red: 0.14, green: 0.52, blue: 0.98) // Sapphire
        case .health:    return Color(red: 0.07, green: 0.74, blue: 0.54) // Emerald
        }
    }

    public var secondaryAurora: Color {
        switch self {
        case .declutter: return Color(red: 0.94, green: 0.30, blue: 0.62) // Pink
        case .similar:   return Color(red: 0.04, green: 0.74, blue: 0.86) // Cyan
        case .files:     return Color(red: 0.96, green: 0.66, blue: 0.14) // Amber
        case .shield:    return Color(red: 0.20, green: 0.84, blue: 0.94) // Sky Cyan
        case .health:    return Color(red: 0.08, green: 0.72, blue: 0.74) // Teal
        }
    }

    public var accentGradient: LinearGradient {
        LinearGradient(
            colors: [primaryAurora, secondaryAurora],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    public var heroMetricGradient: LinearGradient {
        LinearGradient(
            colors: [.white, Color.white.opacity(0.92), secondaryAurora.opacity(0.9)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

public enum AuroraPalette {
    /// Deep obsidian dark canvas (#090a14)
    public static let obsidianCanvas = Color(red: 9.0 / 255.0, green: 10.0 / 255.0, blue: 20.0 / 255.0)
    public static let elevatedSurface = Color(red: 18.0 / 255.0, green: 20.0 / 255.0, blue: 36.0 / 255.0)
    public static let cardFill = Color.white.opacity(0.055)
    public static let textPrimary = Color.white
    public static let textSecondary = Color.white.opacity(0.68)
    public static let textMuted = Color.white.opacity(0.46)
    public static let keeperEmerald = Color(red: 0.13, green: 0.83, blue: 0.58)
}

/// Section-tinted ambient aurora radial glow over deep obsidian (#090a14) — clean, luminous, zero starfield noise.
public struct AuroraBackgroundView: View {
    let tab: AppTab

    public init(tab: AppTab) {
        self.tab = tab
    }

    public var body: some View {
        ZStack(alignment: .top) {
            AuroraPalette.obsidianCanvas
                .ignoresSafeArea()

            GeometryReader { geo in
                ZStack {
                    RadialGradient(
                        colors: [
                            tab.primaryAurora.opacity(0.34),
                            tab.secondaryAurora.opacity(0.16),
                            Color.clear
                        ],
                        center: UnitPoint(x: 0.28, y: 0.03),
                        startRadius: 12,
                        endRadius: geo.size.width * 0.92
                    )

                    RadialGradient(
                        colors: [
                            tab.secondaryAurora.opacity(0.24),
                            tab.primaryAurora.opacity(0.08),
                            Color.clear
                        ],
                        center: UnitPoint(x: 0.82, y: 0.08),
                        startRadius: 8,
                        endRadius: geo.size.width * 0.75
                    )
                }
                .animation(.easeInOut(duration: 0.45), value: tab)
            }
            .ignoresSafeArea()
        }
    }
}

/// Top-lit frosted glass bento card with subtle specular hairline border.
public struct GlassBentoCard<Content: View>: View {
    let cornerRadius: CGFloat
    let padding: CGFloat
    let tint: Color?
    let content: Content

    public init(
        cornerRadius: CGFloat = 20,
        padding: CGFloat = 15,
        tint: Color? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.tint = tint
        self.content = content()
    }

    public var body: some View {
        content
            .padding(padding)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .environment(\.colorScheme, .dark)

                    if let tint {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [tint.opacity(0.14), Color.clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.22),
                                Color.white.opacity(0.07),
                                Color.white.opacity(0.03)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.85
                    )
            )
    }
}

public struct TopHeaderBar: View {
    let subtitle: String
    let isDemoMode: Bool
    let protectedCount: Int
    var onOpenHistory: (() -> Void)? = nil
    let onOpenVault: () -> Void
    @ObservedObject private var localizer = AppLocalizer.shared

    public var body: some View {
        HStack(spacing: 8) {
            AppBrandGlyph()
                .frame(width: 34, height: 34)

            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 6) {
                    Text(localizer.t(.appBrandName))
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)

                    if isDemoMode {
                        Text(localizer.t(.demoBadge))
                            .font(.system(size: 10, weight: .bold))
                            .tracking(0.6)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.white.opacity(0.14)))
                            .overlay(Capsule().strokeBorder(Color.white.opacity(0.24), lineWidth: 0.6))
                            .foregroundStyle(.white.opacity(0.92))
                    }
                }
                Text(subtitle)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(AuroraPalette.textSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            if let onOpenHistory {
                Button(action: onOpenHistory) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.90))
                        .padding(8)
                        .background(Circle().fill(.ultraThinMaterial))
                        .overlay(Circle().strokeBorder(Color.white.opacity(0.18), lineWidth: 0.8))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(localizer.t(.cleanupHistorySheetTitle))
            }

            Button(action: onOpenVault) {
                HStack(spacing: 5) {
                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AuroraPalette.keeperEmerald)
                    Text(protectedCount > 0 ? "\(protectedCount)" : localizer.t(.vaultButton))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.92))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(Capsule().fill(.ultraThinMaterial))
                .overlay(Capsule().strokeBorder(Color.white.opacity(0.18), lineWidth: 0.8))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(localizer.t(.protectedVaultSheetTitle))
        }
    }
}

public struct AppBrandGlyph: View {
    public var body: some View {
        Group {
            if let path = Bundle.main.path(forResource: "LogoMark", ofType: "png"),
               let uiImage = UIImage(contentsOfFile: path) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.62, green: 0.28, blue: 0.98), Color(red: 0.94, green: 0.30, blue: 0.62)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Image(systemName: "sparkles")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
        }
    }
}
