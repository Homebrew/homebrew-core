class YubikeyAgent < Formula
  desc "Seamless ssh-agent for YubiKeys and other PIV tokens"
  homepage "https://github.com/FiloSottile/yubikey-agent"
  url "https://github.com/FiloSottile/yubikey-agent/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "98d9252174340e7fccef6668e88d66eefbeac19fe06877a977cd4dae01b13925"
  license "BSD-3-Clause"
  head "https://github.com/FiloSottile/yubikey-agent.git", branch: "main"

  bottle do
    manifest_sha256 "939cfcb3e37e8dadf26620c941296906d34d1c1fce2ac6be7958ab76ac4c00d9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "71c96a77e3696a32af70defee59edb8149275dbaa4df3914cbc85f1a4560a6c3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fc61cff08f488eae1768d2f0c5c774f442149238960413b151252cfde4127cd5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "476f0fba5852b4166ad5af3a7e9768a401c51c42921c395e0a14cece12cda3d1"
    sha256 cellar: :any,                 arm64_linux:       "3285bab5157d4346b2bc8fea9a3e75b48170f480e33b6b0ad81e705a0350301c"
    sha256 cellar: :any,                 x86_64_linux:      "8864f68f06027dd571986699926d47bae5148a580b840e176c061f9613eeb1aa"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build

  uses_from_macos "pcsc-lite"

  on_linux do
    depends_on "pinentry"
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?
    system "go", "build", *std_go_args(ldflags: "-X main.Version=v#{version}")
    (var/"run").mkpath
  end

  def caveats
    <<~EOS
      To use this SSH agent, set this variable in your ~/.zshrc and/or ~/.bashrc:
        export SSH_AUTH_SOCK="#{var}/run/yubikey-agent.sock"
    EOS
  end

  service do
    run [opt_bin/"yubikey-agent", "-l", var/"run/yubikey-agent.sock"]
    keep_alive true
    log_path var/"log/yubikey-agent.log"
    error_log_path var/"log/yubikey-agent.log"
  end

  test do
    socket = testpath/"yubikey-agent.sock"
    spawn bin/"yubikey-agent", "-l", socket
    sleep 1
    assert_path_exists socket
  end
end
