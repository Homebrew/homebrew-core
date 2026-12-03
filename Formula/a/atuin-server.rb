class AtuinServer < Formula
  desc "Sync server for atuin - Improved shell history for zsh, bash, fish and nushell"
  homepage "https://atuin.sh"
  url "https://github.com/atuinsh/atuin/releases/download/v18.26.0/source.tar.gz"
  sha256 "65e6519b521220976867d5dedd00b38ba1fdf6a5109ade08c4225d62b3ec344a"
  license "MIT"
  head "https://github.com/atuinsh/atuin.git", branch: "main"

  bottle do
    manifest_sha256 "f059b8532e5821b3486c6fa9621bf5e8e913664b5d576701e50066993605fbac"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d2a0fe0871dcd125754ea53b515cd4f751c56a97cfab825f8efc3fbfe21e4a34"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4b5a2d8a73a8bb84d17ea9d0aefc2f53efc199612414f3741764cfb4ffa0860e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5756a22f4b375809f464d70eebbd58c442514303cbe0bab164a37a0b6e8862e3"
    sha256 cellar: :any,                 arm64_linux:       "d9e2df2f47c26ce6fcd184287332cbf72b3e3f20c73c99b0b3fcfb71598d9043"
    sha256 cellar: :any,                 x86_64_linux:      "57166babe2e26d53fe1b8f926b25c6f05ed76b6124728ef142e49b03bf338af2"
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
    system "cargo", "install", *std_cargo_args(path: "crates/atuin-server")
    pkgetc.install "crates/atuin-server/server.toml"
  end

  service do
    run [opt_bin/"atuin-server", "start"]
    environment_variables ATUIN_CONFIG_DIR: etc/"atuin-server"
    keep_alive true
    log_path var/"log/atuin-server.log"
    error_log_path var/"log/atuin-server.log"
  end

  def caveats
    <<~EOS
      The configuration file is located at:
        #{pkgetc}/server.toml
    EOS
  end

  test do
    assert_match "Atuin sync server", shell_output("#{bin}/atuin-server 2>&1", 2)
  end
end
