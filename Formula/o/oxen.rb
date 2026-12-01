class Oxen < Formula
  desc "Data VCS for structured and unstructured machine learning datasets"
  homepage "https://www.oxen.ai/", browsed: "2026-10-12"
  url "https://github.com/Oxen-AI/Oxen/archive/refs/tags/v0.69.0.tar.gz"
  sha256 "1fad231f6204683e517bd44cbc0c9b393ebe35802b4a27324e4460cc1e5fa41b"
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
    manifest_sha256 "d2d1c7ca630762373415a2c6f0b3943467fa848afd2dbdee5063aeec9369d1e2"
    sha256 cellar: :any, arm64_golden_gate: "3bdb19db6b134a8819999eb2e1a0095e36770b8ca2d26c1b25925dbc9ad4aedd"
    sha256 cellar: :any, arm64_tahoe:       "cd4a5ea52548fe389d737892bdfbb45b7f020f2abbed6cde0e29812452009b45"
    sha256 cellar: :any, arm64_sequoia:     "c027e4eb6ec383f1377d6bb4678dc1f6ad0171b28444533b89bea8e126e5d2da"
    sha256 cellar: :any, arm64_linux:       "a0aafbb1ea4d90b27ff79b2808916ee96a225dd35f63c4b8ba537e2fb7e6ad59"
    sha256 cellar: :any, x86_64_linux:      "da56a0f9d15bdf361b24246527ff248719d7217a90d2d5373e77e5fe372524cf"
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
