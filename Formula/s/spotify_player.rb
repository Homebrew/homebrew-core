class SpotifyPlayer < Formula
  desc "Command driven spotify player"
  homepage "https://github.com/aome510/spotify-player"
  url "https://github.com/aome510/spotify-player/archive/refs/tags/v0.26.0.tar.gz"
  sha256 "f37eabc15f4de58496eab010939121ab4d9fc81b5f675f2173ca09c5d18eb264"
  license "MIT"
  head "https://github.com/aome510/spotify-player.git", branch: "master"

  bottle do
    manifest_sha256 "7b60046d195aa346e7f294ae53bf61af3254f30fafc53e2a0e5b1107746cf8a9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3972f3a64d0f205e48fdce0150d758b3bbf26a3a00fb88d5e54f2316516cf161"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fe06fc2f241fd0498361daa7b477a83e19af0bfa7a8721a74a187b657b12a8fa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a3a25a9b3ec9cbcab6e7d967a18c005b21d88c09ea13c586c57ad756c9c5c6b5"
    sha256 cellar: :any,                 arm64_linux:       "10ce6bd9035f8383ea28eec38e0d9629ec518d98a49c2d70c4b02e9c742c6661"
    sha256 cellar: :any,                 x86_64_linux:      "0f5549409e2a0a73ebc0b9584ad0f208909b178d7fec6f96c1ac566edaebcf36"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "alsa-lib"
    depends_on "dbus"
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4")

    features = ["image", "notify"]
    system "cargo", "install", *std_cargo_args(path: "spotify_player", features:)
    bin.install "target/release/spotify_player"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/spotify_player --version")

    assert_match "complete -F _spotify_player", shell_output("#{bin}/spotify_player generate bash")

    (testpath/"config/app.toml").write "client_id = 123\n"
    output = shell_output("#{bin}/spotify_player -C #{testpath}/cache -c #{testpath}/config 2>&1", 1)
    assert_match "invalid type: integer `123`, expected a string", output
  end
end
