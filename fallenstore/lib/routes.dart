import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'pages/splash_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/products/product_list_page.dart';
import 'pages/products/product_form_page.dart';
import 'pages/cashier/cashier_page.dart';
import 'pages/transactions/transaction_history_page.dart';
import 'pages/finance/finance_page.dart';
import 'pages/customers/customer_list_page.dart';
import 'pages/customers/customer_detail_page.dart';

final GlobalKey<NavigatorState> _rootNavigator = GlobalKey<NavigatorState>();

final GoRouter router = GoRouter(
  navigatorKey: _rootNavigator,
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const DashboardPage(),
    ),
    GoRoute(
      path: '/products',
      builder: (context, state) => const ProductListPage(),
    ),
    GoRoute(
      path: '/products/add',
      builder: (context, state) => const ProductFormPage(),
    ),
    GoRoute(
      path: '/products/edit',
      builder: (context, state) {
        final productId = state.uri.queryParameters['id'] ?? '';
        return ProductFormPage(productId: productId);
      },
    ),
    GoRoute(
      path: '/cashier',
      builder: (context, state) => const CashierPage(),
    ),
    GoRoute(
      path: '/transactions',
      builder: (context, state) => const TransactionHistoryPage(),
    ),
    GoRoute(
      path: '/finance',
      builder: (context, state) => const FinancePage(),
    ),
    GoRoute(
      path: '/customers',
      builder: (context, state) => const CustomerListPage(),
    ),
    GoRoute(
      path: '/customers/detail',
      builder: (context, state) {
        final customerId = state.uri.queryParameters['id'] ?? '';
        return CustomerDetailPage(customerId: customerId);
      },
    ),
  ],
);
