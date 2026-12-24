import 'package:customer_app/core/network/api_result.dart';
import 'package:customer_app/core/providers.dart';
import 'package:customer_app/features/booking/start/category_services_provider.dart';
import 'package:customer_app/features/booking/start/service_tier.dart';
import 'package:customer_app/features/booking/start/start_providers.dart';
import 'package:customer_app/features/catalog/data/catalog_models.dart';
import 'package:customer_app/features/providers/data/provider_models.dart';
import 'package:customer_app/features/providers/data/provider_repository.dart';
import 'package:customer_app/features/questionnaire/data/question_models.dart';
import 'package:customer_app/features/questionnaire/presentation/questionnaire_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Which services the health answers leave: a tier word in the name must be
/// an allowed tier, a name without one is judged by its trainers alone.
const _premiumElite = {'PT_SP_1Y_PLUS', 'PT_SP_3Y_PLUS'};

ServiceSummary _service(String name) => ServiceSummary(
  id: name,
  name: name,
  slug: name,
  durationMin: 60,
  basePrice: 500,
  categoryId: 'yoga',
  categoryName: 'Yoga',
);

/// Answers as `GET /providers?serviceId=&questionIds=` does: a trainer only
/// for the services in [offered], a failure for those in [failing].
class _FakeProviders implements ProviderRepository {
  _FakeProviders({required this.offered, this.failing = const {}});

  final Set<String> offered;
  final Set<String> failing;
  final asked = <String>[];

  @override
  dynamic noSuchMethod(Invocation call) {
    if (call.memberName != #search) return super.noSuchMethod(call);

    final id = call.namedArguments[#serviceId] as String;
    asked.add('$id|${call.namedArguments[#questionIds]}');
    final ApiResult<List<ProviderSummary>> result = failing.contains(id)
        ? const ApiFailure(code: 'NETWORK', message: 'offline')
        : ApiSuccess([
            if (offered.contains(id))
              ProviderSummary.fromJson(const {'id': 'trainer'}),
          ]);
    return Future.value(result);
  }
}

void main() {
  test('a tier in the name must be an allowed one', () {
    expect(serviceInTiers('Yoga – Premium Trainer', _premiumElite), isTrue);
    expect(serviceInTiers('YOGA – ELITE', _premiumElite), isTrue);
    expect(serviceInTiers('Yoga – Basic Trainer', _premiumElite), isFalse);
    expect(serviceInTiers('Yoga – Standard Trainer', _premiumElite), isFalse);
    expect(serviceInTiers('Yoga – Premium Trainer', const {}), isFalse);
  });

  test('a name with no tier word is never refused by tier', () {
    for (final name in [
      'Yoga – Single',
      'Yoga – Group of 5 and below',
      'Garbha Sanksar – Single',
      'Basics of Yoga',
    ]) {
      expect(serviceInTiers(name, _premiumElite), isTrue, reason: name);
    }
  });

  group('the services of a category', () {
    const all = [
      'Yoga – Basic Trainer',
      'Yoga – Premium Trainer',
      'Yoga – Single',
      'Yoga – Group of 5 and below',
    ];

    Future<List<String>> shown(
      _FakeProviders providers, {
      String questionIds = 'medical',
    }) async {
      final container = ProviderContainer(
        overrides: [
          providerRepositoryProvider.overrideWithValue(providers),
          bookableServicesProvider.overrideWith(
            (ref) async => all.map(_service).toList(),
          ),
          questionsProvider(QuestionStage.beforeTrainer).overrideWith(
            (ref) async => [
              Question.fromJson({
                'id': 'medical',
                'question': 'Any medical condition?',
                'answerType': 'YES_NO',
                'allowedExperienceOptions': _premiumElite.toList(),
                'sortOrder': 1,
              }),
            ],
          ),
        ],
      );
      addTearDown(container.dispose);

      final rows = await container.read(
        categoryServicesProvider((
          categoryId: 'yoga',
          questionIds: questionIds,
        )).future,
      );
      return rows.map((row) => row.name).toList();
    }

    test('a Yes keeps allowed tiers and untiered names', () async {
      final providers = _FakeProviders(offered: all.toSet());
      expect(await shown(providers), all.skip(1));
      expect(providers.asked, all.skip(1).map((name) => '$name|medical'));
    });

    test('an untiered service no allowed trainer offers is hidden', () async {
      final providers = _FakeProviders(offered: const {'Yoga – Single'});
      expect(await shown(providers), ['Yoga – Single']);
      expect(await shown(_FakeProviders(offered: const {})), isEmpty);
    });

    test('a failed search keeps its service', () async {
      final providers = _FakeProviders(
        offered: const {},
        failing: const {'Yoga – Single', 'Yoga – Basic Trainer'},
      );
      expect(await shown(providers), ['Yoga – Single']);
    });

    test('with no Yes, everything shows and nobody is searched', () async {
      final providers = _FakeProviders(offered: const {});
      expect(await shown(providers, questionIds: ''), all);
      expect(providers.asked, isEmpty);
    });
  });
}
