import SwiftUI
import UIKit
import UniformTypeIdentifiers

extension View {
    /// Shows the file picker of iOS, and gives a copy of each file to `onPick`.
    ///
    /// `fileImporter` of SwiftUI opens each file in its place. For that, iOS makes a permission for the bundle
    /// identifier of the app. A sign tool can give the app a signature with a different identifier. Then the
    /// permission does not fit the app, and "Open" does nothing: iOS does not call the app, and shows no error.
    /// A copy in the folder of the app needs no permission.
    ///
    /// `onPick` operates when the picker is closed, so that it can show an alert. A cancel does not call it.
    /// The list is empty when iOS gives no file. The copies go away when `onPick` ends.
    func filePicker(
        isPresented: Binding<Bool>, types: [UTType], multiple: Bool = false, onPick: @escaping @MainActor ([URL]) async -> Void
    ) -> some View {
        modifier(FilePickerSheet(isPresented: isPresented, types: types, multiple: multiple, onPick: onPick))
    }
}

private struct FilePickerSheet: ViewModifier {
    @Binding var isPresented: Bool
    let types: [UTType]
    let multiple: Bool
    let onPick: @MainActor ([URL]) async -> Void
    /// The picker can close before iOS makes the copies. So the delegate stays here, and not in the sheet.
    @State private var delegate = FilePickerDelegate()

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: $isPresented, onDismiss: finish) {
                FilePicker(types: types, multiple: multiple, delegate: delegate).ignoresSafeArea()
            }
            // The copies are here. When the picker is still open, the import waits until it is closed.
            .onChange(of: delegate.picked) { _, urls in
                guard urls != nil else { return }
                if isPresented { isPresented = false } else { finish() }
            }
    }

    private func finish() {
        guard let urls = delegate.picked else { return }
        delegate.picked = nil
        Task {
            await onPick(urls)
            for url in urls { try? FileManager.default.removeItem(at: url) }
        }
    }
}

@MainActor
@Observable
private final class FilePickerDelegate: NSObject, UIDocumentPickerDelegate {
    /// The copies that wait for the import. A cancel gives nothing.
    var picked: [URL]?

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) { picked = urls }
}

private struct FilePicker: UIViewControllerRepresentable {
    let types: [UTType]
    let multiple: Bool
    let delegate: FilePickerDelegate

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
        picker.allowsMultipleSelection = multiple
        picker.delegate = delegate
        return picker
    }

    func updateUIViewController(_ picker: UIDocumentPickerViewController, context: Context) {}
}
