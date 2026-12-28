class Simdutf < Formula
  desc "Unicode conversion routines, fast"
  homepage "https://simdutf.github.io/simdutf/"
  url "https://github.com/simdutf/simdutf/archive/refs/tags/v9.6.0.tar.gz"
  sha256 "ed3d1a58a617bd377ee146bc55aed914cd87c6cecfffa2304ba34717199ca276"
  license any_of: ["Apache-2.0", "MIT"]
  compatibility_version 10
  head "https://github.com/simdutf/simdutf.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "17dc984d39fc0025b48f2e8d45e92ebef55307e69bd02349f5a1e91e2079c97c"
    sha256 cellar: :any, arm64_golden_gate: "bdc54f5a20b97d526eefcb63ec0a16ecf108b7dcb5c5fcbf008b599fd7d2c934"
    sha256 cellar: :any, arm64_tahoe:       "1807bddde7fd61df6ca2df0323d9d518fb419316d737fa45ccf98e6cde4cfbd1"
    sha256 cellar: :any, arm64_sequoia:     "82531503fca193a279da5d4b950f5a3a2e2bbcf9a1e970c0f16cb96479fa4b50"
    sha256 cellar: :any, arm64_linux:       "05257518aabcd3646a3e5e4cdb9bb5108737c7780cd53f5c860605e485676e70"
    sha256 cellar: :any, x86_64_linux:      "57a287447adb0526f30be029ce1a80e0c9bdadc541c519a32e296caaf490e927"
  end

  depends_on "aklomp-base64" => :build
  depends_on "cmake" => :build
  depends_on "icu4c@79"

  uses_from_macos "python" => :build

  deny_network_access!

  def install
    # C++20 is needed by `node`
    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON
      -DCPM_LOCAL_PACKAGES_ONLY=ON
      -DPython3_EXECUTABLE=#{which("python3")}
      -DSIMDUTF_BENCHMARKS=ON
      -DSIMDUTF_CXX_STANDARD=20
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    bin.install "build/benchmarks/benchmark" => "sutf-benchmark"
  end

  test do
    system bin/"sutf-benchmark", "--random-utf8", "10240", "-I", "100"
  end
end
