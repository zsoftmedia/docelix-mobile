import 'package:docelix_mobileapp/config/api_constants.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/introPages/Intro_screen.dart';
import 'package:docelix_mobileapp/models/purchase_invoices_model.dart';
import 'package:docelix_mobileapp/ui/dashboard_ui/accounts_payable_screen.dart';
import 'package:docelix_mobileapp/ui/dashboard_ui/accounts_receivable_screen.dart';
import 'package:docelix_mobileapp/ui/customers_ui/add_customer_screen.dart';
import 'package:docelix_mobileapp/ui/inventory_ui/add_item_screen.dart';
import 'package:docelix_mobileapp/ui/accounting/general_ledger_screen.dart';
import 'package:docelix_mobileapp/ui/accounting/journal_entry_details_screen.dart';
import 'package:docelix_mobileapp/ui/add_ledger_account_screen.dart';
import 'package:docelix_mobileapp/ui/assets/asset_details_screen.dart';
import 'package:docelix_mobileapp/ui/assets/create_asset_screen.dart';
import 'package:docelix_mobileapp/ui/assets/fixed_assets_screen.dart';
import 'package:docelix_mobileapp/ui/assets/fleet_dashboard_screen.dart';
import 'package:docelix_mobileapp/ui/assets/inventory_screen.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_screen.dart';
import 'package:docelix_mobileapp/ui/assets/vehicles_screen.dart';
import 'package:docelix_mobileapp/ui/inventory_ui/catalogs_details_screen.dart';
import 'package:docelix_mobileapp/ui/inventory_ui/create_adjust_stock_screen.dart';
import 'package:docelix_mobileapp/ui/inventory_ui/edit_catalogs_screen.dart';
import 'package:docelix_mobileapp/ui/dashboard_ui/accounts_payable_details_screen.dart';
import 'package:docelix_mobileapp/ui/inventory_ui/catalogs_screen.dart';
import 'package:docelix_mobileapp/ui/create_purchase_invoice_manual_screen.dart';
import 'package:docelix_mobileapp/ui/review_purchase_invoice_screen.dart';
import 'package:docelix_mobileapp/ui/dashboard_ui/ledger_screen.dart';
import 'package:docelix_mobileapp/ui/dashboard_ui/profit_loss_screen.dart';
import 'package:docelix_mobileapp/ui/inventory_ui/stock_adjustment_screen.dart';
import 'package:docelix_mobileapp/ui/inventory_ui/stock_report_screen.dart';
import 'package:docelix_mobileapp/ui/customers_ui/customer_details_screen.dart';
import 'package:docelix_mobileapp/ui/customers_ui/customers_screen.dart';
import 'package:docelix_mobileapp/ui/create_purchase_invoices_screen.dart';
import 'package:docelix_mobileapp/ui/accounting/invoices_and_quotations_ui/create_quotation_screen.dart';
import 'package:docelix_mobileapp/ui/accounting/invoices_and_quotations_ui/edit_quotation_screen.dart';
import 'package:docelix_mobileapp/ui/accounting/invoices_and_quotations_ui/create_invoices_screen.dart';
import 'package:docelix_mobileapp/ui/dashboard_screen.dart';
import 'package:docelix_mobileapp/ui/edit_supplier_screen.dart';
import 'package:docelix_mobileapp/ui/invoice_archive_screen.dart';
import 'package:docelix_mobileapp/ui/purchase_invoices_details_screen.dart';
import 'package:docelix_mobileapp/ui/purchase_invoices_screen.dart';
import 'package:docelix_mobileapp/ui/accounting/invoices_and_quotations_ui/invoices_details_screen.dart';
import 'package:docelix_mobileapp/ui/accounting/invoices_and_quotations_ui/invoices_screen.dart';
import 'package:docelix_mobileapp/ui/land_screen.dart';
import 'package:docelix_mobileapp/ui/companies_screen.dart';
import 'package:docelix_mobileapp/ui/company_profile_screen.dart';
import 'package:docelix_mobileapp/ui/notification_screen.dart';
import 'package:docelix_mobileapp/ui/profile_screen.dart';
import 'package:docelix_mobileapp/ui/accounting/invoices_and_quotations_ui/quotation_details_screen.dart';
import 'package:docelix_mobileapp/ui/accounting/invoices_and_quotations_ui/quotation_screen.dart';
import 'package:docelix_mobileapp/ui/receivables_dashboard_screen.dart';
import 'package:docelix_mobileapp/ui/purchase_details_screen.dart';
import 'package:docelix_mobileapp/ui/scan_qr_screen.dart';
import 'package:docelix_mobileapp/ui/add_supplier_screen.dart';
import 'package:docelix_mobileapp/ui/search_screen.dart';
import 'package:docelix_mobileapp/ui/splash_screen.dart';
import 'package:docelix_mobileapp/ui/supplier_details_screen.dart';
import 'package:docelix_mobileapp/ui/suppliers_screen.dart';
import 'package:docelix_mobileapp/ui/transaction_screen.dart';
import 'package:docelix_mobileapp/ui/ui_auth/forgot_screen.dart';
import 'package:docelix_mobileapp/ui/ui_auth/login_screen.dart';
import 'package:docelix_mobileapp/ui/ui_auth/signup_screen.dart';
import 'package:docelix_mobileapp/ui/voice_recognition_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: ApiConstants.supabaseUrl,
    anonKey: ApiConstants.supabaseAnonKey,
  );

  await GetStorage.init();
  Get.put(ResponsiveService(), permanent: true);

  final box = GetStorage();

  final bool introCompleted = box.read('intro_completed') ?? false;

  runApp(MyApp(introCompleted: introCompleted));
}

class MyApp extends StatelessWidget {
  final bool introCompleted;

  const MyApp({super.key, required this.introCompleted});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return ResponsiveScope(
          child: child ?? const SizedBox.shrink(),
        );
      },

      // First time → Intro
      // Already completed → Splash
      home: introCompleted ? const SplashScreen() : const IntroScreen(),

      getPages: [
        GetPage(name: '/SplashScreen', page: () => const SplashScreen()),
        GetPage(name: '/LoginScreen', page: () => LoginScreen()),
        GetPage(name: '/RegisterScreen', page: () => SignUpScreen()),
        GetPage(name: '/ForgotPasswordScreen', page: () => ForgotPasswordScreen()),
        GetPage(name: '/LandScreen', page: () => LandScreen()),
        GetPage(name: '/DashboardScreen', page: () => DashboardScreen()),
        GetPage(name: '/IncomingInvoicesScreen', page: () => PurchaseInvoicesScreen(),),
        GetPage(name: '/CreateIncomingInvoicesScreen', page: () => CreatePurchaseInvoicesScreen(),),
        GetPage(name: '/CustomersScreen', page: () => CustomersScreen()),
        GetPage(name: '/CustomerDetailsScreen', page: () => CustomerDetailsScreen(),),
        GetPage(name: '/AddCustomersScreen', page: () => AddCustomerScreen()),
        GetPage(name: '/IncomingInvoicesDetailsScreen', page: () => PurchaseInvoicesDetailsScreen(invoice: Get.arguments as PurchaseInvoicesModel,),),
        GetPage(name: '/InvoicesScreen', page: () => InvoicesScreen()),
        GetPage(name: '/InvoicesDetailsScreen', page: () => InvoicesDetailsScreen(),),
        GetPage(name: '/CreateInvoiceScreen', page: () => CreateInvoiceScreen(),),
        GetPage(name: '/VoiceRecognitionScreen', page: () => VoiceRecognitionScreen(),),
        // Items List Screen ==> Catalogs Screen
        GetPage(name: '/CatalogsScreen', page: () => CatalogsScreen()),
        GetPage(name: '/scanQrScreen', page: () => ScanQrScreen()),
        GetPage(name: '/ProfileScreen', page: () => ProfileScreen()),
        GetPage(name: '/CompanyProfileScreen', page: () => const CompanyProfileScreen()),
        GetPage(name: '/CompaniesScreen', page: () => const CompaniesScreen()),
        GetPage(name: '/NotificationScreen', page: () => NotificationScreen()),
        GetPage(name: '/AddItemScreen', page: () => AddItemScreen()),
        GetPage(name: '/TransactionScreen', page: () => TransationScreen()),
        GetPage(name: '/AccountReceivableScreen', page: () => AccountsReceivableScreen(),),
        GetPage(name: '/AccountsPayableScreen', page: () => AccountsPayableScreen(),),
        GetPage(name: '/ReceivablesDashboardScreen', page: () => ReceivablesDashboardScreen(),),
        GetPage(name: '/FixedAssetsScreen', page: () => const FixedAssetsScreen(),),
        GetPage(name: '/CreateAssetScreen', page: () => const CreateAssetScreen(),),
        GetPage(name: '/AssetDetailsScreen', page: () => const AssetDetailsScreen(),),
        GetPage(name: '/GeneralLedgerScreen', page: () => const GeneralLedgerScreen(),),
        GetPage(name: '/JournalEntryDetailsScreen', page: () => const JournalEntryDetailsScreen(),),
        GetPage(name: '/InventoryScreen', page: () => const InventoryScreen(),),
        GetPage(name: '/VehiclesLogbookScreen', page: () => const VehiclesScreen(),),
        GetPage(name: '/VehicleDetailsScreen', page: () => const VehicleDetailsScreen(),),
        GetPage(name: '/FleetDashboardScreen', page: () => const FleetDashboardScreen(),),
        GetPage(name: '/SuppliersScreen', page: () => const SuppliersScreen(),),
        GetPage(name: '/AddSupplierScreen', page: () => const AddSupplierScreen(),),
        GetPage(name: '/EditSupplierScreen', page: () => const EditSupplierScreen(),),
        GetPage(name: '/SupplierDetailsScreen', page: () => const SupplierDetailsScreen(),),
        GetPage(name: '/AccountsPayableDetailsScreen', page: () => const AccountsPayableDetailsScreen(),),
        GetPage(name: '/PurchaseDetailsScreen', page: () => const PurchaseDetailsScreen(),),
        GetPage(name: '/InvoiceArchiveScreen', page: () => const InvoiceArchiveScreen(),),
        GetPage(name: '/QuotationScreen', page: () => const QuotationScreen(),),
        GetPage(name: '/QuotationDetailsScreen', page: () => const QuotationDetailsScreen(),),
        GetPage(name: '/CatalogsDetailsScreen', page: () => const CatalogsDetailsScreen(),),
        GetPage(name: '/EditCatalogsScreen', page: () => const EditCatalogsScreen(),),
        GetPage(name: '/StockAdjustmentScreen', page: () => const StockAdjustmentScreen(),),
        GetPage(name: '/CreateAdjustStockScreen', page: () => const CreateAdjustStockScreen(),),
        GetPage(name: '/StockReportScreen', page: () => const StockReportScreen(),),
        GetPage(name: '/CreateQuotationScreen', page: () => const CreateQuotationScreen(),),
        GetPage(name: '/EditQuotationScreen', page: () => const EditQuotationScreen(),),
        GetPage(name: '/SearchScreen', page: () => const SearchScreen(),),
        GetPage(name: '/ProfitLossScreen', page: () => const ProfitLossScreen(),),
        GetPage(name: '/LedgerScreen', page: () => const LedgerScreen(),),
        GetPage(name: '/AddLedgerAccountScreen', page: () => const AddLedgerAccountScreen(),),
        GetPage(name: '/CreatePurchaseInvoiceManualScreen', page: () => const CreatePurchaseInvoiceManualScreen(),),
        GetPage(name: '/ReviewPurchaseInvoiceScreen', page: () => const ReviewPurchaseInvoiceScreen(),),

      ],
    );
  }
}
