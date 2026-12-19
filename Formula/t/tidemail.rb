class Tidemail < Formula
  desc "TUI email client, supports IMAP, Gmail & Outlook OAuth"
  homepage "https://github.com/allisonhere/tidemail"
  url "https://github.com/allisonhere/tidemail/archive/refs/tags/v1.13.0.tar.gz"
  sha256 "8034f361c79f395371879d11fc8c270e408e1f8398d8b8086a7b5e2955a7f1a6"
  license "MIT"

  bottle do
    manifest_sha256 "5e1fb4c348d94335f15f6308e1762b4066498f78ef7c893d4d96de017f3085a5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "846014b1e55938cef46f8669cab5438c8366db5117327345de64ec4eee4d72b4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "846014b1e55938cef46f8669cab5438c8366db5117327345de64ec4eee4d72b4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "846014b1e55938cef46f8669cab5438c8366db5117327345de64ec4eee4d72b4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "34e3ad27b7c1843f8e2762779b93eebd8fcf3a00519371fd60235c3f19cdb5de"
    sha256 cellar: :any,                 x86_64_linux:      "25a7c5fe5b9667fed209c3f1dc0416eaba7ed7d1dd87dd738a6be6e2da3533d8"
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
