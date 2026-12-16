class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.191.1.crate"
  sha256 "bda51d6918e90df6ec76b00cf84b17452c930bf1e6524ed83c35795d9c9713bf"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "4ba9fac9b4279596cff66f5c46b505dc3ef1fcce2e8100070193214152bd08cb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a6e874da92d50431feb5cd3bd60ac3514283f83d09111fd820cb5bc90edd4efc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4aee84de7249a46a67f7635eae12afc7c08ad411e494398f513084093fce6d9d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3578bb4306a96be9bad64c547c282cf6b4d0aeca67b9c259e99d0d326a2d45e6"
    sha256 cellar: :any,                 arm64_linux:       "990c626d4175fafeb583adc8aac3db48e5ed4c9e6cc653f6ce1dfbb810527dc0"
    sha256 cellar: :any,                 x86_64_linux:      "4dd797220d4c735e4bb0221207a238ad457c959b07ac5189235cc77606a11392"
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
