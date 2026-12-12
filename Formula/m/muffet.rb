class Muffet < Formula
  desc "Fast website link checker in Go"
  homepage "https://github.com/raviqqe/muffet"
  url "https://github.com/raviqqe/muffet/archive/refs/tags/v2.11.11.tar.gz"
  sha256 "d14c8657b56f87639c06d9a7979b62f3b4b754ae547f98b3b333f236cc96a956"
  license "MIT"
  head "https://github.com/raviqqe/muffet.git", branch: "main"

  bottle do
    manifest_sha256 "a62165c24e328b675d8ef5847982cafe0c354f04180453e0c76f98ba2a400e3b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5734b8f53b1180a89fdcc54a413331e3f3b6867e3ae3ab08749b6006a9246465"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5734b8f53b1180a89fdcc54a413331e3f3b6867e3ae3ab08749b6006a9246465"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5734b8f53b1180a89fdcc54a413331e3f3b6867e3ae3ab08749b6006a9246465"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d51789258950fc3bd153317a4256dfa58f91dbe3e651a1d38295ec0103a6803f"
    sha256 cellar: :any,                 x86_64_linux:      "d6e978dcffe8272cfd72a34cc15d21263da4fd90304dc71ff85e80aba9457189"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/muffet --version")

    expected = "failed to fetch root page: lookup does.not.exist"
    assert_match expected, shell_output("#{bin}/muffet https://does.not.exist 2>&1", 1)
  end
end
