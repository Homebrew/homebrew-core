class Oxen < Formula
  desc "Data VCS for structured and unstructured machine learning datasets"
  homepage "https://www.oxen.ai/", browsed: "2026-10-12"
  url "https://github.com/Oxen-AI/Oxen/archive/refs/tags/v0.72.0.tar.gz"
  sha256 "680280efa64adf2d6acc5f6fe4571f68d6b44b7dd2f2b13b488111c38d1d3798"
  license "Apache-2.0"
  head "https://github.com/Oxen-AI/Oxen.git", branch: "main"

  # The upstream repository contains tags that are not releases.
  # Limit the regex to only match version numbers.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "f09327b9b4dfd91756b696848461117f07a9399573afec2d753a2848543c48ae"
    sha256 cellar: :any, arm64_golden_gate: "2460a79ea8ddfe8e03ac9e43d1725108183e233f9d10338cd3e4a79fe92f5be8"
    sha256 cellar: :any, arm64_tahoe:       "20328de3df0a9715e4478b42a1a05210c5a3409438dde1ef05dc0fae448ad8de"
    sha256 cellar: :any, arm64_sequoia:     "4ea3356af843da9a36833db2c27c04250b349a328a7b2311b9527eb8911feaac"
    sha256 cellar: :any, arm64_linux:       "2aa77ea2572ce11983ac8cf7ee584d922cb94454fb745cb3e50fbc49d639b797"
    sha256 cellar: :any, x86_64_linux:      "98bc5c2393a8f13ded7cb8de2d058a8dd8ad91850ad56f70a301c990d6b98a31"
  end

  depends_on "cmake" => :build # for libz-ng-sys
  depends_on "rust" => :build
  depends_on "rocksdb"

  uses_from_macos "llvm" => :build # for libclang

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["ROCKSDB_LIB_DIR"] = formula_opt_lib("rocksdb")
    system "cargo", "install", *std_cargo_args(path: "crates/oxen-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oxen --version")

    system bin/"oxen", "init"
    assert_match "default_host = \"hub.oxen.ai\"", (testpath/".config/oxen/auth_config.toml").read
  end
end
