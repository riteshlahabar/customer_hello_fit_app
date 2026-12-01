/// Page 50's FAQ list and topic rows, as data.
///
/// **Two of the design's five questions are left out, and one of its four
/// topics with them.** The design answers "Can I reschedule my session?" with
/// "use the reschedule option", "Where can I see my payment receipt?" with
/// "Go to Payment History", and "How can I manage my membership?" with "Visit
/// My Subscription" — and none of those three screens exists: customer-side
/// reschedule (page 30) and membership (pages 45, 46) are out of scope, and
/// Payment History (page 47) is unbuilt. A support screen that sends a
/// customer looking for a screen that is not there is worse than one that
/// stays quiet, so those answers wait for their screens. The topic row
/// "Membership" goes for the same reason page 43's chips are built from real
/// data: a topic that can only ever filter to nothing is not a topic — and
/// "Payments & Refunds" goes with it, since the one question behind it was
/// the Payment History answer.
///
/// Everything kept is the client's own copy, word for word.
library;

class SupportFaq {
  const SupportFaq({required this.question, required this.answer});

  final String question;
  final String answer;

  /// Both halves are searched, as the design's `searchFaq()` searches the
  /// whole `.q` element rather than only its heading.
  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return true;

    return question.toLowerCase().contains(needle) ||
        answer.toLowerCase().contains(needle);
  }
}

class SupportTopic {
  const SupportTopic({
    required this.title,
    required this.sub,
    required this.query,
  });

  final String title;
  final String sub;

  /// What tapping the row puts in the search box — the design's `topic()`.
  final String query;
}

const supportTopics = <SupportTopic>[
  SupportTopic(
    title: 'Bookings & Sessions',
    sub: 'Manage, reschedule or cancel',
    query: 'booking',
  ),
  SupportTopic(
    title: 'Trainers & Services',
    sub: 'Profiles, services and reviews',
    query: 'trainer',
  ),
];

const supportFaqs = <SupportFaq>[
  SupportFaq(
    question: 'How do I book a trainer?',
    answer:
        'Choose a service, select a trainer, pick an available date and '
        'time, then confirm your booking.',
  ),
  SupportFaq(
    question: 'How do I cancel a booking?',
    answer:
        'Open the booking details and choose Cancel Booking. Review the '
        'cancellation policy before confirming.',
  ),
];
