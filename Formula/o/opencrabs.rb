class Opencrabs < Formula
  desc "Autonomous, self-improving AI agent in a single Rust binary"
  homepage "https://opencrabs.com"
  url "https://github.com/opencrabs/opencrabs/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "c07f1bf8e5d59c27117bd5eac6a3c700f897ea7752696e14c6c6c704b7a822a3"
  license "MIT"
  head "https://github.com/opencrabs/opencrabs.git", branch: "main"

  bottle do
    manifest_sha256 "c2c6e2f4d3b497d8ecd8aba693e1f6d5b0ccbd250deb45436d1471853988f411"
    sha256 cellar: :any, arm64_golden_gate: "0a589e4317f4094f5fda8a2bfc5915a983553493e51e49a8dceb9ac0c345aac2"
    sha256 cellar: :any, arm64_tahoe:       "143b3503e9970ca60fe99e755eb90f318c546aeb5569f9fad705817c19553296"
    sha256 cellar: :any, arm64_sequoia:     "5d44d8e323a46c0a7377b410d8f35ceb6efc565dcc43c598af68ac6e6465148a"
    sha256 cellar: :any, arm64_linux:       "61aba8cb124a3752fe903d295342e53eedc8ea057728bfc6575a435cdc34be5f"
    sha256 cellar: :any, x86_64_linux:      "6349278e29b1f5d1f60798ed12cd8500a209f8e6c3ae8703338e083f29462a4a"
  end

  depends_on "cmake" => :build
  depends_on "llvm" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "opus"
  depends_on "rtk"

  on_linux do
    depends_on "alsa-lib"
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # symphonia-adapter-libopus bundles libopus by default
    inreplace "Cargo.toml", /^symphonia-adapter-libopus = \{/, "\\0 default-features = false, "

    # Work around arm64 linux runner crashing from fat LTO
    github_arm64_linux = OS.linux? && Hardware::CPU.arm? &&
                         ENV["HOMEBREW_GITHUB_ACTIONS"].present? &&
                         ENV["GITHUB_ACTIONS_HOMEBREW_SELF_HOSTED"].blank?
    if github_arm64_linux
      ENV.deparallelize
      ENV["CARGO_PROFILE_RELEASE_LTO"] = "thin"
    end

    ENV["LIBCLANG_PATH"] = formula_opt_lib("llvm").to_s
    ENV["MACOSX_DEPLOYMENT_TARGET"] = MacOS.version.to_s if OS.mac?

    system "cargo", "install", *std_cargo_args
  end

  test do
    system bin/"opencrabs", "init"

    config = testpath/".opencrabs/config.toml"
    assert_path_exists config
    assert_match "[database]", config.read

    assert_match "Database:", shell_output("#{bin}/opencrabs config")
  end
end
