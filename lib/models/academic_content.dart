// lib/models/academic_content.dart
// Replaces LibraryItem. Unified model for all academic content types.
// Backs the real Library tab (see AcademicContentRepository) — LibraryItem
// (models/library_item.dart) is the actually-dead one, despite the
// comment above having it backwards; see supabase/migrations/
// 20260829180000_academic_content.sql for the correction.

enum ContentType {
  note,
  pastPaper,
  book,
  video,
  assignment,
  presentation,
  researchPaper,
}

extension ContentTypeExt on ContentType {
  String get label {
    switch (this) {
      case ContentType.note:          return 'Notes';
      case ContentType.pastPaper:     return 'Past Papers';
      case ContentType.book:          return 'Books';
      case ContentType.video:         return 'Videos';
      case ContentType.assignment:    return 'Assignments';
      case ContentType.presentation:  return 'Presentations';
      case ContentType.researchPaper: return 'Research Papers';
    }
  }

  String get emoji {
    switch (this) {
      case ContentType.note:          return '📝';
      case ContentType.pastPaper:     return '📄';
      case ContentType.book:          return '📚';
      case ContentType.video:         return '🎬';
      case ContentType.assignment:    return '✏️';
      case ContentType.presentation:  return '🖥️';
      case ContentType.researchPaper: return '🔬';
    }
  }
}

/// Predefined, admin/system-controlled categories. This is the ONLY
/// source of subject values allowed at upload time — never free text.
/// Both the upload picker and the Library filter bar read from this list.
const kAcademicSubjects = [
  'Mathematics',
  'Science',
  'Languages',
  'Social Studies',
  'Computer Science',
  'Arts & Literature',
  'Business',
  'Other',
];

/// Level/Class classification — same "predefined, never free text" model
/// as [kAcademicSubjects]. Cameroon secondary system (Form 1-5, Lower/
/// Upper Sixth) plus catch-alls for content that isn't level-specific.
const kAcademicLevels = [
  'Form 1',
  'Form 2',
  'Form 3',
  'Form 4',
  'Form 5',
  'Lower Sixth',
  'Upper Sixth',
  'Undergraduate',
  'All Levels',
];

/// Examination/series classification — distinct from [ContentType] (which
/// captures the *document* kind: Notes/Past Paper/Book/etc). This captures
/// which exam series a resource belongs to, so "GCE Physics 2022" and
/// "GCE Physics 2023" share one exam value instead of minting a new
/// unstructured tag per upload.
const kExamBoards = [
  'GCE',
  'Probatoire',
  'BEPC',
  'BAC',
  'Mock Exam',
  'School Exam',
  'N/A',
];

class AcademicContent {
  final String id;
  final String title;
  final String description;
  final String? thumbnailUrl;
  final String? fileUrl;
  final ContentType contentType;
  final String subject;
  /// Level/Class — one of [kAcademicLevels], or '' for older rows uploaded
  /// before this field existed (treated as "unspecified", not a bug).
  final String level;
  /// Exam series — one of [kExamBoards], or '' for content this doesn't
  /// apply to / older rows uploaded before this field existed.
  final String examBoard;
  /// Exam/publication year, e.g. 2024. Null when not applicable/unknown.
  final int? year;
  final String institutionId;
  final String uploadedBy;
  final String uploaderName;
  final int? fileSizeBytes;
  final DateTime uploadDate;
  final List<String> tags;
  final int views;
  final int downloads;

  /// The Academia Library File Explorer folder this item is filed in
  /// (library_folders.id, shared with academia-cameroon on the same
  /// Supabase project). Null means "Unfiled".
  final String? folderId;

  /// Document access policy: 'view_only' (default for past papers),
  /// 'download_allowed', or 'restricted'.
  final String accessPolicy;

  /// Extracted readable full text & per-page text stored in Supabase
  /// (shared with CFPMI Web Past Questions search).
  final String? extractedText;
  final List<Map<String, dynamic>>? extractedPages;

  bool get isPastPaper => contentType == ContentType.pastPaper;
  bool get isViewOnly => isPastPaper || accessPolicy == 'view_only';
  bool get isDownloadPermitted => !isViewOnly && accessPolicy != 'restricted';

  String? snippetForQuery(String query) {
    final clean = query.trim().toLowerCase();
    if (clean.isEmpty) return null;
    final body = extractedText;
    if (body == null || body.isEmpty) return null;
    final idx = body.toLowerCase().indexOf(clean);
    if (idx < 0) return null;
    final start = (idx - 60) < 0 ? 0 : idx - 60;
    final end = (idx + 160) > body.length ? body.length : idx + 160;
    final prefix = start > 0 ? '…' : '';
    final suffix = end < body.length ? '…' : '';
    return '$prefix${body.substring(start, end).replaceAll(RegExp(r'\s+'), ' ').trim()}$suffix';
  }

  int? pageForQuery(String query) {
    final clean = query.trim().toLowerCase();
    if (clean.isEmpty || extractedPages == null) return null;
    for (final p in extractedPages!) {
      final text = (p['text'] ?? '').toString().toLowerCase();
      if (text.contains(clean)) {
        return (p['page'] as num?)?.toInt();
      }
    }
    return null;
  }

  const AcademicContent({
    required this.id,
    required this.title,
    required this.description,
    this.thumbnailUrl,
    this.fileUrl,
    required this.contentType,
    required this.subject,
    this.level = '',
    this.examBoard = '',
    this.year,
    required this.institutionId,
    required this.uploadedBy,
    this.uploaderName = 'Unknown',
    this.fileSizeBytes,
    required this.uploadDate,
    required this.tags,
    this.views = 0,
    this.downloads = 0,
    this.folderId,
    this.accessPolicy = 'standard',
    this.extractedText,
    this.extractedPages,
  });

  factory AcademicContent.fromSupabase(Map<String, dynamic> d) {
    final typeStr = d['content_type'] as String? ?? 'note';
    final rawPages = d['extracted_pages'];
    return AcademicContent(
      id: d['id'] as String,
      title: d['title'] ?? 'Untitled',
      description: d['description'] ?? '',
      thumbnailUrl: d['thumbnail_url'],
      fileUrl: d['file_url'],
      contentType: ContentType.values.firstWhere(
        (t) => t.name == typeStr, orElse: () => ContentType.note),
      subject: d['subject'] ?? '',
      level: d['level'] ?? '',
      examBoard: d['exam_board'] ?? '',
      year: (d['year'] as num?)?.toInt(),
      institutionId: d['institution_id'] ?? '',
      uploadedBy: d['uploaded_by'] ?? '',
      uploaderName: d['uploader_name'] ?? 'Unknown',
      fileSizeBytes: (d['file_size_bytes'] as num?)?.toInt(),
      uploadDate: DateTime.tryParse(d['upload_date']?.toString() ?? '') ?? DateTime.now(),
      tags: List<String>.from(d['tags'] ?? []),
      views: (d['views'] as num?)?.toInt() ?? 0,
      downloads: (d['downloads'] as num?)?.toInt() ?? 0,
      folderId: d['folder_id'] as String?,
      accessPolicy: d['access_policy'] as String? ?? (typeStr == 'pastPaper' ? 'view_only' : 'standard'),
      extractedText: d['extracted_text'] as String?,
      extractedPages: rawPages is List
          ? rawPages.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
          : null,
    );
  }

  Map<String, dynamic> toSupabase() => {
    'title': title,
    'description': description,
    'thumbnail_url': thumbnailUrl,
    'file_url': fileUrl,
    'content_type': contentType.name,
    'subject': subject,
    'level': level,
    'exam_board': examBoard,
    'year': year,
    // institutionId is sometimes the 'independent' sentinel (see
    // Institution.independentDefault) or a school slug ('cfpmi') rather than a real institutions.id
    // uuid — resolve known school aliases before checking for valid uuid.
    'institution_id': () {
      final slug = institutionId.trim().toLowerCase();
      final resolved = switch (slug) {
        'cfpmi' || 'cf' => '446007a8-4389-40eb-bfa7-5452541b5a1f',
        'ladybird' || 'lb' => 'e57702a0-91b1-4dd3-8d31-29bb928d3114',
        'green_hill' || 'gh' => '93f2afa1-aaa1-4d15-86e8-41a15b1f94c2',
        _ => institutionId.trim(),
      };
      return RegExp(r'^[0-9a-f-]{36}$').hasMatch(resolved) ? resolved : null;
    }(),
    'uploaded_by': uploadedBy.isEmpty ? null : uploadedBy,
    'uploader_name': uploaderName,
    'file_size_bytes': fileSizeBytes,
    'upload_date': uploadDate.toIso8601String(),
    'tags': tags,
    'views': views,
    'downloads': downloads,
    'folder_id': folderId,
    'access_policy': accessPolicy,
  };

  AcademicContent copyWith({
    String? id,
    String? title,
    String? description,
    String? thumbnailUrl,
    String? fileUrl,
    ContentType? contentType,
    String? subject,
    String? level,
    String? examBoard,
    int? year,
    bool clearYear = false,
    String? institutionId,
    String? uploadedBy,
    String? uploaderName,
    int? fileSizeBytes,
    DateTime? uploadDate,
    List<String>? tags,
    int? views,
    int? downloads,
    String? folderId,
    String? accessPolicy,
  }) => AcademicContent(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
    fileUrl: fileUrl ?? this.fileUrl,
    contentType: contentType ?? this.contentType,
    subject: subject ?? this.subject,
    level: level ?? this.level,
    examBoard: examBoard ?? this.examBoard,
    year: clearYear ? null : (year ?? this.year),
    institutionId: institutionId ?? this.institutionId,
    uploadedBy: uploadedBy ?? this.uploadedBy,
    uploaderName: uploaderName ?? this.uploaderName,
    fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    uploadDate: uploadDate ?? this.uploadDate,
    tags: tags ?? this.tags,
    views: views ?? this.views,
    downloads: downloads ?? this.downloads,
    folderId: folderId ?? this.folderId,
    accessPolicy: accessPolicy ?? this.accessPolicy,
  );
}

