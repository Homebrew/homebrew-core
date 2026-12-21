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
