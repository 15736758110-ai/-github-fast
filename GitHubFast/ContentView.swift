import SwiftUI

struct ContentView: View {
    @State private var targetURL: URL? = URL(string: "https://github.com")
    @State private var input: String = ""

    private let entries: [(title: String, url: String)] = [
        ("GitHub 首页", "https://github.com"),
        ("搜索仓库", "https://github.com/search"),
        ("代理直连页", "https://gh-proxy.com")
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
                    ForEach(entries, id: \.title) { item in
                        Button(item.title) {
                            targetURL = URL(string: item.url)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding(.horizontal)

                WebView(url: $targetURL)
            }
            .navigationTitle("GitHub 加速")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
