// UTS - MUSIC / FILM APP (single-file Flutter example)
// Save this as lib/main.dart in a new Flutter project.

import 'package:flutter/material.dart';

void main() {
  runApp(UTSMusicFilmApp());
}

class UTSMusicFilmApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UTS Music/Film',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => LoginPage(),
        '/list': (context) => ListPage(),
      },
      // onGenerateRoute used for passing item to detail page
      onGenerateRoute: (settings) {
        if (settings.name == '/detail') {
          final item = settings.arguments as MediaItem;
          return MaterialPageRoute(
            builder: (context) => DetailPage(item: item),
          );
        }
        return null;
      },
    );
  }
}

// --------------------
// Models
// --------------------
class MediaItem {
  final String id;
  final String title;
  final String subtitle; // artist or director
  final String imageUrl;
  final String description;
  final double rating;
  final bool isMovie; // true=movie, false=music

  MediaItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.description,
    required this.rating,
    required this.isMovie,
  });
}

// Sample data — pick a unique niche: INDIE FILMS & INDIE MUSIC
final List<MediaItem> sampleItems = [
  MediaItem(
    id: 'm1',
    title: 'Midnight Radio',
    subtitle: 'Lo-Fi Band',
    imageUrl: 'https://picsum.photos/seed/m1/600/400',
    description:
        'A dreamy lo-fi album that captures midnight city drives and quiet cafes. Perfect for studying and introspection.',
    rating: 4.2,
    isMovie: false,
  ),
  MediaItem(
    id: 'f1',
    title: 'Paper Boats',
    subtitle: 'Directed by A. Santoso',
    imageUrl: 'https://picsum.photos/seed/f1/600/400',
    description:
        'An intimate indie film about childhood promises and the ripples of small decisions. Shot on 16mm for warmth.',
    rating: 4.6,
    isMovie: true,
  ),
  MediaItem(
    id: 'm2',
    title: 'Neon Dusk',
    subtitle: 'Synthwave Collective',
    imageUrl: 'https://picsum.photos/seed/m2/600/400',
    description:
        'Retro synth textures with modern beats; a soundtrack for night drives and neon-lit streets.',
    rating: 4.0,
    isMovie: false,
  ),
  MediaItem(
    id: 'f2',
    title: 'The Last Lantern',
    subtitle: 'Directed by R. Putra',
    imageUrl: 'https://picsum.photos/seed/f2/600/400',
    description:
        'A contemplative drama set in a coastal village. Themes of loss, memory, and letting go.',
    rating: 4.8,
    isMovie: true,
  ),
  MediaItem(
    id: 'm3',
    title: 'Field Notes',
    subtitle: 'Acoustic Sessions',
    imageUrl: 'https://picsum.photos/seed/m3/600/400',
    description:
        'Stripped-down acoustic tracks recorded in small venues. Close, personal, and honest.',
    rating: 3.9,
    isMovie: false,
  ),
];

// --------------------
// Login Page
// --------------------
class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  void _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    // Simulate network / authentication delay
    await Future.delayed(Duration(seconds: 1));

    // Very simple mock 'authentication'
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email == 'uts@student.com' && password == 'uts123') {
      // success
      Navigator.pushReplacementNamed(context, '/list');
    } else {
      // fail
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login gagal — gunakan uts@student.com / uts123')),
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Spacer(),
              Icon(Icons.movie_filter, size: 92, color: Theme.of(context).primaryColor),
              SizedBox(height: 16),
              Text('Indie Music & Film', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
              SizedBox(height: 24),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(labelText: 'Email'),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Email wajib diisi';
                        if (!v.contains('@')) return 'Format email tidak valid';
                        return null;
                      },
                    ),
                    SizedBox(height: 12),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(labelText: 'Password'),
                      validator: (v) => (v == null || v.length < 4) ? 'Password minimal 4 karakter' : null,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  child: _isLoading ? CircularProgressIndicator(color: Colors.white) : Text('Masuk'),
                ),
              ),

              SizedBox(height: 12),
              Text('akun demo: uts@student.com / uts123', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
              Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------
// List Page
// --------------------
class ListPage extends StatefulWidget {
  @override
  _ListPageState createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  String _filter = 'All';
  List<MediaItem> _items = sampleItems;
  final Set<String> _favorites = Set<String>();

  @override
  Widget build(BuildContext context) {
    final filtered = _filter == 'All'
        ? _items
        : ( _filter == 'Movies' ? _items.where((e) => e.isMovie).toList() : _items.where((e) => !e.isMovie).toList());

    return Scaffold(
      appBar: AppBar(
        title: Text('Discover — Indie Picks'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) => setState(() => _filter = v),
            itemBuilder: (context) => [
              PopupMenuItem(value: 'All', child: Text('All')),
              PopupMenuItem(value: 'Movies', child: Text('Movies')),
              PopupMenuItem(value: 'Music', child: Text('Music')),
            ],
            icon: Icon(Icons.filter_list),
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.68,
          ),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final item = filtered[index];
            return GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, '/detail', arguments: item);
              },
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                      child: AspectRatio(
                        aspectRatio: 16/9,
                        child: Image.network(item.imageUrl, fit: BoxFit.cover, errorBuilder: (ctx, e, s) => Container(color: Colors.grey[200], child: Icon(Icons.broken_image))),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: TextStyle(fontWeight: FontWeight.w600)),
                          SizedBox(height: 4),
                          Text(item.subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.star, size: 14, color: Colors.amber),
                                  SizedBox(width: 4),
                                  Text(item.rating.toString()),
                                ],
                              ),
                              IconButton(
                                icon: Icon(_favorites.contains(item.id) ? Icons.favorite : Icons.favorite_border, color: _favorites.contains(item.id) ? Colors.red : null),
                                onPressed: () {
                                  setState(() {
                                    if (_favorites.contains(item.id)) _favorites.remove(item.id);
                                    else _favorites.add(item.id);
                                  });
                                },
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// --------------------
// Detail Page
// --------------------
class DetailPage extends StatefulWidget {
  final MediaItem item;
  const DetailPage({required this.item});

  @override
  _DetailPageState createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool _isPlaying = false;
  bool _fav = false;

  void _togglePlay() {
    setState(() => _isPlaying = !_isPlaying);
    // In a real app, hook to audio/video player
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_isPlaying ? 'Playing ▶️' : 'Paused ⏸️')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
        actions: [
          IconButton(
            icon: Icon(_fav ? Icons.favorite : Icons.favorite_border, color: _fav ? Colors.red : null),
            onPressed: () => setState(() => _fav = !_fav),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16/9,
              child: Image.network(item.imageUrl, width: double.infinity, fit: BoxFit.cover, errorBuilder: (ctx, e, s) => Container(color: Colors.grey[200], child: Icon(Icons.broken_image, size: 48))),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text(item.subtitle, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber),
                      SizedBox(width: 6),
                      Text(item.rating.toString()),
                      SizedBox(width: 20),
                      Chip(label: Text(item.isMovie ? 'Movie' : 'Music')),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(item.description, style: TextStyle(fontSize: 16, height: 1.4)),

                  SizedBox(height: 18),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _togglePlay,
                        icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                        label: Text(_isPlaying ? 'Pause' : (item.isMovie ? 'Play Trailer' : 'Play')),
                      ),
                      SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added to playlist')));
                        },
                        icon: Icon(Icons.playlist_add),
                        label: Text('Add'),
                      ),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// --------------------
// End of file
// --------------------