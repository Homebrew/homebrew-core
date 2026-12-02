class Tor < Formula
  desc "Anonymizing overlay network for TCP"
  homepage "https://www.torproject.org/"
  url "https://dist.torproject.org/tor-0.4.9.18.tar.gz"
  mirror "https://fossies.org/linux/misc/tor-0.4.9.18.tar.gz"
  sha256 "d40321e3b9fadd8783e2c9d1606586592f2c65184b1c6e81d1fbe3fd586cdc59"
  # Complete list of licenses:
  # https://gitweb.torproject.org/tor.git/plain/LICENSE
  license all_of: [
    "BSD-2-Clause",
    "BSD-3-Clause",
    "MIT",
    "NCSA",
  ]
  compatibility_version 1

  livecheck do
    url "https://dist.torproject.org/"
    regex(/href=.*?tor[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "820b7d27129b17820818c51e33930bc252284430e7392430d320781ac29cd901"
    sha256 arm64_golden_gate: "1880a36c6c4d3e439874fe931231d65cd6bc06f2deba64b4bea12e2ee04abfd6"
    sha256 arm64_tahoe:       "8e2ddd39fb2ce86b017c071134191881140e9034f00c5b432eba61e0c4c5ab65"
    sha256 arm64_sequoia:     "4a8580de3925a9eb0fa1d0ff6fae5ea4a9925298eb381b30cd8fe97e888ae995"
    sha256 arm64_linux:       "6ae5f6dfa59272085c97d6287d0556e365b75bd404a9a38ee3f6a45f81951768"
    sha256 x86_64_linux:      "c92f54c5ae61944186f25d6b5c8e0e50b4cf1514c2f4976055b4045c2864c77d"
  end

  depends_on "pkgconf" => :build
  depends_on "libevent"
  depends_on "libscrypt"
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    openssl_prefix = dep("openssl").opt_prefix
    args = %W[
      --disable-silent-rules
      --sysconfdir=#{etc}
      --localstatedir=#{var}
      --with-openssl-dir=#{openssl_prefix}
    ]

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  service do
    run opt_bin/"tor"
    keep_alive true
    working_dir HOMEBREW_PREFIX
    log_path var/"log/tor.log"
    error_log_path var/"log/tor.log"
  end

  test do
    pipe_output("#{bin}/tor-gencert --create-identity-key --passphrase-fd 0")
    assert_path_exists testpath/"authority_certificate"
    assert_path_exists testpath/"authority_identity_key"
    assert_path_exists testpath/"authority_signing_key"
  end
end
