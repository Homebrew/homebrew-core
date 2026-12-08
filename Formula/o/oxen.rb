class Oxen < Formula
  desc "Data VCS for structured and unstructured machine learning datasets"
  homepage "https://www.oxen.ai/", browsed: "2026-10-12"
  url "https://github.com/Oxen-AI/Oxen/archive/refs/tags/v0.70.2.tar.gz"
  sha256 "2eb138b4fba720803dd617712372b4858fb70849e65b4a5c12a33754d5c993a8"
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
    manifest_sha256 "0287a0c57db9ff32160e94b0011adfc0f7ba5b44041b6eec31fa0966620168e5"
    sha256 cellar: :any, arm64_golden_gate: "146db79828cc60c2ce859698f7cbf7b3ee2a3d4d3041bbc4f2443f8adcc734a9"
    sha256 cellar: :any, arm64_tahoe:       "e86853b83a75071c39040b923864d0a38d0e1b16458533fee2324ccffcb7e146"
    sha256 cellar: :any, arm64_sequoia:     "a89735c3bdea7f56060d2a7fe634c6c3d635927935a57b93fea13d2786a01f78"
    sha256 cellar: :any, arm64_linux:       "e1135815190c376b6bea7efe271fdf7e33ec5a9d4edf602c36f225927044b007"
    sha256 cellar: :any, x86_64_linux:      "cc8824478771e0d23a4f302c53a249bd37cde1ed607b0ab2f4e30bcb3a0fa137"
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
