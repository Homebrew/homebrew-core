class Hugo < Formula
  desc "Configurable static site generator"
  homepage "https://gohugo.io/"
  url "https://github.com/gohugoio/hugo/archive/refs/tags/v0.173.0.tar.gz"
  sha256 "96d0f4033d872e4deda03d7a1dca73b130332f65a74e38cbb1ef327be5dd1f2d"
  license "Apache-2.0"
  head "https://github.com/gohugoio/hugo.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "927090147a941cc1e0d50e3f74b8114a5ee879b4ac51d6047e07a52090862a87"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5946e4314729432bee8e6bbed362cdc35b9016374f821eb5e32c48ba2bea435d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5946e4314729432bee8e6bbed362cdc35b9016374f821eb5e32c48ba2bea435d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5946e4314729432bee8e6bbed362cdc35b9016374f821eb5e32c48ba2bea435d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "52d913c5506c6f548d98fe13b50aee8a352ff6c6c8b9b1a495008cac068206f9"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "187ce3227e0e95aaa53252baddb68a0f4e284c46b315dc7dc9483e32b375fc73"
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
