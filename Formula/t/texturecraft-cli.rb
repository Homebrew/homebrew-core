class TexturecraftCli < Formula
  desc "Headless TextureCraft CLI and MCP server to build, bake and export textures"
  homepage "https://getartcraft.com/apps/texturecraft"
  url "https://github.com/storytold/texturecraft/archive/refs/tags/v0.7.3.tar.gz"
  sha256 "22363b2e05e9cf554e0dfdcdf63d2fdc945c084b681526ea93a6d2594b056570"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/texturecraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c214698d24d299081580d16c5029906ce3d2d34e754401ac69449603d3443826"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "167ca926d027a82915a8cdfad8bd9a053206f0ad3de4b5e483fbefae0f9341d3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "79456c701ae7797e75be08939d0991ed6ba3b248990ead2e1221d94c02afb958"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "02dad8ae5ee67b5d967ef8a517f75bf73034b200dc7eec13d5867c65241d2b68"
    sha256 cellar: :any,                 arm64_linux:       "e1e4466420ccd2ff1939f1cae7d9ffb7654243ce0eb2a8a43019b27e9cd0371b"
    sha256 cellar: :any,                 x86_64_linux:      "942a70c2aab4ca19d07b8d3d583b02f843357100179af9e7483ab9dc8e71c4d3"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/texturecraft-cli")

    # Shell completions and man pages, generated from the CLI's clap definition by the
    # project's own example.
    system "cargo", "run", "--locked", "--release", "--package", "texturecraft-cli",
           "--example", "man-and-completions", "--", buildpath/"cli-docs"
    bash_completion.install "cli-docs/texturecraft-cli.bash" => "texturecraft-cli"
    zsh_completion.install "cli-docs/_texturecraft-cli"
    fish_completion.install "cli-docs/texturecraft-cli.fish"
    man1.install Dir["cli-docs/*.1"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/texturecraft-cli --version")

    system bin/"texturecraft-cli", "new", "builtin:cube", "test.tcraft", "--resolution", "256", "--no-prefs"
    info = JSON.parse(shell_output("#{bin}/texturecraft-cli info test.tcraft --no-prefs"))
    assert_equal ["Cube"], info["mesh"]["materials"]
    assert_equal 256, info["textureSets"].first["blockResolution"]

    system bin/"texturecraft-cli", "export", "test.tcraft", "out", "--format", "png", "--no-prefs"
    png = (testpath/"out/cube_Cube_baseColor.png").binread
    assert_equal "\x89PNG".b, png[0, 4]
    assert_equal [256, 256], png[16, 8].unpack("NN")
  end
end
