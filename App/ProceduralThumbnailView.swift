import SwiftUI
import UIKit
import ClearMyiPhoneCore

/// Displays real PhotoKit thumbnails when backed by a live `PHAsset`, or crisp procedural photographic scenes in `--demo` mode.
struct MediaThumbnailView: View {
    let candidate: MediaCandidate
    var cornerRadius: CGFloat = 14

    @State private var loadedImage: UIImage?

    var body: some View {
        ZStack {
            if let scene = candidate.syntheticScene {
                ProceduralSceneCanvas(scene: scene)
            } else if let loadedImage {
                GeometryReader { geo in
                    Image(uiImage: loadedImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                }
            } else {
                LinearGradient(
                    colors: [
                        Color(red: 0.16, green: 0.18, blue: 0.30),
                        Color(red: 0.09, green: 0.10, blue: 0.18)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: candidate.category.symbolName)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.white.opacity(0.45))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 0.7)
        )
        .task(id: candidate.id) {
            guard candidate.syntheticScene == nil else { return }
            loadedImage = await PhotoLibraryScanner.shared.loadThumbnail(
                localIdentifier: candidate.id,
                targetSize: CGSize(width: 360, height: 360)
            )
        }
    }
}

/// Vector & gradient photographic scenes so Demo Mode burst clusters, screenshots, blurry shots, and 4K videos look rich and realistic.
struct ProceduralSceneCanvas: View {
    let scene: SyntheticSceneStyle
    @ObservedObject private var localizer = AppLocalizer.shared

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            switch scene {
            case .goldenGateBurstA, .goldenGateBurstB, .goldenGateBurstC, .goldenGateBurstD:
                let shiftX: CGFloat = (scene == .goldenGateBurstB) ? 5 : (scene == .goldenGateBurstC ? -6 : 0)
                let tiltDeg: Double = (scene == .goldenGateBurstB) ? 2.4 : (scene == .goldenGateBurstD ? -1.8 : 0)
                let softBlur: CGFloat = (scene == .goldenGateBurstA) ? 0 : (scene == .goldenGateBurstC ? 1.8 : 0.7)

                ZStack {
                    LinearGradient(
                        colors: [
                            Color(red: 0.17, green: 0.13, blue: 0.38),
                            Color(red: 0.76, green: 0.25, blue: 0.39),
                            Color(red: 0.98, green: 0.59, blue: 0.24)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    // Sun disc
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(red: 1.0, green: 0.95, blue: 0.74), Color(red: 1.0, green: 0.62, blue: 0.24).opacity(0)],
                                center: .center,
                                startRadius: 2,
                                endRadius: w * 0.28
                            )
                        )
                        .frame(width: w * 0.52, height: w * 0.52)
                        .position(x: w * 0.62 + shiftX, y: h * 0.46)

                    // Bay water reflection
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.20, green: 0.14, blue: 0.32),
                                    Color(red: 0.08, green: 0.09, blue: 0.18)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: h * 0.30)
                        .position(x: w * 0.5, y: h * 0.85)

                    // Golden Gate towers & suspension cable silhouette
                    Path { p in
                        let deckY = h * 0.66
                        let t1 = w * 0.28 + shiftX
                        let t2 = w * 0.72 + shiftX
                        p.move(to: CGPoint(x: 0, y: deckY))
                        p.addLine(to: CGPoint(x: w, y: deckY))
                        // Towers
                        p.move(to: CGPoint(x: t1, y: h * 0.30))
                        p.addLine(to: CGPoint(x: t1, y: h * 0.76))
                        p.move(to: CGPoint(x: t2, y: h * 0.34))
                        p.addLine(to: CGPoint(x: t2, y: h * 0.76))
                        // Main suspension catenary
                        p.move(to: CGPoint(x: 0, y: h * 0.54))
                        p.addQuadCurve(to: CGPoint(x: t1, y: h * 0.31), control: CGPoint(x: t1 * 0.55, y: h * 0.55))
                        p.addQuadCurve(to: CGPoint(x: t2, y: h * 0.35), control: CGPoint(x: (t1 + t2) * 0.5, y: h * 0.62))
                        p.addQuadCurve(to: CGPoint(x: w, y: h * 0.56), control: CGPoint(x: (t2 + w) * 0.5, y: h * 0.56))
                    }
                    .stroke(Color(red: 0.85, green: 0.26, blue: 0.19), lineWidth: max(2.0, w * 0.022))
                    .rotationEffect(.degrees(tiltDeg))
                }
                .blur(radius: softBlur)

            case .espressoPortraitSharp, .espressoPortraitSoft, .espressoPortraitTilt:
                let blurVal: CGFloat = (scene == .espressoPortraitSharp) ? 0 : (scene == .espressoPortraitSoft ? 2.1 : 0.9)
                let offsetX: CGFloat = (scene == .espressoPortraitTilt) ? 7 : 0
                ZStack {
                    LinearGradient(
                        colors: [
                            Color(red: 0.24, green: 0.15, blue: 0.11),
                            Color(red: 0.45, green: 0.28, blue: 0.19),
                            Color(red: 0.16, green: 0.11, blue: 0.09)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    // Warm café bokeh lights
                    Circle().fill(Color.orange.opacity(0.28)).frame(width: w * 0.32).position(x: w * 0.22, y: h * 0.22).blur(radius: 6)
                    Circle().fill(Color.yellow.opacity(0.20)).frame(width: w * 0.24).position(x: w * 0.78, y: h * 0.26).blur(radius: 5)

                    // Saucer & espresso crema cup
                    Circle()
                        .fill(Color(red: 0.90, green: 0.88, blue: 0.85))
                        .frame(width: min(w, h) * 0.68)
                        .offset(x: offsetX, y: h * 0.06)
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(red: 0.76, green: 0.49, blue: 0.26),
                                    Color(red: 0.43, green: 0.23, blue: 0.11)
                                ],
                                center: .center,
                                startRadius: 2,
                                endRadius: min(w, h) * 0.24
                            )
                        )
                        .frame(width: min(w, h) * 0.46)
                        .overlay(
                            // Latte rosette heart highlight
                            Image(systemName: "leaf.fill")
                                .font(.system(size: min(w, h) * 0.17))
                                .foregroundStyle(Color(red: 0.96, green: 0.90, blue: 0.80).opacity(0.88))
                        )
                        .offset(x: offsetX, y: h * 0.06)
                }
                .blur(radius: blurVal)

            case .coastalCliffBurstA, .coastalCliffBurstB, .coastalCliffBurstC, .droneCoastline4K:
                let blurVal: CGFloat = (scene == .coastalCliffBurstB) ? 1.5 : 0
                ZStack {
                    LinearGradient(
                        colors: [
                            Color(red: 0.12, green: 0.46, blue: 0.78),
                            Color(red: 0.06, green: 0.70, blue: 0.76),
                            Color(red: 0.04, green: 0.28, blue: 0.46)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    // Dramatic headland polygon
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: h * 0.34))
                        p.addLine(to: CGPoint(x: w * 0.56, y: h * 0.48))
                        p.addLine(to: CGPoint(x: w * 0.38, y: h * 0.78))
                        p.addLine(to: CGPoint(x: w * 0.64, y: h))
                        p.addLine(to: CGPoint(x: 0, y: h))
                        p.closeSubpath()
                    }
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.23, green: 0.36, blue: 0.24), Color(red: 0.14, green: 0.16, blue: 0.18)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    // White surf line
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.58, y: h * 0.48))
                        p.addQuadCurve(to: CGPoint(x: w * 0.41, y: h * 0.78), control: CGPoint(x: w * 0.65, y: h * 0.63))
                        p.addLine(to: CGPoint(x: w * 0.68, y: h))
                    }
                    .stroke(Color.white.opacity(0.75), lineWidth: 2.5)
                }
                .blur(radius: blurVal)

            case .kyotoNeonSharp, .kyotoNeonSoft, .kyotoNeonShake:
                let blurVal: CGFloat = (scene == .kyotoNeonSharp) ? 0 : 2.0
                ZStack {
                    LinearGradient(
                        colors: [Color(red: 0.05, green: 0.06, blue: 0.16), Color(red: 0.14, green: 0.07, blue: 0.26)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color(red: 0.96, green: 0.24, blue: 0.62))
                        .frame(width: w * 0.13, height: h * 0.42)
                        .position(x: w * 0.24, y: h * 0.38)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color(red: 0.12, green: 0.85, blue: 0.96))
                        .frame(width: w * 0.11, height: h * 0.34)
                        .position(x: w * 0.76, y: h * 0.42)
                    // Wet alley reflection bars
                    Capsule().fill(Color(red: 0.96, green: 0.24, blue: 0.62).opacity(0.55))
                        .frame(width: w * 0.30, height: 4).position(x: w * 0.34, y: h * 0.80)
                    Capsule().fill(Color(red: 0.12, green: 0.85, blue: 0.96).opacity(0.55))
                        .frame(width: w * 0.32, height: 4).position(x: w * 0.66, y: h * 0.86)
                }
                .blur(radius: blurVal)

            case .screenshotBoardingPass, .screenshotOrderReceipt, .screenshotWifiQR, .screenshotChatMeme, .screenshotAppReceipt:
                ZStack {
                    Color(red: 0.94, green: 0.95, blue: 0.98)
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(scene == .screenshotBoardingPass ? Color.blue : Color.indigo)
                                .frame(width: w * 0.38, height: 7)
                            Spacer()
                            Circle().fill(Color.gray.opacity(0.35)).frame(width: 7, height: 7)
                        }
                        RoundedRectangle(cornerRadius: 2).fill(Color.black.opacity(0.75)).frame(width: w * 0.62, height: 6)
                        RoundedRectangle(cornerRadius: 2).fill(Color.gray.opacity(0.42)).frame(width: w * 0.50, height: 4)
                        Spacer(minLength: 2)
                        HStack {
                            Spacer()
                            Image(systemName: scene == .screenshotBoardingPass ? "qrcode" : "text.justify.left")
                                .font(.system(size: min(w, h) * 0.28, weight: .semibold))
                                .foregroundStyle(Color.black.opacity(0.75))
                            Spacer()
                        }
                    }
                    .padding(9)
                }

            case .screenRecordingGameplay:
                ZStack {
                    LinearGradient(
                        colors: [Color(red: 0.15, green: 0.11, blue: 0.36), Color(red: 0.38, green: 0.14, blue: 0.48)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    VStack {
                        HStack {
                            Text(localizer.t(.recBadge))
                                .font(.system(size: 8, weight: .heavy))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Color.red))
                                .foregroundStyle(.white)
                            Spacer()
                        }
                        Spacer()
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: min(w, h) * 0.32))
                            .foregroundStyle(.white.opacity(0.9))
                        Spacer()
                    }
                    .padding(7)
                }

            case .pocketBlurStreet, .motionBlurTaxi, .defocusedReceipt, .accidentalFloor:
                ZStack {
                    LinearGradient(
                        colors: scene == .motionBlurTaxi
                            ? [Color(red: 0.22, green: 0.14, blue: 0.08), Color(red: 0.88, green: 0.54, blue: 0.14), Color(red: 0.10, green: 0.12, blue: 0.22)]
                            : [Color(red: 0.28, green: 0.27, blue: 0.29), Color(red: 0.56, green: 0.52, blue: 0.46), Color(red: 0.18, green: 0.18, blue: 0.22)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Capsule()
                        .fill(Color.white.opacity(0.65))
                        .frame(width: w * 0.65, height: 10)
                        .rotationEffect(.degrees(-22))
                    Circle()
                        .fill(Color.orange.opacity(0.7))
                        .frame(width: w * 0.35)
                        .offset(x: w * 0.14, y: -h * 0.1)
                }
                .blur(radius: 6.5)

            case .cinemaMountain4K, .concertStage4K, .backyardSlowMo, .alpineRidgeSharp, .alpineRidgeWide, .alpineRidgeHaze:
                ZStack {
                    LinearGradient(
                        colors: scene == .concertStage4K
                            ? [Color(red: 0.28, green: 0.08, blue: 0.46), Color(red: 0.86, green: 0.18, blue: 0.54), Color(red: 0.06, green: 0.06, blue: 0.14)]
                            : [Color(red: 0.14, green: 0.26, blue: 0.52), Color(red: 0.36, green: 0.54, blue: 0.74), Color(red: 0.12, green: 0.18, blue: 0.26)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: h))
                        p.addLine(to: CGPoint(x: w * 0.34, y: h * 0.38))
                        p.addLine(to: CGPoint(x: w * 0.56, y: h * 0.62))
                        p.addLine(to: CGPoint(x: w * 0.78, y: h * 0.30))
                        p.addLine(to: CGPoint(x: w, y: h))
                        p.closeSubpath()
                    }
                    .fill(Color.black.opacity(0.46))

                    VStack {
                        HStack {
                            Spacer()
                            Text(localizer.t(.uhd4KBadge))
                                .font(.system(size: 8, weight: .heavy))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Color.black.opacity(0.55)))
                                .foregroundStyle(.white)
                        }
                        Spacer()
                    }
                    .padding(6)
                }

            default:
                // Live Photos & other natural captures
                ZStack {
                    LinearGradient(
                        colors: [
                            Color(red: 0.18, green: 0.45, blue: 0.58),
                            Color(red: 0.86, green: 0.58, blue: 0.32)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Circle()
                        .fill(Color.white.opacity(0.24))
                        .frame(width: min(w, h) * 0.52)
                    VStack {
                        HStack {
                            Image(systemName: "livephoto")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(4)
                                .background(Circle().fill(Color.black.opacity(0.42)))
                            Spacer()
                        }
                        Spacer()
                    }
                    .padding(6)
                }
            }
        }
    }
}
