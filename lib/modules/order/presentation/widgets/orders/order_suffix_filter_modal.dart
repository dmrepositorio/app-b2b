import 'package:app_jspecas/modules/order/data/models/order_filters_model.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_filters.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderSuffixFilter extends StatelessWidget {
  const OrderSuffixFilter(BuildContext context, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    return DropdownButton<OrderStatus>(
      value: cubit.filters.status,
      onChanged: (OrderStatus? newValue) {
        cubit.updateFilters(
          filters: OrderFiltersModel.fromEntity(orderFilters: cubit.filters)
              .copyWith(
            status: newValue,
          ),
        );
      },
      items: OrderStatus.values.map<DropdownMenuItem<OrderStatus>>((value) {
        return DropdownMenuItem<OrderStatus>(
          value: value,
          child: Text(value.name),
        );
      }).toList(),
      isDense: true,
      dropdownColor: Theme.of(context).colorScheme.surface,
      iconEnabledColor: Theme.of(context).colorScheme.primary,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
      icon: Icon(
        Icons.chevron_right_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
