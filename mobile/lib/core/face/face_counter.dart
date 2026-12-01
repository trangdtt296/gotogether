/// Đếm khuôn mặt trên ảnh (QĐ-68: chỉ đếm trên app).
///
/// Cài đặt bằng Google ML Kit (google_mlkit_face_detection) khi làm APP-18.
abstract interface class FaceCounter {
  Future<int> countFaces(String imagePath);
}
