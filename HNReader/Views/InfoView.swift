import SwiftUI
import UIKit

/// Interstitial view 4: icon, name, version, build, and copyright, all read from the bundle.
struct InfoView: View {
    private let info = AppInfo(bundle: .main)

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            AppIconImage()
                .frame(width: 110, height: 110)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .shadow(radius: 4)
            Text(info.name)
                .font(.title.bold())
            VStack(spacing: 4) {
                Text("Version \(info.version)")
                Text("Build \(info.build)")
            }
            .foregroundStyle(.secondary)
            Text(info.copyright)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
            Text("Stories from the official Hacker News API. Not affiliated with Y Combinator.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .navigationTitle("About")
    }
}

struct AppInfo {
    let name: String
    let version: String
    let build: String
    let copyright: String

    init(bundle: Bundle) {
        name = bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
            ?? bundle.object(forInfoDictionaryKey: "CFBundleName") as? String
            ?? "HN Reader"
        version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
        build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "—"
        copyright = bundle.object(forInfoDictionaryKey: "NSHumanReadableCopyright") as? String ?? ""
    }
}

/// Loads the real app icon from the bundle; falls back to a symbol (e.g. in previews).
struct AppIconImage: View {
    var body: some View {
        if let image = Self.loadIcon() {
            Image(uiImage: image).resizable().scaledToFit()
        } else {
            Image(systemName: "app.fill").resizable().scaledToFit().foregroundStyle(.tint)
        }
    }

    static func loadIcon() -> UIImage? {
        guard let icons = Bundle.main.object(forInfoDictionaryKey: "CFBundleIcons") as? [String: Any],
              let primary = icons["CFBundlePrimaryIcon"] as? [String: Any],
              let files = primary["CFBundleIconFiles"] as? [String],
              let name = files.last
        else { return nil }
        return UIImage(named: name)
    }
}

#Preview {
    NavigationStack { InfoView() }
}
