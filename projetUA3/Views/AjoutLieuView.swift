import SwiftUI
import SwiftData
import CoreLocation

struct AjoutLieuView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(LocationManager.self) private var locationManager

    @State private var nom: String = ""
    @State private var description: String = ""
    @State private var categorie: CategorieLieu = .ville
    @State private var latitude: String = ""
    @State private var longitude: String = ""
    @State private var adresse: String = ""
    @State private var note: Int = 0
    @State private var estVisite: Bool = false

    @State private var messageErreur: String?
    @State private var recherche: Bool = false

    private let geocodeur = CLGeocoder()

    var body: some View {
        NavigationStack {
            Form {
                Section("Informations") {
                    TextField("Nom du lieu", text: $nom)
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(2...4)

                    Picker("Catégorie", selection: $categorie) {
                        ForEach(CategorieLieu.allCases) { cat in
                            Label(cat.rawValue, systemImage: cat.icone).tag(cat)
                        }
                    }
                }

                Section("Localisation") {
                    HStack {
                        TextField("Adresse (ex : Ottawa)", text: $adresse)
                        Button {
                            Task { await rechercherAdresse(adresse) }
                        } label: {
                            if recherche {
                                ProgressView()
                            } else {
                                Image(systemName: "magnifyingglass")
                            }
                        }
                        .disabled(adresse.isEmpty || recherche)
                    }

                    HStack {
                        TextField("Latitude", text: $latitude)
                            .keyboardType(.decimalPad)
                        TextField("Longitude", text: $longitude)
                            .keyboardType(.decimalPad)
                    }

                    Button {
                        utiliserPositionActuelle()
                    } label: {
                        Label("Utiliser ma position actuelle", systemImage: "location.fill")
                    }
                    .disabled(locationManager.positionActuelle == nil)
                }

                Section("Évaluation") {
                    Toggle("Déjà visité", isOn: $estVisite)

                    HStack {
                        Text("Note")
                        Spacer()
                        HStack(spacing: 6) {
                            ForEach(1...5, id: \.self) { i in
                                Image(systemName: i <= note ? "star.fill" : "star")
                                    .foregroundStyle(.yellow)
                                    .onTapGesture {
                                        withAnimation(.spring()) {
                                            note = (note == i) ? 0 : i
                                        }
                                    }
                            }
                        }
                    }
                }

                if let messageErreur {
                    Section {
                        Text(messageErreur)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }
                }
            }
            .navigationTitle("Nouveau lieu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Enregistrer") { enregistrer() }
                        .fontWeight(.semibold)
                        .disabled(!estValide)
                }
            }
        }
    }

    private var estValide: Bool {
        !nom.trimmingCharacters(in: .whitespaces).isEmpty
            && Double(latitude) != nil
            && Double(longitude) != nil
    }

    private func utiliserPositionActuelle() {
        guard let position = locationManager.positionActuelle else { return }
        latitude = String(format: "%.6f", position.latitude)
        longitude = String(format: "%.6f", position.longitude)
    }

    private func rechercherAdresse(_ texte: String) async {
        recherche = true
        messageErreur = nil
        do {
            let placemarks = try await geocodeur.geocodeAddressString(texte)
            if let location = placemarks.first?.location {
                latitude = String(format: "%.6f", location.coordinate.latitude)
                longitude = String(format: "%.6f", location.coordinate.longitude)
            } else {
                messageErreur = "Aucun résultat trouvé pour cette adresse."
            }
        } catch {
            messageErreur = "Erreur lors de la recherche : \(error.localizedDescription)"
        }
        recherche = false
    }

    private func enregistrer() {
        guard let lat = Double(latitude), let lon = Double(longitude) else {
            messageErreur = "Coordonnées invalides."
            return
        }

        let nouveauLieu = Lieu(
            nom: nom.trimmingCharacters(in: .whitespaces),
            descriptionLieu: description.trimmingCharacters(in: .whitespaces),
            latitude: lat,
            longitude: lon,
            categorie: categorie,
            estVisite: estVisite,
            note: note
        )

        context.insert(nouveauLieu)
        dismiss()
    }
}

#Preview {
    AjoutLieuView()
        .environment(LocationManager())
        .modelContainer(for: Lieu.self, inMemory: true)
}
