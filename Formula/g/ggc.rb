class Ggc < Formula
  desc "Modern Git CLI"
  homepage "https://github.com/bmf-san/ggc"
  url "https://github.com/bmf-san/ggc/archive/refs/tags/v8.7.8.tar.gz"
  sha256 "c804d454884aebbb748578d3100c5dc124eb64e15da8355c78478b7e9f43527e"
  license "MIT"
  head "https://github.com/bmf-san/ggc.git", branch: "main"

  bottle do
    manifest_sha256 "bc7e01be791f370777638cf2c51638911ca5c9129bfc969775e0c86d622f4b22"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "89a1ebd4aa9da1be1fc0383c3c4d248a6e582cbf025373dcc72ec185bf80dc9b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "89a1ebd4aa9da1be1fc0383c3c4d248a6e582cbf025373dcc72ec185bf80dc9b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "89a1ebd4aa9da1be1fc0383c3c4d248a6e582cbf025373dcc72ec185bf80dc9b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9138a3d440efa00458c9896bc0b022d75b44df4a014f8178ee55f083239be7b6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "280a9b1e30d50045c53ff65e8776bf4540c80c55349368a018f71b427ad1e816"
  end

  depends_on "go" => :build

  uses_from_macos "vim"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ggc version")
    assert_equal "main", shell_output("#{bin}/ggc config get default.branch").chomp
  end
end
