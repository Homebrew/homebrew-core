class Mmark < Formula
  desc "Powerful markdown processor in Go geared towards the IETF"
  homepage "https://github.com/mmarkdown/mmark"
  url "https://github.com/mmarkdown/mmark/archive/refs/tags/v2.2.52.tar.gz"
  sha256 "1426ebd52fb93af3837db9ed699c550366b69d60642b13e03d9edb96db21856f"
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
    manifest_sha256 "8901bed38e79407b466d4e41dcb65981c187b3c7d89a756fb3e64b1f8d932036"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ad90a22eef17a1d116260ae82698fbea5e4bbe3aa8e8bebe111a2c0f10923480"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ad90a22eef17a1d116260ae82698fbea5e4bbe3aa8e8bebe111a2c0f10923480"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ad90a22eef17a1d116260ae82698fbea5e4bbe3aa8e8bebe111a2c0f10923480"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1e20687452a6b1236dcdfb33b581a42bf6183cb372ad7e0b71fcda942ea039bc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "eb3399bca10dcafd5c4b342c055adcc183938687ee4db2fb70f903945b374fc1"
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
