import SwiftUI
import WebKit
import Foundation

struct WebView: UIViewRepresentable {
    let url: URL
    @Binding var isTranslated: Bool
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.preferences.javaScriptEnabled = true
        let wv = WKWebView(frame: .zero, configuration: config)
        wv.navigationDelegate = context.coordinator
        wv.load(URLRequest(url: url))
        return wv
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        if isTranslated {
            let translateJS = """
            (function(){
                let s = document.createElement('script');
                s.src = 'https://translate.google.com/translate_a/element.js?cb=googleTranslateElementInit';
                window.googleTranslateElementInit = function(){
                    new google.translate.TranslateElement({pageLanguage:'auto', includedLanguages:'zh-CN'}, 'google_translate_element');
                };
                document.body.appendChild(s);
            })();
            """
            uiView.evaluateJavaScript(translateJS)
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
                downloadIPA(url: u)
                return
            }
            decisionHandler(.allow)
        }
        
        func downloadIPA(url: URL) {
            let task = URLSession.shared.downloadTask(with: url) { tempLoc, resp, err in
                guard let tmp = tempLoc, err == nil else { return }
                let doc = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                let saveDir = doc.appendingPathComponent("ipas", isDirectory: true)
                try? FileManager.default.createDirectory(at: saveDir, withIntermediateDirectories: true)
                let dest = saveDir.appendingPathComponent(url.lastPathComponent)
                try? FileManager.default.moveItem(at: tmp, to: dest)
                print("保存成功：\(dest)")
            }
            task.resume()
        }
    }
}

struct ContentView: View {
    @State private var targetURL = URL(string: "https://github.com")!
    @State private var translateOn = false
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("翻译中文") {
                    translateOn.toggle()
                }
                Spacer()
                NavigationLink("我的IPA") {
                    IPAListView()
                }
            }
            .padding()
            .background(Color(.systemGray6))
            WebView(url: targetURL, isTranslated: $translateOn)
        }
    }
}

struct IPAListView: View {
    func getIPAFiles() -> [URL] {
        let doc = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let ipaFolder = doc.appendingPathComponent("ipas")
        return (try? FileManager.default.contentsOfDirectory(at: ipaFolder, includingPropertiesForKeys: nil)) ?? []
    }
    var body: some View {
        List(getIPAFiles(), id: \.self) { file in
            ShareLink(item: file) {
                Text(file.lastPathComponent)
            }
        }
        .navigationTitle("已下载IPA")
    }
}
