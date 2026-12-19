class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.192.1.crate"
  sha256 "16dd5ae45f836b1b6697e1144a8aa5c294636cf4ef2d369d54d7545a53e13c37"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "03854b85dc80dbd1bb06b706ee5959469a634b02f1676056d5c443508587c47e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6ca769879e56d0cba8ea767c8c460244995853445ab1af46b8f90e331822ef79"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5a9269bf0242ea414370695e3333c2c2e5502b0266a10b0b31b9a70d86ec20e8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9f9797b46f7b591c0e4c403c6bed9daf9cdee9904b9902ad0633d04a941bfcc5"
    sha256 cellar: :any,                 arm64_linux:       "e15bebec77ab41ff0ff7100b1e49538f88d2f7447e92fff2f593e7290d947474"
    sha256 cellar: :any,                 x86_64_linux:      "5cd8d2def208a7a4cd7825a7d2a2b42fda46f1a3c2c02f9025be0b40739c1cf6"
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
