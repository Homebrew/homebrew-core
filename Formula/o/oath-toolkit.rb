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
    manifest_sha256 "89a3bc7db7a89d86680d79a7730aba4bf3f732eddfe8cb83de28e5bac3d00e52"
    sha256 arm64_golden_gate: "c2e37a223880f5e48c01a65e050644fa66466f52b4973995dd7a17c75b18cecd"
    sha256 arm64_tahoe:       "377cc4e735f4fb413a9bf8b504c994fa354d0c8c16ff36e8b72aa49934e3850f"
    sha256 arm64_sequoia:     "b5151f72351c08845915d79b7b36b19ee937cecb0cc4d33c8e47753918227d0e"
    sha256 arm64_linux:       "b41532946595bb7f14fee431b64e15dc4fa77c9d94e13ddcc58c56cb11a87ef4"
    sha256 x86_64_linux:      "02b0688712193a47236696ccb974c52bb9338d579bd940d141907a2c155b1d2d"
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
