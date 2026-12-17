class CadcraftCli < Formula
  desc "Headless CADCraft CLI and MCP server to inspect, convert and script drawings"
  homepage "https://getartcraft.com/apps/cadcraft"
  url "https://github.com/storytold/cadcraft/archive/refs/tags/v0.22.1.tar.gz"
  sha256 "61c3c71223d1621f3079f83a188490f9fb1f82c6357a3bb83cab5470e9896824"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/cadcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cdb3e97b7bc9dac418b1768922f7ac4562b679cc1875b969332bbc49e11646d5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1d14e0e025cb45a9c2302b0b1ee5eeb1f013d8f226db3ca6295aa5d128bf44a8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e9dea1f0e2297707b35fd57c28c80a73a968b32ca7f89b8f6756248476a1879d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "80bf22ffaa28d243afa8a6f0dffb1103dbe15e18c7d30d48eada15429bcae57a"
    sha256 cellar: :any,                 arm64_linux:       "92a82791455d2b4e8744ef66f393cc8c821e9159d143da5b1b1538f275fcc62d"
    sha256 cellar: :any,                 x86_64_linux:      "6e57a32f58e4b91b4d4af81fe83c5b4563e1fce42723bcd35f84d575c375fde0"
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
