class SoundcraftCli < Formula
  desc "Headless SoundCraft CLI and MCP server to edit, convert and bounce audio"
  homepage "https://getartcraft.com/apps/soundcraft"
  url "https://github.com/storytold/soundcraft/archive/refs/tags/v0.21.0.tar.gz"
  sha256 "cb62f2802ef562a50bab5625a8829d89d36e23852d1d33ed6f4d963448f200ce"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/soundcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "58b16bdfa609348f36846251d2de69e952f4bf3e1dffa7ca0d17267b363974ab"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ac2b2c9d9e40c30941c65330a8cbb3108f721123b6366a1519893a90edbb0074"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d5cc6e7885bfcf20e58ac20690feeee67ba118d66ed5bcef69fe1e03a80747e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "018d48b235dcd88e3c6cc72d2cb28fb867583dfa1ffea57c896413ae5307994c"
    sha256 cellar: :any,                 arm64_linux:       "4bee21bb04842d7491c2578aa99416725894c27d10d681b80387b308539afa36"
    sha256 cellar: :any,                 x86_64_linux:      "b1e76291138ac6200f1178780eba380016dc6dbb8b098ca74a5fd394d4cb2add"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/soundcraft-cli")

    # Shell completions and man pages, generated from the CLI's clap definition by the
    # project's own example.
    system "cargo", "run", "--locked", "--release", "--package", "soundcraft-cli",
           "--example", "man-and-completions", "--", buildpath/"cli-docs"
    bash_completion.install "cli-docs/soundcraft-cli.bash" => "soundcraft-cli"
    zsh_completion.install "cli-docs/_soundcraft-cli"
    fish_completion.install "cli-docs/soundcraft-cli.fish"
    man1.install Dir["cli-docs/*.1"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/soundcraft-cli --version")

    system bin/"soundcraft-cli", "run", "--demo", "--bounce", "demo.wav", "--start", "0", "--end", "0.1"
    info = JSON.parse(shell_output("#{bin}/soundcraft-cli info demo.wav"))
    assert_equal "Wav", info["format"]
    assert_equal 48000, info["sample_rate"]

    system bin/"soundcraft-cli", "convert", "demo.wav", "demo.flac", "--rate", "22050", "--bit-depth", "16"
    info = JSON.parse(shell_output("#{bin}/soundcraft-cli info demo.flac"))
    assert_equal "Flac", info["format"]
    assert_equal "Int16", info["sample_format"]
    assert_equal 22050, info["sample_rate"]
  end
end
