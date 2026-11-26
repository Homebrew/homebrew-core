class Alpine < Formula
  desc "News and email agent"
  homepage "https://alpineapp.email"
  license "Apache-2.0"
  head "https://repo.or.cz/alpine.git", branch: "master"

  stable do
    url "https://alpineapp.email/alpine/release/src/alpine-2.26.tar.xz"
    # keep mirror even though `brew audit --strict --online` complains
    mirror "https://alpineapp.email/alpine/release/src/Old/alpine-2.26.tar.xz"
    sha256 "c0779c2be6c47d30554854a3e14ef5e36539502b331068851329275898a9baba"

    # patch for macOS obtained from developer; see git commit
    # https://repo.or.cz/alpine.git/commitdiff/701aebc00aff0585ce6c96653714e4ba94834c9c
    # Local copy excludes pith/pine.hlp change due to conflict
    patch do
      file "Patches/alpine/701aebc00aff0585ce6c96653714e4ba94834c9c.diff"
      type :backport
    end

    # fix `error: incompatible function pointer types`
    patch do
      url "https://raw.githubusercontent.com/gentoo/gentoo/37cdeedd76ed2f1f9d169431ac98c9e40afe9372/mail-client/alpine/files/alpine-2.26-fix-clang16-build-no-chappa.patch"
      sha256 "0e51e8253f9e5ff7fc9599845ec2bd3a0007a1bffb097a603dfd8d6fa6362797"
      type :unofficial
    end
  end

  livecheck do
    url :homepage
    regex(/href=.*?alpine[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    rebuild 2
    manifest_sha256 "3993052445dd28a0191fe0ffce110d202475ac1b8355ba30612c41d1a4838027"
    sha256 arm64_golden_gate: "549a45d8ece706ea30013e7f8f345422c9867af0e4410c1af1f5718df08df2a3"
    sha256 arm64_tahoe:       "62301d0e5eb9290a24fb3ab3d9117f9dccc45160fbdee0ee7a176e9d02a21f2e"
    sha256 arm64_sequoia:     "0299b3f80c9193359059909396ebf74078a263d0e0987e086741398bac68d566"
    sha256 arm64_sonoma:      "7ad58b222ed8fa4ef1a7609c1223796de0a349d3d5b408109c408793586dfee5"
    sha256 arm64_ventura:     "9b7a5da6cd88ce590ec0c1c2ef8dc45da8a4fa45d108eb976157ddd505cf2b2a"
    sha256 arm64_monterey:    "b1c884c5cc1d84813284e85e74ae3c78db147b46da0d0b8d18ade4ff2ee550ac"
    sha256 arm64_big_sur:     "ba5962d03c0733fff29eb92d1c759867185d38de7ba342561ccbd20da5ce050d"
    sha256 sonoma:            "a7e085c449b40a91ecba38010375fd7f4ad9446c0a2cd490ed2dbf3da2b06f67"
    sha256 ventura:           "7b8f62b0200eb3ed18c3f79ecf7201f8409916f505fe738068307b6dbeb754ca"
    sha256 monterey:          "5f289262fe8971acbe473b036316f73d7a17c8f9bbbcb7a966c2a2d5e7c06ee6"
    sha256 big_sur:           "8a5830644c5e7738ba52ad6687eebf493020c8e6d14a4d247b3372138cac37a3"
    sha256 arm64_linux:       "26792044eea71951e4a6236711a8f29cb7e52e68ee289cac3c809815bbd484be"
    sha256 x86_64_linux:      "3a326ae9048a1ea6fe4403478254a7bb403c1a565486b96d7224138f1b2e3072"
  end

  depends_on "openssl@4"

  uses_from_macos "krb5"
  uses_from_macos "ncurses"
  uses_from_macos "openldap"

  on_linux do
    depends_on "linux-pam"
  end

  conflicts_with "macpine", because: "both install `alpine` binaries"

  # Apply Debian patch to support OpenSSL 4
  patch do
    url "https://salsa.debian.org/debian/alpine/-/raw/26c14e11301031cf83bdb405f9342e4224e57390/debian/patches/openssl4.patch"
    sha256 "0ef6cec1703ed928227832abcfced3aea430f54ea2c7afaf5e3687406029db62"
    type :unofficial
  end

  deny_network_access!

  def install
    ENV.deparallelize

    openssl = dep("openssl")
    args = %W[
      --with-ssl-dir=#{openssl.opt_prefix}
      --with-ssl-certs-dir=#{etc}/#{openssl.name}
      --with-bundled-tools
    ]

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"alpine", "-conf"
  end
end
