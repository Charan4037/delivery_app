// ignore_for_file: deprecated_member_use
/// Turns the Privacy Policy / Terms text that comes from the server into tidy,
/// structured HTML (title, section headings, paragraphs, bullet and numbered
/// lists) so it reads well on a phone.
///
/// The server sometimes sends:
///  * plain text with line breaks and `---` dividers (Privacy Policy), or
///  * one long HTML paragraph with "1. Heading text ... 2. Heading text ..."
///    run together (Terms & Conditions).
/// Neither of those renders nicely as-is, so both are rebuilt here. Content that
/// already has real HTML structure (headings, lists, several paragraphs) is left
/// untouched.
class LegalTextFormatter {
  LegalTextFormatter._();

  static final RegExp _blockTags = RegExp(
    r'<\s*(h[1-6]|ul|ol|li|br|table|div)\b|(<\s*/\s*p\s*>[\s\S]*<\s*p\b)',
    caseSensitive: false,
  );
  static final RegExp _anyTag = RegExp(r'<[^>]+>');
  static final RegExp _divider = RegExp(r'^\s*([-_*=]\s*){3,}$');
  static final RegExp _numbered = RegExp(r'^\s*(\d{1,2})[.)]\s+(.*)$');
  static final RegExp _termLead = RegExp(r'^([^.:!?]{2,45}):\s+(\S.*)$');

  static String format(String raw) {
    final String content = raw.trim();
    if (content.isEmpty) {
      return '';
    }
    final bool hasTags = _anyTag.hasMatch(content);
    if (hasTags && _blockTags.hasMatch(content)) {
      return content; // Already properly structured HTML.
    }
    final String text = _decode(hasTags ? content.replaceAll(_anyTag, ' ') : content)
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');

    // One long run-together paragraph (no line breaks) -> split on "1. 2. 3.".
    if (!text.trim().contains('\n')) {
      final String? numbered = _formatNumberedBlob(text);
      if (numbered != null) {
        return numbered;
      }
    }
    return _formatLines(text);
  }

  // ---------------------------------------------------------------- plain text

  static String _formatLines(String text) {
    final List<String> lines = text.split('\n');
    final StringBuffer out = StringBuffer();

    // Split into sections on divider lines.
    final List<List<_Line>> sections = [[]];
    int blanks = 0;
    for (final String l in lines) {
      final String line = l.trim();
      if (line.isEmpty) {
        blanks++;
        continue;
      }
      if (_divider.hasMatch(line)) {
        if (sections.last.isNotEmpty) {
          sections.add([]);
        }
        blanks = 0;
        continue;
      }
      sections.last.add(_Line(line, blanks));
      blanks = 0;
    }

    for (int s = 0; s < sections.length; s++) {
      final List<_Line> section = sections[s];
      if (section.isEmpty) {
        continue;
      }
      int start = 0;
      if (s == 0 && section.length > 1) {
        out.write('<h1>${_esc(section[0].text)}</h1>');
        start = 1;
      } else if (section.length > 1 || s > 0) {
        out.write('<h2>${_esc(section[0].text)}</h2>');
        start = 1;
      }
      _writeBody(out, section.sublist(start));
    }
    return out.toString();
  }

  static void _writeBody(StringBuffer out, List<_Line> body) {
    int i = 0;
    while (i < body.length) {
      final _Line line = body[i];
      final bool leadIn = line.text.endsWith(':');
      if (leadIn && i + 1 < body.length) {
        out.write('<p class="lead">${_esc(line.text)}</p>');
        i++;
        // Collect the list that follows the lead-in.
        final List<String> items = [];
        bool ordered = false;
        while (i < body.length) {
          final _Line item = body[i];
          final Match? n = _numbered.firstMatch(item.text);
          if (n != null) {
            ordered = true;
            items.add(n.group(2)!);
          } else if (ordered || (items.isNotEmpty && item.gapBefore >= 2) || item.text.endsWith(':')) {
            break;
          } else {
            items.add(item.text);
          }
          i++;
        }
        if (items.isNotEmpty) {
          final String tag = ordered ? 'ol' : 'ul';
          out.write('<$tag>');
          for (final String it in items) {
            out.write('<li>${_richText(it)}</li>');
          }
          out.write('</$tag>');
        }
        continue;
      }
      out.write('<p>${_richText(line.text)}</p>');
      i++;
    }
  }

  // ------------------------------------------------------- "1. Heading text 2. …"

  static String? _formatNumberedBlob(String text) {
    final String flat = text.replaceAll(RegExp(r'\s+'), ' ').replaceAll(RegExp(r'(\s*[-_*=]\s*){3,}\s*$'), '').trim();
    // Positions of "N. " where N counts up 1, 2, 3 … (guards against stray numbers).
    final List<int> starts = [];
    int expected = 1;
    final RegExp marker = RegExp(r'(?:^|\s)(\d{1,2})\.\s+(?=[A-Z])');
    for (final Match m in marker.allMatches(flat)) {
      if (int.parse(m.group(1)!) == expected) {
        starts.add(m.start);
        expected++;
      }
    }
    if (starts.length < 2) {
      return null;
    }

    final StringBuffer out = StringBuffer();
    final String title = flat.substring(0, starts.first).trim();
    if (title.isNotEmpty) {
      out.write('<h1>${_esc(title)}</h1>');
    }
    for (int i = 0; i < starts.length; i++) {
      final int end = i + 1 < starts.length ? starts[i + 1] : flat.length;
      final String chunk = flat.substring(starts[i], end).trim();
      final Match m = RegExp(r'^(\d{1,2})\.\s+(.*)$').firstMatch(chunk)!;
      final List<String> parts = _splitHeading(m.group(2)!);
      out.write('<h2>${m.group(1)}. ${_esc(parts[0])}</h2>');
      if (parts[1].isEmpty) {
        continue;
      }
      final List<String> sentences = parts[1]
          .split(RegExp(r'(?<=[.!?])\s+(?=[A-Z])'))
          .map((String s) => s.trim())
          .where((String s) => s.isNotEmpty)
          .toList();
      if (sentences.length >= 4) {
        out.write('<ul>');
        for (final String s in sentences) {
          out.write('<li>${_esc(s)}</li>');
        }
        out.write('</ul>');
      } else {
        out.write('<p>${_esc(sentences.join(' '))}</p>');
      }
    }
    return out.toString();
  }

  /// Splits "Return & Refund Policy Since products are…" into
  /// ["Return & Refund Policy", "Since products are…"].
  /// The heading is the run of capitalised words at the start; if the word after
  /// that run is lowercase, the last capitalised word belongs to the sentence.
  static List<String> _splitHeading(String s) {
    final List<String> words = s.split(' ');
    const Set<String> joiners = {'&', 'and', 'of', 'the', 'for', 'to', '&amp;'};
    int run = 0;
    while (run < words.length) {
      final String w = words[run];
      final bool capital = w.isNotEmpty && RegExp(r'^[A-Z]').hasMatch(w);
      if (capital || (run > 0 && joiners.contains(w.toLowerCase()))) {
        run++;
      } else {
        break;
      }
    }
    int headEnd = run;
    if (run < words.length && run > 1) {
      headEnd = run - 1; // last capitalised word starts the sentence
    }
    while (headEnd > 0 && joiners.contains(words[headEnd - 1].toLowerCase())) {
      headEnd--;
    }
    if (headEnd == 0) {
      headEnd = run == 0 ? 0 : 1;
    }
    return [words.sublist(0, headEnd).join(' '), words.sublist(headEnd).join(' ')];
  }

  // ------------------------------------------------------------------ helpers

  /// Escapes, then bolds a short "Term:" lead (e.g. "Cookie: A small amount…").
  static String _richText(String s) {
    final Match? m = _termLead.firstMatch(s);
    if (m != null) {
      return '<strong>${_esc(m.group(1)!)}:</strong> ${_esc(m.group(2)!)}';
    }
    return _esc(s);
  }

  static String _esc(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

  static String _decode(String s) {
    return s
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&ndash;', '–')
        .replaceAll('&mdash;', '—')
        .replaceAll('&rsquo;', '’')
        .replaceAll('&lsquo;', '‘')
        .replaceAll('&ldquo;', '“')
        .replaceAll('&rdquo;', '”')
        .replaceAll('&hellip;', '…')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&')
        .replaceAll(' ', ' ');
  }
}

class _Line {
  final String text;
  final int gapBefore;
  _Line(this.text, this.gapBefore);
}
