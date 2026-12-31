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
    manifest_sha256 "071dcc252683d141ad4993c9a5c318512f9a5e22e07344bbd49145301d738341"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c153c0f2fa0db6f0eb1bd2737f91e7531be594689d298406f85bfa6a861c832a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c153c0f2fa0db6f0eb1bd2737f91e7531be594689d298406f85bfa6a861c832a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c153c0f2fa0db6f0eb1bd2737f91e7531be594689d298406f85bfa6a861c832a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0b2de16c3c57383c1802e7015ceb43f6ced4a8a6240f676792d275afdcdfdd29"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a1b877a0c1a65517b02dfc05f76a244a1efbbd6396cf7c5fa721cbdda69a3203"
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
