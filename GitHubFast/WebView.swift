import SwiftUI
import WebKit

struct WebView: UIViewRepresentable {
    @Binding var url: URL?
    @Binding var isTranslated: Bool

    static let proxies = [
        "https://gh-proxy.com/",
        "https://ghfast.top/",
        "https://gh.llkk.cc/",
        "https://mirror.ghproxy.com/"
    ]

    static func isAcceleratable(_ url: URL) -> Bool {
        let s = url.absoluteString
        return s.contains("/releases/download/")
            || s.hasPrefix("https://raw.githubusercontent.com/")
            || s.contains("/archive/")
            || s.contains("codeload.github.com")
    }

    static func acceleratedURL(_ url: URL) -> URL {
        guard isAcceleratable(url), let proxy = proxies.first else { return url }
        return URL(string: proxy + url.absoluteString) ?? url
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.preferences.javaScriptEnabled = true
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        webView.navigationDelegate = context.coordinator
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard let url = url else { return }
        webView.load(URLRequest(url: WebView.acceleratedURL(url)))
        if isTranslated {
            let js = """
            (function(){
                if(document.getElementById('gt-widget')) return;
                var d=document.createElement('div'); d.id='gt-widget'; document.body.appendChild(d);
                var s=document.createElement('script');
                s.src='https://translate.google.com/translate_a/element.js?cb=googleTranslateElementInit';
                window.googleTranslateElementInit=function(){
                    new google.translate.TranslateElement({pageLanguage:'auto', includedLanguages:'zh-CN'}, 'gt-widget');
                };
                document.body.appendChild(s);
            })();
            """
            webView.evaluateJavaScript(js, completionHandler: nil)
        }
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebView
        init(_ p: WebView) { parent = p }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let u = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }
            if u.pathExtension.lowercased() == "ipa" {
                decisionHandler(.cancel)
                downloadIPA(u)
                return
            }
            decisionHandler(.allow)
        }

        func downloadIPA(_ url: URL) {
            let task = URLSession.shared.downloadTask(with: url) { tempLoc, _, err in
                guard let tmp = tempLoc, err == nil else { return }
                let doc = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                let saveDir = doc.appendingPathComponent("ipas", isDirectory: true)
                try? FileManager.default.createDirectory(at: saveDir, withIntermediateDirectories: true)
                let dest = saveDir.appendingPathComponent(url.lastPathComponent)
                try? FileManager.default.moveItem(at: tmp, to: dest)
                print("IPA saved: \(dest)")
            }
            task.resume()
        }
    }
}
