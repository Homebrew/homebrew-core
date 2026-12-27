class Libsidplayfp < Formula
  desc "Library to play Commodore 64 music"
  homepage "https://github.com/libsidplayfp/libsidplayfp"
  url "https://github.com/libsidplayfp/libsidplayfp/releases/download/v3.3.0/libsidplayfp-3.3.0.tar.gz"
  sha256 "8386ecfd8dbdc1a3e6c47e91566e5104c3386b3d772712bd0dc08ef8dbcaf9fb"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4dc61e14a6c108b958d6bcac53e7af9f8b4a261a8163c6485800eeb629140065"
    sha256 cellar: :any, arm64_golden_gate: "474423c91abecf46c8e05d6b672c5956c6225b4782fa284100a04e9046cb5687"
    sha256 cellar: :any, arm64_tahoe:       "9489e10b1294360a086b78bfe01b831ed9a9c459ff531c8bb6c4521d2b2cb75a"
    sha256 cellar: :any, arm64_sequoia:     "5a47915722d686094ffaee2597f730e45f39bf0843147a7d937e546ff01178d5"
    sha256 cellar: :any, arm64_linux:       "83f9291965ef1a90245b0bbb6e03dfeb73caae8fc9f596f038baf853182d7564"
    sha256 cellar: :any, x86_64_linux:      "3d71409a108381938c3deab10580940de629316ccd2b345c728fa30b06f5b2c6"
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
