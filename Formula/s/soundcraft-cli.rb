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
    rebuild 1
    manifest_sha256 "2508fc31991a677ffed911ad341dcb27a7827c53aad5256e67ab5730131323f8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "824d88370c852a6a3e64d5b754ebef2037e2922d114ab8b566af64fca35e8ece"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0f1c9cda097b93d119c863527bf8d93d0a708d47dcd0d6653e3c23267d1d6438"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ef9f534a81981aa66912a65d26a5be6dec6ae85504436cdfd254c150d80e33c0"
    sha256 cellar: :any,                 arm64_linux:       "f509b68b651f1dc3fbdd188a9b18c0a67c3db0ba185c9f503db9148c5f5a2dde"
    sha256 cellar: :any,                 x86_64_linux:      "9d704bd055f1dfb61ba1e11e42b64cfe6d03c1dc3ea7637fb19d92299fd3e4ad"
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
