import Foundation
import SwiftData
import CoreLocation
import SwiftUI

enum CategorieLieu: String, Codable, CaseIterable, Identifiable {
    case ville = "Ville"
    case restaurant = "Restaurant"
    case nature = "Nature"
    case monument = "Monument"
    case plage = "Plage"
    case autre = "Autre"

    var id: String { rawValue }

    var icone: String {
        switch self {
        case .ville: return "building.2.fill"
        case .restaurant: return "fork.knife"
        case .nature: return "leaf.fill"
        case .monument: return "building.columns.fill"
        case .plage: return "sun.max.fill"
        case .autre: return "mappin"
        }
    }

    var couleur: Color {
        switch self {
        case .ville: return .blue
        case .restaurant: return .orange
        case .nature: return .green
        case .monument: return .purple
        case .plage: return .yellow
        case .autre: return .gray
        }
    }
}

@Model
final class Lieu {
    var nom: String
    var descriptionLieu: String
    var latitude: Double
    var longitude: Double
    var categorieBrute: String
    var estVisite: Bool
    var note: Int
    var dateAjout: Date

    init(
        nom: String,
        descriptionLieu: String = "",
        latitude: Double,
        longitude: Double,
        categorie: CategorieLieu = .autre,
        estVisite: Bool = false,
        note: Int = 0,
        dateAjout: Date = .now
    ) {
        self.nom = nom
        self.descriptionLieu = descriptionLieu
        self.latitude = latitude
        self.longitude = longitude
        self.categorieBrute = categorie.rawValue
        self.estVisite = estVisite
        self.note = note
        self.dateAjout = dateAjout
    }

    var categorie: CategorieLieu {
        get { CategorieLieu(rawValue: categorieBrute) ?? .autre }
        set { categorieBrute = newValue.rawValue }
    }

    var coordonnees: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
