class Octobuild < Formula
  desc "Compiler cache for Unreal Engine"
  homepage "https://github.com/octobuild/octobuild"
  url "https://github.com/octobuild/octobuild/archive/refs/tags/2.0.1.tar.gz"
  sha256 "14ef737a77ec643ffebb98ac2401e8eec323ec8a587b6f1bc7a1072a67c2b81d"
  license "MIT"
  head "https://github.com/octobuild/octobuild.git", branch: "main"

  bottle do
    manifest_sha256 "93932c11cf494f73a4b26507bd78f261d87c13eea9dbd98a19c20a470cf18f1d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "987bf38ce058b58f5495db88ea42dd62e1b3d0a13d6b2aaf1aac9e863547aa69"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "94c347fed276bf76b1e45896fe4f7e2f748b19bc2c09d07c90f6677221c94fce"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0c12da077a1bc2f78b962ead763c236904e1bf7490b2f0196df8a4f53a15f927"
    sha256 cellar: :any,                 arm64_linux:       "6d97af39dc9c8ab5eaef27ca7c1247e1aec589b2eed3cab6467c2e5d6c2bdc2f"
    sha256 cellar: :any,                 x86_64_linux:      "7c2524b4455086c65159fc217ef2ef139d4ab7e83f7f254886c0695a86ca87ab"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    # `Cargo.lock` file is ignored
    system "cargo", "generate-lockfile"
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?
    system "cargo", "install", *std_cargo_args
  end

  test do
    output = shell_output bin/"xgConsole"
    assert_match "Current configuration", output
    assert_match "cache_limit_mb", output
  end
end
