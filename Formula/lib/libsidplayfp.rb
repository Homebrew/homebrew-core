class Libsidplayfp < Formula
  desc "Library to play Commodore 64 music"
  homepage "https://github.com/libsidplayfp/libsidplayfp"
  url "https://github.com/libsidplayfp/libsidplayfp/releases/download/v3.2.0/libsidplayfp-3.2.0.tar.gz"
  sha256 "20cfe71695718498a726f766dd3686a8b3fc8d2ebb3f1a7b98463777654a6da6"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "05f24fc916879571c253916f2b8e72f4d2074fa2a5fb060690d9e2fefa98ee6e"
    sha256 cellar: :any, arm64_golden_gate: "aa7edd0c8a77e92f7924d4822b58abea50c3905b7ede905f796fec666e7ad2d3"
    sha256 cellar: :any, arm64_tahoe:       "f2a58b1adb57f6dd5d5492b2c6d928d2bdeaf310f6bbd97dc528ae3dd911e27f"
    sha256 cellar: :any, arm64_sequoia:     "1ca856af28e3b6cff647b08d676b846603fdb17210816b2456f262e7e557478a"
    sha256 cellar: :any, arm64_linux:       "645e49e8237f21ad49e5a8a4dfa5c75e890fc373405c9b8305107fcb6df1e1e1"
    sha256 cellar: :any, x86_64_linux:      "ec63195ce1c57b3ed0a3f36d3959cb8461182dbccef5585e3b49b3c27ed9c294"
  end

  head do
    url "https://github.com/libsidplayfp/libsidplayfp.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "coreutils" => :build
    depends_on "libtool" => :build
    depends_on "xa" => :build
  end

  depends_on "pkgconf" => :build

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose" if build.head?
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>
      #include <sidplayfp/sidplayfp.h>

      int main() {
          sidplayfp play;
          std::cout << LIBSIDPLAYFP_VERSION_MAJ << "."
                    << LIBSIDPLAYFP_VERSION_MIN << "."
                    << LIBSIDPLAYFP_VERSION_LEV;
          return 0;
      }
    CPP
    system ENV.cxx, "test.cpp", "-L#{lib}", "-I#{include}", "-lsidplayfp", "-o", "test"
    assert_equal version.to_s, shell_output("./test")
  end
end
