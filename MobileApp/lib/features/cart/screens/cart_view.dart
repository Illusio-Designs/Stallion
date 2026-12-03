import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:location/location.dart';

import '../../../constants/user_roles.dart';
import '../../../data/models/event_model.dart';
import '../../../data/models/offer_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/party_model.dart';
import '../../../domain/cart/cart_pricing_provider.dart';
import '../../../domain/cart/cart_provider.dart';
import '../../../domain/order/order_provider.dart';
import '../../../domain/product/product_provider.dart';
import '../../../domain/services/location_service.dart';
import '../../../domain/user/user_provider.dart';
import '../../../routes/router_helper.dart';
import '../../../routes/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/extension/list_utility.dart';
import '../../../utils/get_it_instance.dart';
import '../../../utils/logger.dart';
import '../../../utils/parsers.dart';
import '../../../utils/product_image_url.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/buttons/primary_button.dart';
import '../../../widgets/custom_dropdown.dart';
import '../../../widgets/inputs/input_box.dart';
import '../../../widgets/snackbar/custom_snackbar.dart';

class CartView extends StatefulHookConsumerWidget {
  const CartView({super.key});
  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CartViewState();
}

class _CartViewState extends ConsumerState<CartView> {
  final locationService = getIt.get<LocationService>();
  late final List<OrderType> availableOrderTypes;
  final TextEditingController notesController = TextEditingController();
  @override
  void initState() {
    super.initState();
    final userState = ref.read(userProvider);
    if (userState.role != null) {
      switch (userState.role) {
        case UserRoles.salesman:
          availableOrderTypes = [
            OrderType.partyOrder,
            OrderType.visitOrder,
            OrderType.whatsappOrder,
            OrderType.eventOrder,
          ];
          break;
        case UserRoles.party:
          availableOrderTypes = [OrderType.partyOrder];
          break;
        case UserRoles.distributor:
          availableOrderTypes = [
            OrderType.distributorOrder,
            OrderType.partyOrder,
          ];
          break;
        default:
          availableOrderTypes = [];
          break;
      }
    } else {
      availableOrderTypes = [];
    }
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.read(cartProvider.notifier).loadCart();
    });
  }

  Future<void> _createOrder(
    ValueNotifier<OrderType?> orderType,
    String notes,
    PartyModel? party,
    EventModel? event,
    LocationData? location,
  ) async {
    final userState = ref.read(userProvider);
    final cartState = ref.read(cartProvider);
    final productsState = ref.read(productsProvider);
    String? partyId;
    String? distributorId;
    String? salesmanId;
    String? zoneId;
    if (userState.role == UserRoles.salesman) {
      salesmanId = userState.salesman?.salesmanId;
      partyId = party?.partyId;
      zoneId = party?.zoneId;
    } else if (userState.role == UserRoles.distributor) {
      distributorId = userState.distributor?.distributorId;
      partyId = party?.partyId;
      zoneId = party?.zoneId;
    } else if (userState.role == UserRoles.party) {
      partyId = userState.party?.partyId;
      zoneId = userState.party?.zoneId;
    }
    logger.d(
      'partyId: $partyId, distributorId: $distributorId, salesmanId: $salesmanId, zoneId: $zoneId',
    );
    // Get products that are in cart
    final cartProducts = productsState.products
        .where((p) => cartState.cartItems.containsKey(p.productId))
        .toList();
    final pricing = ref.read(cartPricingProvider);
    var orderTotal = pricing.quote?.orderTotal ?? 0.0;
    final orderItems = cartProducts.map((product) {
      final quantity = cartState.getQuantity(product.productId);
      final price = productUnitPrice(whp: product.whp, mrp: product.mrp);
      if (pricing.quote == null) {
        orderTotal += price * quantity;
      }
      return OrderItemModel(
        productId: product.productId,
        quantity: quantity,
        price: price,
      );
    }).toList();
    final newOrder = OrderModel(
      orderDate: DateTime.now(),
      orderType: orderType.value!,
      partyId: partyId,
      distributorId: distributorId,
      salesmanId: salesmanId,
      orderStatus: OrderStatus.pending,
      orderTotal: orderTotal,
      orderItems: orderItems,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      orderNotes: notes,
      eventId: event?.eventId,
      latitude: location?.latitude,
      longitude: location?.longitude,
      offerId: pricing.selectedOfferId,
    );
    final result = await ref
        .read(orderProvider.notifier)
        .createOrder(newOrder, zoneId ?? '', offerId: pricing.selectedOfferId);
    if (result) {
      orderType.value = null;
      notesController.clear();
      ref.read(cartProvider.notifier).clearCart();
      ref.read(cartPricingProvider.notifier).clear();
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.success,
        message: 'Order created successfully',
      );
    } else {
      final errorMessage = ref.read(orderProvider).errorMessage;
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: errorMessage ?? 'Failed to create order',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final pricing = ref.watch(cartPricingProvider);
    final productsState = ref.watch(productsProvider);
    final userState = ref.watch(userProvider);

    final selectedOrderType = useState<OrderType?>(null);
    final isLoading = useState<bool>(false);
    final selectedParty = useState<PartyModel?>(null);
    final selectedEvent = useState<EventModel?>(null);
    final selectedLocation = useState<LocationData?>(null);

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final items = cartState.cartItems.entries
            .map(
              (e) =>
                  OrderItemModel(productId: e.key, quantity: e.value, price: 0),
            )
            .toList();
        ref.read(cartPricingProvider.notifier).scheduleRefresh(items);
      });
      return null;
    }, [cartState.cartItems.toString()]);

    if (cartState.cartItems.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              RouterHelper.push(context, AppRoutes.orderHistory.name);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Text(
                'View Order History >',
                style: AppTypography.b5Regular.copyWith(color: AppColors.text),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: AppColors.textSubtle,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Your cart is empty',
                    style: AppTypography.b3Medium.copyWith(
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add products to get started',
                    style: AppTypography.b5Regular.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      );
    }

    // Get products that are in cart
    final cartProducts = productsState.products
        .where((p) => cartState.cartItems.containsKey(p.productId))
        .toList();

    // Local WHP fallback while quote loads
    double localSubtotal = 0;
    for (final product in cartProducts) {
      final qty = cartState.getQuantity(product.productId);
      final price = productUnitPrice(whp: product.whp, mrp: product.mrp);
      localSubtotal += price * qty;
    }
    final quote = pricing.quote;
    final subtotal = quote?.subtotal ?? localSubtotal;
    final discountTotal = quote?.discountTotal ?? 0;
    final total = quote?.orderTotal ?? localSubtotal;

    final parties = userState.parties;
    final events = userState.events
        .where((e) => e.eventStatus == EventStatus.upcoming)
        .toList();

    return SingleChildScrollView(
      child: ResponsiveContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () {
                RouterHelper.push(context, AppRoutes.orderHistory.name);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Text(
                  'View Order History >',
                  style: AppTypography.b5Regular.copyWith(
                    color: AppColors.text,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                decoration: AppCardDecoration.decoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Shopping Cart (${cartState.totalItems} items)',
                        style: AppTypography.h5Bold.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    ...cartProducts.asMap().entries.map((entry) {
                      final index = entry.key;
                      final product = entry.value;
                      final quantity = cartState.getQuantity(product.productId);
                      final price = productUnitPrice(
                        whp: product.whp,
                        mrp: product.mrp,
                      );
                      final imageUrl = product.imageUrls?.isNotEmpty == true
                          ? productImageUrl(product.imageUrls!.first)
                          : null;

                      return Column(
                        children: [
                          if (index > 0)
                            const Divider(height: 1, color: AppColors.grey200),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: _CartItemWidget(
                              imageUrl: imageUrl,
                              name: product.modelNo,
                              quantity: quantity,
                              price: price,
                              onQuantityChanged: (qty) {
                                ref
                                    .read(cartProvider.notifier)
                                    .updateQuantity(product.productId, qty);
                              },
                              onRemove: () {
                                ref
                                    .read(cartProvider.notifier)
                                    .removeFromCart(product.productId);
                              },
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                decoration: AppCardDecoration.decoration(),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Summary',
                        style: AppTypography.h5Bold.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      CustomDropdown<String>(
                        label: 'Order Type',
                        dropdownValues: availableOrderTypes
                            .map((e) => e.name)
                            .toList(),
                        value: selectedOrderType.value?.name,
                        onChanged: (value) {
                          selectedOrderType.value = availableOrderTypes
                              .firstWhereOrNull((e) => e.name == value);
                        },
                      ),
                      const SizedBox(height: 12),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Builder(
                          builder: (context) {
                            if (selectedOrderType.value !=
                                OrderType.visitOrder) {
                              return const SizedBox.shrink();
                            }
                            return Column(
                              children: [
                                InkWell(
                                  onTap: () async {
                                    selectedLocation.value =
                                        await locationService.getLocation();
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.grey100,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        if (selectedLocation.value == null)
                                          const Text('Allow Location Access')
                                        else
                                          Text(
                                            locationService.address ??
                                                'No location found',
                                            style: AppTypography.b5Regular
                                                .copyWith(
                                                  color: AppColors.primary,
                                                ),
                                          ),
                                        if (selectedLocation.value == null)
                                          const Icon(Icons.location_on)
                                        else
                                          const Icon(Icons.refresh),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                            );
                          },
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Builder(
                          builder: (context) {
                            if (selectedOrderType.value !=
                                OrderType.eventOrder) {
                              return const SizedBox.shrink();
                            }
                            if (events.isEmpty) {
                              return const Column(
                                children: [
                                  Text('No upcoming or ongoing events found'),
                                  SizedBox(height: 12),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                CustomDropdown<String>(
                                  label: 'Event',
                                  dropdownValues: events
                                      .map((e) => e.eventName)
                                      .toList(),
                                  value: selectedEvent.value?.eventName,
                                  onChanged: (value) {
                                    selectedEvent.value = events
                                        .firstWhereOrNull(
                                          (e) => e.eventName == value,
                                        );
                                  },
                                ),
                                const SizedBox(height: 12),
                              ],
                            );
                          },
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child:
                            ((userState.role == UserRoles.distributor ||
                                userState.role == UserRoles.salesman))
                            ? Column(
                                children: [
                                  CustomDropdown<String>(
                                    label: 'Party',
                                    dropdownValues: parties
                                        .map((e) => e.partyName)
                                        .toList(),
                                    value: selectedParty.value?.partyName,
                                    onChanged: (value) {
                                      selectedParty.value = parties
                                          .firstWhereOrNull(
                                            (e) => e.partyName == value,
                                          );
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              )
                            : const SizedBox.shrink(),
                      ),
                      InputBox(
                        hintText: 'Notes (Optional)',
                        controller: notesController,
                        showLabel: false,
                        borderRadius: 12,
                        multiLine: true,
                      ),
                      if (pricing.availableOffers.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          'Offers',
                          style: AppTypography.b5Medium.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...pricing.availableOffers.map((offer) {
                          final applied =
                              pricing.selectedOfferId == offer.offerId;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _OfferCard(
                              offer: offer,
                              isApplied: applied,
                              onTap: () {
                                ref
                                    .read(cartPricingProvider.notifier)
                                    .selectOffer(offer.offerId);
                              },
                            ),
                          );
                        }),
                      ],
                      const SizedBox(height: 12),
                      _PriceRow(label: 'Subtotal', amount: subtotal),
                      if (discountTotal > 0) ...[
                        const SizedBox(height: 8),
                        _PriceRow(
                          label: quote?.appliedOffer != null
                              ? 'Discount (${quote!.appliedOffer!.title})'
                              : 'Discount',
                          amount: discountTotal,
                          isDiscount: true,
                        ),
                      ],
                      const SizedBox(height: 8),
                      _PriceRow(label: 'Total', amount: total, isBold: true),
                      if (pricing.isLoading) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Updating prices…',
                          style: AppTypography.c1Regular.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      PrimaryButton(
                        text: 'CHECKOUT',
                        onPressed: () async {
                          isLoading.value = true;
                          final isSalesman =
                              userState.role == UserRoles.salesman;
                          final isDistributor =
                              userState.role == UserRoles.distributor;
                          if ((isSalesman || isDistributor) &&
                              selectedParty.value == null) {
                            CustomSnackBar.showSnack(
                              snackBarType: SnackBarType.error,
                              message: 'Please select party',
                            );
                            isLoading.value = false;
                            return;
                          }
                          if (selectedOrderType.value == OrderType.visitOrder &&
                              selectedLocation.value == null) {
                            CustomSnackBar.showSnack(
                              snackBarType: SnackBarType.error,
                              message: 'Location required for visit order',
                            );
                            isLoading.value = false;
                            return;
                          }

                          if (selectedOrderType.value == null) {
                            CustomSnackBar.showSnack(
                              snackBarType: SnackBarType.error,
                              message: 'Please select order type',
                            );
                            isLoading.value = false;
                            return;
                          }

                          await _createOrder(
                            selectedOrderType,
                            notesController.text.trim(),
                            selectedParty.value,
                            selectedEvent.value,
                            selectedLocation.value,
                          );
                          isLoading.value = false;
                        },
                        borderRadius: 12,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _CartItemWidget extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final int quantity;
  final double price;
  final void Function(int) onQuantityChanged;
  final VoidCallback onRemove;

  const _CartItemWidget({
    this.imageUrl,
    required this.name,
    required this.quantity,
    required this.price,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: AppColors.grey100,
            image: imageUrl != null
                ? DecorationImage(
                    image: NetworkImage(imageUrl!),
                    fit: BoxFit.contain,
                  )
                : null,
          ),
          child: imageUrl == null
              ? const Icon(
                  Icons.image_not_supported_outlined,
                  color: AppColors.grey400,
                )
              : null,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: AppTypography.b5Medium.copyWith(
                  color: AppColors.primary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              // Quantity Selector
              Row(
                children: [
                  _QuantityButton(
                    icon: Icons.remove,
                    onPressed: quantity > 1
                        ? () => onQuantityChanged(quantity - 1)
                        : null,
                  ),
                  Container(
                    width: 60,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.grey300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      quantity.toString(),
                      textAlign: TextAlign.center,
                      style: AppTypography.b5Medium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  _QuantityButton(
                    icon: Icons.add,
                    onPressed: () => onQuantityChanged(quantity + 1),
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 12),
              // Price
              Row(
                children: [
                  Text(
                    '₹ ${_formatPrice(price * quantity)}',
                    style: AppTypography.b5Bold.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Remove Icon
                  InkWell(
                    onTap: onRemove,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      child: const Icon(
                        Icons.close,
                        color: AppColors.primary400,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatPrice(double price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}

class _OfferCard extends StatelessWidget {
  final OfferModel offer;
  final bool isApplied;
  final VoidCallback onTap;

  const _OfferCard({
    required this.offer,
    required this.isApplied,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isApplied ? AppColors.successSoft : AppColors.grey100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isApplied ? AppColors.success : AppColors.grey300,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offer.title,
                    style: AppTypography.b5Medium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${offer.offerType.toUpperCase()} · Save ₹ ${_formatPrice(offer.discountAmount)}',
                    style: AppTypography.c1Regular.copyWith(
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              isApplied ? 'Applied' : 'Apply',
              style: AppTypography.b5Medium.copyWith(
                color: isApplied ? AppColors.success : AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(double price) {
    return price
        .toStringAsFixed(price.truncateToDouble() == price ? 0 : 2)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _QuantityButton({required this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: onPressed != null ? AppColors.primary : AppColors.grey300,
        borderRadius: BorderRadius.circular(4),
      ),
      child: IconButton(
        icon: Icon(icon, size: 16, color: AppColors.textOnPrimary),
        onPressed: onPressed,
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isBold;
  final bool isDiscount;

  const _PriceRow({
    required this.label,
    required this.amount,
    this.isBold = false,
    this.isDiscount = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDiscount ? AppColors.success : AppColors.primary;
    final style = isBold
        ? AppTypography.b4Bold.copyWith(color: color)
        : isDiscount
        ? AppTypography.b5Regular.copyWith(color: color)
        : AppTypography.b5Regular.copyWith(color: AppColors.grey700);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(
          isDiscount
              ? '− ₹ ${_formatPrice(amount)}'
              : '₹ ${_formatPrice(amount)}',
          style: style,
        ),
      ],
    );
  }

  String _formatPrice(double price) {
    return price
        .toStringAsFixed(price.truncateToDouble() == price ? 0 : 2)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }
}
