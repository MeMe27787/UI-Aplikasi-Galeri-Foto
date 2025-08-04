import 'package:flutter/material.dart';

void main() => runApp(const PhotoGalleryApp());

//
// ✅ APP UTAMA
//
class PhotoGalleryApp extends StatelessWidget {
  const PhotoGalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // hilangkan label DEBUG di pojok kanan atas
      title: 'Galeri Foto',
      theme: ThemeData(primarySwatch: Colors.blue), // tema utama aplikasi
      home: const SplashScreen(), // pertama kali buka → tampil SplashScreen
    );
  }
}

//
// ✅ SPLASH SCREEN
//
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Setelah 2 detik → pindah ke MainPage
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        // Menampilkan logo atau gambar awal aplikasi
        child: Image(
          image: AssetImage("assets/images/splash_icon.jpeg"),
          width: 120,
          height: 120,
        ),
      ),
    );
  }
}

//
// ✅ HALAMAN UTAMA DENGAN BOTTOM NAVIGATION BAR
//
class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int currentIndex = 0; // index halaman aktif (0 = Foto, 1 = Album, 2 = Jelajah)

  // daftar halaman yang ditampilkan
  final pages = const [
    FotoPage(),
    AlbumPage(),
    JelajahPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex], // tampilkan halaman sesuai index aktif
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex, // menandai tab yang aktif
        onTap: (i) => setState(() => currentIndex = i), // ubah halaman saat ditekan
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.photo), label: "Foto"),
          BottomNavigationBarItem(icon: Icon(Icons.photo_album), label: "Album"),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: "Jelajah"),
        ],
      ),
    );
  }
}

//
// ✅ HELPER WIDGET - Supaya kode lebih singkat & rapi
//

// Header (judul + titik 3 opsional)
Widget buildHeader(String title, {bool centerTitle = true}) {
  return Row(
    mainAxisAlignment:
        centerTitle ? MainAxisAlignment.spaceBetween : MainAxisAlignment.end,
    children: [
      if (centerTitle) const Spacer(), // spacer kiri
      if (centerTitle)
        Text(title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      if (centerTitle) const Spacer(), // spacer kanan
      const Icon(Icons.more_vert), // ikon titik 3
    ],
  );
}

// Kotak search bar (hanya icon search, tanpa textfield)
Widget buildSearchBar(BuildContext context, {double height = 30}) {
  return Center(
    child: Container(
      width: MediaQuery.of(context).size.width * 0.6, // lebarnya 60% layar
      height: height, // tinggi bisa diubah
      decoration: BoxDecoration(
        color: Colors.grey[200], // warna abu-abu muda
        borderRadius: BorderRadius.circular(20), // rounded corner
      ),
      child: const Center(
        child: Icon(Icons.search, color: Colors.grey, size: 20),
      ),
    ),
  );
}

// Bagian foto per tanggal (judul + kumpulan gambar)
Widget buildFotoSection(
    BuildContext context, String title, List<String> images) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      buildImageRow(context, images), // tampilkan baris foto
      const SizedBox(height: 16),
    ],
  );
}

// Grid album (untuk AlbumPage)
Widget buildAlbumGrid(List<Map<String, String>> albums) {
  return GridView.builder(
    shrinkWrap: true, // biar bisa dipakai dalam ListView
    physics: const NeverScrollableScrollPhysics(), // supaya tidak scroll sendiri
    itemCount: albums.length,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3, // 3 kolom per baris
      crossAxisSpacing: 8, // jarak horizontal antar kotak
      mainAxisSpacing: 12, // jarak vertikal antar kotak
      childAspectRatio: 0.85, // proporsi kotak
    ),
    itemBuilder: (_, i) => Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12), // rounded sudut gambar
          child: AspectRatio(
            aspectRatio: 1, // persegi
            child: Image.asset(albums[i]["image"]!, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 6),
        // teks nama album
        Text(albums[i]["title"]!, overflow: TextOverflow.ellipsis),
      ],
    ),
  );
}

// ✅ Baris gambar untuk FotoPage → bisa diklik untuk fullscreen
Widget buildImageRow(BuildContext context, List<String> images) {
  return Wrap(
    spacing: 8, // jarak antar gambar
    runSpacing: 8, // jarak antar baris gambar
    children: images.map((img) {
      return GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FullscreenImagePage(imagePath: img),
          ),
        ),
        child: Hero(
          tag: img, // Hero → animasi transisi halus
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(img, width: 100, height: 100, fit: BoxFit.cover),
          ),
        ),
      );
    }).toList(),
  );
}

//
// ✅ FOTO PAGE (halaman utama berisi foto)
//
class FotoPage extends StatelessWidget {
  const FotoPage({super.key});

  // list foto per kategori tanggal
  final today = const ["assets/images/foto1.jpeg"];
  final yesterday = const [
    "assets/images/foto2.jpeg",
    "assets/images/foto3.jpeg",
    "assets/images/foto4.jpeg"
  ];
  final may27 = const [
    "assets/images/foto5.jpeg",
    "assets/images/foto6.jpeg",
    "assets/images/foto7.jpeg",
    "assets/images/foto8.jpeg"
  ];
  final may20 = const [
    "assets/images/foto9.jpeg",
    "assets/images/foto10.jpeg",
    "assets/images/foto11.jpeg",
    "assets/images/foto12.jpeg"
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          buildHeader("Gambar"), // judul + titik 3 di kanan atas
          const SizedBox(height: 12),
          buildSearchBar(context), // kotak pencarian
          const SizedBox(height: 20),
          // tampilkan foto per tanggal
          buildFotoSection(context, "Hari Ini", today),
          buildFotoSection(context, "Kemarin", yesterday),
          buildFotoSection(context, "27 Mei", may27),
          buildFotoSection(context, "20 Mei", may20),
        ],
      ),
    );
  }
}

//
// ✅ ALBUM PAGE
//
class AlbumPage extends StatelessWidget {
  const AlbumPage({super.key});

  // album utama
  final albums = const [
    {"title": "Terbaru", "image": "assets/images/foto1.jpeg"},
    {"title": "Camera", "image": "assets/images/foto2.jpeg"},
    {"title": "Video", "image": "assets/images/foto3.jpeg"},
    {"title": "Screenshots", "image": "assets/images/foto4.jpeg"},
  ];

  // album lainnya
  final otherAlbums = const [
    {"title": "Album 1", "image": "assets/images/foto5.jpeg"},
    {"title": "Album 2", "image": "assets/images/foto6.jpeg"},
    {"title": "Album 3", "image": "assets/images/foto7.jpeg"},
    {"title": "Album 4", "image": "assets/images/foto8.jpeg"},
    {"title": "Album 5", "image": "assets/images/foto9.jpeg"},
    {"title": "Album 6", "image": "assets/images/foto10.jpeg"},
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          buildHeader("", centerTitle: false), // hanya titik 3 kanan atas
          const SizedBox(height: 12),
          buildSearchBar(context, height: 20), // lebih ramping
          const SizedBox(height: 20),
          buildAlbumGrid(albums), // grid album utama
          const SizedBox(height: 20),
          const Center(
            child: Text("Album Lainnya",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 12),
          buildAlbumGrid(otherAlbums), // grid album lainnya
        ],
      ),
    );
  }
}

//
// ✅ JELAJAH PAGE
//
class JelajahPage extends StatelessWidget {
  const JelajahPage({super.key});

  final years = const [
    {"year": "2021", "image": "assets/images/foto6.jpeg"},
    {"year": "2022", "image": "assets/images/foto7.jpeg"},
    {"year": "2023", "image": "assets/images/foto8.jpeg"},
    {"year": "2024", "image": "assets/images/foto9.jpeg"},
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Center(
            child: Text("Jelajah",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 20),
          // list tahun + gambar
          ...years.map((data) {
            return Column(
              children: [
                Text(data["year"]!,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(data["image"]!,
                      height: 120, width: double.infinity, fit: BoxFit.cover),
                ),
                const SizedBox(height: 24),
              ],
            );
          }),
        ],
      ),
    );
  }
}

//
// ✅ FULLSCREEN PREVIEW FOTO
//
class FullscreenImagePage extends StatelessWidget {
  final String imagePath;
  const FullscreenImagePage({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // latar belakang hitam
      body: GestureDetector(
        onTap: () => Navigator.pop(context), // tap layar → kembali
        child: Center(
          child: Hero(
            tag: imagePath, // animasi transisi dari thumbnail ke fullscreen
            child: Image.asset(imagePath, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
