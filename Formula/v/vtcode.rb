class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.188.1.crate"
  sha256 "dd4ec2008d9b1b51a8036485dd843368cffa6a60f398d89a2d1eab50350ea330"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "2d57d08e3085e9ea922347ec6612da667fcbe8789a1b380fdce04908fde04e59"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4d1d570d1a09a1eba1e7c74edadb7b67be3b5e14b8f411132e89bcb0f4821747"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "23ff00d70dcdeefbf0a65940e6e893080b57be5d046e7216bbad6c9808dcc962"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fabed2f5d930b6478e0e91ac0e6b449a719068e305eb0d10f49300889014aa9c"
    sha256 cellar: :any,                 arm64_linux:       "7e0c7a34f78d60ad2ebd17fb41f3d42a862dcd79ffd939a177f7b41d82b2c52b"
    sha256 cellar: :any,                 x86_64_linux:      "b6cc41ff9ff6134d8b5673d3f5c90bec6d126bde756f582677751f672d8c5dcd"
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
