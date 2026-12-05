import 'package:store_apps/store_apps.dart';
import 'package:test/test.dart';

void main() {
  test('developer id from a link or a bare id', () {
    expect(
      developerIdFrom('https://apps.apple.com/ru/developer/x/id284417353'),
      '284417353',
    );
    expect(
      developerIdFrom('https://apps.apple.com/us/developer/x/id284417353?mt=8'),
      '284417353',
    );
    expect(
      developerIdFrom('https://apps.apple.com/us/developer/x/id284417353/'),
      '284417353',
    );
    expect(developerIdFrom('284417353'), '284417353');
    expect(() => developerIdFrom('https://example.com'), throwsArgumentError);
  });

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
