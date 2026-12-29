class BazelDiff < Formula
  desc "Performs Bazel Target Diffing between two revisions in Git"
  homepage "https://github.com/Tinder/bazel-diff/"
  url "https://github.com/Tinder/bazel-diff/archive/refs/tags/v88.0.0.tar.gz"
  sha256 "e9a139316c2b9eaf29ca1608342232d3882c097642965344ad504c214625eedd"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "637c33ea889e2c6e5b9d2fe079ef96c87b92d6447f26ee272b2f57c93af6ceb7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "11df1888a373c52ff374b603ec54ee84cdf2daf4e5336ab1ac359acc64bc812f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "75b01eb1844db55c08fe4b8ba3b17447cfcf06badb27f1aafb4f458685193363"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "faf62864f038351335beba897e2a4b3451d867d9c0a01c81b8dd6d610230cd01"
    sha256 cellar: :any,                 arm64_linux:       "253c83a3b576e788afa24382c96eb4407ef9e74418a65e76614174d76e9428c7"
    sha256 cellar: :any,                 x86_64_linux:      "659bdc66c01a8222060743f4a9a9e83bb6a8583e95d561e31a3196baf39e48a2"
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
