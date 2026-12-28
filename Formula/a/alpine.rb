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
    rebuild 3
    manifest_sha256 "394a631f372a26a255a046192eb93a599fd955956cd5fe4291b5b0a7a0bc586d"
    sha256 arm64_golden_gate: "1dbe0ca3dfdda7835a6722c4e48701cbaecbf9fbb34dbb336dff5a1cee019a24"
    sha256 arm64_tahoe:       "631b46b1cc9de304e505b5772e118159cfb21ae64da76cd26d2d547ebe92eefa"
    sha256 arm64_sequoia:     "59bd60b825c7008a13282a1a75df927f5792d548f59aeac83c4f1266e1815837"
    sha256 arm64_linux:       "20c7685d98282912f69b6873b5b248b8391530d8479097e99b78a4ab0781224c"
    sha256 x86_64_linux:      "84682f6bc4948aa74246cb10e938ad761b296473379efde9a299a01b2b972eab"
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
