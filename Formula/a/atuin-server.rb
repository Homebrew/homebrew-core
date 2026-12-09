class AtuinServer < Formula
  desc "Sync server for atuin - Improved shell history for zsh, bash, fish and nushell"
  homepage "https://atuin.sh"
  url "https://github.com/atuinsh/atuin/releases/download/v18.27.0/source.tar.gz"
  sha256 "651c85e071d5cb0c49ec30b2b52b79b166a7d3e7d1693662fadd16ad9ada913a"
  license "MIT"
  head "https://github.com/atuinsh/atuin.git", branch: "main"

  bottle do
    manifest_sha256 "988c0e1485e1a4fca871b097540a9dfefb247bb3aab011758c7344ae793cee70"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b7922abc860184e385398230d63c277a395b2e5154c05cc29909428b50097ae3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c2952fc511b43aa33df5bb7549595c741dd098a48dea67060b22c3a069766c3c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c712fda302eb71e8a5ad942c0fab1355cb27d8e42defb5db80c7921eeaf04299"
    sha256 cellar: :any,                 arm64_linux:       "950b55af48abb1376e94b72d35d751dee7098fa2cf9439d9cf3126e5ee16993a"
    sha256 cellar: :any,                 x86_64_linux:      "919bfb3b14523ce130b73dc13892f8efbabd4b994e52c4559b8410b980fd5f9d"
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
