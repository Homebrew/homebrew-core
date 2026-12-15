class Oxen < Formula
  desc "Data VCS for structured and unstructured machine learning datasets"
  homepage "https://www.oxen.ai/", browsed: "2026-10-12"
  url "https://github.com/Oxen-AI/Oxen/archive/refs/tags/v0.71.0.tar.gz"
  sha256 "0f8349c913e232f3333910e341363756d19eb4cad2a0eb0ed998d829bacac939"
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
    manifest_sha256 "91643f0a97f4d4a2e811f81d8e23f2fc9b63c19a26d234cc0165f62944c3c6cf"
    sha256 cellar: :any, arm64_golden_gate: "a3d904ce3192ec4a63ad0900077939bfcc5d8a16f860a4cb86029d50934c239a"
    sha256 cellar: :any, arm64_tahoe:       "5c76ff0b89614dd4c872f4b901988f426653cf301f48cc7df51c376df28de925"
    sha256 cellar: :any, arm64_sequoia:     "8f06fc183ae872297dafa5b407564d73e0bc7c4a47c7b689ea69aebd633ae326"
    sha256 cellar: :any, arm64_linux:       "f54af24281ddabdd7c1b70e6dc27b2ee307bb185f5eae48384adc111d2f987d6"
    sha256 cellar: :any, x86_64_linux:      "1d96657f22168618a9f7422400f62ecf897bfdefc4de4de68a13d29baea22f08"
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
