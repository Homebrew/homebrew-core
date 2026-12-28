class Tidemail < Formula
  desc "TUI email client, supports IMAP, Gmail & Outlook OAuth"
  homepage "https://github.com/allisonhere/tidemail"
  url "https://github.com/allisonhere/tidemail/archive/refs/tags/v1.14.1.tar.gz"
  sha256 "96dd82a0fec16cb29307662b6e29e4ef7344f485d88264c567b2e30d91aa8e0a"
  license "MIT"

  bottle do
    manifest_sha256 "f2c8d47c3f3761268822a335ad2cb95ea43ef0fdcc8bf5b3bc07fc38fa076d58"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "96961d20d2fe1c3a68aaf09fd1aaa5e2a1184d5c4db2b6f13c4ba0d48c83bf47"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "96961d20d2fe1c3a68aaf09fd1aaa5e2a1184d5c4db2b6f13c4ba0d48c83bf47"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "96961d20d2fe1c3a68aaf09fd1aaa5e2a1184d5c4db2b6f13c4ba0d48c83bf47"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9828c88bf06a5ccbea3929c858c7b889c2bc83822d8e907854177fa2e93c8db0"
    sha256 cellar: :any,                 x86_64_linux:      "b8f652e38fa1f1f38bf4ab144f5a43ee410ae619a87a823db136523db1b53c52"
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
