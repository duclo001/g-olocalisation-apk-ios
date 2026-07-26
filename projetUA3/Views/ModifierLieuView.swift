import SwiftUI
import SwiftData

struct ModifierLieuView: View {
    @Bindable var lieu: Lieu
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Informations") {
                    TextField("Nom du lieu", text: $lieu.nom)
                    TextField("Description", text: $lieu.descriptionLieu, axis: .vertical)
                        .lineLimit(2...4)

                    Picker("Catégorie", selection: $lieu.categorie) {
                        ForEach(CategorieLieu.allCases) { cat in
                            Label(cat.rawValue, systemImage: cat.icone).tag(cat)
                        }
                    }
                }

                Section("Coordonnées") {
                    HStack {
                        Text("Latitude")
                        Spacer()
                        TextField("Latitude", value: $lieu.latitude, format: .number.precision(.fractionLength(6)))
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.decimalPad)
                    }
                    HStack {
                        Text("Longitude")
                        Spacer()
                        TextField("Longitude", value: $lieu.longitude, format: .number.precision(.fractionLength(6)))
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.decimalPad)
                    }
                }

                Section("Évaluation") {
                    Toggle("Déjà visité", isOn: $lieu.estVisite)

                    HStack {
                        Text("Note")
                        Spacer()
                        HStack(spacing: 6) {
                            ForEach(1...5, id: \.self) { i in
                                Image(systemName: i <= lieu.note ? "star.fill" : "star")
                                    .foregroundStyle(.yellow)
                                    .onTapGesture {
                                        withAnimation(.spring()) {
                                            lieu.note = (lieu.note == i) ? 0 : i
                                        }
                                    }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Modifier")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Terminé") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }
}
