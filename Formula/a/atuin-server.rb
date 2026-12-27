class AtuinServer < Formula
  desc "Sync server for atuin - Improved shell history for zsh, bash, fish and nushell"
  homepage "https://atuin.sh"
  url "https://github.com/atuinsh/atuin/releases/download/v18.29.0/source.tar.gz"
  sha256 "c0d24bf2d9a6885be33b57a3c7ec878d82d697eabfb2eea9d2c2385cbcf8e938"
  license "MIT"
  head "https://github.com/atuinsh/atuin.git", branch: "main"

  bottle do
    manifest_sha256 "412642085a092e2a29ca71284b3617feb559a7d780cee8a0a9d4212295110ab7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b5cef99107201a8faa5d487d86e2ab5e50e6876ee659943d2df65d139f4970c4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6979ac06067096b1274163fdc41c11262c212f2948017e44ec27823aae56804f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1a240d20024b31a9b2c8be2c22f6281d4f377d7142f882a0167d1c4698a26db3"
    sha256 cellar: :any,                 arm64_linux:       "522612a488eef1d3d7a3086c9876e44c01b0af74ae29656f3db0a91a83f9b105"
    sha256 cellar: :any,                 x86_64_linux:      "ddbae768d838192ea13089d807916b823f888fb8b57d1b78dc88a5c51cf101cc"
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
