class AtuinServer < Formula
  desc "Sync server for atuin - Improved shell history for zsh, bash, fish and nushell"
  homepage "https://atuin.sh"
  url "https://github.com/atuinsh/atuin/releases/download/v18.30.1/source.tar.gz"
  sha256 "3d619744434ff009709b778b330b09fe3ac0535131871a517f1b301f79432120"
  license "MIT"
  head "https://github.com/atuinsh/atuin.git", branch: "main"

  bottle do
    manifest_sha256 "68a9a435c2d4e2fd889bde03250a54d5e1d06c5165732fac79fa681339bf4c14"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2fc46ef303a6d48e4e37b39684d6357d4234352e4e33c79d6107bcad57e1b8f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "948891daaec82caf0139a6181d13ec48b8b3bad4bf341f1eddaab7abf1e9937d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e8930a5dda689d13a0a5304d304c041d26a48aefbbee1074a9ec246715f090a5"
    sha256 cellar: :any,                 arm64_linux:       "8b9b4d6324b56a992d26b841d00e93ecf582b72874855ae914bb54e8de0227ed"
    sha256 cellar: :any,                 x86_64_linux:      "c4cfdc765e552ffe8a3d538580df25f2ad98f0fa62262abadb7b0f7028363e83"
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
