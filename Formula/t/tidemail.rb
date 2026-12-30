class Tidemail < Formula
  desc "TUI email client, supports IMAP, Gmail & Outlook OAuth"
  homepage "https://github.com/allisonhere/tidemail"
  url "https://github.com/allisonhere/tidemail/archive/refs/tags/v1.16.0.tar.gz"
  sha256 "9588ee516bd25d7518367a7efb61a248c35ed10388477a75ca31b956166b99c7"
  license "MIT"

  bottle do
    manifest_sha256 "25b9cc3e283e9a45631f227b1f0e78f5bce5c7b155f853f81151ebc6e36e1c09"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0367ab99bfe44e99e8533d9a33a92724086cf2ca7cab51a8f081c3eedca3f5e4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0367ab99bfe44e99e8533d9a33a92724086cf2ca7cab51a8f081c3eedca3f5e4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0367ab99bfe44e99e8533d9a33a92724086cf2ca7cab51a8f081c3eedca3f5e4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e1f0d971c3f375e23ae712ac2fc99615d0ff1c710a0477a273cbb468d8e339af"
    sha256 cellar: :any,                 x86_64_linux:      "e72764d463de65a269fd5069f0efba43e2805cd7c112b00e92d4c98f9320e81b"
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
