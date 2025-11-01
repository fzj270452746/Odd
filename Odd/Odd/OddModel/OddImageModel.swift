//
//  OddImageModel.swift
//  Odd
//
//  Created by Zhao on 2025/10/30.
//

import UIKit

// MARK: - Tile Model
struct TilestoneModel {
    let tileImage: UIImage
    let numericalValue: Int
    let categoryType: TilestoneCategory
    
    var isOddNumber: Bool {
        return numericalValue % 2 != 0
    }
}

enum TilestoneCategory: String, CaseIterable {
    case categoryQ = "Q"
    case categoryW = "W"
    case categoryE = "E"
    
    var displayName: String {
        switch self {
        case .categoryQ: return "Bamboo"
        case .categoryW: return "Character"
        case .categoryE: return "Dot"
        }
    }
}

// MARK: - Tile Repository
class TilestoneRepository {
    static let shared = TilestoneRepository()
    
    let categoryQ: [TilestoneModel]
    let categoryW: [TilestoneModel]
    let categoryE: [TilestoneModel]
    
    private init() {
        // Category Q
        categoryQ = (1...9).map { value in
            TilestoneModel(
                tileImage: UIImage(named: "Q \(value)") ?? UIImage(),
                numericalValue: value,
                categoryType: .categoryQ
            )
        }
        
        // Category W
        categoryW = (1...9).map { value in
            TilestoneModel(
                tileImage: UIImage(named: "W \(value)") ?? UIImage(),
                numericalValue: value,
                categoryType: .categoryW
            )
        }
        
        // Category E
        categoryE = (1...9).map { value in
            TilestoneModel(
                tileImage: UIImage(named: "E \(value)") ?? UIImage(),
                numericalValue: value,
                categoryType: .categoryE
            )
        }
    }
    
    func fetchTilesForCategories(_ categories: [TilestoneCategory]) -> [TilestoneModel] {
        var allTiles: [TilestoneModel] = []
        for category in categories {
            switch category {
            case .categoryQ: allTiles.append(contentsOf: categoryQ)
            case .categoryW: allTiles.append(contentsOf: categoryW)
            case .categoryE: allTiles.append(contentsOf: categoryE)
            }
        }
        return allTiles
    }
}

