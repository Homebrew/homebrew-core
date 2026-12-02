class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.186.0.crate"
  sha256 "7838b086343f791c80c0060353ad78ba51deffba09a3e971e6ce5df7c2da8cf4"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "845d581eb885869741fdf06db29b8b31ca508dbe95b9d24764cd146999060d8b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e4de909d90b621c780cbdd656ff2b3ff975d2f3a79436827b9f9f315eeeb0cf2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "06cfc5f704a07552f04c2901484e3f1da147e44c6b2dd03d67a3e393d975b63d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "52451f5b43cb2c548daa59bf3c81ea9f80ae7704f308b4cf993207c4101b8f7a"
    sha256 cellar: :any,                 arm64_linux:       "dab3fb8722ce8e20ca01d58fc30ed662f9388dcd0941b448d0389e930dc2b308"
    sha256 cellar: :any,                 x86_64_linux:      "f95c12e5c0b1bcea67dda982b02431e0277248a0ede4a9afd12659a44d30da6c"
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
