class Oxen < Formula
  desc "Data VCS for structured and unstructured machine learning datasets"
  homepage "https://www.oxen.ai/", browsed: "2026-10-12"
  url "https://github.com/Oxen-AI/Oxen/archive/refs/tags/v0.72.1.tar.gz"
  sha256 "366e903e0deab142998b290685f0c848a7248eb8a267b6ff3018d887822cc712"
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
    manifest_sha256 "bb6ff845f467b9d4fbc20ee4e06f16865822885035c7886c82adde51cc103c21"
    sha256 cellar: :any, arm64_golden_gate: "95221aec7612ad8d6d83ec3998c3d5084b7aada59356d9456d5df559ffc30ebe"
    sha256 cellar: :any, arm64_tahoe:       "f21d02c2e6f2591c6fa51c5a40c5b5a45ebee33041502c7e9a9ea9fa3ac2022c"
    sha256 cellar: :any, arm64_sequoia:     "932e92e5e8f0a352b1cc7f54043161a54e7b78d49f73b68a5aa04bf8a1a975cb"
    sha256 cellar: :any, arm64_linux:       "da9d10aed0cfd8f2be2a6d7612801ac6f96601eb7c84ea30b29b66e78dfdbb22"
    sha256 cellar: :any, x86_64_linux:      "4b9c7f6a9a75c5e694ecc8f15637a5a4cba3df8d368cc813ab80b8fc61fd6f49"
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
