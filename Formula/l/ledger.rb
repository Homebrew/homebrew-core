class Ledger < Formula
  desc "Command-line, double-entry accounting tool"
  homepage "https://ledger-cli.org/"
  url "https://github.com/ledger/ledger/archive/refs/tags/v3.4.1.tar.gz"
  sha256 "1cf012cdc8445cab0efc445064ef9b2d3f46ed0165dae803c40fe3d2b23fdaad"
  license "BSD-3-Clause"
  revision 3
  head "https://github.com/ledger/ledger.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "903cf8e6b78ed0a7806e2a6209a4c63d2756461789441480849a3af7074a6453"
    sha256 cellar: :any, arm64_golden_gate: "60ea1aec2a3dbceefc31aa1a0d3144fd133b63462cfec7ba39b5ef14489f97a3"
    sha256 cellar: :any, arm64_tahoe:       "14dace6674f6e9ee61898f60c591553b4088edf050764487922a98795419b125"
    sha256 cellar: :any, arm64_sequoia:     "f1619394ea442733c78fabd4ffa6798cd4b7e9dd5292d915780cf82b63c641a6"
    sha256 cellar: :any, arm64_linux:       "bab1637fffee68aebd526b66499f836878afb686ab4d94f912d09d7738a4275e"
    sha256 cellar: :any, x86_64_linux:      "6563c034346f98074de03852a3c338fac7ad9e4a7949ab983924d69e5292d87e"
  end

  depends_on "cmake" => :build

  depends_on "texinfo" => :build # for makeinfo
  depends_on "boost"
  depends_on "gmp"
  depends_on "gpgmepp"
  depends_on "mpfr"
  depends_on "python@3.15"

  uses_from_macos "mandoc" => :build
  uses_from_macos "libedit"

  deny_network_access!

  def install
    ENV.prepend_path "PATH", dep("python").opt_libexec/"bin"

    args = %W[
      --jobs=#{ENV.make_jobs}
      --output=build
      --prefix=#{prefix}
      --boost=#{formula_opt_prefix("boost")}
      --
      -DBUILD_DOCS=1
      -DBUILD_WEB_DOCS=1
      -DBoost_NO_BOOST_CMAKE=ON
      -DPython_FIND_VERSION_MAJOR=3
      -DUSE_GPGME=1
      -DCMAKE_CXX_STANDARD=17
    ] + std_cmake_args
    # Reduce overlinking to gpgme, libassuan, xz and zstd
    args += %w[EXE SHARED].map { |type| "-DCMAKE_#{type}_LINKER_FLAGS=-Wl,-dead_strip_dylibs" } if OS.mac?

    system "./acprep", "opt", "make", *args
    system "./acprep", "opt", "make", "doc", *args
    system "./acprep", "opt", "make", "install", *args

    (pkgshare/"examples").install Dir["test/input/*.dat"]
    pkgshare.install "contrib"
    elisp.install Dir["lisp/*.el", "lisp/*.elc"]
    bash_completion.install pkgshare/"contrib/ledger-completion.bash" => "ledger"
  end

  test do
    balance = testpath/"output"
    system bin/"ledger",
      "--args-only",
      "--file", pkgshare/"examples/sample.dat",
      "--output", balance,
      "balance", "--collapse", "equity"
    assert_equal "          $-2,500.00  Equity", balance.read.chomp
  end
end
