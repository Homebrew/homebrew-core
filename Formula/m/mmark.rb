class Mmark < Formula
  desc "Powerful markdown processor in Go geared towards the IETF"
  homepage "https://github.com/mmarkdown/mmark"
  url "https://github.com/mmarkdown/mmark/archive/refs/tags/v2.2.56.tar.gz"
  sha256 "748548da5eb357cbf7f585435069e5ffd665517db036ce87358c0f2d4d305f19"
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
    manifest_sha256 "aeef6f9552b1131168c6a7a0cba7faa43eadb3e9d114563508c9280b0b11ac6d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bbf7efe882cc9a94969f34d6afc015f3c55804fdc0d858a32c8a388d5e421d9d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bbf7efe882cc9a94969f34d6afc015f3c55804fdc0d858a32c8a388d5e421d9d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bbf7efe882cc9a94969f34d6afc015f3c55804fdc0d858a32c8a388d5e421d9d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7915704ec5030e2744ab19ff06c82565590291211ab6c5254e36109fb5a17016"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "dbdbf1a0001471e1bb934ebe8f596cd3b861a584b1b0f7f75fced2fac2d925a9"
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
