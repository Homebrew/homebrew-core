class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.38.10.tar.gz"
  sha256 "89e75b5d14d6bfa094f13e04755a4812960c7bb966b199551f439cca4331da8c"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "578fada057529ba843ebd7db25f527171f654dc1eba053baf02d1d1047d7a8b6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a58e96565521b53b3d44282a6caf837908af9a4f93f1c494a3ed74d811fb065d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a58e96565521b53b3d44282a6caf837908af9a4f93f1c494a3ed74d811fb065d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a58e96565521b53b3d44282a6caf837908af9a4f93f1c494a3ed74d811fb065d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1e7c72d88f47e59366624fc82b98e51e0fdae0e4ef68dd1a7e71acab5567a708"
    sha256 cellar: :any,                 x86_64_linux:      "520187cce5dd74da6bc37b2c520abb72eb9c2034729ec85cc7109e5f9d2de280"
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
