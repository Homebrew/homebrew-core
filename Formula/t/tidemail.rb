class Tidemail < Formula
  desc "TUI email client, supports IMAP, Gmail & Outlook OAuth"
  homepage "https://github.com/allisonhere/tidemail"
  url "https://github.com/allisonhere/tidemail/archive/refs/tags/v1.17.2.tar.gz"
  sha256 "9c0165b9acc099229846874b63a4a4d1d3bc8f772e146008096d3e33ae295387"
  license "MIT"

  bottle do
    manifest_sha256 "31ac660044be893885347332fe81ce5ca98cb1f71d88025b971ed2e39e9e605f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "93c7ed77fd1818767cb4185a4dea12e3dd6e1b36b065063678055f29f98ce42f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "93c7ed77fd1818767cb4185a4dea12e3dd6e1b36b065063678055f29f98ce42f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "93c7ed77fd1818767cb4185a4dea12e3dd6e1b36b065063678055f29f98ce42f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b9c30667872149d965cd7242b81b147e350803a1131a773dc78c3214be593d23"
    sha256 cellar: :any,                 x86_64_linux:      "306553bc4343aac9f8c5de7d4a8827804c45daa9b95c3ca3368d987ba462de9d"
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
