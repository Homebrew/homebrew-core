class BazelDiff < Formula
  desc "Performs Bazel Target Diffing between two revisions in Git"
  homepage "https://github.com/Tinder/bazel-diff/"
  url "https://github.com/Tinder/bazel-diff/archive/refs/tags/v87.0.0.tar.gz"
  sha256 "b1e4d22002be0a5f166b76e68ce3a25681fa9d77bcac9e993c786409d3b9068f"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "91e3672346b56517640cb052a043a0944950626d0c1d255765efef1f44658937"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8af449666ece25be3524b7e5f8f0428f1d427ed03b99ea09a66a3813b6f198f5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bbf08908631f6a9c176bd9779e52f5587835943db94a35d7b1bcef191caf45e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2c38ea6711db8ae8723608ea6835efc9644de8b64f5ba25f7f67415e776ec6f5"
    sha256 cellar: :any,                 arm64_linux:       "c22d17919357d8d4b27cb3c635eb5bc1917ca951cdd571eabbd00b68bc3c8b60"
    sha256 cellar: :any,                 x86_64_linux:      "29a7cff057f72abb344cfbb35852933438270cf9e02c1bff402ea5de004fd730"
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
