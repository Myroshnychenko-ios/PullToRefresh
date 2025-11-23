import SwiftUI

struct RefreshableScrollView<Content: View>: View {

    var showsIndicators: Bool
    var content: Content
    var onRefresh: (() async -> Void)?

    @StateObject var scrollDelegate: ScrollDelegate = .init()

    init(showsIndicators: Bool = false, @ViewBuilder content: @escaping () -> Content, onRefresh: (() async -> Void)? = nil) {
        self.showsIndicators = showsIndicators
        self.content = content()
        self.onRefresh = onRefresh
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: showsIndicators) {
            VStack(spacing: .zero) {
                if onRefresh != nil {
                    Rectangle()
                        .fill(.clear)
                        .frame(height: 144 * scrollDelegate.progress)
                }
                content
            }
            .offset(coordinateSpace: "RefreshableScrollView") { offset in
                scrollDelegate.contentOffset = offset
                if !scrollDelegate.isEligible {
                    var progress = offset / 144
                    progress = (progress < 0 ? 0 : progress)
                    progress = (progress > 1 ? 1 : progress)
                    scrollDelegate.scrollOffset = offset
                    scrollDelegate.progress = progress
                }
                if scrollDelegate.isEligible && !scrollDelegate.isRefreshing {
                    scrollDelegate.isRefreshing = true
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                }
            }
        }
        .overlay(alignment: .top) {
            if onRefresh != nil {
                RefreshView()
            }
        }
        .coordinateSpace(name: "RefreshableScrollView")
        .onChange(of: scrollDelegate.isRefreshing) { oldValue, newValue in
            if newValue, let onRefresh {
                Task {
                    await onRefresh()
                    withAnimation(.easeInOut(duration: 0.25)) {
                        scrollDelegate.isEligible = false
                        scrollDelegate.isRefreshing = false
                        scrollDelegate.scrollOffset = 0
                        scrollDelegate.contentOffset = 0
                        scrollDelegate.progress = 0
                    }
                }
            }
        }
        .onAppear(perform: scrollDelegate.addGestureRecognizer)
        .onDisappear(perform: scrollDelegate.removeAll)
    }

}

extension RefreshableScrollView {
    @ViewBuilder
    private func RefreshView() -> some View {
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                Canvas { context, size in
                    context.addFilter(.alphaThreshold(min: 0.5, color: .black))
                    context.addFilter(.blur(radius: 10))
                    context.drawLayer { graphicsContext in
                        for index in [1, 2] {
                            if let symbol = context.resolveSymbol(id: index) {
                                let x = size.width / 2
                                let y = (proxy.safeAreaInsets.top - 14) - (34 / 2)
                                graphicsContext.draw(symbol, at: CGPoint(x: x, y: y))
                            }
                        }
                    }
                } symbols: {
                    canvasSymbol()
                        .tag(1)
                    canvasSymbol(isCircle: true)
                        .tag(2)
                }
                .frame(width: 98, height: proxy.safeAreaInsets.top - 14 + (114 * scrollDelegate.progress))
                .allowsHitTesting(false)

                let y = proxy.safeAreaInsets.top - 48
                refreshIndicator()
                    .offset(y: y)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .opacity(scrollDelegate.progress > 0 ? 1 : 0)
            .ignoresSafeArea()
        }
    }

    @ViewBuilder
    private func canvasSymbol(isCircle: Bool = false) -> some View {
        if isCircle {
            let scaling = (scrollDelegate.progress / 1) * 0.23
            ZStack {
                Circle()
                    .fill(.red)
                    .frame(width: 44, height: 44)
                    .scaleEffect(0.77 + scaling, anchor: .center)
                    .offset(y: 98 * scrollDelegate.progress)
            }
        } else {
            Capsule()
                .fill(.black)
                .frame(width: 98, height: 34)
        }
    }

    @ViewBuilder
    private func refreshIndicator() -> some View {
        ZStack {
            ProgressView()
                .tint(.white)
                .frame(width: 34, height: 34)
                .opacity(scrollDelegate.isEligible ? 1 : 0)
        }
        .offset(y: 98 * scrollDelegate.progress)
        .opacity(1 * scrollDelegate.progress)
    }
}

#Preview {
    ContentView()
}
