class Simdutf < Formula
  desc "Unicode conversion routines, fast"
  homepage "https://simdutf.github.io/simdutf/"
  url "https://github.com/simdutf/simdutf/archive/refs/tags/v9.7.0.tar.gz"
  sha256 "179a607311de0ade5e9b10edb890149052e745e54ce5e35006e83d57306ad713"
  license any_of: ["Apache-2.0", "MIT"]
  compatibility_version 11
  head "https://github.com/simdutf/simdutf.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2330dd84abe01f66158a4ca44ab8e3a8acdea9dbb10ccdd13cde16e167a7999f"
    sha256 cellar: :any, arm64_golden_gate: "2c11c7183be7a20622a70b4110421f50feac9334a1fbe0a11bc90a3db9210982"
    sha256 cellar: :any, arm64_tahoe:       "a644ec66dc2d6e1747b5be9485427805b6a1dd7c42544935dc0e5341914b8249"
    sha256 cellar: :any, arm64_sequoia:     "6d9e42ad6902b5597956891ea54ee5d80f6272dd1de874d4663c3ba3714e3083"
    sha256 cellar: :any, arm64_linux:       "599c1f5595c18442e17e63ac9e8cef6ec738d810b29b5e6b6c1e84ca88d762d9"
    sha256 cellar: :any, x86_64_linux:      "104f43f75dbffb97d74ded2528b27ddfa5202c5b7163bbb2dda6bcb3de545d50"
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
