class Tidemail < Formula
  desc "TUI email client, supports IMAP, Gmail & Outlook OAuth"
  homepage "https://github.com/allisonhere/tidemail"
  url "https://github.com/allisonhere/tidemail/archive/refs/tags/v1.12.0.tar.gz"
  sha256 "6b2752c157bcfd664fdf71f121d3c5ee4df70864b5b82946b22c045320ec7852"
  license "MIT"

  bottle do
    manifest_sha256 "81480fa63c087c454d8dcf48a1b95b743b39a2f8e41707e47819b150ab762fb2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9d0274b151b4bf590035bebc6e347bb0494add0c4194c2a389a7c4ba7807ce9a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d0274b151b4bf590035bebc6e347bb0494add0c4194c2a389a7c4ba7807ce9a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9d0274b151b4bf590035bebc6e347bb0494add0c4194c2a389a7c4ba7807ce9a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "daacbb451c65fe036f383a116446c6928b0ad4e94554621b51ecaafb6f2efb08"
    sha256 cellar: :any,                 x86_64_linux:      "ac3e0d89df3708c33c1473e5a402f151902cfa500a2953e917762e9c3dc0bf7a"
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
