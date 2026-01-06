//
//  MagnifierViewController.swift
//  GuidingEyes
//
//  Created by pritam on 2026-01-05.
//

import Foundation
import UIKit
import AVFoundation

class MagnifierViewController: UIViewController {
    
    // MARK: - Properties
    private var captureSession: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var currentZoomFactor: CGFloat = 1.0
    
    // MARK: - UI Components
    private let instructionLabel: UILabel = {
        let label = UILabel()
        label.text = "Use pinch to zoom or slider below"
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.textAlignment = .center
        label.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let cameraView: UIView = {
        let view = UIView()
        view.backgroundColor = .black
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let zoomLabel: UILabel = {
        let label = UILabel()
        label.text = "1.0x"
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.textAlignment = .center
        label.textColor = .white
        label.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        label.layer.cornerRadius = 8
        label.clipsToBounds = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var zoomSlider: UISlider = {
        let slider = UISlider()
        slider.minimumValue = 1.0
        slider.maximumValue = 5.0
        slider.value = 1.0
        slider.translatesAutoresizingMaskIntoConstraints = false
        slider.addTarget(self, action: #selector(zoomSliderChanged), for: .valueChanged)
        return slider
    }()
    
    private let minZoomLabel: UILabel = {
        let label = UILabel()
        label.text = "1x"
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let maxZoomLabel: UILabel = {
        let label = UILabel()
        label.text = "5x"
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var flashButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.image = UIImage(systemName: "bolt.slash.fill")
        config.baseBackgroundColor = UIColor.black.withAlphaComponent(0.6)
        config.baseForegroundColor = .white
        config.cornerStyle = .capsule
        
        let button = UIButton(configuration: config)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(toggleFlash), for: .touchUpInside)
        return button
    }()
    
    private var isFlashOn = false
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        checkCameraPermission()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopCamera()
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        title = "Magnifier"
        view.backgroundColor = .black
        
        // Add subviews
        view.addSubview(cameraView)
        view.addSubview(instructionLabel)
        view.addSubview(zoomLabel)
        view.addSubview(minZoomLabel)
        view.addSubview(zoomSlider)
        view.addSubview(maxZoomLabel)
        view.addSubview(flashButton)
        
        // Add pinch gesture for zoom
        let pinchGesture = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch))
        cameraView.addGestureRecognizer(pinchGesture)
        
        // Layout
        NSLayoutConstraint.activate([
            // Camera View
            cameraView.topAnchor.constraint(equalTo: view.topAnchor),
            cameraView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            cameraView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            cameraView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Instruction Label
            instructionLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            instructionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            instructionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            instructionLabel.heightAnchor.constraint(equalToConstant: 50),
            
            // Zoom Label
            zoomLabel.topAnchor.constraint(equalTo: instructionLabel.bottomAnchor, constant: 20),
            zoomLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            zoomLabel.widthAnchor.constraint(equalToConstant: 80),
            zoomLabel.heightAnchor.constraint(equalToConstant: 40),
            
            // Flash Button
            flashButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            flashButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            flashButton.widthAnchor.constraint(equalToConstant: 50),
            flashButton.heightAnchor.constraint(equalToConstant: 50),
            
            // Min Zoom Label
            minZoomLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            minZoomLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            
            // Zoom Slider
            zoomSlider.leadingAnchor.constraint(equalTo: minZoomLabel.trailingAnchor, constant: 12),
            zoomSlider.trailingAnchor.constraint(equalTo: maxZoomLabel.leadingAnchor, constant: -12),
            zoomSlider.centerYAnchor.constraint(equalTo: minZoomLabel.centerYAnchor),
            
            // Max Zoom Label
            maxZoomLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            maxZoomLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
        ])
    }
    
    // MARK: - Camera Setup
    private func checkCameraPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            setupCamera()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted {
                    DispatchQueue.main.async {
                        self?.setupCamera()
                    }
                } else {
                    DispatchQueue.main.async {
                        self?.showPermissionAlert()
                    }
                }
            }
        case .denied, .restricted:
            showPermissionAlert()
        @unknown default:
            break
        }
    }
    
    private func setupCamera() {
        captureSession = AVCaptureSession()
        guard let captureSession = captureSession else { return }
        
        captureSession.beginConfiguration()
        captureSession.sessionPreset = .photo
        
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            showAlert(message: "Camera not available")
            return
        }
        
        do {
            let input = try AVCaptureDeviceInput(device: camera)
            if captureSession.canAddInput(input) {
                captureSession.addInput(input)
            }
            
            captureSession.commitConfiguration()
            
            // Setup preview layer
            previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
            previewLayer?.videoGravity = .resizeAspectFill
            previewLayer?.frame = cameraView.bounds
            
            if let previewLayer = previewLayer {
                cameraView.layer.addSublayer(previewLayer)
            }
            
            // Start camera on background thread
            DispatchQueue.global(qos: .userInitiated).async {
                captureSession.startRunning()
            }
            
        } catch {
            showAlert(message: "Failed to setup camera: \(error.localizedDescription)")
        }
    }
    
    private func stopCamera() {
        captureSession?.stopRunning()
        if isFlashOn {
            toggleFlashLight(on: false)
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = cameraView.bounds
    }
    
    // MARK: - Zoom Functions
    @objc private func zoomSliderChanged() {
        let zoomFactor = CGFloat(zoomSlider.value)
        applyZoom(factor: zoomFactor)
    }
    
    @objc private func handlePinch(_ gesture: UIPinchGestureRecognizer) {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else { return }
        
        if gesture.state == .changed {
            let maxZoom = min(device.activeFormat.videoMaxZoomFactor, 5.0)
            let pinchZoom = currentZoomFactor * gesture.scale
            let newZoom = max(1.0, min(pinchZoom, maxZoom))
            
            applyZoom(factor: newZoom)
            zoomSlider.value = Float(newZoom)
        } else if gesture.state == .ended {
            currentZoomFactor = CGFloat(zoomSlider.value)
        }
    }
    
    private func applyZoom(factor: CGFloat) {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else { return }
        
        do {
            try device.lockForConfiguration()
            device.videoZoomFactor = factor
            device.unlockForConfiguration()
            
            zoomLabel.text = String(format: "%.1fx", factor)
        } catch {
            print("Error zooming: \(error)")
        }
    }
    
    // MARK: - Flash Toggle
    @objc private func toggleFlash() {
        isFlashOn.toggle()
        toggleFlashLight(on: isFlashOn)
        
        var config = flashButton.configuration
        config?.image = UIImage(systemName: isFlashOn ? "bolt.fill" : "bolt.slash.fill")
        flashButton.configuration = config
    }
    
    private func toggleFlashLight(on: Bool) {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              device.hasTorch else { return }
        
        do {
            try device.lockForConfiguration()
            device.torchMode = on ? .on : .off
            device.unlockForConfiguration()
        } catch {
            print("Flash error: \(error)")
        }
    }
    
    // MARK: - Alerts
    private func showPermissionAlert() {
        let alert = UIAlertController(
            title: "Camera Access Required",
            message: "Please enable camera access in Settings to use the magnifier",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(settingsURL)
            }
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Notice", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
