class Atuin < Formula
  desc "Improved shell history for zsh, bash, fish and nushell"
  homepage "https://atuin.sh/"
  url "https://github.com/atuinsh/atuin/releases/download/v18.30.1/source.tar.gz"
  sha256 "3d619744434ff009709b778b330b09fe3ac0535131871a517f1b301f79432120"
  license "MIT"
  head "https://github.com/atuinsh/atuin.git", branch: "main"

  bottle do
    manifest_sha256 "5df784fc6a541d7714e691074ecfef8228ea159554f0974ea9992baa8230c8f8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b5656f8b3e10ab715ffb28afa7aef493e5b60eb0290e6511c54c3a3160a2e3a1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6a30d2f2f6ebcad63798496bc4ae7bfd3d1d47684ae40e6160538acdcab10522"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "499e60b126d5e8c281e619af6fa5a6916eb9787318e914648a2e8da3e4e54f10"
    sha256 cellar: :any,                 arm64_linux:       "d6ca06b7d7e854deed7894024d3d5e17c24ec6a48190f02aa22e0acf5f375c9b"
    sha256 cellar: :any,                 x86_64_linux:      "f73f3ad1d3e7e7f050e028da0aeafcf95eade4d97a7f5a117fd51fe3d1b8b715"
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
