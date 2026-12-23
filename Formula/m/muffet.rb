class Muffet < Formula
  desc "Fast website link checker in Go"
  homepage "https://github.com/raviqqe/muffet"
  url "https://github.com/raviqqe/muffet/archive/refs/tags/v2.11.15.tar.gz"
  sha256 "f6627a6d3483ef78ba9d114c4c8507945b86ed60d2504088daec5fee5d8eee58"
  license "MIT"
  head "https://github.com/raviqqe/muffet.git", branch: "main"

  bottle do
    manifest_sha256 "e6eca20c379179977f69be7eb55e9a5cdd6a1b1fcb61096cb5b9a38e86d3a54b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "66c9d69cb98b70f172031cf1021c696e5da8cdcaa93633d4fc93b892ffa93f45"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "66c9d69cb98b70f172031cf1021c696e5da8cdcaa93633d4fc93b892ffa93f45"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "66c9d69cb98b70f172031cf1021c696e5da8cdcaa93633d4fc93b892ffa93f45"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8b6189dfdd2d13caf66a8123e79d15dffc035df32f98a61a57209793a6d373f2"
    sha256 cellar: :any,                 x86_64_linux:      "fa4a8b0addb37776f93492f38c096b154bad3be4b62a3cdbdc6230a23ca5c95c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/muffet --version")

    expected = "failed to fetch root page: lookup does.not.exist"
    assert_match expected, shell_output("#{bin}/muffet https://does.not.exist 2>&1", 1)
  end
end
