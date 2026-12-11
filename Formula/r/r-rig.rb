class RRig < Formula
  desc "R Installation Manager"
  homepage "https://github.com/r-lib/rig"
  url "https://github.com/r-lib/rig/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "4b9b035e118b7dacda29553278a75e42184e0646570f9798505d66cfbf07f7c2"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "fed19ebdd038ee943f96aaac3958b6281ec24bc277764c0e6e0762f6508d32a7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "930e63fcb6daaeb0c0737b4872bb980f1ce4d24ae0643f441babc0d02e81e1de"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "00d7873e7fe117e0851062d991c1431cc51da993d135258c504cacfdc2c9d761"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8a547dd661605d52f41651e9da9fff524465d0f8680da7056203508b23d5920b"
    sha256 cellar: :any,                 arm64_linux:       "c6856624e03c1e9bdb9056c3bbe66e741eb72a48b5b52bb6ea7db2f6916a675b"
    sha256 cellar: :any,                 x86_64_linux:      "afc9a23e7bbf9928d5b76e4f1610abc1e00dbdb46a9ab4bf19b1eb100401515c"
  end

  depends_on "rust" => :build

  conflicts_with "rig", because: "both install `rig` binary"

  # `build.rs` script for `rig` crate has a complicated logic for downloading resources at build-time
  # See https://github.com/r-lib/rig/blob/main/src/repos/allpackages_embed/generate.rs for more details
  # Allowing network access during `:build` phase to reduce maintenance burden for `:fetch` phase
  allow_network_access! :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rig --version")
    output = shell_output("#{bin}/rig default 2>&1", 1)
    assert_match "No default R version is set", output
  end
end
