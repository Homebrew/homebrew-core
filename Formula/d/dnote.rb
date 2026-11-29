class Dnote < Formula
  desc "Simple command-line notebook"
  homepage "https://www.getdnote.com"
  url "https://github.com/dnote/dnote/archive/refs/tags/cli-v0.18.1.tar.gz"
  sha256 "e9c71470cd1b0e82d252388d29a4817a8821010618465f631d62902576b11ba2"
  license "Apache-2.0"
  head "https://github.com/dnote/dnote.git", branch: "master"

  livecheck do
    url :stable
    regex(/^cli[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "310f05f60d0874b4c8197f888d8c0d956f6785e899db8259e9c909188f8e4784"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "872f619fcd080164917f4ccc947322afb7d039e7bf5202970588f33ec53de5f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fdc4fe74ec4102f82674b4a117cc302c9d663aca664b88c6995079b1295380e3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a9d15b34e9fbf9b673edc1f20b8ff37f3cd72866a58270fbfecc8af3e180d3bc"
    sha256 cellar: :any,                 arm64_linux:       "b35424b84c73df4d9b69aa1650eaca954ca96bb95465191e43821a92afdbaad8"
    sha256 cellar: :any,                 x86_64_linux:      "67036b3177dc5ee8e3e9aee5f38e74e1b70e189153d157188bbd7124dec9b26d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    ldflags = "-X main.versionTag=#{version} -X main.apiEndpoint=http://localhost:3001/api"
    system "go", "build", *std_go_args(ldflags:, tags: "fts5"), "./pkg/cli"
  end

  test do
    ENV["XDG_CONFIG_HOME"] = testpath
    ENV["XDG_DATA_HOME"] = testpath
    ENV["XDG_CACHE_HOME"] = testpath

    assert_match version.to_s, shell_output("#{bin}/dnote version")

    desc = "Check disk usage with df -h"
    system bin/"dnote", "add", "linux", "-c", desc
    assert_match desc, shell_output("#{bin}/dnote view linux")
    assert_match desc, shell_output("#{bin}/dnote find 'disk usage'")
  end
end
