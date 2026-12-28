class Tidemail < Formula
  desc "TUI email client, supports IMAP, Gmail & Outlook OAuth"
  homepage "https://github.com/allisonhere/tidemail"
  url "https://github.com/allisonhere/tidemail/archive/refs/tags/v1.15.1.tar.gz"
  sha256 "9f2922e4d38ecb9b6b65222ddc5f6f2d3a0210f5136a7fd7e3b3791872dcae6e"
  license "MIT"

  bottle do
    manifest_sha256 "51278fcdb10fbca8429978e3845fdd5c887fb44814cd85920c1ca52fd2ee6de3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1e266e980c258adec799170aeb5891f49b47eaf74e077dbfcdc0bfd3096ac770"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1e266e980c258adec799170aeb5891f49b47eaf74e077dbfcdc0bfd3096ac770"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1e266e980c258adec799170aeb5891f49b47eaf74e077dbfcdc0bfd3096ac770"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3a3a09aedb1a54721872f7b4b37f8108bb883cc1291e75598107c261366e869a"
    sha256 cellar: :any,                 x86_64_linux:      "db4ddc97b5ff917802f9b74d4af22db326c4cd19068746fc00961eb7fa705aca"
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
