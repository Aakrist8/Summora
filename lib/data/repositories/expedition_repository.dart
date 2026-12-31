import 'package:summora/core/constants/app_assets.dart';
import 'package:summora/data/models/expedition_model.dart';

final List<Expedition> allExpeditions = [
  Expedition(
    id: 'ebc',
    name: 'Everest Base Camp',
    region: 'Himalayas, Nepal',
    type: ExpeditionType.realWorld,
    totalKm: 100,
    estimatedDays: 14,
    difficulty: Difficulty.challenging,
    maxElevationM: 5364,
    description:
        'The classic journey into the heart of the Khumbu. Follow the Dudh Koshi river through Sherpa villages, cross swaying suspension bridges, and climb beneath the tallest mountain on Earth to its base camp at 5,364 metres.',
    coverUrl: img(everestCover),
    checkpoints: [
      Checkpoint(id: 'lukla', name: 'Lukla', km: 0, elevationM: 2860, tagline: 'Gateway to the Khumbu', story: 'Your virtual journey begins at Tenzing-Hillary Airport, one of the most dramatic airstrips in the world, carved into a mountainside at 2,860 metres. Every Everest trek starts with this steep, short runway — and now, so does yours.', imageUrl: img(forestCover, w: 1000)),
      Checkpoint(id: 'phakding', name: 'Phakding', km: 10, elevationM: 2650, tagline: 'Along the Dudh Koshi', story: 'You descend through pine forest to the village of Phakding on the banks of the Dudh Koshi river. Prayer flags snap in the mountain air and the first glimpses of snow peaks appear through the pines.', imageUrl: img(mistCover, w: 1000)),
      Checkpoint(id: 'namche', name: 'Namche Bazaar', km: 34, elevationM: 3440, tagline: 'Capital of the Sherpa', story: 'A steep climb through rhododendron forest brings you to Namche Bazaar, the Sherpa capital. Bakeries, gear shops and tea houses cling to the hillside — and on a clear morning, Everest itself appears on the horizon.', imageUrl: img(lakeCover, w: 1000)),
      Checkpoint(id: 'tengboche', name: 'Tengboche', km: 54, elevationM: 3860, tagline: 'The monastery above the clouds', story: 'The trail winds through ancient forest to Tengboche Monastery, the largest in the Khumbu. Monks chant below a backdrop of Ama Dablam — arguably the most beautiful mountain in the Himalayas.', imageUrl: img(alpsCover, w: 1000)),
      Checkpoint(id: 'dingboche', name: 'Dingboche', km: 72, elevationM: 4410, tagline: 'Gateway to Island Peak', story: 'Above the treeline now, the air thins and the landscape turns to stone and ice. Dingboche sits in a wide glacial valley ringed by towering peaks, a place to rest and acclimatise for the final push.', imageUrl: img(peakCover, w: 1000)),
      Checkpoint(id: 'lobuche', name: 'Lobuche', km: 86, elevationM: 4910, tagline: 'On the Khumbu Glacier', story: 'You walk beside the grinding Khumbu Glacier, a river of ice and rock carrying the stories of a thousand expeditions. Lobuche is a small settlement of stone lodges beneath Lhotse, the world\'s fourth-highest mountain.', imageUrl: img(valleyCover, w: 1000)),
      Checkpoint(id: 'basecamp', name: 'Everest Base Camp', km: 100, elevationM: 5364, tagline: 'Beneath the highest point on Earth', story: 'You made it. At 5,364 metres, colourful prayer flags whip above the Khumbu Icefall while Everest — 8,849 metres and still growing — fills the sky. Every step you walked in real life brought you here. This is your Everest.', imageUrl: img(everestCover, w: 1000)),
    ],
  ),
  Expedition(
    id: 'annapurna',
    name: 'Annapurna Circuit',
    region: 'Himalayas, Nepal',
    type: ExpeditionType.realWorld,
    totalKm: 180,
    estimatedDays: 16,
    difficulty: Difficulty.challenging,
    maxElevationM: 5416,
    description:
        'One of the world\'s great treks, circling the Annapurna massif from subtropical valleys to the Thorong La pass at 5,416 metres — through apple orchards, Tibetan villages and the deepest gorge on Earth.',
    coverUrl: img(annapurnaCover),
    checkpoints: [
      Checkpoint(id: 'besisahar', name: 'Besisahar', km: 0, elevationM: 760, tagline: 'Where the Marsyangdi begins', story: 'Your circuit starts in the subtropical foothills at Besisahar, where rice terraces climb green hillsides and the Marsyangdi river rushes down from the Annapurnas.', imageUrl: img(mistCover, w: 1000)),
      Checkpoint(id: 'tal', name: 'Tal Village', km: 45, elevationM: 1700, tagline: 'A waterfall village', story: 'Days of walking bring you to Tal, where a waterfall crashes beside stone-roofed houses in the Marsyangdi valley. Enormous cliffs close in on both sides.', imageUrl: img(forestCover, w: 1000)),
      Checkpoint(id: 'manang', name: 'Manang', km: 90, elevationM: 3540, tagline: 'The high desert', story: 'Manang is a windswept village of flat-roofed stone houses beneath Annapurna II. The landscape turns to alpine desert, and butter tea becomes a daily ritual before the pass.', imageUrl: img(valleyCover, w: 1000)),
      Checkpoint(id: 'thorongla', name: 'Thorong La Pass', km: 135, elevationM: 5416, tagline: '5,416 metres — the roof of the trek', story: 'A pre-dawn climb over Thorong La, one of the highest trekking passes in the world. Prayer-flagged cairns mark the summit, with the entire Annapurna range spread out below.', imageUrl: img(annapurnaCover, w: 1000)),
      Checkpoint(id: 'kagbeni', name: 'Kagbeni', km: 160, elevationM: 2800, tagline: 'Into the Mustang desert', story: 'You descend into the rain-shadow of Mustang — a landscape of eroded canyons, whitewashed villages and monasteries that feels more like Tibet than Nepal.', imageUrl: img(sunsetCover, w: 1000)),
      Checkpoint(id: 'muktinath', name: 'Muktinath', km: 180, elevationM: 3760, tagline: 'The place of liberation', story: 'Your circuit ends at Muktinath, a sacred site for Hindus and Buddhists alike, where 108 water spouts pour from a cliff. A fitting, peaceful finish to an epic crossing.', imageUrl: img(lakeCover, w: 1000)),
    ],
  ),
  Expedition(
    id: 'langtang',
    name: 'Langtang Valley',
    region: 'Himalayas, Nepal',
    type: ExpeditionType.realWorld,
    totalKm: 65,
    estimatedDays: 7,
    difficulty: Difficulty.moderate,
    maxElevationM: 4773,
    description:
        'A shorter, quieter Himalayan journey into the Langtang valley — a glacial trough of rhododendron forest, Tamang villages and yak pastures, watched over by Langtang Lirung.',
    coverUrl: img(langtangCover),
    checkpoints: [
      Checkpoint(id: 'syabrubesi', name: 'Syabrubesi', km: 0, elevationM: 1460, tagline: 'Trailhead on the Trishuli', story: 'The journey begins in Syabrubesi, a hillside town on the Trishuli river. The air is warm, the hills are green, and the trail north leads deep into Langtang National Park.', imageUrl: img(forestCover, w: 1000)),
      Checkpoint(id: 'lamahotel', name: 'Lama Hotel', km: 18, elevationM: 2470, tagline: 'Deep in the forest', story: 'You climb through oak and rhododendron forest alive with langur monkeys, sleeping to the sound of the Langtang river far below the bends of the trail.', imageUrl: img(hikerCover, w: 1000)),
      Checkpoint(id: 'langtangvillage', name: 'Langtang Village', km: 38, elevationM: 3430, tagline: 'Rebuilt with hope', story: 'The valley opens wide around Langtang\'s main village, rebuilt after the 2015 earthquake by its resilient Tamang community. Cheese factories and yak pastures dot the glacial plain.', imageUrl: img(alpsCover, w: 1000)),
      Checkpoint(id: 'kyanjin', name: 'Kyanjin Gompa', km: 55, elevationM: 3870, tagline: 'Beneath the icefall', story: 'Kyanjin Gompa is a small monastery settlement at the head of the valley, beneath the thundering Langtang icefall. Fresh yak cheese is served daily with mountain views.', imageUrl: img(mistCover, w: 1000)),
      Checkpoint(id: 'tserko', name: 'Tserko Ri Summit', km: 65, elevationM: 4773, tagline: 'A sunrise above the valley', story: 'A steep morning climb to Tserko Ri rewards you with a panoramic sunrise: Langtang Lirung, Dorje Lakpa and a sea of peaks stretching to Tibet.', imageUrl: img(langtangCover, w: 1000)),
    ],
  ),
  Expedition(
    id: 'manaslu',
    name: 'Manaslu Circuit',
    region: 'Himalayas, Nepal',
    type: ExpeditionType.realWorld,
    totalKm: 140,
    estimatedDays: 14,
    difficulty: Difficulty.challenging,
    maxElevationM: 5160,
    description:
        'A wild, less-travelled circuit around Manaslu — the eighth-highest mountain in the world — crossing the Larkya La pass through remote Nubri villages that still feel a world apart.',
    coverUrl: img(manasluCover),
    checkpoints: [
      Checkpoint(id: 'soti_khola', name: 'Soti Khola', km: 0, elevationM: 700, tagline: 'Into the Budhi Gandaki valley', story: 'Your Manaslu journey starts in subtropical forest on the banks of the Budhi Gandaki, one of Nepal\'s great untamed rivers.', imageUrl: img(forestCover, w: 1000)),
      Checkpoint(id: 'machha', name: 'Machha Khola', km: 30, elevationM: 900, tagline: 'Riverside trails', story: 'The trail hugs the river through Sal forest and terraced farms, crossing suspension bridges strung across turquoise water.', imageUrl: img(hikerCover, w: 1000)),
      Checkpoint(id: 'samagaun', name: 'Samagaun', km: 85, elevationM: 3530, tagline: 'Village beneath the eighth peak', story: 'After a long climb, Samagaun reveals itself: a stone village beneath an enormous south face of Manaslu, with houses stacked like a amphitheatre.', imageUrl: img(manasluCover, w: 1000)),
      Checkpoint(id: 'samdo', name: 'Samdo', km: 105, elevationM: 3690, tagline: 'The last village before the pass', story: 'Samdo is the final Tibetan refugee settlement before the Larkya La — a windy, prayer-flagged village at the edge of the high desert.', imageUrl: img(sunsetCover, w: 1000)),
      Checkpoint(id: 'larkya', name: 'Larkya La Pass', km: 125, elevationM: 5160, tagline: 'Crossing the watershed', story: 'The long, gradual climb over Larkya La is the crux of the circuit. From the pass, Himlung Himal and Cheo Himal fill the sky in every direction.', imageUrl: img(peakCover, w: 1000)),
      Checkpoint(id: 'bhimthang', name: 'Bhimthang', km: 140, elevationM: 3590, tagline: 'Meadows below Manaslu', story: 'You descend through rhododendron and meadow to Bhimthang, completing the crossing with Manaslu glowing behind you in the evening light.', imageUrl: img(valleyCover, w: 1000)),
    ],
  ),
  Expedition(
    id: 'custom50',
    name: '50 km Mountain Adventure',
    region: 'Custom Challenge',
    type: ExpeditionType.custom,
    totalKm: 50,
    estimatedDays: 8,
    difficulty: Difficulty.easy,
    maxElevationM: 2100,
    description:
        'A gentle first summit. Fifty kilometres of everyday walking carry you from the trailhead through pine forest and alpine meadow to a summit viewpoint — perfect for your first virtual expedition.',
    coverUrl: img(ridgeCover),
    checkpoints: [
      Checkpoint(id: 'c50-start', name: 'Trailhead', km: 0, elevationM: 900, tagline: 'Laces tied, pack ready', story: 'Every expedition starts with a single step. Your 50 km adventure begins at the trailhead, with the whole mountain ahead of you.', imageUrl: img(hikerCover, w: 1000)),
      Checkpoint(id: 'c50-forest', name: 'Pine Forest Camp', km: 12, elevationM: 1300, tagline: 'Into the green', story: 'The trail climbs through cool pine forest, where light falls in green shafts between the trees.', imageUrl: img(forestCover, w: 1000)),
      Checkpoint(id: 'c50-ridge', name: 'Ridge Lookout', km: 25, elevationM: 1750, tagline: 'Halfway, above the valley', story: 'Halfway there. From the ridge lookout, the valley you started in is a patchwork far below.', imageUrl: img(ridgeCover, w: 1000)),
      Checkpoint(id: 'c50-lake', name: 'Alpine Lake', km: 38, elevationM: 1900, tagline: 'Still water, high peaks', story: 'A still alpine lake mirrors the peaks at golden hour — a perfect rest stop on the final climb.', imageUrl: img(lakeCover, w: 1000)),
      Checkpoint(id: 'c50-summit', name: 'Summit Meadow', km: 50, elevationM: 2100, tagline: 'Fifty kilometres done', story: 'Summit meadow. Fifty kilometres of real-world steps later, you stand above the forest with the whole range in view.', imageUrl: img(sunsetCover, w: 1000)),
    ],
  ),
  Expedition(
    id: 'custom100',
    name: '100 km Himalayan Challenge',
    region: 'Custom Challenge',
    type: ExpeditionType.custom,
    totalKm: 100,
    estimatedDays: 15,
    difficulty: Difficulty.moderate,
    maxElevationM: 4800,
    description:
        'A serious test of consistency: one hundred kilometres through river valleys, suspension bridges and high villages to a sunrise peak. Built for walkers who want a Himalayan-sized goal.',
    coverUrl: img(nightCover),
    checkpoints: [
      Checkpoint(id: 'c100-start', name: 'Base Village', km: 0, elevationM: 1400, tagline: 'The challenge begins', story: 'One hundred kilometres. It sounds like a lot — until you remember it is only a strong week of everyday walking at a time.', imageUrl: img(mistCover, w: 1000)),
      Checkpoint(id: 'c100-bridge', name: 'Suspension Bridge', km: 20, elevationM: 1800, tagline: 'Across the gorge', story: 'The trail crosses a swaying suspension bridge high above a turquoise torrent, prayer flags streaming from the cables.', imageUrl: img(hikerCover, w: 1000)),
      Checkpoint(id: 'c100-village', name: 'Sherpa Village', km: 45, elevationM: 2900, tagline: 'Stone houses, warm tea', story: 'A hillside village of stone and slate, where the teahouse owner insists on one more cup of tea before you go.', imageUrl: img(alpsCover, w: 1000)),
      Checkpoint(id: 'c100-camp', name: 'High Camp', km: 70, elevationM: 4100, tagline: 'Sleeping under the stars', story: 'High camp beneath a ceiling of stars. Tomorrow\'s sunrise peak is silhouetted against the Milky Way.', imageUrl: img(nightCover, w: 1000)),
      Checkpoint(id: 'c100-peak', name: 'Sunrise Peak', km: 100, elevationM: 4800, tagline: 'One hundred kilometres', story: 'Sunrise from the summit — one hundred kilometres of real steps, thirty sunrises of real walking, one enormous personal achievement.', imageUrl: img(peakCover, w: 1000)),
    ],
  ),
  Expedition(
    id: 'custom250',
    name: '250 km Explorer Journey',
    region: 'Custom Challenge',
    type: ExpeditionType.custom,
    totalKm: 250,
    estimatedDays: 38,
    difficulty: Difficulty.extreme,
    maxElevationM: 6000,
    description:
        'The ultimate test. Two hundred and fifty kilometres — river valleys, monastery villages, glaciers and a 6,000-metre summit — a journey measured in seasons, not weekends.',
    coverUrl: img(valleyCover),
    checkpoints: [
      Checkpoint(id: 'c250-start', name: 'Gateway Town', km: 0, elevationM: 800, tagline: 'A very long way to go', story: '250 kilometres. Most people never walk this on purpose. You are about to — one ordinary day at a time.', imageUrl: img(forestCover, w: 1000)),
      Checkpoint(id: 'c250-river', name: 'River Valley', km: 50, elevationM: 1500, tagline: 'Following the water', story: 'Fifty kilometres in, the trail follows a glacier-fed river through terraced valley farms.', imageUrl: img(hikerCover, w: 1000)),
      Checkpoint(id: 'c250-monastery', name: 'Monastery Village', km: 100, elevationM: 3200, tagline: 'One hundred kilometres high', story: 'A monastery village of whitewashed walls and spinning prayer wheels — your third of the journey, done.', imageUrl: img(alpsCover, w: 1000)),
      Checkpoint(id: 'c250-glacier', name: 'Glacier Camp', km: 150, elevationM: 4600, tagline: 'On the ice', story: 'Glacier camp: blue ice, crevasses, and air so thin every step counts double. You keep walking anyway.', imageUrl: img(peakCover, w: 1000)),
      Checkpoint(id: 'c250-ridge', name: 'Windy Ridge', km: 190, elevationM: 5400, tagline: 'Nearly there', story: 'The ridge narrows, the wind rises, and the summit finally appears — closer than it has any right to be.', imageUrl: img(ridgeCover, w: 1000)),
      Checkpoint(id: 'c250-cross', name: 'High Col', km: 220, elevationM: 5800, tagline: 'The final pass', story: 'A high col between two giants. One last pass to cross before the long, glorious descent to the finish.', imageUrl: img(nightCover, w: 1000)),
      Checkpoint(id: 'c250-summit', name: 'Explorer Summit', km: 250, elevationM: 6000, tagline: '250 kilometres. Legend.', story: 'Explorer Summit. Two hundred and fifty real-world kilometres, walked one day at a time. Very few people ever do this. You did.', imageUrl: img(everestCover, w: 1000)),
    ],
  ),
];

Expedition expeditionById(String id) => allExpeditions.firstWhere((e) => e.id == id);


class ExpeditionRepository {
  static List<Expedition> get all => allExpeditions;
  static Expedition byId(String id) => expeditionById(id);
  static List<Expedition> get realWorld =>
      allExpeditions.where((e) => e.type == ExpeditionType.realWorld).toList();
  static List<Expedition> get custom =>
      allExpeditions.where((e) => e.type == ExpeditionType.custom).toList();
}
