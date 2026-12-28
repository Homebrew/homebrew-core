class Msolve < Formula
  desc "Library for Polynomial System Solving through Algebraic Methods"
  homepage "https://msolve.lip6.fr"
  url "https://github.com/algebraic-solving/msolve/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "59d2b3d6e9cc44e37c0fd2d9c545a2a56b0938fa0e59efade70c0584d3c6b7ba"
  license "GPL-2.0-or-later"
  head "https://github.com/algebraic-solving/msolve.git", branch: "master"

  bottle do
    manifest_sha256 "44f8dd55b481bdce65741193dba6791fddd19ae39da3fc1090681cdea5b7b1dd"
    sha256 cellar: :any, arm64_golden_gate: "81d378906c17d04eb5525610795731cda5a8e28ac21798d5bf61c8b01434fc7d"
    sha256 cellar: :any, arm64_tahoe:       "b48f196eebfced74d074fa3c76c3ae09e4be63ebcc495e36d88af65cdd5fbbdc"
    sha256 cellar: :any, arm64_sequoia:     "2806521c459eddf74c61d72f5953cc7710d1d1a8f8595cbc92ca285d5a955e53"
    sha256 cellar: :any, arm64_linux:       "bd927ebf70ca635781e6adbfdaa745853b7d2603ff9982739ab803819bb5b6e1"
    sha256 cellar: :any, x86_64_linux:      "16bdffc82fbbd448860a3d66f9f17523389a1b6903ea9ede0350ae831a401513"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build

  depends_on "flint"
  depends_on "gmp"
  depends_on "mpfr"

  on_macos do
    depends_on "libomp"
  end

  deny_network_access!

  def install
    # avoid unsupported openmp
    if OS.mac?
      ENV.append "CPPFLAGS", "-I#{formula_opt_include("libomp")}"
      ENV.append_to_cflags "-Xpreprocessor -fopenmp"
      ENV.append "LDFLAGS", "-L#{formula_opt_lib("libomp")} -lomp"
    end

    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", "--disable-silent-rules", "--enable-openmp=yes", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"eco10-31.ms").write <<-EOS
      x0,x1,x2,x3,x4,x5,x6,x7,x8,x9
      1073741827
      x0*x1*x9+x1*x2*x9+x2*x3*x9+x3*x4*x9+x4*x5*x9+x5*x6*x9+x6*x7*x9+x7*x8*x9+x0*x9-1,
      x0*x2*x9+x1*x3*x9+x2*x4*x9+x3*x5*x9+x4*x6*x9+x5*x7*x9+x6*x8*x9+x1*x9-2,
      x0*x3*x9+x1*x4*x9+x2*x5*x9+x3*x6*x9+x4*x7*x9+x5*x8*x9+x2*x9-3,
      x0*x4*x9+x1*x5*x9+x2*x6*x9+x3*x7*x9+x4*x8*x9+x3*x9-4,
      x0*x5*x9+x1*x6*x9+x2*x7*x9+x3*x8*x9+x4*x9-5,
      x0*x6*x9+x1*x7*x9+x2*x8*x9+x5*x9-6,
      x0*x7*x9+x1*x8*x9+x6*x9-7,
      x0*x8*x9+x7*x9-8,
      x8*x9-9,
      x0+x1+x2+x3+x4+x5+x6+x7+x8+1
    EOS
    system bin/"msolve", "-f", "eco10-31.ms"
  end
end
