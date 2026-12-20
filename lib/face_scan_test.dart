import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/logger_service.dart';

class FaceScanTest extends StatefulWidget {
  const FaceScanTest({super.key});

  @override
  State<FaceScanTest> createState() => _FaceScanTestState();
}

class _FaceScanTestState extends State<FaceScanTest> {
  void startFaceScan() async {
    // Implement face scan logic here

    await FaceLiveness.show(context, onResult: (res) {
      if (res.status == LivenessResultStatus.success) {
        log.d('Liveness OK, file: ${res.capturedImage?.path}');
      } else {
        log.d('Liveness Failed');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SwipeButton(
            width: 200,
            text: "FaceScan",
            loading: false,
            textColor: ThemeColors.textWhiteColor,
            onClick: () {
              startFaceScan();
            },
          ),
        ],
      ),
    );
  }
}

/// Configuration class for liveness detection
class LivenessConfig {
  final String title;
  final int timeoutSeconds;
  final List<LivenessGesture> requiredGestures;
  final Color primaryColor;
  final Color successColor;
  final Color errorColor;
  final bool showInstructions;
  final bool showTimer;

  const LivenessConfig({
    this.title = 'Liveness Verification',
    this.timeoutSeconds = 30,
    this.requiredGestures = const [
      LivenessGesture.mouthOpen,
      LivenessGesture.headShake,
      LivenessGesture.blink,
    ],
    this.primaryColor = const Color(0xFF2196F3),
    this.successColor = const Color(0xFF4CAF50),
    this.errorColor = const Color(0xFFF44336),
    this.showInstructions = true,
    this.showTimer = true,
  });
}

/// Enum for liveness result status
enum LivenessResultStatus { success, failed, timeout, cancelled }

/// Enum for different liveness gestures
enum LivenessGesture { blink, mouthOpen, headShake, smile, turnLeft, turnRight }

/// Extension to get gesture properties
extension LivenessGestureExtension on LivenessGesture {
  String get displayName {
    switch (this) {
      case LivenessGesture.blink:
        return 'Blink Eyes';
      case LivenessGesture.mouthOpen:
        return 'Open Mouth';
      case LivenessGesture.headShake:
        return 'Shake Head';
      case LivenessGesture.smile:
        return 'Smile';
      case LivenessGesture.turnLeft:
        return 'Turn Left';
      case LivenessGesture.turnRight:
        return 'Turn Right';
    }
  }

  String get instruction {
    switch (this) {
      case LivenessGesture.blink:
        return 'Blink your eyes clearly several times';
      case LivenessGesture.mouthOpen:
        return 'Open your mouth wide and hold for 2 seconds';
      case LivenessGesture.headShake:
        return 'Slowly shake your head left and right';
      case LivenessGesture.smile:
        return 'Smile widely and hold for 2 seconds';
      case LivenessGesture.turnLeft:
        return 'Turn your head to the left and hold';
      case LivenessGesture.turnRight:
        return 'Turn your head to the right and hold';
    }
  }

  IconData get icon {
    switch (this) {
      case LivenessGesture.blink:
        return Icons.visibility;
      case LivenessGesture.mouthOpen:
        return Icons.record_voice_over;
      case LivenessGesture.headShake:
        return Icons.swap_horiz;
      case LivenessGesture.smile:
        return Icons.sentiment_very_satisfied;
      case LivenessGesture.turnLeft:
        return Icons.keyboard_arrow_left;
      case LivenessGesture.turnRight:
        return Icons.keyboard_arrow_right;
    }
  }
}

/// Result class for liveness detection
class LivenessResult {
  final LivenessResultStatus status;
  final String message;
  final File? capturedImage;
  final List<LivenessGesture> completedGestures;
  final double confidence;
  final Duration duration;

  const LivenessResult({
    required this.status,
    required this.message,
    this.capturedImage,
    required this.completedGestures,
    required this.confidence,
    required this.duration,
  });

  bool get success => status == LivenessResultStatus.success;
}

/// Standalone Liveness Detection Page
class FaceLiveness extends StatefulWidget {
  final LivenessConfig config;
  final Function(LivenessResult) onResult;
  final VoidCallback? onCancel;

  const FaceLiveness({
    super.key,
    required this.onResult,
    this.config = const LivenessConfig(),
    this.onCancel,
  });

  static Future<LivenessResult?> show(
    BuildContext context, {
    LivenessConfig config = const LivenessConfig(),
    Function(LivenessResult)? onResult,
  }) async {
    return await Navigator.of(context).push<LivenessResult>(
      MaterialPageRoute(
        builder: (context) => FaceLiveness(
          config: config,
          onResult: onResult ?? (result) => Navigator.of(context).pop(result),
          onCancel: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  @override
  State<FaceLiveness> createState() => _FaceLivenessState();
}

class _FaceLivenessState extends State<FaceLiveness> {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;

  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableContours: false,
      enableLandmarks: true,
      enableClassification: true,
      enableTracking: true,
    ),
  );

  int _currentGestureIndex = 0;
  final Set<LivenessGesture> _completedGestures = {};
  int _timeRemaining = 30;
  Timer? _timer;
  Timer? _detectionTimer;
  DateTime? _startTime;
  String _errorMessage = '';

  LivenessGesture? _currentStep;
  bool _isWaitingToStart = true;
  bool _isInFinalCapture = false;
  bool _isFacingCamera = false;
  int _facingCameraFrames = 0;

  double? _previousLeftEyeOpenProbability;
  double? _previousRightEyeOpenProbability;
  double? _previousHeadEulerAngleY;
  int _blinkCount = 0;
  int _mouthOpenFrames = 0;
  int _headShakeFrames = 0;
  int _smileFrames = 0;

  bool _blinkDetected = false;
  bool _mouthOpenDetected = false;
  bool _headShakeDetected = false;
  bool _smileDetected = false;
  bool _turnLeftDetected = false;
  bool _turnRightDetected = false;

  File? _capturedImage;

  @override
  void initState() {
    super.initState();
    _timeRemaining = widget.config.timeoutSeconds;
    _startTime = DateTime.now();

    _initializeCamera();
    _startTimer();

    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isWaitingToStart = false;
          if (widget.config.requiredGestures.isNotEmpty) {
            _currentStep = widget.config.requiredGestures[0];
          }
        });
        _startLivenessDetection();
      }
    });
  }

  @override
  void dispose() {
    _cleanup();
    super.dispose();
  }

  void _cleanup() {
    _timer?.cancel();
    _detectionTimer?.cancel();
    _cameraController?.dispose();
    _faceDetector.close();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _showError('Camera not available');
        return;
      }

      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      _showError('Failed to initialize camera: $e');
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeRemaining > 0) {
        setState(() {
          _timeRemaining--;
        });
      } else {
        _onTimeout();
      }
    });
  }

  void _startLivenessDetection() {
    _detectionTimer =
        Timer.periodic(const Duration(milliseconds: 100), (timer) async {
      if (!mounted ||
          _isProcessing ||
          _isWaitingToStart ||
          !_isCameraInitialized) {
        return;
      }

      await _detectFaceGestures();
    });
  }

  Future<void> _detectFaceGestures() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      final image = await _cameraController!.takePicture();
      _capturedImage = File(image.path);
      final inputImage = InputImage.fromFilePath(image.path);
      final faces = await _faceDetector.processImage(inputImage);

      if (faces.isNotEmpty) {
        final face = faces.first;
        _processFaceData(face);
      }
    } catch (e) {
      log.d('Face detection error: $e');
    }
  }

  void _processFaceData(Face face) {
    final currentGesture = _currentStep;
    if (currentGesture == null) return;

    switch (currentGesture) {
      case LivenessGesture.blink:
        _detectBlink(face);
        break;
      case LivenessGesture.mouthOpen:
        _detectMouthOpen(face);
        break;
      case LivenessGesture.headShake:
        _detectHeadShake(face);
        break;
      case LivenessGesture.smile:
        _detectSmile(face);
        break;
      case LivenessGesture.turnLeft:
        _detectTurnLeft(face);
        break;
      case LivenessGesture.turnRight:
        _detectTurnRight(face);
        break;
    }

    if (_isInFinalCapture) {
      _detectFacingCamera(face);
    }
  }

  void _detectBlink(Face face) {
    final leftEyeOpen = face.leftEyeOpenProbability;
    final rightEyeOpen = face.rightEyeOpenProbability;

    if (leftEyeOpen != null && rightEyeOpen != null) {
      if (_previousLeftEyeOpenProbability != null &&
          _previousRightEyeOpenProbability != null) {
        if (_previousLeftEyeOpenProbability! > 0.8 &&
            _previousRightEyeOpenProbability! > 0.8 &&
            leftEyeOpen < 0.3 &&
            rightEyeOpen < 0.3) {
          _blinkCount++;
        }

        if (_blinkCount >= 2 && !_blinkDetected) {
          _blinkDetected = true;
          _onGestureDetected(LivenessGesture.blink);
        }
      }

      _previousLeftEyeOpenProbability = leftEyeOpen;
      _previousRightEyeOpenProbability = rightEyeOpen;
    }
  }

  void _detectMouthOpen(Face face) {
    final landmarks = face.landmarks;
    if (landmarks.isNotEmpty) {
      _mouthOpenFrames++;

      if (_mouthOpenFrames >= 20 && !_mouthOpenDetected) {
        _mouthOpenDetected = true;
        _onGestureDetected(LivenessGesture.mouthOpen);
      }
    }
  }

  void _detectHeadShake(Face face) {
    final headEulerAngleY = face.headEulerAngleY;

    if (headEulerAngleY != null) {
      if (_previousHeadEulerAngleY != null) {
        final angleDiff = (headEulerAngleY - _previousHeadEulerAngleY!).abs();

        if (angleDiff > 5.0) {
          _headShakeFrames++;
        }

        if (_headShakeFrames >= 10 && !_headShakeDetected) {
          _headShakeDetected = true;
          _onGestureDetected(LivenessGesture.headShake);
        }
      }

      _previousHeadEulerAngleY = headEulerAngleY;
    }
  }

  void _detectSmile(Face face) {
    final smilingProbability = face.smilingProbability;

    if (smilingProbability != null && smilingProbability > 0.7) {
      _smileFrames++;

      if (_smileFrames >= 20 && !_smileDetected) {
        _smileDetected = true;
        _onGestureDetected(LivenessGesture.smile);
      }
    } else {
      _smileFrames = 0;
    }
  }

  void _detectTurnLeft(Face face) {
    final headEulerAngleY = face.headEulerAngleY;

    if (headEulerAngleY != null &&
        headEulerAngleY > 15.0 &&
        !_turnLeftDetected) {
      _turnLeftDetected = true;
      _onGestureDetected(LivenessGesture.turnLeft);
    }
  }

  void _detectTurnRight(Face face) {
    final headEulerAngleY = face.headEulerAngleY;

    if (headEulerAngleY != null &&
        headEulerAngleY < -15.0 &&
        !_turnRightDetected) {
      _turnRightDetected = true;
      _onGestureDetected(LivenessGesture.turnRight);
    }
  }

  void _detectFacingCamera(Face face) {
    final headEulerAngleY = face.headEulerAngleY;

    if (headEulerAngleY != null &&
        (headEulerAngleY < 5.0 && headEulerAngleY > -5.0)) {
      _facingCameraFrames++;

      if (_facingCameraFrames >= 20 && !_isFacingCamera) {
        _isFacingCamera = true;
        _onFinalCapture();
      }
    } else {
      _facingCameraFrames = 0;
    }
  }

  void _onGestureDetected(LivenessGesture gesture) {
    if (_completedGestures.contains(gesture)) return;

    setState(() {
      _completedGestures.add(gesture);
      if (_currentGestureIndex < widget.config.requiredGestures.length - 1) {
        _currentGestureIndex++;
        _currentStep = widget.config.requiredGestures[_currentGestureIndex];
        _resetGestureDetectionState();
        _resetTimer();
      } else {
        _currentStep = null;
        _isInFinalCapture = true;
      }
    });

    if (_completedGestures.length == widget.config.requiredGestures.length) {
      _onSuccess();
    }
  }

  void _resetGestureDetectionState() {
    _blinkCount = 0;
    _mouthOpenFrames = 0;
    _headShakeFrames = 0;
    _smileFrames = 0;
    _blinkDetected = false;
    _mouthOpenDetected = false;
    _headShakeDetected = false;
    _smileDetected = false;
    _turnLeftDetected = false;
    _turnRightDetected = false;
  }

  void _onSuccess() {
    _isProcessing = true;
    _timer?.cancel();
    _detectionTimer?.cancel();

    final result = LivenessResult(
      status: LivenessResultStatus.success,
      message: 'Liveness verification successful',
      capturedImage: _capturedImage,
      completedGestures: _completedGestures.toList(),
      confidence: 0.95,
      duration: DateTime.now().difference(_startTime!),
    );

    widget.onResult(result);

    if (mounted) {
      Navigator.of(context).pop(result);
    }
  }

  void _onTimeout() {
    _timer?.cancel();
    _detectionTimer?.cancel();

    final result = LivenessResult(
      status: LivenessResultStatus.timeout,
      message: 'Verification timed out',
      capturedImage: _capturedImage,
      completedGestures: _completedGestures.toList(),
      confidence: 0.0,
      duration: DateTime.now().difference(_startTime!),
    );

    widget.onResult(result);

    if (mounted) {
      Navigator.of(context).pop(result);
    }
  }

  void _onFailure(String errorMessage) {
    _timer?.cancel();
    _detectionTimer?.cancel();

    final result = LivenessResult(
      status: LivenessResultStatus.failed,
      message: errorMessage,
      capturedImage: null,
      completedGestures: _completedGestures.toList(),
      confidence: 0.0,
      duration: DateTime.now().difference(_startTime!),
    );

    widget.onResult(result);

    if (mounted) {
      Navigator.of(context).pop(result);
    }
  }

  void _onCancel() {
    _timer?.cancel();
    _detectionTimer?.cancel();

    final result = LivenessResult(
      status: LivenessResultStatus.cancelled,
      message: 'Verification cancelled by user',
      capturedImage: null,
      completedGestures: _completedGestures.toList(),
      confidence: 0.0,
      duration: DateTime.now().difference(_startTime!),
    );

    widget.onResult(result);

    if (mounted) {
      Navigator.of(context).pop(result);
    }
  }

  void _resetTimer() {
    _timer?.cancel();

    setState(() {
      _timeRemaining = widget.config.timeoutSeconds;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeRemaining > 0) {
        setState(() {
          _timeRemaining--;
        });
      } else {
        _onTimeout();
      }
    });
  }

  void _showError(String message) {
    setState(() {
      _errorMessage = message;
    });

    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        _onFailure(message);
      }
    });
  }

  void _onFinalCapture() {
    _isProcessing = true;
    _timer?.cancel();
    _detectionTimer?.cancel();

    final result = LivenessResult(
      status: LivenessResultStatus.success,
      message: 'Liveness verification successful',
      capturedImage: _capturedImage,
      completedGestures: _completedGestures.toList(),
      confidence: 0.95,
      duration: DateTime.now().difference(_startTime!),
    );

    widget.onResult(result);

    if (mounted) {
      Navigator.of(context).pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: _onCancel,
        ),
        title: Text(
          widget.config.title,
          style: const TextStyle(color: Colors.black),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildCameraPreview(),
            const SizedBox(height: 24),
            _buildCurrentStepInstruction(),
            const SizedBox(height: 24),
            _buildTimerAndProgress(),
            if (_errorMessage.isNotEmpty) _buildErrorMessage(_errorMessage),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (!_isCameraInitialized) {
      return Container(
        height: 300,
        width: 300,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(300),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                widget.config.primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Initializing Camera...',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Verification will start automatically',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return Container(
      height: 300,
      width: 300,
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: ClipOval(
        child: OverflowBox(
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _cameraController!.value.previewSize!.height,
              height: _cameraController!.value.previewSize!.width,
              child: CameraPreview(_cameraController!),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStepInstruction() {
    if (_isWaitingToStart) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.orange[50],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.orange[200]!),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.hourglass_empty,
                size: 40,
                color: Colors.orange[700],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Preparing Verification',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.orange[800],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Liveness verification will begin in a few seconds...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.orange[700],
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (_currentStep == null &&
        _completedGestures.length == widget.config.requiredGestures.length) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: widget.config.successColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.config.successColor.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: widget.config.successColor.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                size: 40,
                color: widget.config.successColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Verification Successful!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: widget.config.successColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'All gestures have been successfully verified. Processing...',
              style: TextStyle(
                fontSize: 16,
                color: widget.config.successColor,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (_currentStep != null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: widget.config.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.config.primaryColor.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: widget.config.primaryColor.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _currentStep!.icon,
                size: 40,
                color: widget.config.primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _currentStep!.displayName,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: widget.config.primaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _currentStep!.instruction,
              style: TextStyle(
                fontSize: 16,
                color: widget.config.primaryColor,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (_isInFinalCapture) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: widget.config.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.config.primaryColor.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: widget.config.primaryColor.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.camera_front,
                size: 40,
                color: widget.config.primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Face the Camera',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: widget.config.primaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Please face the camera directly with a straight posture',
              style: TextStyle(
                fontSize: 16,
                color: widget.config.primaryColor,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildTimerAndProgress() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: _timeRemaining <= 10
                ? widget.config.errorColor.withValues(alpha: 0.1)
                : widget.config.successColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: _timeRemaining <= 10
                  ? widget.config.errorColor.withValues(alpha: 0.3)
                  : widget.config.successColor.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.timer,
                color: _timeRemaining <= 10
                    ? widget.config.errorColor
                    : widget.config.successColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '${_timeRemaining}s',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _timeRemaining <= 10
                      ? widget.config.errorColor
                      : widget.config.successColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorMessage(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.config.errorColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.config.errorColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: widget.config.errorColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: widget.config.errorColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
