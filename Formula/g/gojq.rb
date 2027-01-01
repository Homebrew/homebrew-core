class Gojq < Formula
  desc "Pure Go implementation of jq"
  homepage "https://github.com/itchyny/gojq"
  url "https://github.com/itchyny/gojq.git",
      tag:      "v0.12.22",
      revision: "013eb81a1d901576cb5ce86ac729bdbc9d18516a"
  license "MIT"
  head "https://github.com/itchyny/gojq.git", branch: "main"

  bottle do
    manifest_sha256 "e2ff6c43e8ee2d540dfc0f4261640494e619862f4ff1344d848fd56667c9f564"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "776c30c378c28ae147a3aabb13015f11c24ccda67d2dda29961e483a352cc9e1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "776c30c378c28ae147a3aabb13015f11c24ccda67d2dda29961e483a352cc9e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "776c30c378c28ae147a3aabb13015f11c24ccda67d2dda29961e483a352cc9e1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4b778bb5656460efbb02d1541d88d0f88368b5cb174a722b4a30c6a1dc3ae8ac"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5e427eded5613292803212d2b1a15b1efeb0002b9321e8f94682b9546999a5cf"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    revision = Utils.git_short_head
    ldflags = %W[-X github.com/itchyny/gojq/cli.revision=#{revision}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/gojq"
    zsh_completion.install "_gojq"
  end

  test do
    assert_equal "2\n", pipe_output("#{bin}/gojq .bar", '{"foo":1, "bar":2}')
  end
end
