class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.195.3.crate"
  sha256 "23f09326c0d09b06c90b704a125b577981388bfdd9c8262247838299fd8bb18e"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "85f372d50ad426addcd1fd7d893976c6e26846772ba44434d27d60c545f1db2a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cd2490973a5bc3cc5d0de3b365d660cb772194a08a2c537882f32bcd3dbfc6e7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e7c65313239102798a316d394a7f8f7f9521fefc5935afd90640c02ded9a2d01"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "938b34fb68fb44281a20d1b5e1c292dfd26c114598176f1df377feb009b007ae"
    sha256 cellar: :any,                 arm64_linux:       "561cdd1116c68322c7e53033b41555a1a38d55c2a85ac4a3b4299644fcf43e7e"
    sha256 cellar: :any,                 x86_64_linux:      "bdefb6ed32d1f3521c4af3da55d257680e00d193a5428942f61e249e7df518b0"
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
