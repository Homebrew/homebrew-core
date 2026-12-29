class OathToolkit < Formula
  desc "Tools for one-time password authentication systems"
  homepage "https://oath-toolkit.codeberg.page/"
  url "https://download.savannah.nongnu.org/releases/oath-toolkit/oath-toolkit-2.6.16.tar.gz"
  mirror "https://download-mirror.savannah.gnu.org/releases/oath-toolkit/oath-toolkit-2.6.16.tar.gz"
  sha256 "d43ec8f97e6eb1b43bc07e0a6ae62f355c52eb2d4433f3321d7631bfb457b8f7"
  license all_of: ["GPL-3.0-or-later", "LGPL-2.1-or-later"]
  revision 1
  compatibility_version 1

  livecheck do
    url "https://download.savannah.gnu.org/releases/oath-toolkit/"
    regex(/href=.*?oath-toolkit[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "04fb9c19ab26b8ddab99a537016459a19e253a029f191acadaeb8860f0f94d03"
    sha256 arm64_golden_gate: "124cb39b93c6a45ba39d89321bd192e2cbe890e4d9f74951448d3082e783bad7"
    sha256 arm64_tahoe:       "bb773cee0f8cae62eddfa896b8cf414ba1e7333daf19d281543f8d3d551431a8"
    sha256 arm64_sequoia:     "b81c001df7663e2a24b703e219573a63cb0212929871ce614184832b8d1dde72"
    sha256 arm64_linux:       "b1c1dd9cf61c56c2ef32a296cdcec51afb847e47c910349775c4a3c31c011194"
    sha256 x86_64_linux:      "b8d6370dcc333637bcfdae410853b194d7201929bedfac2975cbc485f6fdf850"
  end

  head do
    url "https://codeberg.org/oath-toolkit/oath-toolkit.git", branch: "main"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "gtk-doc"  => :build
    depends_on "libtool"  => :build
  end

  depends_on "pkgconf" => :build

  depends_on "libxml2"
  depends_on "libxmlsec1"

  deny_network_access!

  def install
    ENV.append "LDFLAGS", "-Wl,-dead_strip_dylibs" if OS.mac? # avoid openssl linkage

    system "autoreconf", "--force", "--install", "--verbose" if build.head?
    system "./configure", *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    assert_equal "328482", shell_output("#{bin}/oathtool 00").chomp
  end
end
