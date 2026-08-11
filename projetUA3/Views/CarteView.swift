import SwiftUI
import SwiftData
import MapKit

struct CarteView: View {
    @Environment(\.modelContext) private var context
    @Environment(LocationManager.self) private var locationManager
    @Query(sort: \Lieu.dateAjout, order: .reverse) private var lieux: [Lieu]

    @State private var positionCamera: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var styleCarte: StyleCarte = .standard
    @State private var lieuSelectionne: Lieu?
    @State private var afficherAjout: Bool = false
    @State private var itineraire: MKRoute?
    @State private var regionVisible: MKCoordinateRegion?
    @State private var coordonneesAjout: CLLocationCoordinate2D?

    enum StyleCarte: String, CaseIterable, Identifiable {
        case standard = "Standard"
        case satellite = "Satellite"
        case hybride = "Hybride"

        var id: String { rawValue }

        var mapStyle: MapStyle {
            switch self {
            case .standard: return .standard
            case .satellite: return .imagery
            case .hybride: return .hybrid
            }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                MapReader { proxy in
                    Map(position: $positionCamera) {
                        UserAnnotation()

                        ForEach(lieux) { lieu in
                            Annotation(lieu.nom, coordinate: lieu.coordonnees) {
                                EpingleLieu(lieu: lieu, estSelectionne: lieuSelectionne?.id == lieu.id)
                                    .contentShape(Circle())
                                    .onTapGesture {
                                        withAnimation(.spring()) {
                                            lieuSelectionne = lieu
                                        }
                                    }
                            }
                        }

                        if let itineraire {
                            MapPolyline(itineraire)
                                .stroke(.blue, lineWidth: 6)
                        }
                    }
                    .mapStyle(styleCarte.mapStyle)
                    .mapControls {
                        MapCompass()
                        MapPitchToggle()
                        MapScaleView()
                    }
                    .onMapCameraChange { context in
                        regionVisible = context.region
                    }
                    .onLongPressGesture(minimumDuration: 0.5) {
                        if let centre = regionVisible?.center {
                            coordonneesAjout = centre
                            afficherAjout = true
                        }
                    }
                }
                .ignoresSafeArea(edges: .bottom)

                VStack(spacing: 8) {
                    selecteurStyle
                    if lieux.isEmpty {
                        astuceAjout
                    } else if locationManager.positionActuelle == nil {
                        avertissementPosition
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)

                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        boutonCentrerUtilisateur
                            .padding(.trailing)
                            .padding(.bottom, lieuSelectionne == nil ? 20 : 0)
                    }
                    if let lieuSelectionne {
                        CarteInfoLieu(
                            lieu: lieuSelectionne,
                            itineraireDisponible: true,
                            onFermer: {
                                withAnimation(.spring()) {
                                    self.lieuSelectionne = nil
                                    self.itineraire = nil
                                }
                            },
                            onItineraire: {
                                Task { await calculerItineraire(vers: lieuSelectionne) }
                            }
                        )
                        .padding()
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
            .navigationTitle("Carnet de voyage")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        coordonneesAjout = regionVisible?.center
                        afficherAjout = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $afficherAjout, onDismiss: { coordonneesAjout = nil }) {
                AjoutLieuView(coordonneesInitiales: coordonneesAjout) { nouveauLieu in
                    withAnimation(.spring()) {
                        positionCamera = .region(
                            MKCoordinateRegion(
                                center: nouveauLieu.coordonnees,
                                latitudinalMeters: 1500,
                                longitudinalMeters: 1500
                            )
                        )
                        lieuSelectionne = nouveauLieu
                    }
                }
            }
        }
    }

    private var boutonCentrerUtilisateur: some View {
        Button {
            withAnimation(.spring()) {
                positionCamera = .userLocation(fallback: .automatic)
            }
        } label: {
            Image(systemName: "location.fill")
                .font(.title3)
                .foregroundStyle(.white)
                .padding(14)
                .background(Color.blue.gradient, in: Circle())
                .shadow(radius: 4)
        }
    }

    private var avertissementPosition: some View {
        HStack(spacing: 8) {
            Image(systemName: "location.slash.fill")
            Text("Position non disponible — active la localisation dans Réglages")
                .font(.caption)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.orange.gradient, in: RoundedRectangle(cornerRadius: 10))
    }

    private var astuceAjout: some View {
        HStack(spacing: 8) {
            Image(systemName: "hand.tap.fill")
            Text("Appuie longuement sur la carte pour ajouter un lieu")
                .font(.caption)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.blue.gradient, in: RoundedRectangle(cornerRadius: 10))
    }

    private var selecteurStyle: some View {
        Picker("Style", selection: $styleCarte) {
            ForEach(StyleCarte.allCases) { style in
                Text(style.rawValue).tag(style)
            }
        }
        .pickerStyle(.segmented)
        .padding(6)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
    }

    private func calculerItineraire(vers lieu: Lieu) async {
        let source = locationManager.positionActuelle ?? regionVisible?.center

        guard let source else { return }

        let requete = MKDirections.Request()
        requete.source = MKMapItem(placemark: MKPlacemark(coordinate: source))
        requete.destination = MKMapItem(placemark: MKPlacemark(coordinate: lieu.coordonnees))
        requete.transportType = .automobile

        let directions = MKDirections(request: requete)
        if let reponse = try? await directions.calculate() {
            withAnimation {
                itineraire = reponse.routes.first
            }
        }
    }
}

private struct EpingleLieu: View {
    let lieu: Lieu
    let estSelectionne: Bool

    var body: some View {
        Image(systemName: lieu.categorie.icone)
            .font(.system(size: 14, weight: .bold))
            .foregroundStyle(.white)
            .padding(8)
            .background(lieu.categorie.couleur.gradient, in: Circle())
            .overlay(
                Circle().stroke(.white, lineWidth: 2)
            )
            .scaleEffect(estSelectionne ? 1.4 : 1.0)
            .shadow(radius: 3)
    }
}

private struct CarteInfoLieu: View {
    let lieu: Lieu
    let itineraireDisponible: Bool
    let onFermer: () -> Void
    let onItineraire: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: lieu.categorie.icone)
                    .foregroundStyle(.blue)
                Text(lieu.nom)
                    .font(.headline)
                Spacer()
                Button(action: onFermer) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.gray)
                }
            }

            if !lieu.descriptionLieu.isEmpty {
                Text(lieu.descriptionLieu)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            if lieu.note > 0 {
                HStack(spacing: 2) {
                    ForEach(0..<5) { i in
                        Image(systemName: i < lieu.note ? "star.fill" : "star")
                            .foregroundStyle(.yellow)
                    }
                }
                .font(.footnote)
            }

            HStack(spacing: 12) {
                NavigationLink {
                    DetailLieuView(lieu: lieu)
                } label: {
                    Label("Détails", systemImage: "info.circle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                Button(action: onItineraire) {
                    Label("Itinéraire", systemImage: "arrow.triangle.turn.up.right.diamond.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!itineraireDisponible)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .shadow(radius: 4)
    }
}

#Preview {
    CarteView()
        .environment(LocationManager())
        .modelContainer(for: Lieu.self, inMemory: true)
}
