import SwiftUI
import Combine

struct ContentView: View {
    var body: some View {
        VStack {
            RefreshableScrollView {
                VStack(spacing: 12) {
                    ForEach(1..<10) { _ in
                        VStack(alignment: .leading, spacing: 12) {
                            Circle()
                                .fill(.secondary)
                                .frame(width: 44, height: 44)
                            Capsule()
                                .fill(.secondary)
                                .frame(maxWidth: 144, maxHeight: 14)
                            Capsule()
                                .fill(.secondary)
                                .frame(maxWidth: .infinity, maxHeight: 14)
                            Capsule()
                                .fill(.secondary)
                                .frame(maxWidth: .infinity, maxHeight: 14)
                        }
                        .padding()
                        .background(.gray)
                        .cornerRadius(16)
                    }
                }
                .padding(.horizontal)
            } onRefresh: {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
        }
    }
}

#Preview {
    ContentView()
}
