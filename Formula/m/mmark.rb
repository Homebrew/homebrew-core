class Mmark < Formula
  desc "Powerful markdown processor in Go geared towards the IETF"
  homepage "https://github.com/mmarkdown/mmark"
  url "https://github.com/mmarkdown/mmark/archive/refs/tags/v2.2.50.tar.gz"
  sha256 "236498e7013d30186685afb8fcd65e9aa5898dd9df4a215f8b6d2d7e1d0fad8f"
  license "BSD-2-Clause"
  head "https://github.com/mmarkdown/mmark.git", branch: "master"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "8f4e807a3da6c91505bd3fcbd28286866f35c963a352483d16d7a2a226be1e78"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b72eefdad11215e2e8f7f8c79cf58add42386a6d4a34ca73d93d306bf4826e7d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b72eefdad11215e2e8f7f8c79cf58add42386a6d4a34ca73d93d306bf4826e7d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b72eefdad11215e2e8f7f8c79cf58add42386a6d4a34ca73d93d306bf4826e7d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "283b99d946a7b46e0a984bd998df54421fc8fb43eb7d552209e2dae233ef127c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8d5459ddfa85ee7222df962148cb6707ba3dd07947ec617c7d0da83aa918f442"
  end

  depends_on "go" => :build

  resource "homebrew-test", :test do
    url "https://raw.githubusercontent.com/mmarkdown/mmark/v2.2.19/rfc/2100.md"
    sha256 "0e12576b4506addc5aa9589b459bcc02ed92b936ff58f87129385d661b400c41"
  end

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
    man1.install "mmark.1"
  end

  test do
    resource("homebrew-test").stage do
      assert_match "The Naming of Hosts", shell_output("#{bin}/mmark -ast 2100.md")
    end
  end
end
