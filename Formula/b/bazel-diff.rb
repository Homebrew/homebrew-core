class BazelDiff < Formula
  desc "Performs Bazel Target Diffing between two revisions in Git"
  homepage "https://github.com/Tinder/bazel-diff/"
  url "https://github.com/Tinder/bazel-diff/archive/refs/tags/v86.0.0.tar.gz"
  sha256 "417c16009e567eced5ae5754b3cc8ecfb244eab718111d2fec630078cfae24eb"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "275713adc622d37ef98eb10cd06615dd366356d7270754fe17a97c20ff916c5a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "73c2f7eb95abf8ed934b5c7779811296c71e843fea1ad6c7a5fcfa4e1bf043a7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "66455aca591fca94de4517e6dfe36e4d0054320c66590baf6af9d51b6797a5e3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "774117b9bfc04632482f3a98108d6550494d42593e37b973de54995b40d276a8"
    sha256 cellar: :any,                 arm64_linux:       "4742e0766aacbf46400e44ef498c4794ba684b8300631b2ff85f8b87dd93e571"
    sha256 cellar: :any,                 x86_64_linux:      "a5978d8105e84795504eb1215101f2ef2c6d7f5526ede76e143abf1bb7dff473"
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
