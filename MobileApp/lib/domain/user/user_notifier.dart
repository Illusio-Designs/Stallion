import 'dart:io';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../constants/user_roles.dart';
import '../../data/models/party_model.dart';
import '../../data/models/salesman_expense.dart';
import '../../data/repo/distributor_repo.dart';
import '../../data/repo/event_repo.dart';
import '../../data/repo/party_repo.dart';
import '../../data/repo/salesman_repo.dart';
import '../../data/repo/user_repo.dart';
import 'user_state.dart';

class UserNotifier extends StateNotifier<UserState> {
  final UserRepo userRepo;
  final PartyRepo partyRepo;
  final SalesmanRepo salesmanRepo;
  final DistributorRepo distributorRepo;
  final EventRepo eventRepo;

  UserNotifier({
    required this.userRepo,
    required this.partyRepo,
    required this.salesmanRepo,
    required this.distributorRepo,
    required this.eventRepo,
  }) : super(const UserState());

  Future<void> getCurrentUser() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final user = await userRepo.getUser();
    final roles = await userRepo.getRoles();
    if (user != null) {
      final party = await partyRepo.getParty();
      final salesman = await salesmanRepo.getSalesmen();
      final distributor = await distributorRepo.getDistributors();
      final savedRole = await userRepo.sharedPrefService.getRole();
      final role = selectMobileRole(
        roles?.map((assignment) => assignment.roleName) ?? const [],
        preferred: savedRole,
      );
      if (role != null && role.roleName != savedRole) {
        await userRepo.sharedPrefService.setRole(role.roleName);
      }
      List<PartyModel> parties = [];
      if (salesman != null) {
        parties = await partyRepo.getMyParties();
      } else if (distributor != null) {
        parties = await distributorRepo.getParties();
      }
      final events = await eventRepo.getEvents();
      state = state.copyWith(
        currentUser: user,
        role: role,
        clearRole: role == null,
        party: party,
        salesman: salesman,
        distributor: distributor,
        parties: parties,
        events: events,
        isLoading: false,
      );
    } else {
      state = state.copyWith(
        isLoading: false,
        errorMessage: userRepo.errorMessage,
        clearRole: true,
      );
    }
  }

  Future<bool> updateUser({
    String? fullName,
    String? email,
    String? phone,
    String? profileImage,
    String? address,
    String? countryId,
    String? stateId,
    String? cityId,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final success = await userRepo.updateUser(
      fullName: fullName,
      email: email,
      phone: phone,
      profileImage: profileImage,
      address: address,
      countryId: countryId,
      stateId: stateId,
      cityId: cityId,
    );
    if (success) {
      await getCurrentUser();
      state = state.copyWith(isLoading: false);
      return true;
    } else {
      state = state.copyWith(
        isLoading: false,
        errorMessage: userRepo.errorMessage,
      );
      return false;
    }
  }

  Future<bool> uploadProfileImage(File imageFile) async {
    if (state.currentUser == null) {
      state = state.copyWith(errorMessage: 'User not loaded');
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    final success = await userRepo.uploadProfileImage(imageFile: imageFile);
    if (success) {
      await getCurrentUser();
      state = state.copyWith(isLoading: false);
      return true;
    } else {
      state = state.copyWith(
        isLoading: false,
        errorMessage: userRepo.errorMessage,
      );
      return false;
    }
  }

  Future<void> getSalesmanExpenses() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final expenses = await salesmanRepo.getSalesmanExpenses();
    if (expenses.isNotEmpty) {
      state = state.copyWith(salesmanExpenses: expenses, isLoading: false);
    } else {
      state = state.copyWith(
        isLoading: false,
        errorMessage: salesmanRepo.errorMessage,
      );
    }
  }

  Future<bool> createSalesmanExpense({
    required DateTime expenseDate,
    required double expenseAmount,
    String? expenseDescription,
    required SalesmanExpenseType expenseType,
    List<String>? images,
    double? kilometers,
  }) async {
    final expense = await salesmanRepo.createSalesmanExpense(
      expenseDate: expenseDate,
      expenseAmount: expenseAmount,
      expenseDescription: expenseDescription,
      expenseType: expenseType,
      images: images,
      kilometers: kilometers,
    );
    if (expense != null) {
      final expenses = await salesmanRepo.getSalesmanExpenses();
      state = state.copyWith(salesmanExpenses: expenses, isLoading: false);
      return true;
    } else {
      state = state.copyWith(
        isLoading: false,
        errorMessage: salesmanRepo.errorMessage,
      );
      return false;
    }
  }

  Future<bool> updateSalesmanExpense({
    required String expenseId,
    required DateTime expenseDate,
    required double expenseAmount,
    String? expenseDescription,
    required SalesmanExpenseType expenseType,
    List<String>? images,
    double? kilometers,
  }) async {
    final success = await salesmanRepo.updateSalesmanExpense(
      expenseId: expenseId,
      expenseDate: expenseDate,
      expenseAmount: expenseAmount,
      expenseDescription: expenseDescription,
      expenseType: expenseType,
      images: images,
      kilometers: kilometers,
    );
    if (success) {
      final expenses = await salesmanRepo.getSalesmanExpenses();
      state = state.copyWith(salesmanExpenses: expenses);
      return true;
    } else {
      state = state.copyWith(errorMessage: salesmanRepo.errorMessage);
      return false;
    }
  }

  Future<bool> deleteSalesmanExpense(String expenseId) async {
    final success = await salesmanRepo.deleteSalesmanExpense(expenseId);
    if (success) {
      final expenses = await salesmanRepo.getSalesmanExpenses();
      state = state.copyWith(salesmanExpenses: expenses);
      return true;
    } else {
      state = state.copyWith(errorMessage: salesmanRepo.errorMessage);
      return false;
    }
  }

  /// Uploads expense bill images and returns the list of image URLs.
  /// Use these URLs when creating or updating an expense.
  Future<List<String>> uploadExpenseImagesAndGetUrls(
    List<File> imageFiles,
  ) async {
    if (imageFiles.isEmpty) return [];
    return salesmanRepo.uploadImages(imageFiles: imageFiles);
  }

  Future<void> uploadSalesmanExpenseImages({
    required List<File> imageFiles,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final images = await salesmanRepo.uploadImages(imageFiles: imageFiles);
    if (images.isNotEmpty) {
      final expenses = await salesmanRepo.getSalesmanExpenses();
      state = state.copyWith(salesmanExpenses: expenses, isLoading: false);
    } else {
      state = state.copyWith(
        isLoading: false,
        errorMessage: salesmanRepo.errorMessage,
      );
    }
  }
}
