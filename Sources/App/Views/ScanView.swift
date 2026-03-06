import SwiftUI
import UIKit

struct ScanView: View {
    @StateObject private var vm = ScanViewModel()
    @State private var showingCamera = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Button("Capture Label") {
                        showingCamera = true
                    }
                    .buttonStyle(.borderedProminent)

                    if vm.isWorking {
                        ProgressView()
                    }
                }

                Text(vm.statusMessage)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if let image = vm.capturedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                if let error = vm.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }

                labelEditor
                labelPreview

                Button("Print to P-touch") {
                    vm.refreshComposedLabel()
                    vm.printLabel()
                }
                .buttonStyle(.borderedProminent)
                .disabled(vm.composed.lines.isEmpty || vm.isWorking)

                Text("Raw OCR")
                    .font(.headline)
                Text(vm.ocrText.isEmpty ? "No scan yet." : vm.ocrText)
                    .font(.caption)
                    .textSelection(.enabled)
                    .padding(10)
                    .background(.gray.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .padding()
        }
        .sheet(isPresented: $showingCamera) {
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                ImagePickerView(sourceType: .camera) { image in
                    vm.processCapturedImage(image)
                }
            } else {
                ImagePickerView(sourceType: .photoLibrary) { image in
                    vm.processCapturedImage(image)
                }
            }
        }
    }

    private var labelEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Parsed Fields")
                .font(.headline)

            Group {
                row("Item", text: Binding(get: { vm.parsed.itemName ?? "" }, set: { vm.parsed.itemName = normalize($0) }))
                row("Diameter/Gauge", text: Binding(get: { vm.parsed.diameterOrGauge ?? "" }, set: { vm.parsed.diameterOrGauge = normalize($0) }))
                row("Thread", text: Binding(get: { vm.parsed.thread ?? "" }, set: { vm.parsed.thread = normalize($0) }))
                row("Length", text: Binding(get: { vm.parsed.length ?? "" }, set: { vm.parsed.length = normalize($0) }))
                row("Drive/Head", text: Binding(get: { vm.parsed.driveOrHead ?? "" }, set: { vm.parsed.driveOrHead = normalize($0) }))
                row("Finish", text: Binding(get: { vm.parsed.materialOrFinish ?? "" }, set: { vm.parsed.materialOrFinish = normalize($0) }))
                row("Qty", text: Binding(get: { vm.parsed.quantity.map(String.init) ?? "" }, set: { vm.parsed.quantity = Int($0) }))
                row("SKU", text: Binding(get: { vm.parsed.sku ?? "" }, set: { vm.parsed.sku = normalize($0) }))
            }
        }
    }

    private var labelPreview: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("1\" Label Preview")
                    .font(.headline)
                Spacer()
                Button("Refresh") {
                    vm.refreshComposedLabel()
                }
                .buttonStyle(.bordered)
            }

            VStack(alignment: .leading, spacing: 2) {
                ForEach(vm.composed.lines, id: \.self) { line in
                    Text(line)
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(.primary.opacity(0.3), lineWidth: 1)
            )
        }
    }

    private func row(_ title: String, text: Binding<String>) -> some View {
        HStack {
            Text(title)
                .frame(width: 110, alignment: .leading)
                .font(.caption)
                .foregroundStyle(.secondary)
            TextField(title, text: text)
                .textFieldStyle(.roundedBorder)
                .onChange(of: text.wrappedValue) { _, _ in
                    vm.refreshComposedLabel()
                }
        }
    }

    private func normalize(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}