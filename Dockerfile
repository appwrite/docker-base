# Pin php:8.5-alpine by multi-arch index digest. Bump with:
#   docker buildx imagetools inspect php:8.5-alpine | head -2
ARG BASE_IMAGE="php:8.5-alpine@sha256:6c91b2082b673d8e62d91922c01b41f3fe5821dd41b8331a4fec0b6aec2ea54d"

FROM $BASE_IMAGE AS trusted-base

# Distrust the compromised eMudhra chains before build-time or runtime HTTPS.
RUN apk add --no-cache 'ca-certificates>=20261020-r0' 'ca-certificates-bundle>=20261020-r0' && \
  update-ca-certificates

FROM trusted-base AS compile

# Every source is fetched by immutable reference — a commit SHA for git, a
# tarball checksum for PECL — because a tag can be repointed at any time. The
# version beside each reference is the release it was resolved from; the
# weekly updater rewrites both together.
ENV \
    PHP_BROTLI_VERSION="0.21.1" \
    PHP_BROTLI_COMMIT="eaa63da67ae9ae7bbb5afbb52a185703bad70389" \
    PHP_MAXMINDDB_VERSION="v1.15.0" \
    PHP_MAXMINDDB_COMMIT="135915ad1ce99520fccfebb8f4ce53cf848dcc78" \
    PHP_MONGODB_VERSION="2.5.10" \
    PHP_MONGODB_COMMIT="be688b63c298c0e58b92675b3bf77748dd6b349a" \
    PHP_MSGPACK_VERSION="v3.0.1" \
    PHP_MSGPACK_COMMIT="e0a661605ac03459909f66802bc83a3ba16cc9da" \
    PHP_PROTOBUF_VERSION="5.36.2" \
    PHP_PROTOBUF_CHECKSUM="f0a17c67de29df0fb0e5215a381df9b155125e1ace6252dd617bf16b4194dd5b" \
    PHP_REDIS_VERSION="6.3.0" \
    PHP_REDIS_COMMIT="df4fab2de7fc327c54c94a13af2b9542e4fbd720" \
    PHP_SWOOLE_VERSION="v0.2.0" \
    PHP_SWOOLE_COMMIT="33cf2a7f1e8e4812c0e7e1e0487921ad59f8b9af" \
    PHP_YAML_VERSION="2.3.0" \
    PHP_YAML_COMMIT="c1f0d8ba5ef3884846261bbdb91c2ab0b07db44c"

# libcurl 8.22.0 fixes retained TLS shutdown sockets in the socket-action API
# used by Swoole's curl hook (curl/curl#22282). Require it here and at runtime.
RUN \
  apk update && \
  apk upgrade --no-cache && \
  apk add --no-cache \
    autoconf \
    automake \
    brotli-dev \
    c-ares-dev \
    curl \
    'curl-dev>=8.22.0' \
    g++ \
    gcc \
    git \
    freetype-dev \
    icu-dev \
    libavif-dev \
    libjpeg-turbo-dev \
    libwebp-dev \
    libmaxminddb-dev \
    libpng-dev \
    linux-headers \
    lz4-dev \
    make \
    openssl-dev \
    postgresql-dev \
    yaml-dev \
    zlib-dev \
    zstd-dev && \
  mkdir -p /artifacts && \
  docker-php-ext-install -j"$(nproc)" sockets

# Each builder stage emits a stripped .so to /artifacts/<name>.so so the
# final image doesn't need to know PHP's module-API date directory.

FROM compile AS redis
RUN \
  git init redis && \
  cd redis && \
  git fetch --depth 1 https://github.com/phpredis/phpredis.git $PHP_REDIS_COMMIT && \
  git checkout FETCH_HEAD && \
  phpize && \
  ./configure && \
  make -j"$(nproc)" && make install && \
  cp $(php-config --extension-dir)/redis.so /artifacts/ && \
  strip /artifacts/redis.so

# MessagePack, for the cache codec PHP and Rust share (utopia-php/cache
# Codec\MessagePack). Nothing selects it yet; its ini defaults, php_only=1
# included, are what that codec expects.
FROM compile AS msgpack
RUN \
  git init msgpack && \
  cd msgpack && \
  git fetch --depth 1 https://github.com/msgpack/msgpack-php.git $PHP_MSGPACK_COMMIT && \
  git checkout FETCH_HEAD && \
  phpize && \
  ./configure && \
  make -j"$(nproc)" && make install && \
  cp $(php-config --extension-dir)/msgpack.so /artifacts/ && \
  strip /artifacts/msgpack.so

FROM compile AS yaml
RUN \
  git init yaml && \
  cd yaml && \
  git fetch --depth 1 https://github.com/php/pecl-file_formats-yaml $PHP_YAML_COMMIT && \
  git checkout FETCH_HEAD && \
  phpize && \
  ./configure && \
  make -j"$(nproc)" && make install && \
  cp $(php-config --extension-dir)/yaml.so /artifacts/ && \
  strip /artifacts/yaml.so

FROM compile AS maxmind
RUN \
  git init maxminddb && \
  cd maxminddb && \
  git fetch --depth 1 https://github.com/maxmind/MaxMind-DB-Reader-php.git $PHP_MAXMINDDB_COMMIT && \
  git checkout FETCH_HEAD && \
  cd ext && \
  phpize && \
  ./configure && \
  make -j"$(nproc)" && make install && \
  cp $(php-config --extension-dir)/maxminddb.so /artifacts/ && \
  strip /artifacts/maxminddb.so

FROM compile AS mongodb
RUN \
  git init mongodb && \
  cd mongodb && \
  git fetch --depth 1 https://github.com/mongodb/mongo-php-driver.git $PHP_MONGODB_COMMIT && \
  git checkout FETCH_HEAD && \
  git submodule update --init && \
  phpize && \
  ./configure && \
  make -j"$(nproc)" && make install && \
  cp $(php-config --extension-dir)/mongodb.so /artifacts/ && \
  strip /artifacts/mongodb.so

FROM compile AS brotli
RUN \
  git init brotli && \
  cd brotli && \
  git fetch --depth 1 https://github.com/kjdev/php-ext-brotli.git $PHP_BROTLI_COMMIT && \
  git checkout FETCH_HEAD && \
  phpize && \
  ./configure --with-libbrotli && \
  make -j"$(nproc)" && make install && \
  cp $(php-config --extension-dir)/brotli.so /artifacts/ && \
  strip /artifacts/brotli.so

# igbinary 3.2.17RC1 is the first tag that builds on PHP 8.5, and no final
# 3.2.17 exists yet. The dependency updater only understands x.y.z pins, so the
# commit is inlined here rather than declared as PHP_IGBINARY_VERSION/COMMIT;
# move it into the catalog (.github/scripts/src/Dependency/Catalog.php) once
# igbinary tags a final release.
FROM compile AS igbinary
RUN \
  git init igbinary && \
  cd igbinary && \
  git fetch --depth 1 https://github.com/igbinary/igbinary.git edda7101adf583df047d028a154abf3bf04ced61 && \
  git checkout FETCH_HEAD && \
  phpize && \
  ./configure && \
  make -j"$(nproc)" && make install && \
  cp $(php-config --extension-dir)/igbinary.so /artifacts/ && \
  strip /artifacts/igbinary.so

FROM compile AS protobuf
RUN curl -fsSL -o protobuf.tgz \
      https://pecl.php.net/get/protobuf-${PHP_PROTOBUF_VERSION}.tgz && \
    echo "${PHP_PROTOBUF_CHECKSUM}  protobuf.tgz" | sha256sum -c - && \
    MAKEFLAGS="-j$(nproc)" pecl install protobuf.tgz && \
    cp $(php-config --extension-dir)/protobuf.so /artifacts/ && \
    strip /artifacts/protobuf.so

FROM compile AS core-extensions
RUN docker-php-ext-configure gd \
      --with-avif \
      --with-freetype \
      --with-jpeg \
      --with-webp && \
    docker-php-ext-install -j"$(nproc)" gd intl pdo_mysql pdo_pgsql && \
    cp \
      $(php-config --extension-dir)/gd.so \
      $(php-config --extension-dir)/intl.so \
      $(php-config --extension-dir)/pdo_mysql.so \
      $(php-config --extension-dir)/pdo_pgsql.so \
      $(php-config --extension-dir)/sockets.so \
      /artifacts/ && \
    strip \
      /artifacts/gd.so \
      /artifacts/intl.so \
      /artifacts/pdo_mysql.so \
      /artifacts/pdo_pgsql.so \
      /artifacts/sockets.so

# Swoole is appwrite-labs/swoole-rs: Swoole v6.3.0's PHP extension rewritten in
# Rust and built by Cargo, so PHP_SWOOLE_VERSION is a swoole-rs release while
# the extension reports 6.3.0. Brotli, zstd, OpenSSL and sockets are built in;
# the --configure switches are the rest of upstream's. Built without --stdext:
# stdext registers user opcode handlers, which makes opcache's JIT refuse to
# enable in downstream images. rust-toolchain.toml in the source picks Rust.
FROM compile AS swoole
RUN \
  apk add --no-cache clang-dev pcre2-dev pkgconf python3 rustup && \
  rustup-init -y --profile minimal --default-toolchain none && \
  . "$HOME/.cargo/env" && \
  git init swoole && \
  cd swoole && \
  git fetch --depth 1 https://github.com/appwrite-labs/swoole-rs.git $PHP_SWOOLE_COMMIT && \
  git checkout FETCH_HEAD && \
  rustup toolchain install && \
  RUSTFLAGS="-C target-feature=-crt-static" python3 tools/build_ext.py \
    --php-sockets \
    --configure=--enable-cares \
    --configure=--enable-mysqlnd \
    --configure=--enable-swoole-curl \
    --configure=--enable-swoole-pgsql && \
  cp target/ext/swoole.so /artifacts/ && \
  strip /artifacts/swoole.so

# git-remote-entire, git's remote helper for entire:// URLs: Entire serves git
# only through it, so Appwrite clones Entire repositories with it. Built from
# the pinned commit the way upstream's release builds it (.goreleaser.yaml),
# static so it runs on Alpine. Tagging the commit with the version it was
# resolved from lets go stamp that version into the build info, as upstream's
# tag build does; scanners read it to decide which advisories apply.
# Go 1.27.3 also rejects the compromised eMudhra intermediates in crypto/x509.
FROM golang:1.27.5-alpine@sha256:373193bcdbf03ded14f4fce730caddd5fd877bebf719d7829c50a75589e45c8d AS entire

ENV \
    ENTIRE_CLI_VERSION="v0.13.6" \
    ENTIRE_CLI_COMMIT="da4cfa5ec7695444558666644ab5ff78f96f3649" \
    ENTIRE_CLI_X_NET_VERSION="v0.64.0"

RUN \
  apk add --no-cache git 'ca-certificates>=20261020-r0' 'ca-certificates-bundle>=20261020-r0' && \
  update-ca-certificates && \
  mkdir -p /artifacts && \
  git init cli && \
  cd cli && \
  git fetch --depth 1 https://github.com/entireio/cli.git $ENTIRE_CLI_COMMIT && \
  git checkout FETCH_HEAD && \
  go get golang.org/x/net@$ENTIRE_CLI_X_NET_VERSION && \
  git -c user.name=docker-base -c user.email=docker-base@appwrite.io commit -qam "golang.org/x/net $ENTIRE_CLI_X_NET_VERSION" && \
  git tag $ENTIRE_CLI_VERSION && \
  CGO_ENABLED=0 go build -trimpath \
    -ldflags "-s -w \
      -X github.com/entireio/cli/cmd/entire/cli/versioninfo.Version=${ENTIRE_CLI_VERSION#v} \
      -X github.com/entireio/cli/cmd/entire/cli/versioninfo.Commit=$(git rev-parse --short HEAD^)" \
    -o /artifacts/git-remote-entire \
    ./cmd/git-remote-entire

FROM trusted-base AS final

ARG BASE_IMAGE

LABEL base_image=$BASE_IMAGE
LABEL maintainer="team@appwrite.io"

RUN apk update && \
  apk upgrade --no-cache && \
  apk add --no-cache \
    brotli \
    'busybox>=1.37.0-r35' \
    c-ares \
    certbot \
    freetype \
    docker-cli \
    docker-cli-compose \
    exiftool \
    'git>=2.54.1-r0' \
    icu-libs \
    libavif \
    'libexpat>=2.11.0-r0' \
    'libcurl>=8.22.0' \
    'sqlite-libs>=3.54.1-r0' \
    'python3>=3.14.11-r0' \
    libgomp \
    libheif \
    libheif-aom \
    libjpeg-turbo \
    libmaxminddb \
    libpng \
    libpq \
    libstdc++ \
    libwebp \
    lz4-libs \
    rsync \
    yaml \
    zip \
    zstd-libs \
  && rm -rf /var/cache/apk/*

WORKDIR /usr/src/code

COPY --from=core-extensions /artifacts/ /tmp/exts/
COPY --from=brotli   /artifacts/ /tmp/exts/
COPY --from=igbinary /artifacts/ /tmp/exts/
COPY --from=maxmind  /artifacts/ /tmp/exts/
COPY --from=mongodb  /artifacts/ /tmp/exts/
COPY --from=msgpack  /artifacts/ /tmp/exts/
COPY --from=protobuf /artifacts/ /tmp/exts/
COPY --from=redis    /artifacts/ /tmp/exts/
COPY --from=swoole   /artifacts/ /tmp/exts/
COPY --from=yaml     /artifacts/ /tmp/exts/

RUN cp /tmp/exts/*.so $(php-config --extension-dir)/ && \
    rm -rf /tmp/exts && \
    docker-php-ext-enable \
      brotli \
      gd \
      igbinary \
      intl \
      maxminddb \
      mongodb \
      msgpack \
      pdo_mysql \
      pdo_pgsql \
      protobuf \
      redis \
      sockets \
      swoole \
      yaml

COPY --from=entire /artifacts/git-remote-entire /usr/local/bin/git-remote-entire

EXPOSE 80

CMD [ "tail", "-f", "/dev/null" ]

# XDebug variant — build with: docker build --target xdebug -t appwrite/base:XYZ-xdebug .
FROM compile AS xdebug-build

ENV \
    PHP_XDEBUG_VERSION="3.5.3" \
    PHP_XDEBUG_COMMIT="127bbcb980400752221cfaa54bdc1420e6ef3c12"

RUN \
  git init xdebug && \
  cd xdebug && \
  git fetch --depth 1 https://github.com/xdebug/xdebug $PHP_XDEBUG_COMMIT && \
  git checkout FETCH_HEAD && \
  phpize && \
  ./configure && \
  make -j"$(nproc)" && make install && \
  cp $(php-config --extension-dir)/xdebug.so /artifacts/ && \
  strip /artifacts/xdebug.so

FROM final AS xdebug

COPY --from=xdebug-build /artifacts/xdebug.so /tmp/

RUN cp /tmp/xdebug.so $(php-config --extension-dir)/ && \
    rm /tmp/xdebug.so && \
    docker-php-ext-enable xdebug
