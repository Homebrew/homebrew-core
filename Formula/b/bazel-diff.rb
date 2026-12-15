class BazelDiff < Formula
  desc "Performs Bazel Target Diffing between two revisions in Git"
  homepage "https://github.com/Tinder/bazel-diff/"
  url "https://github.com/Tinder/bazel-diff/archive/refs/tags/v84.0.0.tar.gz"
  sha256 "26249aa6afd728f4025efaeb5bcf6b4233da630d325194ed9ca3be6fea049948"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "d5d4c8232a567060a27a97a62689d0cc794819a7708659ae2d5b541091a087bd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "21f60a80fad848aa5aaf0f02f5b0656e8481439212c646f9598b99b2eff95d07"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "192b8f052779f64b9022fe7d6679de933b563759cf4a6bd7d36923dfdfbf13fc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "411c57650b7f5d9a8e582d343213c70439360b478790a3d43a9fe4ff0a30cad0"
    sha256 cellar: :any,                 arm64_linux:       "91f3d79d4cd3d6c978f8c4a20dce2d7b2a7f87763068a0c660300f5c0ab606a7"
    sha256 cellar: :any,                 x86_64_linux:      "8578c8bd5d9af46ddea903ba075a5d34f6e4dcdb481c4b5bd521d5fdba0645a7"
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
