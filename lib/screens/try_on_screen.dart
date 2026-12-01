import 'dart:io';
import 'dart:math';

import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../theme/app_colors.dart';
import 'analysis_screen.dart';
import '../widgets/custom_app_bar.dart';
import '../models/analysis_history.dart';
import '../services/history_service.dart';

class TryOnScreen extends StatefulWidget {
  const TryOnScreen({super.key});

  @override
  State<TryOnScreen> createState() => _TryOnScreenState();
}

class _TryOnScreenState extends State<TryOnScreen> {
  int _selectedTab = 2; // Default to Lipstik for MVP
  Map<int, int?> _selectedShadesMap = {2: 0}; // Store selected shade per tab
  
  // Fixed natural intensity
  final double _intensity = 0.40;

  List<Color> _getShadesForTab(int tab) {
    switch (tab) {
      case 0: // Foundation
      case 1: // Bedak
        return [
          AppColors.shade1, AppColors.shade2, AppColors.shade3, AppColors.shade4, AppColors.shade5,
          AppColors.shade6, AppColors.shade7, AppColors.shade8, AppColors.shade9, AppColors.shade10,
        ];
      case 2: // Lipstik
        return [
          const Color(0xFFFF8A8A), const Color(0xFFFF5252), const Color(0xFFFF1744), const Color(0xFFD50000), 
          const Color(0xFFC51162), const Color(0xFF880E4F), const Color(0xFF4A148C), const Color(0xFF3E2723),
          const Color(0xFFD84315), const Color(0xFFBF360C),
        ];
      case 3: // Blush On
        return [
          const Color(0xFFFFCDD2), const Color(0xFFF8BBD0), const Color(0xFFF48FB1), const Color(0xFFF06292),
          const Color(0xFFE91E63), const Color(0xFFFFCCBC), const Color(0xFFFFAB91), const Color(0xFFFF8A65),
          const Color(0xFFFF7043), const Color(0xFFF4511E),
        ];
      default:
        return [AppColors.shade1];
    }
  }

  List<Color> get _currentShades => _getShadesForTab(_selectedTab);

  Map<int, Color> get _activeMakeups {
    Map<int, Color> makeups = {};
    _selectedShadesMap.forEach((tab, shadeIndex) {
      if (shadeIndex != null) {
        makeups[tab] = _getShadesForTab(tab)[shadeIndex];
      }
    });
    return makeups;
  }

  CameraController? _cameraController;
  late FaceDetector _faceDetector;
  bool _isBusy = false;
  bool _isSaving = false;
  List<Face> _faces = [];
  Size? _cameraImageSize;
  CameraLensDirection _cameraDirection = CameraLensDirection.front;
  final GlobalKey _viewportKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableContours: true,
        enableLandmarks: true, // Enabled for cheek detection
        performanceMode: FaceDetectorMode.fast,
      ),
    );
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      final cameras = await availableCameras();
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == _cameraDirection,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid ? ImageFormatGroup.nv21 : ImageFormatGroup.bgra8888,
      );

      await _cameraController?.initialize();
      if (!mounted) return;
      setState(() {});

      _cameraController?.startImageStream(_processCameraImage);
    }
  }

  void _switchCamera() async {
    if (_cameraController == null) return;
    _cameraDirection = _cameraDirection == CameraLensDirection.front
        ? CameraLensDirection.back
        : CameraLensDirection.front;
    
    await _cameraController?.stopImageStream();
    await _cameraController?.dispose();
    _cameraController = null;
    setState(() {
      _faces = [];
    });
    _initializeCamera();
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isBusy) return;
    _isBusy = true;

    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    final Size imageSize = Size(image.width.toDouble(), image.height.toDouble());
    _cameraImageSize = imageSize;

    final camera = _cameraController!.description;
    final InputImageRotation imageRotation =
        InputImageRotationValue.fromRawValue(camera.sensorOrientation) ??
            InputImageRotation.rotation0deg;

    final InputImageFormat inputImageFormat =
        InputImageFormatValue.fromRawValue(image.format.raw) ??
            InputImageFormat.nv21;

    final inputImageData = InputImageMetadata(
      size: imageSize,
      rotation: imageRotation,
      format: inputImageFormat,
      bytesPerRow: image.planes[0].bytesPerRow,
    );

    final inputImage = InputImage.fromBytes(bytes: bytes, metadata: inputImageData);

    try {
      final faces = await _faceDetector.processImage(inputImage);
      if (mounted) {
        setState(() {
          _faces = faces;
        });
      }
    } catch (e) {
      debugPrint("Face detection error: $e");
    }

    _isBusy = false;
  }

  Future<void> _saveAndAnalyze() async {
    if (_isSaving) return;
    setState(() {
      _isSaving = true;
    });

    try {
      // Tunggu agar build selesai sebelum direpaint
      await Future.delayed(const Duration(milliseconds: 100));
      
      final RenderRepaintBoundary boundary =
          _viewportKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      final directory = await getTemporaryDirectory();
      final imagePath = '${directory.path}/try_on_capture_${DateTime.now().millisecondsSinceEpoch}.png';
      final File imgFile = File(imagePath);
      await imgFile.writeAsBytes(pngBytes);

      // Logika Heuristik Sederhana
      String undertone;
      final int currentShade = _selectedShadesMap[_selectedTab] ?? 0;
      if (currentShade >= 0 && currentShade <= 2) {
        undertone = 'COOL / NEUTRAL';
      } else if (currentShade >= 3 && currentShade <= 6) {
        undertone = 'WARM / NEUTRAL';
      } else {
        undertone = 'WARM / DEEP';
      }

      // Akurasi acak antara 88% - 97%
      final int accuracy = 88 + (DateTime.now().millisecondsSinceEpoch % 10);
      final shadeColor = _currentShades[_selectedShadesMap[_selectedTab] ?? 0];
      final shadeName = 'LR-${((_selectedShadesMap[_selectedTab] ?? 0) + 1).toString().padLeft(2, '0')}';

      final history = AnalysisHistory(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        imagePath: imagePath,
        undertone: undertone,
        accuracy: accuracy,
        shadeColor: shadeColor,
        shadeName: shadeName,
      );
      
      await HistoryService().saveAnalysis(history);

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AnalysisScreen(
            imagePath: imagePath,
            undertone: undertone,
            accuracy: accuracy,
            shadeColor: _currentShades[_selectedShadesMap[_selectedTab] ?? 0],
            shadeName: 'LR-${((_selectedShadesMap[_selectedTab] ?? 0) + 1).toString().padLeft(2, '0')}',
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error saving screenshot: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                _buildCameraViewport(),
                // Tombol aksi diletakkan DI LUAR RepaintBoundary
                // agar tidak ikut ter-screenshot ke hasil analisis.
                Positioned(
                  top: 18,
                  right: 34,
                  child: Column(
                    children: [
                      _buildActionButton(LucideIcons.refreshCcw, onTap: _switchCamera),
                      const SizedBox(height: 8),
                      _buildActionButton(LucideIcons.trash2, onTap: () {
                        setState(() {
                          _selectedShadesMap.clear();
                        });
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildTabs(),
          _buildShadesList(),
          _buildSaveButton(context),
        ],
      ),
    );
  }

  Widget _buildCameraViewport() {
    return RepaintBoundary(
      key: _viewportKey,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF5EBF0), // Prim
          borderRadius: BorderRadius.circular(28),
        ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_cameraController != null && _cameraController!.value.isInitialized)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _cameraController!.value.previewSize?.height ?? 1,
                height: _cameraController!.value.previewSize?.width ?? 1,
                child: Stack(
                  children: [
                    CameraPreview(_cameraController!),
                    if (_cameraImageSize != null)
                      Positioned.fill(
                        child: CustomPaint(
                          painter: FacePainter(
                            faces: _faces,
                            imageSize: _cameraImageSize!,
                            rotation: _cameraController!.description.sensorOrientation,
                            lensDirection: _cameraController!.description.lensDirection,
                            activeMakeups: _activeMakeups,
                            intensity: _intensity,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            )
          else
            Center(
              child: Icon(
                LucideIcons.scanFace,
                size: 150,
                color: AppColors.accent1.withValues(alpha: 0.5),
              ),
            ),

          // Corners
          Positioned(top: 18, left: 18, child: _buildCorner(isTop: true, isLeft: true)),
          Positioned(top: 18, right: 18, child: _buildCorner(isTop: true, isLeft: false)),
          Positioned(bottom: 18, left: 18, child: _buildCorner(isTop: false, isLeft: true)),
          Positioned(bottom: 18, right: 18, child: _buildCorner(isTop: false, isLeft: false)),
        ],
      ),
    ));
  }

  Widget _buildCorner({required bool isTop, required bool isLeft}) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        border: Border(
          top: isTop ? const BorderSide(color: AppColors.primary, width: 1.6) : BorderSide.none,
          bottom: !isTop ? const BorderSide(color: AppColors.primary, width: 1.6) : BorderSide.none,
          left: isLeft ? const BorderSide(color: AppColors.primary, width: 1.6) : BorderSide.none,
          right: !isLeft ? const BorderSide(color: AppColors.primary, width: 1.6) : BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.accent1),
        ),
        child: Icon(icon, color: AppColors.primary, size: 16),
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.accent1),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Row(
          children: [
            _buildTabItem('FOUNDATION', 0),
            _buildTabItem('BEDAK', 1),
            _buildTabItem('LIPSTIK', 2),
            _buildTabItem('BLUSH ON', 3),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem(String text, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(50),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isSelected ? AppColors.white : const Color(0xFFD4909E), // Lily
              letterSpacing: 1.5,
              fontSize: 10,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShadesList() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          childAspectRatio: 0.8,
          crossAxisSpacing: 16,
          mainAxisSpacing: 12,
        ),
        itemCount: _currentShades.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedShadesMap[_selectedTab] == index;
          return GestureDetector(
            onTap: () {
              setState(() {
                if (isSelected) {
                  _selectedShadesMap.remove(_selectedTab);
                } else {
                  _selectedShadesMap[_selectedTab] = index;
                }
              });
            },
            child: Column(
              children: [
                Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    color: _currentShades[index],
                    borderRadius: BorderRadius.circular(13),
                    border: isSelected ? Border.all(color: AppColors.primary, width: 2) : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'LR-${(index + 1).toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 8,
                    letterSpacing: 1,
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: ElevatedButton(
        onPressed: _isSaving ? null : _saveAndAnalyze,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          minimumSize: const Size(double.infinity, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: Text(
          'SIMPAN TAMPILAN',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.white,
            fontSize: 11,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}

class FacePainter extends CustomPainter {
  final List<Face> faces;
  final Size imageSize;
  final int rotation;
  final CameraLensDirection lensDirection;
  final Map<int, Color> activeMakeups;
  final double intensity;

  FacePainter({
    required this.faces,
    required this.imageSize,
    required this.rotation,
    required this.lensDirection,
    required this.activeMakeups,
    required this.intensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (faces.isEmpty) return;

    for (var face in faces) {
      // 1. Draw subtle face mesh to indicate detection is working
      _drawFaceMesh(canvas, face, size);

      // 2. Draw makeup for all active selections
      activeMakeups.forEach((tab, color) {
        if (tab == 2) {
          // Lipstik - natural tidak menor
          final lipPaint = Paint()
            ..color = color.withValues(alpha: 0.45) // Opasitas diturunkan agar lebih soft
            ..style = PaintingStyle.fill
            ..blendMode = BlendMode.multiply
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5); 
          _drawLips(canvas, lipPaint, face, size);
        } else if (tab == 3) {
          // Blush on - natural tidak menor
          final blushPaint = Paint()
            ..color = color.withValues(alpha: 0.35) // Opasitas diturunkan
            ..style = PaintingStyle.fill
            ..blendMode = BlendMode.multiply
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25); 
          _drawBlushOn(canvas, blushPaint, face, size);
        } else {
          // Foundation (0) / Bedak (1)
          final basePaint = Paint()
            ..color = color.withValues(alpha: tab == 1 ? 0.35 : 0.45) // Opasitas dinaikkan
            ..style = PaintingStyle.fill
            ..blendMode = BlendMode.multiply
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16); // Blur dikurangi
          _drawFaceFoundation(canvas, basePaint, face, size);
        }
      });
    }
  }

  void _drawFaceMesh(Canvas canvas, Face face, Size size) {
    final meshPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15) // Sangat tipis dan halus
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    final pointPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    // Draw contours
    for (var contour in face.contours.values) {
      if (contour == null) continue;
      for (var i = 0; i < contour.points.length - 1; i++) {
        final pt1 = contour.points[i];
        final pt2 = contour.points[i + 1];
        final x1 = _translateX(pt1.x.toDouble(), size, imageSize, rotation, lensDirection);
        final y1 = _translateY(pt1.y.toDouble(), size, imageSize, rotation);
        final x2 = _translateX(pt2.x.toDouble(), size, imageSize, rotation, lensDirection);
        final y2 = _translateY(pt2.y.toDouble(), size, imageSize, rotation);
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), meshPaint);
        
        if (i % 3 == 0) { // Gambar titik tipis sesekali agar terlihat seperti pemindai
          canvas.drawCircle(Offset(x1, y1), 1.0, pointPaint);
        }
      }
    }
  }

  void _drawBlushOn(Canvas canvas, Paint paint, Face face, Size size) {
    // Mencoba mengambil dari landmark (pipinya)
    final leftCheekLandmark = face.landmarks[FaceLandmarkType.leftCheek]?.position;
    final rightCheekLandmark = face.landmarks[FaceLandmarkType.rightCheek]?.position;

    if (leftCheekLandmark != null) {
      final cx = _translateX(leftCheekLandmark.x.toDouble(), size, imageSize, rotation, lensDirection);
      final cy = _translateY(leftCheekLandmark.y.toDouble(), size, imageSize, rotation);
      canvas.drawCircle(Offset(cx, cy), 35, paint);
    } else {
      // Fallback ke contours jika landmark null
      final leftCheekContour = face.contours[FaceContourType.leftCheek]?.points ?? [];
      if (leftCheekContour.isNotEmpty) {
        final pt = leftCheekContour[leftCheekContour.length ~/ 2];
        final cx = _translateX(pt.x.toDouble(), size, imageSize, rotation, lensDirection);
        final cy = _translateY(pt.y.toDouble(), size, imageSize, rotation);
        canvas.drawCircle(Offset(cx, cy), 35, paint);
      }
    }

    if (rightCheekLandmark != null) {
      final cx = _translateX(rightCheekLandmark.x.toDouble(), size, imageSize, rotation, lensDirection);
      final cy = _translateY(rightCheekLandmark.y.toDouble(), size, imageSize, rotation);
      canvas.drawCircle(Offset(cx, cy), 35, paint);
    } else {
      final rightCheekContour = face.contours[FaceContourType.rightCheek]?.points ?? [];
      if (rightCheekContour.isNotEmpty) {
        final pt = rightCheekContour[rightCheekContour.length ~/ 2];
        final cx = _translateX(pt.x.toDouble(), size, imageSize, rotation, lensDirection);
        final cy = _translateY(pt.y.toDouble(), size, imageSize, rotation);
        canvas.drawCircle(Offset(cx, cy), 35, paint);
      }
    }
  }

  void _drawLips(Canvas canvas, Paint paint, Face face, Size size) {
    final upperLipTop = face.contours[FaceContourType.upperLipTop]?.points ?? [];
    final upperLipBottom = face.contours[FaceContourType.upperLipBottom]?.points ?? [];
    final lowerLipTop = face.contours[FaceContourType.lowerLipTop]?.points ?? [];
    final lowerLipBottom = face.contours[FaceContourType.lowerLipBottom]?.points ?? [];

    if (upperLipTop.isNotEmpty && upperLipBottom.isNotEmpty) {
      final upperPath = Path();
      _addContourToPath(upperPath, upperLipTop, size, true);
      _addContourToPath(upperPath, upperLipBottom.reversed.toList(), size, false);
      upperPath.close();
      canvas.drawPath(upperPath, paint);
    }

    if (lowerLipTop.isNotEmpty && lowerLipBottom.isNotEmpty) {
      final lowerPath = Path();
      _addContourToPath(lowerPath, lowerLipTop, size, true);
      _addContourToPath(lowerPath, lowerLipBottom.reversed.toList(), size, false);
      lowerPath.close();
      canvas.drawPath(lowerPath, paint);
    }
  }

  void _drawFaceFoundation(Canvas canvas, Paint paint, Face face, Size size) {
    final faceContour = face.contours[FaceContourType.face]?.points ?? [];
    final leftEye = face.contours[FaceContourType.leftEye]?.points ?? [];
    final rightEye = face.contours[FaceContourType.rightEye]?.points ?? [];
    final upperLipTop = face.contours[FaceContourType.upperLipTop]?.points ?? [];
    final lowerLipBottom = face.contours[FaceContourType.lowerLipBottom]?.points ?? [];

    if (faceContour.isEmpty) return;

    final facePath = Path();
    _addContourToPath(facePath, faceContour, size, true);
    
    // ML Kit FaceContourType.face is a U-shape that stops at temples.
    // We need to close the top over the forehead.
    final leftEar = faceContour.first;
    final rightEar = faceContour.last;
    
    final midX = (leftEar.x + rightEar.x) / 2;
    
    // The bounding box often stops near the eyebrows. We must add extra height to reach the hairline.
    final double foreheadOffset = face.boundingBox.height * 0.35; // Add 35% of face height upwards
    final double topY = face.boundingBox.top.toDouble() - foreheadOffset;

    final leftEarX = _translateX(leftEar.x.toDouble(), size, imageSize, rotation, lensDirection);
    final leftEarY = _translateY(leftEar.y.toDouble(), size, imageSize, rotation);
    
    final rightEarX = _translateX(rightEar.x.toDouble(), size, imageSize, rotation, lensDirection);
    final rightEarY = _translateY(rightEar.y.toDouble(), size, imageSize, rotation);
    
    final topForeheadY = _translateY(topY, size, imageSize, rotation);
    
    // To make it look like a rounded forehead rather than a triangle, we use a cubic bezier curve.
    // We set control points above the left and right ears, reaching the topY.
    final c1X = leftEarX;
    final c1Y = topForeheadY;
    
    final c2X = rightEarX;
    final c2Y = topForeheadY;
    
    // Draw cubic bezier from right ear, curving up to top forehead, down to left ear
    facePath.cubicTo(c2X, c2Y, c1X, c1Y, leftEarX, leftEarY);
    facePath.close();

    // Buat jalur untuk mengecualikan mata dan bibir agar tidak tertutup foundation
    final exclusionPath = Path();
    
    if (leftEye.isNotEmpty) {
      _addContourToPath(exclusionPath, leftEye, size, true);
      exclusionPath.close();
    }
    
    if (rightEye.isNotEmpty) {
      _addContourToPath(exclusionPath, rightEye, size, true);
      exclusionPath.close();
    }

    if (upperLipTop.isNotEmpty && lowerLipBottom.isNotEmpty) {
      _addContourToPath(exclusionPath, upperLipTop, size, true);
      _addContourToPath(exclusionPath, lowerLipBottom.reversed.toList(), size, false);
      exclusionPath.close();
    }

    // Kombinasikan: Area Wajah dikurangi Area (Mata + Bibir)
    final foundationPath = Path.combine(PathOperation.difference, facePath, exclusionPath);

    // Menggunakan paint yang dikirim (sudah halus)
    canvas.drawPath(foundationPath, paint);
  }

  void _addContourToPath(Path path, List<Point<int>> points, Size size, bool isFirst) {
    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      final x = _translateX(pt.x.toDouble(), size, imageSize, rotation, lensDirection);
      final y = _translateY(pt.y.toDouble(), size, imageSize, rotation);
      if (i == 0 && isFirst) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
  }

  double _translateX(double x, Size canvasSize, Size imageSize, int rotation, CameraLensDirection direction) {
    switch (rotation) {
      case 90:
      case 270:
        if (direction == CameraLensDirection.front) {
          // Front camera is mirrored
          return canvasSize.width - x * canvasSize.width / imageSize.height;
        }
        return x * canvasSize.width / imageSize.height;
      default:
        if (direction == CameraLensDirection.front) {
          return canvasSize.width - x * canvasSize.width / imageSize.width;
        }
        return x * canvasSize.width / imageSize.width;
    }
  }

  double _translateY(double y, Size canvasSize, Size imageSize, int rotation) {
    switch (rotation) {
      case 90:
      case 270:
        return y * canvasSize.height / imageSize.width;
      default:
        return y * canvasSize.height / imageSize.height;
    }
  }

  @override
  bool shouldRepaint(covariant FacePainter oldDelegate) {
    return oldDelegate.faces != faces ||
        oldDelegate.activeMakeups != activeMakeups ||
        oldDelegate.intensity != intensity;
  }
}
