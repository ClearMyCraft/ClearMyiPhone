import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import ClearMyiPhoneCore

/// Each test here pins a way the app could once have lost someone's photos, files or contacts.
@Suite("ClearMyiPhone safety regressions")
struct ClearMyiPhoneSafetyRegressionTests {
    private static let day: TimeInterval = 86_400
    private static let now = Date(timeIntervalSince1970: 1_765_500_000)

    // MARK: - Photos

    @Test("Photos whose thumbnail could not be read are never grouped as duplicates")
    func unreadableThumbnailsAreNotDuplicates() {
        let photos = (0..<5).map { index in
            Self.photo("icloud-\(index)", hash: 0, createdAt: Self.now - Double(index) * 40 * Self.day, readable: false)
        }
        let report = PhotoDeclutterEngine.analyze(candidates: photos, referenceDate: Self.now)
        #expect(report.clusters.isEmpty)
        #expect(report.recommendedSelectedIDs.isEmpty)
    }

    @Test("Featureless photos taken months apart are not duplicates of each other")
    func featurelessPhotosAreNotDuplicates() {
        let photos = [
            Self.photo("sky-spring", hash: 0b1, createdAt: Self.now - 200 * Self.day),
            Self.photo("sky-autumn", hash: 0b10, createdAt: Self.now)
        ]
        #expect(PhotoDeclutterEngine.clusterSimilarMedia(candidates: photos).isEmpty)
    }

    @Test("Only copies that match the kept photo itself are preselected, and favorites never are")
    func chainedAndFavoriteCopiesAreNotPreselected() throws {
        let base: UInt64 = 0xF0F0_F0F0_0F0F_0F0F
        let middle = base ^ 0x3FF              // 10 bits from base
        let far = middle ^ (0x3FF << 20)       // 10 bits from middle, 20 from base
        let photos = [
            Self.photo("best", hash: base, createdAt: Self.now, sharpness: 95),
            Self.photo("middle", hash: middle, createdAt: Self.now + 1, sharpness: 60),
            Self.photo("far", hash: far, createdAt: Self.now + 2, sharpness: 50),
            Self.photo("favorite", hash: base, createdAt: Self.now + 3, sharpness: 40, favorite: true)
        ]
        let report = PhotoDeclutterEngine.analyze(candidates: photos, referenceDate: Self.now)
        let cluster = try #require(report.clusters.first)
        #expect(cluster.bestShot.id == "best")
        #expect(cluster.redundantCopies.count == 3)
        #expect(report.recommendedSelectedIDs == ["middle"])
    }

    @Test("A similar photo taken later is listed with the group but not preselected")
    func laterPhotosOfTheSameSceneAreNotPreselected() throws {
        let hash: UInt64 = 0xF0F0_F0F0_0F0F_0F0F
        let photos = [
            Self.photo("best", hash: hash, createdAt: Self.now, sharpness: 95),
            Self.photo("burst", hash: hash, createdAt: Self.now + 10, sharpness: 60),
            Self.photo("later", hash: hash, createdAt: Self.now + 11, sharpness: 50)
        ]
        let report = PhotoDeclutterEngine.analyze(candidates: photos, referenceDate: Self.now)
        #expect(try #require(report.clusters.first).redundantCopies.count == 2)
        #expect(report.recommendedSelectedIDs == ["burst"])
    }

    @Test("Recent screenshots and screen recordings are listed but not preselected")
    func recentScreenshotsAreNotPreselected() {
        let items = [
            Self.photo("ticket", hash: 1, createdAt: Self.now - 2 * Self.day, screenshot: true),
            Self.photo("old", hash: 2, createdAt: Self.now - 60 * Self.day, screenshot: true),
            Self.photo("recording", hash: 3, createdAt: Self.now - 60 * Self.day, recording: true)
        ]
        let report = PhotoDeclutterEngine.analyze(candidates: items, referenceDate: Self.now)
        #expect(report.screenshots.count == 3)
        #expect(report.recommendedSelectedIDs == ["old"])
    }

    // MARK: - Files

    @Test("Squeezing without a quarantine keeps the original file untouched")
    func squeezingWithoutQuarantineKeepsOriginal() throws {
        let folder = try Self.makeTempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let source = folder.appendingPathComponent("Scan.bmp")
        let original = try Self.bitmapData()
        try original.write(to: source)

        let first = try ImageSqueezer.squeezeImageFile(at: source, historyStore: nil)
        let second = try ImageSqueezer.squeezeImageFile(at: source, historyStore: nil)

        #expect(try Data(contentsOf: source) == original)
        #expect(first.outputURL.path != source.standardizedFileURL.path)
        #expect(second.outputURL.path != first.outputURL.path)
        #expect(FileManager.default.fileExists(atPath: first.outputURL.path))
        #expect(FileManager.default.fileExists(atPath: second.outputURL.path))
    }

    @Test("Restoring from quarantine never overwrites a newer file with the same name")
    func restoreKeepsNewerFile() throws {
        let folder = try Self.makeTempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("Invoice.pdf")
        try Data("old".utf8).write(to: file)

        let store = Self.makeStore(in: folder)
        let entry = try #require(store.quarantineAndRecordFiles([Self.clutter(file)]))
        try Data("new".utf8).write(to: file)

        #expect(store.restoreQuarantinedEntry(id: entry.id) == 1)
        #expect(try Data(contentsOf: file) == Data("new".utf8))
        let restored = folder.appendingPathComponent("Invoice (restored).pdf")
        #expect(try Data(contentsOf: restored) == Data("old".utf8))
    }

    @Test("Demo mode never replaces the saved cleanup history")
    func demoModeKeepsRealHistory() throws {
        let folder = try Self.makeTempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("Archive.zip")
        try Data("payload".utf8).write(to: file)

        let store = Self.makeStore(in: folder)
        let entry = try #require(store.quarantineAndRecordFiles([Self.clutter(file)]))

        store.replaceAllForDemo(DemoLibrary.cleanupHistoryEntries())
        store.record(kind: .photoDeclutter, itemCount: 1, bytesFreed: 1, itemTitles: ["demo"], recoveryStatus: .demoSimulated)
        #expect(store.emptyQuarantine() == 0)
        store.endDemo()

        #expect(store.entries.map(\.id) == [entry.id])
        #expect(Self.makeStore(in: folder).entries.map(\.id) == [entry.id])
        #expect(store.restoreQuarantinedEntry(id: entry.id) == 1)
        #expect(FileManager.default.fileExists(atPath: file.path))
    }

    @Test("Emptying the quarantine frees its space and marks the entry as gone for good")
    func emptyingQuarantine() throws {
        let folder = try Self.makeTempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("Movie.mov")
        try Data(repeating: 7, count: 2_048).write(to: file)

        let store = Self.makeStore(in: folder)
        _ = try #require(store.quarantineAndRecordFiles([Self.clutter(file)]))
        #expect(store.quarantinedBytes == 2_048)
        #expect(store.emptyQuarantine() == 2_048)
        #expect(store.quarantinedBytes == 0)
        #expect(store.entries.allSatisfy { !$0.recoveryStatus.canRestoreInApp })
    }

    @Test("Entries with files in quarantine survive the history limit")
    func quarantineEntriesOutliveHistoryLimit() throws {
        let folder = try Self.makeTempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("Keep.zip")
        try Data("payload".utf8).write(to: file)

        let store = Self.makeStore(in: folder)
        let entry = try #require(store.quarantineAndRecordFiles([Self.clutter(file)]))
        for index in 0..<210 {
            store.record(kind: .photoDeclutter, itemCount: 1, bytesFreed: 1, itemTitles: ["\(index)"], recoveryStatus: .optimizedCopySaved)
        }
        #expect(store.entries.contains { $0.id == entry.id })
    }

    // MARK: - Contacts

    @Test("People who share a phone number are not merged into one contact")
    func sharedPhoneDoesNotMergeDifferentPeople() {
        let home = "+44 20 7946 0958"
        let report = ContactsDeclutterEngine.analyze(contacts: [
            ContactRecord(id: "anna", givenName: "Anna", familyName: "Lee", phoneNumbers: [home]),
            ContactRecord(id: "tom", givenName: "Tom", familyName: "Lee", phoneNumbers: [home]),
            ContactRecord(id: "blank", givenName: "", familyName: "", phoneNumbers: [home])
        ])
        let merged = report.duplicateClusters.map { Set($0.contacts.map(\.id)) }
        #expect(!merged.contains { $0.isSuperset(of: ["anna", "tom"]) })
    }

    @Test("Merging keeps short codes and extensions")
    func mergeKeepsShortNumbers() throws {
        let report = ContactsDeclutterEngine.analyze(contacts: [
            ContactRecord(id: "a", givenName: "Reception", familyName: "Desk", phoneNumbers: ["+1 212 555 0162"]),
            ContactRecord(id: "b", givenName: "Reception", familyName: "Desk", phoneNumbers: ["4410"])
        ])
        let cluster = try #require(report.duplicateClusters.first)
        #expect(Set(cluster.mergedPreview.mergedPhones) == ["+1 212 555 0162", "4410"])
    }

    @Test("A contact that holds anything useful is never offered for removal")
    func usefulContactsAreNotEmptyShells() {
        let report = ContactsDeclutterEngine.analyze(contacts: [
            ContactRecord(id: "address-only", givenName: "Grandma", familyName: "", hasSupplementalFields: true),
            ContactRecord(id: "number-only", givenName: "", familyName: "", phoneNumbers: ["+1 408 555 0113"]),
            ContactRecord(id: "empty", givenName: "Lobby", familyName: "")
        ])
        #expect(report.removableEmptyShells.map(\.id) == ["empty"])
    }

    @Test("Restoring a contacts backup adds only what is missing")
    func restoreAddsOnlyMissingContacts() {
        let ana = ContactRecord(id: "1", givenName: "Ana", familyName: "Ruiz", phoneNumbers: ["+34 600 000 001"])
        let ben = ContactRecord(id: "2", givenName: "Ben", familyName: "Okafor", emailAddresses: ["ben@example.com"])
        let anaFromBackup = ContactRecord(id: "x", givenName: "Ana", familyName: "Ruiz", phoneNumbers: ["+34600000001"])
        let missing = ContactsDeclutterEngine.indicesMissing(from: [ana], backup: [anaFromBackup, ben, anaFromBackup])
        #expect(missing == [1, 2])
    }

    // MARK: - Honest reporting

    @Test("Ordinary events that mention a virus or malware are not called spam")
    func ordinaryEventsAreNotSpam() {
        let events = ["Flu virus vaccine", "Malware awareness training"].enumerated().map { index, title in
            CalendarEventRecord(
                id: "event-\(index)", calendarID: "home", calendarTitle: "Home",
                isSubscribedCalendar: false, allowsCalendarModifications: true,
                title: title, startDate: Self.now
            )
        }
        #expect(CalendarSpamScanner.analyze(calendars: [], events: events).flaggedEvents.isEmpty)
    }

    @Test("A nearly full iPhone is not reported as a System Data bug without a measurement")
    func fullDiskIsNotARunawayBug() {
        let snapshot = StorageSnapshot(
            totalBytes: 128_000_000_000,
            usedBytes: 122_000_000_000,
            availableImportantBytes: 6_000_000_000,
            availableOpportunisticBytes: 1_000_000_000,
            purgeableSystemBytes: 5_000_000_000,
            thermalLevel: .nominal,
            isLowPowerModeEnabled: false
        )
        let diagnosis = SystemDataExplainer.diagnose(snapshot: snapshot)
        #expect(diagnosis.severity == .healthy)
        #expect(diagnosis.estimatedNonMediaOverheadBytes == 5_000_000_000)
    }

    // MARK: - Helpers

    private static func photo(
        _ id: String,
        hash: UInt64,
        createdAt: Date,
        sharpness: Double = 80,
        readable: Bool = true,
        favorite: Bool = false,
        screenshot: Bool = false,
        recording: Bool = false
    ) -> MediaCandidate {
        MediaCandidate(
            id: id, title: id, subtitle: "",
            category: screenshot || recording ? .screenshots : .similarBursts,
            byteSize: 3_000_000, pixelWidth: 4032, pixelHeight: 3024,
            createdAt: createdAt, dHash: hash, sharpnessScore: sharpness,
            isScreenshot: screenshot, isScreenRecording: recording, isVideo: recording,
            hasReliableHash: readable, isFavorite: favorite
        )
    }

    private static func makeTempFolder() throws -> URL {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("ClearMyiPhoneSafety-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    private static func makeStore(in folder: URL) -> CleanupHistoryStore {
        CleanupHistoryStore(
            storageURL: folder.appendingPathComponent("history.json"),
            quarantineDirectoryURL: folder.appendingPathComponent("Quarantine", isDirectory: true)
        )
    }

    private static func clutter(_ url: URL) -> FileClutterItem {
        FileClutterItem(
            id: url.path, url: url, relativePath: url.lastPathComponent, fileName: url.lastPathComponent,
            byteSize: Int64((try? Data(contentsOf: url).count) ?? 0), modifiedAt: now, reasons: [.staleDownload]
        )
    }

    private static func bitmapData() throws -> Data {
        let side = 256
        var pixels = (0..<(side * side * 4)).map { UInt8(truncatingIfNeeded: $0 &* 31 ^ ($0 >> 7)) }
        let space = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        let image: CGImage = try pixels.withUnsafeMutableBytes { buffer in
            let context = try #require(CGContext(
                data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
            ))
            return try #require(context.makeImage())
        }
        let output = NSMutableData()
        let destination = try #require(
            CGImageDestinationCreateWithData(output as CFMutableData, UTType.bmp.identifier as CFString, 1, nil)
        )
        CGImageDestinationAddImage(destination, image, nil)
        try #require(CGImageDestinationFinalize(destination))
        return output as Data
    }
}
