class Oxen < Formula
  desc "Data VCS for structured and unstructured machine learning datasets"
  homepage "https://www.oxen.ai/", browsed: "2026-10-12"
  url "https://github.com/Oxen-AI/Oxen/archive/refs/tags/v0.70.1.tar.gz"
  sha256 "e948d5b7680fa1c0b813ca6fc0993479f72076a44c1c78f53976bdd46fada166"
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
    manifest_sha256 "3b91f80f4a04ed59639c65eb59679c9d8851f9f0e72d6f8ca469e46744645c7a"
    sha256 cellar: :any, arm64_golden_gate: "64dfddf8f6eeddebea50117344d7851fd0457f8eea4ae37df5d32977a25b8d41"
    sha256 cellar: :any, arm64_tahoe:       "5bcfd2a45871e7efddf5818146a6968a14d28a4a6e85184d990bafe0d8944e7b"
    sha256 cellar: :any, arm64_sequoia:     "db821e6c2a195e242ab9afdb3aca9687f21e28cc6a732df9a7345198ff0587eb"
    sha256 cellar: :any, arm64_linux:       "20450340d73b8219f60edc7658c162d2323251c10dcdbedeb747ee2a3e7410c6"
    sha256 cellar: :any, x86_64_linux:      "5c7dd795f36a795f8c453feadf5f1a8354e3c81463ba72e317dbce9125f1985e"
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
