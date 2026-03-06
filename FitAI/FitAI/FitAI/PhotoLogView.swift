import SwiftUI
import PhotosUI

/// Lets the user pick a photo and sends it to FoodAIService for analysis.
struct PhotoLogView: View {
    @Environment(\.dismiss) private var dismiss

    /// Called when the user wants to use the AI estimates to pre-fill the Add meal form.
    let onUseResult: ((FoodAIResult) -> Void)?

    @State private var pickerItem: PhotosPickerItem?
    @State private var image: UIImage?
    @State private var result: FoodAIResult?
    @State private var isAnalyzing = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Text(image == nil ? "Choose meal photo" : "Choose different photo")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)

                if let uiImage = image {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 250)
                        .cornerRadius(12)
                        .padding(.horizontal)
                } else {
                    Text("Pick a clear photo of your plate so the AI can estimate calories and macros.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                if let r = result {
                    VStack(spacing: 8) {
                        Text("Estimated nutrition")
                            .font(.headline)
                        Text("Calories: \(r.calories ?? 0)")
                        Text("Protein: \(r.protein_g ?? 0) g")
                        Text("Fat: \(r.fat_g ?? 0) g")
                        Text("Carbs: \(r.carbs_g ?? 0) g")
                    }
                    .padding()
                }

                if let message = errorMessage {
                    Text(message)
                        .foregroundStyle(.red)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Spacer()

                Button {
                    Task { await analyze() }
                } label: {
                    if isAnalyzing {
                        ProgressView()
                            .tint(.white)
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Analyze with AI")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(image == nil || isAnalyzing)
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationTitle("Log from photo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .disabled(isAnalyzing)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if let r = result {
                        Button("Use these values") {
                            onUseResult?(r)
                        }
                        .disabled(isAnalyzing)
                    }
                }
            }
            .onChange(of: pickerItem) { _, newItem in
                Task { await loadImage(from: newItem) }
            }
        }
    }

    private func loadImage(from item: PhotosPickerItem?) async {
        guard let item else { return }
        errorMessage = nil
        result = nil
        do {
            if let data = try await item.loadTransferable(type: Data.self),
               let uiImage = UIImage(data: data) {
                image = uiImage
            } else {
                errorMessage = "Could not load image."
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func analyze() async {
        guard let image else { return }
        isAnalyzing = true
        errorMessage = nil
        defer { isAnalyzing = false }
        do {
            result = try await FoodAIService.analyze(image: image)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    PhotoLogView(onUseResult: { _ in })
}

