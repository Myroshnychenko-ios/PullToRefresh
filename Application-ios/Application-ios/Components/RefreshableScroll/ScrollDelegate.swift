import SwiftUI
import Combine

class ScrollDelegate: NSObject, ObservableObject {

    @Published var isEligible: Bool = false
    @Published var isRefreshing: Bool = false
    @Published var scrollOffset: CGFloat = 0
    @Published var contentOffset: CGFloat = 0
    @Published var progress: CGFloat = 0

    func addGestureRecognizer() {
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(onGestureChange(gesture:)))
        panGesture.delegate = self
        rootController().view.addGestureRecognizer(panGesture)
    }

    func removeAll() {
        rootController().view.gestureRecognizers?.removeAll()
    }

    private func rootController() -> UIViewController {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return .init()
        }
        guard let root = scene.windows.first?.rootViewController else {
            return .init()
        }
        return root
    }

    @objc private func onGestureChange(gesture: UIPanGestureRecognizer) {
        if gesture.state != .cancelled && gesture.state != .ended {
            if !isRefreshing {
                isEligible = scrollOffset > 144
            }
        }
    }

}

extension ScrollDelegate: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
}
