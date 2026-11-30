class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.35.0.tar.gz"
  sha256 "212ec9825e3a3f7d464e8f7af7fb3c2877e50fe4ee8fc0f276a61a303606b8de"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "32af668c4f9c8ee987aa6190efdfe88dbd1a5fa4fa6d1494aa21a5c738a9685b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dff91e3150f5fe09e335158bcb5bde519d803af0c062f6e9c84b57a3fdccdd91"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dff91e3150f5fe09e335158bcb5bde519d803af0c062f6e9c84b57a3fdccdd91"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dff91e3150f5fe09e335158bcb5bde519d803af0c062f6e9c84b57a3fdccdd91"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "74bd8c03cfd99eb4db8e6c78a89daa6f8dc205bf2f7cf55d9ac8e9a2c61b55b8"
    sha256 cellar: :any,                 x86_64_linux:      "cccd7c6db9bc4f8ec9fa037f51e4b02e0f1fc52decb684f04be00cf45c680ae5"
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
