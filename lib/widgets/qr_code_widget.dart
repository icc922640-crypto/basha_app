import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Pure-Dart ISO/IEC 18004 QR Code encoder (Version 5-L, 37x37 modules, Byte mode).
/// Supports up to 106 UTF-8 bytes with full GF(256) Reed-Solomon error correction.
class QrMatrixEncoder {
  static const int version = 5;
  static const int size = 37; // 4 * 5 + 17
  static const int _dataCodewords = 108;
  static const int _ecCodewords = 26;

  static final List<int> _exp = _buildExpTable();
  static final List<int> _log = _buildLogTable(_exp);

  static List<int> _buildExpTable() {
    final exp = List<int>.filled(512, 0);
    int x = 1;
    for (int i = 0; i < 255; i++) {
      exp[i] = x;
      exp[i + 255] = x;
      x <<= 1;
      if ((x & 0x100) != 0) {
        x ^= 0x11D;
      }
    }
    return exp;
  }

  static List<int> _buildLogTable(List<int> exp) {
    final log = List<int>.filled(256, 0);
    for (int i = 0; i < 255; i++) {
      log[exp[i]] = i;
    }
    return log;
  }

  static int _gfMul(int a, int b) {
    if (a == 0 || b == 0) return 0;
    return _exp[_log[a] + _log[b]];
  }

  static List<int> _generatorPoly(int degree) {
    var poly = <int>[1];
    for (int i = 0; i < degree; i++) {
      final factor = [1, _exp[i]];
      final next = List<int>.filled(poly.length + 1, 0);
      for (int j = 0; j < poly.length; j++) {
        for (int k = 0; k < factor.length; k++) {
          next[j + k] ^= _gfMul(poly[j], factor[k]);
        }
      }
      poly = next;
    }
    return poly;
  }

  static List<int> _computeEc(List<int> data, int ecCount) {
    final gen = _generatorPoly(ecCount);
    final msg = List<int>.filled(data.length + ecCount, 0);
    for (int i = 0; i < data.length; i++) {
      msg[i] = data[i];
    }
    for (int i = 0; i < data.length; i++) {
      final coef = msg[i];
      if (coef != 0) {
        for (int j = 0; j < gen.length; j++) {
          msg[i + j] ^= _gfMul(gen[j], coef);
        }
      }
    }
    return msg.sublist(data.length);
  }

  /// Generates a 37x37 boolean matrix (true = dark module) for [payload].
  static List<List<bool>> encode(String payload) {
    final bytes = utf8.encode(payload);
    final clipped = bytes.length > 106 ? bytes.sublist(0, 106) : bytes;

    // Build bit stream: Mode 0100 (Byte), 8-bit length, payload bytes, terminator, padding
    final bits = <int>[];
    void pushBits(int val, int len) {
      for (int i = len - 1; i >= 0; i--) {
        bits.add((val >> i) & 1);
      }
    }

    pushBits(0x4, 4); // Byte mode
    pushBits(clipped.length, 8);
    for (final b in clipped) {
      pushBits(b, 8);
    }

    final maxBits = _dataCodewords * 8;
    final termLen = (maxBits - bits.length).clamp(0, 4);
    pushBits(0, termLen);
    while (bits.length % 8 != 0) {
      bits.add(0);
    }

    final dataBytes = <int>[];
    for (int i = 0; i < bits.length; i += 8) {
      int byteVal = 0;
      for (int j = 0; j < 8; j++) {
        byteVal = (byteVal << 1) | bits[i + j];
      }
      dataBytes.add(byteVal);
    }

    int padIdx = 0;
    while (dataBytes.length < _dataCodewords) {
      dataBytes.add(padIdx.isEven ? 0xEC : 0x11);
      padIdx++;
    }

    final ecBytes = _computeEc(dataBytes, _ecCodewords);
    final allBytes = [...dataBytes, ...ecBytes];
    final allBits = <int>[];
    for (final b in allBytes) {
      for (int i = 7; i >= 0; i--) {
        allBits.add((b >> i) & 1);
      }
    }
    // Version 5 requires 7 remainder bits (total modules = 1078 + dark + ...)
    while (allBits.length < 1079) {
      allBits.add(0);
    }

    final modules = List.generate(size, (_) => List<bool>.filled(size, false));
    final isFunction =
        List.generate(size, (_) => List<bool>.filled(size, false));

    void setFunc(int r, int c, bool dark) {
      if (r < 0 || r >= size || c < 0 || c >= size) return;
      modules[r][c] = dark;
      isFunction[r][c] = true;
    }

    void drawFinder(int top, int left) {
      for (int r = -1; r <= 7; r++) {
        for (int c = -1; c <= 7; c++) {
          final rr = top + r;
          final cc = left + c;
          if (rr < 0 || rr >= size || cc < 0 || cc >= size) continue;
          final inBorder = r == -1 || r == 7 || c == -1 || c == 7;
          final dark = !inBorder &&
              (r == 0 ||
                  r == 6 ||
                  c == 0 ||
                  c == 6 ||
                  (r >= 2 && r <= 4 && c >= 2 && c <= 4));
          setFunc(rr, cc, dark);
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(0, size - 7);
    drawFinder(size - 7, 0);

    // Alignment pattern at (30, 30) for Version 5
    for (int r = -2; r <= 2; r++) {
      for (int c = -2; c <= 2; c++) {
        final dark = r.abs() == 2 || c.abs() == 2 || (r == 0 && c == 0);
        setFunc(30 + r, 30 + c, dark);
      }
    }

    // Timing patterns
    for (int i = 8; i < size - 8; i++) {
      setFunc(6, i, i.isEven);
      setFunc(i, 6, i.isEven);
    }

    // Dark module
    setFunc(4 * version + 9, 8, true);

    // Reserve format info cells
    for (int i = 0; i < 9; i++) {
      if (i != 6) {
        setFunc(8, i, false);
        setFunc(i, 8, false);
      }
    }
    for (int i = 0; i < 8; i++) {
      setFunc(8, size - 1 - i, false);
      if (i < 7) {
        setFunc(size - 1 - i, 8, false);
      }
    }

    // Place data bits in zig-zag
    int bitIdx = 0;
    bool upward = true;
    for (int right = size - 1; right >= 1; right -= 2) {
      if (right == 6) right = 5;
      for (int vert = 0; vert < size; vert++) {
        final r = upward ? (size - 1 - vert) : vert;
        for (int dx = 0; dx < 2; dx++) {
          final c = right - dx;
          if (!isFunction[r][c]) {
            final bit = bitIdx < allBits.length ? allBits[bitIdx++] == 1 : false;
            // Apply Mask Pattern 0: (r + c) % 2 == 0
            final masked = ((r + c) % 2 == 0) ? !bit : bit;
            modules[r][c] = masked;
          }
        }
      }
      upward = !upward;
    }

    // Format info for ECC Level L (01) + Mask 0 (000) -> 15-bit BCH + 0x5412 mask
    // Standard precomputed 15-bit format string for L + Mask 0 = 0x77C4 (111011111000100)
    const int formatBits = 0x77C4;
    for (int i = 0; i < 15; i++) {
      final bit = ((formatBits >> i) & 1) == 1;
      if (i < 6) {
        modules[i][8] = bit;
      } else if (i < 8) {
        modules[i + 1][8] = bit;
      } else {
        modules[size - 15 + i][8] = bit;
      }

      if (i < 8) {
        modules[8][size - 1 - i] = bit;
      } else if (i < 9) {
        modules[8][15 - i] = bit;
      } else {
        modules[8][14 - i] = bit;
      }
    }

    return modules;
  }
}

class BashaQrCodeWidget extends StatelessWidget {
  const BashaQrCodeWidget({
    super.key,
    required this.data,
    this.size = 180,
    this.foregroundColor = BashaColors.navyDark,
    this.backgroundColor = BashaColors.white,
  });

  final String data;
  final double size;
  final Color foregroundColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final matrix = QrMatrixEncoder.encode(data);
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BashaColors.border, width: 1.5),
      ),
      child: CustomPaint(
        painter: _QrPainter(matrix: matrix, foreground: foregroundColor),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter({required this.matrix, required this.foreground});

  final List<List<bool>> matrix;
  final Color foreground;

  @override
  void paint(Canvas canvas, Size size) {
    final n = matrix.length;
    final cellW = size.width / n;
    final cellH = size.height / n;
    final paint = Paint()
      ..color = foreground
      ..style = PaintingStyle.fill;

    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        if (matrix[r][c]) {
          canvas.drawRect(
            Rect.fromLTWH(c * cellW, r * cellH, cellW + 0.3, cellH + 0.3),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) =>
      oldDelegate.matrix != matrix || oldDelegate.foreground != foreground;
}
