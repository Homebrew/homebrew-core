class BazelDiff < Formula
  desc "Performs Bazel Target Diffing between two revisions in Git"
  homepage "https://github.com/Tinder/bazel-diff/"
  url "https://github.com/Tinder/bazel-diff/archive/refs/tags/v83.0.0.tar.gz"
  sha256 "73295a78c6fc85b8a4aa9644132355cb7ac5fb43eb46759d2de53c1a78e8cac6"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "08671687da7208a650107f235a8c9e7394a4c90d017d26d402079d95a193ed44"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ff23566e83f615278c4d36718289790dbd79ed91b8f9ba64e6060378862c081a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b2c7dc9a3c21041e927d48c2c5b2b29d6ece4c42d2120fc1ac9039e0681b87a7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a9d4bef92aa441db8cf440331b2c6ae486fa6e6fd21efd4139376dad8dda885f"
    sha256 cellar: :any,                 arm64_linux:       "dd7d5f97891b3a25e4ef30590def314fe54aff99a6aea0215e61f6784ec593be"
    sha256 cellar: :any,                 x86_64_linux:      "829f663e389f803c005e633fef70fa3bd8d3540a5e74e2fb13869f06336f98a5"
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
