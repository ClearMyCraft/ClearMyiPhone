import CoreGraphics
import Foundation
import ImageIO
import PDFKit
import Testing
import UniformTypeIdentifiers
@testable import ClearMyiPhoneCore

@Suite("ClearMyiPhone Swipe, Optimizer, Calendar, Contacts & Privacy Hygiene")
struct ClearMyiPhoneUpgradeTests {

    @Test("SwipeDeclutterEngine tracks swipe trash/keep decisions, 1-tap undo, month/category filters, and batch commit")
    func swipeDeclutterWorkflowAndUndoMath() {
        let candidates = DemoLibrary.mediaCandidates()
        var engine = SwipeDeclutterEngine(candidates: candidates, initialFilter: .screenshots)

        #expect(engine.remainingCount == 6)
        #expect(engine.stagedSavingsBytes == 0)
        #expect(!engine.canUndo)

        let first = try! #require(engine.currentCard)
        let trashed1 = engine.swipeLeftStageTrash()
        #expect(trashed1?.id == first.id)
        #expect(engine.stagedTrashCount == 1)
        #expect(engine.stagedSavingsBytes == first.byteSize)
        #expect(engine.remainingCount == 5)
        #expect(engine.canUndo)

        let second = try! #require(engine.currentCard)
        _ = engine.swipeRightKeep()
        #expect(engine.keptIDs.contains(second.id))
        #expect(engine.stagedSavingsBytes == first.byteSize)
        #expect(engine.remainingCount == 4)

        // Undo Keep -> restores second card to top of deck
        let undoneKeep = engine.undoLastDecision()
        #expect(undoneKeep?.candidate.id == second.id)
        #expect(undoneKeep?.decision == .keep)
        #expect(engine.currentCard?.id == second.id)
        #expect(engine.remainingCount == 5)

        // Undo Trash -> restores first card and resets staged savings to 0
        let undoneTrash = engine.undoLastDecision()
        #expect(undoneTrash?.candidate.id == first.id)
        #expect(engine.stagedSavingsBytes == 0)
        #expect(engine.stagedTrashCount == 0)
        #expect(engine.currentCard?.id == first.id)

        // Stage again and commit batch
        _ = engine.swipeLeftStageTrash()
        let committed = engine.markStagedCommitted()
        #expect(committed.map(\.id) == [first.id])
        #expect(engine.stagedSavingsBytes == 0)
        #expect(engine.committedDeletedIDs.contains(first.id))

        // Month bucket filtering
        let buckets = SwipeDeclutterEngine.monthBuckets(from: candidates)
        #expect(!buckets.isEmpty)
        let firstBucket = buckets[0]
        engine.setFilter(.month(id: firstBucket.id, label: firstBucket.label))
        #expect(engine.remainingCount <= firstBucket.count)
    }

    @Test("MediaOptimizerEngine estimates 50-80% HEVC hardware video compression and Live Photo still savings")
    func mediaOptimizerCompressionAndLivePhotoEstimates() {
        let report = PhotoDeclutterEngine.analyze(candidates: DemoLibrary.mediaCandidates())
        let video4K = try! #require(report.largeVideos.first)

        let est1080 = MediaOptimizerEngine.estimateVideoCompression(for: video4K, preset: .hevc1080pBalanced)
        let est4K = MediaOptimizerEngine.estimateVideoCompression(for: video4K, preset: .hevc4KHighEfficiency)

        #expect(est1080.savingsPercent >= 50 && est1080.savingsPercent <= 80)
        #expect(est4K.savingsPercent >= 48 && est4K.savingsPercent <= 75)
        #expect(est1080.savedBytes > est4K.savedBytes)

        let live = try! #require(report.livePhotos.first)
        let liveEst = MediaOptimizerEngine.estimateLivePhotoStillConversion(for: live)
        #expect(liveEst.savingsPercent == 68)
        #expect(liveEst.savedBytes + liveEst.estimatedAfterBytes == live.byteSize)
    }

    @Test("CalendarSpamScanner flags rogue subscriptions, scareware keywords, sketchy TLDs, and daily spam alerts while sparing legit events")
    func calendarSpamHeuristics() {
        let calendars = DemoLibrary.calendarRecords()
        let events = DemoLibrary.calendarEvents()

        let report = CalendarSpamScanner.analyze(calendars: calendars, events: events)

        // Legitimate "Dentist Checkup" and "US Holidays" calendar must NEVER be flagged
        #expect(!report.flaggedEvents.contains { $0.event.id == "demo-evt-legit-dentist" })
        #expect(!report.suspiciousSubscribedCalendars.contains { $0.id == "demo-cal-holidays" })

        // Rogue subscribed calendar + 3 spam events flagged
        #expect(report.suspiciousSubscribedCalendars.map(\.id) == ["demo-cal-rogue-sub"])
        #expect(report.flaggedEvents.count == 3)
        #expect(report.removableEvents.count == 2)
        #expect(report.readOnlySubscriptionEvents.count == 1)

        let virusFinding = try! #require(report.flaggedEvents.first { $0.id == "demo-evt-spam-virus" })
        #expect(virusFinding.reasons.contains(.scarewareOrPhishingKeyword))
        #expect(virusFinding.reasons.contains(.suspiciousLinkDomain))
        #expect(virusFinding.reasons.contains(.highFrequencyDailySpamAlert))
    }

    @Test("ContactsDeclutterEngine normalizes phone/email/name duplicates, flags incomplete contacts, and enforces mandatory .vcf backup")
    func contactsNormalizationClusteringAndVCardBackup() throws {
        #expect(ContactsDeclutterEngine.normalizePhone("+1 (415) 555-0148") == "4155550148")
        #expect(ContactsDeclutterEngine.normalizePhone("415.555.0148") == "4155550148")
        #expect(ContactsDeclutterEngine.normalizeEmail("  Jordan.Patel@HarborLabs.Example ") == "jordan.patel@harborlabs.example")

        let contacts = DemoLibrary.contactRecords()
        let report = ContactsDeclutterEngine.analyze(contacts: contacts)

        #expect(report.duplicateClusters.count == 3)
        #expect(report.redundantDuplicateCount == 3)
        #expect(report.incompleteContacts.count == 2)

        let mayaCluster = try! #require(report.duplicateClusters.first { $0.mergedPreview.displayName == "Maya Lin" })
        #expect(mayaCluster.mergedPreview.primaryContactID == "demo-ct-maya-1")
        #expect(mayaCluster.mergedPreview.redundantContactIDs == ["demo-ct-maya-2"])
        #expect(mayaCluster.mergedPreview.mergedPhones.count == 2)
        #expect(mayaCluster.mergedPreview.mergedEmails.count == 2)

        // Mandatory .vcf backup vault tests
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("ClearMyiPhoneVCardVault-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let vault = ContactsBackupVault(directoryURL: tempDir)
        #expect(throws: ContactsBackupError.emptyVCardPayload) {
            _ = try vault.saveSnapshot(vcardData: Data(), contactCount: 0)
        }
        #expect(throws: ContactsBackupError.invalidVCardFormat) {
            _ = try vault.saveSnapshot(vcardData: Data("not a vcard".utf8), contactCount: 1)
        }

        let vcardData = ContactsDeclutterEngine.serializeVCardSnapshot(contacts: contacts)
        let saved = try vault.saveSnapshot(vcardData: vcardData, contactCount: contacts.count)
        #expect(FileManager.default.fileExists(atPath: saved.fileURL.path))
        #expect(saved.contactCount == contacts.count)
        #expect(vault.listBackups().count == 1)
    }

    @Test("PrivacyHygieneEngine strips real ImageIO GPS, EXIF, TIFF, and MakerApple metadata dictionaries while keeping pixels intact")
    func imageIOExifAndGPSScrubbing() throws {
        let width = 64
        let height = 48
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        let ctx = try #require(CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ))
        ctx.setFillColor(CGColor(srgbRed: 0.32, green: 0.52, blue: 0.92, alpha: 1.0))
        ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))
        let cgImage = try #require(ctx.makeImage())

        let dirtyMutable = NSMutableData()
        let dest = try #require(CGImageDestinationCreateWithData(
            dirtyMutable as CFMutableData,
            UTType.jpeg.identifier as CFString,
            1,
            nil
        ))

        let dirtyMetadata: [CFString: Any] = [
            kCGImagePropertyGPSDictionary: [
                kCGImagePropertyGPSLatitude: 37.7749,
                kCGImagePropertyGPSLatitudeRef: "N",
                kCGImagePropertyGPSLongitude: 122.4194,
                kCGImagePropertyGPSLongitudeRef: "W"
            ],
            kCGImagePropertyExifDictionary: [
                kCGImagePropertyExifDateTimeOriginal: "2026:11:18 16:42:10",
                kCGImagePropertyExifLensModel: "iPhone Main Camera 24mm f/1.78",
                kCGImagePropertyExifBodySerialNumber: "SN-PRIVATE-99182"
            ],
            kCGImagePropertyTIFFDictionary: [
                kCGImagePropertyTIFFMake: "Apple",
                kCGImagePropertyTIFFModel: "iPhone",
                kCGImagePropertyTIFFSoftware: "26.0"
            ],
            kCGImagePropertyMakerAppleDictionary: [
                "1": "PrivateMakerNotePayload"
            ]
        ]
        CGImageDestinationAddImage(dest, cgImage, dirtyMetadata as CFDictionary)
        #expect(CGImageDestinationFinalize(dest))

        let dirtyData = dirtyMutable as Data
        let beforeSummary = try #require(PrivacyHygieneEngine.inspectImageMetadata(data: dirtyData))
        #expect(beforeSummary.hasGPSCoordinates)
        #expect(beforeSummary.exifTagCount >= 2)
        #expect(beforeSummary.tiffAndDeviceTagCount >= 2)
        #expect(!beforeSummary.isClean)

        // Scrub metadata
        let cleanData = try PrivacyHygieneEngine.scrubImageMetadata(data: dirtyData)
        let afterSummary = try #require(PrivacyHygieneEngine.inspectImageMetadata(data: cleanData))
        #expect(!afterSummary.hasGPSCoordinates)
        #expect(afterSummary.exifTagCount == 0)
        #expect(afterSummary.tiffAndDeviceTagCount == 0)
        #expect(afterSummary.isClean)
        #expect(afterSummary.pixelWidth == width)
        #expect(afterSummary.pixelHeight == height)

        // Double-check raw CGImageSource properties directly
        let cleanSource = try #require(CGImageSourceCreateWithData(cleanData as CFData, nil))
        let rawProps = try #require(CGImageSourceCopyPropertiesAtIndex(cleanSource, 0, nil) as? [CFString: Any])
        #expect(rawProps[kCGImagePropertyGPSDictionary] == nil)
        #expect(rawProps[kCGImagePropertyMakerAppleDictionary] == nil)
    }

    @Test("PrivacyHygieneEngine strips PDF document metadata and removes URL tracking query parameters")
    func pdfScrubbingAndClipboardURLSanitizer() throws {
        // 1. PDF Metadata scrubbing
        let pageRect = CGRect(x: 0, y: 0, width: 200, height: 200)
        let pdfMutable = NSMutableData()
        var mediaBox = pageRect
        let consumer = try #require(CGDataConsumer(data: pdfMutable as CFMutableData))
        let pdfCtx = try #require(CGContext(consumer: consumer, mediaBox: &mediaBox, nil))
        pdfCtx.beginPDFPage(nil)
        pdfCtx.setFillColor(CGColor(gray: 0.2, alpha: 1.0))
        pdfCtx.fill(CGRect(x: 20, y: 20, width: 80, height: 80))
        pdfCtx.endPDFPage()
        pdfCtx.closePDF()

        let doc = try #require(PDFDocument(data: pdfMutable as Data))
        doc.documentAttributes = [
            PDFDocumentAttribute.authorAttribute: "Private Author Name",
            PDFDocumentAttribute.titleAttribute: "Confidential Scan",
            PDFDocumentAttribute.subjectAttribute: "Internal ID"
        ]
        let authoredPDFData = try #require(doc.dataRepresentation())

        let cleanPDFData = try PrivacyHygieneEngine.scrubPDFMetadata(data: authoredPDFData)
        let reloadedPDF = try #require(PDFDocument(data: cleanPDFData))
        #expect(reloadedPDF.pageCount == 1)
        let authorAfter = reloadedPDF.documentAttributes?[PDFDocumentAttribute.authorAttribute] as? String ?? ""
        #expect(authorAfter.isEmpty)

        // 2. Tracking URL parameter stripping
        let dirtyText = "Check this out: https://example.org/shop/item?sku=A91&utm_source=feed&utm_campaign=winter&fbclid=IwAR123&gclid=EAIaIQ&si=9988&mc_eid=abc&_hsenc=p2ANq&mkt_tok=tok99&page=2"
        let sanitized = PrivacyHygieneEngine.sanitizeTrackingURLs(in: dirtyText)
        #expect(sanitized.didModify)
        #expect(sanitized.cleanedText == "Check this out: https://example.org/shop/item?sku=A91&page=2")
        #expect(sanitized.removedParameters.contains("utm_source"))
        #expect(sanitized.removedParameters.contains("fbclid"))
        #expect(sanitized.removedParameters.contains("gclid"))
        #expect(sanitized.removedParameters.contains("mkt_tok"))
    }
}
