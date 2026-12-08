import SwiftUI
import WebKit

/// WKWebView 套壳包装：负责加载页面，并把公开的 GitHub 文件下载链接套上公益加速代理。
struct WebView: UIViewRepresentable {
    @Binding var url: URL?

    /// 公益加速代理候选，按顺序回退；代理失效时可在这里增删。
    static let proxies = [
        "https://gh-proxy.com/",
        "https://ghfast.top/",
        "https://gh.llkk.cc/",
        "https://mirror.ghproxy.com/"
    ]

    /// 判断是否为可加速的公开文件链接（Release 资产 / raw / archive / codeload）。
    /// 仓库网页、需登录的私有仓库不套代理。
    static func isAcceleratable(_ url: URL) -> Bool {
        let s = url.absoluteString
        return s.contains("/releases/download/")
            || s.hasPrefix("https://raw.githubusercontent.com/")
            || s.contains("/archive/")
            || s.contains("codeload.github.com")
    }

    /// 给文件链接拼上第一个代理；不可加速则原样返回。
    static func acceleratedURL(_ url: URL) -> URL {
        guard isAcceleratable(url), let proxy = proxies.first else { return url }
        return URL(string: proxy + url.absoluteString) ?? url
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard let url = url else { return }
        webView.load(URLRequest(url: WebView.acceleratedURL(url)))
    }
}
