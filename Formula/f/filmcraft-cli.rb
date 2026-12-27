class FilmcraftCli < Formula
  desc "Headless FilmCraft CLI and MCP server to edit, render and export video projects"
  homepage "https://getartcraft.com/apps/filmcraft"
  url "https://github.com/storytold/filmcraft/archive/refs/tags/v0.21.1.tar.gz"
  sha256 "508a630e70b96e7d187146eab0dce41887bd81262193b9bf2aba070f1e504101"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/filmcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "af45a1fa9e409b51b03c230be57979a8ede1a7b4e57f4aaf242953bc40e0fb09"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6c4c15e489930311ddbd3e36d2e1b9809a9ba4f21df3b919cff65027c1f6c737"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9dfcc4d3cfa226154348e074c459481cf90eed2b88cfe55b5799aa15abb471f9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "88a97f8e57dbe2b4891a9776ace57b6b09adc5d5b7fc7532cbf5133a08156311"
    sha256 cellar: :any,                 arm64_linux:       "edd56b15aa76a970b50db0a32dca826cc09c5e6bea9ca9e568662e2bf21bf373"
    sha256 cellar: :any,                 x86_64_linux:      "833997798957f69eb6fbee47740da0dc8aa347750a700a7901bbed1f7f936235"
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
