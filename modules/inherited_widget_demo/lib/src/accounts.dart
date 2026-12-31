import 'package:flutter/foundation.dart';

class Account {
  const Account({required this.name, required this.balance});

  final String name;
  final int balance;
}

/// Интерфейс, от которого зависит [AccountsNotifier].
/// В приложении за ним реальная реализация, в тесте фейк.
abstract interface class AccountsRepository {
  Future<List<Account>> loadAccounts();
}

class DemoAccountsRepository implements AccountsRepository {
  const DemoAccountsRepository();

  @override
  Future<List<Account>> loadAccounts() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return const [
      Account(name: 'Карта', balance: 150000),
      Account(name: 'Депозит', balance: 900000),
    ];
  }
}

sealed class AccountsState {
  const AccountsState();
}

class AccountsLoading extends AccountsState {
  const AccountsLoading();
}

class AccountsLoaded extends AccountsState {
  const AccountsLoaded(this.accounts);

  final List<Account> accounts;

  int get total => accounts.fold(0, (sum, item) => sum + item.balance);
}

class AccountsFailed extends AccountsState {
  const AccountsFailed();
}

/// Зависимость приходит через конструктор: класс не знает ни про Provider,
/// ни про то, какая реализация внутри.
class AccountsNotifier extends ChangeNotifier {
  AccountsNotifier(this._repository);

  final AccountsRepository _repository;

  AccountsState _state = const AccountsLoading();
  AccountsState get state => _state;

  bool _disposed = false;

  Future<void> load() async {
    _emit(const AccountsLoading());
    try {
      _emit(AccountsLoaded(await _repository.loadAccounts()));
    } on Exception {
      _emit(const AccountsFailed());
    }
  }

  /// Пополняет первый счёт. Список новый: старое состояние не меняем.
  void topUp(int amount) {
    final state = _state;
    if (state is! AccountsLoaded || state.accounts.isEmpty) return;
    final first = state.accounts.first;
    _emit(
      AccountsLoaded([
        Account(name: first.name, balance: first.balance + amount),
        ...state.accounts.skip(1),
      ]),
    );
  }

  void _emit(AccountsState state) {
    // Ответ мог прийти после закрытия экрана: notifyListeners бросит ошибку.
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
