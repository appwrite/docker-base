# CHANGELOG

## Version 2.7.4

### Fix

* Require busybox 1.37.0-r35, which fixes CVE-2026-124747 (high), CVE-2026-38755 and CVE-2025-60876. The arm64 image of 2.7.3 shipped 1.37.0-r32; its amd64 image already had r35.

## Version 2.7.2

### Fix

* Build on PHP 8.5.14, the 2026-12-17 security release (15 advisories, including CVE-2026-150691 in the OPcache JIT and CVE-2026-150690 in the shared OPcache). The pin stays on Alpine 3.24, so PHP is the only change.

## Version 2.7.0

### Add

* The `msgpack` extension (PECL msgpack 3.0.1, pinned by commit and tracked by the weekly updater), for the MessagePack cache codec in `utopia-php/cache` that Appwrite's PHP and Rust services will share in place of igbinary (appwrite/appwrite#17059). Nothing selects it yet. Its ini defaults are kept: `msgpack.php_only=1`, which that codec requires so `stdClass` survives a round trip. Every other ini value is unchanged, `session.serialize_handler` included (`php`), and `igbinary` stays installed.

## Version 2.6.5

### Fix

* Require python3 3.14.11-r0 (pulled in by certbot), which fixes CVE-2026-115791 (high). 2.6.4 shipped 3.14.10-r2.

## Version 2.6.4

### Fix

* Require sqlite-libs 3.54.1-r0, which fixes ten SQLite CVEs: CVE-2026-119373, CVE-2026-119374 and CVE-2026-119379 (high: heap overflow and code execution through FTS5 and session changesets), CVE-2026-119371, CVE-2026-119372, CVE-2026-119375, CVE-2026-119376, CVE-2026-119378 and CVE-2026-119591 (medium: denial of service and WAL information disclosure), and CVE-2026-119377 (low: authorization bypass through `USING` in joins). 2.6.3 shipped 3.53.4-r0.
* Build `git-remote-entire` with Go 1.27.5 and golang.org/x/net v0.64.0, which fix CVE-2026-97044, CVE-2026-97047, CVE-2026-97048, CVE-2026-97049, CVE-2026-97050 and CVE-2026-97053 in the Go standard library and x/net.

## Version 2.6.2

### Change

* Update swoole-rs to v0.2.0, targeting Swoole v6.3.0 compatibility (up from v6.2.6). Adds bounded protocol and decompression allocations (HTTP/1, HTTP/2, WebSocket, multipart, Brotli, zstd, Redis, c-ares), security fixes for HTTP/2 static GET allocation, duplicate `Content-Length` smuggling and shared Table locking, deadline-based coroutine waits, and moves the remaining PDO SQLite/Firebird and `proc_open` code into Rust and native hooks.

## Version 2.6.0

### Remove

* The `zstd`, `lz4` and `snappy` PHP extensions (PECL). Appwrite's `Utopia\Compression` classes come from the `utopia` extension it builds itself (appwrite/appwrite#16127), which links the codecs on its own, and nothing else in Appwrite or Cloud calls `zstd_*()`, `lz4_*()` or `snappy_*()`. An image that still runs the PHP `Utopia\Compression` classes (Appwrite 1.9.x) must stay on 2.5.x. Appwrite's compression parity corpus (`crates/extension/tests/compression.php`) still writes streams with these extensions to check the classes read them, so it needs them stored as fixtures before Appwrite moves to 2.6.

### Keep

* The `brotli` PHP extension: Appwrite's HTTP `Response` streams with `brotli_compress_init()`.
* `zstd-libs` and `lz4-libs`: Swoole is built with zstd, and the `utopia` extension loads the system `libzstd.so.1`.

## Version 2.5.3

### Fix

* Require libexpat 2.11.0-r0, which fixes CVE-2026-124317 (out-of-bounds read), CVE-2026-128241 (`xmlwf` follows symlinks) and CVE-2026-134703 (improper Unicode handling). The final stage's `apk upgrade` reused a cached layer that still held 2.10.0.

## Version 2.5.1

### Change

* Update swoole-rs to v0.1.7. `proc_open`, `proc_close`, `proc_terminate` and `proc_get_status` under the coroutine hook now run in Rust, along with the rest of the cURL hook's `curl_exec` path. A thread's empty event table gives its storage back.

## Version 2.4.2

### Fix

* Build on PHP 8.5.13. PHP 8.5.12's OPcache could corrupt `DateTime`'s cached class entry in a forked Swoole worker (php-src GH-24577), after which every `DateTime` type check in that worker failed with `must be of type DateTime, DateTime given` until the worker exited.

## Version 2.4.1

### Change

* Update swoole-rs to v0.1.5. libcurl's callbacks, `curl_exec`, `curl_setopt`, `curl_getinfo` and the multi API of the coroutine cURL hook now run in Rust, and so do more of the PDO PostgreSQL and plain-file stream code.

## Version 2.4.0

### Change

* Build Swoole from [appwrite-labs/swoole-rs](https://github.com/appwrite-labs/swoole-rs) v0.1.3, Swoole v6.2.6's PHP extension rewritten in Rust, in place of `swoole/swoole-src`. It reports itself as Swoole 6.2.6 and keeps the same switches: c-ares, mysqlnd, sockets, Brotli, zstd, OpenSSL, the curl hook and the coroutine pgsql driver. swoole-rs is experimental; its README covers what is and isn't proven.
* `PHP_SWOOLE_VERSION` is now a swoole-rs release, and the weekly updater follows swoole-rs's tags. The v6.2.4 exclusion goes with swoole-src. `tests-swoole.php` still guards the `Swoole-Upload-File` behaviour (swoole/swoole-src#6309).

## Version 2.3.0

### Remove

* ImageMagick (`imagemagick`, `imagemagick-heic`), the `imagick` PHP extension and the hardened `policy.xml`. Appwrite processes images with the `utopia` extension it builds itself (appwrite/appwrite#15541), which bounds an image's width, height and decoded size on its own, so nothing in the image reads the policy. An image that still needs Imagick must stay on 2.2.x.
* `libjxl`, which only ImageMagick used.

### Keep

* `libheif` with its codec plugins, `libavif`, `libwebp`, `libjpeg-turbo`, `libpng` and `freetype`: the `utopia` extension links `libheif`, and GD keeps AVIF, WebP, JPEG, PNG and FreeType support.

## Version 2.2.11

### Security

* Require `git` 2.54.1-r0 (CVE-2026-105437, CVE-2026-111760, CVE-2026-114466).
* Build `git-remote-entire` with Go 1.27.4 (CVE-2026-97054).

## Version 2.2.10

### Security

* Update Swoole to v6.2.5, which ignores a client-supplied `Swoole-Upload-File` multipart part header (swoole/swoole-src#6309). The path it names is no longer reported as an upload or unlinked, with or without the application clearing `$request->tmpfiles`. `tests-swoole.php` passes against it. The updater still excludes v6.2.4.

## Version 2.2.9

### Security

* Hold Swoole at v6.2.3. The weekly update moved 2.2.8 to v6.2.4, which unlinks the path named by a client-supplied `Swoole-Upload-File` multipart part header when the request is freed, even after the application clears `$request->tmpfiles` (swoole/swoole-src#6309). The fix is on Swoole's `6.2` branch but not in a tagged release yet.
* Keep the 2.2.8 package updates (`curl`/`libcurl` 8.23.0, `docker-cli` 29.9.2, `docker-cli-compose` 5.6.1) and pick up `libexpat` 2.10.0 (CVE-2026-117610, CVE-2026-118370) through the existing `apk upgrade`.

### Add

* `tests-swoole.php`, run by `structure-test.yml` against the built image, starts a Swoole server, posts a multipart part with a `Swoole-Upload-File` header naming an existing file, and fails if the file is gone afterwards. Any future Swoole bump that deletes it fails CI, so the dependency automation cannot merge it.
* The dependency updater can exclude specific releases per dependency. Swoole excludes v6.2.4, so the weekly run keeps shipping other updates instead of opening a pull request that cannot pass; later Swoole releases are still selected and must pass the new test.

## Version 2.1.0

### Security

* Refresh the PHP 8.5 Alpine base image to PHP 8.5.10, pulling patched `libexpat` 2.8.4-r0 and `rsync` 3.5.0-r0 packages. The resulting production and XDebug images have no vulnerabilities reported by Trivy.
* Make the Trivy workflow fail on fixable medium, high, or critical vulnerabilities while continuing to upload its SARIF report.

### Add

* The `igbinary` extension, so Appwrite can store cache entries as binary payloads through the `Igbinary` codec in `utopia-php/cache` instead of JSON.
* Weekly dependency automation (`.github/workflows/dependencies.yml`). A scheduled job resolves the newest upstream release for every pinned Dockerfile source, rewrites the pins, opens a pull request, waits for the exact CI runs for that head, approves and merges it, then tags, builds, and publishes the release. A `recover` step resumes a run that died between merge and publish, so a half-finished release is completed rather than duplicated.
* PHP automation domain under `.github/scripts` — `Dependency` (catalog, resolvers, Dockerfile pin rewriting, reporting), `Automation` (release orchestration, version selection, merge and target validation, recovery), `Command`, and `Parity`. Entry points are `bin/dependencies.php`, `bin/orchestrator.php`, and `bin/parity.php`.
* Composer tooling for the automation: `lint` (Pint), `check` (PHPStan), `test` (PHPUnit), `parity` (asserts every source class has covering tests), and `verify` to run all four. CI runs `composer verify` before touching any dependency.
* `verify.yml` runs `composer validate --strict`, `composer check-platform-reqs`, and `composer verify` on every push, so the automation is gated at pull-request time rather than only on the Monday run that uses it.
* Dependabot now tracks the `composer` ecosystem. The automation is only as trustworthy as the Pint, PHPStan, and PHPUnit versions gating it.

### Fix

* The updater rewrote `PHP_*_VERSION` and left `PHP_*_COMMIT` / `PHP_*_CHECKSUM` at the superseded release. Protobuf failed loudly on the checksum, but the git-sourced extensions did not: the build fetched the old commit and shipped, say, brotli 0.20.0 in an image labelled 0.21.0. `Dockerfile::pins()` only ever located the version variable, so no companion reference was ever a candidate for replacement. Every dependency now carries its reference variable through the catalog, resolver, selector, and rewriter, and both move together or neither does.
* `git ls-remote --tags --refs` returns the *annotated tag object*, not the commit it points at — `refs/tags/6.3.0` on phpredis is `aa4302d`, while the commit is `df4fab2`. Resolving references from that output would have replaced correct commit pins with tag-object SHAs. The resolver now reads the peeled `^{}` entry when a tag is annotated and falls back to the object for lightweight tags.
* The release step could never succeed. `createDraft` asks GitHub for `generate_release_notes=true`, so the returned body is the automation's body *plus* the generated changelog — and both `assertDraft` and `validateDraft` then required the body to equal what was sent. Every run died at `Draft release <id> is unsafe` after tagging and drafting. Both checks now require the body to *open with* the automation markers, which is what the safety property actually depends on; `RecoverySelector::matches` already worked this way.
* `Draft release <id> is unsafe` named none of the six fields it compared, so diagnosing it needed the API and the source side by side. It now says which ones mismatched.
* Recovery treated *any* automation merge without a tag as an unfinished release, and `mergedPullRequests()` paginates the entire closed-PR history — so an abandoned release stayed recoverable forever. A merge whose release was deliberately dropped would be re-tagged and published on the next run, from a commit main had already moved past. An untagged automation merge is now recoverable only while it is still the tip of `main`; once main has moved on, the release was abandoned, not interrupted. The head lookup is lazy, so recovering an already-tagged release never depends on it.

* A reference that has drifted from its version is now corrected on the next run even when the version itself is unchanged, so a hand-edited or stale pin self-heals instead of persisting. Every reference is resolved from upstream unconditionally — the peeled commit for git, a fresh hash of the selected tarball for PECL — rather than carrying forward whatever the file already held. A pinned tag that upstream no longer publishes now fails the run instead of passing silently.

* Duplicate release builds — `build-and-push.yml` no longer triggers on `release: published`. Tag pushes already trigger it, so publishing a release rebuilt and repushed the same image a second time.
* The XDebug `container-structure-test` step ran `plexsystems/container-structure-test-action@v0.1.0` — a mutable tag two minor versions behind the production step directly above it, and the only action reference in the repo not pinned to a commit SHA. Both steps now pin the same `v0.3.0` commit.

## Version 1.4.5

### Fix

* Publish the production image instead of the XDebug variant. Every workflow built with `docker image build ... .` and no `--target`, and Docker defaults to the *last* stage — which is `xdebug`. So `appwrite/base` has shipped XDebug in the production image since the variant was introduced in 1.2.0, and Trivy and dive were measuring the wrong image too. All four build workflows now pass an explicit `--target`. The stage order cannot be fixed instead: `xdebug` is `FROM final`, so it must be declared after `final`, which necessarily makes it last — `--target` is the only reliable control.

### Add

* Publish the XDebug variant under `-xdebug` tags (`<sha>-xdebug`, `<tag>-xdebug`, per-arch and manifest). It was documented as a build target since 1.2.0 but never published, so consumers that want XDebug — such as Appwrite's `development` image, which supplies an ini expecting `xdebug.so` to already exist — now have a real image to pin.
* Wire `tests-xdebug.yaml` into the structure-test workflow. It had existed since 1.2.0 with no workflow consuming it.
* `tests.yaml` assertion that XDebug is absent. `tests.yaml` only ever asserted module *presence*, so the XDebug image satisfied it and CI stayed green while shipping the wrong image.

## Version 1.3.2

### Security

* Ship a hardened ImageMagick `policy.xml` in the final image to mitigate image-decompression-bomb DoS via the Appwrite storage/avatars preview pipeline. A crafted image (small on disk, huge dimensions) previously decoded unbounded, spilling ImageMagick's pixel cache to disk and filling the volume — killing MongoDB or the container. The policy caps `disk` (4GiB spill limit — the primary control; sized for a 150MP Q16-HDRI photo) plus generous `width`/`height` backstops (50KP, well above any real camera so legitimate high-res photos are never rejected), sets `memory`/`map`/`area`/`thread` limits, and disables coders/modules never used for previews (PS/EPS/PDF/XPS/MSL/MVG/HTTP/etc., plus SVG/SVGZ/MSVG via a `module` deny that also closes the SVG SSRF/XXE delegate route). Installed into ImageMagick's configure dir (discovered at build time); the build fails if the policy does not load. Added a `tests.yaml` assertion verifying the policy is active.

## Version 1.3.1

### Fix

* Run `apk upgrade` in the final image to pull patched `musl` and `xz-libs` — resolves CVE-2025-26519 (musl `qsort` stack corruption), the musl `iconv` GB18030 DoS, and the `xz` index-decoding buffer overflow (CVE-2026-34743, fixed in `xz-libs` 5.8.3-r0). The compile stage already ran `apk upgrade`, but the runtime stage didn't, so the published image was shipping unpatched libs from the base.

## Version 1.3.0

### Change

* Pin Swoole base image to `phpswoole/swoole:6.2.0-php8.5-alpine` (released 6.2.0, was previously tracking nightly `php8.5-alpine`) for reproducible builds
* `tests.yaml` PHP assertion bumped to 8.5.4 and Swoole assertion pinned to 6.2.0 to match the pinned base

### Fix

* Manifest workflow tag reference — `manifest_build_and_push_on_tag` now uses `github.ref_name` instead of `github.event.release.tag_name`, which is empty on plain tag-push events and broke the `1.2.2` tag run with `docker manifest create: invalid reference format`

## Version 1.2.2

### Remove

* PHP `opentelemetry` extension — its observer hooks override `zend_execute_ex` and disable opcache JIT on PHP 8.5

## Version 1.2.1

### Fix

* Restore `git` in final image — unintentionally dropped from runtime apk install in 1.2.0; required by VCS-dependent services

### Add

* container-structure-test for `git` command

### Change

* `tests.yaml` PHP assertion bumped to 8.5.5 (upstream `phpswoole/swoole:php8.5-alpine` update)
* `tests.yaml` Swoole assertion bumped to 6.2.1

## Version 1.2.0

### Add

* container-structure-test checks for PHP GD supported formats
* PHP GD compiled with AVIF, FreeType, JPEG, PNG, and WebP support
* tests-xdebug.yaml for testing the XDebug variant
* XDebug optional build variant — build with `--target xdebug`

### Change

* `core-extensions` build stage compiles gd, intl, pdo_mysql, pdo_pgsql, sockets
* Final image now uses runtime-only packages (no `-dev` packages or build tools)
* PHP extension `.so` files stripped of debug symbols to reduce size
* PHP extensions compiled in isolated build stages and copied into final image
* PHP version bumped to 8.5.4

### Fix

* .github/workflows/build-and-push.yml manifest_build_and_push_on_feature no longer triggers on tag creation
* .github/workflows/build-and-push.yml manifest_build_and_push_on_tag now correctly builds on tag creation

## Version 1.1.0

### Add

* .dockerignore
* .github/workflows/pr-scan.yml to scan all commit pushes for vulnerabilities
* base_image and php_build_date to container labels
* container image build action to publish image using commit sha
* container-structure-test to check PHP version (currently set to 8.5.3)
* container-structure-test to check swoole version (currently set to 6.2.0)
* SECURITY.md to align with appwrite/appwrite

### Change

* .github/*.yml steps updated to latest versions
* Better document use of `docker buildx ...` for local builds
* Better noted and organized the different build processes for PHP extensions
* Date component of PHP extension shared objects directory now a build argument
* Dockerfile base now based on `phpswoole/swoole:php8.5-alpine`
* Dockerfile compile and final stage system packages aligned
* GitHub action for container-structure-test now uses a marketplace action
* GitHub action runners pinned to Ubuntu 24.04
* ImageMagick version bumped to 7.1.2.15 via APK
* PHP version bumped to 8.5
* Refactored multi-arch build process to prevent cross-arch builds requiring long wait times

### Fix

* README.md usage instructions more detailed

### Miscellaneous

### Remove

* Build tools from final stage of Dockerfile
* GitHub action to Setup QEMU as GitHub now provides native ARM runners
