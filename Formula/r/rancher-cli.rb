class RancherCli < Formula
  desc "Unified tool to manage your Rancher server"
  homepage "https://github.com/rancher/cli"
  url "https://github.com/rancher/cli/archive/refs/tags/v2.16.1.tar.gz"
  sha256 "19f0b01d1d421bae7568e0b49a055fa3d676946eda4a62e52efef75beac6891b"
  license "Apache-2.0"
  head "https://github.com/rancher/cli.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "69b5f770a70aeb3d7e8d14324e46f19b78eaee025211b40d0834a77ce974544c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3b6a871e3123537ecf8f29ebc9b209fb155bbf83d1cb9991ffb70eecdc1249cb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a06706f840837f95b0273f0b3848b1ec827abd60cd5a91d548481da098f0677d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "adff47c18271424648fa9a461a35e3c4a0b7d383291e7ea18d5f011d1c6ad19f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b489f768975d5b72c53671b740de4acaf49df014c9daa58b8011b3018769e1b2"
    sha256 cellar: :any,                 x86_64_linux:      "f67b9a1b2ba757a11c45f9a9d773d7529f6b808c6250f7df2a50f13bc8449314"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.VERSION=#{version}", output: bin/"rancher")
  end

  test do
    assert_match "failed to parse SERVERURL", shell_output("#{bin}/rancher login localhost -t foo 2>&1", 1)
    assert_match "invalid token", shell_output("#{bin}/rancher login https://127.0.0.1 -t foo 2>&1", 1)
  end
end
