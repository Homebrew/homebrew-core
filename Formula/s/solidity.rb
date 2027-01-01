class Solidity < Formula
  desc "Contract-oriented programming language"
  homepage "https://soliditylang.org"
  url "https://github.com/argotorg/solidity/releases/download/v0.9.0/solidity_0.9.0.tar.gz"
  sha256 "88afe9f87369a8c2608bbe558e3193363eb79efa24a66a3283de8501e816aea3"
  license all_of: ["GPL-3.0-or-later", "MIT", "BSD-3-Clause", "Apache-2.0", "CC0-1.0"]
  revision 1
  compatibility_version 1

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7350a8b872ebf579f57c7687751755dbe427c3f212b0645ba79e870da27a29f1"
    sha256 cellar: :any, arm64_golden_gate: "2b87b614ba011648dc04c00daecbefe4e26f742e19a31952b778d55bbad1a497"
    sha256 cellar: :any, arm64_tahoe:       "ac8a2a4ec15eb47231062fde280bcfd50da7f9d568670ac1e49db7d95c2f498c"
    sha256 cellar: :any, arm64_sequoia:     "786294cd1f14f6e4754a058d57fd79eec8ff8a35f8b4a3d3f8b8191a6eb5bb57"
    sha256 cellar: :any, arm64_linux:       "b59cce44e3a242dd611569858323893cd4dc70ff7ed9eba0b66256992447e88a"
    sha256 cellar: :any, x86_64_linux:      "cdb814ea2af646b3f90e3350186e082bf72888ff2de783d638ad29257691a95a"
  end

  depends_on "cmake" => :build
  depends_on "fmt" => :build
  depends_on "nlohmann-json" => :build
  depends_on "range-v3" => :build
  depends_on "boost"
  depends_on "z3"

  conflicts_with "solc-select", because: "both install `solc` binaries"

  deny_network_access!

  def install
    rm_r("deps")

    # Avoid using an older deployment target than our bottle
    inreplace "CMakeLists.txt", "set(CMAKE_OSX_DEPLOYMENT_TARGET ", "# \\0"

    args = %w[
      -DBoost_USE_STATIC_LIBS=OFF
      -DSTRICT_Z3_VERSION=OFF
      -DTESTS=OFF
      -DIGNORE_VENDORED_DEPENDENCIES=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"hello.sol").write <<~SOLIDITY
      // SPDX-License-Identifier: GPL-3.0
      pragma solidity >=0.8.0;
      contract HelloWorld {
        function helloWorld() external pure returns (string memory) {
          return "Hello, World!";
        }
      }
    SOLIDITY

    output = shell_output("#{bin}/solc --bin hello.sol")
    assert_match "hello.sol:HelloWorld", output
    assert_match "Binary:", output
  end
end
