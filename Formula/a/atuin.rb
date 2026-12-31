class Atuin < Formula
  desc "Improved shell history for zsh, bash, fish and nushell"
  homepage "https://atuin.sh/"
  url "https://github.com/atuinsh/atuin/releases/download/v18.30.1/source.tar.gz"
  sha256 "3d619744434ff009709b778b330b09fe3ac0535131871a517f1b301f79432120"
  license "MIT"
  head "https://github.com/atuinsh/atuin.git", branch: "main"

  bottle do
    manifest_sha256 "daf47c53f842e221909096d5cc284373b2bf3c12a141ac5c21f16d2f96b970da"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0bec8aa4dcfae9b98cb1ed0c5381334e0344d3ba0c8261a9a7f6e30e5ba5afff"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1bfe3d6e95dd33a92eae327872f0b5c20d89b44bb0a3021de497958b67afc19e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "82919730e1d0e208c6f430288c3c579151eb9d6f58659ca164d85769794c9109"
    sha256 cellar: :any,                 arm64_linux:       "7a6d8e4ec99e4b077828ac3fe7a26365ca6f0ae6fa7b69d27f23cc773f75337a"
    sha256 cellar: :any,                 x86_64_linux:      "54614fa0e1ca26530a5b7552eefbed71eca61f1036c310ec73fbcf9c61d29325"
  end

  depends_on "pkgconf" => :build
  depends_on "protobuf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # smolqlite's C++23 std::format needs std::to_chars (macOS 13.3+), but cc-rs
    # can fall back to an 11.0 deployment target
    ENV["MACOSX_DEPLOYMENT_TARGET"] = MacOS.version.to_s if OS.mac?

    system "cargo", "install", *std_cargo_args(path: "crates/atuin")

    generate_completions_from_executable(bin/"atuin", "gen-completion", "--shell",
                                                      shells: [:bash, :zsh, :fish, :pwsh])
  end

  service do
    run [opt_bin/"atuin", "daemon", "start"]
    keep_alive true
    log_path var/"log/atuin.log"
    error_log_path var/"log/atuin.log"
  end

  test do
    # or `atuin init zsh` to setup the `ATUIN_SESSION`
    ENV["ATUIN_SESSION"] = "random"
    assert_match "autoload -U add-zsh-hook", shell_output("#{bin}/atuin init zsh")
    assert shell_output("#{bin}/atuin history list").blank?
  end
end
