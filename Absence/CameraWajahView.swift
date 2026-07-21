import SwiftUI
import AVFoundation
import Vision

struct CameraPicker: UIViewControllerRepresentable {
    var onImageCaptured: (Data) -> Void
    @Environment(\.presentationMode) var presentationMode
    
    
  

    func makeUIViewController(context: Context) -> FaceCameraViewController {
        let controller = FaceCameraViewController()
        controller.onImageCaptured = { data in
            self.onImageCaptured(data)
            self.presentationMode.wrappedValue.dismiss()
        }
        controller.onCancelPressed = {
            self.presentationMode.wrappedValue.dismiss()
        }
        return controller
    }

    func updateUIViewController(_ uiViewController: FaceCameraViewController, context: Context) {}
}

class FaceCameraViewController: UIViewController, AVCaptureVideoDataOutputSampleBufferDelegate, AVCapturePhotoCaptureDelegate {
    
    var onImageCaptured: ((Data) -> Void)?
    var onCancelPressed: (() -> Void)?
    
    private let captureSession = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let photoOutput = AVCapturePhotoOutput()
    private var previewLayer: AVCaptureVideoPreviewLayer!
    
    // Status Deteksi Wajah
    private var isFaceDetected = false {
        didSet {
            updateUIState()
        }
    }
    
    // --- UI COMPONENTS ---
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.text = "Mencari Wajah..."
        label.textColor = .white
        label.font = .systemFont(ofSize: 15, weight: .bold)
        label.textAlignment = .center
        label.numberOfLines = 0 // Mendukung multi-line agar Lat & Lon kelihatan
        label.lineBreakMode = .byWordWrapping
        label.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        label.layer.cornerRadius = 10
        label.clipsToBounds = true
        return label
    }()
    
    private let bottomBar: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        return view
    }()
    
    private let shutterButton: UIButton = {
        let button = UIButton(type: .custom)
        button.layer.cornerRadius = 37
        button.layer.borderWidth = 5
        button.backgroundColor = .gray // Terkunci di awal
        button.layer.borderColor = UIColor.white.cgColor
        button.isEnabled = false
        return button
    }()
    
    private let cancelButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Cancel", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .medium)
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupCamera()
        setupUI()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Posisikan preview kamera agar memenuhi layar
        previewLayer.frame = view.bounds
        
        // PERBAIKAN: Tinggi (height) dinaikkan menjadi 80 agar teks latitude/longitude di baris 2 tidak terpotong
        statusLabel.frame = CGRect(x: 20, y: view.safeAreaInsets.top + 50, width: view.bounds.width - 40, height: 80)
        
        bottomBar.frame = CGRect(x: 0, y: view.bounds.height - 150, width: view.bounds.width, height: 150)
        shutterButton.frame = CGRect(x: (bottomBar.bounds.width - 74) / 2, y: (bottomBar.bounds.height - 74) / 2 - 10, width: 74, height: 74)
        cancelButton.frame = CGRect(x: 20, y: (bottomBar.bounds.height - 40) / 2 - 10, width: 80, height: 40)
        
        // PERBAIKAN KUNCI: Paksa elemen UI kustom agar selalu berada di lapisan paling atas (di depan preview kamera)
        view.bringSubviewToFront(statusLabel)
        view.bringSubviewToFront(bottomBar)
    }

    private func setupCamera() {
        captureSession.sessionPreset = .photo
        
        // Pilih Kamera Depan
        guard let frontCamera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
              let input = try? AVCaptureDeviceInput(device: frontCamera) else {
            print("Gagal mengakses kamera depan")
            return
        }
        
        if captureSession.canAddInput(input) { captureSession.addInput(input) }
        
        // Output Real-time untuk Deteksi Wajah
        videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "videoQueue"))
        if captureSession.canAddOutput(videoOutput) { captureSession.addOutput(videoOutput) }
        
        // Output untuk Ambil Foto Final
        if captureSession.canAddOutput(photoOutput) { captureSession.addOutput(photoOutput) }
        
        // Setup Preview Layer
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        
        // Samakan orientasi video stream agar tegak
        if let connection = videoOutput.connection(with: .video) {
            connection.videoOrientation = .portrait
            if connection.isVideoMirroringSupported {
                connection.isVideoMirrored = true
            }
        }
        
        // Jalankan session kamera di background thread agar UI tidak lag
        DispatchQueue.global(qos: .userInitiated).async {
            self.captureSession.startRunning()
        }
    }
    
    private func setupUI() {
        // Masukkan komponen ke view
        view.addSubview(statusLabel)
        view.addSubview(bottomBar)
        bottomBar.addSubview(shutterButton)
        bottomBar.addSubview(cancelButton)
        
        shutterButton.addTarget(self, action: #selector(takePhoto), for: .touchUpInside)
        cancelButton.addTarget(self, action: #selector(cancel), for: .touchUpInside)
    }
    
    @objc private func takePhoto() {
        let settings = AVCapturePhotoSettings()
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
    
    @objc private func cancel() {
        captureSession.stopRunning()
        onCancelPressed?()
    }
    
    // --- UPDATE STATE TOMBOL & TEXT SECARA DINAMIS ---
    private func updateUIState() {
        DispatchQueue.main.async {
            if self.isFaceDetected {
               
                
                // Menampilkan teks multi-baris secara rapi
                self.statusLabel.text = "Wajah terdeteksi "
                self.statusLabel.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.8)
                
                self.shutterButton.isEnabled = true
                self.shutterButton.backgroundColor = .white
            } else {
                self.statusLabel.text = "Mencari Wajah..."
                self.statusLabel.backgroundColor = UIColor.black.withAlphaComponent(0.6)
                
                self.shutterButton.isEnabled = false
                self.shutterButton.backgroundColor = .gray
            }
        }
    }
    
    // --- LOOP DETEKSI WAJAH REAL-TIME (AVFOUNDATION + VISION) ---
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        let request = VNDetectFaceRectanglesRequest { [weak self] request, error in
            guard let self = self else { return }
            
            if let results = request.results as? [VNFaceObservation], !results.isEmpty {
                if !self.isFaceDetected { self.isFaceDetected = true }
            } else {
                if self.isFaceDetected { self.isFaceDetected = false }
            }
        }
        
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])
        try? handler.perform([request])
    }
    
    // --- MEMPROSES HASIL JEPRETAN ---
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        captureSession.stopRunning()
        
        guard error == nil, let imageData = photo.fileDataRepresentation() else { return }
        
        if let uiImage = UIImage(data: imageData), let cgImage = uiImage.cgImage {
            let mirroredImage = UIImage(cgImage: cgImage, scale: uiImage.scale, orientation: .leftMirrored)
            if let finalData = mirroredImage.jpegData(compressionQuality: 0.2) {
                onImageCaptured?(finalData)
            }
        } else {
            onImageCaptured?(imageData)
        }
    }
}
