class Criterion < Formula
  desc "Cross-platform C and C++ unit testing framework for the 21st century"
  homepage "https://github.com/Snaipe/Criterion"
  url "https://github.com/Snaipe/Criterion/releases/download/v2.5.0/criterion-2.5.0.tar.xz"
  sha256 "740d5a9c00ca6f58f59dc20ba1ebecb3505d28287a8fe4ea3029c7f8a1906496"
  license "MIT"
  revision 2
  head "https://github.com/Snaipe/Criterion.git", branch: "bleeding"

  bottle do
    manifest_sha256 "7218561c7dbbe06f873c0b1b1afc3b5a4bdd3bc9f7d77418e8d1c8de0c45915e"
    sha256 cellar: :any, arm64_golden_gate: "7d7e84afe4e943eec9231bb02548a01dd315af7d1dd26618d87b47736d909f22"
    sha256 cellar: :any, arm64_tahoe:       "686d0b97d53b63306d25b25fb1f83f21f07dbecebc3351176ba562c4cd1a9535"
    sha256 cellar: :any, arm64_sequoia:     "581a10f7aa557ecc8e3f1ed6065b4ecc339ecb645891e3877a33a999a49b3b5b"
    sha256 cellar: :any, arm64_linux:       "a9b162e8a5d039be5e5af4250bd72c34e91c3d6ef9c39459b09c709b1a4e73eb"
    sha256 cellar: :any, x86_64_linux:      "e3d11ce495bfe8dab94f9591220aef27f450ad164d0fd3c2ddcdc30852433ca0"
  end

  depends_on "cmake" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "libgit2"
  depends_on "nanomsg"
  depends_on "nanopb"

  uses_from_macos "libffi"

  deny_network_access!

  def subprojects = %w[boxfort debugbreak klib]

  def fetch
    system "meson", "subprojects", "download", *subprojects if build.head?
  end

  def install
    args = ["--force-fallback-for=#{subprojects.join(",")}"]
    # Avoid linking to `gettext` when it happens to be installed
    args << "-Di18n=disabled" if OS.mac?

    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build"
    system "meson", "install", "--skip-subprojects", "-C", "build"
  end

  test do
    (testpath/"test-criterion.c").write <<~C
      #include <criterion/criterion.h>

      Test(suite_name, test_name)
      {
        cr_assert(1);
      }
    C

    system ENV.cc, "test-criterion.c", "-I#{include}", "-L#{lib}", "-lcriterion", "-o", "test-criterion"
    # Running tests needs the runner's `/tmp` Unix socket, which the test sandbox denies, so only list them
    assert_match "suite_name: 1 test", shell_output("./test-criterion --list")
    assert_match version.to_s, shell_output("./test-criterion --version 2>&1")
  end
end
