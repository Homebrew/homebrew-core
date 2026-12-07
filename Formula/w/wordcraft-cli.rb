class WordcraftCli < Formula
  desc "Headless WordCraft CLI and MCP server to convert, inspect and script documents"
  homepage "https://getartcraft.com/apps/wordcraft"
  url "https://github.com/storytold/wordcraft/archive/refs/tags/v0.20.2.tar.gz"
  sha256 "c4fd52e7851ebf6f3bd892033ea7fcfda9a2d6b0b10f2061e33110eed93e423c"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/wordcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "32a512a028e45f7cb909168bbace9e4048da9ad0240a7eb16062f645c291c32e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "abd1570b3c1fbbc7852e6c9df0ccf22a9ae506469f4d2c1dfca653312bdc262d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "96a307fcd33064531fbed6b97a93e210f5981dfb057b3977a9a9d4439ea3756e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c732c3394ac285d382aa6beb4f074f97473c45f9b4605c20dffa1ce18d4d6b28"
    sha256 cellar: :any,                 arm64_linux:       "e26fcb34a5b75d4daa5962090453a8774a676cdbb57f67886424af3243c7951c"
    sha256 cellar: :any,                 x86_64_linux:      "2e1c2d817afca14b1e24e61f8e2c5ee4b5b0ba72867388b5e22840edac68e9bd"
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
