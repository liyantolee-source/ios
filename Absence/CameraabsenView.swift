import UIKit
import Vision

class FaceValidator {

    static func validate(image: UIImage,
                         completion: @escaping (Bool, String) -> Void) {

        guard let cgImage = image.cgImage else {
            completion(false, "Gagal membaca gambar.")
            return
        }

        let request = VNDetectFaceRectanglesRequest { request, error in

            guard let faces = request.results as? [VNFaceObservation] else {
                DispatchQueue.main.async {
                    completion(false, "Wajah tidak ditemukan.")
                }
                return
            }

            if faces.count == 0 {
                DispatchQueue.main.async {
                    completion(false, "Wajah tidak ditemukan.")
                }
                return
            }

            if faces.count > 1 {
                DispatchQueue.main.async {
                    completion(false, "Hanya boleh ada satu wajah.")
                }
                return
            }

            let face = faces[0]

            let rect = face.boundingBox

            let centerX = rect.midX
            let centerY = rect.midY

            let tolerance: CGFloat = 0.18

            if abs(centerX - 0.5) > tolerance ||
               abs(centerY - 0.5) > tolerance {

                DispatchQueue.main.async {
                    completion(false, "Posisikan wajah di tengah kamera.")
                }
                return
            }

            if rect.height < 0.25 {

                DispatchQueue.main.async {
                    completion(false, "Dekatkan wajah ke kamera.")
                }
                return
            }

            DispatchQueue.main.async {
                completion(true, "")
            }
        }

        DispatchQueue.global().async {

            let handler = VNImageRequestHandler(cgImage: cgImage)

            do {
                try handler.perform([request])
            } catch {
                DispatchQueue.main.async {
                    completion(false, "Gagal mendeteksi wajah.")
                }
            }

        }

    }

}
