import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/van_book.dart';

class LanguageCubit extends Cubit<Locale> {
  LanguageCubit(this._book, {String? saved}) : super(Locale(saved == 'en' ? 'en' : 'ar'));

  final VanBook _book;

  bool get arabic => state.languageCode == 'ar';

  Future<void> choose(String code) {
    emit(Locale(code));
    return _book.saveSetting('language', code);
  }
}
