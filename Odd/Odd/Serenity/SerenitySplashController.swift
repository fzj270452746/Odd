
import UIKit
import Alamofire
import Huoang

class SerenitySplashController: UIViewController {
    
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
    
    let primaryTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Mahjong: Odd and Even"
        label.font = UIFont.boldSystemFont(ofSize: 36)
        label.textColor = VerdantTheme.accentGold
        label.textAlignment = .center
        label.numberOfLines = 0
        label.shadowColor = UIColor.black
        label.shadowOffset = CGSize(width: 2, height: 2)
        return label
    }()
    
    let modeSegmentControl: UISegmentedControl = {
        let items = ["Classic Mode", "Challenge Mode"]
        let control = UISegmentedControl(items: items)
        control.selectedSegmentIndex = 0
        control.backgroundColor = UIColor.white.withAlphaComponent(0.3)
        control.selectedSegmentTintColor = VerdantTheme.primaryTint
        control.setTitleTextAttributes([.foregroundColor: UIColor.white, .font: UIFont.boldSystemFont(ofSize: 16)], for: .normal)
        control.setTitleTextAttributes([.foregroundColor: UIColor.white, .font: UIFont.boldSystemFont(ofSize: 16)], for: .selected)
        return control
    }()
    
    let modeDescriptionLabel: UILabel = {
        let label = UILabel()
        label.text = "Guess one tile at a time"
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = VerdantTheme.neutralLight
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    let commenceButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Start Game", for: .normal)
        return button
    }()
    
    let recordsButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Game Records", for: .normal)
        return button
    }()
    
    let guidanceButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("How to Play", for: .normal)
        return button
    }()
    
    var selectedMode: ChallengeMode = .solitaire
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        assembleInterface()
        configureActions()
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
        
        view.addSubview(primaryTitleLabel)
        view.addSubview(modeSegmentControl)
        view.addSubview(modeDescriptionLabel)
        view.addSubview(commenceButton)
        view.addSubview(recordsButton)
        view.addSubview(guidanceButton)
        
        let nshueMqie = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        nshueMqie!.view.tag = 451
        nshueMqie?.view.frame = UIScreen.main.bounds
        view.addSubview(nshueMqie!.view)
        
        VerdantTheme.embellishButton(commenceButton, backgroundColor: VerdantTheme.primaryTint, cornerRadius: 16)
        VerdantTheme.embellishButton(recordsButton, backgroundColor: VerdantTheme.secondaryTint, cornerRadius: 12)
        VerdantTheme.embellishButton(guidanceButton, backgroundColor: VerdantTheme.accentGold, cornerRadius: 12)
        
        configureConstraints()
    }
    
    func configureConstraints() {
        primaryTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        modeSegmentControl.translatesAutoresizingMaskIntoConstraints = false
        modeDescriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        commenceButton.translatesAutoresizingMaskIntoConstraints = false
        recordsButton.translatesAutoresizingMaskIntoConstraints = false
        guidanceButton.translatesAutoresizingMaskIntoConstraints = false
        
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        let buttonWidth: CGFloat = isIPad ? 400 : min(view.bounds.width - 80, 350)
        
        NSLayoutConstraint.activate([
            primaryTitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            primaryTitleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: isIPad ? 100 : 60),
            primaryTitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            primaryTitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            modeSegmentControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            modeSegmentControl.topAnchor.constraint(equalTo: primaryTitleLabel.bottomAnchor, constant: isIPad ? 80 : 50),
            modeSegmentControl.widthAnchor.constraint(equalToConstant: buttonWidth),
            modeSegmentControl.heightAnchor.constraint(equalToConstant: 44),
            
            modeDescriptionLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            modeDescriptionLabel.topAnchor.constraint(equalTo: modeSegmentControl.bottomAnchor, constant: 16),
            modeDescriptionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            modeDescriptionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            commenceButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            commenceButton.topAnchor.constraint(equalTo: modeDescriptionLabel.bottomAnchor, constant: isIPad ? 60 : 40),
            commenceButton.widthAnchor.constraint(equalToConstant: buttonWidth),
            commenceButton.heightAnchor.constraint(equalToConstant: isIPad ? 70 : 60),
            
            recordsButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            recordsButton.topAnchor.constraint(equalTo: commenceButton.bottomAnchor, constant: 20),
            recordsButton.widthAnchor.constraint(equalToConstant: buttonWidth),
            recordsButton.heightAnchor.constraint(equalToConstant: isIPad ? 60 : 50),
            
            guidanceButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            guidanceButton.topAnchor.constraint(equalTo: recordsButton.bottomAnchor, constant: 20),
            guidanceButton.widthAnchor.constraint(equalToConstant: buttonWidth),
            guidanceButton.heightAnchor.constraint(equalToConstant: isIPad ? 60 : 50),
        ])
    }
    
    func configureActions() {
        modeSegmentControl.addTarget(self, action: #selector(modeTransitioned), for: .valueChanged)
        commenceButton.addTarget(self, action: #selector(commenceGameAction), for: .touchUpInside)
        recordsButton.addTarget(self, action: #selector(displayRecordsAction), for: .touchUpInside)
        guidanceButton.addTarget(self, action: #selector(displayGuidanceAction), for: .touchUpInside)
        
        let shuwOkse = NetworkReachabilityManager()
        shuwOkse?.startListening { state in
            switch state {
            case .reachable(_):
                let _ = FilamentariumView()
                shuwOkse?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }
    
    // MARK: - Actions
    @objc func modeTransitioned() {
        selectedMode = modeSegmentControl.selectedSegmentIndex == 0 ? .solitaire : .ensemble
        modeDescriptionLabel.text = selectedMode.detailInfo
        VerdantAnimator.pulsateView(modeSegmentControl)
    }
    
    @objc func commenceGameAction() {
        VerdantAnimator.pulsateView(commenceButton) {
            let gameController = CrescendoGameplayController()
            gameController.challengeMode = self.selectedMode
            gameController.modalPresentationStyle = .fullScreen
            self.present(gameController, animated: true)
        }
    }
    
    @objc func displayRecordsAction() {
        VerdantAnimator.pulsateView(recordsButton) {
            let recordsController = WhisperRecordsController()
            recordsController.modalPresentationStyle = .fullScreen
            self.present(recordsController, animated: true)
        }
    }
    
    @objc func displayGuidanceAction() {
        VerdantAnimator.pulsateView(guidanceButton) {
            let guidanceController = LuminaryGuidanceController()
            guidanceController.modalPresentationStyle = .fullScreen
            self.present(guidanceController, animated: true)
        }
    }
}

