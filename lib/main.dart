import 'package:flutter/material.dart';

// ==========================================
// 1. DATA GLOBAL & MODEL (DATABASE DUMMY)
// ==========================================

// --- Model User ---
class User {
  final String nama;
  final String email;
  final String password;
  final String kelas;

  User({required this.nama, required this.email, required this.password, required this.kelas});
}

// Database User Sementara (Default sudah ada 1 akun)
List<User> registeredUsers = [
  User(nama: "Bagas Developer", email: "admin", password: "123", kelas: "11 RPL 2"),
];

// Variabel untuk menyimpan siapa yang sedang login
User? currentUser;

// --- Model Menu & Cart ---
class Menu {
  final String nama;
  final int harga;
  final IconData icon;
  final Color warna;
  final String deskripsi;

  Menu({
    required this.nama,
    required this.harga,
    required this.icon,
    required this.warna,
    required this.deskripsi,
  });
}

class CartItem {
  final Menu menu;
  int quantity;

  CartItem({required this.menu, this.quantity = 1});
}

// Database Menu
final List<Menu> daftarMenu = [
  Menu(nama: 'Nasi Goreng Spesial', harga: 15000, icon: Icons.rice_bowl, warna: Colors.brown, deskripsi: 'Nasi goreng bumbu rahasia + telur mata sapi.'),
  Menu(nama: 'Ayam Geprek Level 5', harga: 12000, icon: Icons.local_fire_department, warna: Colors.red, deskripsi: 'Ayam krispi geprek cabai setan. Pedas nampol!'),
  Menu(nama: 'Mie Ayam Bakso', harga: 10000, icon: Icons.ramen_dining, warna: Colors.orange, deskripsi: 'Mie kenyal topping ayam kecap + bakso sapi.'),
  Menu(nama: 'Es Teh Manis', harga: 3000, icon: Icons.local_drink, warna: Colors.brown[300]!, deskripsi: 'Teh melati asli, segar penghilang dahaga.'),
  Menu(nama: 'Burger Daging', harga: 18000, icon: Icons.lunch_dining, warna: Colors.orangeAccent, deskripsi: 'Roti bun lembut dengan daging sapi panggang juicy.'),
  Menu(nama: 'Air Mineral', harga: 2000, icon: Icons.water_drop, warna: Colors.blue, deskripsi: 'Air pegunungan sehat.'),
];

// Keranjang Belanja Global
List<CartItem> keranjangSaya = [];

// Fungsi Format Rupiah
String formatRupiah(int angka) {
  return 'Rp ${angka.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1] ?? ""}.')}';
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kantin Digital Pro',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      // Awal buka aplikasi masuk ke Landing Page dulu
      home: const LandingPage(),
    );
  }
}

// ==========================================
// 2. AUTHENTICATION PAGES (LANDING, LOGIN, REGIS)
// ==========================================

// --- HALAMAN LANDING (DEPAN) ---
class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.orange[50], shape: BoxShape.circle),
                child: const Icon(Icons.restaurant_menu, size: 80, color: Colors.orange),
              ),
              const SizedBox(height: 30),
              const Text("Kantin Digital", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.orange)),
              const Text("Pesan Makan Gak Pakai Antre", style: TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 50),

              // Tombol Login
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginPage()));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: const Text("MASUK (LOGIN)", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 15),

              // Tombol Daftar
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterPage()));
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.orange,
                    side: const BorderSide(color: Colors.orange),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: const Text("DAFTAR AKUN BARU", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- HALAMAN LOGIN ---
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  void _prosesLogin() {
    String emailInput = _emailController.text;
    String passInput = _passController.text;

    // Cek Database Dummy
    try {
      // Cari user yang email & passwordnya cocok
      User userFound = registeredUsers.firstWhere(
              (user) => user.email == emailInput && user.password == passInput
      );

      // Kalau ketemu:
      setState(() {
        currentUser = userFound; // Simpan user yang login
      });

      // Pindah ke Halaman Kantin (dan hapus history biar gak bisa back ke login)
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const KantinPage()),
            (route) => false,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Selamat Datang, ${currentUser!.nama}! 👋"), backgroundColor: Colors.green),
      );

    } catch (e) {
      // Kalau tidak ketemu
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email atau Password salah!"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_person, size: 80, color: Colors.orange),
            const SizedBox(height: 20),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "Email / Username", border: OutlineInputBorder(), prefixIcon: Icon(Icons.email)),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _passController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder(), prefixIcon: Icon(Icons.key)),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _prosesLogin,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(vertical: 15)),
                child: const Text("MASUK SEKARANG", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
            const Text("Hint: Pakai email 'admin' & pass '123' buat tes", style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

// --- HALAMAN REGISTER ---
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _kelasController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  void _prosesDaftar() {
    if (_namaController.text.isEmpty || _emailController.text.isEmpty || _passController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Data tidak boleh kosong!")));
      return;
    }

    // Masukkan ke Database Dummy
    User newUser = User(
      nama: _namaController.text,
      email: _emailController.text,
      password: _passController.text,
      kelas: _kelasController.text,
    );

    setState(() {
      registeredUsers.add(newUser);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Registrasi Berhasil! Silakan Login."), backgroundColor: Colors.green),
    );

    Navigator.pop(context); // Kembali ke Landing Page
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Daftar Akun")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Icon(Icons.person_add, size: 80, color: Colors.orange),
            const SizedBox(height: 20),
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(labelText: "Nama Lengkap", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _kelasController,
              decoration: const InputDecoration(labelText: "Kelas (Misal: 11 RPL 2)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.class_)),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "Email / Username", border: OutlineInputBorder(), prefixIcon: Icon(Icons.email)),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _passController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder(), prefixIcon: Icon(Icons.key)),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _prosesDaftar,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(vertical: 15)),
                child: const Text("DAFTAR", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 3. MAIN APP (KANTIN, CART, CHECKOUT)
// ==========================================

class KantinPage extends StatefulWidget {
  const KantinPage({super.key});

  @override
  State<KantinPage> createState() => _KantinPageState();
}

class _KantinPageState extends State<KantinPage> {
  void addToCart(Menu menu) {
    setState(() {
      bool isExist = false;
      for (var item in keranjangSaya) {
        if (item.menu.nama == menu.nama) {
          item.quantity++;
          isExist = true;
          break;
        }
      }
      if (!isExist) {
        keranjangSaya.add(CartItem(menu: menu));
      }
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${menu.nama} ditambahkan (+1)'), backgroundColor: Colors.orange, duration: const Duration(milliseconds: 600)),
    );
  }

  void _logout() {
    // Reset User dan Keranjang
    currentUser = null;
    keranjangSaya.clear();

    // Balik ke Landing Page
    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LandingPage()),
            (route) => false
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalItems = 0;
    for (var item in keranjangSaya) {
      totalItems += item.quantity;
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TAMPILKAN NAMA USER DI SINI
            Text('Halo, ${currentUser?.nama ?? "Tamu"} 👋', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const Text('Mau makan apa?', style: TextStyle(fontSize: 12)),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          // TOMBOL KERANJANG
          Padding(
            padding: const EdgeInsets.only(right: 10.0, top: 10),
            child: GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const KeranjangPage())).then((_) => setState(() {}));
              },
              child: Stack(
                alignment: Alignment.topRight,
                children: [
                  const Icon(Icons.shopping_cart_outlined, size: 28, color: Colors.orange),
                  if (totalItems > 0)
                    CircleAvatar(radius: 8, backgroundColor: Colors.red, child: Text('$totalItems', style: const TextStyle(fontSize: 10, color: Colors.white)))
                ],
              ),
            ),
          ),
          // TOMBOL LOGOUT
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: Colors.red),
            tooltip: "Keluar",
          )
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: daftarMenu.length,
        itemBuilder: (context, index) {
          final menu = daftarMenu[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 15),
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => DetailMenuPage(menuYangDikirim: menu))).then((_) => setState(() {}));
              },
              leading: Container(
                width: 70, height: 70,
                decoration: BoxDecoration(color: menu.warna.withOpacity(0.2), borderRadius: BorderRadius.circular(15)),
                child: Icon(menu.icon, color: menu.warna, size: 35),
              ),
              title: Text(menu.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 5),
                  Text(menu.deskripsi, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 5),
                  Text(formatRupiah(menu.harga), style: TextStyle(color: Colors.orange[800], fontWeight: FontWeight.bold)),
                ],
              ),
              trailing: ElevatedButton(
                onPressed: () => addToCart(menu),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, shape: const CircleBorder(), padding: const EdgeInsets.all(10)),
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ),
          );
        },
      ),
    );
  }
}

class KeranjangPage extends StatefulWidget {
  const KeranjangPage({super.key});

  @override
  State<KeranjangPage> createState() => _KeranjangPageState();
}

class _KeranjangPageState extends State<KeranjangPage> {
  int get totalBelanja {
    int total = 0;
    for (var item in keranjangSaya) {
      total += (item.menu.harga * item.quantity);
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Keranjang Saya"), backgroundColor: Colors.white, centerTitle: true),
      body: keranjangSaya.isEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.shopping_cart_outlined, size: 100, color: Colors.grey[300]), const SizedBox(height: 20), const Text("Keranjang masih kosong nih", style: TextStyle(color: Colors.grey))]))
          : ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: keranjangSaya.length,
        separatorBuilder: (context, index) => const Divider(),
        itemBuilder: (context, index) {
          final item = keranjangSaya[index];
          return Row(
            children: [
              Container(width: 60, height: 60, decoration: BoxDecoration(color: item.menu.warna.withOpacity(0.2), borderRadius: BorderRadius.circular(10)), child: Icon(item.menu.icon, color: item.menu.warna, size: 30)),
              const SizedBox(width: 15),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.menu.nama, style: const TextStyle(fontWeight: FontWeight.bold)), Text(formatRupiah(item.menu.harga), style: const TextStyle(color: Colors.grey))])),
              Row(children: [
                IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.grey), onPressed: () { setState(() { if (item.quantity > 1) { item.quantity--; } else { keranjangSaya.removeAt(index); } }); }),
                Text("${item.quantity}", style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.add_circle_outline, color: Colors.orange), onPressed: () { setState(() { item.quantity++; }); }),
              ])
            ],
          );
        },
      ),
      bottomNavigationBar: keranjangSaya.isEmpty ? null : Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [const Text("Total:", style: TextStyle(color: Colors.grey)), Text(formatRupiah(totalBelanja), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))]),
            ElevatedButton(onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (context) => const CheckoutPage())); }, style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12)), child: const Text("CHECKOUT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String metodeBayar = 'Tunai';

  @override
  Widget build(BuildContext context) {
    int subtotal = 0;
    for (var item in keranjangSaya) {
      subtotal += (item.menu.harga * item.quantity);
    }
    int biayaLayanan = 2000;
    int diskon = metodeBayar == 'QRIS' ? 1000 : 0;
    int grandTotal = subtotal + biayaLayanan - diskon;

    return Scaffold(
      appBar: AppBar(title: const Text("Konfirmasi Pesanan")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // INFORMASI USER (OTOMATIS DARI LOGIN)
            const Text("Pemesan:", style: TextStyle(fontWeight: FontWeight.bold)),
            Card(
              margin: const EdgeInsets.symmetric(vertical: 10),
              child: ListTile(
                leading: const Icon(Icons.person, color: Colors.orange),
                // DATA DIAMBIL DARI VARIABLE 'currentUser'
                title: Text(currentUser?.nama ?? "Tamu"),
                subtitle: Text(currentUser?.kelas ?? "-"),
              ),
            ),
            const Divider(height: 30),

            const Text("Ringkasan Pesanan:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...keranjangSaya.map((item) => Padding(padding: const EdgeInsets.only(bottom: 8.0), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("${item.quantity}x ${item.menu.nama}"), Text(formatRupiah(item.menu.harga * item.quantity))]))),
            const Divider(height: 30),

            const Text("Metode Pembayaran:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: metodeBayar == 'Tunai' ? Colors.orange : Colors.grey.shade300)),
              child: RadioListTile(value: 'Tunai', groupValue: metodeBayar, activeColor: Colors.orange, title: const Text("Tunai (Cash)"), subtitle: const Text("Bayar di kasir"), secondary: const Icon(Icons.money, color: Colors.green), onChanged: (value) { setState(() { metodeBayar = value.toString(); }); }),
            ),
            const SizedBox(height: 10),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: metodeBayar == 'QRIS' ? Colors.orange : Colors.grey.shade300)),
              child: RadioListTile(value: 'QRIS', groupValue: metodeBayar, activeColor: Colors.orange, title: const Row(children: [Text("QRIS"), SizedBox(width: 5), Card(color: Colors.red, child: Padding(padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2), child: Text("HEMAT 1RB", style: TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold))))]), subtitle: const Text("Scan QR Code"), secondary: const Icon(Icons.qr_code_2, color: Colors.blue), onChanged: (value) { setState(() { metodeBayar = value.toString(); }); }),
            ),

            const Divider(height: 30),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Subtotal"), Text(formatRupiah(subtotal))]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Biaya Layanan"), Text(formatRupiah(biayaLayanan))]),
            if (metodeBayar == 'QRIS') Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Diskon Cashless", style: TextStyle(color: Colors.green)), Text("- ${formatRupiah(diskon)}", style: const TextStyle(color: Colors.green))]),
            const Divider(thickness: 1, height: 30),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Total Tagihan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text(formatRupiah(grandTotal), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange))]),
            const SizedBox(height: 50),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ElevatedButton(
          onPressed: () {
            if (metodeBayar == 'QRIS') { _showQRDialog(); } else { _prosesPesananSelesai(); }
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(vertical: 15)),
          child: Text(metodeBayar == 'QRIS' ? "SCAN QR SEKARANG" : "PESAN SEKARANG", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
    );
  }

  void _showQRDialog() {
    showDialog(context: context, barrierDismissible: false, builder: (context) {
      Future.delayed(const Duration(seconds: 3), () { Navigator.pop(context); _prosesPesananSelesai(); });
      return const AlertDialog(title: Text("Scan QRIS", textAlign: TextAlign.center), content: Column(mainAxisSize: MainAxisSize.min, children: [Text("Silakan scan QR di bawah ini:"), SizedBox(height: 20), Icon(Icons.qr_code_2, size: 200), SizedBox(height: 20), CircularProgressIndicator(), SizedBox(height: 10), Text("Memproses pembayaran...", style: TextStyle(fontSize: 12, color: Colors.grey))]));
    });
  }

  void _prosesPesananSelesai() {
    keranjangSaya.clear();
    showDialog(context: context, barrierDismissible: false, builder: (context) => AlertDialog(content: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.check_circle, color: Colors.green, size: 80), const SizedBox(height: 20), const Text("Pesanan Berhasil!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), const SizedBox(height: 10), Text("Terima kasih, kak ${currentUser?.nama ?? ""}!"), const SizedBox(height: 20), ElevatedButton(onPressed: () { Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const KantinPage()), (Route<dynamic> route) => false); }, child: const Text("KEMBALI KE BERANDA"))])));
  }
}

class DetailMenuPage extends StatelessWidget {
  final Menu menuYangDikirim;
  const DetailMenuPage({super.key, required this.menuYangDikirim});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: menuYangDikirim.warna,
      appBar: AppBar(title: Text(menuYangDikirim.nama, style: const TextStyle(color: Colors.white)), backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: Colors.white)),
      body: Center(child: Padding(padding: const EdgeInsets.all(20.0), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircleAvatar(radius: 60, backgroundColor: Colors.white.withOpacity(0.3), child: Icon(menuYangDikirim.icon, size: 60, color: Colors.white)), const SizedBox(height: 30), Text(menuYangDikirim.nama, textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)), const SizedBox(height: 10), Text(formatRupiah(menuYangDikirim.harga), style: const TextStyle(fontSize: 24, color: Colors.white70)), const SizedBox(height: 20), Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Text(menuYangDikirim.deskripsi, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.5))), const SizedBox(height: 30), ElevatedButton(onPressed: () { keranjangSaya.add(CartItem(menu: menuYangDikirim)); Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Masuk Keranjang!"), backgroundColor: Colors.orange)); }, style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.orange, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)), child: const Text("TAMBAH KE KERANJANG", style: TextStyle(fontWeight: FontWeight.bold)))]))),
    );
  }
}