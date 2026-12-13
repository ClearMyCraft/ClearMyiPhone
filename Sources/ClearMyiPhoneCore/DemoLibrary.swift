import Foundation

/// Deterministic synthetic iPhone 16 Pro (256 GB) dataset for `--demo` mode and "Try Demo Library".
public enum DemoLibrary {
    public static let referenceDate = Date(timeIntervalSince1970: 1_765_500_000)

    public static func storageSnapshot() -> StorageSnapshot {
        StorageSnapshot(
            totalBytes: 256_000_000_000,
            usedBytes: 214_600_000_000,
            availableImportantBytes: 41_400_000_000,
            availableOpportunisticBytes: 27_200_000_000,
            purgeableSystemBytes: 14_200_000_000,
            thermalLevel: .nominal,
            isLowPowerModeEnabled: false
        )
    }

    public static func mediaCandidates() -> [MediaCandidate] {
        let base = referenceDate
        return [
            // Cluster 1: Golden Gate Sunset 4-shot ProRAW burst
            MediaCandidate(
                id: "demo-burst-gg-1",
                title: "Golden Gate Sunset · Burst",
                subtitle: "48 MP ProRAW · f/1.78 · ISO 64",
                category: .similarBursts,
                byteSize: 64_500_000,
                pixelWidth: 8064,
                pixelHeight: 6048,
                createdAt: base.addingTimeInterval(-3600 * 14),
                dHash: 0b1011_0100_1110_0010_1001_1101_0101_1010_1100_0011_0110_1001_1111_0000_1010_0101,
                sharpnessScore: 91.4,
                isLivePhoto: true,
                syntheticScene: .goldenGateBurstA
            ),
            MediaCandidate(
                id: "demo-burst-gg-2",
                title: "Golden Gate Sunset · Burst #2",
                subtitle: "48 MP ProRAW · Slight horizon tilt",
                category: .similarBursts,
                byteSize: 63_800_000,
                pixelWidth: 8064,
                pixelHeight: 6048,
                createdAt: base.addingTimeInterval(-3600 * 14 + 2),
                dHash: 0b1011_0100_1110_0010_1001_1101_0101_1010_1100_0011_0110_1001_1111_0000_1010_0100,
                sharpnessScore: 68.2,
                syntheticScene: .goldenGateBurstB
            ),
            MediaCandidate(
                id: "demo-burst-gg-3",
                title: "Golden Gate Sunset · Burst #3",
                subtitle: "48 MP ProRAW · Shutter micro-shake",
                category: .similarBursts,
                byteSize: 62_900_000,
                pixelWidth: 8064,
                pixelHeight: 6048,
                createdAt: base.addingTimeInterval(-3600 * 14 + 4),
                dHash: 0b1011_0100_1110_0010_1001_1101_0101_1010_1100_0011_0110_1000_1111_0000_1010_0100,
                sharpnessScore: 54.6,
                syntheticScene: .goldenGateBurstC
            ),
            MediaCandidate(
                id: "demo-burst-gg-4",
                title: "Golden Gate Sunset · Burst #4",
                subtitle: "48 MP ProRAW · Highlight clip",
                category: .similarBursts,
                byteSize: 61_400_000,
                pixelWidth: 8064,
                pixelHeight: 6048,
                createdAt: base.addingTimeInterval(-3600 * 14 + 6),
                dHash: 0b1011_0100_1110_0010_1001_1101_0101_1011_1100_0011_0110_1000_1111_0000_1010_0101,
                sharpnessScore: 61.9,
                syntheticScene: .goldenGateBurstD
            ),

            // Cluster 2: Espresso Café Portrait 3-shot burst
            MediaCandidate(
                id: "demo-burst-cafe-1",
                title: "Artisan Espresso Portrait",
                subtitle: "24 MP HEIF · 2× Telephoto · Eye Focus",
                category: .similarBursts,
                byteSize: 48_200_000,
                pixelWidth: 5712,
                pixelHeight: 4284,
                createdAt: base.addingTimeInterval(-86_400 * 3),
                dHash: 0b0011_1100_0101_1010_1111_0000_0010_1101_1001_0110_1100_0011_0101_1010_0000_1111,
                sharpnessScore: 88.7,
                syntheticScene: .espressoPortraitSharp
            ),
            MediaCandidate(
                id: "demo-burst-cafe-2",
                title: "Artisan Espresso Portrait #2",
                subtitle: "24 MP HEIF · Soft focus transition",
                category: .similarBursts,
                byteSize: 46_900_000,
                pixelWidth: 5712,
                pixelHeight: 4284,
                createdAt: base.addingTimeInterval(-86_400 * 3 + 3),
                dHash: 0b0011_1100_0101_1010_1111_0000_0010_1101_1001_0110_1100_0011_0101_1011_0000_1111,
                sharpnessScore: 59.1,
                syntheticScene: .espressoPortraitSoft
            ),
            MediaCandidate(
                id: "demo-burst-cafe-3",
                title: "Artisan Espresso Portrait #3",
                subtitle: "24 MP HEIF · Off-center framing",
                category: .similarBursts,
                byteSize: 45_600_000,
                pixelWidth: 5712,
                pixelHeight: 4284,
                createdAt: base.addingTimeInterval(-86_400 * 3 + 7),
                dHash: 0b0011_1100_0101_1010_1111_0000_0010_1101_1001_0110_1100_0001_0101_1011_0000_1110,
                sharpnessScore: 63.4,
                syntheticScene: .espressoPortraitTilt
            ),

            // Cluster 3: Big Sur Coastal Cliff 3-shot ProRAW burst
            MediaCandidate(
                id: "demo-burst-cliff-1",
                title: "Big Sur Pacific Cliffside",
                subtitle: "48 MP ProRAW · Ultra-Sharp Horizon",
                category: .similarBursts,
                byteSize: 78_400_000,
                pixelWidth: 8064,
                pixelHeight: 6048,
                createdAt: base.addingTimeInterval(-86_400 * 8),
                dHash: 0b1111_0000_1100_1100_1010_1010_0101_0101_0011_0011_1110_0111_1000_0001_0111_1110,
                sharpnessScore: 94.2,
                syntheticScene: .coastalCliffBurstA
            ),
            MediaCandidate(
                id: "demo-burst-cliff-2",
                title: "Big Sur Pacific Cliffside #2",
                subtitle: "48 MP ProRAW · Wind motion softness",
                category: .similarBursts,
                byteSize: 76_100_000,
                pixelWidth: 8064,
                pixelHeight: 6048,
                createdAt: base.addingTimeInterval(-86_400 * 8 + 4),
                dHash: 0b1111_0000_1100_1100_1010_1010_0101_0101_0011_0011_1110_0111_1000_0001_0111_1100,
                sharpnessScore: 66.8,
                syntheticScene: .coastalCliffBurstB
            ),
            MediaCandidate(
                id: "demo-burst-cliff-3",
                title: "Big Sur Pacific Cliffside #3",
                subtitle: "48 MP ProRAW · Duplicate HDR bracket",
                category: .similarBursts,
                byteSize: 74_900_000,
                pixelWidth: 8064,
                pixelHeight: 6048,
                createdAt: base.addingTimeInterval(-86_400 * 8 + 8),
                dHash: 0b1111_0000_1100_1100_1010_1010_0101_0101_0011_0011_1110_0110_1000_0001_0111_1100,
                sharpnessScore: 71.0,
                syntheticScene: .coastalCliffBurstC
            ),

            // Cluster 4: Kyoto Neon Night 3-shot burst
            MediaCandidate(
                id: "demo-burst-kyoto-1",
                title: "Kyoto Rainy Neon Alley",
                subtitle: "48 MP Night Mode · Crisp Signage",
                category: .similarBursts,
                byteSize: 58_000_000,
                pixelWidth: 8064,
                pixelHeight: 6048,
                createdAt: base.addingTimeInterval(-86_400 * 15),
                dHash: 0b0101_1110_0011_1001_1100_0110_1010_0101_0001_1000_1110_0111_0100_0010_1011_1101,
                sharpnessScore: 86.5,
                syntheticScene: .kyotoNeonSharp
            ),
            MediaCandidate(
                id: "demo-burst-kyoto-2",
                title: "Kyoto Rainy Neon Alley #2",
                subtitle: "48 MP Night Mode · 1.0s handheld trail",
                category: .similarBursts,
                byteSize: 56_400_000,
                pixelWidth: 8064,
                pixelHeight: 6048,
                createdAt: base.addingTimeInterval(-86_400 * 15 + 5),
                dHash: 0b0101_1110_0011_1001_1100_0110_1010_0101_0001_1000_1110_0111_0100_0010_1011_1100,
                sharpnessScore: 48.9,
                syntheticScene: .kyotoNeonSoft
            ),
            MediaCandidate(
                id: "demo-burst-kyoto-3",
                title: "Kyoto Rainy Neon Alley #3",
                subtitle: "48 MP Night Mode · Redundant exposure",
                category: .similarBursts,
                byteSize: 55_200_000,
                pixelWidth: 8064,
                pixelHeight: 6048,
                createdAt: base.addingTimeInterval(-86_400 * 15 + 9),
                dHash: 0b0101_1110_0011_1001_1100_0110_1010_0101_0001_1000_1110_0111_0100_0000_1011_1100,
                sharpnessScore: 52.3,
                syntheticScene: .kyotoNeonShake
            ),

            // Screenshots & Screen Recordings (~2.44 GB)
            MediaCandidate(
                id: "demo-screen-rec-1",
                title: "ScreenRecording_11-28_60fps.mp4",
                subtitle: "14m 22s · 1290×2796 · System Audio",
                category: .screenshots,
                byteSize: 1_680_000_000,
                pixelWidth: 1290,
                pixelHeight: 2796,
                createdAt: base.addingTimeInterval(-86_400 * 24),
                durationSeconds: 862,
                dHash: 0x9911_2233_4455_6677,
                sharpnessScore: 76.0,
                isScreenRecording: true,
                isVideo: true,
                syntheticScene: .screenRecordingGameplay
            ),
            MediaCandidate(
                id: "demo-screen-rec-2",
                title: "App_Walkthrough_Draft_Capture.mp4",
                subtitle: "6m 10s · 1290×2796 · Screen Recording",
                category: .screenshots,
                byteSize: 710_000_000,
                pixelWidth: 1290,
                pixelHeight: 2796,
                createdAt: base.addingTimeInterval(-86_400 * 41),
                durationSeconds: 370,
                dHash: 0x8811_2233_4455_6600,
                sharpnessScore: 74.5,
                isScreenRecording: true,
                isVideo: true,
                syntheticScene: .screenRecordingGameplay
            ),
            MediaCandidate(
                id: "demo-shot-boarding",
                title: "SFO → NRT Expired Boarding Pass",
                subtitle: "PNG Screenshot · 108 days old",
                category: .screenshots,
                byteSize: 14_800_000,
                pixelWidth: 1290,
                pixelHeight: 2796,
                createdAt: base.addingTimeInterval(-86_400 * 108),
                dHash: 0x1234_5678_9ABC_DEF0,
                sharpnessScore: 95.0,
                isScreenshot: true,
                syntheticScene: .screenshotBoardingPass
            ),
            MediaCandidate(
                id: "demo-shot-receipt",
                title: "Delivery Order #4819 Confirmation",
                subtitle: "PNG Screenshot · 79 days old",
                category: .screenshots,
                byteSize: 11_400_000,
                pixelWidth: 1290,
                pixelHeight: 2796,
                createdAt: base.addingTimeInterval(-86_400 * 79),
                dHash: 0x2234_5678_9ABC_0011,
                sharpnessScore: 94.0,
                isScreenshot: true,
                syntheticScene: .screenshotOrderReceipt
            ),
            MediaCandidate(
                id: "demo-shot-wifi",
                title: "Hotel Guest Wi-Fi Login Screen",
                subtitle: "PNG Screenshot · 94 days old",
                category: .screenshots,
                byteSize: 9_600_000,
                pixelWidth: 1290,
                pixelHeight: 2796,
                createdAt: base.addingTimeInterval(-86_400 * 94),
                dHash: 0x3344_7788_1122_99AA,
                sharpnessScore: 93.2,
                isScreenshot: true,
                syntheticScene: .screenshotWifiQR
            ),
            MediaCandidate(
                id: "demo-shot-meme",
                title: "Messages Group Thread Capture",
                subtitle: "PNG Screenshot · 63 days old",
                category: .screenshots,
                byteSize: 13_200_000,
                pixelWidth: 1290,
                pixelHeight: 2796,
                createdAt: base.addingTimeInterval(-86_400 * 63),
                dHash: 0x7788_99AA_BBCC_DDEE,
                sharpnessScore: 91.8,
                isScreenshot: true,
                syntheticScene: .screenshotChatMeme
            ),

            // Oversized 4K / ProRes Videos (~13.68 GB)
            MediaCandidate(
                id: "demo-video-dolomites",
                title: "Dolomites Ridge 4K60 ProRes HDR",
                subtitle: "3m 48s · 3840×2160 · Dolby Vision",
                category: .largeVideos,
                byteSize: 5_420_000_000,
                pixelWidth: 3840,
                pixelHeight: 2160,
                createdAt: base.addingTimeInterval(-86_400 * 32),
                durationSeconds: 228,
                dHash: 0xABCD_EF01_2345_6789,
                sharpnessScore: 89.0,
                isVideo: true,
                syntheticScene: .cinemaMountain4K
            ),
            MediaCandidate(
                id: "demo-video-concert",
                title: "Live Encore Stage 4K60 Spatial Audio",
                subtitle: "5m 14s · 3840×2160 · HEVC High Bitrate",
                category: .largeVideos,
                byteSize: 3_860_000_000,
                pixelWidth: 3840,
                pixelHeight: 2160,
                createdAt: base.addingTimeInterval(-86_400 * 49),
                durationSeconds: 314,
                dHash: 0xBCDE_F012_3456_789A,
                sharpnessScore: 84.0,
                isVideo: true,
                syntheticScene: .concertStage4K
            ),
            MediaCandidate(
                id: "demo-video-coast",
                title: "Pacific Coastline Cinematic 4K",
                subtitle: "4m 05s · 3840×2160 · Cinematic Depth",
                category: .largeVideos,
                byteSize: 2_790_000_000,
                pixelWidth: 3840,
                pixelHeight: 2160,
                createdAt: base.addingTimeInterval(-86_400 * 19),
                durationSeconds: 245,
                dHash: 0xCDEF_0123_4567_89AB,
                sharpnessScore: 87.5,
                isVideo: true,
                syntheticScene: .droneCoastline4K
            ),
            MediaCandidate(
                id: "demo-video-slomo",
                title: "Backyard Golden Hour 240fps Slow-Mo",
                subtitle: "2m 52s · 1920×1080 · 240 fps",
                category: .largeVideos,
                byteSize: 1_610_000_000,
                pixelWidth: 1920,
                pixelHeight: 1080,
                createdAt: base.addingTimeInterval(-86_400 * 67),
                durationSeconds: 172,
                dHash: 0xDEF0_1234_5678_9ABC,
                sharpnessScore: 81.2,
                isVideo: true,
                syntheticScene: .backyardSlowMo
            ),

            // Blurry & Accidental Shots (~184 MB)
            MediaCandidate(
                id: "demo-blur-pocket",
                title: "Accidental Pocket Sidewalk Trigger",
                subtitle: "Sharpness 5.4 / 100 · Severe motion smear",
                category: .blurry,
                byteSize: 48_500_000,
                pixelWidth: 4032,
                pixelHeight: 3024,
                createdAt: base.addingTimeInterval(-86_400 * 5),
                dHash: 0x0101_0202_0404_0808,
                sharpnessScore: 5.4,
                syntheticScene: .pocketBlurStreet
            ),
            MediaCandidate(
                id: "demo-blur-taxi",
                title: "Night Taxi Window Motion Streak",
                subtitle: "Sharpness 8.9 / 100 · Camera shake",
                category: .blurry,
                byteSize: 52_100_000,
                pixelWidth: 4032,
                pixelHeight: 3024,
                createdAt: base.addingTimeInterval(-86_400 * 12),
                dHash: 0x1010_2020_4040_8080,
                sharpnessScore: 8.9,
                syntheticScene: .motionBlurTaxi
            ),
            MediaCandidate(
                id: "demo-blur-receipt",
                title: "Out-of-Focus Parking Ticket",
                subtitle: "Sharpness 11.2 / 100 · Missed macro focus",
                category: .blurry,
                byteSize: 41_800_000,
                pixelWidth: 4032,
                pixelHeight: 3024,
                createdAt: base.addingTimeInterval(-86_400 * 28),
                dHash: 0x5500_AA00_5500_AA00,
                sharpnessScore: 11.2,
                syntheticScene: .defocusedReceipt
            ),
            MediaCandidate(
                id: "demo-blur-floor",
                title: "Accidental Shutter While Walking",
                subtitle: "Sharpness 4.7 / 100 · Zero focal plane",
                category: .blurry,
                byteSize: 42_000_000,
                pixelWidth: 4032,
                pixelHeight: 3024,
                createdAt: base.addingTimeInterval(-86_400 * 9),
                dHash: 0x0F0F_F0F0_00FF_FF00,
                sharpnessScore: 4.7,
                syntheticScene: .accidentalFloor
            ),

            // Heavy Live Photos (~1.54 GB across motion loop bundles)
            MediaCandidate(
                id: "demo-live-puppy",
                title: "Golden Retriever Park Leap · Live",
                subtitle: "3.1s HEVC Live Loop + 48 MP Master",
                category: .livePhotos,
                byteSize: 420_000_000,
                pixelWidth: 8064,
                pixelHeight: 6048,
                createdAt: base.addingTimeInterval(-86_400 * 18),
                durationSeconds: 3.1,
                dHash: 0x6162_6364_6566_6768,
                sharpnessScore: 87.0,
                isLivePhoto: true,
                syntheticScene: .livePhotoPuppy
            ),
            MediaCandidate(
                id: "demo-live-wave",
                title: "Monterey Tide Pool Splash · Live",
                subtitle: "3.0s Long-Exposure Live Bundle",
                category: .livePhotos,
                byteSize: 395_000_000,
                pixelWidth: 8064,
                pixelHeight: 6048,
                createdAt: base.addingTimeInterval(-86_400 * 26),
                durationSeconds: 3.0,
                dHash: 0x7172_7374_7576_7778,
                sharpnessScore: 89.3,
                isLivePhoto: true,
                syntheticScene: .livePhotoBeachWave
            ),
            MediaCandidate(
                id: "demo-live-candle",
                title: "Birthday Dinner Candlelight · Live",
                subtitle: "2.9s Night Live Motion Clip",
                category: .livePhotos,
                byteSize: 370_000_000,
                pixelWidth: 5712,
                pixelHeight: 4284,
                createdAt: base.addingTimeInterval(-86_400 * 44),
                durationSeconds: 2.9,
                dHash: 0x8182_8384_8586_8788,
                sharpnessScore: 83.6,
                isLivePhoto: true,
                syntheticScene: .livePhotoCandle
            ),
            MediaCandidate(
                id: "demo-live-rain",
                title: "Café Window Raindrops · Live",
                subtitle: "3.0s Bounce Loop Bundle",
                category: .livePhotos,
                byteSize: 355_000_000,
                pixelWidth: 5712,
                pixelHeight: 4284,
                createdAt: base.addingTimeInterval(-86_400 * 52),
                durationSeconds: 3.0,
                dHash: 0x9192_9394_9596_9798,
                sharpnessScore: 85.1,
                isLivePhoto: true,
                syntheticScene: .livePhotoRainWindow
            )
        ]
    }

    public static func fileClutterItems() -> [FileClutterItem] {
        let base = referenceDate
        let root = URL(fileURLWithPath: "/On My iPhone/Downloads")
        return [
            FileClutterItem(
                id: "/On My iPhone/Downloads/Offline-Local-LLM-Q4_K_M.gguf",
                url: root.appendingPathComponent("Offline-Local-LLM-Q4_K_M.gguf"),
                relativePath: "Downloads/Offline-Local-LLM-Q4_K_M.gguf",
                fileName: "Offline-Local-LLM-Q4_K_M.gguf",
                byteSize: 2_380_000_000,
                modifiedAt: base.addingTimeInterval(-86_400 * 96),
                reasons: [.largeArchiveOrMedia, .staleDownload]
            ),
            FileClutterItem(
                id: "/On My iPhone/Downloads/Studio-8K-Wallpapers-Archive.zip",
                url: root.appendingPathComponent("Studio-8K-Wallpapers-Archive.zip"),
                relativePath: "Downloads/Studio-8K-Wallpapers-Archive.zip",
                fileName: "Studio-8K-Wallpapers-Archive.zip",
                byteSize: 1_420_000_000,
                modifiedAt: base.addingTimeInterval(-86_400 * 124),
                reasons: [.largeArchiveOrMedia, .staleDownload]
            ),
            FileClutterItem(
                id: "/On My iPhone/Downloads/Keynote-Product-Reel-4K (1).mov",
                url: root.appendingPathComponent("Keynote-Product-Reel-4K (1).mov"),
                relativePath: "Downloads/Keynote-Product-Reel-4K (1).mov",
                fileName: "Keynote-Product-Reel-4K (1).mov",
                byteSize: 684_000_000,
                modifiedAt: base.addingTimeInterval(-86_400 * 14),
                reasons: [.exactDuplicate, .largeArchiveOrMedia],
                sha256Hex: "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08",
                duplicateOfRelativePath: "Downloads/Keynote-Product-Reel-4K.mov"
            ),
            FileClutterItem(
                id: "/On My iPhone/Downloads/Podcast-Episode-18-Master-Copy.wav",
                url: root.appendingPathComponent("Podcast-Episode-18-Master-Copy.wav"),
                relativePath: "Downloads/Podcast-Episode-18-Master-Copy.wav",
                fileName: "Podcast-Episode-18-Master-Copy.wav",
                byteSize: 512_000_000,
                modifiedAt: base.addingTimeInterval(-86_400 * 73),
                reasons: [.exactDuplicate, .largeArchiveOrMedia, .staleDownload],
                sha256Hex: "4b227777d4dd1fc61c6f884f48641d02b4d121d3fd328cb08b5531fcacdabf8a",
                duplicateOfRelativePath: "Voice Memos/Podcast-Episode-18-Master.wav"
            ),
            FileClutterItem(
                id: "/On My iPhone/Downloads/Whiteboard-Scan-Uncompressed-48MP.tiff",
                url: root.appendingPathComponent("Whiteboard-Scan-Uncompressed-48MP.tiff"),
                relativePath: "Downloads/Whiteboard-Scan-Uncompressed-48MP.tiff",
                fileName: "Whiteboard-Scan-Uncompressed-48MP.tiff",
                byteSize: 148_000_000,
                modifiedAt: base.addingTimeInterval(-86_400 * 68),
                reasons: [.oversizedImage, .largeArchiveOrMedia, .staleDownload]
            ),
            FileClutterItem(
                id: "/On My iPhone/Documents/Q3-Conference-Slide-Deck (2).pdf",
                url: URL(fileURLWithPath: "/On My iPhone/Documents/Q3-Conference-Slide-Deck (2).pdf"),
                relativePath: "Documents/Q3-Conference-Slide-Deck (2).pdf",
                fileName: "Q3-Conference-Slide-Deck (2).pdf",
                byteSize: 64_500_000,
                modifiedAt: base.addingTimeInterval(-86_400 * 81),
                reasons: [.exactDuplicate, .largeArchiveOrMedia, .staleDownload],
                sha256Hex: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
                duplicateOfRelativePath: "Downloads/Q3-Conference-Slide-Deck.pdf"
            )
        ]
    }

    public static func calendarRecords() -> [CalendarRecord] {
        [
            CalendarRecord(
                id: "demo-cal-personal",
                title: "Personal",
                sourceTitle: "iCloud",
                isSubscribed: false,
                allowsContentModifications: true
            ),
            CalendarRecord(
                id: "demo-cal-holidays",
                title: "US Holidays",
                sourceTitle: "Subscribed Calendars",
                isSubscribed: true,
                allowsContentModifications: false
            ),
            CalendarRecord(
                id: "demo-cal-rogue-sub",
                title: "System Protection Alerts",
                sourceTitle: "External WebCal Subscription",
                isSubscribed: true,
                allowsContentModifications: false
            )
        ]
    }

    public static func calendarEvents() -> [CalendarEventRecord] {
        let base = referenceDate
        return [
            CalendarEventRecord(
                id: "demo-evt-legit-dentist",
                calendarID: "demo-cal-personal",
                calendarTitle: "Personal",
                isSubscribedCalendar: false,
                allowsCalendarModifications: true,
                title: "Dentist Checkup",
                notes: "120 Market St Suite 400",
                startDate: base.addingTimeInterval(86_400 * 3)
            ),
            CalendarEventRecord(
                id: "demo-evt-spam-virus",
                calendarID: "demo-cal-personal",
                calendarTitle: "Personal",
                isSubscribedCalendar: false,
                allowsCalendarModifications: true,
                title: "Virus Alert: iPhone Security Warning — Tap to Clean",
                notes: "Critical infection detected. Visit https://device-verify-shield.xyz/clean immediately.",
                urlString: "https://device-verify-shield.xyz/clean",
                startDate: base.addingTimeInterval(3600 * 2),
                hasDailyHighFrequencyRecurrence: true
            ),
            CalendarEventRecord(
                id: "demo-evt-spam-prize",
                calendarID: "demo-cal-personal",
                calendarTitle: "Personal",
                isSubscribedCalendar: false,
                allowsCalendarModifications: true,
                title: "Lucky Winner: Claim Your Prize & Bitcoin Payout",
                notes: "Confirm delivery before midnight",
                urlString: "https://instant-reward-claim.click/winner",
                startDate: base.addingTimeInterval(3600 * 6),
                hasDailyHighFrequencyRecurrence: true
            ),
            CalendarEventRecord(
                id: "demo-evt-sub-scareware",
                calendarID: "demo-cal-rogue-sub",
                calendarTitle: "System Protection Alerts",
                isSubscribedCalendar: true,
                allowsCalendarModifications: false,
                title: "System Warning: Account Suspended — Action Required Immediately",
                notes: "External .ics calendar push spam",
                urlString: "https://security-check-portal.top/verify",
                startDate: base.addingTimeInterval(3600 * 4),
                hasDailyHighFrequencyRecurrence: true
            )
        ]
    }

    public static func contactRecords() -> [ContactRecord] {
        [
            ContactRecord(
                id: "demo-ct-maya-1",
                givenName: "Maya",
                familyName: "Lin",
                organizationName: "Studio North",
                phoneNumbers: ["+1 (415) 555-0148"],
                emailAddresses: ["maya.lin@studionorth.example"],
                hasSupplementalFields: true
            ),
            ContactRecord(
                id: "demo-ct-maya-2",
                givenName: "Maya",
                familyName: "Lin",
                organizationName: "",
                phoneNumbers: ["415-555-0148", "(415) 555-0199"],
                emailAddresses: ["mayalin.personal@example.com"]
            ),
            ContactRecord(
                id: "demo-ct-jordan-1",
                givenName: "Jordan",
                familyName: "Patel",
                organizationName: "Harbor Labs",
                phoneNumbers: ["+1 (650) 555-0174"],
                emailAddresses: ["Jordan.Patel@HarborLabs.example"]
            ),
            ContactRecord(
                id: "demo-ct-jordan-2",
                givenName: "Jordan",
                familyName: "",
                organizationName: "",
                phoneNumbers: [],
                emailAddresses: ["jordan.patel@harborlabs.example"]
            ),
            ContactRecord(
                id: "demo-ct-elena-1",
                givenName: "Elena",
                familyName: "Rostova",
                organizationName: "Civic Design",
                phoneNumbers: ["+1 212 555 0162"],
                emailAddresses: ["elena@civicdesign.example"]
            ),
            ContactRecord(
                id: "demo-ct-elena-2",
                givenName: "elena",
                familyName: "rostova",
                organizationName: "",
                phoneNumbers: ["+1 212 555 0188"],
                emailAddresses: []
            ),
            ContactRecord(
                id: "demo-ct-shell-noname",
                givenName: "",
                familyName: "",
                organizationName: "",
                phoneNumbers: ["+1 (408) 555-0113"],
                emailAddresses: []
            ),
            ContactRecord(
                id: "demo-ct-shell-nophone",
                givenName: "Lobby",
                familyName: "Front Desk",
                organizationName: "",
                phoneNumbers: [],
                emailAddresses: []
            )
        ]
    }

    public static func sampleDirtyClipboardURL() -> String {
        "https://example.org/articles/ios-privacy-guide?id=42&utm_source=newsletter&utm_medium=social&utm_campaign=spring&fbclid=IwAR9xYz123&gclid=Cj0KCQ_abc&igshid=MzRlODBi"
    }

    public static func sampleMetadataSummary() -> MetadataInspectionSummary {
        MetadataInspectionSummary(
            pixelWidth: 4032,
            pixelHeight: 3024,
            hasGPSCoordinates: true,
            exifTagCount: 19,
            tiffAndDeviceTagCount: 6,
            detectedPrivacyTags: [
                "Exact GPS Coordinates (37.7749° N, 122.4194° W)",
                "Camera Lens, Serial & Timestamp (19 EXIF tags)",
                "iPhone Model & MakerApple Notes (6 tags)"
            ],
            gpsCoordinateSample: "37.7749° N, 122.4194° W"
        )
    }

    public static let demoSystemDataOverheadBytes: Int64 = 42_800_000_000

    public static func cleanupHistoryEntries() -> [CleanupHistoryEntry] {
        let now = Date()
        return [
            CleanupHistoryEntry(
                id: "demo-hist-hevc",
                timestamp: now.addingTimeInterval(-3600 * 6),
                kind: .videoCompression,
                itemCount: 1,
                bytesFreed: 3_120_000_000,
                itemTitles: ["Alps Ridge 4K60 ProRes.mov (4.2 GB → 1.08 GB HEVC)"],
                recoveryStatus: .optimizedCopySaved
            ),
            CleanupHistoryEntry(
                id: "demo-hist-files",
                timestamp: now.addingTimeInterval(-86_400 * 2),
                kind: .filesCleanup,
                itemCount: 2,
                bytesFreed: 1_180_000_000,
                itemTitles: [
                    "Downloads/Old-Conference-Recording-Copy.wav",
                    "Downloads/Archived-Map-Tiles-2024.zip"
                ],
                recoveryStatus: .quarantinedFiles(files: [
                    QuarantinedFileRecord(
                        quarantinedFileName: "demo-q1.wav",
                        originalPath: "/On My iPhone/Downloads/Old-Conference-Recording-Copy.wav",
                        byteSize: 640_000_000
                    ),
                    QuarantinedFileRecord(
                        quarantinedFileName: "demo-q2.zip",
                        originalPath: "/On My iPhone/Downloads/Archived-Map-Tiles-2024.zip",
                        byteSize: 540_000_000
                    )
                ])
            ),
            CleanupHistoryEntry(
                id: "demo-hist-swipe",
                timestamp: now.addingTimeInterval(-86_400 * 3),
                kind: .swipeDeclutter,
                itemCount: 14,
                bytesFreed: 940_000_000,
                itemTitles: [
                    "ScreenRecording_10-19.mp4",
                    "Expired Boarding Pass Screenshot",
                    "+12 more screenshots & soft burst frames"
                ],
                recoveryStatus: .iosRecentlyDeleted(expiresAt: now.addingTimeInterval(86_400 * 27))
            ),
            CleanupHistoryEntry(
                id: "demo-hist-live",
                timestamp: now.addingTimeInterval(-86_400 * 9),
                kind: .livePhotoStillConversion,
                itemCount: 3,
                bytesFreed: 785_000_000,
                itemTitles: [
                    "Harbor Sunset · Live → Crisp Still",
                    "Garden Espresso · Live → Crisp Still",
                    "City Rain Reflection · Live → Crisp Still"
                ],
                recoveryStatus: .optimizedCopySaved
            )
        ]
    }

    public static func storageTrendSnapshots() -> [StorageTrendSnapshot] {
        let base = referenceDate
        return [
            StorageTrendSnapshot(
                id: "demo-trend-1",
                capturedAt: base.addingTimeInterval(-86_400 * 28),
                freeBytes: 52_400_000_000,
                usedBytes: 203_600_000_000,
                categoryBytes: [
                    "4K Videos": 9_400_000_000,
                    "Screenshots": 3_100_000_000,
                    "Similar & Bursts": 410_000_000,
                    "Live Photos": 1_200_000_000,
                    "Blurry Shots": 140_000_000,
                    "Downloads & Files": 4_100_000_000
                ]
            ),
            StorageTrendSnapshot(
                id: "demo-trend-2",
                capturedAt: base.addingTimeInterval(-86_400 * 21),
                freeBytes: 48_100_000_000,
                usedBytes: 207_900_000_000,
                categoryBytes: [
                    "4K Videos": 10_600_000_000,
                    "Screenshots": 3_250_000_000,
                    "Similar & Bursts": 460_000_000,
                    "Live Photos": 1_310_000_000,
                    "Blurry Shots": 155_000_000,
                    "Downloads & Files": 4_520_000_000
                ]
            ),
            StorageTrendSnapshot(
                id: "demo-trend-3",
                capturedAt: base.addingTimeInterval(-86_400 * 14),
                freeBytes: 45_900_000_000,
                usedBytes: 210_100_000_000,
                categoryBytes: [
                    "4K Videos": 11_300_000_000,
                    "Screenshots": 3_420_000_000,
                    "Similar & Bursts": 495_000_000,
                    "Live Photos": 1_420_000_000,
                    "Blurry Shots": 168_000_000,
                    "Downloads & Files": 4_890_000_000
                ]
            ),
            StorageTrendSnapshot(
                id: "demo-trend-4",
                capturedAt: base.addingTimeInterval(-86_400 * 7),
                freeBytes: 43_200_000_000,
                usedBytes: 212_800_000_000,
                categoryBytes: [
                    "4K Videos": 11_880_000_000,
                    "Screenshots": 3_379_000_000,
                    "Similar & Bursts": 480_000_000,
                    "Live Photos": 1_460_000_000,
                    "Blurry Shots": 172_000_000,
                    "Downloads & Files": 5_038_500_000
                ]
            ),
            StorageTrendSnapshot(
                id: "demo-trend-5",
                capturedAt: base,
                freeBytes: 41_400_000_000,
                usedBytes: 214_600_000_000,
                categoryBytes: [
                    "4K Videos": 13_680_000_000,       // +1.8 GB grew!
                    "Screenshots": 2_439_000_000,      // -940 MB shrank after swipe cleanup!
                    "Similar & Bursts": 543_200_000,   // +63.2 MB
                    "Live Photos": 1_540_000_000,      // +80 MB
                    "Blurry Shots": 184_400_000,       // +12.4 MB
                    "Downloads & Files": 5_448_500_000 // +410 MB grew!
                ]
            )
        ]
    }
}
