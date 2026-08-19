import 'package:flutter/material.dart';

void main() => runApp(const CrmApp());

class Customer {
  Customer(
    this.name,
    this.phone,
    this.status,
    this.lastOrder,
    this.total,
    this.note,
    this.score,
  );
  final String name, phone, status, lastOrder, note;
  final double total, score;
}

final customers = [
  Customer(
    'Andrei Popescu',
    '0742 123 456',
    'VIP',
    '#10482 - Livrata',
    1240,
    'Prefera livrare dimineata',
    9.2,
  ),
  Customer(
    'Maria Ionescu',
    '0721 334 890',
    'Restant',
    '#10477 - In tranzit',
    580,
    'Solicita factura electronica',
    6.4,
  ),
  Customer(
    'Nordic Design SRL',
    '0733 884 221',
    'Normal',
    '#10465 - Procesare',
    3210,
    'Contact: Radu, achizitii',
    8.1,
  ),
  Customer(
    'Elena Stan',
    '0766 901 078',
    'Nou',
    '#10491 - Noua',
    240,
    'Prima comanda',
    0,
  ),
];

class CrmApp extends StatefulWidget {
  const CrmApp({super.key});
  @override
  State<CrmApp> createState() => _CrmAppState();
}

class _CrmAppState extends State<CrmApp> {
  bool paired = false;
  bool dark = false;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ECAP Agent',
    debugShowCheckedModeBanner: false,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff126e82)),
      useMaterial3: true,
    ),
    darkTheme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff54c7d8),
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
    ),
    home: paired
        ? Shell(
            onLogout: () => setState(() => paired = false),
            dark: dark,
            onTheme: (value) => setState(() => dark = value),
          )
        : PairingPage(onPaired: () => setState(() => paired = true)),
  );
}

class PairingPage extends StatelessWidget {
  const PairingPage({super.key, required this.onPaired});
  final VoidCallback onPaired;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.qr_code_scanner_rounded, size: 52),
            ),
            const SizedBox(height: 28),
            Text(
              'ECAP\nAgent CRM',
              style: Theme.of(
                context,
              ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Text(
              'Conecteaza telefonul scanand codul QR din profilul tau ECAP Manager. Nu folosim parole pe mobil.',
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: onPaired,
              icon: const Icon(Icons.center_focus_strong),
              label: const Text('Scaneaza codul QR'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onPaired,
              child: const Text('Porneste demonstratia'),
            ),
            const Spacer(),
            Text(
              'Pairing securizat • Token valid 5 minute',
              style: TextStyle(color: Theme.of(context).colorScheme.outline),
            ),
          ],
        ),
      ),
    ),
  );
}

class Shell extends StatefulWidget {
  const Shell({
    super.key,
    required this.onLogout,
    required this.dark,
    required this.onTheme,
  });
  final VoidCallback onLogout;
  final bool dark;
  final ValueChanged<bool> onTheme;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onCustomers: () => setState(() => index = 1)),
      CustomersPage(),
      const DashboardPage(),
      SettingsPage(
        dark: widget.dark,
        onTheme: widget.onTheme,
        onLogout: widget.onLogout,
      ),
    ];
    return Scaffold(
      body: SafeArea(child: pages[index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard),
            label: 'Acasa',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Clienti',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Rapoarte',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune),
            label: 'Setari',
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onCustomers});
  final VoidCallback onCustomers;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Row(
        children: [
          const CircleAvatar(child: Icon(Icons.person)),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Buna, Alexandru',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text('Agent vanzari • ECAP Manager'),
              ],
            ),
          ),
          const ConnectionChip(),
        ],
      ),
      const SizedBox(height: 28),
      Text(
        'Astazi',
        style: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 12),
      Row(
        children: const [
          Expanded(
            child: Metric(value: '18', label: 'apeluri'),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Metric(value: '2h 14m', label: 'durata'),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Metric(value: '8.6', label: 'scor mediu'),
          ),
        ],
      ),
      const SizedBox(height: 28),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Actiuni rapide',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          TextButton(
            onPressed: onCustomers,
            child: const Text('Vezi clientii'),
          ),
        ],
      ),
      Card(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.phone_in_talk_outlined),
              title: const Text('Incepe un apel'),
              subtitle: const Text('Cauta un client si deschide apelul nativ'),
              trailing: const Icon(Icons.chevron_right),
              onTap: onCustomers,
            ),
            const Divider(height: 1),
            const ListTile(
              leading: Icon(Icons.sync),
              title: Text('Sincronizare finalizata'),
              subtitle: Text('Acum cateva secunde'),
              trailing: Icon(Icons.check_circle, color: Colors.green),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      Text(
        'Activitate recenta',
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      ...customers
          .take(3)
          .map(
            (c) => ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: CircleAvatar(child: Text(c.name[0])),
              title: Text(c.name),
              subtitle: Text('Apel • ${c.note}'),
              trailing: Text('${c.score == 0 ? '-' : c.score}'),
            ),
          ),
    ],
  );
}

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});
  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final result = customers
        .where(
          (c) => '${c.name} ${c.phone}'.toLowerCase().contains(
            query.toLowerCase(),
          ),
        )
        .toList();
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Clienti',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (value) => setState(() => query = value),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Cauta nume sau telefon',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              itemCount: result.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (_, i) => CustomerTile(customer: result[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomerTile extends StatelessWidget {
  const CustomerTile({super.key, required this.customer});
  final Customer customer;
  @override
  Widget build(BuildContext context) => ListTile(
    leading: CircleAvatar(child: Text(customer.name[0])),
    title: Text(
      customer.name,
      style: const TextStyle(fontWeight: FontWeight.w700),
    ),
    subtitle: Text('${customer.phone}\n${customer.lastOrder}'),
    isThreeLine: true,
    trailing: StatusBadge(status: customer.status),
    onTap: () => Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => CustomerPage(customer: customer))),
  );
}

class CustomerPage extends StatefulWidget {
  const CustomerPage({super.key, required this.customer});
  final Customer customer;
  @override
  State<CustomerPage> createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  String note = '';
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Fisa client')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _noteDialog(context),
      icon: const Icon(Icons.phone),
      label: const Text('Suna'),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          widget.customer.name,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            StatusBadge(status: widget.customer.status),
            const SizedBox(width: 12),
            Text(widget.customer.phone),
          ],
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ultima comanda',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(widget.customer.lastOrder),
                Text('${widget.customer.total.toStringAsFixed(0)} RON'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Context apel',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(widget.customer.note),
                if (widget.customer.score > 0)
                  Text('Satisfactie anterioara: ${widget.customer.score}/10'),
              ],
            ),
          ),
        ),
        if (note.isNotEmpty)
          ListTile(
            leading: const Icon(Icons.sticky_note_2_outlined),
            title: const Text('Nota noua'),
            subtitle: Text(note),
          ),
      ],
    ),
  );
  Future<void> _noteDialog(BuildContext context) async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Apel catre ${widget.customer.name}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nota dupa apel'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anuleaza'),
          ),
          FilledButton(
            onPressed: () {
              setState(
                () => note = controller.text.isEmpty
                    ? 'Apel inregistrat'
                    : controller.text,
              );
              Navigator.pop(context);
            },
            child: const Text('Salveaza'),
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        'Rapoarte',
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      SegmentedButton<String>(
        segments: [
          ButtonSegment(value: 'Azi', label: Text('Azi')),
          ButtonSegment(value: 'Saptamana', label: Text('Saptamana')),
          ButtonSegment(value: 'Luna', label: Text('Luna')),
        ],
        selected: {'Saptamana'},
      ),
      const SizedBox(height: 20),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: const [
          Metric(value: '87', label: 'apeluri'),
          Metric(value: '9h 42m', label: 'durata totala'),
          Metric(value: '54', label: 'clienti unici'),
          Metric(value: '8.4', label: 'satisfactie'),
        ],
      ),
      const SizedBox(height: 24),
      Text(
        'Evolutie apeluri',
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 12),
      const ChartCard(),
      const SizedBox(height: 20),
      Text(
        'Necesita atentie',
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
      ...customers
          .where((c) => c.score > 0 && c.score < 7)
          .map(
            (c) => ListTile(
              leading: const Icon(Icons.priority_high, color: Colors.orange),
              title: Text(c.name),
              subtitle: Text('Satisfactie ${c.score}/10'),
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
    ],
  );
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.dark,
    required this.onTheme,
    required this.onLogout,
  });
  final bool dark;
  final ValueChanged<bool> onTheme;
  final VoidCallback onLogout;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        'Setari',
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 16),
      const Text('Aspect', style: TextStyle(fontWeight: FontWeight.bold)),
      SwitchListTile(
        value: dark,
        onChanged: onTheme,
        title: const Text('Tema intunecata'),
        secondary: const Icon(Icons.dark_mode_outlined),
      ),
      const Divider(),
      const Text(
        'Notificari si apeluri',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      const SwitchListTile(
        value: true,
        onChanged: null,
        title: Text('Click-to-call'),
        subtitle: Text('Activ permanent'),
        secondary: Icon(Icons.phone_in_talk),
      ),
      const SwitchListTile(
        value: true,
        onChanged: null,
        title: Text('Caller ID'),
        subtitle: Text('Identifica apelantul local'),
        secondary: Icon(Icons.contact_phone_outlined),
      ),
      const Divider(),
      const Text(
        'Cont si dispozitiv',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      const ListTile(
        leading: Icon(Icons.badge_outlined),
        title: Text('Alexandru Marin'),
        subtitle: Text('Agent • ECAP Manager SRL'),
      ),
      const ListTile(
        leading: Icon(Icons.sync_outlined),
        title: Text('Ultima sincronizare'),
        subtitle: Text('Acum cateva secunde'),
      ),
      ListTile(
        leading: const Icon(Icons.logout),
        title: const Text('Deconecteaza dispozitivul'),
        textColor: Theme.of(context).colorScheme.error,
        onTap: onLogout,
      ),
    ],
  );
}

class Metric extends StatelessWidget {
  const Metric({super.key, required this.value, required this.label});
  final String value, label;
  @override
  Widget build(BuildContext context) => Container(
    width: 145,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(label),
      ],
    ),
  );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});
  final String status;
  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'VIP' => Colors.purple,
      'Restant' => Colors.orange,
      'Nou' => Colors.blue,
      _ => Colors.green,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class ConnectionChip extends StatelessWidget {
  const ConnectionChip({super.key});
  @override
  Widget build(BuildContext context) => const Chip(
    avatar: Icon(Icons.circle, size: 10, color: Colors.green),
    label: Text('Live'),
  );
}

class ChartCard extends StatelessWidget {
  const ChartCard({super.key});
  @override
  Widget build(BuildContext context) => Card(
    child: SizedBox(
      height: 160,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [42, 76, 56, 110, 82, 128, 96]
              .map(
                (height) => Container(
                  width: 20,
                  height: height.toDouble(),
                  decoration: BoxDecoration(
                    color: Colors.teal,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    ),
  );
}
