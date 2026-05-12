// ==================== STEP 2: Encapsulation with Private Fields ====================
class BankUser {
  // Private variables using _variable naming
  String _name;
  int _age;
  String _email;

  // Constructor
  BankUser(this._name, this._age, this._email);

  // Public getters to read values
  String get name => _name;
  int get age => _age;
  String get email => _email;

  // Public setters with validation
  set name(String newName) {
    if (newName.isNotEmpty && newName.length >= 2) {
      _name = newName;
    } else {
      print('Error: Name must be at least 2 characters long');
    }
  }

  set age(int newAge) {
    if (newAge >= 18 && newAge <= 120) {
      _age = newAge;
    } else {
      print('Error: Age must be between 18 and 120');
    }
  }

  set email(String newEmail) {
    if (newEmail.contains('@') && newEmail.contains('.')) {
      _email = newEmail;
    } else {
      print('Error: Invalid email format');
    }
  }

  void displayInfo() {
    print('Name: $_name, Age: $_age, Email: $_email');
  }
}

// ==================== STEP 3: Static Variables and Methods ====================
class Bank {
  static int totalBanks = 0;
  static String bankName = 'Global Bank System';
  
  String branchName;
  
  Bank(this.branchName) {
    totalBanks++;
    print('New bank branch created: $branchName. Total banks: $totalBanks');
  }
  
  // Static method
  static void displayBankInfo() {
    print('Bank System: $bankName');
    print('Total Branches: $totalBanks');
  }
  
  // Static method to reset counter (for testing)
  static void resetCounter() {
    totalBanks = 0;
  }
}

// ==================== STEP 4: Factory Constructors ====================
class Logger {
  String name;
  static final Map<String, Logger> _cache = {};
  
  // Factory constructor returns cached instance or creates new one
  factory Logger(String name) {
    if (_cache.containsKey(name)) {
      print('Returning existing logger: $name');
      return _cache[name]!;
    } else {
      print('Creating new logger: $name');
      final logger = Logger._internal(name);
      _cache[name] = logger;
      return logger;
    }
  }
  
  // Private constructor
  Logger._internal(this.name);
  
  void log(String message) {
    print('[$name] $message');
  }
}

// ==================== STEP 5: Singleton Pattern ====================
class DatabaseConnection {
  static DatabaseConnection? _instance;
  bool isConnected = false;
  
  // Private constructor
  DatabaseConnection._privateConstructor();
  
  // Factory method to get single instance
  factory DatabaseConnection() {
    _instance ??= DatabaseConnection._privateConstructor();
    return _instance!;
  }
  
  void connect() {
    if (!isConnected) {
      isConnected = true;
      print('Database connected successfully');
    } else {
      print('Database already connected');
    }
  }
  
  void disconnect() {
    if (isConnected) {
      isConnected = false;
      print('Database disconnected');
    } else {
      print('Database already disconnected');
    }
  }
}

// ==================== STEP 6: Mixins for Code Reuse ====================
mixin LoggingMixin {
  void logInfo(String message) {
    print('INFO: ${DateTime.now()}: $message');
  }
  
  void logError(String message) {
    print('ERROR: ${DateTime.now()}: $message');
  }
  
  void logSuccess(String message) {
    print('SUCCESS: ${DateTime.now()}: $message');
  }
}

mixin ValidationMixin {
  bool isValidAmount(double amount) {
    return amount > 0;
  }
  
  bool isValidPin(String pin) {
    return pin.length == 4 && int.tryParse(pin) != null;
  }
}

// ==================== STEP 7: Extensions ====================
extension NumberExtension on int {
  bool get isEven => this % 2 == 0;
  bool get isOdd => this % 2 != 0;
  
  String formatWithCommas() {
    return toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }
}

extension StringExtension on String {
  String get capitalizeFirst => 
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
  
  String get reverse => split('').reversed.join();
  
  bool get isValidEmail => contains('@') && contains('.');
}

// ==================== STEP 8: Operator Overloading ====================
class Transaction {
  final double amount;
  final DateTime date;
  final String type; // 'deposit' or 'withdrawal'
  
  Transaction(this.amount, this.type) : date = DateTime.now();
  
  // Override == operator to compare transactions
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Transaction) return false;
    return amount == other.amount && 
           type == other.type &&
           date.day == other.date.day &&
           date.month == other.date.month;
  }
  
  @override
  int get hashCode => amount.hashCode ^ type.hashCode ^ date.hashCode;
  
  // Override toString() for meaningful output
  @override
  String toString() {
    return 'Transaction($type: \$${amount.toStringAsFixed(2)} on ${date.toLocal()})';
  }
}

// ==================== STEP 9: Copy Constructor Concept ====================
class Address {
  String street;
  String city;
  String zipCode;
  
  Address(this.street, this.city, this.zipCode);
  
  // Copy constructor - creates a new independent object
  Address.copy(Address other)
      : street = other.street,
        city = other.city,
        zipCode = other.zipCode;
  
  @override
  String toString() => '$street, $city, $zipCode';
}

// ==================== STEP 10: Class Composition ====================
class Customer {
  String name;
  String customerId;
  BankAccount account; // HAS-A relationship
  Address address; // HAS-A relationship
  
  Customer({
    required this.name,
    required this.customerId,
    required this.account,
    required this.address,
  });
  
  // Copy constructor for Customer
  Customer.copy(Customer other)
      : name = other.name,
        customerId = other.customerId,
        account = BankAccount.copy(other.account),
        address = Address.copy(other.address);
  
  void displayCustomerInfo() {
    print('\n Customer Information:');
    print('  Name: $name');
    print('  ID: $customerId');
    print('  Address: $address');
    print('  Account: ${account.accountNumber}');
    print('  Balance: \$${account.getBalance().toStringAsFixed(2)}');
  }
}

// ==================== STEPS 11-13: Bank Account System ====================
class BankAccount with LoggingMixin, ValidationMixin {
  final String accountNumber;
  final String accountHolderName;
  double _balance = 0.0;
  List<Transaction> _transactions = [];
  
  // Constructor
  BankAccount({
    required this.accountNumber,
    required this.accountHolderName,
    double initialBalance = 0.0,
  }) {
    if (initialBalance >= 0) {
      _balance = initialBalance;
      _transactions.add(Transaction(initialBalance, 'initial'));
      logSuccess('Account created for $accountHolderName with balance \$${initialBalance.toStringAsFixed(2)}');
    } else {
      logError('Initial balance cannot be negative');
    }
  }
  
  // Copy constructor (STEP 9)
  BankAccount.copy(BankAccount other)
      : accountNumber = other.accountNumber,
        accountHolderName = other.accountHolderName,
        _balance = other._balance,
        _transactions = List.from(other._transactions);
  
  // Getter for balance (read-only access for encapsulation)
  double getBalance() => _balance;
  
  // Getter for transaction history
  List<Transaction> get transactionHistory => List.unmodifiable(_transactions);
  
  // Deposit money with validation
  void deposit(double amount) {
    if (isValidAmount(amount)) {
      _balance += amount;
      _transactions.add(Transaction(amount, 'deposit'));
      logSuccess('Deposited \$${amount.toStringAsFixed(2)}. New balance: \$${_balance.toStringAsFixed(2)}');
    } else {
      logError('Deposit amount must be positive. Received: \$$amount');
    }
  }
  
  // Withdraw money with validation
  bool withdraw(double amount) {
    if (!isValidAmount(amount)) {
      logError('Withdrawal amount must be positive. Received: \$$amount');
      return false;
    }
    
    if (amount > _balance) {
      logError('Insufficient funds. Balance: \$${_balance.toStringAsFixed(2)}, Requested: \$${amount.toStringAsFixed(2)}');
      return false;
    }
    
    _balance -= amount;
    _transactions.add(Transaction(amount, 'withdrawal'));
    logSuccess('Withdrew \$${amount.toStringAsFixed(2)}. New balance: \$${_balance.toStringAsFixed(2)}');
    return true;
  }
  
  // Display account info and transaction history
  void displayStatement() {
    print('\n' + '=' * 50);
    print('🏦 BANK ACCOUNT STATEMENT');
    print('=' * 50);
    print('Account: $accountNumber');
    print('Holder: $accountHolderName');
    print('Current Balance: \$${_balance.toStringAsFixed(2)}');
    print('-' * 50);
    print('Transaction History:');
    
    if (_transactions.isEmpty) {
      print('  No transactions yet');
    } else {
      for (var transaction in _transactions) {
        print('  • $transaction');
      }
    }
    print('=' * 50);
  }
  
  // Override toString() for meaningful output
  @override
  String toString() {
    return 'BankAccount($accountHolderName - $accountNumber: \$${_balance.toStringAsFixed(2)})';
  }
}

// ==================== TESTING ALL CONCEPTS ====================

void main() {
  print('=' * 60);
  print('MODULE 6: ADVANCED OOP PRACTICE');
  print('=' * 60);
  
  // TEST STEP 2: Encapsulation
  print('\n STEP 2: Encapsulation with Private Fields');
  print('-' * 40);
  var user = BankUser('John Doe', 30, 'john@example.com');
  user.displayInfo();
  user.name = 'J'; // Invalid - too short
  user.age = 150; // Invalid
  user.email = 'invalid'; // Invalid
  user.name = 'John Smith'; // Valid
  user.age = 35; // Valid
  user.displayInfo();
  
  // TEST STEP 3: Static Variables and Methods
  print('\n STEP 3: Static Variables and Methods');
  print('-' * 40);
  Bank.resetCounter(); // Reset for clean test
  var branch1 = Bank('Downtown');
  var branch2 = Bank('Uptown');
  var branch3 = Bank('Westside');
  Bank.displayBankInfo();
  
  // TEST STEP 4: Factory Constructors
  print('\n STEP 4: Factory Constructors');
  print('-' * 40);
  var logger1 = Logger('AppLogger');
  var logger2 = Logger('AppLogger'); // Should return cached instance
  var logger3 = Logger('NetworkLogger');
  logger1.log('Application started');
  logger3.log('Network connected');
  
  // TEST STEP 5: Singleton Pattern
  print('\n STEP 5: Singleton Pattern');
  print('-' * 40);
  var db1 = DatabaseConnection();
  var db2 = DatabaseConnection();
  db1.connect();
  db2.connect(); // Should show already connected
  print('Are db1 and db2 the same instance? ${identical(db1, db2)}');
  
  // TEST STEP 6: Mixins (Already used in BankAccount)
  print('\n STEP 6: Mixins for Code Reuse');
  print('-' * 40);
  print('BankAccount class uses LoggingMixin and ValidationMixin for code reuse');
  var testAccount = BankAccount(accountNumber: 'TEST001', accountHolderName: 'Test User');
  testAccount.logInfo('Testing mixin functionality');
  
  // TEST STEP 7: Extensions
  print('\n STEP 7: Extensions');
  print('-' * 40);
  int number = 42;
  print('Is $number even? ${number.isEven}');
  print('Is $number odd? ${number.isOdd}');
  print('Formatted number 1234567: ${1234567.formatWithCommas()}');
  
  String text = 'hello world';
  print('Capitalized: "${text.capitalizeFirst}"');
  print('Reversed: "${text.reverse}"');
  print('Is "test@email.com" valid? ${"test@email.com".isValidEmail}');
  
  // TEST STEP 8: Operator Overloading
  print('\n STEP 8: Operator Overloading');
  print('-' * 40);
  var txn1 = Transaction(100.0, 'deposit');
  var txn2 = Transaction(100.0, 'deposit');
  var txn3 = Transaction(50.0, 'withdrawal');
  print('txn1 == txn2: ${txn1 == txn2}');
  print('txn1 == txn3: ${txn1 == txn3}');
  print('txn1.toString(): $txn1');
  
  // TEST STEP 9: Copy Constructor
  print('\n STEP 9: Copy Constructor Concept');
  print('-' * 40);
  var originalAddress = Address('123 Main St', 'New York', '10001');
  var copiedAddress = Address.copy(originalAddress);
  print('Original: $originalAddress');
  print('Copied: $copiedAddress');
  print('Are they the same object? ${identical(originalAddress, copiedAddress)}');
  
  // TEST STEP 10: Class Composition
  print('\n STEP 10: Class Composition (HAS-A Relationship)');
  print('-' * 40);
  var customerAccount = BankAccount(
    accountNumber: 'ACC123456',
    accountHolderName: 'Jane Smith',
    initialBalance: 500.0,
  );
  var customer = Customer(
    name: 'Jane Smith',
    customerId: 'CUST001',
    account: customerAccount,
    address: Address('456 Oak Ave', 'Los Angeles', '90001'),
  );
  customer.displayCustomerInfo();
  
  // TEST STEPS 11-13: Bank Account System Full Testing
  print('\n STEPS 11-13: Bank Account System Testing');
  print('=' * 60);
  
  // Create account
  var myAccount = BankAccount(
    accountNumber: 'SAV001',
    accountHolderName: 'John Developer',
    initialBalance: 1000.0,
  );
  
  // Test deposits and withdrawals
  print('\n--- Testing Transactions ---');
  myAccount.deposit(500.0);
  myAccount.deposit(-50.0); // Invalid - should show error
  myAccount.withdraw(200.0);
  myAccount.withdraw(2000.0); // Insufficient funds - should show error
  myAccount.withdraw(-10.0); // Invalid - should show error
  
  // Display account statement
  myAccount.displayStatement();
  
  // Test toString override
  print('\n--- Testing toString() ---');
  print(myAccount.toString());
  
  // Test copy constructor with BankAccount
  print('\n--- Testing BankAccount Copy Constructor ---');
  var copiedAccount = BankAccount.copy(myAccount);
  print('Original: $myAccount');
  print('Copied: $copiedAccount');
  print('Are they independent objects? ${!identical(myAccount, copiedAccount)}');
  
  // Test customer copy constructor
  print('\n--- Testing Customer Copy Constructor ---');
  var originalCustomer = Customer(
    name: 'Alice Johnson',
    customerId: 'CUST002',
    account: BankAccount(
      accountNumber: 'ACC789',
      accountHolderName: 'Alice Johnson',
      initialBalance: 2500.0,
    ),
    address: Address('789 Pine St', 'Chicago', '60601'),
  );
  var copiedCustomer = Customer.copy(originalCustomer);
  originalCustomer.displayCustomerInfo();
  copiedCustomer.displayCustomerInfo();
  
  // Verify independent modification
  copiedCustomer.account.deposit(100.0);
  print('\nAfter depositing \$100 to copied customer\'s account:');
  print('Original customer balance: \$${originalCustomer.account.getBalance().toStringAsFixed(2)}');
  print('Copied customer balance: \$${copiedCustomer.account.getBalance().toStringAsFixed(2)}');
  
  // Final summary
  print('\n' + '=' * 60);
  print('ALL CONCEPTS DEMONSTRATED SUCCESSFULLY!');
  print('=' * 60);
  print('\n SUMMARY OF ADVANCED OOP CONCEPTS USED:');
  print('1. Encapsulation - Private fields with getters/setters');
  print('2. Static Variables & Methods - Shared across all instances');
  print('3. Factory Constructors - Caching/reusing instances');
  print('4. Singleton Pattern - Single instance control');
  print('5. Mixins - Code reuse across multiple classes');
  print('6. Extensions - Adding methods to existing types');
  print('7. Operator Overloading - Custom == and toString()');
  print('8. Copy Constructor - Creating independent copies');
  print('9. Class Composition - HAS-A relationships');
  print('10. Bank Account System - Full implementation with validation');
}