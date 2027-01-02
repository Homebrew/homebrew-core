class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.196.0.crate"
  sha256 "9d8afcbacd1c9e5ce460447659c4187462de43d5c902e1dfb69d8d997a15ded6"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "f7df988da36f6533fcd3c7bc57fb2a89b1601d2a34822adf08c30c3527a9bea6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ada4bacb8eab4b715b9654fcd9850fa3d8a5339ca8fd6cc70cca672a3c9cc7e8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f6b7758037300a5e79f7b393971260c88b0c7122e5f6c2e3c87b01e791e11b69"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5ac08f19770ca7c9f0638f7160f006aa22ae7cd2069b3fd38f9d534b14229cc6"
    sha256 cellar: :any,                 arm64_linux:       "ddd577d950406a97794093f5aeb37ee7fd2ac0c2b1b0e227e99b456fa574efaf"
    sha256 cellar: :any,                 x86_64_linux:      "d7e8d7c38403a0637371d5c90b8400c5c43cf19c5f35fbdd96967dda3c954aa6"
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
