import 'package:store_apps/store_apps.dart';
import 'package:test/test.dart';

void main() {
  test('locale to country and lang', () {
    expect(localeParams('ru_RU'), {'country': 'ru', 'lang': 'ru_ru'});
    expect(localeParams('en-US'), {'country': 'us', 'lang': 'en_us'});
    // No region: the storefront stays Apple's default; 'en' is no country.
    expect(localeParams('ru'), {'lang': 'ru'});
    expect(localeParams('en'), {'lang': 'en'});
    // Script codes are not accepted by Apple.
    expect(localeParams('zh_Hans_CN'), {'country': 'cn', 'lang': 'zh_cn'});
    expect(localeParams('sr_Latn'), {'lang': 'sr'});
    expect(localeParams(null), isEmpty);
  });
}
