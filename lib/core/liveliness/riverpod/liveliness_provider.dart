import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:swipe/config/route/app_router.dart';

final captureProvider = StateNotifierProvider<CaptureNotifier, CaptureState>(
  (_) => CaptureNotifier(),
);

class CaptureState {
  final List<XFile>? capturedFaces;
  final CameraController? cameraController;

  CaptureState({this.capturedFaces, this.cameraController});

  CaptureState copyWith(
      {List<XFile>? capturedFaces, CameraController? cameraController}) {
    return CaptureState(
        capturedFaces: capturedFaces ?? this.capturedFaces,
        cameraController: cameraController ?? this.cameraController);
  }
}

class CaptureNotifier extends StateNotifier<CaptureState> {
  CaptureNotifier() : super(CaptureState());

  void updateState(Map<String, dynamic> data) {
    state = state.copyWith(
      cameraController: data['controller'] ?? state.cameraController,
    );
  }

  Future<void> capturePhoto() async {
    final cameraController = state.cameraController;
    if (cameraController == null) return;
    final XFile image = await cameraController.takePicture();
    List<XFile> capturedFiles = List.from(state.capturedFaces ?? []);
    capturedFiles.add(image);
    state = state.copyWith(capturedFaces: capturedFiles);
    await uploadCapturedFaces();
  }

  Future<void> uploadCapturedFaces() async {
    if (state.capturedFaces == null || state.capturedFaces!.isEmpty) return;

    final uri = Uri.parse("https://your-api-endpoint.com/upload");

    for (final file in state.capturedFaces!) {
      final request = http.MultipartRequest("POST", uri);
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
        ),
      );

      final response = await request.send();
      if (response.statusCode != 200) {
        // Handle upload error if needed
      }
    }
  }

  void retakeCapture() {
    Get.offNamed(Routes.faceVerificationScreen);
    Future.microtask(() {
      state = state.copyWith(capturedFaces: []);
    });
  }
}
