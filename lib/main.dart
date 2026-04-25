import 'package:flutter/material.dart';

void main() {
  runApp(const CampusBookExchangeApp());
}

class CampusBookExchangeApp extends StatelessWidget {
  const CampusBookExchangeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Campus Book Exchange',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFB300),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFBF3),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFE082),
          foregroundColor: Color(0xFF3E2723),
        ),
        cardTheme: const CardThemeData(color: Color(0xFFFFF8E1)),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

enum Reach { sameCampus, cityWide }

class AppUser {
  const AppUser({
    required this.name,
    required this.email,
    required this.college,
    required this.password,
  });

  final String name;
  final String email;
  final String college;
  final String password;
}

class InMemoryAuthService {
  static final Map<String, AppUser> _usersByEmail = {
    'demo@college.edu': const AppUser(
      name: 'Demo Student',
      email: 'demo@college.edu',
      college: 'COEP Pune',
      password: 'demo1234',
    ),
  };

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String college,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final key = email.toLowerCase();
    if (_usersByEmail.containsKey(key)) {
      throw Exception('Email already registered. Please login.');
    }

    final user = AppUser(
      name: name,
      email: email,
      college: college,
      password: password,
    );
    _usersByEmail[key] = user;
    return user;
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final key = email.toLowerCase();
    final user = _usersByEmail[key];
    if (user == null || user.password != password) {
      throw Exception('Invalid email or password.');
    }
    return user;
  }
}

class BookListing {
  const BookListing({
    required this.title,
    required this.subject,
    required this.price,
    required this.condition,
    required this.city,
    required this.campus,
    required this.branch,
    required this.semester,
    required this.sellerName,
    required this.phone,
  });

  final String title;
  final String subject;
  final int price;
  final String condition;
  final String city;
  final String campus;
  final String branch;
  final String semester;
  final String sellerName;
  final String phone;
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final InMemoryAuthService _authService = InMemoryAuthService();
  final _formKey = GlobalKey<FormState>();
  bool _isLoginMode = true;
  bool _isLoading = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _collegeController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _collegeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    setState(() => _isLoading = true);

    try {
      AppUser user;
      if (_isLoginMode) {
        user = await _authService.login(email: email, password: password);
      } else {
        user = await _authService.signUp(
          name: _nameController.text.trim(),
          email: email,
          college: _collegeController.text.trim(),
          password: password,
        );
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              ExchangeHomePage(userName: user.name, userCollege: user.college),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _switchMode() {
    setState(() {
      _isLoginMode = !_isLoginMode;
      _formKey.currentState?.reset();
      _confirmPasswordController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.menu_book_rounded,
                    size: 64,
                    color: Color(0xFFF57F17),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Campus Book Exchange',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Sell your used academic books within campus network',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  if (_isLoginMode)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Text(
                        'Use demo login: demo@college.edu / demo1234',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        if (!_isLoginMode) ...[
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Full Name',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Please enter your name'
                                : null,
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'College Email',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final mail = value?.trim() ?? '';
                            if (mail.isEmpty || !mail.contains('@')) {
                              return 'Enter a valid email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        if (!_isLoginMode) ...[
                          TextFormField(
                            controller: _collegeController,
                            decoration: const InputDecoration(
                              labelText: 'College Name',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Please enter college name'
                                : null,
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final pass = value?.trim() ?? '';
                            if (pass.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        if (!_isLoginMode) ...[
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Confirm Password',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (value?.trim() !=
                                  _passwordController.text.trim()) {
                                return 'Passwords do not match';
                              }
                              return null;
                            },
                          ),
                        ],
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _isLoading ? null : _submit,
                          icon: Icon(
                            _isLoginMode ? Icons.login : Icons.person_add,
                          ),
                          label: Text(_isLoginMode ? 'Login' : 'Sign Up'),
                        ),
                        TextButton(
                          onPressed: _isLoading ? null : _switchMode,
                          child: Text(
                            _isLoginMode
                                ? "New user? Create account"
                                : "Already have account? Login",
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ExchangeHomePage extends StatefulWidget {
  const ExchangeHomePage({
    super.key,
    required this.userName,
    required this.userCollege,
  });

  final String userName;
  final String userCollege;

  @override
  State<ExchangeHomePage> createState() => _ExchangeHomePageState();
}

class _ExchangeHomePageState extends State<ExchangeHomePage> {
  final List<String> _campuses = const [
    'COEP Pune',
    'SPPU',
    'MIT-WPU',
    'PICT',
    'PCCOE',
    'VIT Pune',
  ];

  final List<BookListing> _listings = [
    const BookListing(
      title: 'Engineering Mathematics II',
      subject: 'Mathematics',
      price: 250,
      condition: 'Good',
      city: 'Pune',
      campus: 'COEP Pune',
      branch: 'Mechanical',
      semester: 'Sem 2',
      sellerName: 'Rohit Patil',
      phone: '9876543210',
    ),
    const BookListing(
      title: 'Data Structures in C++',
      subject: 'Computer Science',
      price: 350,
      condition: 'Like New',
      city: 'Pune',
      campus: 'PICT',
      branch: 'Computer',
      semester: 'Sem 3',
      sellerName: 'Ananya Kulkarni',
      phone: '9765312468',
    ),
  ];

  final _titleController = TextEditingController();
  final _subjectController = TextEditingController();
  final _priceController = TextEditingController();
  final _conditionController = TextEditingController(text: 'Good');
  final _branchController = TextEditingController();
  final _semesterController = TextEditingController();
  final _sellerController = TextEditingController();
  final _phoneController = TextEditingController();
  final _searchController = TextEditingController();

  Reach _selectedReach = Reach.sameCampus;
  String _selectedCity = 'Pune';
  String _selectedCampus = 'COEP Pune';
  String _campusFilter = 'All';
  String _branchFilter = 'All';
  String _semesterFilter = 'All';
  int _currentTab = 0;

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    _priceController.dispose();
    _conditionController.dispose();
    _branchController.dispose();
    _semesterController.dispose();
    _sellerController.dispose();
    _phoneController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<BookListing> get _filteredListings {
    final query = _searchController.text.trim().toLowerCase();
    return _listings.where((book) {
      final matchesSearch =
          query.isEmpty ||
          book.title.toLowerCase().contains(query) ||
          book.subject.toLowerCase().contains(query);
      final matchesCampus =
          _campusFilter == 'All' || book.campus == _campusFilter;
      final matchesBranch =
          _branchFilter == 'All' || book.branch == _branchFilter;
      final matchesSemester =
          _semesterFilter == 'All' || book.semester == _semesterFilter;
      return matchesSearch && matchesCampus && matchesBranch && matchesSemester;
    }).toList();
  }

  void _addListing() {
    if (_titleController.text.trim().isEmpty ||
        _subjectController.text.trim().isEmpty ||
        _branchController.text.trim().isEmpty ||
        _semesterController.text.trim().isEmpty ||
        _sellerController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty) {
      _showMessage('Please fill all required fields.');
      return;
    }

    final price = int.tryParse(_priceController.text.trim()) ?? -1;
    if (price < 1) {
      _showMessage('Enter a valid price.');
      return;
    }

    final book = BookListing(
      title: _titleController.text.trim(),
      subject: _subjectController.text.trim(),
      price: price,
      condition: _conditionController.text.trim(),
      city: _selectedCity,
      campus: _selectedCampus,
      branch: _branchController.text.trim(),
      semester: _semesterController.text.trim(),
      sellerName: _sellerController.text.trim(),
      phone: _phoneController.text.trim(),
    );

    setState(() {
      _listings.insert(0, book);
      _currentTab = 0;
      _titleController.clear();
      _subjectController.clear();
      _priceController.clear();
      _conditionController.text = 'Good';
      _branchController.clear();
      _semesterController.clear();
      _sellerController.clear();
      _phoneController.clear();
    });

    _showMessage('Book listing added successfully.');
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Book Exchange'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14, top: 8, bottom: 8),
            child: Chip(
              label: Text(widget.userName),
              avatar: const Icon(Icons.school, size: 18),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentTab,
        children: [_buildBrowseTab(), _buildPostTab(), _buildConnectTab()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        onDestinationSelected: (value) => setState(() => _currentTab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Browse'),
          NavigationDestination(icon: Icon(Icons.add_box), label: 'List Book'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Connect'),
        ],
      ),
    );
  }

  Widget _buildBrowseTab() {
    final books = _filteredListings;
    final branches = {'All', ..._listings.map((e) => e.branch)}.toList();
    final semesters = {'All', ..._listings.map((e) => e.semester)}.toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.location_city),
            title: Text(widget.userCollege),
            subtitle: const Text('Campus-first listings for student safety'),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            labelText: 'Search by book name or subject',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _buildFilterDropdown(
              label: 'Campus',
              value: _campusFilter,
              values: ['All', ..._campuses],
              onChanged: (value) => setState(() => _campusFilter = value!),
            ),
            _buildFilterDropdown(
              label: 'Branch',
              value: _branchFilter,
              values: branches,
              onChanged: (value) => setState(() => _branchFilter = value!),
            ),
            _buildFilterDropdown(
              label: 'Semester',
              value: _semesterFilter,
              values: semesters,
              onChanged: (value) => setState(() => _semesterFilter = value!),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (books.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No books match your filters.'),
            ),
          ),
        ...books.map(_buildBookCard),
      ],
    );
  }

  Widget _buildPostTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Post a Book',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3CD),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            children: [
              Icon(Icons.sell, color: Color(0xFF8D6E63)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Sell-only mode enabled for this mini project.',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(
            labelText: 'Book Title',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _subjectController,
          decoration: const InputDecoration(
            labelText: 'Subject',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _priceController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Price (INR)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _conditionController,
          decoration: const InputDecoration(
            labelText: 'Condition (Good / Fair / Like New)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        _buildFilterDropdown(
          label: 'City',
          value: _selectedCity,
          values: const ['Pune'],
          onChanged: (value) => setState(() => _selectedCity = value!),
        ),
        const SizedBox(height: 12),
        _buildFilterDropdown(
          label: 'Campus',
          value: _selectedCampus,
          values: _campuses,
          onChanged: (value) => setState(() => _selectedCampus = value!),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _branchController,
          decoration: const InputDecoration(
            labelText: 'Course / Branch',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _semesterController,
          decoration: const InputDecoration(
            labelText: 'Year / Semester',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _sellerController,
          decoration: const InputDecoration(
            labelText: 'Your Name',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        SegmentedButton<Reach>(
          segments: const [
            ButtonSegment(value: Reach.sameCampus, label: Text('Same Campus')),
            ButtonSegment(value: Reach.cityWide, label: Text('City Wide')),
          ],
          selected: {_selectedReach},
          onSelectionChanged: (newSelection) {
            setState(() => _selectedReach = newSelection.first);
          },
        ),
        const SizedBox(height: 8),
        Text(
          _selectedReach == Reach.sameCampus
              ? 'Recommended for mini project: easier moderation and safer exchanges.'
              : 'City-wide mode increases reach across Pune campuses.',
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _addListing,
          icon: const Icon(Icons.add),
          label: const Text('Post Sell Listing'),
        ),
      ],
    );
  }

  Widget _buildConnectTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: _listings
          .map(
            (book) => ListTile(
              tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: Text('${book.sellerName} (${book.campus})'),
              subtitle: Text('For "${book.title}" • ${book.phone}'),
              trailing: PopupMenuButton<String>(
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'call', child: Text('Call')),
                  PopupMenuItem(value: 'message', child: Text('Message')),
                ],
                onSelected: (action) {
                  _showMessage(
                    action == 'call'
                        ? 'Pretend calling ${book.phone}'
                        : 'Pretend opening message for ${book.sellerName}',
                  );
                },
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildFilterDropdown({
    required String label,
    required String value,
    required List<String> values,
    required ValueChanged<String?> onChanged,
  }) {
    return SizedBox(
      width: 170,
      child: DropdownButtonFormField<String>(
        key: ValueKey('$label-$value'),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: values
            .map(
              (entry) =>
                  DropdownMenuItem<String>(value: entry, child: Text(entry)),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildBookCard(BookListing book) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(book.title),
        subtitle: Text(
          '${book.subject} • Sell • INR ${book.price}\n'
          '${book.campus} • ${book.branch} • ${book.semester}\n'
          'Condition: ${book.condition}',
        ),
        isThreeLine: true,
        trailing: FilledButton.tonal(
          onPressed: () =>
              _showMessage('Contact ${book.sellerName} at ${book.phone}'),
          child: const Text('Contact'),
        ),
      ),
    );
  }
}
