class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.38.7.tar.gz"
  sha256 "c37969f45d53c5e6357635e94bf7f8f9c99f35b664aaa27ccffcd82d1c56afab"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "1e2e525039fb397ab704af66ceb933689e9f58f910ee203e5f04b973ade57621"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b034342a1c261497025ccb7ac274690c3b769514816d6fdb2b5a830a920fc9b1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b034342a1c261497025ccb7ac274690c3b769514816d6fdb2b5a830a920fc9b1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b034342a1c261497025ccb7ac274690c3b769514816d6fdb2b5a830a920fc9b1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a55d8127714326439a68931a3b096568a97c5b8b18169d054213077c7d196beb"
    sha256 cellar: :any,                 x86_64_linux:      "ba7a17308351faa438ce6c534b309d497cf395cc65af5b3d672be31ee9910e41"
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
