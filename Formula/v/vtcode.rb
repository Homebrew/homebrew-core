class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.187.0.crate"
  sha256 "a0b9ba8680fea8e69063cd1e1fcd322b77036e91a29d6516e40c3c6fe361f8a9"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "a2c352e68c34a1660101f514468c0449f1f43e8db65393aff110f348c2925435"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0f9a6118931051441d3837936b3ac93957e477fda99d350be2ff2491c36b91e2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cc2962a4626a9038c979bc119f640489f5bccee40945ea868ac52bf0eed60d3e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5799d1b4998a763beb1893ed9b3c5f0d2551bd7cc91c19daec477d6f57f1ca83"
    sha256 cellar: :any,                 arm64_linux:       "ffac2c7f16f1b6bc5b6fc217cc556f088d471c2d1b706ad0d15788556039f555"
    sha256 cellar: :any,                 x86_64_linux:      "69e12ffebe76dbd5b60ae69c563a01648c05cff7b3e37ea5347ee032adfd1d2d"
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
