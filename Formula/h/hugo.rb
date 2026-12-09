class Hugo < Formula
  desc "Configurable static site generator"
  homepage "https://gohugo.io/"
  url "https://github.com/gohugoio/hugo/archive/refs/tags/v0.172.0.tar.gz"
  sha256 "5d9652e77caa7701f7dbe0595949d389f8c49e1a71680f83240f554f45fa0606"
  license "Apache-2.0"
  head "https://github.com/gohugoio/hugo.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "71522d21add9fa8982082edeadb3dc67c19bef2c59600555598d3cebc8c3fae2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d400112c3d14215b90e2ffe95cf1c6da62abc9565ea21c4a71c215a8eafb335e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d400112c3d14215b90e2ffe95cf1c6da62abc9565ea21c4a71c215a8eafb335e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d400112c3d14215b90e2ffe95cf1c6da62abc9565ea21c4a71c215a8eafb335e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9b15e46b4dbd7bf1e150ce1a52ece2770ec2ec73dc9f92794ccda138f252aead"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "cf5ca28989dc2c35ab4b5e1f9c9a965af3f68d695002f13e2d8775512689526b"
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
