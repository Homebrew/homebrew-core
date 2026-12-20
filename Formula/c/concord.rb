class Concord < Formula
  desc "Terminal user interface client for Discord"
  homepage "https://github.com/chojs23/concord"
  url "https://github.com/chojs23/concord/archive/refs/tags/v2.8.0.tar.gz"
  sha256 "c9636dcfb8b6d1bad43ef3b24442fcd1d8d2ce39a2cb9cad49ac2a98b0da6816"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "efef6d00651833edc80c23db58decb8d0170ebbc85616151a07449a9ecfd690a"
    sha256 cellar: :any, arm64_golden_gate: "0a5744ce2984160f9560471aa19571d51555f71589ff778861c25d385f395093"
    sha256 cellar: :any, arm64_tahoe:       "64eb31c58aa88d65396d301f4572c3a3ef9931ea101b1c377296c717b4476c50"
    sha256 cellar: :any, arm64_sequoia:     "260fac8c51994c133a97adae1d17db4889d4d1c2e7b8a8fc4fde975fca6f1423"
    sha256 cellar: :any, arm64_linux:       "041059b604cec43b4f19e87e0eef70e9455b3ddeb4c0ca4de291bf3e0cc44fdf"
    sha256 cellar: :any, x86_64_linux:      "d04fa9adf6261cd060b901a615b4f0d30513a8263f5212eeaae2873fb8f60d51"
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
