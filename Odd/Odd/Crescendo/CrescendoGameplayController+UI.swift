//
//  CrescendoGameplayController+UI.swift
//  Odd
//
//  Created by Zhao on 2025/10/30.
//

import UIKit

extension CrescendoGameplayController {
    
    func assembleInterface() {
        view.addSubview(backdropImageView)
        view.addSubview(overlayDimmer)
        view.addSubview(navigationBarView)
        
        navigationBarView.addSubview(retreatButton)
        navigationBarView.addSubview(chronometerLabel)
        navigationBarView.addSubview(scoreBadgeLabel)
        
        view.addSubview(categorySwitchButton)
        view.addSubview(hintButton)
        view.addSubview(tileContainerView)
        view.addSubview(oddDecisionButton)
        view.addSubview(evenDecisionButton)
        
        VerdantTheme.embellishButton(oddDecisionButton, backgroundColor: VerdantTheme.primaryTint, cornerRadius: 16)
        VerdantTheme.embellishButton(evenDecisionButton, backgroundColor: VerdantTheme.secondaryTint, cornerRadius: 16)
        
        configureConstraints()
    }
    
    func configureConstraints() {
        navigationBarView.translatesAutoresizingMaskIntoConstraints = false
        retreatButton.translatesAutoresizingMaskIntoConstraints = false
        chronometerLabel.translatesAutoresizingMaskIntoConstraints = false
        scoreBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        categorySwitchButton.translatesAutoresizingMaskIntoConstraints = false
        hintButton.translatesAutoresizingMaskIntoConstraints = false
        tileContainerView.translatesAutoresizingMaskIntoConstraints = false
        oddDecisionButton.translatesAutoresizingMaskIntoConstraints = false
        evenDecisionButton.translatesAutoresizingMaskIntoConstraints = false
        
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        let buttonWidth: CGFloat = isIPad ? 300 : min(view.bounds.width / 2.5, 150)
        let buttonHeight: CGFloat = isIPad ? 70 : 60
        
        NSLayoutConstraint.activate([
            navigationBarView.topAnchor.constraint(equalTo: view.topAnchor),
            navigationBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navigationBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            navigationBarView.heightAnchor.constraint(equalToConstant: 100),
            
            retreatButton.leadingAnchor.constraint(equalTo: navigationBarView.leadingAnchor, constant: 20),
            retreatButton.bottomAnchor.constraint(equalTo: navigationBarView.bottomAnchor, constant: -10),
            retreatButton.widthAnchor.constraint(equalToConstant: 40),
            retreatButton.heightAnchor.constraint(equalToConstant: 40),
            
            chronometerLabel.centerXAnchor.constraint(equalTo: navigationBarView.centerXAnchor),
            chronometerLabel.bottomAnchor.constraint(equalTo: navigationBarView.bottomAnchor, constant: -10),
            
            scoreBadgeLabel.trailingAnchor.constraint(equalTo: navigationBarView.trailingAnchor, constant: -20),
            scoreBadgeLabel.bottomAnchor.constraint(equalTo: navigationBarView.bottomAnchor, constant: -10),
            
            categorySwitchButton.topAnchor.constraint(equalTo: navigationBarView.bottomAnchor, constant: 16),
            categorySwitchButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            categorySwitchButton.widthAnchor.constraint(equalToConstant: isIPad ? 220 : 170),
            categorySwitchButton.heightAnchor.constraint(equalToConstant: 50),
            
            hintButton.centerYAnchor.constraint(equalTo: categorySwitchButton.centerYAnchor),
            hintButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            hintButton.widthAnchor.constraint(equalToConstant: 50),
            hintButton.heightAnchor.constraint(equalToConstant: 50),
            
            tileContainerView.topAnchor.constraint(equalTo: categorySwitchButton.bottomAnchor, constant: isIPad ? 30 : 20),
            tileContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            tileContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            tileContainerView.bottomAnchor.constraint(equalTo: oddDecisionButton.topAnchor, constant: isIPad ? -40 : -30),
            
            oddDecisionButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            oddDecisionButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            oddDecisionButton.widthAnchor.constraint(equalToConstant: buttonWidth),
            oddDecisionButton.heightAnchor.constraint(equalToConstant: buttonHeight),
            
            evenDecisionButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            evenDecisionButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            evenDecisionButton.widthAnchor.constraint(equalToConstant: buttonWidth),
            evenDecisionButton.heightAnchor.constraint(equalToConstant: buttonHeight),
        ])
    }
    
    func configureActions() {
        retreatButton.addTarget(self, action: #selector(retreatAction), for: .touchUpInside)
        categorySwitchButton.addTarget(self, action: #selector(categorySwitchTapped), for: .touchUpInside)
        hintButton.addTarget(self, action: #selector(hintButtonTapped), for: .touchUpInside)
        oddDecisionButton.addTarget(self, action: #selector(oddButtonTapped), for: .touchUpInside)
        evenDecisionButton.addTarget(self, action: #selector(evenButtonTapped), for: .touchUpInside)
    }
    
    @objc func retreatAction() {
        let alert = UIAlertController(
            title: "Exit Game?",
            message: "Your progress will be saved.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Continue Playing", style: .cancel))
        alert.addAction(UIAlertAction(title: "Exit", style: .destructive) { _ in
            self.concludeGame()
        })
        
        present(alert, animated: true)
    }
    
    @objc func categorySwitchTapped() {
        currentCategoryIndex = (currentCategoryIndex + 1) % TilestoneCategory.allCases.count
        selectedCategories = [TilestoneCategory.allCases[currentCategoryIndex]]
        updateCategoryButtonTitle()
        
        VerdantAnimator.pulsateView(categorySwitchButton)
        availableTiles = TilestoneRepository.shared.fetchTilesForCategories(selectedCategories)
        generateNewRound()
    }
    
    @objc func hintButtonTapped() {
        VerdantAnimator.pulsateView(hintButton)
        showHintValues()
    }
    
    @objc func oddButtonTapped() {
        VerdantAnimator.pulsateView(oddDecisionButton)
        evaluateDecision(isOdd: true)
    }
    
    @objc func evenButtonTapped() {
        VerdantAnimator.pulsateView(evenDecisionButton)
        evaluateDecision(isOdd: false)
    }
}

