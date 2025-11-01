//
//  VerdantConfiguration.swift
//  Odd
//
//  Created by Zhao on 2025/10/30.
//

import UIKit

// MARK: - Game Mode
enum ChallengeMode: Int {
    case solitaire = 1  // Single tile
    case ensemble = 2   // Multiple tiles (2-6)
    
    var description: String {
        switch self {
        case .solitaire: return "Classic Mode"
        case .ensemble: return "Challenge Mode"
        }
    }
    
    var detailInfo: String {
        switch self {
        case .solitaire: return "Guess one tile at a time"
        case .ensemble: return "Guess 2-6 tiles in sequence"
        }
    }
}

// MARK: - Game Record Model
struct VerdantRecord: Codable {
    let recordIdentifier: String
    let challengeMode: Int
    let accuracyScore: Int
    let elapsedDuration: TimeInterval
    let timestampCreated: Date
    let tilesAnswered: Int
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: timestampCreated)
    }
    
    var formattedDuration: String {
        let minutes = Int(elapsedDuration) / 60
        let seconds = Int(elapsedDuration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - Storage Manager
class VerdantStorageManager {
    static let shared = VerdantStorageManager()
    
    private let recordsKey = "VerdantGameRecords"
    
    func persistRecord(_ record: VerdantRecord) {
        var records = retrieveAllRecords()
        records.insert(record, at: 0)
        
        if let encoded = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(encoded, forKey: recordsKey)
        }
    }
    
    func retrieveAllRecords() -> [VerdantRecord] {
        guard let data = UserDefaults.standard.data(forKey: recordsKey),
              let records = try? JSONDecoder().decode([VerdantRecord].self, from: data) else {
            return []
        }
        return records
    }
    
    func obliterateRecord(identifier: String) {
        var records = retrieveAllRecords()
        records.removeAll { $0.recordIdentifier == identifier }
        
        if let encoded = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(encoded, forKey: recordsKey)
        }
    }
    
    func obliterateAllRecords() {
        UserDefaults.standard.removeObject(forKey: recordsKey)
    }
}

// MARK: - Animation Utilities
class VerdantAnimator {
    
    static func pulsateView(_ view: UIView, completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: 0.1, animations: {
            view.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        }) { _ in
            UIView.animate(withDuration: 0.1, animations: {
                view.transform = .identity
            }) { _ in
                completion?()
            }
        }
    }
    
    static func quiverView(_ view: UIView) {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        animation.duration = 0.5
        animation.values = [-10, 10, -8, 8, -5, 5, 0]
        view.layer.add(animation, forKey: "quiver")
    }
    
    static func triumphAnimation(_ view: UIView) {
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 5, options: .curveEaseInOut, animations: {
            view.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                view.transform = .identity
            }
        }
    }
    
    static func cascadeAppearance(_ views: [UIView], duration: TimeInterval = 0.15) {
        for (index, view) in views.enumerated() {
            view.alpha = 0
            view.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            
            UIView.animate(withDuration: 0.3, delay: duration * Double(index), usingSpringWithDamping: 0.7, initialSpringVelocity: 3, options: .curveEaseOut, animations: {
                view.alpha = 1
                view.transform = .identity
            })
        }
    }
    
    static func rotateFlip(_ view: UIView, completion: (() -> Void)? = nil) {
        UIView.transition(with: view, duration: 0.5, options: .transitionFlipFromLeft, animations: nil) { _ in
            completion?()
        }
    }
}

// MARK: - UI Theme
class VerdantTheme {
    
    static let primaryTint = UIColor(red: 0.2, green: 0.6, blue: 0.4, alpha: 1.0)
    static let secondaryTint = UIColor(red: 0.8, green: 0.4, blue: 0.3, alpha: 1.0)
    static let accentGold = UIColor(red: 0.85, green: 0.65, blue: 0.13, alpha: 1.0)
    static let neutralDark = UIColor(red: 0.15, green: 0.15, blue: 0.15, alpha: 1.0)
    static let neutralLight = UIColor(red: 0.95, green: 0.95, blue: 0.95, alpha: 1.0)
    
    static func createGradientLayer(colors: [UIColor], frame: CGRect) -> CAGradientLayer {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = colors.map { $0.cgColor }
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.frame = frame
        return gradientLayer
    }
    
    static func embellishButton(_ button: UIButton, backgroundColor: UIColor, cornerRadius: CGFloat = 12) {
        button.backgroundColor = backgroundColor
        button.layer.cornerRadius = cornerRadius
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 8
        button.layer.shadowOpacity = 0.3
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        button.setTitleColor(.white, for: .normal)
    }
}

