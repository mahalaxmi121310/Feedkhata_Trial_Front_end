/// Centralised user-facing strings. Marathi/Hindi can be added later.
abstract final class AppStrings {
  static const String appName = 'Feedkhata';

  // Tabs
  static const String home = 'Home';
  static const String sales = 'Sales';
  static const String purchases = 'Purchases';
  static const String stock = 'Stock';
  static const String more = 'More';

  // More menu
  static const String customers = 'Customers';
  static const String suppliers = 'Suppliers';
  static const String books = 'Books';
  static const String reports = 'Reports';
  static const String settings = 'Settings';

  // Auth
  static const String login = 'Login';
  static const String loginSubtitle = 'Your cattle-feed shop, in one book';
  static const String welcomeBack = 'Welcome back';
  static const String signInToManage = 'Sign in to manage your shop';
  static const String email = 'Email';
  static const String phone = 'Phone';
  static const String password = 'Password';
  static const String showPassword = 'Show password';
  static const String hidePassword = 'Hide password';
  static const String loginButton = 'Log in';
  static const String signingIn = 'Signing in…';
  static const String logout = 'Log out';
  static const String logoutTitle = 'Log out?';
  static const String logoutConfirm = 'You’ll need to sign in again.';
  static const String loginCredentialsRequired =
      'Email and password are required';
  static const String loginInvalidCredentials =
      'Email or password is wrong. Check and try again.';

  // Dashboard
  static const String todaySales = 'Today’s sales';
  static const String totalDues = 'Customer dues';
  static const String lowStock = 'Low stock';
  static const String cashBalance = 'Cash balance';
  static const String upiBalance = 'UPI balance';
  static const String monthProfit = 'Month profit';
  static const String stockValue = 'Stock value';
  static const String quickActions = 'Quick actions';
  static const String newSale = 'New sale';
  static const String newPurchase = 'New purchase';
  static const String addCustomer = 'Add customer';
  static const String receivePayment = 'Receive payment';
  static const String recentTransactions = 'Recent transactions';
  static const String lowStockProducts = 'Low-stock alerts';
  static const String walkIn = 'Walk-in';
  static const String goodMorning = 'Good morning';
  static const String goodAfternoon = 'Good afternoon';
  static const String goodEvening = 'Good evening';
  static String greeting(String salutation, String? name) =>
      name == null || name.isEmpty ? '$salutation 👋' : '$salutation, $name 👋';
  static String transactionsToday(int count) => count == 1
      ? '1 transaction today'
      : '$count transactions today';
  static const String sevenDayTrend = '7-day trend';
  static const String notifications = 'Notifications';
  static const String noNotifications = 'You’re all caught up';
  static String lowStockNotice(int count) => count == 1
      ? '1 product is running low'
      : '$count products are running low';
  static String itemsCount(int count) => count == 1 ? '1 item' : '$count items';
  static const String statusOut = 'Out';
  static const String statusLow = 'Low';
  static String stockVsLimit(String stock, String limit) =>
      'Stock $stock / Limit $limit';

  // Common
  static const String retry = 'Retry';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String search = 'Search';
  static const String loading = 'Loading…';
  static const String noData = 'Nothing here yet';
  static const String somethingWentWrong = 'Something went wrong';
  static const String emDash = '—';

  // Payment modes
  static const String cash = 'Cash';
  static const String upi = 'UPI';
  static const String credit = 'Credit';

  // Status badges
  static const String statusDue = 'Due';
  static const String statusPaid = 'Paid';
  static const String statusLowStock = 'Low stock';
  static const String statusVoided = 'Voided';

  // Form labels / helpers
  static const String selectDate = 'Select date';
  static const String searchHint = 'Type to search…';
  static const String loadMore = 'Load more';
  static const String noResults = 'No matching results';
  static const String selectItem = 'Select';
  static const String rupeePrefix = '₹';

  // Validation
  static String fieldRequired(String label) => '$label is required';
  static const String invalidName = 'Enter a name between 1 and 160 characters';
  static const String invalidPhone =
      'Enter a valid 10-digit mobile number starting with 6–9';
  static const String invalidEmail = 'Enter a valid email address';
  static const String invalidPassword = 'Password must be at least 6 characters';
  static const String invalidQuantity = 'Enter a quantity greater than 0';
  static const String invalidQuantityDecimals =
      'Quantity can have at most 3 decimal places';
  static const String invalidMoney = 'Enter an amount of 0 or more';
  static const String invalidMoneyDecimals =
      'Amount can have at most 2 decimal places';
  static const String invalidPositiveMoney = 'Enter an amount greater than 0';
  static String invalidPaidAmount(String total) =>
      'Paid amount must be between 0 and $total';
  static String invalidPaymentAmount(String maxDue) =>
      'Amount must be greater than 0 and at most $maxDue';
  static String invalidDiscount(String subtotal) =>
      'Discount must be between 0 and $subtotal';
  static const String invalidReason =
      'Reason must be between 1 and 255 characters';
  static const String invalidLanguage = 'Select a valid language';
  static const String creditPaidMustBeZero =
      'Credit sale paid amount must be 0';
  static const String creditPurchasePaidMustBeZero =
      'Credit purchase paid amount must be 0';
  static const String invalidPurchaseItem =
      'Enter a valid quantity and prices for each item';
  static const String adjustmentDateInFuture =
      'Adjustment date cannot be in the future';

  // Business / API errors
  static const String insufficientStock =
      'Not enough stock for this sale. Reduce quantity or pick another product.';
  static const String batchAlreadySold =
      'This purchase batch was already used in a sale and cannot be changed.';
  static const String creditRequiresCustomer =
      'Credit sales require a customer. Select a customer or change payment mode.';
  static const String paymentExceedsDue =
      'Payment amount cannot exceed the outstanding due.';
  static const String cannotDeleteNonzeroBalance =
      'Cannot delete a party with a non-zero balance. Settle dues first.';

  // Errors
  static const String networkError = 'Unable to connect. Check your internet.';
  static const String unauthorizedError = 'Session expired. Please sign in again.';
  static const String validationError = 'Please check the highlighted fields.';
  static const String unknownError = 'An unexpected error occurred.';

  // Snackbar
  static const String successGeneric = 'Saved successfully';
  static const String paymentReceived = 'Payment received';
  static const String paymentPaid = 'Payment recorded';
  static const String customerSaved = 'Customer saved';
  static const String customerDeleted = 'Customer deleted';
  static const String supplierSaved = 'Supplier saved';
  static const String supplierDeleted = 'Supplier deleted';

  // Customers
  static const String editCustomer = 'Edit Customer';
  static const String customerDetail = 'Customer';
  static const String duesOnly = 'Dues only';
  static const String noCustomers = 'No customers yet';
  static const String noCustomersFiltered = 'No customers match your filters';
  static const String name = 'Name';
  static const String village = 'Village';
  static const String address = 'Address';
  static const String notes = 'Notes';
  static const String dueAmount = 'Due';
  static const String ledger = 'Ledger';
  static const String noDue = 'No due';
  static const String amount = 'Amount';
  static const String paymentMode = 'Payment mode';
  static const String paymentDate = 'Payment date';
  static const String note = 'Note';
  static const String discardChanges = 'Discard changes?';
  static const String discardChangesMessage =
      'You have unsaved changes. Leave without saving?';
  static const String discard = 'Discard';
  static const String deleteCustomer = 'Delete customer?';
  static const String deleteCustomerMessage =
      'This customer will be removed permanently.';
  static const String cannotDeleteCustomerTitle = 'Cannot delete';
  static const String callFailed = 'Unable to open the phone dialer';
  static const String call = 'Call';
  static const String totalDueLabel = 'Total due';
  static const String totalPayableLabel = 'Total payable';
  static const String outstanding = 'outstanding';
  static const String balShort = 'Bal';
  static const String currentBalance = 'Current balance';
  static const String all = 'All';
  static const String settled = 'Settled';
  static String dueTag(String amount) => 'Due $amount';
  static String payableTag(String amount) => 'Payable $amount';
  static const String noLedgerEntries = 'No ledger entries yet';
  static const String noSalesForCustomer = 'No sales for this customer';
  static const String debit = 'Debit';
  static const String creditLabel = 'Credit';
  static const String balance = 'Balance';

  // Suppliers
  static const String addSupplier = 'Add Supplier';
  static const String editSupplier = 'Edit Supplier';
  static const String supplierDetail = 'Supplier';
  static const String payableAmount = 'Payable';
  static const String payableOnly = 'Payable only';
  static const String noPayable = 'No payable';
  static const String paySupplier = 'Pay supplier';
  static const String noSuppliers = 'No suppliers yet';
  static const String noSuppliersFiltered = 'No suppliers match your filters';
  static const String deleteSupplier = 'Delete supplier?';
  static const String deleteSupplierMessage =
      'This supplier will be removed permanently.';
  static const String cannotDeleteSupplierTitle = 'Cannot delete';
  static const String noPurchasesForSupplier = 'No purchases for this supplier';

  // Products / Stock
  static const String addProduct = 'Add product';
  static const String editProduct = 'Edit Product';
  static const String productDetail = 'Product';
  static const String noProducts = 'No products yet';
  static const String noProductsFiltered = 'No products match your search';
  static const String brand = 'Brand';
  static const String unit = 'Unit';
  static const String unitBag = 'Bag';
  static const String unitKg = 'Kg';
  static const String lowStockLimit = 'Low-stock limit';
  static const String totalStock = 'Total stock';
  static const String currentPrice = 'Current price';
  static const String nextPrice = 'Next price';
  static const String overview = 'Overview';
  static const String batches = 'Batches';
  static const String history = 'History';
  static const String activeOnly = 'Active only';
  static const String adjustStock = 'Adjust stock';
  static const String inStock = 'In stock';
  static const String selling = 'Selling';
  static const String edit = 'Edit';
  static const String activateAction = 'Activate product';
  static const String deactivateAction = 'Deactivate product';
  static const String qtyChange = 'Qty change';
  static const String qtyChangeHelper = '+ add / − remove';
  static const String reason = 'Reason';
  static const String adjustmentDate = 'Adjustment date';
  static const String productSaved = 'Product saved';
  static const String stockAdjusted = 'Stock adjusted';
  static const String statusActive = 'Active';
  static const String statusInactive = 'Inactive';
  static const String activateProduct = 'Activate product?';
  static const String deactivateProduct = 'Deactivate product?';
  static const String activateProductMessage =
      'This product will appear in sales again.';
  static const String deactivateProductMessage =
      'Inactive products cannot be sold until activated again.';
  static const String noBatches = 'No batches yet';
  static const String noStockHistory = 'No stock movements yet';
  static const String purchasePrice = 'Purchase price';
  static const String sellingPrice = 'Selling price';
  static const String marginPerUnit = 'Margin per unit';
  static const String remaining = 'Remaining';
  static const String invalidLowStockLimit =
      'Enter 0 or more with at most 3 decimal places';
  static const String invalidQtyChange =
      'Enter a non-zero quantity with at most 3 decimal places';
  static String nextPriceAfter(String price, String qty) =>
      'Next price: $price after $qty';
  static String remainingOfPurchased(String remaining, String purchased) =>
      '$remaining of $purchased';
  static String invalidNegativeAdjustment(String remaining) =>
      'Cannot remove more than $remaining remaining';
  static String invalidPositiveAdjustment(String max) =>
      'Cannot add more than $max (purchased minus remaining)';
  static const String historyPurchase = 'Purchase in';
  static const String historySale = 'Sale out';
  static const String historyAdjustment = 'Adjustment';

  // Sales / New Sale
  static const String walkInCustomer = 'Walk-in customer';
  static const String selectCustomer = 'Customer';
  static const String addNewCustomer = 'Add new customer';
  static const String saleDate = 'Sale date';
  static const String items = 'Items';
  static const String addProductToSale = 'Add product';
  static const String selectProduct = 'Select product';
  static const String qty = 'Qty';
  static const String rate = 'Rate';
  static const String lineTotal = 'Line total';
  static const String rateChanged = 'Rate changed';
  static const String subtotal = 'Subtotal';
  static const String discount = 'Discount';
  static const String grandTotal = 'Grand total';
  static const String profit = 'Profit';
  static const String tapToRevealProfit = 'Tap to show profit';
  static const String paidAmount = 'Paid amount';
  static const String saveSale = 'Save sale';
  static const String confirmSale = 'Confirm sale';
  static const String confirmSaleMessage =
      'Save this sale? Stock and customer dues will update.';
  static const String discardSaleItems = 'Discard sale?';
  static const String discardSaleItemsMessage =
      'You have products in the cart. Leave without saving?';
  static const String saleSaved = 'Sale saved';
  static const String shareBill = 'Share bill';
  static const String shareBillStub = 'Sharing will be available soon';
  static const String viewSale = 'View sale';
  static const String saleSuccess = 'Sale complete';
  static const String received = 'Received';
  static const String backToDashboard = 'Back to dashboard';
  static const String total = 'Total';
  static const String continueLabel = 'Continue';
  static const String invoiceNo = 'Invoice';
  static const String noSaleItems = 'Add at least one product';
  static const String previewFailed = 'Could not calculate batch prices';
  static const String stockAboveAvailable =
      'Quantity is above available stock';
  static String availableStockLabel(String qty) => 'Available: $qty';
  static String currentDueLabel(String amount) => 'Current due: $amount';
  static String dueOnSale(String amount) => 'Due: $amount';
  static String productStockPrice(String stock, String price) =>
      'Stock $stock · $price';
  static const String customerRequiredForDue =
      'Select a customer when paid amount is less than total';
  static const String customerRequiredForCredit =
      'Select a customer for credit sales';
  static const String walkInMustPayFull =
      'Walk-in sales must be paid in full (Cash or UPI)';

  // Sales list / detail
  static const String noSales = 'No sales yet';
  static const String noSalesFiltered = 'No sales match your filters';
  static const String saleDetail = 'Sale';
  static const String allPaymentModes = 'All';
  static const String allCustomers = 'All customers';
  static const String dateToday = 'Today';
  static const String dateLast7Days = '7 days';
  static const String dateThisMonth = 'This month';
  static const String dateCustom = 'Custom';
  static const String voidSale = 'Void sale';
  static const String voidSaleConfirmTitle = 'Void this sale?';
  static const String voidSaleConfirmMessage =
      'Stock will be restored and customer balances reversed. This cannot be undone.';
  static const String saleVoided = 'Sale voided';
  static String salesFilterCount(int count) =>
      count == 1 ? '1 sale' : '$count sales';
  static String salesFilterTotal(String amount) => 'Total $amount';

  // Purchases list / form / detail
  static const String noPurchases = 'No purchases yet';
  static const String noPurchasesFiltered = 'No purchases match your filters';
  static const String purchaseDetail = 'Purchase';
  static const String editPurchase = 'Edit Purchase';
  static const String purchaseDate = 'Purchase date';
  static const String selectSupplier = 'Supplier';
  static const String allSuppliers = 'All suppliers';
  static const String addProductToPurchase = 'Add product';
  static const String noPurchaseItems = 'Add at least one product';
  static const String savePurchase = 'Save purchase';
  static const String confirmPurchase = 'Confirm purchase?';
  static const String confirmPurchaseMessage =
      'Save this purchase? Stock and supplier payable will update.';
  static const String discardPurchaseItems = 'Discard purchase?';
  static const String discardPurchaseItemsMessage =
      'You have products in the cart. Leave without saving?';
  static const String purchaseSaved = 'Purchase saved';
  static const String purchaseDeleted = 'Purchase deleted';
  static const String deletePurchase = 'Delete purchase?';
  static const String deletePurchaseMessage =
      'This purchase and its batches will be removed. Stock and balances will reverse.';
  static const String cannotModifyPurchaseTitle = 'Cannot change purchase';
  static const String cannotModifyPurchaseMessage =
      'Stock from this purchase was already sold. Edit and delete are only allowed when no bags from these batches have been sold.';
  static const String supplierRequired = 'Select a supplier';
  static const String sellingBelowPurchase =
      'Selling price is lower than purchase price';
  static String previousBatchPrices(String buy, String sell) =>
      'Previous batch: buy $buy · sell $sell';
  static String currentPayableLabel(String amount) =>
      'Current payable: $amount';
  static String payableOnPurchase(String amount) => 'Payable: $amount';
  static String purchasesFilterCount(int count) =>
      count == 1 ? '1 purchase' : '$count purchases';
  static String purchasesFilterTotal(String amount) => 'Total $amount';
  static const String createdBatches = 'Created batches';
  static const String qtyPurchasedLabel = 'Purchased';

  // Books
  static const String openingBalance = 'Opening';
  static const String closingBalance = 'Closing';
  static const String totalIn = 'Total in';
  static const String totalOut = 'Total out';
  static const String totalDue = 'Total due';
  static const String noBookEntries = 'No entries in this period';
  static const String noCreditDues = 'No dues or payables';
  static const String bookSourceSale = 'Sale';
  static const String bookSourcePurchase = 'Purchase';
  static const String bookSourcePayment = 'Payment';
  static const String walkInParty = 'Walk-in';

  // Reports
  static const String salesSummary = 'Sales Summary';
  static const String purchaseSummary = 'Purchase Summary';
  static const String profitReport = 'Profit';
  static const String topProducts = 'Top Products';
  static const String topCustomers = 'Top Customers';
  static const String duesReport = 'Dues';
  static const String lowStockReport = 'Low Stock';
  static const String stockValuation = 'Stock Valuation';
  static const String batchWiseSales = 'Batch-wise Sales';
  static const String exportShare = 'Export / Share';
  static const String exportShareStub = 'Export and share will be available soon';
  static const String nothingToExport = 'Nothing to export';
  static const String reportGenerated = 'Generated';
  static String reportPageOf(int page, int pages) => 'Page $page of $pages';
  static const String mode = 'Mode';
  static const String type = 'Type';
  static const String status = 'Status';
  static const String unitValue = 'Unit value';
  static const String batch = 'Batch';
  static const String count = 'Count';
  static const String date = 'Date';
  static const String noReportData = 'No data for this period';
  static const String paymentModeBreakdown = 'Payment mode';
  static const String supplierBreakdown = 'By supplier';
  static const String revenue = 'Revenue';
  static const String cost = 'Cost';
  static const String netProfit = 'Net profit';
  static const String totalDiscount = 'Discount';
  static const String profitByDay = 'Profit by day';
  static const String customerDues = 'Customer dues';
  static const String supplierPayables = 'Supplier payables';
  static const String noDues = 'No outstanding dues';
  static const String noPayables = 'No outstanding payables';
  static const String noLowStock = 'No products below low-stock limit';
  static const String noStockValue = 'No stock to value';
  static const String noBatchSales = 'No batch sales in this period';
  static const String qtySold = 'Qty sold';
  static String batchLabel(String batchId) => 'Batch $batchId';
  static String qtyAvgUnitValue(String qty, String avg) =>
      'Qty $qty · Avg $avg';
  static String saleCountLabel(int count) =>
      count == 1 ? '1 sale' : '$count sales';
  static String purchaseCountLabel(int count) =>
      count == 1 ? '1 purchase' : '$count purchases';

  // Settings
  static const String shopName = 'Shop name';
  static const String ownerName = 'Owner name';
  static const String openingCash = 'Opening cash';
  static const String openingUpi = 'Opening UPI';
  static const String language = 'Language';
  static const String languageEnglish = 'English';
  static const String languageMarathi = 'Marathi';
  static const String languageHindi = 'Hindi';
  static const String appearance = 'Appearance';
  static const String themeSystem = 'System';
  static const String themeLight = 'Light';
  static const String themeDark = 'Dark';
  static const String settingsSaved = 'Settings saved';
  static const String openingBalanceWarning =
      'Changing opening cash or UPI updates book balances.';
  static String appVersionLabel(String version) => 'Version $version';
}
