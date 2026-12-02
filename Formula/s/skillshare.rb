class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.36.1.tar.gz"
  sha256 "a3024c27c9fd49b1efbae1ab8f66d266335c6f636a8a1b67bc7777dac4673e24"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "9d9c4a0839dfa653015f7a2bcfbb590ed1c656b3c53063f8068f55e6b21206c1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "842f0cbf54c1ee4baf549fd8fe88241d1fd8f74639eaf807733d9db71134a168"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "842f0cbf54c1ee4baf549fd8fe88241d1fd8f74639eaf807733d9db71134a168"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "842f0cbf54c1ee4baf549fd8fe88241d1fd8f74639eaf807733d9db71134a168"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9de2617dcc9c7572ca3a56ec8d31e7b8c5e240027a8cac9714446738ac69a45f"
    sha256 cellar: :any,                 x86_64_linux:      "34e6915e45a8df1cc4aeeba80569b26edd08a5c0a9b338de25be1dbc70afdbc3"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Avoid building web UI
    ui_path = "internal/server/dist"
    mkdir_p ui_path
    (buildpath/"#{ui_path}/index.html").write "<!DOCTYPE html><html><body><h1>UI not built</h1></body></html>"

    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/skillshare"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/skillshare version")

    assert_match "config not found", shell_output("#{bin}/skillshare sync 2>&1", 1)
  end
end
