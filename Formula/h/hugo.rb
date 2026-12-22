class Hugo < Formula
  desc "Configurable static site generator"
  homepage "https://gohugo.io/"
  url "https://github.com/gohugoio/hugo/archive/refs/tags/v0.172.4.tar.gz"
  sha256 "c7ac8bb4cf818852e5fa9080c9d2d0baa64b58fa4dd8b1728094c1a83d6a79c8"
  license "Apache-2.0"
  head "https://github.com/gohugoio/hugo.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a84c9ffc86352c92a3aa4fc76f126eda3619eac367574481d36648ce93f23a01"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d0291a21bef6f57422e16aa971f16f5f5e342e17281214128ab3edccac9fdde4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d0291a21bef6f57422e16aa971f16f5f5e342e17281214128ab3edccac9fdde4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d0291a21bef6f57422e16aa971f16f5f5e342e17281214128ab3edccac9fdde4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "54e0aa71f30de4d8971f0ba81bb5f3fc9323e3233bbf5f7ab6bdcc17c3a0ccc2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2af0a2ada2b927376ebcb8ef086ac1dc6d457bf737724768272b14bec77428be"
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
