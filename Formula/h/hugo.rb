class Hugo < Formula
  desc "Configurable static site generator"
  homepage "https://gohugo.io/"
  url "https://github.com/gohugoio/hugo/archive/refs/tags/v0.174.0.tar.gz"
  sha256 "9f1c0147d830f005344edffde773c983598157ab1c7864865449f4eb9f67f5d9"
  license "Apache-2.0"
  head "https://github.com/gohugoio/hugo.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cdf24914a610b4b6fded236a23e07fac2f57ba9fa88d639776d966a9a91604ae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bbaa790076a07a532841ddca86bd78d07450eb8c8abecafa757c836164c26934"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bbaa790076a07a532841ddca86bd78d07450eb8c8abecafa757c836164c26934"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bbaa790076a07a532841ddca86bd78d07450eb8c8abecafa757c836164c26934"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f17e0ccd9ed2309172f60b260181efdcece253e96ea97edc5c5eef628ff37218"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f8ae1375379e5f52c4ebf7f3e5a533fb7dc931b1d5c823d17f528df6bd4320c5"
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
