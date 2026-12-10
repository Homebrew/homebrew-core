class Mmark < Formula
  desc "Powerful markdown processor in Go geared towards the IETF"
  homepage "https://github.com/mmarkdown/mmark"
  url "https://github.com/mmarkdown/mmark/archive/refs/tags/v2.2.49.tar.gz"
  sha256 "7c1cf2610963589284550ac5f7b9f4be83c2f43a84fee20288e4f1a6e35e193c"
  license "BSD-2-Clause"
  head "https://github.com/mmarkdown/mmark.git", branch: "master"

  bottle do
    manifest_sha256 "3757d2bc24866e666135dc60923302e12969055829280e408604bad8fb3e8eba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e17d2cd7671c1fc3b10b80fd76223bc0eb7a468bf2d31e5b902b3fbfb7ecece0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5c128c58341499027ae9a6c557bc1deced75dc22784e3e66beb7721c9fc4b620"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5c128c58341499027ae9a6c557bc1deced75dc22784e3e66beb7721c9fc4b620"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "5c128c58341499027ae9a6c557bc1deced75dc22784e3e66beb7721c9fc4b620"
    sha256 cellar: :any_skip_relocation, sonoma:            "f0e8cc63b303aac12c3fc03b18ee44370ea84d973c7bd6e6d1b00cf6c4529590"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "616c522bcc753ef42009639c7c9b7a0b90ef200aa7589abfc6b29aa7b755e4c5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "16175f09d52d0e483ed0afc7d10be5859d2977cd261df2393d6830fa37511a62"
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
