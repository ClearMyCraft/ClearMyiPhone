import PhotosUI
import SwiftUI
import UIKit
import UniformTypeIdentifiers
import ClearMyiPhoneCore

struct ShieldTabView: View {
    @Bindable var viewModel: AppViewModel
    @ObservedObject private var localizer = AppLocalizer.shared
    @State private var activeSection: ShieldSection = .all
    @State private var selectedPhotoPickerItem: PhotosPickerItem?
    @State private var isPDFImporterPresented = false
    @State private var isSafariGuideExpanded = false
    @State private var pendingAction: PendingShieldAction?

    /// Actions that change the calendar or the address book. Each one waits for an explicit yes.
    enum PendingShieldAction: Identifiable {
        case purgeSpam(count: Int)
        case mergeContacts(count: Int)
        case removeShells(count: Int)
        case restoreContacts(ContactsBackupItem)

        var id: String {
            switch self {
            case .purgeSpam: return "purgeSpam"
            case .mergeContacts: return "mergeContacts"
            case .removeShells: return "removeShells"
            case .restoreContacts: return "restoreContacts"
            }
        }
    }

    enum ShieldSection: String, CaseIterable, Identifiable {
        case all
        case calendar
        case contacts
        case privacy

        var id: String { rawValue }

        func localizedTitle(in locale: AppLocale) -> String {
            switch self {
            case .all: return AppLocalizer.string(.shieldPillAll, locale: locale)
            case .calendar: return AppLocalizer.string(.shieldPillCalendar, locale: locale)
            case .contacts: return AppLocalizer.string(.shieldPillContacts, locale: locale)
            case .privacy: return AppLocalizer.string(.shieldPillPrivacy, locale: locale)
            }
        }
    }

    var body: some View {
        ZStack {
            AuroraBackgroundView(tab: .shield)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 15) {
                    TopHeaderBar(
                        subtitle: AppTab.shield.localizedHeaderSubtitle(in: localizer.resolvedLocale),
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
        .alert(item: $pendingAction) { action in
            confirmationAlert(for: action)
        }
    }

    private func confirmationAlert(for action: PendingShieldAction) -> Alert {
        let title: String
        let message: String
        let confirmLabel: String
        let perform: () -> Void
        var isDestructive = true

        switch action {
        case .purgeSpam(let count):
            title = localizer.f(.confirmPurgeSpamTitle, count)
            message = localizer.t(.confirmPurgeSpamBody)
            confirmLabel = localizer.t(.purgeSpamEventsButton)
            perform = { viewModel.purgeRemovableSpamEvents() }
        case .mergeContacts(let count):
            title = localizer.f(.confirmMergeContactsTitle, count)
            message = localizer.t(.confirmMergeContactsBody)
            confirmLabel = localizer.t(.backupAndMergeButton)
            perform = { viewModel.backupAndMergeAllDuplicateContacts() }
        case .removeShells(let count):
            title = localizer.f(.confirmRemoveShellsTitle, count)
            message = localizer.t(.confirmRemoveShellsBody)
            confirmLabel = localizer.t(.cleanEmptyShellsButton)
            perform = { viewModel.backupAndRemoveIncompleteContacts() }
        case .restoreContacts(let backup):
            title = localizer.t(.confirmRestoreContactsTitle)
            message = localizer.t(.confirmRestoreContactsBody)
            confirmLabel = localizer.t(.restoreButton)
            perform = { viewModel.restoreContactsBackup(backup) }
            isDestructive = false
        }

        let confirmText = Text(confirmLabel)
        return Alert(
            title: Text(title),
            message: Text(message),
            primaryButton: isDestructive
                ? .destructive(confirmText, action: perform)
                : .default(confirmText, action: perform),
            secondaryButton: .cancel(Text(localizer.t(.cancelButton)))
        )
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
                    Text(localizer.t(.shieldHeroEyebrow))
                        .font(.system(size: 11, weight: .bold))
                        .tracking(0.85)
                        .foregroundStyle(AuroraPalette.textSecondary)
                }

                HStack(spacing: 12) {
                    heroMiniStat(value: String(calThreats), label: localizer.t(.shieldStatSpamAlerts))
                    heroMiniStat(value: String(contactMerges), label: localizer.t(.shieldStatContactMerges))
                    heroMiniStat(value: String(strippedTags), label: localizer.t(.shieldStatExifTags))
                }

                Text(localizer.t(.shieldHeroBody))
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
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var sectionPills: some View {
        let loc = localizer.resolvedLocale
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ShieldSection.allCases) { sec in
                    let active = activeSection == sec
                    Button {
                        activeSection = sec
                    } label: {
                        Text(sec.localizedTitle(in: loc))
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
        let loc = localizer.resolvedLocale
        let report = viewModel.calendarSpamReport
        return GlassBentoCard(cornerRadius: 20, padding: 15) {
            VStack(alignment: .leading, spacing: 11) {
                HStack {
                    Label(localizer.t(.calendarShieldHeader), systemImage: "calendar.badge.exclamationmark")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Spacer()
                    Button {
                        Task { await viewModel.scanCalendarSpam() }
                    } label: {
                        Text(viewModel.hasScannedCalendars ? localizer.t(.rescanButton) : localizer.t(.scanButton))
                            .font(.system(size: 12, weight: .semibold))
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(AppTab.shield.accentGradient))
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                }

                if !viewModel.hasScannedCalendars {
                    Text(localizer.t(.calendarScanPromptBody))
                        .font(.system(size: 12))
                        .foregroundStyle(AuroraPalette.textSecondary)
                } else if report.flaggedEvents.isEmpty && report.suspiciousSubscribedCalendars.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(AuroraPalette.keeperEmerald)
                        Text(localizer.t(.calendarZeroThreatsBody))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white.opacity(0.88))
                    }
                } else {
                    ForEach(report.flaggedEvents) { finding in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(finding.event.localizedTitle(in: loc))
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                Spacer()
                                Text(finding.canRemoveDirectly ? localizer.t(.removeButton) : localizer.t(.webCalBadge))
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
                            Text(
                                localizer.f(
                                    .pairSeparatedByDot,
                                    finding.localizedMatchedIndicator(in: loc),
                                    finding.event.localizedCalendarTitle(in: loc)
                                )
                            )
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
                                pendingAction = .purgeSpam(count: report.removableEvents.count)
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "trash.fill")
                                    Text(localizer.f(.buttonWithCount, localizer.t(.purgeSpamEventsButton), report.removableEvents.count))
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
                                    Text(localizer.t(.calendarAccountsGuideButton))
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
                        Text(
                            localizer.f(
                                .subscribedCalendarDeleteGuide,
                                report.suspiciousSubscribedCalendars[0].localizedTitle(in: loc)
                            )
                        )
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
                        Label(localizer.t(.safariHygieneHeader), systemImage: "safari.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                        Spacer()
                        Image(systemName: isSafariGuideExpanded ? "chevron.up" : "chevron.down")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(AuroraPalette.textSecondary)
                    }
                }
                .buttonStyle(.plain)

                Text(localizer.t(.safariHygieneBody))
                    .font(.system(size: 12))
                    .foregroundStyle(AuroraPalette.textSecondary)

                if isSafariGuideExpanded {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(localizer.t(.safariGuideStep1))
                        Text(localizer.t(.safariGuideStep2))
                        Text(localizer.t(.safariGuideStep3))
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
        let loc = localizer.resolvedLocale
        let report = viewModel.contactsReport
        return GlassBentoCard(cornerRadius: 20, padding: 15) {
            VStack(alignment: .leading, spacing: 11) {
                HStack {
                    Label(localizer.t(.contactsMergerHeader), systemImage: "person.2.crop.square.stack.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Spacer()
                    Button {
                        Task { await viewModel.scanContacts() }
                    } label: {
                        Text(viewModel.hasScannedContacts ? localizer.t(.rescanButton) : localizer.t(.scanButton))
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
                    Text(localizer.t(.contactsSafetyPledge))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(AuroraPalette.keeperEmerald)
                }

                if viewModel.hasScannedContacts {
                    ForEach(report.duplicateClusters) { cluster in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(
                                    localizer.f(
                                        .contactClusterHeaderLine,
                                        cluster.mergedPreview.localizedDisplayName(in: loc),
                                        cluster.contacts.count
                                    )
                                )
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(.white)
                                Text(
                                    localizer.f(
                                        .contactClusterDetailLine,
                                        cluster.localizedMatchReason(in: loc),
                                        cluster.mergedPreview.mergedPhones.count,
                                        cluster.mergedPreview.mergedEmails.count
                                    )
                                )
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
                                pendingAction = .mergeContacts(count: report.duplicateClusters.count)
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "arrow.triangle.merge")
                                    Text(localizer.f(.buttonWithCount, localizer.t(.backupAndMergeButton), report.duplicateClusters.count))
                                }
                                .font(.system(size: 12, weight: .semibold))
                                .padding(.horizontal, 13)
                                .padding(.vertical, 9)
                                .background(Capsule().fill(AppTab.shield.accentGradient))
                                .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)
                        }

                        if !report.removableEmptyShells.isEmpty {
                            Button {
                                pendingAction = .removeShells(count: report.removableEmptyShells.count)
                            } label: {
                                Text(localizer.f(.buttonWithCount, localizer.t(.cleanEmptyShellsButton), report.removableEmptyShells.count))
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
                            Text(localizer.t(.latestVcfSnapshotLabel))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white)
                            Text(
                                localizer.f(
                                    .vcfBackupSummaryLine,
                                    latestBackup.contactCount,
                                    ByteFormatting.string(fromByteCount: latestBackup.byteSize, locale: loc)
                                )
                            )
                                .font(.system(size: 11))
                                .foregroundStyle(AuroraPalette.textSecondary)
                        }
                        Spacer()
                        ShareLink(item: latestBackup.fileURL) {
                            Label(localizer.t(.exportButton), systemImage: "square.and.arrow.up")
                                .font(.system(size: 11, weight: .semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(Color.white.opacity(0.10)))
                                .foregroundStyle(.white)
                        }
                        Button {
                            pendingAction = .restoreContacts(latestBackup)
                        } label: {
                            Text(localizer.t(.restoreButton))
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
        let loc = localizer.resolvedLocale
        let scrubPhotoTitle = localizer.t(.scrubPhotoExifButton)
        return GlassBentoCard(cornerRadius: 20, padding: 15) {
            VStack(alignment: .leading, spacing: 12) {
                Label(localizer.t(.exifScrubberHeader), systemImage: "location.slash.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)

                if let summary = viewModel.lastMetadataSummary {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(summary.localizedDetectedPrivacyTags(in: loc), id: \.self) { tag in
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
                            Text(scrubPhotoTitle)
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
                            Text(localizer.t(.scrubPdfButton))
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
                                Text(localizer.t(.shareCleanButton))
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
                    Text(localizer.t(.clipboardSanitizerHeader))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)

                    if let clip = viewModel.lastClipboardSanitizeResult, clip.didModify {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(localizer.f(.removedTrackingParamsLine, clip.removedParameters.joined(separator: ", ")))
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
                                Text(localizer.t(.cleanCopiedLinkButton))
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
                                Text(localizer.t(.wipeClipboardButton))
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
