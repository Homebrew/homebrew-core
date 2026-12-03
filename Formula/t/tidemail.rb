class Tidemail < Formula
  desc "TUI email client, supports IMAP, Gmail & Outlook OAuth"
  homepage "https://github.com/allisonhere/tidemail"
  url "https://github.com/allisonhere/tidemail/archive/refs/tags/v1.10.3.tar.gz"
  sha256 "495a746b79eee32ee248982ba99044dcae3f16c34d672292e2770b3f9841329e"
  license "MIT"

  bottle do
    manifest_sha256 "3dec84debd46aeaf31ce1cb6324f5775cf02a5db0043ab11c9a696d419ed15db"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8af1870060499c5606247f54b20c22223b309c560a6afe5ddd5cd22656fdcae6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8af1870060499c5606247f54b20c22223b309c560a6afe5ddd5cd22656fdcae6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8af1870060499c5606247f54b20c22223b309c560a6afe5ddd5cd22656fdcae6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d2547dd4343581723a73c7dbd23f4a4ad54ac30a4ce87ed3fcec80059624a9f5"
    sha256 cellar: :any,                 x86_64_linux:      "8a08a2f17413b4a3f01d2a32dce1724a7abbed924dccce9ff2b1986bc40bf25d"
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
