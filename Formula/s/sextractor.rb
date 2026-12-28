class Sextractor < Formula
  desc "Extract catalogs of sources from astronomical images"
  homepage "https://www.astromatic.net/software/sextractor/"
  url "https://github.com/astromatic/sextractor/archive/refs/tags/2.29.0.tar.gz"
  sha256 "f260886b1609f3a3dbe82ea14152761ed0434bc37631be4121137fee36025111"
  license "GPL-3.0-or-later"
  revision 1

  bottle do
    manifest_sha256 "37c4f7cd673c5c2e11cc8082553950a410ba5e110a3c4c25d9f22b3e4dd91752"
    sha256 arm64_golden_gate: "fe0d2c01051d905e2403f0f006ed113a0c2831d2850d0d45b2c97d66007e9573"
    sha256 arm64_tahoe:       "534c6e3e6aa6909aec756495d6674d60bd8873a0383e788ca98340244c508416"
    sha256 arm64_sequoia:     "7dfbad8c5356f4589a279c89d8986948b77c7c81ef79705e95c8311f32845488"
    sha256 arm64_linux:       "54f2b8c0315517e45e79efada006f0c9d7ef82b5fb536a47e0082c4b16e3aa8b"
    sha256 x86_64_linux:      "0d4b7bf91c7585b2be6f3ba0bb9fc13b9b936aac5cc96d5890a80a2df343768f"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "cfitsio"
  depends_on "fftw"
  depends_on "openblas"

  deny_network_access!

  def install
    # Allow OpenBLAS header migration to subdirectory. Can remove once done
    openblas_incdir = formula_opt_include("openblas")/"openblas"
    openblas_incdir = formula_opt_include("openblas") unless openblas_incdir.exist?

    system "./autogen.sh"
    system "./configure", "--disable-silent-rules",
                          "--enable-openblas",
                          "--with-openblas-libdir=#{formula_opt_lib("openblas")}",
                          "--with-openblas-incdir=#{openblas_incdir}",
                          *std_configure_args
    system "make", "install"
    # Remove references to Homebrew shims
    rm Dir["tests/Makefile*"]
    pkgshare.install "tests"
  end

  test do
    cp_r Dir[pkgshare/"tests/*"], testpath
    system bin/"sex", "galaxies.fits", "-WEIGHT_IMAGE", "galaxies.weight.fits", "-CATALOG_NAME", "galaxies.cat"
    assert_path_exists testpath/"galaxies.cat", "Failed to create galaxies.cat"
  end
end
