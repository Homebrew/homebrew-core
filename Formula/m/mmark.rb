class Mmark < Formula
  desc "Powerful markdown processor in Go geared towards the IETF"
  homepage "https://github.com/mmarkdown/mmark"
  url "https://github.com/mmarkdown/mmark/archive/refs/tags/v2.2.55.tar.gz"
  sha256 "365fb5be38071a2ad5f13c2cc0fc8fbe576a31c7d7f27c3c41bc703a72101d1d"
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
    manifest_sha256 "3695188aa14ae3b53cefed1e740d5faadcc002b92e9ae638bda963f19b61f860"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1b20dd47986e34a7226c15e44f3b161a52cf0849951b7e675da8e8802a3affcd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1b20dd47986e34a7226c15e44f3b161a52cf0849951b7e675da8e8802a3affcd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1b20dd47986e34a7226c15e44f3b161a52cf0849951b7e675da8e8802a3affcd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "da9f7bfa172176c4001a8add6a20f00bc8b8711da7b13c2f9b8214104583827b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a006f0ec0ec9a0ef670e81059455f5d487b1fd1f871086fe4add3ac789a0c4df"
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
