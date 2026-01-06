//
//  TextToSpeechViewController.swift
//  GuidingEyes
//
//  Created by pritam on 2026-01-05.
//

import Foundation

import UIKit
import AVFoundation

class TextToSpeechViewController: UIViewController {
    
    // MARK: - Properties
    private let speechSynthesizer = AVSpeechSynthesizer()
    
    // MARK: - UI Components
    private let instructionLabel: UILabel = {
        let label = UILabel()
        label.text = "Enter text below and tap Speak"
        label.font = .systemFont(ofSize: 20, weight: .medium)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let textView: UITextView = {
        let textView = UITextView()
        textView.font = .systemFont(ofSize: 22)
        textView.layer.borderWidth = 2
        textView.layer.borderColor = UIColor.systemGray4.cgColor
        textView.layer.cornerRadius = 12
        textView.textContainerInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()
    
    private lazy var speakButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Speak"
        config.image = UIImage(systemName: "speaker.wave.3.fill")
        config.imagePlacement = .leading
        config.imagePadding = 12
        config.baseBackgroundColor = .systemBlue
        config.baseForegroundColor = .white
        config.cornerStyle = .large
        
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = .systemFont(ofSize: 24, weight: .semibold)
            return outgoing
        }
        
        let button = UIButton(configuration: config)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(speakButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var stopButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Stop"
        config.image = UIImage(systemName: "stop.fill")
        config.imagePlacement = .leading
        config.imagePadding = 12
        config.baseBackgroundColor = .systemRed
        config.baseForegroundColor = .white
        config.cornerStyle = .large
        
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = .systemFont(ofSize: 24, weight: .semibold)
            return outgoing
        }
        
        let button = UIButton(configuration: config)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(stopButtonTapped), for: .touchUpInside)
        button.isEnabled = false
        return button
    }()
    
    private let speedLabel: UILabel = {
        let label = UILabel()
        label.text = "Speech Speed"
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var speedSlider: UISlider = {
        let slider = UISlider()
        slider.minimumValue = 0.3
        slider.maximumValue = 0.7
        slider.value = 0.5
        slider.translatesAutoresizingMaskIntoConstraints = false
        slider.addTarget(self, action: #selector(speedChanged), for: .valueChanged)
        return slider
    }()
    
    private let speedValueLabel: UILabel = {
        let label = UILabel()
        label.text = "Normal"
        label.font = .systemFont(ofSize: 16)
        label.textColor = .systemGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        speechSynthesizer.delegate = self
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        title = "Text to Speech"
        view.backgroundColor = .systemBackground
        
        // Add tap gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
        
        // Add subviews
        view.addSubview(instructionLabel)
        view.addSubview(textView)
        view.addSubview(speedLabel)
        view.addSubview(speedSlider)
        view.addSubview(speedValueLabel)
        view.addSubview(speakButton)
        view.addSubview(stopButton)
        
        // Layout
        NSLayoutConstraint.activate([
            // Instruction Label
            instructionLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            instructionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            instructionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Text View
            textView.topAnchor.constraint(equalTo: instructionLabel.bottomAnchor, constant: 20),
            textView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            textView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            textView.heightAnchor.constraint(equalToConstant: 200),
            
            // Speed Label
            speedLabel.topAnchor.constraint(equalTo: textView.bottomAnchor, constant: 30),
            speedLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            
            // Speed Value Label
            speedValueLabel.centerYAnchor.constraint(equalTo: speedLabel.centerYAnchor),
            speedValueLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Speed Slider
            speedSlider.topAnchor.constraint(equalTo: speedLabel.bottomAnchor, constant: 12),
            speedSlider.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            speedSlider.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Speak Button
            speakButton.topAnchor.constraint(equalTo: speedSlider.bottomAnchor, constant: 40),
            speakButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            speakButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            speakButton.heightAnchor.constraint(equalToConstant: 70),
            
            // Stop Button
            stopButton.topAnchor.constraint(equalTo: speakButton.bottomAnchor, constant: 16),
            stopButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            stopButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            stopButton.heightAnchor.constraint(equalToConstant: 70),
        ])
    }
    
    // MARK: - Actions
    @objc private func speakButtonTapped() {
        guard let text = textView.text, !text.isEmpty else {
            showAlert(message: "Please enter some text to speak")
            return
        }
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = speedSlider.value
        
        speechSynthesizer.speak(utterance)
        
        speakButton.isEnabled = false
        stopButton.isEnabled = true
    }
    
    @objc private func stopButtonTapped() {
        speechSynthesizer.stopSpeaking(at: .immediate)
        speakButton.isEnabled = true
        stopButton.isEnabled = false
    }
    
    @objc private func speedChanged() {
        let speed = speedSlider.value
        if speed < 0.4 {
            speedValueLabel.text = "Slow"
        } else if speed > 0.6 {
            speedValueLabel.text = "Fast"
        } else {
            speedValueLabel.text = "Normal"
        }
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Notice", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - AVSpeechSynthesizerDelegate
extension TextToSpeechViewController: AVSpeechSynthesizerDelegate {
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        speakButton.isEnabled = true
        stopButton.isEnabled = false
    }
}
