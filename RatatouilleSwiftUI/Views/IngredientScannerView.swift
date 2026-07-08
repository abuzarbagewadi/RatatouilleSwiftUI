import PhotosUI
import SwiftUI
import UIKit

struct IngredientScannerView: View {
    @EnvironmentObject private var pantryStore: PantryStore
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var ingredientName = ""

    var body: some View {
        VStack(spacing: 20) {
            PhotosPicker(selection: $selectedItem, matching: .images) {
                VStack(spacing: 14) {
                    if let selectedImageData, let uiImage = UIImage(data: selectedImageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 260)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    } else {
                        Image(systemName: "camera.viewfinder")
                            .font(.system(size: 54))
                            .foregroundStyle(AppTheme.mint)
                            .frame(height: 180)
                    }

                    Text("Choose Ingredient Photo")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(AppTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }

            TextField("Ingredient name", text: $ingredientName)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(14)
                .background(AppTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            Button {
                pantryStore.add(ingredientName)
                ingredientName = ""
            } label: {
                Label("Add to Pantry", systemImage: "plus")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(ingredientName.isEmpty ? Color.gray : AppTheme.ink)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .disabled(ingredientName.isEmpty)

            Spacer()
        }
        .padding(20)
        .background(.white)
        .navigationTitle("Scanner")
        .task(id: selectedItem) {
            selectedImageData = try? await selectedItem?.loadTransferable(type: Data.self)
        }
    }
}
