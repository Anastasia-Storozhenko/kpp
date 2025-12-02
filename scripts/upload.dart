// scripts/upload_to_firestore_full_photos.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../lib/firebase_options.dart';

void main() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final String authorId = "KRyDHYGrEyNs0jeUhkbUD1iSOvW2";
  final String authorEmail = "makaka@gmail.com";
  final firestore = FirebaseFirestore.instance;

  const String baseUrl = "https://dtqtsknfoqsscviizfyn.supabase.co/storage/v1/object/public/art-photos";

  // ───────────────────────────────────────
  // 1. ВСІ 8 ОКРЕМИХ ФОТО (колекція photos)
  // ───────────────────────────────────────
  final List<Map<String, dynamic>> photos = [
    {
      "id": "p1",
      "title": "Urban Geometry",
      "description": "Contemporary architectural photography exploring city patterns",
      "tags": ["architecture", "modern", "urban", "geometry", "blackandwhite"],
      "date": Timestamp.fromDate(DateTime(2024)),
      "imageUrl": "$baseUrl/urban_geometry.jpg",
      "authorId": authorId,
      "authorEmail": authorEmail,
      "likes": <String>[],
    },
    {
      "id": "p2",
      "title": "Digital Dreams",
      "description": "AI-generated abstract art with vibrant color gradients",
      "tags": ["digital", "ai", "abstract", "color", "modern"],
      "date": Timestamp.fromDate(DateTime(2024)),
      "imageUrl": "$baseUrl/digital_dreams.jpg",
      "authorId": authorId,
      "authorEmail": authorEmail,
      "likes": <String>[],
    },
    {
      "id": "p3",
      "title": "Neon Reflections",
      "description": "Night photography capturing neon lights in urban environment",
      "tags": ["neon", "night", "urban", "reflection", "contemporary"],
      "date": Timestamp.fromDate(DateTime(2023)),
      "imageUrl": "$baseUrl/neon_reflections.jpg",
      "authorId": authorId,
      "authorEmail": authorEmail,
      "likes": <String>[],
    },
    {
      "id": "p4",
      "title": "Minimalist Waves",
      "description": "Digital art exploring minimalism and organic forms",
      "tags": ["minimalist", "digital", "waves", "organic", "calm"],
      "date": Timestamp.fromDate(DateTime(2024)),
      "imageUrl": "$baseUrl/minimalist_waves.jpg",
      "authorId": authorId,
      "authorEmail": authorEmail,
      "likes": <String>[],
    },
    {
      "id": "p5",
      "title": "Cyberpunk Alley",
      "description": "Futuristic urban landscape with cyberpunk aesthetics",
      "tags": ["cyberpunk", "futuristic", "urban", "night", "digital"],
      "date": Timestamp.fromDate(DateTime(2023)),
      "imageUrl": "$baseUrl/cyberpunk_alley.jpg",
      "authorId": authorId,
      "authorEmail": authorEmail,
      "likes": <String>[],
    },
    {
      "id": "p6",
      "title": "Fractal Universe",
      "description": "Mathematical art exploring fractal patterns and infinity",
      "tags": ["fractal", "mathematical", "digital", "pattern", "infinity"],
      "date": Timestamp.fromDate(DateTime(2024)),
      "imageUrl": "$baseUrl/fractal_universe.jpg",
      "authorId": authorId,
      "authorEmail": authorEmail,
      "likes": <String>[],
    },
    {
      "id": "p7",
      "title": "Glass Architecture",
      "description": "Modern skyscraper reflections in golden hour light",
      "tags": ["architecture", "glass", "reflection", "modern", "skyscraper"],
      "date": Timestamp.fromDate(DateTime(2023)),
      "imageUrl": "$baseUrl/glass_architecture.jpg",
      "authorId": authorId,
      "authorEmail": authorEmail,
      "likes": <String>[],
    },
    {
      "id": "p8",
      "title": "Data Flow",
      "description": "Abstract representation of digital data streams",
      "tags": ["data", "digital", "abstract", "flow", "technology"],
      "date": Timestamp.fromDate(DateTime(2024)),
      "imageUrl": "$baseUrl/data_flow.jpg",
      "authorId": authorId,
      "authorEmail": authorEmail,
      "likes": <String>[],
    },
  ];

  // ───────────────────────────────────────
  // 2. ВСІ 6 КОЛЕКЦІЙ З ПОВНИМИ ФОТО ВСЕРЕДИНІ
  // ───────────────────────────────────────
  final List<Map<String, dynamic>> collections = [
    // c1
    {
      "id": "c1",
      "title": "Contemporary Architecture",
      "description": "Collection of modern architectural photography from global cities",
      "tags": ["architecture", "modern", "urban", "global", "skyscrapers"],
      "date": Timestamp.fromDate(DateTime(2024, 3, 15)),
      "coverImageUrl": "$baseUrl/contemporary_architecture.jpg",
      "authorId": authorId,
      "authorEmail": authorEmail,
      "likes": <String>[],
      "photos": [
        {
          "id": "c1_p1",
          "title": "Shanghai Tower",
          "description": "Modern skyscraper architecture",
          "tags": ["skyscraper", "china", "modern"],
          "date": Timestamp.fromDate(DateTime(2023)),
          "imageUrl": "$baseUrl/shanghai_tower.jpg",
        },
        {
          "id": "c1_p2",
          "title": "Dubai Skyline",
          "description": "Futuristic city landscape",
          "tags": ["dubai", "skyline", "futuristic"],
          "date": Timestamp.fromDate(DateTime(2023)),
          "imageUrl": "$baseUrl/dubai_skyline.jpg",
        },
        {
          "id": "c1_p3",
          "title": "London Shard",
          "description": "Glass architecture masterpiece",
          "tags": ["london", "glass", "modern"],
          "date": Timestamp.fromDate(DateTime(2023)),
          "imageUrl": "$baseUrl/london_shard.jpg",
        },
      ]
    },
    // c2
    {
      "id": "c2",
      "title": "Digital Art Revolution",
      "description": "Exploring the boundaries of digital and AI-generated artwork",
      "tags": ["digital", "ai", "modern", "technology", "innovation"],
      "date": Timestamp.fromDate(DateTime(2024, 2, 10)),
      "coverImageUrl": "$baseUrl/digital_art_revolution.jpg",
      "authorId": authorId,
      "authorEmail": authorEmail,
      "likes": <String>[],
      "photos": [
        {
          "id": "c2_p1",
          "title": "Neural Networks",
          "description": "AI-generated abstract patterns",
          "tags": ["ai", "neural", "abstract"],
          "date": Timestamp.fromDate(DateTime(2024)),
          "imageUrl": "$baseUrl/neural_networks.jpg",
        },
        {
          "id": "c2_p2",
          "title": "Code Poetry",
          "description": "Visual representation of programming",
          "tags": ["code", "digital", "programming"],
          "date": Timestamp.fromDate(DateTime(2024)),
          "imageUrl": "$baseUrl/code_poetry.jpg",
        },
        {
          "id": "c2_p3",
          "title": "Virtual Reality",
          "description": "Immersive digital environments",
          "tags": ["vr", "digital", "immersive"],
          "date": Timestamp.fromDate(DateTime(2024)),
          "imageUrl": "$baseUrl/virtual_reality.jpg",
        },
      ]
    },
    // c3
    {
      "id": "c3",
      "title": "Urban Exploration",
      "description": "Street photography and urban landscapes from megacities",
      "tags": ["urban", "street", "city", "exploration", "modern"],
      "date": Timestamp.fromDate(DateTime(2024, 1, 20)),
      "coverImageUrl": "$baseUrl/urban_exploration.jpg",
      "authorId": authorId,
      "authorEmail": authorEmail,
      "likes": <String>[],
      "photos": [
        {
          "id": "c3_p1",
          "title": "Tokyo Nights",
          "description": "Neon-lit streets of Shibuya",
          "tags": ["tokyo", "neon", "night"],
          "date": Timestamp.fromDate(DateTime(2023)),
          "imageUrl": "$baseUrl/tokyo_nights.jpg",
        },
        {
          "id": "c3_p2",
          "title": "New York Flow",
          "description": "Time-lapse of Manhattan traffic",
          "tags": ["newyork", "timelapse", "urban"],
          "date": Timestamp.fromDate(DateTime(2023)),
          "imageUrl": "$baseUrl/newyork_flow.jpg",
        },
        {
          "id": "c3_p3",
          "title": "Berlin Walls",
          "description": "Urban art and graffiti",
          "tags": ["berlin", "graffiti", "streetart"],
          "date": Timestamp.fromDate(DateTime(2023)),
          "imageUrl": "$baseUrl/berlin_walls.jpg",
        },
      ]
    },
    // c4
    {
      "id": "c4",
      "title": "Minimalist Expressions",
      "description": "Clean, simple and powerful minimalist artwork",
      "tags": ["minimalist", "simple", "clean", "modern", "elegant"],
      "date": Timestamp.fromDate(DateTime(2024, 4, 5)),
      "coverImageUrl": "$baseUrl/minimalist_expressions.jpg",
      "authorId": authorId,
      "authorEmail": authorEmail,
      "likes": <String>[],
      "photos": [
        {
          "id": "c4_p1",
          "title": "White Space",
          "description": "Exploring negative space",
          "tags": ["whitespace", "minimal", "clean"],
          "date": Timestamp.fromDate(DateTime(2024)),
          "imageUrl": "$baseUrl/white_space.jpg",
        },
        {
          "id": "c4_p2",
          "title": "Simple Lines",
          "description": "Geometric precision",
          "tags": ["lines", "geometric", "precision"],
          "date": Timestamp.fromDate(DateTime(2024)),
          "imageUrl": "$baseUrl/simple_lines.jpg",
        },
        {
          "id": "c4_p3",
          "title": "Monochrome",
          "description": "Black and white minimalism",
          "tags": ["monochrome", "bw", "minimal"],
          "date": Timestamp.fromDate(DateTime(2024)),
          "imageUrl": "$baseUrl/monochrome.jpg",
        },
      ]
    },
    // c5
    {
      "id": "c5",
      "title": "Futuristic Visions",
      "description": "Artwork exploring future technologies and cyberpunk aesthetics",
      "tags": ["futuristic", "cyberpunk", "technology", "future", "sci-fi"],
      "date": Timestamp.fromDate(DateTime(2024, 3, 1)),
      "coverImageUrl": "$baseUrl/futuristic_visions.jpg",
      "authorId": authorId,
      "authorEmail": authorEmail,
      "likes": <String>[],
      "photos": [
        {
          "id": "c5_p1",
          "title": "Neon City 2077",
          "description": "Cyberpunk metropolis",
          "tags": ["cyberpunk", "neon", "future"],
          "date": Timestamp.fromDate(DateTime(2024)),
          "imageUrl": "$baseUrl/neon_city.jpg",
        },
        {
          "id": "c5_p2",
          "title": "Android Dreams",
          "description": "AI and robotics future",
          "tags": ["android", "ai", "robotics"],
          "date": Timestamp.fromDate(DateTime(2024)),
          "imageUrl": "$baseUrl/android_dreams.jpg",
        },
        {
          "id": "c5_p3",
          "title": "Hologram World",
          "description": "Digital holographic interfaces",
          "tags": ["hologram", "digital", "interface"],
          "date": Timestamp.fromDate(DateTime(2024)),
          "imageUrl": "$baseUrl/hologram_world.jpg",
        },
      ]
    },
    // c6
    {
      "id": "c6",
      "title": "Abstract Emotions",
      "description": "Expressive abstract art conveying deep emotions",
      "tags": ["abstract", "emotion", "expressive", "color", "modern"],
      "date": Timestamp.fromDate(DateTime(2024, 2, 28)),
      "coverImageUrl": "$baseUrl/abstract_emotions.jpg",
      "authorId": authorId,
      "authorEmail": authorEmail,
      "likes": <String>[],
      "photos": [
        {
          "id": "c6_p1",
          "title": "Color Storm",
          "description": "Energetic color explosion",
          "tags": ["color", "energy", "storm"],
          "date": Timestamp.fromDate(DateTime(2024)),
          "imageUrl": "$baseUrl/color_storm.jpg",
        },
        {
          "id": "c6_p2",
          "title": "Silent Whisper",
          "description": "Subtle emotional tones",
          "tags": ["subtle", "emotion", "quiet"],
          "date": Timestamp.fromDate(DateTime(2024)),
          "imageUrl": "$baseUrl/silent_whisper.jpg",
        },
        {
          "id": "c6_p3",
          "title": "Chaos Theory",
          "description": "Organized chaos in art",
          "tags": ["chaos", "theory", "organized"],
          "date": Timestamp.fromDate(DateTime(2024)),
          "imageUrl": "$baseUrl/chaos_theory.jpg",
        },
      ]
    },
  ];

  // ───────────────────────────────────────
  // ЗАЛИВАЄМО ВСЕ
  // ───────────────────────────────────────
  print("Починаємо заливку...");

  for (var photo in photos) {
    await firestore.collection('photos').doc(photo['id']).set(photo);
    print("Фото: ${photo['title']}");
  }

  for (var coll in collections) {
    await firestore.collection('collections').doc(coll['id']).set(coll);
    print("Колекція: ${coll['title']} (з ${coll['photos'].length} фото всередині)");
  }

  print("ВСЕ ЗАЛИТО В FIRESTORE!");
  print("→ 8 окремих фото");
  print("→ 6 колекцій з повними фото всередині");
  print("→ Поле likes: [] в усіх документах");
  print("Йди в Firebase Console → Firestore → і насолоджуйся!");
}
