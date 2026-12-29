class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.195.2.crate"
  sha256 "9225c1fe6e8bb0df830e68fc3307393faa1a28653a3dd4a6c07ab0168f539757"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "e03c42f990fd33333b031303bbec8eb209f77346220d1d36003529b9be0e9cf6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aa5b24bacbc835f54c67000e484fd421fb0caa8ca4ac2a146210ff599ffb6ee8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "688dea9ecad48f6bad8ea9bc98abd20ad482e44e69c39c530527b35682953e69"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "55bb6b42ee23b11193befd1f66d6e3d6438984ecc312d5f6e29eb68c051a9436"
    sha256 cellar: :any,                 arm64_linux:       "da73c9feca12cfa512930b210062d2e183d281b3e513395e0b00724709ef03d1"
    sha256 cellar: :any,                 x86_64_linux:      "76e4e18f3038a8f9def6a8754572bbe1c7887f8bc1f0c14abdd8ef1bc4a00c70"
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
