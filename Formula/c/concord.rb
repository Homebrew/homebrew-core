class Concord < Formula
  desc "Terminal user interface client for Discord"
  homepage "https://github.com/chojs23/concord"
  url "https://github.com/chojs23/concord/archive/refs/tags/v2.7.4.tar.gz"
  sha256 "db2704b73e56d081f73444dc7e340601b8466740f872cf68c126168fb16119fb"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "1175240e5bd497e45c63d5f0b720c4cec016eb9ad625da7635d54d1df89fef2d"
    sha256 cellar: :any, arm64_golden_gate: "c596d170af9616638aee78732a1b35e8451ab0226be1bdb99faab7d99d4c90ae"
    sha256 cellar: :any, arm64_tahoe:       "1dfee1783cc76d7a264854d67064932ae81c77b67dd5756806d9fe16d271271a"
    sha256 cellar: :any, arm64_sequoia:     "7d0f133387bf5b227a1a59799c0cc8ffcd57a21d1156ac87336c0d543a854609"
    sha256 cellar: :any, arm64_linux:       "9c9d113fb07f048f0601b6e64b6c7f5b34efde5d3719f69ae8aceb8df9cee605"
    sha256 cellar: :any, x86_64_linux:      "3b1ef0e269e5c8b97800b9b4f43d948299bf73e77ef4d252a3f4560c1ab93666"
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
