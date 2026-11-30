class BazelDiff < Formula
  desc "Performs Bazel Target Diffing between two revisions in Git"
  homepage "https://github.com/Tinder/bazel-diff/"
  url "https://github.com/Tinder/bazel-diff/archive/refs/tags/v81.1.0.tar.gz"
  sha256 "0e79f25a24263e8391e2e098cb37d7c6a1493d8b62beb40ff35b07d389b51921"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "7efb007b20a609d92b34cfb579ad57509822b657357f88f36bf74cde5d6e3fd3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ab51d8494589174b0818c786b8494cc84c1c3b35baea5c4f0ad244c6a90409ca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1c34bb47665da1fbdf921368bc39d93551c469028f3a9417113f78a2cdd6088e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a865eeac8daeb73ac22575f969fad012c2c9e7d3368b00b502da8dcd2c15ad00"
    sha256 cellar: :any,                 arm64_linux:       "9c81e68ff46bf4930f77785a43383fee2168279d3e2ce59b76a51fc1975042f1"
    sha256 cellar: :any,                 x86_64_linux:      "47c25ef95d20bd78538ae6bff0801237d6d7a531c55cb7fd2715b4dd79be701b"
  end

  depends_on "protobuf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Use our protoc rather than the prebuilt one from `protoc-bin-vendored`
    ENV["PROTOC"] = formula_opt_bin("protobuf")/"protoc"
    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"from.json").write <<~JSON
      {"//app:leaf": "Rule#old~old", "//app:top": "Rule#top~same"}
    JSON
    (testpath/"to.json").write <<~JSON
      {"//app:leaf": "Rule#new~new", "//app:top": "Rule#top~same"}
    JSON

    output = shell_output("#{bin}/bazel-diff get-impacted-targets --startingHashes from.json " \
                          "--finalHashes to.json --workspacePath #{testpath}")
    assert_equal "//app:leaf\n", output
  end
end
