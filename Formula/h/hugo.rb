class Hugo < Formula
  desc "Configurable static site generator"
  homepage "https://gohugo.io/"
  url "https://github.com/gohugoio/hugo/archive/refs/tags/v0.171.0.tar.gz"
  sha256 "bbdc12bc9b8886d90ae9ed229d7aff77c16a11772b3be58d2001c218d54dc55c"
  license "Apache-2.0"
  head "https://github.com/gohugoio/hugo.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "33b25ec031fcd2849c4501fdd1cf275660bb0644f92344040e1fbf2350c948d8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "11fb9854217ba39ca6fc0955073abdebd84cb35729d809608e4c67ad4f4341c0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "11fb9854217ba39ca6fc0955073abdebd84cb35729d809608e4c67ad4f4341c0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "11fb9854217ba39ca6fc0955073abdebd84cb35729d809608e4c67ad4f4341c0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "31eb5114d255a24112ec7d72b0208b06fb1d80a8a3e106243985a7019b9058e0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d9fde14b7c02be35932e4ea1b7340ca8b2c0b5e592b0b610f29e842e732f7b68"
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
