class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.38.6.tar.gz"
  sha256 "b9cac66e7aacafaf22334756ce5efb93cd197afaf7244ae387dff969083549ea"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "ff10ba6faf987083dce0916e25376063ece2237d6ae74233ba8c53986d7fed90"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8d73e30241602b866efa3a8289958441f2dacca3d45726a631e13aaf363aa4a1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8d73e30241602b866efa3a8289958441f2dacca3d45726a631e13aaf363aa4a1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8d73e30241602b866efa3a8289958441f2dacca3d45726a631e13aaf363aa4a1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7c6e43f50f6964974ed09db515cba6a3fb2b4e7686829f73fb988d1f4488a8a0"
    sha256 cellar: :any,                 x86_64_linux:      "3ba5f52882e94c9580c6969bf6ad320016f50295c4bff152fa5faebbef3d6d2a"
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
