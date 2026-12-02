class Oxen < Formula
  desc "Data VCS for structured and unstructured machine learning datasets"
  homepage "https://www.oxen.ai/", browsed: "2026-10-12"
  url "https://github.com/Oxen-AI/Oxen/archive/refs/tags/v0.70.0.tar.gz"
  sha256 "4ee3545c5b5999ff2129424c2b2c0e03544eadf530d4c29e412e9f1e64bc044f"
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
    manifest_sha256 "16c08b120860fa00e10d7ebc35551c67e079f3d56ae3c58d8d698c1493fc59c3"
    sha256 cellar: :any, arm64_golden_gate: "f066939336494177856c10d48c562d33c509a5ca0b197d4883002156faf6e55b"
    sha256 cellar: :any, arm64_tahoe:       "96ba78171eaf44dec815d52b8c6310706094d3a12d3c71665b7dc451a6c19a07"
    sha256 cellar: :any, arm64_sequoia:     "990288a2c877f2b5d943e74e4b72f8f9b8a1674f1016949429b781f6f5846d56"
    sha256 cellar: :any, arm64_linux:       "b38482ad881e4c0c81d4d39cb529c2ee33c860019ee449af6b56f86cf1966c2b"
    sha256 cellar: :any, x86_64_linux:      "087f69e15a4ee0276e6e4b9cabaa96ad481c2bb308e471579400eb52a697de96"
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
