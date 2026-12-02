import 'package:flutter_test/flutter_test.dart';
import 'package:delitopia_v2/src/core/models/app_version_info.dart';
import 'package:delitopia_v2/src/features/cart/models/cart_model.dart';
import 'package:delitopia_v2/src/shared/models/menu_model.dart';

void main() {
  group('Critical Flow Smoke Tests', () {
    test('Menu hide and disable flags and branchStatuses parse accurately', () {
      final hiddenMenu = Menu.fromJson({
        'id': 10,
        'code': 'M010',
        'name': 'Party Box',
        'price': 24999,
        'brand_id': 2,
        'is_available': true,
        'is_visible_online': false,
        'available_branch_ids': [124, 125],
        'branch_statuses': {
          '123': {'is_available': true, 'is_visible_online': false},
          '124': {'is_available': true, 'is_visible_online': true},
        },
      });

      expect(hiddenMenu.isVisibleOnline, isFalse);
      expect(hiddenMenu.canBeOrdered, isFalse);
      expect(hiddenMenu.availableBranchIds, equals([124, 125]));
      expect(hiddenMenu.branchStatuses[123]?.isVisibleOnline, isFalse);
      expect(hiddenMenu.branchStatuses[124]?.isAvailable, isTrue);

      final disabledMenu = Menu.fromJson({
        'id': 11,
        'code': 'M011',
        'name': 'Spicy Kani Gunkan',
        'price': 10000,
        'brand_id': 2,
        'is_available': false,
        'is_visible_online': true,
      });

      expect(disabledMenu.isVisibleOnline, isTrue);
      expect(disabledMenu.isAvailable, isFalse);
      expect(disabledMenu.canBeOrdered, isFalse);
    });

    test('Cart promo savings, original subtotal, and unavailable guard work', () {
      final cart = Cart.fromJson({
        'id': 1,
        'user_id': 9,
        'branch_id': 123,
        'items': [
          {
            'id': 1,
            'cart_id': 1,
            'menu_id': 10,
            'menu_name': 'Party Box',
            'qty': 2,
            'price': 24999,
            'original_price': 28999,
            'has_promo': true,
            'is_available': true,
            'is_visible_online': true,
          },
          {
            'id': 2,
            'cart_id': 1,
            'menu_id': 11,
            'menu_name': 'Spicy Kani Gunkan',
            'qty': 1,
            'price': 10000,
            'is_available': false,
            'is_visible_online': true,
          },
        ],
      });

      expect(cart.subtotal, equals(59998));
      expect(cart.totalPromoSavings, equals(8000));
      expect(cart.originalSubtotal, equals(67998));
      expect(cart.hasUnavailableItems, isTrue);
    });

    test('AppVersionInfo parses dynamic aboutContact with safe fallbacks', () {
      final info = AppVersionInfo.fromJson({
        'latest_version': '2.1.9',
        'latest_build_number': 32,
        'min_version': '2.1.8',
        'min_build_number': 31,
        'force_update': false,
        'about_contact': {
          'office_address': 'Jl. Contoh No. 1, Surabaya',
          'partnership_email': 'partner@delitopia.id',
          'website_url': 'https://delitopia.id',
          'instagram_url': 'https://instagram.com/delitopia',
          'tiktok_url': 'https://tiktok.com/@delitopia',
        },
      });

      expect(info.aboutContact, isNotNull);
      expect(info.aboutContact!.officeAddress, equals('Jl. Contoh No. 1, Surabaya'));
      expect(info.aboutContact!.partnershipEmail, equals('partner@delitopia.id'));
    });
  });
}
