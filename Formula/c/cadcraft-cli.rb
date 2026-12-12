class CadcraftCli < Formula
  desc "Headless CADCraft CLI and MCP server to inspect, convert and script drawings"
  homepage "https://getartcraft.com/apps/cadcraft"
  url "https://github.com/storytold/cadcraft/archive/refs/tags/v0.21.0.tar.gz"
  sha256 "e498ea16f8ff5dafe5cd34535aa4e0f36480b0ef909cd4535e21a2c08c8959b2"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/cadcraft.git", branch: "main"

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
    system "cargo", "install", *std_cargo_args(path: "apps/cadcraft-cli")

    # Shell completions and man pages, generated from the CLI's clap definition by the
    # project's own example, as its Linux packages do.
    system "cargo", "run", "--locked", "--release", "--package", "cadcraft-cli",
           "--example", "man-and-completions", "--", buildpath/"cli-docs"
    bash_completion.install "cli-docs/cadcraft-cli.bash" => "cadcraft-cli"
    zsh_completion.install "cli-docs/_cadcraft-cli"
    fish_completion.install "cli-docs/cadcraft-cli.fish"
    man1.install Dir["cli-docs/*.1"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cadcraft-cli --version")

    system bin/"cadcraft-cli", "run", "--metric", "--script", "LINE\n0,0\n100,50\n\n", "--save", "test.dxf"
    system bin/"cadcraft-cli", "convert", "test.dxf", "test.dwg"
    info = JSON.parse(shell_output("#{bin}/cadcraft-cli info test.dwg --compact"))
    assert_equal 1, info["counts"]["Line"]
    assert_equal [[0.0, 0.0], [100.0, 50.0]], info["extents"]

    system bin/"cadcraft-cli", "convert", "test.dxf", "test.pdf"
    assert_equal "%PDF", (testpath/"test.pdf").binread(4)
  end
end
