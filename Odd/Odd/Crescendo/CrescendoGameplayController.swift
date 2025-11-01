//
//  CrescendoGameplayController.swift
//  Odd
//
//  Created by Zhao on 2025/10/30.
//

import UIKit

class CrescendoGameplayController: UIViewController {
    
    // MARK: - Properties
    var challengeMode: ChallengeMode = .solitaire
    var currentCategoryIndex: Int = 0
    var selectedCategories: [TilestoneCategory] = [.categoryQ, .categoryW, .categoryE]
    var availableTiles: [TilestoneModel] = []
    var currentRoundTiles: [TilestoneModel] = []
    var currentTileIndex: Int = 0
    var accuracyScore: Int = 0
    var totalAnswered: Int = 0
    var timerCounter: TimeInterval = 0
    var chronometer: Timer?
    var hasInitialLayout: Bool = false
    
    // MARK: - UI Components
    let backdropImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "oddback")
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    
    let overlayDimmer: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        return view
    }()
    
    let navigationBarView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        return view
    }()
    
    let retreatButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "arrow.left.circle.fill"), for: .normal)
        button.tintColor = .white
        button.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)
        return button
    }()
    
    let chronometerLabel: UILabel = {
        let label = UILabel()
        label.text = "00:00"
        label.font = UIFont.monospacedDigitSystemFont(ofSize: 24, weight: .bold)
        label.textColor = VerdantTheme.accentGold
        label.textAlignment = .center
        return label
    }()
    
    let scoreBadgeLabel: UILabel = {
        let label = UILabel()
        label.text = "Score: 0"
        label.font = UIFont.boldSystemFont(ofSize: 20)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()
    
    let categorySwitchButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Tiles: Bamboo", for: .normal)
        button.backgroundColor = VerdantTheme.accentGold
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        button.layer.cornerRadius = 12
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 2)
        button.layer.shadowRadius = 4
        button.layer.shadowOpacity = 0.3
        return button
    }()
    
    let tileContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    let oddDecisionButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("ODD", for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 24)
        return button
    }()
    
    let evenDecisionButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("EVEN", for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 24)
        return button
    }()
    
    let hintButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 24, weight: .bold)
        let image = UIImage(systemName: "lightbulb.fill", withConfiguration: config)
        button.setImage(image, for: .normal)
        button.tintColor = .white
        button.backgroundColor = VerdantTheme.accentGold
        button.layer.cornerRadius = 25
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 2)
        button.layer.shadowRadius = 4
        button.layer.shadowOpacity = 0.3
        return button
    }()
    
    var tileContainerViews: [UIView] = []
    var tileImageViews: [UIImageView] = []
    var tileValueLabels: [UILabel] = []
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        assembleInterface()
        configureActions()
        inaugurateGame()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backdropImageView.frame = view.bounds
        overlayDimmer.frame = view.bounds
        
        if !hasInitialLayout && tileContainerView.bounds.width > 0 {
            hasInitialLayout = true
            layoutTiles()
        }
    }
    
    // MARK: - Game Logic
    func inaugurateGame() {
        currentCategoryIndex = 0
        selectedCategories = [TilestoneCategory.allCases[currentCategoryIndex]]
        availableTiles = TilestoneRepository.shared.fetchTilesForCategories(selectedCategories)
        accuracyScore = 0
        totalAnswered = 0
        timerCounter = 0
        updateScoreDisplay()
        updateCategoryButtonTitle()
        commenceChronometer()
        generateNewRound()
    }
    
    func updateCategoryButtonTitle() {
        let category = TilestoneCategory.allCases[currentCategoryIndex]
        categorySwitchButton.setTitle("Tiles: \(category.displayName)", for: .normal)
    }
    
    func generateNewRound() {
        currentTileIndex = 0
        
        switch challengeMode {
        case .solitaire:
            currentRoundTiles = [availableTiles.randomElement()!]
        case .ensemble:
            let count = Int.random(in: 2...6)
            currentRoundTiles = (0..<count).map { _ in availableTiles.randomElement()! }
        }
        
        displayCurrentRound()
    }
    
    func displayCurrentRound() {
        clearTileViews()
        
        tileContainerViews.removeAll()
        tileImageViews.removeAll()
        tileValueLabels.removeAll()
        
        for tile in currentRoundTiles {
            let containerView = UIView()
            containerView.backgroundColor = .clear
            containerView.layer.shadowColor = UIColor.black.cgColor
            containerView.layer.shadowOffset = CGSize(width: 0, height: 4)
            containerView.layer.shadowRadius = 8
            containerView.layer.shadowOpacity = 0.5
            
            let imageView = UIImageView(image: tile.tileImage)
            imageView.contentMode = .scaleAspectFit
            imageView.backgroundColor = .white
            imageView.layer.cornerRadius = 12
            imageView.layer.borderColor = UIColor.white.cgColor
            imageView.layer.borderWidth = 3
            imageView.clipsToBounds = true
            
            let valueLabel = UILabel()
            valueLabel.text = "\(tile.numericalValue)"
            valueLabel.font = UIFont.boldSystemFont(ofSize: 60)
            valueLabel.textColor = VerdantTheme.accentGold
            valueLabel.textAlignment = .center
            valueLabel.alpha = 0
            valueLabel.layer.shadowColor = UIColor.black.cgColor
            valueLabel.layer.shadowOffset = CGSize(width: 2, height: 2)
            valueLabel.layer.shadowRadius = 4
            valueLabel.layer.shadowOpacity = 0.8
            
            containerView.addSubview(imageView)
            containerView.addSubview(valueLabel)
            
            imageView.translatesAutoresizingMaskIntoConstraints = false
            valueLabel.translatesAutoresizingMaskIntoConstraints = false
            
            NSLayoutConstraint.activate([
                imageView.topAnchor.constraint(equalTo: containerView.topAnchor),
                imageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
                imageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
                imageView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
                
                valueLabel.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
                valueLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor)
            ])
            
            tileContainerViews.append(containerView)
            tileImageViews.append(imageView)
            tileValueLabels.append(valueLabel)
        }
        
        if hasInitialLayout {
            layoutTiles()
        }
    }
    
    func layoutTiles() {
        guard !tileContainerViews.isEmpty else { return }
        
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        let tileCount = tileContainerViews.count
        let containerWidth = tileContainerView.bounds.width
        let containerHeight = tileContainerView.bounds.height
        
        guard containerWidth > 0 && containerHeight > 0 else { return }
        
        if tileCount == 1 {
            let tileSize: CGFloat = isIPad ? min(containerWidth * 0.6, 300) : min(containerWidth * 0.7, 250)
            let container = tileContainerViews[0]
            container.frame = CGRect(
                x: (containerWidth - tileSize) / 2,
                y: (containerHeight - tileSize) / 2,
                width: tileSize,
                height: tileSize
            )
            if container.superview == nil {
                tileContainerView.addSubview(container)
            }
        } else {
            let rows = tileCount <= 3 ? 1 : 2
            let columns = tileCount <= 3 ? tileCount : (tileCount + 1) / 2
            
            let spacing: CGFloat = isIPad ? 20 : 12
            let tileSize: CGFloat = isIPad ? 
                min((containerWidth - CGFloat(columns + 1) * spacing) / CGFloat(columns), 180) :
                min((containerWidth - CGFloat(columns + 1) * spacing) / CGFloat(columns), 100)
            
            let totalWidth = CGFloat(columns) * tileSize + CGFloat(columns - 1) * spacing
            let totalHeight = CGFloat(rows) * tileSize + CGFloat(rows - 1) * spacing
            let startX = (containerWidth - totalWidth) / 2
            let startY = (containerHeight - totalHeight) / 2
            
            for (index, container) in tileContainerViews.enumerated() {
                let row = index / columns
                let col = index % columns
                
                let x = startX + CGFloat(col) * (tileSize + spacing)
                let y = startY + CGFloat(row) * (tileSize + spacing)
                
                container.frame = CGRect(x: x, y: y, width: tileSize, height: tileSize)
                if container.superview == nil {
                    tileContainerView.addSubview(container)
                }
            }
        }
        
        highlightCurrentTile()
        
        if tileImageViews.allSatisfy({ $0.alpha == 0 || $0.alpha == 0.4 }) {
            VerdantAnimator.cascadeAppearance(tileContainerViews)
        }
    }
    
    func highlightCurrentTile() {
        for (index, imageView) in tileImageViews.enumerated() {
            if index == currentTileIndex {
                imageView.alpha = 1.0
                imageView.layer.borderColor = VerdantTheme.accentGold.cgColor
                imageView.layer.borderWidth = 5
            } else if index < currentTileIndex {
                imageView.alpha = 0.4
                imageView.layer.borderColor = UIColor.white.cgColor
                imageView.layer.borderWidth = 3
            } else {
                imageView.alpha = 0.4
                imageView.layer.borderColor = UIColor.white.cgColor
                imageView.layer.borderWidth = 3
            }
        }
    }
    
    func clearTileViews() {
        tileContainerViews.forEach { $0.removeFromSuperview() }
        tileContainerViews.removeAll()
        tileImageViews.removeAll()
        tileValueLabels.removeAll()
    }
    
    func showHintValues() {
        UIView.animate(withDuration: 0.3) {
            self.tileValueLabels.forEach { $0.alpha = 1.0 }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            UIView.animate(withDuration: 0.3) {
                self.tileValueLabels.forEach { $0.alpha = 0 }
            }
        }
    }
    
    func evaluateDecision(isOdd: Bool) {
        let currentTile = currentRoundTiles[currentTileIndex]
        let isCorrect = (isOdd && currentTile.isOddNumber) || (!isOdd && !currentTile.isOddNumber)
        
        totalAnswered += 1
        
        if isCorrect {
            accuracyScore += 1
            displayResultFeedback(isCorrect: true)
        } else {
            displayResultFeedback(isCorrect: false)
        }
        
        updateScoreDisplay()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            self.progressToNextTile()
        }
    }
    
    func progressToNextTile() {
        currentTileIndex += 1
        
        if currentTileIndex < currentRoundTiles.count {
            highlightCurrentTile()
        } else {
            generateNewRound()
        }
    }
    
    func displayResultFeedback(isCorrect: Bool) {
        let currentImageView = tileImageViews[currentTileIndex]
        let currentContainer = tileContainerViews[currentTileIndex]
        
        if isCorrect {
            currentImageView.layer.borderColor = UIColor.green.cgColor
            currentImageView.layer.borderWidth = 6
            VerdantAnimator.triumphAnimation(currentContainer)
        } else {
            currentImageView.layer.borderColor = UIColor.red.cgColor
            currentImageView.layer.borderWidth = 6
            VerdantAnimator.quiverView(currentContainer)
        }
    }
    
    func updateScoreDisplay() {
        scoreBadgeLabel.text = "Score: \(accuracyScore)/\(totalAnswered)"
    }
    
    func commenceChronometer() {
        chronometer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.timerCounter += 1
            let minutes = Int(self.timerCounter) / 60
            let seconds = Int(self.timerCounter) % 60
            self.chronometerLabel.text = String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    func terminateChronometer() {
        chronometer?.invalidate()
        chronometer = nil
    }
    
    func concludeGame() {
        terminateChronometer()
        
        let record = VerdantRecord(
            recordIdentifier: UUID().uuidString,
            challengeMode: challengeMode.rawValue,
            accuracyScore: accuracyScore,
            elapsedDuration: timerCounter,
            timestampCreated: Date(),
            tilesAnswered: totalAnswered
        )
        VerdantStorageManager.shared.persistRecord(record)
        
        presentConclusionAlert()
    }
    
    func presentConclusionAlert() {
        let alert = UIAlertController(
            title: "Game Over!",
            message: "Score: \(accuracyScore)/\(totalAnswered)\nTime: \(String(format: "%02d:%02d", Int(timerCounter) / 60, Int(timerCounter) % 60))",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Play Again", style: .default) { _ in
            self.inaugurateGame()
        })
        
        alert.addAction(UIAlertAction(title: "Back to Menu", style: .cancel) { _ in
            self.dismiss(animated: true)
        })
        
        present(alert, animated: true)
    }
}

