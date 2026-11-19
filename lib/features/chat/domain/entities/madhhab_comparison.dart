class MadhhabSchoolOpinion {
  final String schoolName;
  final String ruling;
  final String? verdict;

  const MadhhabSchoolOpinion({
    required this.schoolName,
    required this.ruling,
    this.verdict,
  });
}

class MadhhabComparisonData {
  final String title;
  final List<MadhhabSchoolOpinion> opinions;

  const MadhhabComparisonData({
    required this.title,
    required this.opinions,
  });
}
