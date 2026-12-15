class OcrLineInput {
  const OcrLineInput({
    required this.text,
    this.top = 0,
    this.left = 0,
  });

  final String text;
  final double top;
  final double left;
}

class OcrBlockInput {
  const OcrBlockInput({
    required this.lines,
    this.top = 0,
    this.left = 0,
  });

  final List<OcrLineInput> lines;
  final double top;
  final double left;
}

class TextLine {
  const TextLine({
    required this.index,
    required this.text,
  });

  final int index;
  final String text;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TextLine && index == other.index && text == other.text;

  @override
  int get hashCode => Object.hash(index, text);
}

class LineSplitter {
  LineSplitter._();

  static const int maxLineLength = 160;
  static final _sentenceSplitRegex = RegExp(r'(?<=[.?!।॥;])\s+');
  static final _multiSpaceRegex = RegExp(r'\s+');

  /// Splits raw text (e.g. edited text or plain OCR output) into clean ordered lines.
  static List<TextLine> splitFromText(String rawText) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) return const [];

    final rawLines = trimmed
        .split(RegExp(r'\r?\n'))
        .map((l) => l.replaceAll(_multiSpaceRegex, ' ').trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final merged = _mergeHyphenBreaks(rawLines);
    final result = <String>[];
    for (final line in merged) {
      result.addAll(_splitSentencesAndWrap(line));
    }

    return [
      for (int i = 0; i < result.length; i++) TextLine(index: i, text: result[i]),
    ];
  }

  /// Orders OCR blocks top-to-bottom, lines top-to-bottom, then splits cleanly.
  static List<TextLine> splitFromBlocks(List<OcrBlockInput> blocks) {
    if (blocks.isEmpty) return const [];

    final sortedBlocks = [...blocks]
      ..sort((a, b) {
        final topDiff = (a.top - b.top).abs();
        if (topDiff > 12) return a.top.compareTo(b.top);
        return a.left.compareTo(b.left);
      });

    final orderedRawLines = <String>[];
    for (final block in sortedBlocks) {
      final sortedLines = [...block.lines]
        ..sort((a, b) {
          final topDiff = (a.top - b.top).abs();
          if (topDiff > 6) return a.top.compareTo(b.top);
          return a.left.compareTo(b.left);
        });
      for (final line in sortedLines) {
        final cleaned = line.text.replaceAll(_multiSpaceRegex, ' ').trim();
        if (cleaned.isNotEmpty) {
          orderedRawLines.add(cleaned);
        }
      }
    }

    if (orderedRawLines.isEmpty) return const [];
    final merged = _mergeHyphenBreaks(orderedRawLines);
    final result = <String>[];
    for (final line in merged) {
      result.addAll(_splitSentencesAndWrap(line));
    }

    return [
      for (int i = 0; i < result.length; i++) TextLine(index: i, text: result[i]),
    ];
  }

  /// Joins lines where a line ends with a hyphenated word break (e.g. "inter-\nnational").
  static List<String> _mergeHyphenBreaks(List<String> lines) {
    if (lines.isEmpty) return const [];
    final out = <String>[];
    int i = 0;
    while (i < lines.length) {
      var current = lines[i];
      while (i + 1 < lines.length &&
          current.endsWith('-') &&
          current.length >= 2 &&
          !current.endsWith(' -') &&
          _startsWithWordChar(lines[i + 1])) {
        final next = lines[i + 1];
        final firstSpace = next.indexOf(' ');
        if (firstSpace == -1) {
          current = '${current.substring(0, current.length - 1)}$next';
          i++;
        } else {
          final head = next.substring(0, firstSpace);
          final rest = next.substring(firstSpace + 1).trim();
          current = '${current.substring(0, current.length - 1)}$head';
          if (rest.isNotEmpty) {
            lines[i + 1] = rest;
            break;
          } else {
            i++;
          }
        }
      }
      out.add(current);
      i++;
    }
    return out;
  }

  static bool _startsWithWordChar(String s) {
    if (s.isEmpty) return false;
    final code = s.runes.first;
    return (code >= 0x0041 && code <= 0x005A) ||
        (code >= 0x0061 && code <= 0x007A) ||
        (code >= 0x0900 && code <= 0x097F) ||
        (code >= 0x0A80 && code <= 0x0AFF);
  }

  static List<String> _splitSentencesAndWrap(String line) {
    final sentences = line
        .split(_sentenceSplitRegex)
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final out = <String>[];
    for (final sentence in sentences) {
      if (sentence.length <= maxLineLength) {
        out.add(sentence);
      } else {
        out.addAll(_wrapLongSentence(sentence));
      }
    }
    return out;
  }

  static List<String> _wrapLongSentence(String sentence) {
    final words = sentence.split(' ');
    final chunks = <String>[];
    final buffer = StringBuffer();

    for (final word in words) {
      if (buffer.isEmpty) {
        buffer.write(word);
      } else if (buffer.length + 1 + word.length <= maxLineLength) {
        buffer.write(' ');
        buffer.write(word);
      } else {
        chunks.add(buffer.toString());
        buffer.clear();
        buffer.write(word);
      }
    }
    if (buffer.isNotEmpty) {
      chunks.add(buffer.toString());
    }
    return chunks;
  }
}
