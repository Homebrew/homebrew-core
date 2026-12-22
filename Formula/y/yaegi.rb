class Yaegi < Formula
  desc "Yet another elegant Go interpreter"
  homepage "https://github.com/traefik/yaegi"
  url "https://github.com/traefik/yaegi/archive/refs/tags/v2.0.2.tar.gz"
  sha256 "e7871da819519f1be9540fad32dba9931575437151ef7ba5df4796e7d46221bb"
  license "Apache-2.0"
  head "https://github.com/traefik/yaegi.git", branch: "master"

  bottle do
    manifest_sha256 "9e2cc33e719da2cb24c39e578a57851d8ad953531e00ca8222e96c5fe09da1ea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4c270748c75ae19a8d131cb4e241835fde3bcf47252a211c7a6624f66771567b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4c270748c75ae19a8d131cb4e241835fde3bcf47252a211c7a6624f66771567b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4c270748c75ae19a8d131cb4e241835fde3bcf47252a211c7a6624f66771567b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c588fb628be7d3d71417826a5b547341746849627939d3c38b8b921717b697dd"
    sha256 cellar: :any,                 x86_64_linux:      "a69526a8358bbb7d7bc7554d4a60d22dc588c42c70a83b2b50ba9f9f6b2e5c61"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/yaegi"
  end

  test do
    assert_match "4", pipe_output("#{bin}/yaegi -i", "3 + 1", 0)
  end
end
