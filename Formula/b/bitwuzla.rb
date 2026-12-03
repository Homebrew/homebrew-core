class Bitwuzla < Formula
  desc "SMT solver for bit-vectors, floating-points, arrays and uninterpreted functions"
  homepage "https://bitwuzla.github.io"
  url "https://github.com/bitwuzla/bitwuzla/archive/refs/tags/0.11.1.tar.gz"
  sha256 "592d0b33ac73f817df6a394b00d3483a2d3424f86527dc0caed5b7f5c23578fb"
  license "MIT"
  compatibility_version 2

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c3cdc7b7f839e6dfc7222727a8c64d6acdf1897160bfe975a05516125bb2b831"
    sha256 cellar: :any, arm64_golden_gate: "ec5d237480b787fe605b2a88b1384a71eed703b156b7718f64aa9f9444c29612"
    sha256 cellar: :any, arm64_tahoe:       "84c27761a860ae98044a692c1758bbece5ddf17e6b117a61730f94392de7b609"
    sha256 cellar: :any, arm64_sequoia:     "d1a9d1fe15505443e49d085370e2ac239f61eaa2f4eb9d979cd9d76958ae3112"
    sha256 cellar: :any, arm64_linux:       "eca450356f2029719f28a3435e0d486a95545c6aa18ff898f173848e10706d5e"
    sha256 cellar: :any, x86_64_linux:      "454b63473107d88fdc39024c7144f488e28fa103801b3e78359b7d1e0ebd5a0c"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "gmp"
  depends_on "mpfr"

  deny_network_access!

  def fetch
    system "meson", "subprojects", "download", "cadical", "symfpu"
  end

  def install
    # Not compatible with brew cadical (>= 3)
    args = %w[
      --force-fallback-for=cadical,symfpu
      -Dcadical:default_library=static
      -Ddefault_library=shared
      -Dtesting=disabled
    ]
    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.btor").write <<~EOS
      (set-logic BV)
      (declare-fun x () (_ BitVec 4))
      (declare-fun y () (_ BitVec 4))
      (assert (= (bvadd x y) (_ bv6 4)))
      (check-sat)
      (get-value (x y))
    EOS
    assert_match "sat", shell_output("#{bin}/bitwuzla test.btor 2>/dev/null", 1)
  end
end
