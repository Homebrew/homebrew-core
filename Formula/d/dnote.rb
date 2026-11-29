class Dnote < Formula
  desc "Simple command-line notebook"
  homepage "https://www.getdnote.com"
  url "https://github.com/dnote/dnote/archive/refs/tags/cli-v0.18.0.tar.gz"
  sha256 "0d57c088448704fe98c58a8a9aa12e308885661e497c0400ad43d367c556ccf1"
  license "Apache-2.0"
  head "https://github.com/dnote/dnote.git", branch: "master"

  livecheck do
    url :stable
    regex(/^cli[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "71fc47fccb1004a40513cea4cb6d851a96c73ec5793adc0959dd8faead8f950a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "17ec36a4eae6d01a9264351c8ca450bf2cb282c7aa3fb140f3dd4b0882158e44"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6dfec13c627b5005ca5a7df1315eded99c1933670cd60721ea0fa65232a92917"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d3a4c81f74b151669475ab2833d785a4db4b7752cdf3179a2423c584999e8d87"
    sha256 cellar: :any,                 arm64_linux:       "7a813700dbac658431a0e981a0a944df7f1a118f8b9ad63275d40c72283b86b0"
    sha256 cellar: :any,                 x86_64_linux:      "599cd9d12d1e5ca4a9d0f33a6db999b02b9d2963d4320a208a6025da074d62e8"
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
