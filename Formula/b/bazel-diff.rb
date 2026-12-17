class BazelDiff < Formula
  desc "Performs Bazel Target Diffing between two revisions in Git"
  homepage "https://github.com/Tinder/bazel-diff/"
  url "https://github.com/Tinder/bazel-diff/archive/refs/tags/v85.0.0.tar.gz"
  sha256 "4b7c8f5300be3ffa2d8715a1cc2eef77642435146b780be0a48b77257dce8bc1"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "871e9b7763a027990c5fa00ba551714f3ff746c0cfd5736a0cb5a46ee392c419"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f3eab6596ba226e68d75aae0ebf332f650e0438d30e44d9214e8dc0239fa13c1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "585b1512fb96dbd0aa477469f6874e386061da1b71591fd34e68ffb6405b8f3f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5bda660c18a0b3abfe10c5d03034a6a528c02d8184a9b82aabab1ab2f233af16"
    sha256 cellar: :any,                 arm64_linux:       "e6ba4771e283f9e4e45649af767d738dd6dc8cfda3a94b1576f4f7e58477e73e"
    sha256 cellar: :any,                 x86_64_linux:      "e6ae8550fd463f7f1f086a7514664150fb4ff9cb2c0d35b6edeefc69a00e9e2c"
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
