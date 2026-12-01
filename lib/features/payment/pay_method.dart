/// What the customer can actually choose, and what the designs ask for.
///
/// **Pages 22 and 23 draw four options — UPI, Credit / Debit Card, Net
/// Banking and Cash at Session. Only two of them are a choice this app can
/// make**, and the difference is the PDF's, not a shortcut:
///
///   * §3.7 integrates **one** gateway and asks the app to "initiate payment
///     through the gateway's supported workflow". UPI, card and net banking
///     are collected **inside** that sheet — Razorpay's own screen — so
///     picking one here would either be ignored or need three integrations
///     the spec does not ask for. The design's own note agrees: "HelloFit
///     never stores your complete card or UPI credentials", which is exactly
///     why the app must not collect them. Page 23's "UPI ID (optional)" field
///     is left out for the same reason, and its own hint says the app can be
///     chosen "on the next step".
///   * **Cash at Session does not exist for a customer.** The only cash path
///     in the backend is the admin recording a manual payment
///     (`admin-booking.controller.ts`), and §3.7 has no offline method. An
///     app button that marked a booking paid without money moving would let
///     any customer confirm a session for free. **Owed to the client.**
///
/// What is left is the real pair: the gateway, and the HelloFit wallet the
/// API already serves (`GET /app/customer/wallet`, `POST /payments/wallet`).
enum PayMethod {
  online(
    'Pay online',
    'UPI, card or net banking — chosen in the secure gateway',
  ),
  wallet('HelloFit Wallet', 'Pay from your balance, no gateway step');

  const PayMethod(this.title, this.subtitle);

  final String title;
  final String subtitle;
}
