class Wget < Formula
  desc "Internet file retriever"
  homepage "https://www.gnu.org/software/wget/"
  license "GPL-3.0-or-later"
  revision 2
  compatibility_version 1

  stable do
    url "https://ftpmirror.gnu.org/wget/wget-1.25.0.tar.gz"
    mirror "https://ftp.gnu.org/gnu/wget/wget-1.25.0.tar.gz"
    sha256 "766e48423e79359ea31e41db9e5c289675947a7fcf2efdcedb726ac9d0da3784"

    # Backport support for OpenSSL 4
    patch do
      url "https://gitlab.com/gnuwget/wget/-/commit/aaec8d52a06c46eeab570b8ef3e10760ebc66b7a.diff"
      sha256 "96aa2923ce9a12dbc2c82969705da4f72792816b087dbee19c04cd2cb2769ea8"
      type :backport
    end
  end

  bottle do
    rebuild 1
    manifest_sha256 "27ed88f751c8a3b33774df4cb91a2b367a59bc3d6bb91f7cb324ed0f60f139b4"
    sha256 arm64_golden_gate: "f97f84994f7db0ac2578551da3ac6bbbe6f0f91a12885bd04c6051edd0fe9498"
    sha256 arm64_tahoe:       "eed6934ec2771c37869fd4875e2a58d2a40aa296106abaff08e6a2d023f14c54"
    sha256 arm64_sequoia:     "5a1ace49e1a5797b41fc2a882d0f7997d697fd7617f46cf15f9647ed68d7e2e3"
    sha256 arm64_linux:       "3180d66c2128c9b8e34ecff51ba5367a73bf994ae2dc812b7f8d2724cce28ead"
    sha256 x86_64_linux:      "0924fe2f12189e59601a9295f6097edeaab78e026ac94ee4af4a1e2a42e06ffc"
  end

  head do
    url "https://git.savannah.gnu.org/git/wget.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "xz" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "libidn2"
  depends_on "libpsl"
  depends_on "openssl@4"

  on_macos do
    depends_on "gettext"
    depends_on "libunistring"
  end

  on_linux do
    depends_on "libuuid"
    depends_on "zlib-ng-compat"
  end

  # Test downloads from the network
  allow_network_access! :test

  def install
    system "./bootstrap", "--skip-po" if build.head?
    openssl_prefix = dep("openssl").opt_prefix
    system "./configure", "--sysconfdir=#{etc}",
                          "--with-ssl=openssl",
                          "--with-libssl-prefix=#{openssl_prefix}",
                          "--disable-pcre",
                          "--disable-pcre2",
                          "--with-libpsl",
                          "--without-included-regex",
                          *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"wget", "-O", File::NULL, "https://google.com"

    # Verify PSL support is built in via libpsl
    assert_match "+psl", shell_output("#{bin}/wget --version")
  end
end
