import 'package:customer_app/core/network/api_result.dart';
import 'package:customer_app/features/payment/data/payment_models.dart';
import 'package:customer_app/features/payment/data/payment_repository.dart';
import 'package:customer_app/features/payment/gateway/razorpay_gateway.dart';
import 'package:customer_app/features/profile/data/profile_models.dart';
import 'package:customer_app/features/profile/data/profile_repository.dart';

import 'fake_catalog.dart';

/// The call that answers [FakePayments.code]; the ones before it succeed.
enum HeldAt { order, devSettle, verify, wallet }

class FakePayments implements PaymentRepository {
  FakePayments({this.heldAt, this.code = 'PAYMENT_PENDING'});

  static const words = 'Your payment is still being confirmed.';

  final HeldAt? heldAt;
  final String code;
  bool down = false;

  Future<ApiResult<T>> _answer<T>(HeldAt call, T data) => Future.value(
    heldAt == call
        ? ApiFailure<T>(
            code: code,
            message: words,
            statusCode: 409,
          )
        : ApiSuccess<T>(data),
  );

  static const _paid = PaymentResult(
    paymentId: 'p1',
    status: 'CAPTURED',
    replayed: false,
  );

  @override
  dynamic noSuchMethod(Invocation call) => switch (call.memberName) {
    #createOrder => _answer(
      HeldAt.order,
      PaymentOrder(
        paymentId: 'p1',
        orderId: 'o1',
        amount: 1180,
        currency: 'INR',
        gateway: heldAt == HeldAt.verify ? 'RAZORPAY' : 'MANUAL',
      ),
    ),
    #devSettle => _answer(HeldAt.devSettle, _paid),
    #verify => _answer(HeldAt.verify, _paid),
    #payFromWallet => _answer(HeldAt.wallet, _paid),
    #wallet => Future<ApiResult<WalletBalance>>.value(
      down
          ? const ApiFailure(code: 'NETWORK', message: FakeCatalog.down)
          : const ApiSuccess(WalletBalance(balance: 2000, currency: 'INR')),
    ),
    _ => super.noSuchMethod(call),
  };
}

/// The gateway's sheet, paid at once.
class FakeGateway implements RazorpayGateway {
  @override
  dynamic noSuchMethod(Invocation call) => switch (call.memberName) {
    #open => Future.value(
      const GatewayReceipt(orderId: 'o1', paymentId: 'g1', signature: 's'),
    ),
    _ => super.noSuchMethod(call),
  };
}

class FakeProfile implements ProfileRepository {
  bool down = false;

  @override
  Future<ApiResult<CustomerProfile>> profile() async => down
      ? const ApiFailure(code: 'NETWORK', message: FakeCatalog.down)
      : ApiSuccess(
          CustomerProfile.fromJson(const {
            'id': 'c1',
            'name': 'Asha Rao',
            'mobile': '9000000663',
          }),
        );

  @override
  dynamic noSuchMethod(Invocation call) => super.noSuchMethod(call);
}
