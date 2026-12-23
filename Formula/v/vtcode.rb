class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.193.0.crate"
  sha256 "321c6dac8d84b7a129a0c0a609151aebbda270082b7a3e38d7057ab41b59eb10"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "680a5968a4f7a8d87bac80b3976a1d6d444316b2ecd9e7dbc588ad349801fc2d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "787512953d33afb634d0e6476838a7e1aab48c460b04c3a76b2c74eb879b6e00"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "333b468606c6798f425f8f41a27d1279a73d5777bce491f82cef901ff981cce2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ef78a8fccfa166b36716f40b46bb0065a3541c9ba5c1e392cf77b8405b284bf7"
    sha256 cellar: :any,                 arm64_linux:       "e423d782fd6d68e6c5acec6b453bf66b9ee31e240990e01e66f23e9d34721d6a"
    sha256 cellar: :any,                 x86_64_linux:      "787ddbe93ea1d7db5a07c7625095e927a9b50876c3cf3d638f1e6a33d627705b"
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
