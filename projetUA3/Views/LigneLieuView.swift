import SwiftUI

struct LigneLieuView: View {
    let lieu: Lieu

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: lieu.categorie.icone)
                .foregroundStyle(.white)
                .font(.title3)
                .frame(width: 44, height: 44)
                .background(couleurCategorie.gradient, in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(lieu.nom)
                    .font(.headline)

                Text(lieu.categorie.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if lieu.note > 0 {
                    HStack(spacing: 1) {
                        ForEach(0..<5) { i in
                            Image(systemName: i < lieu.note ? "star.fill" : "star")
                        }
                    }
                    .font(.caption2)
                    .foregroundStyle(.yellow)
                }
            }

            Spacer()

            if lieu.estVisite {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }
        }
        .padding(.vertical, 4)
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
}
