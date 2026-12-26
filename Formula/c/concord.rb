class Concord < Formula
  desc "Terminal user interface client for Discord"
  homepage "https://github.com/chojs23/concord"
  url "https://github.com/chojs23/concord/archive/refs/tags/v2.8.2.tar.gz"
  sha256 "cae8c7cb3c0e427a17127ffdd5868f8e9298e242bee64ccc6f6042af5bc6cdc4"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "91975d6a602b5aee400db76d39aac7111e4b3fce2c7ea911ab25f9afdb27fef2"
    sha256 cellar: :any, arm64_golden_gate: "41427bccfd2e4c03d368403496e4ec384414927ac2bf554f111068b4c9d758e7"
    sha256 cellar: :any, arm64_tahoe:       "032b53003996e5f9538a957642fb15a4285be4028faea7173f7fe963c868da30"
    sha256 cellar: :any, arm64_sequoia:     "c20f829ab820e27ca95ebab1b0381fa7a6fbaf4649f184748dc9fb3f6c7b2fe5"
    sha256 cellar: :any, arm64_linux:       "fc2f4d9d623ab045385fee5fd97af815848dfebef5ef8bff4dc70848dc9300ad"
    sha256 cellar: :any, x86_64_linux:      "292fcdaff8e5b04b62ff13e008f28d086468b58d192d73f68767b03e51e59a61"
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
