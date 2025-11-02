import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/utils/pdf_helper.dart';
import 'package:palmers/features/admin/domain/usecases/order/get_admin_orders_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/order/export_orders_pdf_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/order/update_order_status_use_case.dart';
import 'package:palmers/features/orders/domain/entities/order_entity.dart';
import 'admin_order_event.dart';
import 'admin_order_state.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminOrderBloc extends Bloc<AdminOrderEvent, AdminOrderState> {
  final GetAdminOrdersUseCase getAdminOrdersUseCase;
  final ExportOrdersPdfUseCase exportOrdersPdfUseCase;
  final UpdateOrderStatusUseCase updateOrderStatusUseCase;

  AdminOrderBloc({
    required this.getAdminOrdersUseCase,
    required this.exportOrdersPdfUseCase,
    required this.updateOrderStatusUseCase,
  }) : super(AdminOrderInitialState()) {
    on<LoadAdminOrdersEvent>(_onLoadAdminOrders);
    on<LoadMoreAdminOrdersEvent>(_onLoadMoreAdminOrders);
    on<RefreshAdminOrdersEvent>(_onRefreshAdminOrders);
    on<ExportOrdersPdfEvent>(_onExportOrdersPdf);
    on<UpdateOrderStatusInListEvent>(_onUpdateOrderStatusInList);
  }

  Future<void> _onLoadAdminOrders(
    LoadAdminOrdersEvent event,
    Emitter<AdminOrderState> emit,
  ) async {
    if (event.refresh || state is AdminOrderInitialState) {
      emit(const AdminOrderLoadingState());
    }

    final result = await getAdminOrdersUseCase(
      GetAdminOrdersParams(
        cursor: event.refresh
            ? null
            : (state is AdminOrderLoadedState
                  ? (state as AdminOrderLoadedState).nextCursor
                  : null),
        search: event.search,
        status: event.status,
        dateFrom: event.dateFrom,
        dateTo: event.dateTo,
        userId: event.userId,
      ),
    );

    result.fold(
      (failure) {
        final existingData = state is AdminOrderLoadedState
            ? state as AdminOrderLoadedState
            : null;
        emit(
          AdminOrderErrorState(
            failure.message,
            existingOrders: existingData?.orders,
          ),
        );
      },
      (orders) {
        if (event.refresh || state is AdminOrderInitialState) {
          emit(
            AdminOrderLoadedState(
              orders: orders,
              hasMore: orders.length >= 15,
              nextCursor: orders.isNotEmpty ? orders.last.id : null,
              currentSearch: event.search,
              currentStatus: event.status,
              currentDateFrom: event.dateFrom,
              currentDateTo: event.dateTo,
              currentUserId: event.userId,
            ),
          );
        } else if (state is AdminOrderLoadedState) {
          final currentState = state as AdminOrderLoadedState;
          final updatedOrders = [...currentState.orders, ...orders];
          emit(
            currentState.copyWith(
              orders: updatedOrders,
              hasMore: orders.length >= 15,
              isLoadingMore: false,
              nextCursor: orders.isNotEmpty ? orders.last.id : null,
            ),
          );
        }
      },
    );
  }

  Future<void> _onLoadMoreAdminOrders(
    LoadMoreAdminOrdersEvent event,
    Emitter<AdminOrderState> emit,
  ) async {
    if (state is AdminOrderLoadedState) {
      final currentState = state as AdminOrderLoadedState;
      if (!currentState.hasMore || currentState.isLoadingMore) return;

      emit(currentState.copyWith(isLoadingMore: true));

      final result = await getAdminOrdersUseCase(
        GetAdminOrdersParams(
          cursor: currentState.nextCursor,
          search: currentState.currentSearch,
          status: currentState.currentStatus,
          dateFrom: currentState.currentDateFrom,
          dateTo: currentState.currentDateTo,
          userId: currentState.currentUserId,
        ),
      );

      result.fold(
        (failure) {
          emit(
            AdminOrderErrorState(
              failure.message,
              existingOrders: currentState.orders,
            ),
          );
        },
        (orders) {
          final updatedOrders = [...currentState.orders, ...orders];
          emit(
            currentState.copyWith(
              orders: updatedOrders,
              hasMore: orders.length >= 15,
              isLoadingMore: false,
              nextCursor: orders.isNotEmpty ? orders.last.id : null,
            ),
          );
        },
      );
    }
  }

  Future<void> _onRefreshAdminOrders(
    RefreshAdminOrdersEvent event,
    Emitter<AdminOrderState> emit,
  ) async {
    emit(AdminOrderInitialState());
    add(
      LoadAdminOrdersEvent(
        refresh: true,
        search: event.search,
        status: event.status,
        dateFrom: event.dateFrom,
        dateTo: event.dateTo,
        userId: event.userId,
      ),
    );
  }

  Future<void> _onExportOrdersPdf(
    ExportOrdersPdfEvent event,
    Emitter<AdminOrderState> emit,
  ) async {
    final previousState = state;

    emit(const AdminOrderLoadingState());

    try {
      final result = await exportOrdersPdfUseCase(
        ExportOrdersPdfParams(filters: event.filters),
      );

      await result.fold(
        (failure) async {
          if (!emit.isDone) {
            if (previousState is AdminOrderLoadedState) {
              emit(previousState);
            } else {
              emit(AdminOrderErrorState(failure.message));
            }
          }
        },
        (pdfBytes) async {
          try {
            final filename = _generatePdfFilename(event.filters);

            final pdfResult = await PdfHelper.saveAndHandlePdf(
              pdfBytes,
              filename: filename,
              title:
                  'Laporan Pesanan - ${DateTime.now().toString().substring(0, 19)}',
              openMode: PdfOpenMode.open,
            );

            if (!emit.isDone) {
              if (pdfResult.success) {
                emit(AdminOrderActionSuccessState(message: pdfResult.message));

                await Future.delayed(const Duration(milliseconds: 100));
                if (previousState is AdminOrderLoadedState && !emit.isDone) {
                  emit(previousState);
                }
              } else {
                if (previousState is AdminOrderLoadedState) {
                  emit(previousState);
                } else {
                  emit(AdminOrderErrorState(pdfResult.message));
                }
              }
            }
          } catch (e) {
            if (!emit.isDone) {
              if (previousState is AdminOrderLoadedState) {
                emit(previousState);
              } else {
                emit(AdminOrderErrorState('Error saat menangani PDF: $e'));
              }
            }
          }
        },
      );
    } catch (e) {
      if (!emit.isDone) {
        if (previousState is AdminOrderLoadedState) {
          emit(previousState);
        } else {
          emit(AdminOrderErrorState('Terjadi kesalahan: $e'));
        }
      }
    }
  }

  String _generatePdfFilename(Map<String, dynamic> filters) {
    final parts = <String>['laporan-pesanan'];

    if (filters['status'] != null) {
      parts.add('status-${filters['status']}');
    }

    if (filters['date_from'] != null && filters['date_to'] != null) {
      final dateFrom = filters['date_from'].toString().replaceAll('-', '');
      final dateTo = filters['date_to'].toString().replaceAll('-', '');
      parts.add('${dateFrom}_to_$dateTo');
    } else if (filters['date_from'] != null) {
      final dateFrom = filters['date_from'].toString().replaceAll('-', '');
      parts.add('from_$dateFrom');
    } else if (filters['date_to'] != null) {
      final dateTo = filters['date_to'].toString().replaceAll('-', '');
      parts.add('until_$dateTo');
    }

    if (filters['user_id'] != null) {
      parts.add('user-${filters['user_id']}');
    }

    final timestamp = DateTime.now();
    final timeStr =
        '${timestamp.year}${timestamp.month.toString().padLeft(2, '0')}${timestamp.day.toString().padLeft(2, '0')}_${timestamp.hour.toString().padLeft(2, '0')}${timestamp.minute.toString().padLeft(2, '0')}';

    return '${parts.join('-')}_$timeStr.pdf';
  }

  Future<void> _onUpdateOrderStatusInList(
    UpdateOrderStatusInListEvent event,
    Emitter<AdminOrderState> emit,
  ) async {
    if (state is! AdminOrderLoadedState) return;

    final currentState = state as AdminOrderLoadedState;

    try {
      final result = await updateOrderStatusUseCase(
        UpdateOrderStatusParams(id: event.orderId, status: event.status),
      );

      await result.fold(
        (failure) async {
          if (!emit.isDone) {
            emit(
              AdminOrderErrorState(
                failure.message,
                existingOrders: currentState.orders,
              ),
            );
          }
        },
        (updatedOrderDetail) async {
          final updatedOrders = currentState.orders.map((order) {
            if (order.id.toString() == event.orderId) {
              return order.copyWith(
                status: updatedOrderDetail.status,
                updatedAt: updatedOrderDetail.updatedAt,
                isPaid: updatedOrderDetail.isPaid,
                canBeCancelled: updatedOrderDetail.canBeCancelled,
              );
            }
            return order;
          }).toList();

          if (!emit.isDone) {
            emit(currentState.copyWith(orders: updatedOrders));
          }
        },
      );
    } catch (e) {
      if (!emit.isDone) {
        emit(
          AdminOrderErrorState(
            'Terjadi kesalahan saat memperbarui status: $e',
            existingOrders: currentState.orders,
          ),
        );
      }
    }
  }

  OrderStatusEntity _createStatusEntity(String statusValue) {
    switch (statusValue) {
      case 'pending':
        return const OrderStatusEntity(
          value: 'pending',
          label: 'Menunggu Pembayaran',
          color: '#FF9800',
        );
      case 'paid':
        return const OrderStatusEntity(
          value: 'paid',
          label: 'Sudah Dibayar',
          color: '#2196F3',
        );
      case 'processing':
        return const OrderStatusEntity(
          value: 'processing',
          label: 'Sedang Diproses',
          color: '#9C27B0',
        );
      case 'shipped':
        return const OrderStatusEntity(
          value: 'shipped',
          label: 'Sedang Dikirim',
          color: '#3F51B5',
        );
      case 'delivered':
        return const OrderStatusEntity(
          value: 'delivered',
          label: 'Sudah Diterima',
          color: '#4CAF50',
        );
      case 'cancelled':
        return const OrderStatusEntity(
          value: 'cancelled',
          label: 'Dibatalkan',
          color: '#F44336',
        );
      case 'failed':
        return const OrderStatusEntity(
          value: 'failed',
          label: 'Gagal',
          color: '#F44336',
        );
      default:
        return OrderStatusEntity(
          value: statusValue,
          label: statusValue,
          color: '#9E9E9E',
        );
    }
  }
}
