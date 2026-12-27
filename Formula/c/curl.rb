class Curl < Formula
  desc "Get a file from an HTTP, HTTPS or FTP server"
  homepage "https://curl.se"
  # Don't forget to update both instances of the version in the GitHub mirror URL.
  url "https://curl.se/download/curl-8.24.0.tar.bz2"
  mirror "https://github.com/curl/curl/releases/download/curl-8_24_0/curl-8.24.0.tar.bz2"
  mirror "http://fresh-center.net/linux/www/curl-8.24.0.tar.bz2"
  mirror "http://fresh-center.net/linux/www/legacy/curl-8.24.0.tar.bz2"
  sha256 "ceb3210eb2fb7b7fe7f461fb128da4eb7e71214717d7418ecfd01149041e7822"
  license "curl"
  compatibility_version 1

  livecheck do
    url "https://curl.se/download/"
    regex(/href=.*?curl[._-]v?(.*?)\.t/i)
  end

  bottle do
    manifest_sha256 "c184bc1b00d896c3e667d5a01ef74f47edc718cdb65b528d22e633dffd266f12"
    sha256 cellar: :any, arm64_golden_gate: "41db9dedba9ef5a861967fec67c80e82d6fcc6b38c6a68c85d9957491b829e85"
    sha256 cellar: :any, arm64_tahoe:       "3a70383ebdb6e616d75167c96694c1ed497ce7eba11b811cfeee62360f12f5ab"
    sha256 cellar: :any, arm64_sequoia:     "2a71236b6923700c42a788452b6d585c628f434b182b73b1f6a0f71c39615025"
    sha256 cellar: :any, arm64_linux:       "1f3ad6651c7c28c727d344ba4003aa62bb6eb9e26c15098205e00264e685b6fd"
    sha256 cellar: :any, x86_64_linux:      "2bf23f476ccc79b37ee749cf2f2c17aa8eb693e40e42137bed49fcd7cfcbb537"
  end

  head do
    url "https://github.com/curl/curl.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  keg_only :provided_by_macos

  depends_on "pkgconf" => [:build, :test]
  depends_on "brotli"
  depends_on "libnghttp2"
  depends_on "libnghttp3"
  depends_on "libngtcp2"
  depends_on "libpsl"
  depends_on "libssh2"
  depends_on "openssl@4"
  depends_on "zstd"

  uses_from_macos "krb5"
  uses_from_macos "openldap"

  on_system :linux, macos: :monterey_or_older do
    depends_on "libidn2"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Test fetches remote URLs
  allow_network_access! :test

  def install
    archive_version = version.to_s.tr(".", "_")
    tag_name = "curl-#{archive_version}"
    if build.stable? && stable.mirrors.grep(%r{\Ahttps?://(www\.)?github\.com/}).first.exclude?(tag_name)
      odie "Tag name #{tag_name} is not found in the GitHub mirror URL! " \
           "Please make sure the URL is correct."
    end

    # Use our `curl` formula with `wcurl`
    inreplace "scripts/wcurl", 'CMD="curl "', "CMD=\"#{opt_bin}/curl \""

    system "autoreconf", "--force", "--install", "--verbose" if build.head?

    openssl_prefix = dep("openssl").opt_prefix
    args = %W[
      --disable-silent-rules
      --with-ssl=#{openssl_prefix}
      --without-ca-bundle
      --without-ca-path
      --with-ca-fallback
      --with-default-ssl-backend=openssl
      --with-libssh2
      --with-nghttp3
      --with-ngtcp2
      --with-libpsl
      --with-zsh-functions-dir=#{zsh_completion}
      --with-fish-functions-dir=#{fish_completion}
    ]

    args += if OS.mac?
      %w[
        --with-apple-sectrust
        --with-gssapi
      ]
    else
      ["--with-gssapi=#{formula_opt_prefix("krb5")}"]
    end

    args += if OS.mac? && MacOS.version >= :ventura
      %w[
        --with-apple-idn
        --without-libidn2
      ]
    else
      %w[
        --without-apple-idn
        --with-libidn2
      ]
    end

    system "./configure", *args, *std_configure_args
    system "make", "install"
    system "make", "install", "-C", "scripts"
    libexec.install "scripts/mk-ca-bundle.pl"
  end

  test do
    # Fetch the curl tarball and see that the checksum matches.
    # This requires a network connection, but so does Homebrew in general.
    filename = testpath/"test.tar.gz"
    system bin/"curl", "-L", stable.url, "-o", filename
    filename.verify_checksum stable.checksum

    # Verify QUIC and HTTP3 support
    system bin/"curl", "--verbose", "--http3-only", "--head", "https://cloudflare-quic.com"

    # Check dependencies linked correctly
    curl_features = shell_output("#{bin}/curl-config --features").split("\n")
    %w[brotli GSS-API HTTP2 HTTP3 IDN libz PSL SSL zstd].each do |feature|
      assert_includes curl_features, feature
    end
    curl_protocols = shell_output("#{bin}/curl-config --protocols").split("\n")
    %w[LDAPS SCP SFTP].each do |protocol|
      assert_includes curl_protocols, protocol
    end

    system libexec/"mk-ca-bundle.pl", "test.pem"
    assert_path_exists testpath/"test.pem"
    assert_path_exists testpath/"certdata.txt"

    ENV["PKG_CONFIG_PATH"] = lib/"pkgconfig"
    system "pkgconf", "--cflags", "libcurl"
  end
end
