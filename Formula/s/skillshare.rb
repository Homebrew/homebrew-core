class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.39.0.tar.gz"
  sha256 "8725fa796b50ddd0c8f19106f7fda583779b34cbbef4784a388ba57f88f8a64f"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "2a79639b178999bd09e04012a9bb74294ad44c5ed1cf1740782466f79adcb9b8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6cccbd0c283cfca7d362855a4868a87298388bdb39ef52d48b41d0e3259e12f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6cccbd0c283cfca7d362855a4868a87298388bdb39ef52d48b41d0e3259e12f7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6cccbd0c283cfca7d362855a4868a87298388bdb39ef52d48b41d0e3259e12f7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a03cb4971219da89d4854f6c009679b30420cb154fda1318b01c788cd7b5f6bc"
    sha256 cellar: :any,                 x86_64_linux:      "b2d02d358919bee94fa067b108206867998d93d9cf52237d79197c71fdc6eb8f"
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
