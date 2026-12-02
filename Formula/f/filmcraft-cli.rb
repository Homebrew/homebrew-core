class FilmcraftCli < Formula
  desc "Headless FilmCraft CLI and MCP server to edit, render and export video projects"
  homepage "https://getartcraft.com/apps/filmcraft"
  url "https://github.com/storytold/filmcraft/archive/refs/tags/v0.21.0.tar.gz"
  sha256 "50a3fc695259b3e2d301a239dcdee72d010826ef8f9b650a69fa0c3fade97faa"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/filmcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "39f45e7d31cd5854a723697f9c39d33d33359a096df3aa15db5380dd5c12ec9a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7f9fa5063c6a9b4a950e9130f99e2fcb9ab168d69552e0a55ff1bd32cbeee9e9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f056e64f972d369bc0cf98d11ff299ef1662ae697f4fdc418b01287411bbb607"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7a167df338bdcf81859b5ac2c3bd58a2e59f8aa57857f1ef16fe506c17a055d2"
    sha256 cellar: :any,                 arm64_linux:       "ec7265a30aa2e1225d3e2369db8d7187adcdf660c7d3c1834f92f27dce8cd9a6"
    sha256 cellar: :any,                 x86_64_linux:      "fedcb0c09d8731fa2b52273473ef5dbd0a8df10d479d3140e64d920c134efc07"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/filmcraft-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/filmcraft-cli --version")

    system bin/"filmcraft-cli", "--demo", "exec", "file.newBin", "name=Homebrew Bin", "--save-as", "test.fcproj"
    assert_match "Homebrew Bin", shell_output("#{bin}/filmcraft-cli --project test.fcproj inspect project")

    system bin/"filmcraft-cli", "--demo", "export", "test.wav", "--preset", "Waveform Audio 48 kHz 16-bit",
           "--start", "0", "--end", "0.5"
    audio = JSON.parse(shell_output("#{bin}/filmcraft-cli probe test.wav"))["audio_streams"].first
    assert_equal [48000, 2, 16], [audio["sample_rate"], audio["channels"], audio["bits_per_sample"]]
  end
end
