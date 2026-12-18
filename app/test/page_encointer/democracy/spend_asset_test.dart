import 'package:convert/convert.dart';
import 'package:encointer_wallet/page-encointer/democracy/proposal_page/helpers.dart';
import 'package:encointer_wallet/page-encointer/democracy/utils/asset_id.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('spendAsset proposals', () {
    test('are offered outside developer mode', () {
      expect(supportedProposalIds(false), contains(ProposalActionIdentifier.spendAsset));
    });

    test('spend from the community treasury only', () {
      expect(ProposalActionIdentifier.spendAsset.allowedPolicies(), [ProposalScope.local]);
    });
  });

  group('AssetToSpend', () {
    test('KSM is located on Asset Hub as its native token', () {
      expect(hex.encode(AssetToSpend.ksm.versionedLocatableAsset.encode()), '05010100a10f0100');
    });

    test('every asset is recognized from its location', () {
      for (final asset in AssetToSpend.values) {
        expect(fromVersionedLocatableAsset(asset.versionedLocatableAsset), asset);
      }
    });

    test('0.01 KSM and no USDC are kept back for remote transfer fees', () {
      expect(AssetToSpend.ksm.remoteFeeReserve, BigInt.from(10000000000));
      expect(AssetToSpend.usdc.remoteFeeReserve, BigInt.zero);
    });
  });
}
