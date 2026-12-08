import SwiftUI

struct Entry: Identifiable {
    let id = UUID()
    let title: String
    let url: String
}

struct ContentView: View {
    @State private var targetURL: URL? = URL(string: "https://github.com")
    @State private var input: String = ""
    @State private var translateOn = false

    private let entries: [Entry] = [
        Entry(title: "GitHub 首页", url: "https://github.com"),
        Entry(title: "搜索仓库", url: "https://github.com/search"),
        Entry(title: "代理直连页", url: "https://gh-proxy.com")
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                HStack {
                    TextField("粘贴 GitHub 文件 / raw 链接", text: $input)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled(true)
                        .textInputAutocapitalization(.never)
                    Button("加速打开") {
                        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
                        if let u = URL(string: trimmed) {
                            targetURL = u
                        }
                    }
                }
                .padding(.horizontal)

                HStack {
                    ForEach(entries) { item in
                        Button(item.title) {
                            targetURL = URL(string: item.url)
                        }
                        .buttonStyle(.bordered)
                    }
                    Spacer()
                    Button(translateOn ? "取消翻译" : "翻译中文") {
                        translateOn.toggle()
                    }
                }
                .padding(.horizontal)

                WebView(url: $targetURL, isTranslated: $translateOn)
            }
            .navigationTitle("GitHub 加速")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
