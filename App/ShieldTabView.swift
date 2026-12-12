import PhotosUI
import SwiftUI
import UIKit
import UniformTypeIdentifiers
import ClearMyiPhoneCore

struct ShieldTabView: View {
    @Bindable var viewModel: AppViewModel
    @State private var activeSection: ShieldSection = .all
    @State private var selectedPhotoPickerItem: PhotosPickerItem?
    @State private var isPDFImporterPresented = false
    @State private var isSafariGuideExpanded = false

    enum ShieldSection: String, CaseIterable, Identifiable {
        case all = "All Shield"
        case calendar = "Calendar & Web"
        case contacts = "Contacts + .vcf"
        case privacy = "EXIF & Links"

        var id: String { rawValue }
    }

    var body: some View {
        ZStack {
            AuroraBackgroundView(tab: .shield)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 15) {
                    TopHeaderBar(
                        subtitle: "Calendar Shield, Contacts .vcf Merger & EXIF Hygiene",
                        isDemoMode: viewModel.isDemoMode,
                        protectedCount: viewModel.protectedEntries.count,
                        onOpenVault: { viewModel.isVaultSheetPresented = true }
                    )

                    shieldOverviewHero
                    sectionPills

                    if activeSection == .all || activeSection == .calendar {
                        calendarSpamSection
                        safariWebPushHygieneCard
                    }

                    if activeSection == .all || activeSection == .contacts {
                        contactsMergerSection
                    }

                    if activeSection == .all || activeSection == .privacy {
                        exifAndClipboardSection
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 28)
            }
        }
        .onChange(of: selectedPhotoPickerItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self) {
                    viewModel.scrubPickedImageData(data)
                }
            }
        }
        .fileImporter(
            isPresented: $isPDFImporterPresented,
            allowedContentTypes: [.pdf],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let first = urls.first {
                viewModel.scrubPickedPDFFile(first)
            }
        }
    }

    private var shieldOverviewHero: some View {
        let calThreats = viewModel.calendarSpamReport.flaggedEvents.count
        let contactMerges = viewModel.contactsReport.duplicateClusters.count
        let strippedTags = viewModel.lastMetadataSummary?.totalSensitiveFieldCount ?? 0

        return GlassBentoCard(cornerRadius: 22, padding: 17, tint: AppTab.shield.primaryAurora) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(AppTab.shield.secondaryAurora)
                    Text("ON-DEVICE PRIVACY & HYGIENE SHIELD")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(0.85)
                        .foregroundStyle(AuroraPalette.textSecondary)
                }

                HStack(spacing: 12) {
                    heroMiniStat(value: "\(calThreats)", label: "Spam Alerts")
                    heroMiniStat(value: "\(contactMerges)", label: "Contact Merges")
                    heroMiniStat(value: "\(strippedTags)", label: "EXIF Tags")
                }

                Text("Audits rogue calendar invitations, backs up `.vcf` snapshots before merging duplicate contacts, and strips GPS/EXIF & tracking URLs locally.")
                    .font(.system(size: 12))
                    .foregroundStyle(AuroraPalette.textSecondary)
            }
        }
    }

    private func heroMiniStat(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(AppTab.shield.heroMetricGradient)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(AuroraPalette.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var sectionPills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ShieldSection.allCases) { sec in
                    let active = activeSection == sec
                    Button {
                        activeSection = sec
                    } label: {
                        Text(sec.rawValue)
                            .font(.system(size: 12, weight: active ? .semibold : .medium))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(
                                Capsule().fill(
                                    active
                                        ? AnyShapeStyle(AppTab.shield.accentGradient)
                                        : AnyShapeStyle(Color.white.opacity(0.07))
                                )
                            )
                            .overlay(
                                Capsule().strokeBorder(Color.white.opacity(active ? 0.30 : 0.12), lineWidth: 0.7)
                            )
                            .foregroundStyle(.white.opacity(active ? 1.0 : 0.78))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - 1. Calendar Spam & Phishing Shield

    private var calendarSpamSection: some View {
        let report = viewModel.calendarSpamReport
        return GlassBentoCard(cornerRadius: 20, padding: 15) {
            VStack(alignment: .leading, spacing: 11) {
                HStack {
                    Label("Calendar Spam & Phishing Shield", systemImage: "calendar.badge.exclamationmark")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Spacer()
                    Button {
                        Task { await viewModel.scanCalendarSpam() }
                    } label: {
                        Text(viewModel.hasScannedCalendars ? "Rescan" : "Scan")
                            .font(.system(size: 12, weight: .semibold))
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(AppTab.shield.accentGradient))
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                }

                if !viewModel.hasScannedCalendars {
                    Text("Scan EventKit locally for rogue `.ics` subscriptions, fake virus scareware alerts, and phishing domains.")
                        .font(.system(size: 12))
                        .foregroundStyle(AuroraPalette.textSecondary)
                } else if report.flaggedEvents.isEmpty && report.suspiciousSubscribedCalendars.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(AuroraPalette.keeperEmerald)
                        Text("Zero rogue calendar subscriptions or phishing alerts detected.")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white.opacity(0.88))
                    }
                } else {
                    ForEach(report.flaggedEvents) { finding in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(finding.event.title)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                Spacer()
                                Text(finding.canRemoveDirectly ? "Removable" : "Subscribed")
                                    .font(.system(size: 10, weight: .bold))
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2.5)
                                    .background(
                                        Capsule().fill(
                                            finding.canRemoveDirectly
                                                ? Color(red: 0.96, green: 0.30, blue: 0.42).opacity(0.22)
                                                : Color.orange.opacity(0.22)
                                        )
                                    )
                                    .foregroundStyle(finding.canRemoveDirectly ? Color(red: 1.0, green: 0.52, blue: 0.58) : .orange)
                            }
                            Text("\(finding.matchedIndicator) · Calendar: \(finding.event.calendarTitle)")
                                .font(.system(size: 11))
                                .foregroundStyle(AuroraPalette.textSecondary)
                                .lineLimit(1)
                        }
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white.opacity(0.05)))
                    }

                    HStack(spacing: 10) {
                        if !report.removableEvents.isEmpty {
                            Button {
                                viewModel.purgeRemovableSpamEvents()
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "trash.fill")
                                    Text("Purge \(report.removableEvents.count) Spam Events")
                                }
                                .font(.system(size: 12, weight: .semibold))
                                .padding(.horizontal, 13)
                                .padding(.vertical, 9)
                                .background(Capsule().fill(AppTab.shield.accentGradient))
                                .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)
                        }

                        if !report.suspiciousSubscribedCalendars.isEmpty {
                            Button {
                                if let url = URL(string: UIApplication.openSettingsURLString) {
                                    UIApplication.shared.open(url)
                                }
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "gear")
                                    Text("Calendar Accounts Guide")
                                }
                                .font(.system(size: 12, weight: .semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .background(Capsule().fill(Color.white.opacity(0.10)))
                                .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    if !report.suspiciousSubscribedCalendars.isEmpty {
                        Text("System-managed subscription detected (“\(report.suspiciousSubscribedCalendars[0].title)”): open Settings → Apps → Calendar → Calendar Accounts → Subscribed Calendars → Delete Account.")
                            .font(.system(size: 11))
                            .foregroundStyle(AuroraPalette.textMuted)
                    }
                }
            }
        }
    }

    private var safariWebPushHygieneCard: some View {
        GlassBentoCard(cornerRadius: 18, padding: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Button {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        isSafariGuideExpanded.toggle()
                    }
                } label: {
                    HStack {
                        Label("Safari Web Push & Website Data Hygiene", systemImage: "safari.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                        Spacer()
                        Image(systemName: isSafariGuideExpanded ? "chevron.up" : "chevron.down")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(AuroraPalette.textSecondary)
                    }
                }
                .buttonStyle(.plain)

                Text("Stop rogue Home Screen Web Push notifications and reclaim gigabytes of cached Safari site storage.")
                    .font(.system(size: 12))
                    .foregroundStyle(AuroraPalette.textSecondary)

                if isSafariGuideExpanded {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("1. Settings → Notifications → scroll to Web Clips / Safari sites → toggle off unfamiliar domains.")
                        Text("2. Settings → Apps → Safari → Clear History and Website Data (or Advanced → Website Data to prune heavy origins selectively).")
                        Text("3. Settings → Apps → Safari → Pop-up Blocking & Fraudulent Website Warning → ensure both are enabled.")
                    }
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.86))
                    .padding(.top, 2)
                }
            }
        }
    }

    // MARK: - 2. Smart Contacts Declutter & Safe Merger

    private var contactsMergerSection: some View {
        let report = viewModel.contactsReport
        return GlassBentoCard(cornerRadius: 20, padding: 15) {
            VStack(alignment: .leading, spacing: 11) {
                HStack {
                    Label("Smart Contacts Merger", systemImage: "person.2.crop.square.stack.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Spacer()
                    Button {
                        Task { await viewModel.scanContacts() }
                    } label: {
                        Text(viewModel.hasScannedContacts ? "Rescan" : "Scan")
                            .font(.system(size: 12, weight: .semibold))
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(AppTab.shield.accentGradient))
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                }

                HStack(spacing: 6) {
                    Image(systemName: "lock.doc.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(AuroraPalette.keeperEmerald)
                    Text("Mandatory Safety: Auto-saves timestamped `.vcf` backup before any merge or delete.")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(AuroraPalette.keeperEmerald)
                }

                if viewModel.hasScannedContacts {
                    ForEach(report.duplicateClusters) { cluster in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(cluster.mergedPreview.displayName) · \(cluster.contacts.count) cards")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(.white)
                                Text("\(cluster.matchReason) · Merges \(cluster.mergedPreview.mergedPhones.count) phones & \(cluster.mergedPreview.mergedEmails.count) emails")
                                    .font(.system(size: 11))
                                    .foregroundStyle(AuroraPalette.textSecondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            Image(systemName: "arrow.triangle.merge")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(AppTab.shield.secondaryAurora)
                        }
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white.opacity(0.05)))
                    }

                    HStack(spacing: 9) {
                        if !report.duplicateClusters.isEmpty {
                            Button {
                                viewModel.backupAndMergeAllDuplicateContacts()
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "arrow.triangle.merge")
                                    Text("Backup & Merge (\(report.duplicateClusters.count))")
                                }
                                .font(.system(size: 12, weight: .semibold))
                                .padding(.horizontal, 13)
                                .padding(.vertical, 9)
                                .background(Capsule().fill(AppTab.shield.accentGradient))
                                .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)
                        }

                        if !report.incompleteContacts.isEmpty {
                            Button {
                                viewModel.backupAndRemoveIncompleteContacts()
                            } label: {
                                Text("Clean \(report.incompleteContacts.count) Empty Shells")
                                    .font(.system(size: 12, weight: .semibold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 9)
                                    .background(Capsule().fill(Color.white.opacity(0.10)))
                                    .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                if let latestBackup = viewModel.contactsBackups.first {
                    Divider().overlay(Color.white.opacity(0.10))
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Latest `.vcf` Recovery Snapshot")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white)
                            Text("\(latestBackup.contactCount) contacts · \(ByteFormatting.string(fromByteCount: latestBackup.byteSize))")
                                .font(.system(size: 11))
                                .foregroundStyle(AuroraPalette.textSecondary)
                        }
                        Spacer()
                        ShareLink(item: latestBackup.fileURL) {
                            Label("Export", systemImage: "square.and.arrow.up")
                                .font(.system(size: 11, weight: .semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(Color.white.opacity(0.10)))
                                .foregroundStyle(.white)
                        }
                        Button {
                            viewModel.restoreContactsBackup(latestBackup)
                        } label: {
                            Text("Restore")
                                .font(.system(size: 11, weight: .semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(AuroraPalette.keeperEmerald.opacity(0.20)))
                                .foregroundStyle(AuroraPalette.keeperEmerald)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - 3. Privacy EXIF / GPS Scrubber & Clipboard Tracking-URL Sanitizer

    private var exifAndClipboardSection: some View {
        GlassBentoCard(cornerRadius: 20, padding: 15) {
            VStack(alignment: .leading, spacing: 12) {
                Label("EXIF / GPS Scrubber & Link Sanitizer", systemImage: "location.slash.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)

                if let summary = viewModel.lastMetadataSummary {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(summary.detectedPrivacyTags, id: \.self) { tag in
                            HStack(spacing: 6) {
                                Image(systemName: "shield.checkered")
                                    .font(.system(size: 11))
                                    .foregroundStyle(AppTab.shield.secondaryAurora)
                                Text(tag)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(.white.opacity(0.9))
                            }
                        }
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white.opacity(0.05)))
                }

                HStack(spacing: 9) {
                    PhotosPicker(selection: $selectedPhotoPickerItem, matching: .images) {
                        HStack(spacing: 5) {
                            Image(systemName: "photo.badge.checkmark")
                            Text("Scrub Photo EXIF")
                        }
                        .font(.system(size: 12, weight: .semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(AppTab.shield.accentGradient))
                        .foregroundStyle(.white)
                    }

                    Button {
                        isPDFImporterPresented = true
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "doc.text.fill")
                            Text("Scrub PDF")
                        }
                        .font(.system(size: 12, weight: .semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(Color.white.opacity(0.10)))
                        .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)

                    if let cleanURL = viewModel.scrubbedShareFileURL {
                        ShareLink(item: cleanURL) {
                            HStack(spacing: 4) {
                                Image(systemName: "square.and.arrow.up")
                                Text("Share Clean")
                            }
                            .font(.system(size: 12, weight: .bold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .background(Capsule().fill(AuroraPalette.keeperEmerald.opacity(0.22)))
                            .foregroundStyle(AuroraPalette.keeperEmerald)
                        }
                    }
                }

                Divider().overlay(Color.white.opacity(0.10))

                VStack(alignment: .leading, spacing: 8) {
                    Text("Clipboard Tracking-Link Sanitizer")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)

                    if let clip = viewModel.lastClipboardSanitizeResult, clip.didModify {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Stripped: \(clip.removedParameters.joined(separator: ", "))")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(AuroraPalette.keeperEmerald)
                            Text(clip.cleanedText)
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(AuroraPalette.textSecondary)
                                .lineLimit(1)
                        }
                        .padding(9)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 11, style: .continuous).fill(Color.white.opacity(0.05)))
                    }

                    HStack(spacing: 9) {
                        Button {
                            viewModel.sanitizeClipboardTrackingLinks()
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "link.badge.plus")
                                Text("Clean Copied Link")
                            }
                            .font(.system(size: 12, weight: .semibold))
                            .padding(.horizontal, 13)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(Color.white.opacity(0.11)))
                            .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)

                        Button {
                            viewModel.wipeClipboard()
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "scissors")
                                Text("Wipe Clipboard")
                            }
                            .font(.system(size: 12, weight: .semibold))
                            .padding(.horizontal, 13)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(Color.white.opacity(0.07)))
                            .foregroundStyle(AuroraPalette.textSecondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
