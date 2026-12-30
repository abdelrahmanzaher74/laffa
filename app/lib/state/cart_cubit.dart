import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laffa_core/laffa_core.dart';

/// All in cash, all on the customer's balance, or some of each. For a return, the
/// money goes the other way.
enum Pay { cash, account, part }

typedef CartKey = ({String productId, bool damaged});

/// What the rep has picked so far. The prices are the ones of the moment it was
/// picked, so the total never moves while the customer is looking at it.
class CartState {
  const CartState({this.lines = const {}, this.discount = 0, this.pay = Pay.cash, this.part = 0});

  final Map<CartKey, Line> lines;

  /// On a sale, given to the customer. On a return, taken off the value.
  final int discount;
  final Pay pay;
  final int part;

  List<Line> get all => lines.values.toList();
  int get subtotal => lines.values.fold(0, (sum, line) => sum + line.total);
  int get total => subtotal - discount;
  int get cash => switch (pay) {
    Pay.cash => total,
    Pay.account => 0,
    Pay.part => part,
  };

  int piecesOf(String productId) =>
      lines.values.where((l) => l.productId == productId).fold(0, (sum, line) => sum + line.quantity);

  CartState copy({Map<CartKey, Line>? lines, int? discount, Pay? pay, int? part}) => CartState(
    lines: lines ?? this.lines,
    discount: discount ?? this.discount,
    pay: pay ?? this.pay,
    part: part ?? this.part,
  );
}

class CartCubit extends Cubit<CartState> {
  CartCubit({Pay pay = Pay.cash}) : super(CartState(pay: pay));

  /// The id of the receipt that this cart becomes.
  final id = newId();

  /// Sets how many cartons and pieces of a product are in the cart. A discount that
  /// was agreed for other goods is dropped, so it can never pass the limit unseen.
  void put(Product product, {int? cartons, int? pieces, bool damaged = false}) {
    final key = (productId: product.id, damaged: damaged);
    final old = state.lines[key];
    final line = Line(
      productId: product.id,
      name: product.name,
      perCarton: product.perCarton,
      cartonPrice: old?.cartonPrice ?? product.cartonPrice,
      piecePrice: old?.piecePrice ?? product.piecePrice,
      cartons: cartons ?? old?.cartons ?? 0,
      pieces: pieces ?? old?.pieces ?? 0,
      damaged: damaged,
    );
    final lines = {...state.lines};
    line.quantity == 0 ? lines.remove(key) : lines[key] = line;
    emit(state.copy(lines: lines, discount: 0, part: 0, pay: state.pay == Pay.part ? Pay.cash : state.pay));
  }

  void discount(int amount) =>
      emit(state.copy(discount: amount, part: 0, pay: state.pay == Pay.part ? Pay.cash : state.pay));

  void pay(Pay pay, {int part = 0}) => emit(state.copy(pay: pay, part: part));
}
