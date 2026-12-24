class Hugo < Formula
  desc "Configurable static site generator"
  homepage "https://gohugo.io/"
  url "https://github.com/gohugoio/hugo/archive/refs/tags/v0.173.1.tar.gz"
  sha256 "24622a8315d0d328ce27656cfa542e7afadb33e9d268230e111d3a1cbf1fae59"
  license "Apache-2.0"
  head "https://github.com/gohugoio/hugo.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "8f4e7b092d472cf41bb5e88da2a7659f630ba4771e84a8c23ad899e34b001aa3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7f70b4f41df7210507a95ba7e24803bd92a4c073a84bd5ff83e142df27570167"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7f70b4f41df7210507a95ba7e24803bd92a4c073a84bd5ff83e142df27570167"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7f70b4f41df7210507a95ba7e24803bd92a4c073a84bd5ff83e142df27570167"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "013ce85e3b5a4d34e00dfab97c88887def7cffc60abf9cccf551b5bb4f1eb33f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c3f466c73b1799fc7089a960d26965f803499f54b96db922a5872c1968c936e9"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"

    ldflags = %W[
      -X github.com/gohugoio/hugo/common/hugo.commitHash=#{tap.user}
      -X github.com/gohugoio/hugo/common/hugo.buildDate=#{time.iso8601}
      -X github.com/gohugoio/hugo/common/hugo.vendorInfo=#{tap.user}
    ]
    tags = %w[withdeploy]
    system "go", "build", *std_go_args(ldflags:, tags:)

    generate_completions_from_executable(bin/"hugo", shell_parameter_format: :cobra)
    system bin/"hugo", "gen", "man", "--dir", man1
  end

  test do
    site = testpath/"hops-yeast-malt-water"
    system bin/"hugo", "new", "site", site
    assert_path_exists site/"hugo.toml"

    assert_match version.to_s, shell_output("#{bin}/hugo version")
  end
end
