class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.195.0.crate"
  sha256 "37213cf73b333a4587dafb1fd58a8927a2c0e1c917d3671d10064866d261a633"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "c75a9546228dd8837cbe9799cd829df8cc6eeb74d2ecc424888c7a7e77dc7ffc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c10255058a0af18c227176a97564deb386914165d9fb6d9dcfd2e64e7cb1408a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5dd96e945dd917e8a66a7c488496125eb3e4a020dab1a9882bc0779d0c330a84"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3a3d31f3771af1512389da537e6879c0369b68f42ea1dcfc16eb5d61cbc7960a"
    sha256 cellar: :any,                 arm64_linux:       "8a561badc0653b455d73a6d8caed6d1af185f811b146f44ae3f65637f9aca944"
    sha256 cellar: :any,                 x86_64_linux:      "b75a3d7d1dbc6beea9bbd3cb1c6cc7dac568268b9a5d6b672a1bb770c7e66f1b"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "ripgrep"

  on_linux do
    depends_on "openssl@4" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vtcode --version")

    ENV["OPENAI_API_KEY"] = "test"
    output = shell_output("#{bin}/vtcode models list --provider openai")
    assert_match "OPENAI", output
  end
end
