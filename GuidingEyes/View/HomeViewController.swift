//
//  HomeViewController.swift
//  GuidingEyes
//
//  Created by pritam on 2026-01-05.
//

import Foundation
import UIKit

class HomeViewController: UIViewController {
    
    // MARK: - UI Components
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Guiding Eyes"
        label.font = .systemFont(ofSize: 25, weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Tools to help you see better"
        label.font = .systemFont(ofSize: 18, weight: .regular)
        label.textColor = .systemGray
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var textToSpeechButton: UIButton = {
        let button = createAccessibilityButton(
            title: "Text to Speech",
            icon: "speaker.wave.3.fill",
            backgroundColor: .systemBlue
        )
        button.addTarget(self, action: #selector(textToSpeechTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var magnifierButton: UIButton = {
        let button = createAccessibilityButton(
            title: "Magnifier",
            icon: "magnifyingglass",
            backgroundColor: .systemGreen
        )
        button.addTarget(self, action: #selector(magnifierTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var askHelpButton: UIButton = {
        let button = createAccessibilityButton(
            title: "Ask for Help",
            icon: "questionmark.circle.fill",
            backgroundColor: .systemOrange
        )
        button.addTarget(self, action: #selector(askHelpTapped), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        view.backgroundColor = .systemBackground
        navigationItem.title = "Home"
        
        // Add subviews
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(textToSpeechButton)
        view.addSubview(magnifierButton)
        view.addSubview(askHelpButton)
        
        // Layout
        NSLayoutConstraint.activate([
            // Title
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Subtitle
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Text to Speech Button
            textToSpeechButton.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 60),
            textToSpeechButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            textToSpeechButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            textToSpeechButton.heightAnchor.constraint(equalToConstant: 100),
            
            // Magnifier Button
            magnifierButton.topAnchor.constraint(equalTo: textToSpeechButton.bottomAnchor, constant: 20),
            magnifierButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            magnifierButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            magnifierButton.heightAnchor.constraint(equalToConstant: 100),
            
            // Ask Help Button
            askHelpButton.topAnchor.constraint(equalTo: magnifierButton.bottomAnchor, constant: 20),
            askHelpButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            askHelpButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            askHelpButton.heightAnchor.constraint(equalToConstant: 100),
        ])
    }
    
    // MARK: - Helper Method to Create Buttons
    private func createAccessibilityButton(title: String, icon: String, backgroundColor: UIColor) -> UIButton {
        var config = UIButton.Configuration.filled()
        config.title = title
        config.image = UIImage(systemName: icon)
        config.imagePlacement = .leading
        config.imagePadding = 12
        config.baseBackgroundColor = backgroundColor
        config.baseForegroundColor = .white
        config.cornerStyle = .large
        
        // Make text larger for accessibility
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = .systemFont(ofSize: 24, weight: .semibold)
            return outgoing
        }
        
        let button = UIButton(configuration: config)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }
    
    // MARK: - Button Actions
    @objc private func textToSpeechTapped() {
        let textToSpeechVC = TextToSpeechViewController()
        navigationController?.pushViewController(textToSpeechVC, animated: true)
    }
    
    @objc private func magnifierTapped() {
        let magnifierVC = MagnifierViewController()
        navigationController?.pushViewController(magnifierVC, animated: true)
    }
    
    @objc private func askHelpTapped() {
        print("Ask for Help tapped")
        // We'll implement this later with Firebase
    }
}
