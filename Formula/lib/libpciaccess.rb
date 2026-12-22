class Libpciaccess < Formula
  desc "Generic PCI access library"
  homepage "https://www.x.org/"
  url "https://www.x.org/pub/individual/lib/libpciaccess-0.19.1.tar.xz"
  sha256 "4fe577ca49bc019a6a7d2250ce17c1b9be50d8e3035959dd51f8c2cf900ebe49"
  license "MIT"
  compatibility_version 1

  bottle do
    manifest_sha256 "e7e958bbbc0198b5d618dec0635aa38ddc2e96a6bd0b482a129c18d70b37e74c"
    sha256 cellar: :any, arm64_linux:  "5198770553812ed2c37fbcadf98ff877aa826a828c04c39ec9eb4c3d5988ddcb"
    sha256 cellar: :any, x86_64_linux: "f0b85f122ae314a9a67e2c7f4b5ef9233c1792729ef34737bd046c4d617422b7"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "util-macros" => :build
  depends_on :linux
  depends_on "zlib-ng-compat"

  deny_network_access!

  def install
    # Work around Meson's automatic removal of RPATHs by explicitly passing in LDFLAGS
    ENV.append "LDFLAGS", "-Wl,-rpath,#{formula_opt_lib("zlib-ng-compat")}"

    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include "pciaccess.h"
      int main(int argc, char* argv[]) {
        int pci_system_init(void);
        const struct pci_id_match *match;
        struct pci_device_iterator *iter;
        struct pci_device *dev;
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lpciaccess"
  end
end
