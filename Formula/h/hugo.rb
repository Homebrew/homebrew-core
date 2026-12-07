class Hugo < Formula
  desc "Configurable static site generator"
  homepage "https://gohugo.io/"
  url "https://github.com/gohugoio/hugo/archive/refs/tags/v0.171.2.tar.gz"
  sha256 "9f7e77721a6457239d3b4a6196d28fe31a4c027291f7f0c9b843939a48a99603"
  license "Apache-2.0"
  head "https://github.com/gohugoio/hugo.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b09f877d609b4103b2bdcf60aa83c37bd0ad45d7dc7dea82fe5cfa8e487536e5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "846b1e84980c57c2ea0ea0420fad8640a2d149008fd9e581f7aa6a693f6d8f5f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "846b1e84980c57c2ea0ea0420fad8640a2d149008fd9e581f7aa6a693f6d8f5f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "846b1e84980c57c2ea0ea0420fad8640a2d149008fd9e581f7aa6a693f6d8f5f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c49ac3160eacbeac70b1825331e24f30a21a95eb6eb4230c105e57f9ac55d49e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1fcee89eed2df24a21b8c9d051b88ffdc07a1c56b8128f9957f9d54be208a354"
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
