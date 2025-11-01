//
//  LuminaryGuidanceController.swift
//  Odd
//
//  Created by Zhao on 2025/10/30.
//

import UIKit

class LuminaryGuidanceController: UIViewController {
    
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
    
    let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "How to Play"
        label.font = UIFont.boldSystemFont(ofSize: 28)
        label.textColor = VerdantTheme.accentGold
        label.textAlignment = .center
        return label
    }()
    
    let scrollView: UIScrollView = {
        let scroll = UIScrollView()
        scroll.backgroundColor = .clear
        return scroll
    }()
    
    let contentView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        assembleInterface()
        configureActions()
        populateContent()
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        backdropImageView.frame = view.bounds
        overlayDimmer.frame = view.bounds
    }
    
    // MARK: - Setup
    func assembleInterface() {
        view.addSubview(backdropImageView)
        view.addSubview(overlayDimmer)
        view.addSubview(navigationBarView)
        
        navigationBarView.addSubview(retreatButton)
        navigationBarView.addSubview(titleLabel)
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        configureConstraints()
    }
    
    func configureConstraints() {
        navigationBarView.translatesAutoresizingMaskIntoConstraints = false
        retreatButton.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            navigationBarView.topAnchor.constraint(equalTo: view.topAnchor),
            navigationBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navigationBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            navigationBarView.heightAnchor.constraint(equalToConstant: 100),
            
            retreatButton.leadingAnchor.constraint(equalTo: navigationBarView.leadingAnchor, constant: 20),
            retreatButton.bottomAnchor.constraint(equalTo: navigationBarView.bottomAnchor, constant: -10),
            retreatButton.widthAnchor.constraint(equalToConstant: 40),
            retreatButton.heightAnchor.constraint(equalToConstant: 40),
            
            titleLabel.centerXAnchor.constraint(equalTo: navigationBarView.centerXAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: navigationBarView.bottomAnchor, constant: -10),
            
            scrollView.topAnchor.constraint(equalTo: navigationBarView.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
        ])
    }
    
    func configureActions() {
        retreatButton.addTarget(self, action: #selector(retreatAction), for: .touchUpInside)
    }
    
    func populateContent() {
        let sections = [
            ("Game Objective", "Determine whether each mahjong tile shows an odd or even number. Test your speed and accuracy!"),
            ("Classic Mode", "• One tile appears at a time\n• Tap ODD or EVEN based on the tile's value\n• Each tile can only be guessed once\n• New tile appears automatically after your choice"),
            ("Challenge Mode", "• Multiple tiles (2-6) appear simultaneously\n• Select odd or even for each tile in sequence\n• Current tile is highlighted with a gold border\n• Round completes when all tiles are answered"),
            ("Tile Categories", "• Bamboo: Numbers 1-9\n• Character: Numbers 1-9\n• Dot: Numbers 1-9\n\nSwitch categories using the button at the top of the game screen"),
            ("Scoring", "• Earn 1 point for each correct answer\n• No penalty for wrong answers\n• Track your accuracy ratio\n• Beat your best time and score!"),
            ("Tips", "• Odd numbers: 1, 3, 5, 7, 9\n• Even numbers: 2, 4, 6, 8\n• Watch the timer to improve your speed\n• Try different tile categories for variety")
        ]
        
        var previousView: UIView? = nil
        
        for (index, section) in sections.enumerated() {
            let sectionView = createSectionView(title: section.0, content: section.1)
            contentView.addSubview(sectionView)
            
            sectionView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                sectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
                sectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            ])
            
            if let previous = previousView {
                sectionView.topAnchor.constraint(equalTo: previous.bottomAnchor, constant: 20).isActive = true
            } else {
                sectionView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20).isActive = true
            }
            
            if index == sections.count - 1 {
                sectionView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20).isActive = true
            }
            
            previousView = sectionView
        }
    }
    
    func createSectionView(title: String, content: String) -> UIView {
        let containerView = UIView()
        containerView.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        containerView.layer.cornerRadius = 12
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        titleLabel.textColor = VerdantTheme.accentGold
        titleLabel.numberOfLines = 0
        
        let contentLabel = UILabel()
        contentLabel.text = content
        contentLabel.font = UIFont.systemFont(ofSize: 16)
        contentLabel.textColor = .white
        contentLabel.numberOfLines = 0
        
        containerView.addSubview(titleLabel)
        containerView.addSubview(contentLabel)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            contentLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            contentLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            contentLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            contentLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16),
        ])
        
        return containerView
    }
    
    // MARK: - Actions
    @objc func retreatAction() {
        dismiss(animated: true)
    }
}

