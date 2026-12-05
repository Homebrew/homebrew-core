class BazelDiff < Formula
  desc "Performs Bazel Target Diffing between two revisions in Git"
  homepage "https://github.com/Tinder/bazel-diff/"
  url "https://github.com/Tinder/bazel-diff/archive/refs/tags/v82.0.0.tar.gz"
  sha256 "cf19936a321ea4461d164c09d0f0adb0eebfd0d4138cf44c4c3af5916ffe30b3"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "fac9fe0259b1068fb40f8ffe6ac5a557532adc031572d1a6ec33d427c786e6a0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1218c3f095c0ec4d6c60d24a8391b67736b18c986d5bb71ecc4f59c5a94e750a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "29417839cd34b8ca51204b010c1ea8c9fe11fad69236617b22b67bbb5bb370a6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "33fabf62adf226da6f723c3efdb2c23a641cfaeab67de836d388343017f7c0fc"
    sha256 cellar: :any,                 arm64_linux:       "551c11a2b267cb480a5d680a787956546e129ad3dd88fc30e5fe7e1f3025399a"
    sha256 cellar: :any,                 x86_64_linux:      "b05e898031fcca3a726303bb3d1b24703a22c3dbfa74ad5173814eae9e4ca374"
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
