import Foundation
import CoreLocation
import Observation

@Observable
final class LocationManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()

    var positionActuelle: CLLocationCoordinate2D?
    var autorisation: CLAuthorizationStatus = .notDetermined

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }

    func demanderAutorisation() {
        manager.requestWhenInUseAuthorization()
    }

    func demarrerSuivi() {
        manager.startUpdatingLocation()
    }

    func arreterSuivi() {
        manager.stopUpdatingLocation()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        autorisation = manager.authorizationStatus
        if autorisation == .authorizedWhenInUse || autorisation == .authorizedAlways {
            demarrerSuivi()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        positionActuelle = locations.last?.coordinate
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Erreur de localisation : \(error.localizedDescription)")
    }
}
