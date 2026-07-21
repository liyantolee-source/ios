import SwiftUI
import AVFoundation
import Vision


struct CameraPickerfile: UIViewControllerRepresentable {
    var onImageCaptured: (Data) -> Void
    @Environment(\.presentationMode) var presentationMode

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            picker.sourceType = .camera
            picker.cameraDevice = .front // Mengunci ke kamera depan
            
             
            picker.showsCameraControls = true
        }
        
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: CameraPickerfile
        init(_ parent: CameraPickerfile) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                
                var finalImage = uiImage
                
                 
                if picker.cameraDevice == .front {
                    if let cgImage = uiImage.cgImage {
                         
                        finalImage = UIImage(cgImage: cgImage, scale: uiImage.scale, orientation: .leftMirrored)
                    }
                }

                 
                if let data = finalImage.jpegData(compressionQuality: 0.2) {
                    parent.onImageCaptured(data)
                }
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }

}



