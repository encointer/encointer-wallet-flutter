import 'package:encointer_wallet/config/consts.dart' show ertDecimals;
import 'package:encointer_wallet/service/substrate_api/asset_hub/asset_hub_api.dart';
import 'package:ew_polkadart/ew_polkadart.dart';

/// Asset to be spent on asset hub.
enum AssetToSpend {
  usdc,
  ksm,
}

extension AssetToSpendExt on AssetToSpend {
  String get symbol {
    return switch (this) {
      AssetToSpend.usdc => 'USDC',
      AssetToSpend.ksm => 'KSM',
    };
  }

  int get decimals {
    return switch (this) {
      AssetToSpend.usdc => 6,
      AssetToSpend.ksm => ertDecimals,
    };
  }

  VersionedLocatableAsset get versionedLocatableAsset {
    return switch (this) {
      AssetToSpend.usdc => usdcForeignAsset,
      AssetToSpend.ksm => ksmOnAssetHub,
    };
  }

  XcmLocation get assetId {
    return switch (this) {
      AssetToSpend.usdc => polkadotForeignAsset(usdcAssetId),
      AssetToSpend.ksm => const XcmLocation(parents: 1, interior: Here()),
    };
  }

  BigInt get remoteFeeReserve {
    return switch (this) {
      AssetToSpend.usdc => BigInt.zero,
      AssetToSpend.ksm => ksmRemoteFeeReserve,
    };
  }

  Future<BigInt> balanceOfEncointerAccount(AssetHubApi api, String address) {
    return switch (this) {
      AssetToSpend.usdc => api.getForeignAssetBalanceOfEncointerAccount(address, assetId),
      AssetToSpend.ksm => api.getBalanceOfEncointerAccountOnKusama(address).then((data) => data.free),
    };
  }
}

Map<AssetToSpend, BigInt> zeroAmountPerAsset() => {for (final asset in AssetToSpend.values) asset: BigInt.zero};

AssetToSpend fromVersionedLocatableAsset(VersionedLocatableAsset asset) {
  return AssetToSpend.values.firstWhere(
    (a) => a.versionedLocatableAsset == asset,
    orElse: () => throw ArgumentError('Unknown asset: $asset'),
  );
}

VersionedLocatableAsset ksmOnAssetHub = V5(
  location: XcmLocation(parents: 1, interior: X1([Parachain(assetHubParaId)])),
  assetId: AssetToSpend.ksm.assetId,
);

BigInt ksmRemoteFeeReserve = BigInt.from(5) * BigInt.from(10).pow(ertDecimals - 2);

/// USDC Foreign Asset on Kusama Asset Hub
/// From runtime integration tests:
//  https://github.com/encointer/runtimes/blob/fe847b9b4c9ec2411ac4db5b876937b0581ead3c/integration-tests/emulated/tests/encointer/encointer-kusama/src/tests/remote_treasury_payout.rs#L142C1-L145C4
//
//  let asset_kind = VersionedLocatableAsset::V5 {
//    location: (Parent, Parachain(1000)).into(),
//	  asset_id: AssetId((PalletInstance(50), GeneralIndex(USDT_ID.into())).into()),
// 	};
VersionedLocatableAsset usdcForeignAsset = V5(
  location: XcmLocation(parents: 1, interior: X1([Parachain(assetHubParaId)])),
  assetId: polkadotForeignAsset(usdcAssetId),
);

BigInt assetHubParaId = BigInt.from(1000);

/// Asset Pallet Instance on Asset Hub Polkadot
const PalletInstance foreignAssetPalletInstance = PalletInstance(50);

/// USD Coin on Asset Hub Polkadot
GeneralIndex usdcAssetId = GeneralIndex(BigInt.from(1337));

XcmLocation polkadotForeignAsset(GeneralIndex assetId) {
  return XcmLocation(
    parents: 2,
    interior: X4([
      const GlobalConsensus(Polkadot()),
      Parachain(assetHubParaId),
      foreignAssetPalletInstance,
      assetId,
    ]),
  );
}
