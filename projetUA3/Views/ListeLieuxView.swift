import SwiftUI
import SwiftData

struct ListeLieuxView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Lieu.dateAjout, order: .reverse) private var lieux: [Lieu]

    @State private var texteRecherche: String = ""
    @State private var categorieFiltre: CategorieLieu? = nil
    @State private var afficherAjout: Bool = false

    var lieuxFiltres: [Lieu] {
        lieux.filter { lieu in
            let correspondCategorie = categorieFiltre == nil || lieu.categorie == categorieFiltre
            let correspondRecherche = texteRecherche.isEmpty
                || lieu.nom.localizedCaseInsensitiveContains(texteRecherche)
                || lieu.descriptionLieu.localizedCaseInsensitiveContains(texteRecherche)
            return correspondCategorie && correspondRecherche
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if lieux.isEmpty {
                    vueVide
                } else {
                    List {
                        Section(header: Text("Filtrer par catégorie")) {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    boutonCategorie(nil, libelle: "Tout")
                                    ForEach(CategorieLieu.allCases) { cat in
                                        boutonCategorie(cat, libelle: cat.rawValue)
                                    }
                                }
                            }
                        }

                        Section(header: Text("Mes lieux (\(lieuxFiltres.count))")) {
                            ForEach(lieuxFiltres) { lieu in
                                NavigationLink {
                                    DetailLieuView(lieu: lieu)
                                } label: {
                                    LigneLieuView(lieu: lieu)
                                }
                                .contextMenu {
                                    Button {
                                        lieu.estVisite.toggle()
                                    } label: {
                                        Label(
                                            lieu.estVisite ? "Marquer non visité" : "Marquer visité",
                                            systemImage: lieu.estVisite ? "xmark.circle" : "checkmark.circle"
                                        )
                                    }

                                    Button(role: .destructive) {
                                        supprimer(lieu)
                                    } label: {
                                        Label("Supprimer", systemImage: "trash")
                                    }
                                }
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) {
                                        supprimer(lieu)
                                    } label: {
                                        Label("Supprimer", systemImage: "trash")
                                    }
                                }
                                .swipeActions(edge: .leading) {
                                    Button {
                                        lieu.estVisite.toggle()
                                    } label: {
                                        Label("Visité", systemImage: "checkmark")
                                    }
                                    .tint(.green)
                                }
                            }
                        }
                    }
                    .searchable(text: $texteRecherche, prompt: "Rechercher un lieu")
                }
            }
            .navigationTitle("Mes lieux")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        afficherAjout = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $afficherAjout) {
                AjoutLieuView()
            }
        }
    }

    private var vueVide: some View {
        VStack(spacing: 16) {
            Image(systemName: "map")
                .font(.system(size: 60))
                .foregroundStyle(.blue.gradient)

            Text("Aucun lieu pour l'instant")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Ajoute ton premier lieu de voyage en appuyant sur le bouton +")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 40)

            Button {
                afficherAjout = true
            } label: {
                Label("Ajouter un lieu", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }

    private func boutonCategorie(_ categorie: CategorieLieu?, libelle: String) -> some View {
        let estActive = categorieFiltre == categorie
        return Button {
            withAnimation(.spring()) {
                categorieFiltre = categorie
            }
        } label: {
            HStack(spacing: 4) {
                if let categorie {
                    Image(systemName: categorie.icone)
                }
                Text(libelle)
            }
            .font(.caption)
            .fontWeight(.medium)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(estActive ? Color.blue : Color.gray.opacity(0.2))
            .foregroundStyle(estActive ? .white : .primary)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func supprimer(_ lieu: Lieu) {
        withAnimation {
            context.delete(lieu)
        }
    }
}

#Preview {
    ListeLieuxView()
        .modelContainer(for: Lieu.self, inMemory: true)
}
