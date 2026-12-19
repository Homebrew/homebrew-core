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
    manifest_sha256 "6c399a143c1f74cdf7a4f97d0056f37b2ff7750d21dcaf343e6768a04639470d"
    sha256 cellar: :any, arm64_golden_gate: "41f84bf331a2bc76eeefaf0d8e1ee0115786144b08bb0c1c186d803ae40e15af"
    sha256 cellar: :any, arm64_tahoe:       "8c4f2a220fda73ac9368fc241a5c5ca45fd82813405bb036431930c5f3a1348d"
    sha256 cellar: :any, arm64_sequoia:     "c4ca0f8260b744eb09923a7f9c84188de22ee51d30c1a6a13bcbb70172ca57de"
    sha256 cellar: :any, arm64_linux:       "ad6f6b3857bbd8dcd49f0da287083244cd36eafd60fc7c59283ec64f81bb54d9"
    sha256 cellar: :any, x86_64_linux:      "759492744c9f661dbdd98fc3e65a396ba3c4879059408cd9e2f9f5cee5138d61"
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
