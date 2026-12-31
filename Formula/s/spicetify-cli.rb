class SpicetifyCli < Formula
  desc "Command-line tool to customize Spotify client"
  homepage "https://spicetify.app/"
  url "https://github.com/spicetify/cli/archive/refs/tags/v2.47.0/v2.47.0.tar.gz"
  sha256 "35863369febfcf8bde5f880fecd5c58e8ccb42e9466206e11e25bc65059f3d40"
  license "LGPL-2.1-only"
  head "https://github.com/spicetify/cli.git", branch: "main"

  bottle do
    manifest_sha256 "c4ee097597469d89994c70b1d4999fab60715df9988a38308ca1e8fbdc60dd98"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "879e92929ae29d0471fa21a1f7c1f99628314190e45e9f5d56acbbdf3f8093e3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "879e92929ae29d0471fa21a1f7c1f99628314190e45e9f5d56acbbdf3f8093e3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "879e92929ae29d0471fa21a1f7c1f99628314190e45e9f5d56acbbdf3f8093e3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a48662f56f11e55492071cd67fbb2b5a4b61019d0da683d468e3c037f13fc7ba"
    sha256 cellar: :any,                 x86_64_linux:      "a53d401676be3c052c5b240cc0816f986e715cb47998f3681b265135f24104d4"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pnpm" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
    system "pnpm", "with", "current", "install", "--frozen-lockfile"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}", output: libexec/"spicetify")

    system "pnpm", "--offline", "with", "current", "run", "build:wrapper"

    libexec.install [
      "css-map.json",
      "CustomApps",
      "Extensions",
      "globals.d.ts",
      "jsHelper",
      "Themes",
    ]
    bin.install_symlink libexec/"spicetify"
  end

  test do
    spotify_folder = testpath/"com.spotify.Client"
    pref_file = spotify_folder/"com.spotify.client.plist"
    mkdir_p spotify_folder
    touch pref_file

    path = testpath/".config/spicetify/config-xpui.ini"
    path.write <<~INI
      [Setting]
      spotify_path            = #{spotify_folder}
      current_theme           = SpicetifyDefault
      prefs_path              = #{pref_file}
    INI

    quiet_system bin/"spicetify", "config"
    assert_match version.to_s, shell_output("#{bin}/spicetify -v")

    output = shell_output("#{bin}/spicetify config current_theme")
    assert_match "SpicetifyDefault", output
  end
end
