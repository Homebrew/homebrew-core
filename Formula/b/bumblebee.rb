class Bumblebee < Formula
  desc "Read-only developer endpoint scanner for supply-chain exposure"
  homepage "https://github.com/perplexityai/bumblebee"
  url "https://github.com/perplexityai/bumblebee/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "c1ff867255c686497b4432a7b74c9be126d35a6c0daf0984b2d9da66423e611f"
  license "Apache-2.0"
  head "https://github.com/perplexityai/bumblebee.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a4e8a3ca18edfdc72c343fd5e9eccc1a8ba47ed3bed7fdb8d308585ce6e865a0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c4c77377296f0f5c8d3c0d60975e182dcb03791322de6fbf3485ee9f6f5b27ea"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c4c77377296f0f5c8d3c0d60975e182dcb03791322de6fbf3485ee9f6f5b27ea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c4c77377296f0f5c8d3c0d60975e182dcb03791322de6fbf3485ee9f6f5b27ea"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "648c11aa43ed6309f47e17e340c625700974fde90f958fe6d0b41c7f2566e1b1"
    sha256 cellar: :any,                 x86_64_linux:      "a1164b33aad241de9d237c30df47d0af779eb71b88522261f9051fe2d8feb769"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=v#{version}"), "./cmd/bumblebee"
    pkgshare.install "threat_intel"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bumblebee version")
    assert_match "selftest OK", shell_output("#{bin}/bumblebee selftest")
  end
end
