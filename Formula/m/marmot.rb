class Marmot < Formula
  desc "Open-source data catalog exposing metadata to AI agents"
  homepage "https://marmotdata.io"
  url "https://github.com/marmotdata/marmot/archive/refs/tags/v0.16.3.tar.gz"
  sha256 "1702ae81a241fceab59b5a5799e70619bc5ec5036a8190ab004ed5849db07dc8"
  license "MIT"
  head "https://github.com/marmotdata/marmot.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "922cf9cb90dad1e32511177d262fed581652befdd7d55e27ce296442af5ac4ab"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9532c1596d224190999b901a7b342ed4bfea3ed28b9e1548e96196631b477480"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9532c1596d224190999b901a7b342ed4bfea3ed28b9e1548e96196631b477480"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9532c1596d224190999b901a7b342ed4bfea3ed28b9e1548e96196631b477480"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2203980b9a629d4787b4a8c693c761e13d20e2353cb34b7e6da7686b4183ee26"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "01c3e6634f627dcb7585529284a360cbc525f0ed2e7897c3b091360b3b4c8635"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[-X github.com/marmotdata/marmot/internal/cmd.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/marmot version")
    assert_match "MARMOT_SERVER_ENCRYPTION_KEY", shell_output("#{bin}/marmot generate-encryption-key")
  end
end
