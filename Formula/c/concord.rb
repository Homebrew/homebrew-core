class Concord < Formula
  desc "Terminal user interface client for Discord"
  homepage "https://github.com/chojs23/concord"
  url "https://github.com/chojs23/concord/archive/refs/tags/v2.8.3.tar.gz"
  sha256 "49947828deefc92cd5bf950a05cc07a4a465f0807c076564550b45b9ce57a0d1"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "71f6d207842bd74e7595856e962f317a324a94474a5d36c29b88635231e89eed"
    sha256 cellar: :any, arm64_golden_gate: "37931f02e262a87b56b01617b6212d30b0143b01699d40a3bf632bed1fb0c924"
    sha256 cellar: :any, arm64_tahoe:       "dea6d6bfab182cfa5498edd5aef081431529da2558e3c761f3a39785ae8dbfe9"
    sha256 cellar: :any, arm64_sequoia:     "4b9f33c72d80746fbd56004b253e8fa14836c893029c9184a17a6f54509a8841"
    sha256 cellar: :any, arm64_linux:       "c2ff07473ba751fe72188e3d9d324d559576d969c505d43b8299e51c80fd9598"
    sha256 cellar: :any, x86_64_linux:      "b66e6ea2e65d3381ebf96bb9a5d50c1095997ec8676d6a99063dc14e81820eb4"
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
