class Highs < Formula
  desc "Linear optimization software"
  homepage "https://www.maths.ed.ac.uk/hall/HiGHS/"
  url "https://github.com/ERGO-Code/HiGHS/releases/download/v1.16.1/source-archive.tar.gz"
  sha256 "af0596e5f0839b3bb183fa55c7bf21c7cee5bcc2ae054d17a593c3ee2c838609"
  license "MIT"
  compatibility_version 6

  # Upstream appears to use GitHub releases to indicate that a version is
  # released (and some tagged versions don't end up as a release), so it's
  # necessary to check release versions instead of tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "caf9d96742c55168119c4898f59974cce0ec669174e1890a199d2ee5252b62ed"
    sha256 cellar: :any, arm64_golden_gate: "b320ad6293347ad5e08788562d808e5c56adb634607d3805441cd5ed8b35e59b"
    sha256 cellar: :any, arm64_tahoe:       "31257eb53f9ac8f623d94d98d82de4dcf1955360b31fea5c1f350ae2c29618a7"
    sha256 cellar: :any, arm64_sequoia:     "a0f51b9bfa2c5a40efe14955b4e4f70a3f37f88dba3a7c3190274c8e134e19ea"
    sha256 cellar: :any, arm64_linux:       "8f076b3245333d3b49f943e89c93aa7375c99f8798a4334a68550911ac58a642"
    sha256 cellar: :any, x86_64_linux:      "e4f08f574323f3fd7941795488516dc0130ff4b8249d53a35c801977fd582afe"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "check", "examples"
  end

  test do
    output = shell_output("#{bin}/highs #{pkgshare}/check/instances/test.mps")
    assert_match "Optimal", output

    cp pkgshare/"examples/call_highs_from_cpp.cpp", testpath/"test.cpp"
    system ENV.cxx, "-std=c++11", "test.cpp", "-I#{include}/highs", "-L#{lib}", "-lhighs", "-o", "test"
    assert_match "Optimal", shell_output("./test")
  end
end
