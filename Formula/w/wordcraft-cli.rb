class WordcraftCli < Formula
  desc "Headless WordCraft CLI and MCP server to convert, inspect and script documents"
  homepage "https://getartcraft.com/apps/wordcraft"
  url "https://github.com/storytold/wordcraft/archive/refs/tags/v0.22.0.tar.gz"
  sha256 "6563f30aaec6217a75fa24cd7bfc0acd34342e018314669985aa91a6d03b8d98"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/wordcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "58d5111f295e5a427a34ea2c7f16a64ffb989426e2bfc61e7d17be2a17d46ef0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "546d64c56604b3d8ac08c2d8952610cafaa240e1073a85d0144853e0479acd98"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "254ad434a6bfa8939ebcf32a4115d62d81a0cd87c226ad80ffbfbbc7c9e2c9de"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "54370ff6cce82470c9afa146357382b9f43161fb9acb493bf471533a8690001f"
    sha256 cellar: :any,                 arm64_linux:       "93726af1cfb2bfb3e4ca02db89fb361a6a627cc6822694044274955a7c7a359a"
    sha256 cellar: :any,                 x86_64_linux:      "2d44c8e876cf902144e4c3f4dbc081376ecc5da2d36d7afaa227c3ba650d7f98"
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
