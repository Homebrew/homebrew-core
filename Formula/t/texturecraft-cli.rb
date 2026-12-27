class TexturecraftCli < Formula
  desc "Headless TextureCraft CLI and MCP server to build, bake and export textures"
  homepage "https://getartcraft.com/apps/texturecraft"
  url "https://github.com/storytold/texturecraft/archive/refs/tags/v0.7.4.tar.gz"
  sha256 "69031c962bbae181a23007a9bb4e37d59a944dd3f224434f6f4f90729082d054"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/texturecraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "365fda2b17133147bed0e0f503ac4c46049d0393eca50b6af5f299ab364d8036"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b66726deef231f4a69f0a18ed735d46d9f7097737a50d673549f285b25155e5f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f126a9b4a2851091dde047823e0b1bf3bdbabd3a1e7612a685f4803bfc13d3a3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "59fe40a1fd0b8d40fd2231f0f7144c503260879f4540e4153f12a99dac1be442"
    sha256 cellar: :any,                 arm64_linux:       "e00d515f2f417534545e76904b1950ba090e334b6d6524bb1f82eb90773ae5af"
    sha256 cellar: :any,                 x86_64_linux:      "b91a4f0cea10caf93323ea908383664e60995597bc7908b27e43a80e0b911950"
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
