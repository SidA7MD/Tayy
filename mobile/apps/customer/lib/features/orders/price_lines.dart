import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';

/// A price line by line, as the API calculated it.
class PriceLines extends StatelessWidget {
  const PriceLines({super.key, required this.price, required this.totalLabel});

  final Price price;
  final String totalLabel;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final locale = localeOf(t);
    Widget line(String label, int amount, {bool strong = false}) => Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: strong ? ThiyabiText.name : ThiyabiText.body,
            ),
          ),
          Text(
            formatMoney(amount, locale),
            style: strong ? thiyabiText(18, FontWeight.w700) : ThiyabiText.body,
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in price.lines)
          line(
            '${nameOf(t, item.category)} ${isolate('× ${item.quantity}')}',
            item.amount,
          ),
        if (price.deliveryFee > 0) line(t.deliveryFee, price.deliveryFee),
        const Divider(),
        line(totalLabel, price.total, strong: true),
      ],
    );
  }
}
