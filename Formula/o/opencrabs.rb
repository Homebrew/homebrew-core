class Opencrabs < Formula
  desc "Autonomous, self-improving AI agent in a single Rust binary"
  homepage "https://opencrabs.com"
  url "https://github.com/opencrabs/opencrabs/archive/refs/tags/v0.6.2.tar.gz"
  sha256 "3606db6b5a9f90640782e55de5bb0541f704a317fda612d1e53c1dec32d2f881"
  license "MIT"
  head "https://github.com/opencrabs/opencrabs.git", branch: "main"

  bottle do
    manifest_sha256 "f6b1e13b632808de9eef75a50355747ffb8e05ec7bf173e81f7cfbdb2e1306a7"
    sha256 cellar: :any, arm64_golden_gate: "38b9436bcd6418e6fdc8dfe6ff2a1a5c2cad2b2db128a400f8d7f60c3adc4034"
    sha256 cellar: :any, arm64_tahoe:       "ed9ccaec5117280977ab5549a04f0b27c3e8c6999401f2ac5df0d686c6f2d771"
    sha256 cellar: :any, arm64_sequoia:     "3fad07e4882b5fef2ba3e9dceaf355a3101ddc536bd955e0857057f0be6d6630"
    sha256 cellar: :any, arm64_linux:       "97646d27b0764b2e37f89c5be23ce7b1ed915ee9b7aa95c89a2b4d435b1b1bdf"
    sha256 cellar: :any, x86_64_linux:      "557bae28024f03296f097dcf8a2e25c946fab3408fa9f13d8afd380ed1e62c31"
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
