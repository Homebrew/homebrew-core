class Hugo < Formula
  desc "Configurable static site generator"
  homepage "https://gohugo.io/"
  url "https://github.com/gohugoio/hugo/archive/refs/tags/v0.172.3.tar.gz"
  sha256 "5c4da0acdfb8c06b82ffe375e739c50c1f33a4d41ccd2a0dae055bc7b922a156"
  license "Apache-2.0"
  head "https://github.com/gohugoio/hugo.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "8a1a55b61a50af59361f9302be536ae68758854c213012870601adf06a914278"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "53ee0dae4c2e2b413da6c49a318e2aa31f4206424e2030aef30e07b18335d7ed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "53ee0dae4c2e2b413da6c49a318e2aa31f4206424e2030aef30e07b18335d7ed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "53ee0dae4c2e2b413da6c49a318e2aa31f4206424e2030aef30e07b18335d7ed"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9389af203072b59ec55f582b46a9496340cbe146ba9c5fdbb7b0e88ca5149245"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "52e73f878b78ba867902f8445f632263ea3f9cbc0de96f22770f5388092fc48d"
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
