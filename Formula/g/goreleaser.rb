class Goreleaser < Formula
  desc "Deliver Go binaries as fast and easily as possible"
  homepage "https://goreleaser.com/"
  url "https://github.com/goreleaser/goreleaser.git",
      tag:      "v2.20.7",
      revision: "e30a3e02f04f0ee596546ab8b78932ee714721b7"
  license "MIT"
  head "https://github.com/goreleaser/goreleaser.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1f7391d1554147e9ae04cfac59e49ff577187a1c106a635acaef3d4f9582178f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7ab6942c5dccae02f16f722a215ff2813199dbf223e0a80dff65ed976f4c044f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "853e4bfd877ac185abfb523be069eb8828d56a02a0e0d01da1202bdbc2bcac37"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "24188fb25eea8b5fa73169281f299519fafde9e1d8b98ab367290fa0ecedeb9e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4c79fc6c3d696fa34f51fe9a535512583748deb7e984b0dd51e5413566bfa187"
    sha256 cellar: :any,                 x86_64_linux:      "57e9399f79b23830d5e41c206b18409d302f36644a70908238af9bcd25d5cc00"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)

    generate_completions_from_executable(bin/"goreleaser", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/goreleaser -v 2>&1")
    assert_match "thanks for using GoReleaser!", shell_output("#{bin}/goreleaser init --config=.goreleaser.yml 2>&1")
    assert_path_exists testpath/".goreleaser.yml"
  end
end
