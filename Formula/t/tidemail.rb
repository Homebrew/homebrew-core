class Tidemail < Formula
  desc "TUI email client, supports IMAP, Gmail & Outlook OAuth"
  homepage "https://github.com/allisonhere/tidemail"
  url "https://github.com/allisonhere/tidemail/archive/refs/tags/v1.14.0.tar.gz"
  sha256 "844034fad010438efa155ab844f7ddedc3a9ca2bf160f35991ff2f6ffecac10f"
  license "MIT"

  bottle do
    manifest_sha256 "81a6441ba53c91c61fd569e66aea956566d4d7ead6acd6f78893eeac934f1bbd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a219c89a0f2652d646420ad9e3ab6e7154a675ed12904787c293fc512c5351c4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a219c89a0f2652d646420ad9e3ab6e7154a675ed12904787c293fc512c5351c4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a219c89a0f2652d646420ad9e3ab6e7154a675ed12904787c293fc512c5351c4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3fc7869d87e42f14cc7eda1ff1342dfd9a9ab20aab7ba076b2922f0e6b48c7f8"
    sha256 cellar: :any,                 x86_64_linux:      "78ef0cf2bbcb45da10c906b6c67c849b08dca5015991b7266631cc1717bf896c"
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
