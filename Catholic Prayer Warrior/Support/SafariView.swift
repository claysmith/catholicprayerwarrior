import SwiftUI
#if os(iOS)
import SafariServices
#endif

/// Identifies an external URL to present in the in-app browser.
struct BrowserItem: Identifiable {
    let url: URL

    var id: String { url.absoluteString }
}

/// Cross-platform wrapper for the in-app browser.
struct BrowserView: View {
    let url: URL

    var body: some View {
        #if os(iOS)
        SafariView(url: url)
            .ignoresSafeArea()
        #else
        VStack(spacing: 16) {
            Text(url.absoluteString)
                .appFont(size: 14, relativeTo: .footnote)
                .multilineTextAlignment(.center)
            Link("Open in browser", destination: url)
        }
        .padding(24)
        #endif
    }
}

#if os(iOS)
struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let controller = SFSafariViewController(url: url)
        controller.dismissButtonStyle = .close
        return controller
    }

    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}
#endif
