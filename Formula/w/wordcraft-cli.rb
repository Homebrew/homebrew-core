class WordcraftCli < Formula
  desc "Headless WordCraft CLI and MCP server to convert, inspect and script documents"
  homepage "https://getartcraft.com/apps/wordcraft"
  url "https://github.com/storytold/wordcraft/archive/refs/tags/v0.21.0.tar.gz"
  sha256 "6d7a035b9cee94366cb95ff28b22de73c1cd53304bbfa6a3d65da93f8d378ec8"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/wordcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2405d93377a4827e1bb68c415d5b0fff6a398e37d08f827761f07ada612e31d2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a7b7a5b75b95f369b25903f54bd13a61274bf79aaf518c29e2b8be6b26c0c9b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "63fa0904532e33718ab0f21666067ac1123fc992bad9d3001095d8f6d81c5778"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6b33c89135c7f09d496db01db95de91743d75415be64f95b372ec7393875b8d3"
    sha256 cellar: :any,                 arm64_linux:       "09fd6affdca9783c6659be75432849b9b7a20e6cfcb3db0ca53a4787971b35f6"
    sha256 cellar: :any,                 x86_64_linux:      "cffd79b5c339307eb4838c2740b6dc3d03151f968acc10c1c169a2ffb6e432a0"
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
