class DeckcraftCli < Formula
  desc "Headless DeckCraft CLI and MCP server to convert and script presentations"
  homepage "https://getartcraft.com/apps/deckcraft"
  url "https://github.com/storytold/deckcraft/archive/refs/tags/v0.20.0.tar.gz"
  sha256 "3eeca5e71c3ee75d050a4e6f9017921bcb59e1a643c775eabc7e33b3b54f2436"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/deckcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/deckcraft-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/deckcraft-cli --version")

    system bin/"deckcraft-cli", "run", "--cmd", 'slide.new={"title":"Hello Homebrew"}', "--save", "test.pptx"
    titles = JSON.parse(shell_output("#{bin}/deckcraft-cli info test.pptx"))["slides"].map { |s| s["title"] }
    assert_includes titles, "Hello Homebrew"

    system bin/"deckcraft-cli", "convert", "test.pptx", "test.pdf"
    assert_equal "%PDF", (testpath/"test.pdf").binread(4)
  end
end
