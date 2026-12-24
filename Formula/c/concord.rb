class Concord < Formula
  desc "Terminal user interface client for Discord"
  homepage "https://github.com/chojs23/concord"
  url "https://github.com/chojs23/concord/archive/refs/tags/v2.8.1.tar.gz"
  sha256 "b60f5bf450bca02d285dcb8c1cf4138741e14bc7d53632c1dc2bb3a547e116ce"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "4cf4f619c1b1a6ad86519afd5f917ef121089ca477c980b7663765c48a937335"
    sha256 cellar: :any, arm64_golden_gate: "91de0677658b641aeb3d75c7ac36dc7dc021afcf5776300f38fbb0102614169d"
    sha256 cellar: :any, arm64_tahoe:       "d8a8dae1d1b589919b0d7ae5b80399239edd02b046b3cf910653ca5bb34b3abb"
    sha256 cellar: :any, arm64_sequoia:     "e9d2ce4e0d34b8050f590c60947717664cd89381a8985a8a6026377d04ec4734"
    sha256 cellar: :any, arm64_linux:       "15102352fb1ececcc9481a7f652dadd96d3fa419ef8b367c31d4d86c0ca6a301"
    sha256 cellar: :any, x86_64_linux:      "d789d28b0fb95d4c2e9589b454c72a0f61e198422a110f5f39e8e929fb70d450"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "opus"

  uses_from_macos "llvm" => :build # for libclang

  on_linux do
    depends_on "alsa-lib"
    depends_on "libva"
    depends_on "pipewire"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # opusic-c bundles libopus and builds it with CMake by default
    inreplace "Cargo.toml", 'package = "opusic-c" }', 'package = "opusic-c", default-features = false }'

    system "cargo", "install", *std_cargo_args
  end

  test do
    ENV["XDG_CONFIG_HOME"] = testpath
    (testpath/"concord").mkpath

    (testpath/"concord/config.toml").write <<~TOML
      [display]
      show_avatars = false

      [voice]
      self_mute = true
    TOML

    (testpath/"concord/keymap.toml").write <<~TOML
      [keymap]
      leader = "space"
      StartComposer = "i"
    TOML

    assert_match "concord config OK", shell_output("#{bin}/concord --check-config")
  end
end
