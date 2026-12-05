class WordcraftCli < Formula
  desc "Headless WordCraft CLI and MCP server to convert, inspect and script documents"
  homepage "https://getartcraft.com/apps/wordcraft"
  url "https://github.com/storytold/wordcraft/archive/refs/tags/v0.20.1.tar.gz"
  sha256 "591acb9da7bda62b7f1027d2489676c7244a677371da760581b861ecf57cc143"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/wordcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "38b634421db8e88de89ac76da5e0cf4ab25e562536b29fc5eaeb8b471b25672e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "72cf083c81358e3d63822cf1e738f5264afe5deeb05b9dc89abeed677d725fd2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a648b6f62aa8c06a587de8a404f38b1331c405cc1489a75428d28c0ebcd084de"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "19865352588f98d8eeb118978e14c9b6c9aff22951765f0048e60879e1883155"
    sha256 cellar: :any,                 arm64_linux:       "adbde5eb35fa6e12017402fae8e6f7573f00a6b2d878b885e175b91a288f7d86"
    sha256 cellar: :any,                 x86_64_linux:      "984f1642ffb763c8cfb699d13611061ac467eb82c7c7a07da21484172da67f19"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/wordcraft-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/wordcraft-cli --version")

    system bin/"wordcraft-cli", "run", "--cmd", 'text.insert={"text":"Hello Homebrew"}',
           "--cmd", 'select.text={"text":"Homebrew"}', "--cmd", "format.bold", "--save", "test.docx"
    block = JSON.parse(shell_output("#{bin}/wordcraft-cli inspect test.docx"))["blocks"].first
    assert_equal "Hello Homebrew", block["text"]
    bold = block["runs"].first
    assert_equal [6, 14], [bold["start"], bold["end"]]
    assert bold.dig("props", "bold")

    system bin/"wordcraft-cli", "convert", "test.docx", "test.pdf"
    assert_equal "%PDF", (testpath/"test.pdf").binread(4)
  end
end
