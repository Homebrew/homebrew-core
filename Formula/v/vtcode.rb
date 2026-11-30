class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.185.5.crate"
  sha256 "063f687a31b6eba2758e157c0f0cbecf9f314a55e035cdfdf4d10f9ce0950c5a"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "de90c64b336cb0487dd191a09aa291a4e0d34fcdd7e98321644ce6b09a3aafb4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f8de7358a69e412e27924c75b943843f89be548bcee49fdffe40d787a5687f2c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2f47d4d711dd067400054c15cb274408270a79d06511882d905b63bf554cff65"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b4206379fc6abc0abc5e1ec0361ab620503eeb2704274adb4b8b4d627d40cc0a"
    sha256 cellar: :any,                 arm64_linux:       "bfb4bf20eca6ba653e372df2b23f817645fffbf4b4dbbfd50391f9d6a98f2d12"
    sha256 cellar: :any,                 x86_64_linux:      "7f81dff70e9a0773bc72bf4c762a2c5f51042cf7524eb04fcaab3dc010f83136"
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
