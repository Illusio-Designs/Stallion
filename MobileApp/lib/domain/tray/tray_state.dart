import 'package:equatable/equatable.dart';

import '../../data/models/tray_product_model.dart';

class TrayState extends Equatable {
  final List<TrayProductModel> trayProducts;
  final String? selectedTrayId;
  final String? errorMessage;
  final bool isLoading;

  const TrayState({
    this.trayProducts = const [],
    this.selectedTrayId,
    this.errorMessage,
    this.isLoading = false,
  });

  TrayState copyWith({
    List<TrayProductModel>? trayProducts,
    String? selectedTrayId,
    String? errorMessage,
    bool? isLoading,
  }) {
    return TrayState(
      trayProducts: trayProducts ?? this.trayProducts,
      selectedTrayId: selectedTrayId ?? this.selectedTrayId,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [trayProducts, selectedTrayId, errorMessage, isLoading];
}
