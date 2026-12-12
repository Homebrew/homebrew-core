class AtuinServer < Formula
  desc "Sync server for atuin - Improved shell history for zsh, bash, fish and nushell"
  homepage "https://atuin.sh"
  url "https://github.com/atuinsh/atuin/releases/download/v18.28.0/source.tar.gz"
  sha256 "9201f05bc30f50f63600d45eb745809b078a04d1b162bcc5145391d40b01d00e"
  license "MIT"
  head "https://github.com/atuinsh/atuin.git", branch: "main"

  bottle do
    manifest_sha256 "4f45f3160ecc1e3b6fd1ab6e146333779d073fb7fadc105c802412b0c35bbf0f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "929c6f913ec1b7d35598878de787f1154ccd3e4bd2efbcb37b3a3c2aac70bc06"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d8cf746bd5ccd3ba325b0e64db8305fe5441cf6171d87084994f829eeffc5d9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6376fe0858847d31cb604818b811658f2af8b0f04b752981fcff434dada97af2"
    sha256 cellar: :any,                 arm64_linux:       "98efed3e2337c4ea188260b4c5987f0099d178953eb237c14475b7ec863c211e"
    sha256 cellar: :any,                 x86_64_linux:      "a7defb6c65bdad050a2ceb0571ec2613730ffb530846187e626d3bfb7a796cc1"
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
