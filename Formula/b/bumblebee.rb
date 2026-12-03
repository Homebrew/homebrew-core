class Bumblebee < Formula
  desc "Read-only developer endpoint scanner for supply-chain exposure"
  homepage "https://github.com/perplexityai/bumblebee"
  url "https://github.com/perplexityai/bumblebee/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "4b09728447cc4b09ebd750420f560a07e9f604a67ba899f8ce59a68a66ae5423"
  license "Apache-2.0"
  head "https://github.com/perplexityai/bumblebee.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d907d3c12d9ae9a2adfeeb2d9341ac4e4b5e7a5094f2e30754b3a98d9579c729"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7cb00fa68fccfc72c848dffa21124f52f49682a2d769ad82ef08bcde28b3425a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7cb00fa68fccfc72c848dffa21124f52f49682a2d769ad82ef08bcde28b3425a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7cb00fa68fccfc72c848dffa21124f52f49682a2d769ad82ef08bcde28b3425a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "56c04efa9e369ea17589a614b22ee973e5b7534a15a6f924f5799850cb074825"
    sha256 cellar: :any,                 x86_64_linux:      "0c44185bfccd7a84ad23c241ebeeb67a8babf686a6642e7efd4925f23b19976b"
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
