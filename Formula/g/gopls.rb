class Gopls < Formula
  desc "Language server for the Go language"
  homepage "https://github.com/golang/tools/tree/master/gopls"
  url "https://github.com/golang/tools/archive/refs/tags/gopls/v0.25.0.tar.gz"
  sha256 "088e0a4abd3a07eaa675e5ef12443781178bb58262545cbb9557d9e0b3aa6477"
  license "BSD-3-Clause"
  head "https://github.com/golang/tools.git", branch: "master"

  livecheck do
    url :stable
    regex(%r{^(?:gopls/)?v?(\d+(?:\.\d+)+)$}i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0a936a922d1fd393e1c4b539d72b4b9217154ea9b49002704c0462b213032dd4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6da1d5986e80d9922ac514f92d2c81d5999358a00c9d825bd03491c87fddf33f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6da1d5986e80d9922ac514f92d2c81d5999358a00c9d825bd03491c87fddf33f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6da1d5986e80d9922ac514f92d2c81d5999358a00c9d825bd03491c87fddf33f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "55380c5692206a2980a233c4c5b1ece30b5a1d33c473f7d17167b310f39583c2"
    sha256 cellar: :any,                 x86_64_linux:      "cdbf4b40c1a09aa63ff2fb9863347347fa68c66eb07dc1f448509ccd1fb69bc3"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download", "-C", "gopls"
  end

  def install
    cd "gopls" do
      system "go", "build", *std_go_args(ldflags: "-X main.version=v#{version}")
    end
  end

  test do
    output = shell_output("#{bin}/gopls api-json")
    output = JSON.parse(output)

    assert_equal "buildFlags", output["Options"]["User"][0]["Name"]
    assert_equal "Go", output["Lenses"][0]["FileType"]
    assert_match version.to_s, shell_output("#{bin}/gopls version")
  end
end
