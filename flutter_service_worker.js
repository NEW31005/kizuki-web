'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {".git/COMMIT_EDITMSG": "065d860d3e113393f705ba93e6b68f38",
".git/config": "b47fbf0021cfb7a121603ae2596dc597",
".git/description": "a0a7c3fff21f2aea3cfa1d0316dd816c",
".git/HEAD": "5ab7a4355e4c959b0c5c008f202f51ec",
".git/hooks/applypatch-msg.sample": "ce562e08d8098926a3862fc6e7905199",
".git/hooks/commit-msg.sample": "579a3c1e12a1e74a98169175fb913012",
".git/hooks/fsmonitor-watchman.sample": "a0b2633a2c8e97501610bd3f73da66fc",
".git/hooks/post-update.sample": "2b7ea5cee3c49ff53d41e00785eb974c",
".git/hooks/pre-applypatch.sample": "054f9ffb8bfe04a599751cc757226dda",
".git/hooks/pre-commit.sample": "305eadbbcd6f6d2567e033ad12aabbc4",
".git/hooks/pre-merge-commit.sample": "39cb268e2a85d436b9eb6f47614c3cbc",
".git/hooks/pre-push.sample": "2c642152299a94e05ea26eae11993b13",
".git/hooks/pre-rebase.sample": "56e45f2bcbc8226d2b4200f7c46371bf",
".git/hooks/pre-receive.sample": "2ad18ec82c20af7b5926ed9cea6aeedd",
".git/hooks/prepare-commit-msg.sample": "2b5c047bdb474555e1787db32b2d2fc5",
".git/hooks/push-to-checkout.sample": "c7ab00c7784efeadad3ae9b228d4b4db",
".git/hooks/sendemail-validate.sample": "4d67df3a8d5c98cb8565c07e42be0b04",
".git/hooks/update.sample": "647ae13c682f7827c22f5fc08a03674e",
".git/index": "59092f8117e0d613346f658d1c4c0e56",
".git/info/exclude": "036208b4a1ab4a235d75c181e685e5a3",
".git/logs/HEAD": "1d2860b821123bed8bb8c544d90b1805",
".git/logs/refs/heads/gh-pages": "0c79485a11f8c8e11d5e0271a2d69413",
".git/logs/refs/remotes/origin/gh-pages": "4abebfd575ee44ef07e38589380a4fab",
".git/objects/05/d848f2eb9585a0642624d96c7165cb5c7ecbca": "021b69658849ddfd8695cb847893c02f",
".git/objects/07/64907b889b2db72913f5fe40444d2c30016563": "ef17f55c555a110aa3f316653262206b",
".git/objects/08/27c17254fd3959af211aaf91a82d3b9a804c2f": "360dc8df65dabbf4e7f858711c46cc09",
".git/objects/12/4a8405478f12aa2040ae0ff2211dc2b95270ec": "7d73682029e9e17dc002e1e8289b4454",
".git/objects/1f/23fed9c435804990c121d6113cb0c25d223141": "441986ce8a2a0b31ceee5974ac679a06",
".git/objects/3a/8cda5335b4b2a108123194b84df133bac91b23": "1636ee51263ed072c69e4e3b8d14f339",
".git/objects/3b/5539113e0692bc91b39d9025f728e1a06cb8ea": "ac5fcabc250bc470465213c2a1f33d9c",
".git/objects/3f/1cd587f0000e1aae51aaac3140dc6afe5e159c": "159ea2d576382e4ce92d44023667c9ed",
".git/objects/44/6a9affc53dbbcbacb6b858dd8a8a0149b76f13": "f810f3293d52923a38b28c6c58143063",
".git/objects/4b/27b8dff91f68c705615fc193ed80297caff9c4": "874c1c9c0efdf97e53fad6e398b9f5e7",
".git/objects/51/03e757c71f2abfd2269054a790f775ec61ffa4": "d437b77e41df8fcc0c0e99f143adc093",
".git/objects/57/cfc6238165c419070900b2560e544ae0b69f46": "5d78034e0d3fa5efc0fb8a1edbd345d2",
".git/objects/59/f23141126d353de190f4f43abdecae6b444c91": "9097ae3b5c7b2f6ed2449eec807789f2",
".git/objects/61/9e4afe3b3e1d9ecea7de73fd7024119e3c20ec": "530d778328e0894c2431ca080f2da25c",
".git/objects/68/43fddc6aef172d5576ecce56160b1c73bc0f85": "2a91c358adf65703ab820ee54e7aff37",
".git/objects/69/bb03d4c235481f485a40a667c815c3d9696c95": "7694a3b7be8b7b2afabafd6cb75a29ba",
".git/objects/6b/9862a1351012dc0f337c9ee5067ed3dbfbb439": "85896cd5fba127825eb58df13dfac82b",
".git/objects/6f/020f82331dd0cf4146083cc80df70face3c420": "fd5d53fc7bc64590ea0d5a48e397df7a",
".git/objects/6f/7661bc79baa113f478e9a717e0c4959a3f3d27": "985be3a6935e9d31febd5205a9e04c4e",
".git/objects/7c/15c59594860f1434bf15cb6c6d13f8af1189f2": "12fe25e6ddadde982837f37c32c614ae",
".git/objects/7c/3463b788d022128d17b29072564326f1fd8819": "37fee507a59e935fc85169a822943ba2",
".git/objects/83/122c3f40a523f3e70b731a920259db69fe6184": "a803a8e035fda400738b36b1559aa014",
".git/objects/85/63aed2175379d2e75ec05ec0373a302730b6ad": "997f96db42b2dde7c208b10d023a5a8e",
".git/objects/88/cfd48dff1169879ba46840804b412fe02fefd6": "e42aaae6a4cbfbc9f6326f1fa9e3380c",
".git/objects/8a/aa46ac1ae21512746f852a42ba87e4165dfdd1": "1d8820d345e38b30de033aa4b5a23e7b",
".git/objects/8e/21753cdb204192a414b235db41da6a8446c8b4": "1e467e19cabb5d3d38b8fe200c37479e",
".git/objects/93/b363f37b4951e6c5b9e1932ed169c9928b1e90": "c8d74fb3083c0dc39be8cff78a1d4dd5",
".git/objects/98/99f9fb47f51502d4cd331dfa50ed140a282dd5": "d429cac1f0fc089d019c20a8cdb5fbe9",
".git/objects/9a/614a722da05e5698569f68cb89ecbb5d744fac": "3eb7be3a52440837e7e9397e09a8c73d",
".git/objects/9e/043c70ffd318053e014ac446d9618820e50d2f": "098ea0f11c9716e0a66ccb1e369c204f",
".git/objects/a7/3f4b23dde68ce5a05ce4c658ccd690c7f707ec": "ee275830276a88bac752feff80ed6470",
".git/objects/aa/7fc79ddee6578b0fcab0bb1ab3d5cdaa65770a": "7e21d7bf14f19131187dc1e6fe403ba9",
".git/objects/ac/75306c4180b7580def2ecb228ae9b28377d307": "eb943978feabeadcb95d6642b3ceda39",
".git/objects/ad/ced61befd6b9d30829511317b07b72e66918a1": "37e7fcca73f0b6930673b256fac467ae",
".git/objects/b1/a3a5a3ce061aa188ee212dc368176d1a90d059": "51457c6484ef990fd41938e9ebf43c38",
".git/objects/b3/cccb568fd0894b22ee085dc51cbe07260d2b47": "214e0df7528ec07fdcc8644d1061a71c",
".git/objects/b7/49bfef07473333cf1dd31e9eed89862a5d52aa": "36b4020dca303986cad10924774fb5dc",
".git/objects/b9/2a0d854da9a8f73216c4a0ef07a0f0a44e4373": "f62d1eb7f51165e2a6d2ef1921f976f3",
".git/objects/b9/3e39bd49dfaf9e225bb598cd9644f833badd9a": "666b0d595ebbcc37f0c7b61220c18864",
".git/objects/bf/aa62be23c7fc18bbaaa1faab5a591719c3f91b": "d2b3f5e6be6eabaa4b6d5d8c8990ec09",
".git/objects/c6/d7f32890e869cad5cbdf8d6fda90dc90d7fa72": "f323d920a829808a2cc1181cece835ce",
".git/objects/c8/3af99da428c63c1f82efdcd11c8d5297bddb04": "144ef6d9a8ff9a753d6e3b9573d5242f",
".git/objects/d1/a74e2a18057f780fc537744e3284718736bc21": "88e93084ff1137cf699c4a8612e9dce1",
".git/objects/d4/3532a2348cc9c26053ddb5802f0e5d4b8abc05": "3dad9b209346b1723bb2cc68e7e42a44",
".git/objects/d6/9c56691fbdb0b7efa65097c7cc1edac12a6d3e": "868ce37a3a78b0606713733248a2f579",
".git/objects/d7/2dfd36574e755a1f46cb70c19162bc26c63b48": "4760128d7bd25f879b704690ccc5ab95",
".git/objects/d7/7cfefdbe249b8bf90ce8244ed8fc1732fe8f73": "9c0876641083076714600718b0dab097",
".git/objects/d9/5b1d3499b3b3d3989fa2a461151ba2abd92a07": "a072a09ac2efe43c8d49b7356317e52e",
".git/objects/e9/94225c71c957162e2dcc06abe8295e482f93a2": "2eed33506ed70a5848a0b06f5b754f2c",
".git/objects/eb/9b4d76e525556d5d89141648c724331630325d": "37c0954235cbe27c4d93e74fe9a578ef",
".git/objects/f1/596e8cd189623a4c9f058c330e1b054e1f9c18": "23f0630d9425b96efa3afbb67f65b592",
".git/objects/f3/3e0726c3581f96c51f862cf61120af36599a32": "afcaefd94c5f13d3da610e0defa27e50",
".git/objects/f3/54453001d72e9c2f6a5dbd435a3d911e66916b": "7e3a0c400fac252ecdec859c2527aeec",
".git/objects/f3/aec1913aa98cabf1a07dc91b97ec81e1358da5": "176d0dacad618e9486968850731755ee",
".git/objects/f5/72b90ef57ee79b82dd846c6871359a7cb10404": "e68f5265f0bb82d792ff536dcb99d803",
".git/objects/f6/af3a41ac98d04e41c6decc77dab3b890a98fe4": "17d231a1bd979639b1a6f2582ab39518",
".git/objects/f6/e6c75d6f1151eeb165a90f04b4d99effa41e83": "95ea83d65d44e4c524c6d51286406ac8",
".git/objects/f8/1a88aa52a8fbc6bc6efc15b08c03464d8fa75b": "26a0875143287c91369a8761bca4ce0b",
".git/objects/fb/b3821129a462ee7d1b5f23e379ffd42dc23950": "92fdba16f7cb33c93454306671a69698",
".git/objects/fd/05cfbc927a4fedcbe4d6d4b62e2c1ed8918f26": "5675c69555d005a1a244cc8ba90a402c",
".git/refs/heads/gh-pages": "3985651ae6fdb6a1846e79243aabb023",
".git/refs/remotes/origin/gh-pages": "3985651ae6fdb6a1846e79243aabb023",
"assets/AssetManifest.bin": "19b8072b40d6773bccc1e496922f1cd9",
"assets/AssetManifest.bin.json": "02aefd9fee4e2006fc32141e08fe9c87",
"assets/assets/data/screening_cards.json": "03bfe612018a10f1d1844b22ac5f8f2a",
"assets/assets/images/icon_adult.png": "34c33fb9b7b65253433287b939b23d0b",
"assets/assets/images/icon_ai_chat.png": "fbcb1b728b89533a62cdfa0be69e5f21",
"assets/assets/images/icon_child.png": "34c33fb9b7b65253433287b939b23d0b",
"assets/assets/images/icon_community.png": "518392213069e94c522acba78eff8b41",
"assets/assets/images/icon_glossary.png": "0f0570b5ceecae510e07d9df4a1d9dd3",
"assets/assets/images/icon_hospital.png": "5c237572e94b2c5d0a7ffe53035cc01e",
"assets/assets/images/icon_support.png": "93b93feff8adb5187d25a01fc65d987f",
"assets/assets/images/pro_rosette.png": "b7e5a829d7a5e787836907d17ae92347",
"assets/FontManifest.json": "0011eb1d50b43f6d8ed00597b7e4ecbc",
"assets/fonts/MaterialIcons-Regular.otf": "54e3cce8041a97c80f956e83d0aff5ed",
"assets/lib/assets/fonts/NotoSansJP-Bold.ttf": "485e5ded4ecbe334b90b239f662c968b",
"assets/lib/assets/fonts/NotoSansJP-Regular.ttf": "d7b3c0ac56050de4c152bd8394a16c9a",
"assets/NOTICES": "cfb9d4b6a715db264093fcadb22140b3",
"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "33b7d9392238c04c131b6ce224e13711",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"assets/shaders/stretch_effect.frag": "40d68efbbf360632f614c731219e95f0",
"canvaskit/canvaskit.js": "8331fe38e66b3a898c4f37648aaf7ee2",
"canvaskit/canvaskit.js.symbols": "a3c9f77715b642d0437d9c275caba91e",
"canvaskit/canvaskit.wasm": "9b6a7830bf26959b200594729d73538e",
"canvaskit/chromium/canvaskit.js": "a80c765aaa8af8645c9fb1aae53f9abf",
"canvaskit/chromium/canvaskit.js.symbols": "e2d09f0e434bc118bf67dae526737d07",
"canvaskit/chromium/canvaskit.wasm": "a726e3f75a84fcdf495a15817c63a35d",
"canvaskit/skwasm.js": "8060d46e9a4901ca9991edd3a26be4f0",
"canvaskit/skwasm.js.symbols": "3a4aadf4e8141f284bd524976b1d6bdc",
"canvaskit/skwasm.wasm": "7e5f3afdd3b0747a1fd4517cea239898",
"canvaskit/skwasm_heavy.js": "740d43a6b8240ef9e23eed8c48840da4",
"canvaskit/skwasm_heavy.js.symbols": "0755b4fb399918388d71b59ad390b055",
"canvaskit/skwasm_heavy.wasm": "b0be7910760d205ea4e011458df6ee01",
"favicon.png": "5dcef449791fa27946b3d35ad8803796",
"flutter.js": "24bc71911b75b5f8135c949e27a2984e",
"flutter_bootstrap.js": "63263bc6cfb9d2b09cfbc2322733b899",
"icons/Icon-192.png": "ac9a721a12bbc803b44f645561ecb1e1",
"icons/Icon-512.png": "96e752610906ba2a93c65f8abe1645f1",
"icons/Icon-maskable-192.png": "c457ef57daa1d16f64b27b786ec2ea3c",
"icons/Icon-maskable-512.png": "301a7604d45b3e739efc881eb04896ea",
"index.html": "9730bcfaae461cd23db01bc50b7ed7f3",
"/": "9730bcfaae461cd23db01bc50b7ed7f3",
"main.dart.js": "5b1b1c1e1300b076650ba22bff505626",
"manifest.json": "24f88d70f0cc25d671e08d3f874b7257",
"version.json": "6ca727dfcd1d17d7c95c262799c61904"};
// The application shell files that are downloaded before a service worker can
// start.
const CORE = ["main.dart.js",
"index.html",
"flutter_bootstrap.js",
"assets/AssetManifest.bin.json",
"assets/FontManifest.json"];

// During install, the TEMP cache is populated with the application shell files.
self.addEventListener("install", (event) => {
  self.skipWaiting();
  return event.waitUntil(
    caches.open(TEMP).then((cache) => {
      return cache.addAll(
        CORE.map((value) => new Request(value, {'cache': 'reload'})));
    })
  );
});
// During activate, the cache is populated with the temp files downloaded in
// install. If this service worker is upgrading from one with a saved
// MANIFEST, then use this to retain unchanged resource files.
self.addEventListener("activate", function(event) {
  return event.waitUntil(async function() {
    try {
      var contentCache = await caches.open(CACHE_NAME);
      var tempCache = await caches.open(TEMP);
      var manifestCache = await caches.open(MANIFEST);
      var manifest = await manifestCache.match('manifest');
      // When there is no prior manifest, clear the entire cache.
      if (!manifest) {
        await caches.delete(CACHE_NAME);
        contentCache = await caches.open(CACHE_NAME);
        for (var request of await tempCache.keys()) {
          var response = await tempCache.match(request);
          await contentCache.put(request, response);
        }
        await caches.delete(TEMP);
        // Save the manifest to make future upgrades efficient.
        await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
        // Claim client to enable caching on first launch
        self.clients.claim();
        return;
      }
      var oldManifest = await manifest.json();
      var origin = self.location.origin;
      for (var request of await contentCache.keys()) {
        var key = request.url.substring(origin.length + 1);
        if (key == "") {
          key = "/";
        }
        // If a resource from the old manifest is not in the new cache, or if
        // the MD5 sum has changed, delete it. Otherwise the resource is left
        // in the cache and can be reused by the new service worker.
        if (!RESOURCES[key] || RESOURCES[key] != oldManifest[key]) {
          await contentCache.delete(request);
        }
      }
      // Populate the cache with the app shell TEMP files, potentially overwriting
      // cache files preserved above.
      for (var request of await tempCache.keys()) {
        var response = await tempCache.match(request);
        await contentCache.put(request, response);
      }
      await caches.delete(TEMP);
      // Save the manifest to make future upgrades efficient.
      await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
      // Claim client to enable caching on first launch
      self.clients.claim();
      return;
    } catch (err) {
      // On an unhandled exception the state of the cache cannot be guaranteed.
      console.error('Failed to upgrade service worker: ' + err);
      await caches.delete(CACHE_NAME);
      await caches.delete(TEMP);
      await caches.delete(MANIFEST);
    }
  }());
});
// The fetch handler redirects requests for RESOURCE files to the service
// worker cache.
self.addEventListener("fetch", (event) => {
  if (event.request.method !== 'GET') {
    return;
  }
  var origin = self.location.origin;
  var key = event.request.url.substring(origin.length + 1);
  // Redirect URLs to the index.html
  if (key.indexOf('?v=') != -1) {
    key = key.split('?v=')[0];
  }
  if (event.request.url == origin || event.request.url.startsWith(origin + '/#') || key == '') {
    key = '/';
  }
  // If the URL is not the RESOURCE list then return to signal that the
  // browser should take over.
  if (!RESOURCES[key]) {
    return;
  }
  // If the URL is the index.html, perform an online-first request.
  if (key == '/') {
    return onlineFirst(event);
  }
  event.respondWith(caches.open(CACHE_NAME)
    .then((cache) =>  {
      return cache.match(event.request).then((response) => {
        // Either respond with the cached resource, or perform a fetch and
        // lazily populate the cache only if the resource was successfully fetched.
        return response || fetch(event.request).then((response) => {
          if (response && Boolean(response.ok)) {
            cache.put(event.request, response.clone());
          }
          return response;
        });
      })
    })
  );
});
self.addEventListener('message', (event) => {
  // SkipWaiting can be used to immediately activate a waiting service worker.
  // This will also require a page refresh triggered by the main worker.
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
    return;
  }
  if (event.data === 'downloadOffline') {
    downloadOffline();
    return;
  }
});
// Download offline will check the RESOURCES for all files not in the cache
// and populate them.
async function downloadOffline() {
  var resources = [];
  var contentCache = await caches.open(CACHE_NAME);
  var currentContent = {};
  for (var request of await contentCache.keys()) {
    var key = request.url.substring(origin.length + 1);
    if (key == "") {
      key = "/";
    }
    currentContent[key] = true;
  }
  for (var resourceKey of Object.keys(RESOURCES)) {
    if (!currentContent[resourceKey]) {
      resources.push(resourceKey);
    }
  }
  return contentCache.addAll(resources);
}
// Attempt to download the resource online before falling back to
// the offline cache.
function onlineFirst(event) {
  return event.respondWith(
    fetch(event.request).then((response) => {
      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });
    }).catch((error) => {
      return caches.open(CACHE_NAME).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response != null) {
            return response;
          }
          throw error;
        });
      });
    })
  );
}
