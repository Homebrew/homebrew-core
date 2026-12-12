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
    manifest_sha256 "e8c44a4f5208af73338ce6041bbafd2c7041185565b8e710d9f286baa017740f"
    sha256 cellar: :any, arm64_golden_gate: "61d6261ea0af44d11f7131f3d789f4630c94f076ac46140c271ff1bdda93bc37"
    sha256 cellar: :any, arm64_tahoe:       "044ca4604fa2fd1ebd534ad2ff6a67ca74210b470db996e6f85ced4bca65756c"
    sha256 cellar: :any, arm64_sequoia:     "d1a0b03e07cbf993f4204d972ddd37e06631cb0ebbf411aa54fab594147887ff"
    sha256 cellar: :any, arm64_linux:       "b218819349e2fd7c121ccd3f652f9a35191f88167e1f15c1b17d28546432224a"
    sha256 cellar: :any, x86_64_linux:      "3642c3f14132f9993178efa74ac898cc7c9d3121090435b5983924f5b1c4b9dd"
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
