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
