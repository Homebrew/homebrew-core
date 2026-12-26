class Mmark < Formula
  desc "Powerful markdown processor in Go geared towards the IETF"
  homepage "https://github.com/mmarkdown/mmark"
  url "https://github.com/mmarkdown/mmark/archive/refs/tags/v2.2.54.tar.gz"
  sha256 "710c08b3b7cad9151ed143d8367eeb63c5ec527720bcbccb29e66eb7345e3fe3"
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
    manifest_sha256 "8caba28ac6c3d9b652eb0eb03c6af1577829f30f5ed3ce183810dd2cbcf6b778"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "466d4dceff2acd0ec1bc4f542cbbc2baa5444dc9302b170319af70c5a26a16bc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "466d4dceff2acd0ec1bc4f542cbbc2baa5444dc9302b170319af70c5a26a16bc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "466d4dceff2acd0ec1bc4f542cbbc2baa5444dc9302b170319af70c5a26a16bc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "13e9796b2f8aaa8391e6628c6d05df5a5f1cc585877e83a8bec45efb76260b9f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c61a96d106dd3efb2acc5b4c3d058dfc7d1bddadf2b731cca651bd8e067b64c6"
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
