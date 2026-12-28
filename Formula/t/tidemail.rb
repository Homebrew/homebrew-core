class Tidemail < Formula
  desc "TUI email client, supports IMAP, Gmail & Outlook OAuth"
  homepage "https://github.com/allisonhere/tidemail"
  url "https://github.com/allisonhere/tidemail/archive/refs/tags/v1.15.1.tar.gz"
  sha256 "9f2922e4d38ecb9b6b65222ddc5f6f2d3a0210f5136a7fd7e3b3791872dcae6e"
  license "MIT"

  bottle do
    manifest_sha256 "f844a8a46fd327ee57815ac07f6cf834fba6160165b18dc981a1628df1241b18"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2ad24c3388320c0db2a0e6df8def03311875bd8c6579e326e2d1bea780525b64"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2ad24c3388320c0db2a0e6df8def03311875bd8c6579e326e2d1bea780525b64"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2ad24c3388320c0db2a0e6df8def03311875bd8c6579e326e2d1bea780525b64"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7fc5330bd9e83a44c9d7da2c00d58a784ab33e56c5a50c3840d8ba94fb2d6522"
    sha256 cellar: :any,                 x86_64_linux:      "5dacf59bb1384455f2dd8f07a85d1b231e20d745fdc0455532ea3210b6169f21"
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
