import AppKit
import SwiftUI

struct WindowConfigurator: NSViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        configureWindow(for: view, coordinator: context.coordinator)
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        configureWindow(for: nsView, coordinator: context.coordinator)
    }

    private func configureWindow(for view: NSView, coordinator: Coordinator) {
        guard !coordinator.didConfigure else { return }
        DispatchQueue.main.async {
            guard !coordinator.didConfigure, let window = view.window else { return }
            coordinator.didConfigure = true
            window.minSize = NSSize(width: 660, height: 560)
            window.setContentSize(NSSize(width: 760, height: 660))
            window.center()
        }
    }

    final class Coordinator {
        var didConfigure = false
    }
}
