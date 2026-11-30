enum SortBy { recent, relevance, deadline }
class SearchFilter {
  final String query; final String? location; final String? category;
  final String? employmentType; final String? workMode; final String? experienceLevel;
  final SortBy sortBy; final int page; final int limit;
  const SearchFilter({this.query='', this.location, this.category, this.employmentType, this.workMode, this.experienceLevel, this.sortBy=SortBy.recent, this.page=1, this.limit=20});
  SearchFilter copyWith({String? query, String? location, String? category, String? employmentType, String? workMode, String? experienceLevel, SortBy? sortBy, int? page, int? limit}) => SearchFilter(query: query??this.query, location: location??this.location, category: category??this.category, employmentType: employmentType??this.employmentType, workMode: workMode??this.workMode, experienceLevel: experienceLevel??this.experienceLevel, sortBy: sortBy??this.sortBy, page: page??this.page, limit: limit??this.limit);
  Map<String,dynamic> toJson() => {'query':query,'location':location,'employment_type':employmentType,'work_mode':workMode,'category':category,'sort':sortBy.name,'page':page,'limit':limit};
  bool get isEmpty => query.isEmpty && location==null && category==null && employmentType==null && workMode==null;
}
