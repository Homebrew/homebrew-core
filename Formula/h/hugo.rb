class Hugo < Formula
  desc "Configurable static site generator"
  homepage "https://gohugo.io/"
  url "https://github.com/gohugoio/hugo/archive/refs/tags/v0.172.1.tar.gz"
  sha256 "40a7df2aa70cd57037ef6f4fefd38f6a7b57e116beba8eba23583e1800f1b8ce"
  license "Apache-2.0"
  head "https://github.com/gohugoio/hugo.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a1120bdbe5d0c2de215a250d7481176c497cfdf9a229457744f9ae37edb2947e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6cbd72c8bc8cc5da9fdd8c0f272004535cec535b06fcb6f581048e5dcc23c16a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6cbd72c8bc8cc5da9fdd8c0f272004535cec535b06fcb6f581048e5dcc23c16a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6cbd72c8bc8cc5da9fdd8c0f272004535cec535b06fcb6f581048e5dcc23c16a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e148941f2dac586dbd97bac8378ed2b3e402e1ef2bb1672268a39941874a99bc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "dbe855038decefe3a939e7217401f1869258820ef5b0390618df5228f451acc6"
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
