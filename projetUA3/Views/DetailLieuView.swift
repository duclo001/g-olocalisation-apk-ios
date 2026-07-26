import SwiftUI
import SwiftData
import MapKit

struct DetailLieuView: View {
    @Bindable var lieu: Lieu
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(LocationManager.self) private var locationManager

    @State private var afficherModification: Bool = false
    @State private var animationCoeur: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                enTete

                cartePreview
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                sectionNote

                sectionInfos

                sectionActions
            }
            .padding()
        }
        .navigationTitle(lieu.nom)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        afficherModification = true
                    } label: {
                        Label("Modifier", systemImage: "pencil")
                    }

                    Button {
                        lieu.estVisite.toggle()
                    } label: {
                        Label(
                            lieu.estVisite ? "Marquer non visité" : "Marquer visité",
                            systemImage: lieu.estVisite ? "xmark.circle" : "checkmark.circle"
                        )
                    }

                    Button(role: .destructive) {
                        context.delete(lieu)
                        dismiss()
                    } label: {
                        Label("Supprimer", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $afficherModification) {
            ModifierLieuView(lieu: lieu)
        }
    }

    private var enTete: some View {
        HStack(spacing: 16) {
            Image(systemName: lieu.categorie.icone)
                .font(.title)
                .foregroundStyle(.white)
                .frame(width: 60, height: 60)
                .background(couleurCategorie.gradient, in: Circle())
                .scaleEffect(animationCoeur ? 1.1 : 1.0)
                .onTapGesture(count: 2) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                        animationCoeur = true
                        lieu.estVisite.toggle()
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        withAnimation(.spring()) {
                            animationCoeur = false
                        }
                    }
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(lieu.categorie.rawValue)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if lieu.estVisite {
                    Label("Visité", systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                }

                Text("Ajouté le \(lieu.dateAjout.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }

    private var cartePreview: some View {
        Map(initialPosition: .region(
            MKCoordinateRegion(
                center: lieu.coordonnees,
                latitudinalMeters: 800,
                longitudinalMeters: 800
            )
        )) {
            Marker(lieu.nom, systemImage: lieu.categorie.icone, coordinate: lieu.coordonnees)
                .tint(couleurCategorie)
        }
        .mapStyle(.standard)
        .allowsHitTesting(false)
    }

    private var sectionNote: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Ma note")
                .font(.headline)

            HStack(spacing: 8) {
                ForEach(1...5, id: \.self) { i in
                    Image(systemName: i <= lieu.note ? "star.fill" : "star")
                        .font(.title2)
                        .foregroundStyle(.yellow)
                        .onTapGesture {
                            withAnimation(.spring()) {
                                lieu.note = (lieu.note == i) ? 0 : i
                            }
                        }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private var sectionInfos: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Description")
                .font(.headline)

            Text(lieu.descriptionLieu.isEmpty ? "Aucune description." : lieu.descriptionLieu)
                .foregroundStyle(lieu.descriptionLieu.isEmpty ? .secondary : .primary)

            Divider()

            Text("Coordonnées")
                .font(.headline)

            HStack {
                Label(String(format: "%.5f, %.5f", lieu.latitude, lieu.longitude), systemImage: "location")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer()
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private var sectionActions: some View {
        VStack(spacing: 12) {
            Button {
                ouvrirDansPlans()
            } label: {
                Label("Ouvrir dans Plans", systemImage: "map.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)

            Button {
                lieu.estVisite.toggle()
            } label: {
                Label(
                    lieu.estVisite ? "Marquer comme non visité" : "Marquer comme visité",
                    systemImage: lieu.estVisite ? "xmark.circle" : "checkmark.circle"
                )
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
    }

    private var couleurCategorie: Color {
        switch lieu.categorie {
        case .ville: return .blue
        case .restaurant: return .orange
        case .nature: return .green
        case .monument: return .purple
        case .plage: return .yellow
        case .autre: return .gray
        }
    }

    private func ouvrirDansPlans() {
        let placemark = MKPlacemark(coordinate: lieu.coordonnees)
        let item = MKMapItem(placemark: placemark)
        item.name = lieu.nom
        item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
    }
}
