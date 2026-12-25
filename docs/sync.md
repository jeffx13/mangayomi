# Device sync

How Tabiyomi keeps devices in sync with each other: the pieces, the wire
protocol, the conflict rules and the security model. For running the sync
server, see [server/README.md](../server/README.md).

## The pieces

```
 device A ──┐                         ┌── a device that hosts (the app)
            │  mutual TLS, HTTP/1.1   │      lib/services/sync_host/
 device B ──┼────────────────────────►┤
            │  POST /pair             │── or the sync server
 device C ──┘  POST /api/sync/v1      └──    server/
```

| Part | Where | What it does |
| --- | --- | --- |
| `mangayomi_sync` | `packages/mangayomi_sync/` | Pure Dart, shared by the app and the server: `SyncEngine` (what a host does with a sync request), request validation, `PairingInvite`, `PairedDevice`, the `SyncStore` interface and an in-memory store for tests. |
| `mangayomi_sync_host` | `rust/sync_host/` | The transport, in Rust: identities (ECDSA P-256 self-signed certificates), the mutual-TLS server and client (rustls, TLS 1.3 only), the pairing window, connection limits. It decides who may send a request. What a request means is left to a handler on the Dart side. |
| The app as host | `lib/services/sync_host/` | `SyncHostService` runs the Rust host inside the app and answers requests with `SyncEngine` over an Isar store (`IsarSyncStore`, `HostRow`). `SyncSecrets` keeps the identity and pinned fingerprints in the OS secure storage. |
| The app as device | `lib/services/sync/`, `lib/services/sync_server.dart` | Collects local changes, sends them, applies the response. `SyncTransport` picks how the request travels: to another host or a sync server over mutual TLS (`PeerSyncTransport`), or to this device's own host directly. |
| The sync server | `server/` | A command-line program: the same Rust host (built from `server/native`, loaded through FFI) and the same `SyncEngine`, over SQLite. Adds the CLI, the admin API and page on 127.0.0.1, and service files. |

Because the host and the server run the same engine behind the same
transport, a device does not know or care which one it syncs with.

## Pairing

1. The host opens a pairing window and shows a `PairingInvite`, as a QR code
   or a link:

   ```
   mangayomi-sync://pair?u=https://192.168.1.20:53319&u=https://100.64.1.2:53319&f=<fingerprint>&c=K7Q2-M9XD-4TPA
   ```

   - `u`: the addresses to reach the host at, best first. `--advertise`
     addresses come first, then private networks, then Tailscale's.
     Each is `https://host:port` with no path, query or user info.
   - `f`: the SHA-256 of the host's certificate (DER), 64 uppercase hex
     digits.
   - `c`: a one-time code, `XXXX-XXXX-XXXX`, from an alphabet without
     look-alikes (no 0/O, 1/I/L): about 59 bits.

2. The device connects to the first address that answers, with its own
   certificate, and checks that the host's certificate has fingerprint `f`.
   It trusts that host and no other, whatever answers at that address.
3. It sends `POST /pair` with the code in the `x-pairing-code` header and its
   name (at most 200 bytes) as body.
4. A right code closes the window: a code works once. The host asks its user
   to allow the device, showing its name, address and fingerprint. The
   request waits up to two minutes for the answer.
5. Allowed, the host pins the device's fingerprint, answers 200, and the
   device stores the host's fingerprint and every address from the invite.

The window lasts 5 minutes by default (1 to 30 on the server). Five wrong
codes close it, whoever sent them, so guessing gets nowhere even from many
addresses. Opening a new window replaces the previous one.

The host's own handler hears that the codes closed the window as a `Pair`
request with an empty name, which no device can send, so the app and the server
can say so. Its answer reaches nobody.

| `/pair` answer | Meaning | What the app shows |
| --- | --- | --- |
| 200 | Allowed | Paired with the host |
| 401 | Wrong code | Wrong code, show a new QR code |
| 403 | No window open, or it closed | Turned down, or the code expired |
| 403 after the wait | The user refused | Turned down |
| `access_denied` alert | No window open, and the device is not paired | Not taking new devices, show a new QR code |
| no connection | | Couldn't reach the host |

## Security model

- **No accounts, no passwords, no certificate authority.** A device is known
  by the fingerprint of its certificate. Each side learns the other's at
  pairing and checks it on every connection.
- **Mutual TLS on every connection**, TLS 1.3 only. The handshake already
  turns away a device that is neither paired nor allowed to pair at that
  moment. Each request checks again, so a device removed while connected is
  cut off at its next request.
- **Only `POST`**, and a request with an `Origin` header gets 403: nothing on
  the host is meant for a browser.
- **Local networks only by default:** private and link-local ranges,
  loopback, unique-local IPv6 and 100.64.0.0/10 (Tailscale). Public
  addresses are turned away unless the server runs with `--allow-public`.
- **Resource limits:** 32 connections at once, 4 per address (loopback only
  counts towards the total), 10 s for the TLS handshake and for the headers,
  25 MiB per sync request on the server.
- **Secrets:** the app keeps its identity and the pinned fingerprints in the
  OS secure storage (the login keychain on macOS). The server keeps
  `identity.json` and `admin.json` readable by its user alone.
- **The admin API** listens on 127.0.0.1 only. It answers only a `Host` of
  `127.0.0.1` or `localhost` on its own port, so a web page cannot reach it
  through a DNS name pointed at 127.0.0.1. It takes a bearer token compared
  in constant time, and sends `no-store`, `nosniff`, `no-referrer` and, for
  the page, a strict CSP and `frame-ancestors 'none'`. The page gets the
  token from the URL fragment, which a browser never sends, and keeps it in
  `sessionStorage`.

## The sync protocol

A device sends one request to `POST /api/sync/v1`: what it changed since its
last sync, plus where it is in reading what others changed. The answer
carries the changes it has not seen. The device repeats until `hasMore` is
false.

### Entities

In the order they depend on each other:

| Entity | Belongs to | Natural key |
| --- | --- | --- |
| `categories` | | `forItemType`, `name` |
| `manga` (titles of every kind) | | `itemType`, `source`, `link`, `lang`; a local title's `localKey` for its link |
| `chapters` | a manga | the manga, `url`, a local book's file |
| `tracks` | a manga | the manga, the tracker (`syncId`), the `season` |
| `histories` | a manga and a chapter | |
| `updates` | a manga | |
| `words` (the book reader's saved words) | | `word`, `sentence` |

A source of several languages gives each of them the same link, so `lang`
tells the titles apart. A row that says none matches any. A device never
takes an id that another of its own titles has, which also keeps the two
apart when a host that did not look at `lang` merged them. A title restored
from another app's backup without its extension may say `en` for want of a
known language: if its source is of another one, it stays apart from the
title added from that extension until a merge of the backup sets it right.

Each device names its local folders itself, so a local title's `localKey` is
its path inside the folder, and empty when the device has two titles at that
path: nothing then tells which of them another device's is. The file of a
local book's chapter counts by its path inside the folder too, since the
volumes of one title repeat their section ids.

A saved word keeps its book by value (title, source, link, chapter url and
place), so it outlives the book. It also carries its review schedule (`due`,
`stability`, `difficulty`, `reviewedAt`, `firstReviewedAt`, `reviews`,
`lapses`) and the card Anki last got (`ankiSent`, `ankiNote`). The schedule
goes by its own time, `scheduledAt`, so the later review stays beside a newer
edit of the word, and an app or host that knows none of these fields leaves a
device's own as they are. A host or server from before `words`
leaves the key out of its answer; a device then keeps its own marker for
words and sends them again until a host answers with them.

Plus one `settings` object. Every row has a `clientId` (an integer the device
gave it, the same on every device once synced) and an `updatedAt` in
milliseconds. Validation keeps only the fields it knows for each entity, so
a device cannot store anything else, and refuses a request with more than
5000 rows of one entity.

### Request

```json
{
  "since": 1731571200000,
  "cursors": { "manga": "1731571300000", "tombstones": null },
  "categories": [], "manga": [{ "clientId": 12, "updatedAt": 1731571250000, "...": "..." }],
  "chapters": [], "tracks": [], "histories": [], "updates": [], "words": [],
  "deleted": { "chapters": [40, 41] },
  "settings": { "data": { "...": "..." }, "updatedAt": 1731571250000 }
}
```

- `since`: the `syncedAt` of the device's last complete sync, 0 the first
  time.
- `cursors`: per entity, and for `tombstones`, where the previous page of
  this same sync stopped.
- `deleted`: the `clientId`s the device deleted, per entity.
- `settings`: only when they changed, and once the library holds something:
  a fresh install's defaults are newer than everyone's choices. The device
  strips its device-local keys before sending, and keeps its own when
  applying; changing one of those alone is no change. They are folders and
  paths, decoder, hardware, screen and orientation, app lock and notification
  privacy, backup setup, engines, the browser identity, device state such as
  the paused download queue and the skipped update, the connection and what
  is loaded over it (Wi-Fi only, download limits, "Downloaded only", proxy,
  DNS, torrent port, how often the library updates itself), and every list
  keyed by its own title, chapter or category ids (chapter filters and sorts,
  page positions, reader modes, the download queue). The list is
  `syncLocalSettingsKeys` in `lib/models/device_local_settings.dart`.
  Of the book reader's options the page's look stays on the device, and what
  was set up (dictionaries, translator, AI, voices, pronunciation rules,
  Anki) goes as `lookupOptions`, never with a key. A device that set nothing
  up sends none, and a host that holds one keeps it when a device sends none.
  A setting missing from `data` keeps the device's value. Older apps reset it
  to its default instead, so the keys that became device-local after them are
  still sent (`settingsToSend`), and ignored by every app that knows better.

### Response

```json
{
  "categories": [], "manga": [], "chapters": [], "tracks": [], "histories": [], "updates": [], "words": [],
  "tombstones": { "categories": [], "manga": [3], "chapters": [], "tracks": [], "histories": [], "updates": [], "words": [] },
  "settings": null,
  "hasMore": false,
  "syncedAt": 1731571400000,
  "cursors": { "manga": "1731571399000", "tombstones": "1731571399001" },
  "totalCounts": { "manga": 1, "tombstones": 1 },
  "mangaClientIdRemap": { "12": 7 }
}
```

- Up to 2000 rows per entity per page, and 2000 tombstones. A row this same
  request stored is not sent back.
- `hasMore`: send again with the returned `cursors` and the same `since`.
  An entity with nothing more to send gets a cursor at the time it finished,
  so the next page sends only what arrived since.
- `syncedAt`: set once nothing is left. It becomes the device's next
  `since`.
- `totalCounts`: on the first page, how many changes there are in all, for
  the progress shown.
- `categoryClientIdRemap`, `mangaClientIdRemap`, `chapterClientIdRemap`,
  `trackClientIdRemap` and `wordClientIdRemap`, when there are any: the
  device's `clientId` → the one to adopt instead (see duplicates below).

| Status | Meaning |
| --- | --- |
| 200 | Applied |
| 400 | Refused by validation; nothing was stored. The body says where: `{"error": "manga[39].link"}` |
| 403 | Not paired, or removed. Over mutual TLS the handshake ends first, with an `access_denied` alert |
| 413 | Body over the limit |
| 503 | The handler did not answer in time |

Every field has a length limit, in `packages/mangayomi_sync/lib/src/validation.dart`.
One value over its limit refuses the whole request, so the app fits each row
first with `fitSyncRow`:

- Text that is only shown (names, descriptions, genres) is shortened.
- An optional address (cover, thumbnail, tracking link) is left out.
- A value that identifies something (a manga's `link`, a chapter's `url`, its
  `source`) cannot be shortened without breaking it. Those limits are high
  (65536 characters), since sources put their own data in links. A row still
  over one is not sent, and the app names it to the user.

### Rules

- **Newest edit wins, per row**, by `updatedAt` on the uploading device's
  clock. A row is stored only when newer than the stored one, so sending a
  request twice is harmless. An `updatedAt` more than a day ahead of the
  host's clock is taken as now, or a device with a wrong clock would win
  against every later edit, for good.
- **Knowing no better is no edit.** Two newer rows give way, on the host and
  on a device alike. A chapter nothing was done with, as a list refresh
  stores it, takes the older row's marks: `isRead`, `isBookmarked`,
  `lastPageRead`, `position` and `annotations`. Marking a chapter unread or
  taking its bookmark away leaves "1" in `lastPageRead`, which tells the two
  apart. And when a title two devices added apart first meets, the one in a
  library wins over the one that was only opened, in the categories of both.
  What comes out is dated after both, so every device takes it.
- **What an app lacks is not taken away.** A title without `releasePlan`, or a
  link without `season` and `unlisted`, as an older app sends them, leaves the
  stored ones. So does a title without `seasons`, or with none (the entries a
  tracker lists its show as, at most 8,000 characters): they are never cleared. What two versions of a title know of its trackers
  (`trackerIds`) is joined, whichever is newer: the ids, the seasons asked
  about, and of a tracker taken off or linked again the later word. Of a link
  two devices made apart, one on the tracker's list wins over one that is not
  (`unlisted`).
- **A title's row is dated by edits.** Reading it, or a refresh that finds
  nothing new, leaves its `updatedAt` as it is, or the row would carry this
  device's categories over newer ones. When it was read last (`lastRead`)
  comes with its history, and the later one counts.
- **Paging goes by the host's clock, never the device's.** Each stored change
  gets a `receivedAt` stamp, strictly increasing even when the clock goes
  back, and devices page by it. An edit made offline and uploaded later
  carries an old `updatedAt`, earlier than the other devices' last sync. Paged
  by that, they would never see it.
- **Duplicates merge.** A title added on two devices before either synced has
  two `clientId`s. When a new manga matches a stored one by natural key, the
  host keeps the stored one, remembers the new id as an alias, and answers
  with the remap for the device to adopt. Chapters merge the same way within
  their manga, a title's link with a tracker too, and categories and words
  among themselves. Rows that point to
  an alias are rewritten to the canonical id. Rows whose id the host knows
  are stored before new ones, since a rename or a migration may just have
  freed the name or link that a new one has. The same holds for a row that was
  deleted and made anew: the new one takes the old one's id, and an edit of
  the deleted one, sent late, goes to the one made since.
- **What a host holds twice stays.** Hosts of older versions merged neither
  categories, words nor local titles between folder names, and a client may
  go by the ids it got. Devices settle on one of the two themselves: the
  lower id of a category or word, the id of the newer version of a title or
  chapter.
- **Children need a live parent.** A chapter, track, history or update whose
  manga is unknown or deleted is dropped, and a history needs its chapter.
  So a device sends a title, changed or not, with whatever changed of its
  rows, in the same request or an earlier one, and holds a pulled child whose
  parent is still on a later page of the same sync until that page comes.
- **Deletions are tombstones.** A deleted row stays as a tombstone, so devices
  that still have it learn of it. Deleting a manga deletes its chapters,
  tracks, histories and updates. A newer edit of a deleted row brings it
  back, except a manga: what was deleted with it could not come along. A
  device that knew of the deletion, by its `since`, and sends the row again
  has it back, from a backup for one, and then so has everyone, whatever the
  row's date. A row missing from a response never means it was deleted: only
  `tombstones` does. Tombstones are kept for good. A device applies none in
  its first sync with a host, which would tell it of every deletion there
  ever was, nor in "Upload only" and "Download only", which promise to
  delete nothing.
- **Deletions are told last.** The app sends its rows, takes the host's, and
  only then tells what was deleted, in requests of their own, without what is
  there again under its id. A request that deletes and brings anew in one, as
  older apps send, keeps what it brings. "Clean database" is one device's own
  business and tells nobody.
- **Settings** are one row, under the same newest-wins rule, except that a
  device with an empty library takes the host's whatever their age.

### Reaching the host

A device keeps every address from its invite. Each request starts with the
address that answered last and tries the others in turn, with a 5-second
connect timeout each. Sending again elsewhere is safe for the reason above.
A device can pair at home on a private address and sync from outside through
an advertised one.

## Backup copies

A device paired with a host copies its newest automatic backup there, and any
paired device can fetch one back and restore it. The copies are whole backup
files, kept beside the synced library and never merged into it.

- **When:** after a sync with the host went through, if the newest automatic
  backup is not the one the device offered last. Backups made by hand stay
  where they are. "Copy automatic backups to the sync computer", under Backup
  and sync, turns it off, and with downloads set to Wi-Fi only it waits for a
  connection that is not metered. Automatic backups never hold the app's keys
  or sign-ins, and accounts typed into a source's settings only when they are
  locked with a password, so no host can read any.
- **What a host keeps:** the newest five of each device, by the time they were
  made, and none over 256 MiB. Each is `<fingerprint>/<name>` with its
  `<name>.json` (device name, size, hash, time), in `sync_backups` in the
  app's database folder or `backups` in the server's data directory. They stay
  until newer ones replace them or someone deletes them on the host: under
  "Sync between your devices" in the app, or on the server's admin page.

### Requests

They go to `POST /api/sync/v1` like any sync, over the same connection:

```json
{ "since": 9007199254740991, "probe": true, "backup": { "op": "list" } }
```

`probe`, and a `since` past every change, make it a request that a host from
before backups answers without storing or sending anything. Its answer has no
`backup` key, which is how a device knows: it says that the host needs an
update, and offers the next backup again. A client that never sends `backup`
sees no difference.

| `op` | Fields | Answer, under `backup` |
| --- | --- | --- |
| `list` | | `files`: every copy, the newest first, each with `device`, `deviceName`, `name`, `size`, `sha256`, `madeAt` and `yours` |
| `put` | `name`, `size`, `sha256`, `madeAt`; with a part also `offset` and `data` | `have`: the bytes it holds; `done`; `damaged` with `have` 0; or `tooLarge` with the limit |
| `get` | `device`, `name`, `offset` | `size` and `data`, up to 1 MiB from `offset`; or `missing` |

- **Upload:** the device sends `put` without `data`, learns `have`, and sends
  1 MiB from there, until the host answers `done`. The host appends only a
  part that starts where it has got, to `<sha256>.part`, so a part sent twice
  is taken once, and an upload that broke off goes on at the next sync, also
  after either end restarted. A newer backup replaces a half-sent one. A file
  counts, and is listed, only once its hash is right.
- **Download:** the device writes the parts into a file named by the hash,
  goes on from its length after a break, and restores it only once the hash is
  right.
- `data` is base64. A `name` is a plain file name ending in `.backup` and a
  `device` a fingerprint; anything else gets 400. A `madeAt` more than a day
  ahead of the host's clock is taken as a day ahead.

## The server's storage

SQLite in WAL mode (`sync.db`), with a 5-second busy timeout:

- `sync_rows (entity, client_id, received_at, updated_at, deleted,
  natural_key, parent_client_id, data)`: every row and tombstone, the JSON in
  `data`. Indexed for paging by `received_at`, for natural keys and for
  children by parent. The `meta` row holds the last stamp given out, and
  `alias:<entity>` rows hold the merged ids.
- `devices (fingerprint, name, paired_at, last_sync_at)`.

`backup` runs `VACUUM INTO`, which is safe while the server writes. It copies
the database alone: the devices' backup copies are the files in `backups`.

## Admin API

On `http://127.0.0.1:53320` (`--admin-port`), every route under `/api/` with
`Authorization: Bearer <token>`. The token is in `admin.json` in the data
directory, written at each start. Answers are JSON. Errors are
`{"error": "…"}` with 401 (no or wrong token), 404, 421 (unexpected `Host`)
or 500.

| Route | Answer |
| --- | --- |
| `GET /` | The admin page (no token needed: it reads it from the fragment). |
| `GET /api/status` | `version`, `fingerprint`, `port`, `rows`, `tombstones`, `devices`, `backups`, `pairing`, `pending` |
| `POST /api/pairing?minutes=5` | Opens a pairing window (1 to 30 minutes) and returns `pairing`. |
| `DELETE /api/pairing` | Closes it and refuses every pending request: `{"closed": true}` |
| `GET /api/pairing/qr.svg` | The invite as an SVG QR code, or 404 when closed. |
| `POST /api/pairing/<id>/accept` | Allows a pending device: `{"answered": true}`, or 404. |
| `POST /api/pairing/<id>/refuse` | Refuses it, the same way. |
| `GET /api/devices` | The paired devices. |
| `DELETE /api/devices/<fingerprint>` | Removes one at once: `{"forgotten": true}`, or 404. |
| `DELETE /api/backups/<fingerprint>/<name>` | Deletes a backup copy: `{"deleted": true}`, or 404. |

The objects:

```json
{
  "pairing": { "link": "mangayomi-sync://pair?…", "code": "K7Q2-M9XD-4TPA",
               "addresses": ["https://192.168.1.20:53319"], "expiresAt": 1731571700000 },
  "pending": [{ "id": "…", "deviceName": "Pixel 9", "fingerprint": "…", "address": "192.168.1.30" }],
  "devices": [{ "fingerprint": "…", "name": "Pixel 9", "pairedAt": 1731571400000, "lastSyncAt": 1731571500000 }],
  "backups": [{ "device": "…", "deviceName": "Pixel 9", "name": "….backup", "size": 3145728, "sha256": "…", "madeAt": 1731571200000 }]
}
```

`pairing` is null when no window is open. `lastSyncAt` is absent for a
device that has not synced yet. The CLI's `pair`, `admin` and `status` ask the
running server through this API. `forget` uses it when a server runs, and the
database otherwise. `devices` reads the database.

## Working on it

```sh
# The shared package
cd packages/mangayomi_sync && dart test

# The Rust host
cd rust && cargo test -p mangayomi_sync_host

# The server (build its native library first)
cd server/native && cargo build
cd server && dart test
```

The `Sync server` workflow (`.github/workflows/sync_server.yml`) runs these
on every change to `server/`, `packages/mangayomi_sync/` or
`rust/sync_host/`, and packs the server for Linux x64 and arm64, macOS arm64
and Windows x64. A `sync-server-v*` tag publishes the archives as a release.

A change to the protocol has to land in `mangayomi_sync`, where both the app
and the server pick it up. Devices and hosts on different versions stay
compatible only as long as validation accepts what the other sends.
