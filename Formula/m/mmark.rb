class Mmark < Formula
  desc "Powerful markdown processor in Go geared towards the IETF"
  homepage "https://github.com/mmarkdown/mmark"
  url "https://github.com/mmarkdown/mmark/archive/refs/tags/v2.2.53.tar.gz"
  sha256 "c963436ee332bf8d4f5a1563ea287a8222b5bb3727ecb6e53372540edfd4637c"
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
    manifest_sha256 "50248f5d4df37477337a179dea95af52ce1f6b0ec97de80ac6aab576c689b23c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5e7291e51947cf6d59cb37bd0940168d926021b69c7209ce7ba9382f8bcec0ce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5e7291e51947cf6d59cb37bd0940168d926021b69c7209ce7ba9382f8bcec0ce"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5e7291e51947cf6d59cb37bd0940168d926021b69c7209ce7ba9382f8bcec0ce"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "96ef35bccc385743d0875659d23cbd631c3d892aedb649d08e3628be9e469d73"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1b5272d0f3314eede8670edc7f5079142426029029ab32539e893756c9b44c69"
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
