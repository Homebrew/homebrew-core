class Tidemail < Formula
  desc "TUI email client, supports IMAP, Gmail & Outlook OAuth"
  homepage "https://github.com/allisonhere/tidemail"
  url "https://github.com/allisonhere/tidemail/archive/refs/tags/v1.17.0.tar.gz"
  sha256 "21ef620634b4ed85671f49c95d4d7a967a1607d21b6bf3ccbe46ce1e7aa92def"
  license "MIT"

  bottle do
    manifest_sha256 "601661e20a5eaa3155b005c4a6efdb0eb8bf730325dca031a9264acf49b445e8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d55f7bb629646779e9d68a5b780cc63d0d86bbe952018c62a72b5e8621440b66"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d55f7bb629646779e9d68a5b780cc63d0d86bbe952018c62a72b5e8621440b66"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d55f7bb629646779e9d68a5b780cc63d0d86bbe952018c62a72b5e8621440b66"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2cb4f1de715a80655c7889182ab421cced925b7f13b4c34e950260e5f3d365f8"
    sha256 cellar: :any,                 x86_64_linux:      "5e15a0f3618f2e0c4cd63cc95245db8e074d0dce6afdf5765eac03647e74f302"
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
