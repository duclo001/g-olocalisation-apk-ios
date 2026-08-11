import SwiftUI
import SwiftData
import CoreLocation

struct AjoutLieuView: View {
    var coordonneesInitiales: CLLocationCoordinate2D?
    var onLieuAjoute: ((Lieu) -> Void)? = nil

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
    @State private var adresseTrouvee: String?
    @State private var recherche: Bool = false
    @State private var initialise: Bool = false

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

                if let adresseTrouvee {
                    Section {
                        Label(adresseTrouvee, systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.footnote)
                    }
                }

                if let messageErreur {
                    Section {
                        Label(messageErreur, systemImage: "exclamationmark.triangle.fill")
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
            .task {
                if !initialise, let coord = coordonneesInitiales {
                    initialise = true
                    latitude = String(format: "%.6f", coord.latitude)
                    longitude = String(format: "%.6f", coord.longitude)
                    await geocodageInverse(coord)
                }
            }
        }
    }

    private func geocodageInverse(_ coord: CLLocationCoordinate2D) async {
        let location = CLLocation(latitude: coord.latitude, longitude: coord.longitude)
        if let placemark = try? await geocodeur.reverseGeocodeLocation(location).first {
            adresseTrouvee = formaterAdresse(placemark)
            if nom.isEmpty {
                nom = placemark.name ?? "Nouveau lieu"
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
        adresseTrouvee = nil
        do {
            let region = zoneRecherche()
            let placemarks = try await geocodeur.geocodeAddressString(texte, in: region)

            if let placemark = placemarks.first, let location = placemark.location {
                latitude = String(format: "%.6f", location.coordinate.latitude)
                longitude = String(format: "%.6f", location.coordinate.longitude)
                adresseTrouvee = formaterAdresse(placemark)
                if nom.trimmingCharacters(in: .whitespaces).isEmpty {
                    nom = placemark.name ?? texte
                }
            } else {
                messageErreur = "Aucun résultat trouvé pour cette adresse."
            }
        } catch {
            messageErreur = "Erreur lors de la recherche : \(error.localizedDescription)"
        }
        recherche = false
    }

    private func zoneRecherche() -> CLCircularRegion? {
        let centre = locationManager.positionActuelle
            ?? CLLocationCoordinate2D(latitude: 45.4215, longitude: -75.6972)
        return CLCircularRegion(center: centre, radius: 50_000, identifier: "zoneRecherche")
    }

    private func formaterAdresse(_ placemark: CLPlacemark) -> String {
        var parties: [String] = []
        if let nom = placemark.name { parties.append(nom) }
        if let ville = placemark.locality { parties.append(ville) }
        if let region = placemark.administrativeArea { parties.append(region) }
        if let pays = placemark.country { parties.append(pays) }
        return parties.joined(separator: ", ")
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
        onLieuAjoute?(nouveauLieu)
        dismiss()
    }
}

#Preview {
    AjoutLieuView()
        .environment(LocationManager())
        .modelContainer(for: Lieu.self, inMemory: true)
}
