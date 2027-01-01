class Prjtrellis < Formula
  desc "Documenting the Lattice ECP5 bit-stream format"
  homepage "https://github.com/YosysHQ/prjtrellis"
  url "https://github.com/YosysHQ/prjtrellis/archive/refs/tags/1.4.tar.gz"
  sha256 "46fe9d98676953e0cccf1d6332755d217a0861e420f1a12dabfda74d81ccc147"
  license all_of: ["ISC", "MIT"]
  revision 11

  bottle do
    manifest_sha256 "a903b1f6444aa73a39baad6fb57ba39382dd4f913abc0e852e8dbef9a901af0b"
    sha256 cellar: :any, arm64_golden_gate: "974c66a87e6a5fba1107f82b07a6658ff0f5dd7cec6d0463ab8eff0d105ef2b6"
    sha256 cellar: :any, arm64_tahoe:       "5fec6e8cac7f92ccc50e62d578b87f332e5dceab1403db2a0f09e6f2700f41b6"
    sha256 cellar: :any, arm64_sequoia:     "2b5af516e896d3083637fae1b10450075e64a382cc0bab2fa42d5da5172c3535"
    sha256 cellar: :any, arm64_linux:       "5c4f5209381b72cce14751cfaf09a06ed31ac368e4d2c072a6bb20b462cb9fee"
    sha256 cellar: :any, x86_64_linux:      "bd44c07ee229be13e090e41d5efa512ed486948eb56fc0cb4a543968c14bc20c"
  end

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "python@3.15"

  resource "prjtrellis-db" do
    url "https://github.com/YosysHQ/prjtrellis/releases/download/1.4/prjtrellis-db-1.4.zip"
    sha256 "4f8a8a5344f85c628fb3ba3862476058c80bcb8ffb3604c5cca84fede11ff9f0"

    livecheck do
      formula :parent
    end
  end

  resource "homeebrew-ecp-config", :test do
    url "https://www.trabucayre.com/blink.config"
    sha256 "394d71ba416517cceee5135b853dd1e94f99b07d5e9a809760618fa820d32619"
  end

  # Fix build with Boost 1.89.0
  patch do
    url "https://github.com/YosysHQ/prjtrellis/commit/e821bcbecdc997d71766836a200e16b27535a835.patch?full_index=1"
    sha256 "22a47fb89f4ed1b501823be12b5ea18bf03cae5f8749cd63fbe6972d8e69d764"
    type :backport
    resolves "https://github.com/YosysHQ/prjtrellis/issues/251"
  end

  allow_network_access! :test

  def install
    (buildpath/"database").install resource("prjtrellis-db")

    system "cmake", "-S", "libtrellis", "-B", "libtrellis",
                    "-DCURRENT_GIT_VERSION=#{version}", *std_cmake_args
    system "cmake", "--build", "libtrellis"
    system "cmake", "--install", "libtrellis"
  end

  test do
    testpath.install resource("homeebrew-ecp-config")

    system bin/"ecppack", testpath/"blink.config", testpath/"blink.bit"
    assert_path_exists testpath/"blink.bit"

    system bin/"ecpunpack", testpath/"blink.bit", testpath/"foo.config"
    assert_path_exists testpath/"foo.config"

    system bin/"ecppll", "-i", "12", "-o", "24", "-f", "pll.v"
    assert_path_exists testpath/"pll.v"

    system bin/"ecpbram", "-g", "ram.hex", "-w", "16", "-d", "512"
    assert_path_exists testpath/"ram.hex"
  end
end
