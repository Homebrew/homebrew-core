class AnicraftCli < Formula
  desc "Headless AniCraft CLI and MCP server to inspect, render and export animations"
  homepage "https://getartcraft.com/apps/anicraft"
  url "https://github.com/storytold/anicraft/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "a0c43156a4ee4b4c2bc541f0dca7e580c78e26ae64680b67a8e44264b3dda448"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/anicraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0ca0efd4a7f8c7fb4b4424a2de72d76e1448a1df544a7e74345a6719092b76b2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b511dfa84ed64ba18889e9a16be523fdd16b8bb5556afc642dcb6b9e904290a1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "15616ffa76c6eb52eddec4d72f6a951981173b096f41ee173ff3d2943c6a8a39"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d9cd46b8974e7699f515ccfe726c3406a2f92a3afd65c27a3a6b8545b1a5e509"
    sha256 cellar: :any,                 arm64_linux:       "4d4a2231c9f0b15137f881f42f204809cac6885b052082ef1344d59a5fbf2520"
    sha256 cellar: :any,                 x86_64_linux:      "7d6c72f523fb254b4bc89a9c4edfd2e16cf4c644921aec7b596289fcd3c57912"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")

    # Shell completions and man pages, generated from the CLI's clap definition by the
    # project's own example.
    system "cargo", "run", "--locked", "--release", "--package", "anicraft-cli",
           "--example", "man-and-completions", "--", buildpath/"cli-docs"
    bash_completion.install "cli-docs/anicraft-cli.bash" => "anicraft-cli"
    zsh_completion.install "cli-docs/_anicraft-cli"
    fish_completion.install "cli-docs/anicraft-cli.fish"
    man1.install Dir["cli-docs/*.1"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/anicraft-cli --version")

    system bin/"anicraft-cli", "new", "--out", "test.anicraft", "--width", "320", "--height", "240"
    system bin/"anicraft-cli", "exec", "test.anicraft", "draw.rect",
           '{"x":40,"y":30,"w":120,"h":80,"fill":"#ff8000"}', "--save", "drawn.anicraft"
    info = JSON.parse(shell_output("#{bin}/anicraft-cli info drawn.anicraft"))
    assert_equal [320, 240], info["stage"].values_at("width", "height")
    assert_equal 1, info["layers"].first["keyframes"].first["elements"]

    system bin/"anicraft-cli", "export", "drawn.anicraft", "--format", "svg", "--out", "out.svg"
    assert_match 'fill="#ff8000"', (testpath/"out.svg").read

    system bin/"anicraft-cli", "render", "drawn.anicraft", "--out", "frame.png"
    png = (testpath/"frame.png").binread
    assert_equal "\x89PNG".b, png[0, 4]
    assert_equal [320, 240], png[16, 8].unpack("NN")
  end
end
