class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.38.10.tar.gz"
  sha256 "89e75b5d14d6bfa094f13e04755a4812960c7bb966b199551f439cca4331da8c"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "fad317a290b3a4ea46b873a8adec246291126a6bff7e4b56f6e11b1c83287c7c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cb3dc76026c32710a48985b0bb25ae6f68c215579e5a71dd5fc70ea22f898490"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cb3dc76026c32710a48985b0bb25ae6f68c215579e5a71dd5fc70ea22f898490"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cb3dc76026c32710a48985b0bb25ae6f68c215579e5a71dd5fc70ea22f898490"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9fa2fe049439654586ebea84c09220c99222f9a5296b1e2f139e41a2f1db347d"
    sha256 cellar: :any,                 x86_64_linux:      "baeb98224571dad9a12a93bd451a9fbe75db674d4ae2dde8bde427a29189ed68"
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
