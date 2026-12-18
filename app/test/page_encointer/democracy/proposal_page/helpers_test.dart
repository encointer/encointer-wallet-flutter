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

    test('spend USDC or KSM', () {
      expect(ProposalActionIdentifier.spendAsset.allowedAssets(), [AssetToSpend.usdc, AssetToSpend.ksm]);
    });
  });

  test('asset swap options pay out USDC only', () {
    expect(ProposalActionIdentifier.issueSwapAssetOption.allowedAssets(), [AssetToSpend.usdc]);
  });
}
