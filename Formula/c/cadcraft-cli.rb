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

  bottle do
    manifest_sha256 "9a0a2daf40d41bd0c72c5dfdd16fa8e17b260a76137c5a5f95839a42f18bea8d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f9d8baf1d6070e371bab75a52b5a2e3af464edbc0a2eba5e9c8560adaa517a42"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "002913a8985f766a61a93ae6f9f5c3d883c1641520e673c84ce77b33bad143f0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5f528fb988d228b4e9f84ef3f630f175b5617c97df21d73468ebd6d6be2fc29c"
    sha256 cellar: :any,                 arm64_linux:       "10a28d4ca65c2a0ba659cea3b3fa745048d3d40d6137ddddefcd829d1cc1c77e"
    sha256 cellar: :any,                 x86_64_linux:      "7a8884d3a4f851b56b5a3f71ca553b2e4f3604ee83f10529fb5553d1b688f0b7"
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
