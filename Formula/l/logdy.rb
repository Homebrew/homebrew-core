class Logdy < Formula
  desc "Web based real-time log viewer"
  homepage "https://logdy.dev"
  url "https://github.com/logdyhq/logdy-core/archive/refs/tags/v0.21.0.tar.gz"
  sha256 "9e5c157bc4e2f50beed2af45ef5769ec5aba6478ca38ee20121597c2b5057dba"
  license "Apache-2.0"
  head "https://github.com/logdyhq/logdy-core.git", branch: "main"

  bottle do
    manifest_sha256 "236266b586980c829f5cd598e9e5871ae6f07db1f62da01af852df877b2130ce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eba205cdd2588a5d3c3b7701e1849465354b83ed1cf5c3027011d18c10dbf24f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eba205cdd2588a5d3c3b7701e1849465354b83ed1cf5c3027011d18c10dbf24f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eba205cdd2588a5d3c3b7701e1849465354b83ed1cf5c3027011d18c10dbf24f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fba652f574701d5a51958099f1d7c627dd476127fbe2034a1e7c4bd7c55bb22a"
    sha256 cellar: :any,                 x86_64_linux:      "dc50fdf6877edce4f0b1c3eb0c258db5c46a608c050dc4d456c1ff6e80f00987"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")

    generate_completions_from_executable(bin/"logdy", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    r, _, pid = PTY.spawn("#{bin}/logdy stdin --port=#{port}")
    assert_match "Listen to stdin (from pipe)", r.readline
  ensure
    Process.kill("TERM", pid)
  end
end
