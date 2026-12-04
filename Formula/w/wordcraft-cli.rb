class WordcraftCli < Formula
  desc "Headless WordCraft CLI and MCP server to convert, inspect and script documents"
  homepage "https://getartcraft.com/apps/wordcraft"
  url "https://github.com/storytold/wordcraft/archive/refs/tags/v0.20.0.tar.gz"
  sha256 "20c8bfc0590a8eade64ef6162e7c5e6ec3408e588d7238e2217d665f568c7b1b"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/wordcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "81a57dff90a0f37bac0b5824a6337cdedb344ac7ecf5944c3716b732ff91c30b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b200e9a522fd8c89cf9b02f859258c5192d8751c77752019b524f83ae3ee05c1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ada7dd767cbf04a15c6882dd11dfddd23ad865032844b8bc8fb24b9a1a197609"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "986683fa8cf59bf9792e90f528917525a06a94b2de6093602c234754f643705f"
    sha256 cellar: :any,                 arm64_linux:       "6d2b6b5f81f731ee19feffb24930cb954b564733dbc3bdc8b1037dabfe11e2c1"
    sha256 cellar: :any,                 x86_64_linux:      "e3f1bc1ccfa1a33002c8b90184d17528b8a6703ca407563b38a923be72b2a852"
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
