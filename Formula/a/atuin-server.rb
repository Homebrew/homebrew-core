class AtuinServer < Formula
  desc "Sync server for atuin - Improved shell history for zsh, bash, fish and nushell"
  homepage "https://atuin.sh"
  url "https://github.com/atuinsh/atuin/releases/download/v18.30.0/source.tar.gz"
  sha256 "2ed208bef65dfcae507d3ec562dbc3b9544e1ab16fc0866a5bd58847467806ac"
  license "MIT"
  head "https://github.com/atuinsh/atuin.git", branch: "main"

  bottle do
    manifest_sha256 "f13bb0072e9c91c15aa10b7e7579af85823510aa2e9cd6fe928a75215e63eddf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "701924f1545d8c76c2013d961814a0d4d1df67b329a52d80fd1787467d7cd756"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "82db3c50265b9adfcc58841a06d4b1e35079e516d7c59925af6c8f42ea17bade"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7fdbb431459e1785c7a3f8e8172455e5be7dd182903dfe7f5c23a9032196a932"
    sha256 cellar: :any,                 arm64_linux:       "d701e5d1b494038dda5174c660fac8695f5f3cc0a48afbff6d1bf4ddfde35e61"
    sha256 cellar: :any,                 x86_64_linux:      "20b4876d64cf9b1fdf64b858c324d386204c5d4bacd12bc44cdbfa267be27315"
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
