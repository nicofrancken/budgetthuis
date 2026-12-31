import SwiftUI

/// Every component in every state, for previews. Not used by the app.
///
/// The components take finished strings, so a locale modifier cannot translate them. The gallery therefore
/// carries its sample text per language (`GallerySamples`); pick the language when you create it.
struct ComponentGallery: View {
    @Environment(\.theme) private var theme
    private let samples: GallerySamples
    @State private var selection = "mobile"

    init(samples: GallerySamples = .dutch) {
        self.samples = samples
    }

    private var tabs: [HeaderTabItem<String>] {
        [
            .init(id: "energy", title: samples.energy, systemImages: ["bolt.fill", "drop.fill"]),
            .init(id: "mobile", title: samples.mobile, systemImages: ["simcard.fill"]),
            .init(id: "internet", title: samples.internetAndTV, systemImages: ["wifi", "tv.fill"]),
        ]
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                AppHeader(title: samples.greeting) {
                    HeaderIconButton(systemImage: "square.3.layers.3d.down.right", accessibilityLabel: samples.costs) {}
                } tabs: {
                    HeaderTabStrip(items: tabs, selection: $selection)
                }

                VStack(spacing: theme.spacing.l) {
                    HStack {
                        Text(samples.overview).textStyle(theme.typography.sectionTitle)
                        Spacer()
                        DropdownChip(title: samples.phoneNumber, accessibilityLabel: samples.chooseSubscription) {
                            Button(samples.phoneNumber) {}
                        }
                    }

                    UsageCard(systemImage: "cellularbars", title: samples.internetUsage, label: samples.dataLabel, value: samples.dataValueLow, progress: 0.21, style: .green, accessibilitySummary: samples.dataSummaryLow)

                    UsageCard(systemImage: "cellularbars", title: samples.internetUsage, label: samples.dataLabel, value: samples.dataValueHigh, progress: 0.93, style: .warning, statusMessage: samples.almostUsedUp, accessibilitySummary: samples.dataSummaryHigh)

                    UsageCard(systemImage: "cellularbars", title: samples.internetUsage, label: samples.unlimitedDataLabel, value: samples.unlimitedDataValue, progress: 1, style: .greenGradient, accessibilitySummary: samples.unlimited)

                    UsageCard(systemImage: "phone.fill", title: samples.phoneUsage, label: samples.callingLabel, value: samples.callingValue, progress: 0.4, style: .blue, accessibilitySummary: samples.callingSummary)

                    UsageCard(systemImage: "phone.fill", title: samples.phoneUsage, label: samples.unlimitedCallingLabel, value: samples.unlimitedCallingValue, progress: 1, style: .blueGradient, accessibilitySummary: samples.unlimited)

                    InfoTile(title: samples.newBundles, value: samples.daysValue, systemImage: "calendar")
                    
                    ErrorBanner(message: samples.refreshFailed)
                    
                    SkeletonCard(accessibilityLabel: samples.loading)
                    
                    MessageCard(
                        systemImage: "wifi.exclamationmark",
                        title: samples.errorTitle,
                        message: samples.errorMessage,
                        actionTitle: samples.retry,
                        action: {}
                    )
                }
                .padding(theme.spacing.l)
            }
        }
        .background(theme.colors.background)
        .preferredColorScheme(.light)
    }
}

/// Sample text for the gallery, in one language.
struct GallerySamples {
    var greeting: String
    var energy: String
    var mobile: String
    var internetAndTV: String
    var costs: String
    var overview: String
    var phoneNumber: String
    var chooseSubscription: String
    var internetUsage: String
    var phoneUsage: String
    var dataLabel: String
    var unlimitedDataLabel: String
    var callingLabel: String
    var unlimitedCallingLabel: String
    var dataValueLow: String
    var dataValueHigh: String
    var unlimitedDataValue: String
    var callingValue: String
    var unlimitedCallingValue: String
    var dataSummaryLow: String
    var dataSummaryHigh: String
    var callingSummary: String
    var unlimited: String
    var almostUsedUp: String
    var newBundles: String
    var daysValue: String
    var refreshFailed: String
    var loading: String
    var errorTitle: String
    var errorMessage: String
    var retry: String

    static let dutch = GallerySamples(
        greeting: "Goedemiddag",
        energy: "Energie",
        mobile: "Mobiel",
        internetAndTV: "Internet & TV",
        costs: "Kostenoverzicht",
        overview: "Overzicht",
        phoneNumber: "06 - 12 34 56 78",
        chooseSubscription: "Kies abonnement",
        internetUsage: "Internet verbruik",
        phoneUsage: "Telefoon verbruik",
        dataLabel: "Data NL & EU",
        unlimitedDataLabel: "Onbeperkt data NL & EU",
        callingLabel: "Bellen & sms",
        unlimitedCallingLabel: "Onbeperkt bellen & sms",
        dataValueLow: "1.500 / 7.000 MB",
        dataValueHigh: "6.500 / 7.000 MB",
        unlimitedDataValue: "1.500 / ∞ MB",
        callingValue: "120 / 300 MIN",
        unlimitedCallingValue: "120 / ∞ MIN",
        dataSummaryLow: "Data NL & EU, 1.500 van 7.000 MB gebruikt, 21 procent",
        dataSummaryHigh: "Data NL & EU, 6.500 van 7.000 MB gebruikt, 93 procent",
        callingSummary: "Bellen & sms, 120 van 300 MIN gebruikt, 40 procent",
        unlimited: "Onbeperkt",
        almostUsedUp: "Bijna op",
        newBundles: "Nieuwe bundels",
        daysValue: "23 dagen",
        refreshFailed: "Verversen mislukt. De getoonde gegevens zijn mogelijk verouderd.",
        loading: "Laden",
        errorTitle: "Gegevens niet beschikbaar",
        errorMessage: "Je bent niet verbonden met internet.",
        retry: "Opnieuw proberen"
    )

    static let english = GallerySamples(
        greeting: "Good afternoon",
        energy: "Energy",
        mobile: "Mobile",
        internetAndTV: "Internet & TV",
        costs: "Cost overview",
        overview: "Overview",
        phoneNumber: "06 - 12 34 56 78",
        chooseSubscription: "Choose subscription",
        internetUsage: "Internet usage",
        phoneUsage: "Phone usage",
        dataLabel: "Data NL & EU",
        unlimitedDataLabel: "Unlimited data NL & EU",
        callingLabel: "Calls & texts",
        unlimitedCallingLabel: "Unlimited calls & texts",
        dataValueLow: "1,500 / 7,000 MB",
        dataValueHigh: "6,500 / 7,000 MB",
        unlimitedDataValue: "1,500 / ∞ MB",
        callingValue: "120 / 300 MIN",
        unlimitedCallingValue: "120 / ∞ MIN",
        dataSummaryLow: "Data NL & EU, 1,500 of 7,000 MB used, 21 percent",
        dataSummaryHigh: "Data NL & EU, 6,500 of 7,000 MB used, 93 percent",
        callingSummary: "Calls & texts, 120 of 300 MIN used, 40 percent",
        unlimited: "Unlimited",
        almostUsedUp: "Almost used up",
        newBundles: "New bundles",
        daysValue: "23 days",
        refreshFailed: "Refresh failed. The data shown may be out of date.",
        loading: "Loading",
        errorTitle: "Data unavailable",
        errorMessage: "You're not connected to the internet.",
        retry: "Try again"
    )
}

#Preview("Dutch") { ComponentGallery(samples: .dutch) }
#Preview("English") { ComponentGallery(samples: .english) }
#Preview("Dutch XXXL") { ComponentGallery(samples: .dutch).dynamicTypeSize(.xxxLarge) }
#Preview("Dutch AX5") { ComponentGallery(samples: .dutch).dynamicTypeSize(.accessibility5) }
#Preview("English AX5") { ComponentGallery(samples: .english).dynamicTypeSize(.accessibility5) }
