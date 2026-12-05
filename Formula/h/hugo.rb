class Hugo < Formula
  desc "Configurable static site generator"
  homepage "https://gohugo.io/"
  url "https://github.com/gohugoio/hugo/archive/refs/tags/v0.171.1.tar.gz"
  sha256 "f0afe6cd0b2e094c43a2e37f93bfaef0fd6d3d2214d55b2bd1361378d48d4a25"
  license "Apache-2.0"
  head "https://github.com/gohugoio/hugo.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1b4a1fb17b282961c70558873c2960d748a84d425f91e3fd2a05d6dc3b2c0c67"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d36a0a4eede45143cb30ad79c461b7d9498a0c273d2b3eab22b15c8589522c4d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d36a0a4eede45143cb30ad79c461b7d9498a0c273d2b3eab22b15c8589522c4d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d36a0a4eede45143cb30ad79c461b7d9498a0c273d2b3eab22b15c8589522c4d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "33ae02be02dce9e314e125dc5a96f3163db34a59f0ca5603cb3edcaf6a789dbb"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8bd304523e221a42cfb45899b0c0ca9a6e8a9bfe455aa9eb134cf51c5c23f98b"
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
