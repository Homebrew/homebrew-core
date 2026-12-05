class Tidemail < Formula
  desc "TUI email client, supports IMAP, Gmail & Outlook OAuth"
  homepage "https://github.com/allisonhere/tidemail"
  url "https://github.com/allisonhere/tidemail/archive/refs/tags/v1.11.0.tar.gz"
  sha256 "2a64f9c7dce6f2355ff7a1ec3f78dfef431a52fde47ce6993e3eecd0d8fbb1ad"
  license "MIT"

  bottle do
    manifest_sha256 "c82997d3ac38b19a44045f0292a9b01d01bcae92655d4c5745df7cee8a564705"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b894850a61f5be69dae5accfb78f4cdbc2d14e871a5a7165a327ff45bf982c7f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b894850a61f5be69dae5accfb78f4cdbc2d14e871a5a7165a327ff45bf982c7f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b894850a61f5be69dae5accfb78f4cdbc2d14e871a5a7165a327ff45bf982c7f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "09e4568f0ebddb0ad4c755c9d32eb1439c0c41d5b7980758af3ddc78b171df72"
    sha256 cellar: :any,                 x86_64_linux:      "5f889bd92802295c7e5a9cee41d020a2493530683e2faf0c3a38cf89584aa9c7"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
    (man1/"tidemail.1").write Utils.safe_popen_read(bin/"tidemail", "man")
  end

  test do
    (testpath/".config/tidemail/config.toml").write <<~TOML
      [[account]]
      id = "0123456789abcdef0123456789abcdef"
      name = "gmail"
      provider = "Gmail"
      auth_method = "password"
      imap_host = "imap.gmail.com"
      imap_port = 993
      imap_tls = true
      smtp_host = "smtp.gmail.com"
      smtp_port = 587
      smtp_tls = true
      user = "example@gmail.com"
      password = "*****"
      from = "Example User <example@gmail.com>"
      sync_minutes = 0
      signature = ""
      refresh_token = ""
    TOML
    assert_match "gmail", shell_output("#{bin}/tidemail accounts list")
  end
end
