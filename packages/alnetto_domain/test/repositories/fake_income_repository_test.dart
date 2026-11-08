import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:alnetto_domain/testing.dart';
import 'package:test/test.dart';

void main() {
  testIncomeRepositoryContract(
    createRepository: ({initialBaseIncome, initialOverrides = const [], clock}) {
      return FakeIncomeRepository(
        initialBaseIncome: initialBaseIncome,
        initialOverrides: initialOverrides,
      );
    },
    tearDownRepository: (repository) async {
      await (repository as FakeIncomeRepository).close();
    },
  );

  group('FakeIncomeRepository with UserProfileRepository synchronization', () {
    test('updates profile when setBaseIncome is invoked', () async {
      final userProfileRepo = FakeUserProfileRepository();
      final profile = UserProfile.guest(id: const UserProfileId('user-1'), now: DateTime(2026, 11));
      await userProfileRepo.saveProfile(profile);

      final incomeRepo = FakeIncomeRepository(userProfileRepository: userProfileRepo);

      const newBase = Money.fromCents(250000);
      await incomeRepo.setBaseIncome(newBase);

      final updatedProfile = await userProfileRepo.getProfile();
      expect(updatedProfile?.baseMonthlyIncome, equals(newBase));

      final baseFetched = await incomeRepo.getBaseIncome();
      expect(baseFetched, equals(newBase));

      await incomeRepo.close();
    });
  });
}
